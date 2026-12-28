#!/usr/bin/env bash
set -euo pipefail
umask 077

usage() {
    printf 'Usage: %s {apply|backup} {sit|uat|prod}\n' "${0##*/}" >&2
}

fail() {
    local code=$1
    shift
    printf 'Error: %s\n' "$*" >&2
    exit "$code"
}

if [[ $# -ne 2 ]]; then
    usage
    exit 2
fi

mode=$1
environment=$2

case "$mode" in
    apply|backup) ;;
    *)
        usage
        exit 2
        ;;
esac

case "$environment" in
    sit)
        project=r-fil-sit
        env_file=r-fil/.env.sit
        port=8084
        ;;
    uat)
        project=r-fil-uat
        env_file=r-fil/.env.uat
        port=8085
        ;;
    prod)
        project=r-fil-prod
        env_file=r-fil/.env.prod
        port=8086
        ;;
    *)
        usage
        exit 2
        ;;
esac

if [[ ! -f r-fil/compose.yaml || ! -d scripts ]]; then
    fail 6 'Run this script from the R-DEP root directory.'
fi

if [[ ! -r "$env_file" ]]; then
    fail 3 "Configuration is missing or unreadable: $env_file"
fi

if [[ "$mode" == apply && ! -r migrations/001_ajout_telephone.sql ]]; then
    fail 3 'Migration file is missing or unreadable: migrations/001_ajout_telephone.sql'
fi

for tool in docker date gzip sha256sum cut grep mkdir stat realpath; do
    if ! command -v "$tool" >/dev/null 2>&1; then
        fail 4 "Required command is unavailable: $tool"
    fi
done

if ! docker info >/dev/null 2>&1; then
    fail 5 'Docker daemon is unavailable or inaccessible.'
fi

unset DB_NAME DB_USER DB_PASSWORD DB_ROOT_PASSWORD APP_VERSION HTTP_PORT APP_ENV
export HTTP_PORT="$port"
export APP_ENV="$environment"

compose() {
    docker compose -p "$project" --env-file "$env_file" -f r-fil/compose.yaml "$@"
}

if ! compose config --quiet >/dev/null 2>&1; then
    fail 3 "Configuration refused for environment $environment."
fi

if ! services=$(compose ps --status running --services); then
    fail 5 "Could not inspect running services for $environment."
fi

if ! printf '%s\n' "$services" | grep -F -x -q db; then
    fail 5 "Database service is not running for $environment."
fi

db_client() {
    local client=$1
    shift
    compose exec -T db sh -c 'set -eu
DB_USER=${MARIADB_USER:-${MYSQL_USER:-}}
DB_PASS=${MARIADB_PASSWORD:-${MYSQL_PASSWORD:-}}
DB_NAME=${MARIADB_DATABASE:-${MYSQL_DATABASE:-}}
if [ -z "$DB_USER" ] || [ -z "$DB_PASS" ] || [ -z "$DB_NAME" ]; then
    printf "%s\n" "Database parameters are absent from the laboratory container." >&2
    exit 3
fi
export MYSQL_PWD="$DB_PASS"
exec "$@" --user="$DB_USER" "$DB_NAME"' sh "$client" "$@" </dev/null
}

sql_query() {
    db_client mariadb --default-character-set=utf8mb4 --batch --skip-column-names -e "$1"
}

contacts_engine=$(sql_query "SELECT ENGINE FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='contacts';") \
    || fail 5 'Could not inspect the contacts table.'
if [[ "$contacts_engine" != InnoDB ]]; then
    fail 5 'The contacts table must use InnoDB.'
fi

backup_dir=
backup_file=

create_backup() {
    local home repo_root backup_root resolved_backup_root target_root timestamp directory mode_bits

    home=${HOME:-}
    if [[ -z "$home" || "$home" != /* ]]; then
        fail 4 'HOME must be set to an absolute path.'
    fi

    repo_root=$(pwd -P) || fail 4 'Could not resolve the repository root.'
    backup_root="$home/cp8/sauvegardes-r-fil"
    resolved_backup_root=$(realpath -m -- "$backup_root") || fail 4 'Could not resolve the backup path.'
    if [[ "$resolved_backup_root" == "$repo_root" || "$resolved_backup_root" == "$repo_root/"* ]]; then
        fail 4 'Refusing to place database backups inside the repository.'
    fi
    target_root="$backup_root/$environment"
    for directory in "$backup_root" "$target_root"; do
        if [[ -L "$directory" ]]; then
            fail 4 "Refusing symlink in backup path: $directory"
        fi
        if [[ ! -e "$directory" ]]; then
            mkdir -m 700 -- "$directory" || fail 4 "Could not create private directory: $directory"
        elif [[ ! -d "$directory" || ! -O "$directory" ]]; then
            fail 4 "Backup path is not a directory owned by this user: $directory"
        fi
        mode_bits=$(stat -c '%a' "$directory") || fail 4 "Could not inspect permissions: $directory"
        if [[ ! "$mode_bits" =~ ^[0-7]{3,4}$ ]] || (( (8#$mode_bits & 077) != 0 )); then
            fail 4 "Backup directory permissions are not private: $directory"
        fi
    done

    timestamp=$(date +%F_%H-%M-%S) || fail 4 'Could not determine backup timestamp.'
    backup_dir="$target_root/$timestamp"
    if [[ -e "$backup_dir" || -L "$backup_dir" ]]; then
        fail 4 "Refusing to overwrite existing backup: $backup_dir"
    fi
    mkdir -m 700 -- "$backup_dir" || fail 4 "Could not create backup directory: $backup_dir"

    backup_file="$backup_dir/$project.sql.gz"
    if ! db_client mariadb-dump --default-character-set=utf8mb4 --single-transaction --skip-lock-tables | gzip -c > "$backup_file"; then
        fail 7 "Database export failed; partial output was kept at $backup_file"
    fi
    if [[ ! -s "$backup_file" ]] || ! gzip -t -- "$backup_file"; then
        fail 7 "Database export is empty or invalid; output was kept at $backup_file"
    fi

    printf 'Validated database backup: %s (%s bytes)\n' "$backup_file" "$(stat -c '%s' "$backup_file")"
}

if [[ "$mode" == backup ]]; then
    create_backup
    exit 0
fi

migration_table_count=$(sql_query "SELECT COUNT(*) FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='schema_migrations';") \
    || fail 5 'Could not inspect migration tracking.'
if [[ "$migration_table_count" != 0 && "$migration_table_count" != 1 ]]; then
    fail 4 'Unexpected schema_migrations table state.'
fi

if [[ "$migration_table_count" == 1 ]]; then
    migration_engine=$(sql_query "SELECT ENGINE FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='schema_migrations';") \
        || fail 5 'Could not inspect migration tracking engine.'
    if [[ "$migration_engine" != InnoDB ]]; then
        fail 4 'schema_migrations exists but is not InnoDB.'
    fi
    tracking_columns=$(sql_query "SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='schema_migrations' AND COLUMN_NAME IN ('version','applied_at','description');") \
        || fail 5 'Could not inspect migration tracking columns.'
    if [[ "$tracking_columns" != 3 ]]; then
        fail 4 'schema_migrations has an incompatible structure.'
    fi
    version_key=$(sql_query "SELECT COUNT(*) FROM information_schema.STATISTICS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='schema_migrations' AND INDEX_NAME='PRIMARY' AND COLUMN_NAME='version' AND SEQ_IN_INDEX=1;") \
        || fail 5 'Could not inspect migration tracking key.'
    if [[ "$version_key" != 1 ]]; then
        fail 4 'schema_migrations does not have version as its primary key.'
    fi
    applied_count=$(sql_query "SELECT COUNT(*) FROM schema_migrations WHERE version='001_ajout_telephone';") \
        || fail 5 'Could not inspect the migration record.'
else
    applied_count=0
fi

column_count=$(sql_query "SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='contacts' AND COLUMN_NAME='telephone';") \
    || fail 5 'Could not inspect the telephone column.'
if [[ "$applied_count" != 0 ]]; then
    if [[ "$column_count" == 1 ]]; then
        fail 4 'Migration 001_ajout_telephone is already recorded; refusing a second application.'
    fi
    fail 4 'Migration 001_ajout_telephone is recorded but telephone is absent; inspect the schema drift.'
fi
if [[ "$column_count" != 0 ]]; then
    fail 4 'telephone exists without the expected migration record; inspect the schema drift.'
fi

contacts_before=$(sql_query 'SELECT COUNT(*) FROM contacts;') || fail 5 'Could not count contacts before migration.'
data_hash_before=$(sql_query "SELECT HEX(CONCAT_WS(CHAR(0), id, nom, prenom, email, ville, cree_le)) FROM contacts ORDER BY id;" | sha256sum | cut -d ' ' -f 1) \
    || fail 5 'Could not fingerprint original contact data.'

create_backup

if ! compose exec -T db sh -c 'set -eu
DB_USER=${MARIADB_USER:-${MYSQL_USER:-}}
DB_PASS=${MARIADB_PASSWORD:-${MYSQL_PASSWORD:-}}
DB_NAME=${MARIADB_DATABASE:-${MYSQL_DATABASE:-}}
if [ -z "$DB_USER" ] || [ -z "$DB_PASS" ] || [ -z "$DB_NAME" ]; then
    printf "%s\n" "Database parameters are absent from the laboratory container." >&2
    exit 3
fi
export MYSQL_PWD="$DB_PASS"
exec mariadb --default-character-set=utf8mb4 --batch --user="$DB_USER" "$DB_NAME"' sh < migrations/001_ajout_telephone.sql; then
    fail 7 "Migration SQL failed; inspect the database state and keep $backup_file"
fi

column_shape=$(sql_query "SELECT CONCAT(COLUMN_TYPE, ':', IS_NULLABLE) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='contacts' AND COLUMN_NAME='telephone';") \
    || fail 5 'Could not verify the telephone column.'
if [[ "$column_shape" != 'varchar(30):YES' ]]; then
    fail 7 'Migration did not create nullable telephone VARCHAR(30); keep the backup and inspect the database.'
fi

applied_count=$(sql_query "SELECT COUNT(*) FROM schema_migrations WHERE version='001_ajout_telephone';") \
    || fail 5 'Could not verify the migration record.'
if [[ "$applied_count" != 1 ]]; then
    fail 7 'Migration tracking row is missing or duplicated; keep the backup and inspect the database.'
fi

contacts_after=$(sql_query 'SELECT COUNT(*) FROM contacts;') || fail 5 'Could not count contacts after migration.'
data_hash_after=$(sql_query "SELECT HEX(CONCAT_WS(CHAR(0), id, nom, prenom, email, ville, cree_le)) FROM contacts ORDER BY id;" | sha256sum | cut -d ' ' -f 1) \
    || fail 5 'Could not fingerprint contact data after migration.'
if [[ "$contacts_after" != "$contacts_before" || "$data_hash_after" != "$data_hash_before" ]]; then
    fail 7 "Contact data changed; keep the backup at $backup_file and investigate."
fi

printf 'Migration 001_ajout_telephone applied to %s; %s contacts are unchanged (SHA-256 %s).\n' \
    "$environment" "$contacts_after" "$data_hash_after"

#!/usr/bin/env bash
set -euo pipefail

usage() {
    printf 'Usage: %s {uat|prod}\n' "${0##*/}" >&2
}

if [[ $# -ne 1 ]]; then
    usage
    exit 2
fi

target=$1
case "$target" in
    uat|prod) ;;
    *)
        usage
        exit 2
        ;;
esac

if [[ ! -f r-wp/compose.override.yaml || ! -d scripts ]]; then
    printf 'Run this script from the R-DEP root directory.\n' >&2
    exit 6
fi

if [[ ! -r r-wp/.env.secrets ]]; then
    printf 'Private WordPress database configuration is missing or unreadable.\n' >&2
    exit 3
fi

env_file="r-wp/.env.$target"
if [[ ! -r "$env_file" ]]; then
    printf 'Configuration is missing or unreadable: %s\n' "$env_file" >&2
    exit 3
fi

for tool in docker date gzip tar grep mkdir; do
    if ! command -v "$tool" >/dev/null 2>&1; then
        printf 'Required command is unavailable: %s\n' "$tool" >&2
        exit 4
    fi
done

if ! docker info >/dev/null 2>&1; then
    printf 'Docker daemon is unavailable or inaccessible.\n' >&2
    exit 4
fi

rdep_root="$HOME/cp8/cp8-deploiement"
compose_file="$rdep_root/r-wp/compose.yaml"
compose() {
    unset HTTP_PORT APP_ENV WP_DEBUG WP_DB_PASSWORD WP_DB_ROOT_PASSWORD
    docker compose -p "wp-$target" \
        --env-file "$rdep_root/$env_file" \
        --env-file "$rdep_root/r-wp/.env.secrets" \
        -f "$compose_file" \
        -f "$rdep_root/r-wp/compose.override.yaml" "$@"
}

if ! compose config --quiet >/dev/null 2>&1; then
    printf 'Compose configuration refused for %s.\n' "$target" >&2
    exit 3
fi

if ! services=$(compose ps --status running --services); then
    printf 'Could not inspect running services for %s.\n' "$target" >&2
    exit 5
fi

if ! printf '%s\n' "$services" | grep -F -x -q db; then
    printf 'Database service is not running for %s.\n' "$target" >&2
    exit 5
fi

if printf '%s\n' "$services" | grep -F -x -q wordpress; then
    printf 'Stop the WordPress service before backing up %s.\n' "$target" >&2
    exit 5
fi

snapshot=$(date +%F)
backup_dir="$HOME/cp8/sauvegardes-wp/$target/$snapshot"
if [[ -e "$backup_dir" || -L "$backup_dir" ]]; then
    printf 'Backup destination already exists; refusing to overwrite: %s\n' "$backup_dir" >&2
    exit 3
fi

umask 077
mkdir -p -- "$backup_dir"

if ! compose run --rm -T --no-deps cli \
    db export - --add-drop-table --quiet </dev/null | gzip -c > "$backup_dir/database.sql.gz"; then
    printf 'Database export failed for %s; no completion marker was written.\n' "$target" >&2
    exit 4
fi

if ! compose run --rm -T --no-deps \
    --entrypoint tar cli -czf - -C /var/www/html . </dev/null > "$backup_dir/wordpress.tar.gz"; then
    printf 'File archive failed for %s; no completion marker was written.\n' "$target" >&2
    exit 4
fi

if [[ ! -s "$backup_dir/database.sql.gz" ]] || ! gzip -t "$backup_dir/database.sql.gz"; then
    printf 'Database archive is empty or invalid for %s.\n' "$target" >&2
    exit 4
fi

if [[ ! -s "$backup_dir/wordpress.tar.gz" ]] || ! gzip -t "$backup_dir/wordpress.tar.gz"; then
    printf 'WordPress archive is empty or invalid for %s.\n' "$target" >&2
    exit 4
fi

if ! tar -tzf "$backup_dir/wordpress.tar.gz" >/dev/null 2>&1; then
    printf 'WordPress tar archive is invalid for %s.\n' "$target" >&2
    exit 4
fi

printf 'target=%s\ndate=%s\n' "$target" "$snapshot" > "$backup_dir/TERMINE"
printf '%s\n' "$backup_dir"

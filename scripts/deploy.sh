#!/usr/bin/env bash
set -euo pipefail

usage() {
    printf 'Usage: %s {sit|uat|prod} [--no-build]\n' "${0##*/}" >&2
}

if [[ $# -lt 1 || $# -gt 2 ]]; then
    usage
    exit 2
fi

promotion=false
if [[ $# -eq 2 ]]; then
    if [[ $2 != "--no-build" || $1 != "prod" ]]; then
        usage
        exit 2
    fi
    promotion=true
fi

if [[ ! -f r-fil/compose.yaml || ! -d scripts ]]; then
    printf 'Run this script from the R-DEP root directory.\n' >&2
    exit 6
fi

environment=$1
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

if [[ ! -r "$env_file" ]]; then
    printf 'Configuration is missing or unreadable: %s\n' "$env_file" >&2
    exit 3
fi

for tool in docker curl sleep grep; do
    if ! command -v "$tool" >/dev/null 2>&1; then
        printf 'Required command is unavailable: %s\n' "$tool" >&2
        exit 4
    fi
done

if ! docker info >/dev/null 2>&1; then
    printf 'Docker daemon is unavailable or inaccessible.\n' >&2
    exit 4
fi

if [[ ! -x scripts/check.sh ]]; then
    printf 'Checker is missing or not executable: scripts/check.sh\n' >&2
    exit 4
fi

if [[ "$promotion" == true ]]; then
    app_version=$(grep '^APP_VERSION=' "$env_file" | cut -d= -f2- | tr -d '\r')
    if [[ ! "$app_version" =~ ^[0-9]+\.[0-9]+\.[0-9]+([+-][0-9A-Za-z.-]+)?$ ]]; then
        printf 'Promotion refused: APP_VERSION is missing or not a stable version.\n' >&2
        exit 3
    fi
    if [[ "$app_version" == *-* || "$app_version" == *"+"* ]]; then
        printf 'Promotion refused: prerelease or build metadata is not allowed.\n' >&2
        exit 3
    fi
    if ! docker image inspect "r-fil-web:${app_version}" >/dev/null 2>&1; then
        printf 'Promotion refused: image r-fil-web:%s is not present locally.\n' "$app_version" >&2
        exit 3
    fi
fi

unset DB_NAME DB_USER DB_PASSWORD DB_ROOT_PASSWORD APP_VERSION HTTP_PORT APP_ENV
export HTTP_PORT="$port"
export APP_ENV="$environment"

compose() {
    docker compose -p "$project" --env-file "$env_file" -f r-fil/compose.yaml "$@"
}

if ! compose config --quiet >/dev/null 2>&1; then
    printf 'Configuration refused for environment %s; no deployment was started.\n' "$environment" >&2
    exit 3
fi

if [[ "$promotion" == true ]]; then
    if ! compose up -d --no-build --pull never; then
        printf 'Promotion startup failed for %s; no build or pull was attempted.\n' "$environment" >&2
        exit 4
    fi
elif ! compose up -d --build; then
    printf 'Build or startup failed for %s; resources were left for diagnosis.\n' "$environment" >&2
    exit 4
fi

for attempt in {1..20}; do
    if ./scripts/check.sh "$environment"; then
        printf 'Deployment verified for %s on port %s.\n' "$environment" "$port"
        exit 0
    fi
    if [[ "$attempt" -lt 20 ]]; then
        sleep 3
    fi
done

printf 'Availability check failed for %s after 20 attempts; resources were left for diagnosis.\n' "$environment" >&2
exit 5

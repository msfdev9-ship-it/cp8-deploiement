#!/usr/bin/env bash
set -euo pipefail

usage() {
    printf 'Usage: %s {sit|uat|prod}\n' "${0##*/}" >&2
}

if [[ $# -ne 1 ]]; then
    usage
    exit 2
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

for tool in docker curl grep node; do
    if ! command -v "$tool" >/dev/null 2>&1; then
        printf 'Required command is unavailable: %s\n' "$tool" >&2
        exit 4
    fi
done

if [[ ! -r tests/r-fil.test.js ]]; then
    printf 'Test suite is missing or unreadable: tests/r-fil.test.js\n' >&2
    exit 4
fi

if [[ ! -r tests/injection.test.js ]]; then
    printf 'Injection test suite is missing or unreadable: tests/injection.test.js\n' >&2
    exit 4
fi

if ! docker info >/dev/null 2>&1; then
    printf 'Docker daemon is unavailable or inaccessible.\n' >&2
    exit 4
fi

unset DB_NAME DB_USER DB_PASSWORD DB_ROOT_PASSWORD APP_VERSION HTTP_PORT APP_ENV
export HTTP_PORT="$port"
export APP_ENV="$environment"

compose() {
    docker compose -p "$project" --env-file "$env_file" -f r-fil/compose.yaml "$@"
}

if ! compose config --quiet >/dev/null 2>&1; then
    printf 'Configuration refused for environment %s.\n' "$environment" >&2
    exit 3
fi

if ! services=$(compose ps --status running --services); then
    printf 'Could not inspect running services for %s.\n' "$environment" >&2
    exit 5
fi

for service in web db; do
    if ! printf '%s\n' "$services" | grep -F -x -q "$service"; then
        printf 'Required service is not running for %s: %s\n' "$environment" "$service" >&2
        exit 5
    fi
done

for path in / /sante.php; do
    if ! http_status=$(curl -q --noproxy '*' --connect-timeout 2 --max-time 5 -sS -o /dev/null -w '%{http_code}' "http://127.0.0.1:${port}${path}"); then
        printf 'HTTP request failed for %s on port %s.\n' "$path" "$port" >&2
        exit 5
    fi
    if [[ "$http_status" != 200 ]]; then
        printf 'Unexpected HTTP status %s for %s on port %s.\n' "$http_status" "$path" "$port" >&2
        exit 5
    fi
done

if ! R_FIL_ENV="$environment" R_FIL_MODE=nominal node --test --test-concurrency=1 tests/r-fil.test.js; then
    printf 'Nominal HTTP tests failed for %s.\n' "$environment" >&2
    exit 5
fi

if ! R_FIL_ENV="$environment" node --test --test-concurrency=1 tests/injection.test.js; then
    printf 'Injection security tests failed for %s.\n' "$environment" >&2
    exit 5
fi

printf 'Check passed for %s: web and db running; HTTP, nominal and injection Node tests passed.\n' "$environment"

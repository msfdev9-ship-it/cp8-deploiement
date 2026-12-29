#!/usr/bin/env bash
set -euo pipefail

if [[ $# -ne 1 ]]; then
    printf 'Usage: %s {sit|uat|prod}\n' "${0##*/}" >&2
    exit 2
fi

target=$1
case "$target" in
    sit|uat|prod) ;;
    *) printf 'Cible R-NODE refusee: %s\n' "$target" >&2; exit 2 ;;
esac

root=$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)
compose_base="$root/r-node/app/compose.yaml"
compose_overlay="$root/r-node/compose.deploiement.yaml"
env_file="$root/r-node/env/$target.env"

if [[ ! -r "$env_file" ]]; then
    printf 'Configuration de cible manquante: %s\n' "$env_file" >&2
    exit 3
fi

port=$(grep '^HTTP_PORT=' "$env_file" | cut -d= -f2)

compose() {
    docker compose -p "r-node-$target" --env-file "$env_file" -f "$compose_base" -f "$compose_overlay" "$@"
}

if ! compose config --quiet >/dev/null 2>&1; then
    exit 3
fi

if [[ "$target" == prod ]]; then
    app_version=$(grep '^APP_VERSION=' "$env_file" | cut -d= -f2)
    for image in r-node-web1 r-node-web2 r-node-nginx; do
        if ! docker image inspect "$image:$app_version" >/dev/null 2>&1; then
            printf 'Image de production absente: %s:%s\n' "$image" "$app_version" >&2
            exit 3
        fi
    done
    if ! compose up -d --no-build --pull never >/dev/null; then
        exit 4
    fi
else
    if ! compose up -d --build >/dev/null; then
        exit 4
    fi
fi

if "$root/r-node/scripts/check.sh" "http://127.0.0.1:$port"; then
    exit 0
fi
exit 5

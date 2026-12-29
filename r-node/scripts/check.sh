#!/usr/bin/env bash
set -euo pipefail

if [[ $# -ne 1 ]]; then
    printf 'Usage: %s URL\n' "${0##*/}" >&2
    exit 2
fi

url=$1
if [[ "$url" != http://localhost:* && "$url" != http://127.0.0.1:* ]]; then
    printf 'Refusing non-local R-NODE URL.\n' >&2
    exit 2
fi

for tool in curl; do
    if ! command -v "$tool" >/dev/null 2>&1; then
        exit 1
    fi
done

corps=$(mktemp)
trap 'rm -f "$corps"' EXIT

for attempt in $(seq 1 30); do
    http_status=$(curl -q --noproxy '*' --connect-timeout 2 --max-time 3 -sS -o "$corps" -w '%{http_code}' "$url" 2>/dev/null) || http_status=000
    if [[ "$http_status" == 200 ]] && grep -Eq '^web[12]: Number of visits is: [0-9]+$' "$corps"; then
        exit 0
    fi
    if [[ "$attempt" -lt 30 ]]; then sleep 3; fi
done

exit 1

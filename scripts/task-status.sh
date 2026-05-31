#!/usr/bin/env bash
set -euo pipefail

task_export() {
    local output
    if output=$(task rc.verbose=nothing rc.confirmation=off "$@" export 2>/dev/null); then
        printf '%s\n' "$output"
    else
        printf '[]\n'
    fi
}

active_json="$(task_export +ACTIVE)"
active_count="$(jq 'length' <<< "$active_json")"

if (( active_count == 0 )); then
    exit 0
fi

IFS=$'\t' read -r task_id description start extra_count < <(
    jq -r '
        sort_by(.start // "")
        | [
            (.[0].id | tostring),
            .[0].description,
            (.[0].start // ""),
            ((length - 1) | tostring)
        ]
        | @tsv
    ' <<< "$active_json"
)

if [[ -z "$start" ]]; then
    elapsed=""
else
    elapsed="$(
        python3 - "$start" <<'PY'
from datetime import datetime, timezone
import sys

start = datetime.strptime(sys.argv[1], "%Y%m%dT%H%M%SZ").replace(tzinfo=timezone.utc)
elapsed = int((datetime.now(timezone.utc) - start).total_seconds())
hours, remainder = divmod(max(elapsed, 0), 3600)
minutes, seconds = divmod(remainder, 60)
print(f"{hours}:{minutes:02d}:{seconds:02d}")
PY
    )"
fi

if (( ${#description} > 40 )); then
    description="${description:0:37}..."
fi

printf '#%s %s' "$task_id" "$description"

if (( extra_count > 0 )); then
    printf ' +%s' "$extra_count"
fi

if [[ -n "$elapsed" ]]; then
    printf ' %s' "$elapsed"
fi

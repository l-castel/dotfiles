#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$SCRIPT_DIR/skim-themes.sh"

task_export() {
    local output
    if output=$(task rc.verbose=nothing rc.confirmation=off "$@" export 2>/dev/null); then
        printf '%s\n' "$output"
    else
        printf '[]\n'
    fi
}

stop_task_ids() {
    local task_id
    for task_id in "$@"; do
        [[ -n "$task_id" ]] || continue
        task rc.verbose=nothing rc.confirmation=off "$task_id" stop >/dev/null 2>&1 || true
    done
}

active_json="$(task_export +ACTIVE)"
pending_json="$(task_export status:pending)"

mapfile -t active_ids < <(jq -r '.[].id' <<< "$active_json")
active_count="${#active_ids[@]}"
pending_count="$(jq 'length' <<< "$pending_json")"

tmux set -g status-right '#(~/.config/scripts/task-status.sh)' >/dev/null 2>&1 || true

if (( pending_count == 0 && active_count == 0 )); then
    tmux display-message "No pending tasks"
    exit 0
fi

header="enter:start or switch"
if (( active_count > 0 )); then
    active_summary="$(jq -r '
        if length == 1 then
            "#\(.[] .id) \(.[] .description)"
        else
            "\(length) active tasks"
        end
    ' <<< "$active_json")"
    header="$header | select active task again to stop | active: $active_summary"
else
    header="$header | no active task"
fi

rows="$(
    jq -r --argjson active "$active_json" '
        ($active | map(.id)) as $active_ids
        | (
            if ($active | length) == 0 then
                []
            elif ($active | length) == 1 then
                [[
                    "stop",
                    "!",
                    "STOP",
                    ($active[0].project // "-"),
                    (($active[0].tags // []) | join(",")),
                    "Stop active: #\($active[0].id) \($active[0].description)"
                ]]
            else
                [[
                    "stop",
                    "!",
                    "STOP",
                    "-",
                    "-",
                    "Stop all active tasks (\($active | length))"
                ]]
            end
        )
        + (
            sort_by(-(.urgency // 0), .id)
            | map(
                .id as $id
                | [
                    "task",
                    (if ($active_ids | index($id)) != null then "*" else " " end),
                    ($id | tostring),
                    (.project // "-"),
                    ((.tags // []) | join(",")),
                    .description
                ]
            )
        )
        | .[]
        | @tsv
    ' <<< "$pending_json"
)"

selection="$(
    printf '%s\n' "$rows" \
        | sk "${SKIM_THEME_TASK[@]}" \
            --delimiter=$'\t' \
            --with-nth 2,3,4,5,6 \
            --nth 2,3,4,5,6 \
            --header "$header" \
            --bind 'q:abort'
)"

[[ -n "$selection" ]] || exit 0

IFS=$'\t' read -r action marker task_id project tags description <<< "$selection"

case "$action" in
    stop)
        stop_task_ids "${active_ids[@]}"
        tmux display-message "Stopped active task"
        ;;
    task)
        if printf '%s\n' "${active_ids[@]}" | rg -qx "$task_id"; then
            stop_task_ids "$task_id"
            tmux display-message "Stopped task #$task_id"
            exit 0
        fi

        stop_task_ids "${active_ids[@]}"
        task rc.verbose=nothing rc.confirmation=off "$task_id" start >/dev/null 2>&1
        tmux display-message "Started task #$task_id: $description"
        ;;
esac

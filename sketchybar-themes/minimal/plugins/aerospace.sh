#!/opt/homebrew/bin/bash
source "$CONFIG_DIR/colors.sh"
source "$CONFIG_DIR/settings.sh"

if [ "$SENDER" = "aerospace_workspace_change" ] && [ -n "$FOCUSED_WORKSPACE" ]; then
  focused="$FOCUSED_WORKSPACE"
else
  focused="$(aerospace list-workspaces --focused 2>/dev/null)"
fi
occupied=" $(aerospace list-windows --all --format '%{workspace}' 2>/dev/null | sort -u | tr '\n' ' ') "

args=()
while IFS='|' read -r ws monitor; do
  [[ "$ws" =~ ^([1-9]|10)$ ]] || continue
  if [ "$ws" = "$focused" ]; then
    args+=(--set "space.$ws" drawing=on display="$monitor" label="[ $ws ]" label.color="$ACCENT")
  elif [[ "$occupied" == *" $ws "* ]]; then
    args+=(--set "space.$ws" drawing=on display="$monitor" label="  $ws  " label.color="$TEXT")
  else
    args+=(--set "space.$ws" drawing=off)
  fi
done < <(aerospace list-workspaces --all --format '%{workspace}|%{monitor-appkit-nsscreen-screens-id}' 2>/dev/null)

sketchybar "${args[@]}"

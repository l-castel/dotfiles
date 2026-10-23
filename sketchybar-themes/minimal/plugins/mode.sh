#!/opt/homebrew/bin/bash
if [ -z "$MODE" ] || [ "$MODE" = "main" ]; then
  sketchybar --set "$NAME" drawing=off
else
  sketchybar --set "$NAME" drawing=on label="[ $(tr '[:lower:]' '[:upper:]' <<<"$MODE") ]"
fi

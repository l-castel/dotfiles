#!/opt/homebrew/bin/bash
source "$CONFIG_DIR/helpers/icon_map.sh"
app="${INFO:-$(aerospace list-windows --focused --format '%{app-name}' 2>/dev/null)}"
[ -z "$app" ] && app="Finder"
__icon_map "$app"
sketchybar --set "$NAME" icon="$icon_result" label="$app"

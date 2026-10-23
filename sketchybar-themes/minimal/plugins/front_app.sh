#!/opt/homebrew/bin/bash
app="${INFO:-$(aerospace list-windows --focused --format '%{app-name}' 2>/dev/null)}"
[ -z "$app" ] && app="Finder"
sketchybar --set "$NAME" label="$(tr '[:lower:]' '[:upper:]' <<<"$app")"

#!/opt/homebrew/bin/bash
source "$CONFIG_DIR/colors.sh"
source "$CONFIG_DIR/settings.sh"
info="$(pmset -g batt)"
pct="$(grep -Eo '[0-9]+%' <<<"$info" | head -n1 | tr -d '%')"
[ -z "$pct" ] && { sketchybar --set "$NAME" drawing=off; exit 0; }
plug=""; color="$TEXT"
grep -q "AC Power" <<<"$info" && plug="+"
[ "$pct" -le 15 ] && [ -z "$plug" ] && color="$WARN"
sketchybar --set "$NAME" drawing=on label="[ BAT: ${pct}%${plug} ]" label.color="$color"

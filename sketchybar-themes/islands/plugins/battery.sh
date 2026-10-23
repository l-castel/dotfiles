#!/opt/homebrew/bin/bash
source "$CONFIG_DIR/colors.sh"
source "$CONFIG_DIR/icons.sh"

info="$(pmset -g batt)"
pct="$(grep -Eo '[0-9]+%' <<<"$info" | head -n1 | tr -d '%')"
[ -z "$pct" ] && { sketchybar --set "$NAME" drawing=off; exit 0; }

color="$ON_SURFACE"
if   [ "$pct" -ge 90 ]; then icon="$ICON_BAT_100"
elif [ "$pct" -ge 65 ]; then icon="$ICON_BAT_75"
elif [ "$pct" -ge 40 ]; then icon="$ICON_BAT_50"
elif [ "$pct" -ge 20 ]; then icon="$ICON_BAT_25"
elif [ "$pct" -ge 10 ]; then icon="$ICON_BAT_10"; color="$ERROR"
else                         icon="$ICON_BAT_0";  color="$ERROR"; fi

if grep -q "AC Power" <<<"$info"; then
  if grep -q "charging" <<<"$info" && ! grep -q "not charging" <<<"$info"; then icon="$ICON_BAT_CHARGING"
  else icon="$ICON_BAT_PLUGGED"; fi
  color="$PRIMARY"
fi

sketchybar --set "$NAME" drawing=on icon="$icon" icon.color="$color" label="${pct}%"

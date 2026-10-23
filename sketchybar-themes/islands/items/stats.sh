#!/opt/homebrew/bin/bash
# CPU + memory island. Click → btop in Ghostty.
sketchybar --add item mem right \
  --set mem \
    icon="$ICON_MEM" \
    icon.color="$TERTIARY" \
    icon.padding_left=4 \
    label.padding_right=12 \
    label.width=40 \
    click_script="/Applications/Ghostty.app/Contents/MacOS/ghostty -e btop >/dev/null 2>&1 &"

sketchybar --add item cpu right \
  --set cpu \
    update_freq=4 \
    icon="$ICON_CPU" \
    icon.color="$SECONDARY" \
    icon.padding_left="$PAD" \
    label.width=40 \
    script="$PLUGIN_DIR/stats.sh" \
    click_script="/Applications/Ghostty.app/Contents/MacOS/ghostty -e btop >/dev/null 2>&1 &"

sketchybar --add bracket stats cpu mem \
  --set stats "${ISLAND[@]}"

gap gap.stats right

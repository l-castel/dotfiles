#!/opt/homebrew/bin/bash
# AeroSpace binding-mode indicator (only visible outside "main")
sketchybar --add item mode left \
  --set mode \
    drawing=off \
    updates=on \
    icon="󰌌" \
    icon.color="$ON_TERTIARY" \
    icon.padding_left=10 \
    label.color="$ON_TERTIARY" \
    label.padding_right=10 \
    "${ISLAND[@]}" \
    background.color="$TERTIARY" \
    background.border_width=0 \
    padding_right="$GAP" \
    script="$PLUGIN_DIR/mode.sh" \
  --subscribe mode aerospace_mode

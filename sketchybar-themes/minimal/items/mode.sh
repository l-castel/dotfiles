#!/opt/homebrew/bin/bash
# AeroSpace binding mode — "[ SERVICE ]", only outside main mode
sketchybar --add item mode left \
  --set mode drawing=off updates=on label.color="$ACCENT" \
    script="$PLUGIN_DIR/mode.sh" \
  --subscribe mode aerospace_mode

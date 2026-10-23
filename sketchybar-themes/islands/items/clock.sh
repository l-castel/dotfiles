#!/opt/homebrew/bin/bash
# Clock — click for a calendar popup
sketchybar --add item clock right \
  --set clock \
    "${ISLAND[@]}" \
    update_freq=15 \
    icon="$ICON_CLOCK" \
    icon.color="$PRIMARY" \
    icon.padding_left="$PAD" \
    label.padding_right=12 \
    popup.align=right \
    script="$PLUGIN_DIR/clock.sh" \
  --subscribe clock system_woke mouse.clicked mouse.entered mouse.exited mouse.exited.global

sketchybar --add item cal.header popup.clock \
  --set cal.header \
    icon="$ICON_CALENDAR" \
    icon.color="$PRIMARY" \
    icon.padding_left=14 \
    label.font="$FONT:Bold:13.0" \
    label.color="$PRIMARY" \
    label.padding_right=14 \
    background.height=34 \
    script="$PLUGIN_DIR/popup_member.sh clock" \
  --subscribe cal.header mouse.entered mouse.exited

for i in 1 2 3 4 5 6 7; do
  sketchybar --add item cal.line.$i popup.clock \
    --set cal.line.$i \
      icon.drawing=off \
      label.font="$FONT:Medium:13.0" \
      label.color="$ON_SURFACE" \
      label.padding_left=18 \
      label.padding_right=18 \
      background.height=20 \
      script="$PLUGIN_DIR/popup_member.sh clock" \
    --subscribe cal.line.$i mouse.entered mouse.exited
done
sketchybar --set cal.line.1 label.color="$ON_SURFACE_VARIANT" \
           --set cal.line.7 background.height=26

gap gap.clock right

#!/opt/homebrew/bin/bash
# Control centre: theme, accent, wallpaper, keep-awake, bluetooth, screenshot, reload.
# Also watches for wallpaper / light-dark changes made elsewhere and recolours.
sketchybar --add item cc right \
  --set cc \
    "${ISLAND[@]}" \
    update_freq=30 \
    updates=on \
    icon="$ICON_CC" \
    icon.color="$PRIMARY" \
    icon.font="$FONT:Regular:16.0" \
    icon.padding_left=11 \
    icon.padding_right=11 \
    label.drawing=off \
    popup.align=right \
    script="$PLUGIN_DIR/control_center.sh" \
  --subscribe cc mouse.clicked mouse.entered mouse.exited mouse.exited.global system_woke

W="$CONFIG_DIR/scripts/wallpaper.sh"
popup_row cc.theme      cc "$ICON_THEME"      "Toggle light / dark"     "$W --toggle-theme"
popup_row cc.accent     cc $'\U000F03D8'      "Accent: auto"            "$PLUGIN_DIR/control_center.sh accent"
popup_row cc.wallpaper  cc "$ICON_WALLPAPER"  "Random wallpaper"        "$W --random"
popup_row cc.recolor    cc "$ICON_RELOAD"     "Recolour from wallpaper" "$W --current"
popup_row cc.awake      cc "$ICON_CC_AWAKE"   "Keep awake: off"         "$PLUGIN_DIR/control_center.sh awake"
popup_row cc.bluetooth  cc "$ICON_BT"         "Bluetooth"               "$PLUGIN_DIR/control_center.sh bluetooth"
popup_row cc.shot       cc "$ICON_SCREENSHOT" "Screenshot area → clipboard" "sleep 0.3; screencapture -ic"
popup_row cc.reload     cc "$ICON_RELOAD"     "Reload bar"              "sketchybar --reload"
popup_fit cc

gap gap.cc right

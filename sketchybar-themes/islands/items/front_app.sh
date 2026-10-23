#!/opt/homebrew/bin/bash
# Focused application (icon + name). Click: toggle floating for the window.
sketchybar --add item front_app left \
  --set front_app \
    "${ISLAND[@]}" \
    icon.font="$APP_FONT" \
    icon.color="$PRIMARY" \
    icon.padding_left="$PAD" \
    icon.padding_right=4 \
    icon.y_offset=-1 \
    label.padding_right=12 \
    label.max_chars=28 \
    script="$PLUGIN_DIR/front_app.sh" \
    click_script="aerospace layout floating tiling" \
  --subscribe front_app front_app_switched

gap gap.front_app left

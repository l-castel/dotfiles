#!/opt/homebrew/bin/bash
# Focused app, upper-case. Click: toggle floating / tiling.
sketchybar --add item front_app left \
  --set front_app label.max_chars=12 label.color="$TEXT_HI" \
    script="$PLUGIN_DIR/front_app.sh" \
    click_script="aerospace layout floating tiling" \
  --subscribe front_app front_app_switched

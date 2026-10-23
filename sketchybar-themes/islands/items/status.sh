#!/opt/homebrew/bin/bash
# Status island: battery · volume · network  (right → left)

# ── Battery ───────────────────────────────────────────────────
sketchybar --add item battery right \
  --set battery \
    update_freq=120 \
    icon.padding_left=4 \
    icon.padding_right=4 \
    label.padding_right=12 \
    script="$PLUGIN_DIR/battery.sh" \
    click_script="open 'x-apple.systempreferences:com.apple.Battery-Settings.extension'" \
  --subscribe battery power_source_change system_woke

# ── Volume (scroll to change, click = slider + outputs, right click = mute)
sketchybar --add item volume right \
  --set volume \
    icon.padding_left=6 \
    label.padding_right=6 \
    popup.align=right \
    script="$PLUGIN_DIR/volume.sh" \
  --subscribe volume volume_change mouse.clicked mouse.scrolled mouse.entered mouse.exited mouse.exited.global

sketchybar --add slider volume.slider popup.volume 200 \
  --set volume.slider \
    slider.highlight_color="$PRIMARY" \
    slider.background.height=6 \
    slider.background.corner_radius=3 \
    slider.background.color="$SURFACE_CONTAINER_HIGHEST" \
    slider.knob="●" \
    slider.knob.font="$FONT:Regular:18.0" \
    slider.knob.color="$PRIMARY" \
    slider.knob.drawing=on \
    icon.drawing=off \
    label.drawing=off \
    padding_left=12 \
    padding_right=12 \
    background.height=34 \
    script="$PLUGIN_DIR/volume.sh" \
  --subscribe volume.slider mouse.clicked mouse.entered mouse.exited

# ── Network (Wi-Fi + Tailscale) ───────────────────────────────
sketchybar --add item wifi right \
  --set wifi \
    update_freq=60 \
    icon.padding_left="$PAD" \
    icon.padding_right=6 \
    label.drawing=off \
    popup.align=right \
    script="$PLUGIN_DIR/wifi.sh" \
  --subscribe wifi wifi_change system_woke mouse.clicked mouse.entered mouse.exited mouse.exited.global

sketchybar --add bracket status battery volume wifi \
  --set status "${ISLAND[@]}"

gap gap.status right

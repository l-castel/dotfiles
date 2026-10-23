#!/opt/homebrew/bin/bash
# [ BAT: 14% ] [ WIFI: YES ]   (added right → left)

sketchybar --add item wifi right \
  --set wifi update_freq=60 popup.align=right script="$PLUGIN_DIR/wifi.sh" \
  --subscribe wifi wifi_change system_woke mouse.clicked mouse.entered mouse.exited mouse.exited.global

sketchybar --add item battery right \
  --set battery update_freq=120 script="$PLUGIN_DIR/battery.sh" \
    click_script="open 'x-apple.systempreferences:com.apple.Battery-Settings.extension'" \
  --subscribe battery power_source_change system_woke

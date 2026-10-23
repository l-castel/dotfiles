#!/opt/homebrew/bin/bash
# [ TIME: 22:15 ] — click for a Monday-first calendar
sketchybar --add item clock right \
  --set clock update_freq=15 label.color="$TEXT" popup.align=right \
    script="$PLUGIN_DIR/clock.sh" \
  --subscribe clock system_woke mouse.clicked mouse.entered mouse.exited mouse.exited.global

popup_text clock.cal.head clock "-" "$TEXT_HI"
for i in 1 2 3 4 5 6 7; do popup_text clock.cal.$i clock "-"; done
sketchybar --set clock.cal.1 label.color="$LINE"

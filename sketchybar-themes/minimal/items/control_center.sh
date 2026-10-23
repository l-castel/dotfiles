#!/opt/homebrew/bin/bash
# Brand text — click: system menu + control centre (ctrl-alt-c opens it too).
# Also watches for wallpaper / light-dark changes and recolours.
sketchybar --add item cc left \
  --set cc \
    label="$BRAND" \
    label.color="$TEXT_HI" \
    update_freq=30 \
    updates=on \
    popup.align=left \
    script="$PLUGIN_DIR/control_center.sh" \
  --subscribe cc mouse.clicked mouse.entered mouse.exited mouse.exited.global system_woke

W="$CONFIG_DIR/scripts/wallpaper.sh"
P="$PLUGIN_DIR/control_center.sh"
popup_row  cc.about    cc "ABOUT THIS MAC"   "open -a 'System Information'"
popup_row  cc.settings cc "SYSTEM SETTINGS"  "open -a 'System Settings'"
popup_row  cc.activity cc "ACTIVITY MONITOR" "open -a 'Activity Monitor'"
popup_row  cc.btop     cc "BTOP"             "/Applications/Ghostty.app/Contents/MacOS/ghostty -e btop >/dev/null 2>&1 &"
popup_text cc.div1     cc "--------------"  "$LINE"
popup_row  cc.theme    cc "LIGHT / DARK"     "$W --toggle-theme"
popup_row  cc.wall     cc "RANDOM WALLPAPER" "$W --random"
popup_row  cc.recolor  cc "RECOLOUR"         "$W --current"
popup_row  cc.awake    cc "KEEP AWAKE: OFF"  "$P awake"
popup_row  cc.bt       cc "BLUETOOTH: ON"    "$P bluetooth"
popup_row  cc.shot     cc "SCREENSHOT AREA"  "sleep 0.3; screencapture -ic"
popup_row  cc.reload   cc "RELOAD BAR"       "sketchybar --reload"
popup_text cc.div2     cc "--------------"  "$LINE"
popup_row  cc.lock     cc "LOCK"             "pmset displaysleepnow"
popup_row  cc.sleep    cc "SLEEP"            "pmset sleepnow"
popup_row  cc.logout   cc "LOG OUT..."       "osascript -e 'tell app \"loginwindow\" to «event aevtrlgo»'"
popup_row  cc.restart  cc "RESTART..."       "osascript -e 'tell app \"loginwindow\" to «event aevtrrst»'"
popup_row  cc.shutdown cc "SHUT DOWN..."     "osascript -e 'tell app \"loginwindow\" to «event aevtrsdn»'"
popup_fit cc

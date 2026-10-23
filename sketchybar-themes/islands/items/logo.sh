#!/opt/homebrew/bin/bash
# Apple / launcher pill with a system menu
sketchybar --add item logo left \
  --set logo \
    "${ISLAND[@]}" \
    width="$ITEM_HEIGHT" \
    icon="$ICON_APPLE" \
    icon.font="$FONT:Regular:18.0" \
    icon.color="$ON_PRIMARY" \
    icon.width="$ITEM_HEIGHT" \
    icon.align=center \
    icon.padding_left=0 \
    icon.padding_right=0 \
    icon.y_offset=1 \
    label.drawing=off \
    background.color="$PRIMARY" \
    background.border_width=0 \
    script="$PLUGIN_DIR/logo.sh" \
  --subscribe logo mouse.clicked mouse.entered mouse.exited mouse.exited.global

popup_row logo.about    logo "$ICON_INFO"     "About this Mac"   "open -a 'System Information'"
popup_row logo.settings logo "$ICON_SETTINGS" "System Settings"  "open -a 'System Settings'"
popup_row logo.activity logo "$ICON_ACTIVITY" "Activity Monitor" "open -a 'Activity Monitor'"
popup_row logo.btop     logo "$ICON_TERMINAL" "btop"             "/Applications/Ghostty.app/Contents/MacOS/ghostty -e btop >/dev/null 2>&1 &"
popup_row logo.lock     logo "$ICON_LOCK"     "Lock screen"      "pmset displaysleepnow"
popup_row logo.sleep    logo "$ICON_SLEEP"    "Sleep"            "pmset sleepnow"
popup_row logo.logout   logo "$ICON_LOGOUT"   "Log out…"         "osascript -e 'tell app \"loginwindow\" to «event aevtrlgo»'"
popup_row logo.restart  logo "$ICON_RESTART"  "Restart…"         "osascript -e 'tell app \"loginwindow\" to «event aevtrrst»'"
popup_row logo.shutdown logo "$ICON_POWER"    "Shut down…"       "osascript -e 'tell app \"loginwindow\" to «event aevtrsdn»'"
sketchybar --set logo.shutdown icon.color="$ERROR"
popup_fit logo

gap gap.logo left

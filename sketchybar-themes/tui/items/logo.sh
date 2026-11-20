#!/opt/homebrew/bin/bash
# Launcher: a pixel-art vintage laptop (laptop.txt, # = ink) in the accent, with a system menu.
# The image is drawn once per colour: 1 pixel = 1pt, at 2× for Retina.
LAPTOP="$STATE_DIR/laptop.${ACCENT#0xff}.png"
if [ ! -f "$LAPTOP" ]; then
  art="$CONFIG_DIR/laptop.txt"
  { echo P1; echo "$(head -1 "$art" | tr -d '\n' | wc -c) $(wc -l < "$art")"; tr '#.' '10' < "$art" | sed 's/./& /g'; } |
    magick pbm:- -scale 200% -fill "#${ACCENT#0xff}" -opaque black -transparent white "$LAPTOP"
fi

sketchybar --add item logo left \
  --set logo \
    "${ISLAND[@]}" \
    icon.drawing=off \
    label.drawing=off \
    background.image="$LAPTOP" \
    background.image.scale=0.5 \
    background.image.drawing=on \
    background.image.padding_left=10 \
    width=40 \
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

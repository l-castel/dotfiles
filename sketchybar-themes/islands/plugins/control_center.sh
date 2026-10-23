#!/opt/homebrew/bin/bash
CONFIG_DIR="${CONFIG_DIR:-$HOME/.config/sketchybar}"
source "$CONFIG_DIR/colors.sh"
source "$CONFIG_DIR/icons.sh"
source "$CONFIG_DIR/settings.sh"
AWAKE_PID="$STATE_DIR/caffeinate.pid"

awake_on() { [ -f "$AWAKE_PID" ] && kill -0 "$(cat "$AWAKE_PID")" 2>/dev/null; }

refresh_rows() {
  if awake_on; then awake=(label="Keep awake: on" icon.color="$TERTIARY"); cc_icon="$ICON_CC_AWAKE"
  else              awake=(label="Keep awake: off" icon.color="$PRIMARY"); cc_icon="$ICON_CC"; fi
  if [ "$(blueutil -p 2>/dev/null)" = "1" ]; then bt=(label="Bluetooth: on" icon="$ICON_BT")
  else                                            bt=(label="Bluetooth: off" icon="$ICON_BT_OFF"); fi
  if [ "$SCHEME_MODE" = "dark" ]; then theme="Switch to light"; else theme="Switch to dark"; fi
  sketchybar --set cc.awake "${awake[@]}" --set cc.bluetooth "${bt[@]}" \
             --set cc.theme label="$theme" --set cc icon="$cc_icon"
}

# Direct actions (called from popup rows)
case "$1" in
  awake)
    if awake_on; then kill "$(cat "$AWAKE_PID")"; rm -f "$AWAKE_PID"
    else nohup caffeinate -dims >/dev/null 2>&1 & echo $! > "$AWAKE_PID"; fi
    refresh_rows; exit 0 ;;
  bluetooth)
    if [ "$(blueutil -p)" = "1" ]; then blueutil -p 0; else blueutil -p 1; fi
    refresh_rows; exit 0 ;;
esac

case "$SENDER" in
  mouse.clicked)
    refresh_rows
    sketchybar --set "$NAME" popup.drawing=toggle ;;
  mouse.entered|mouse.exited|mouse.exited.global)
    "$CONFIG_DIR/plugins/popup_member.sh"; exit 0 ;;
  *)
    # Watcher: recolour if the wallpaper or light/dark mode changed elsewhere
    refresh_rows
    wp="$(osascript -e 'tell application "System Events" to get picture of current desktop' 2>/dev/null)"
    if [ "$(defaults read -g AppleInterfaceStyle 2>/dev/null)" = "Dark" ]; then mode=dark; else mode=light; fi
    if [ -f "$wp" ] && { [ "$wp" != "$(cat "$STATE_DIR/wallpaper" 2>/dev/null)" ] || [ "$mode" != "$SCHEME_MODE" ]; }; then
      "$CONFIG_DIR/scripts/wallpaper.sh" --current >/dev/null 2>&1 &
    fi ;;
esac

#!/opt/homebrew/bin/bash
CONFIG_DIR="${CONFIG_DIR:-$HOME/.config/sketchybar}"
source "$CONFIG_DIR/colors.sh"
source "$CONFIG_DIR/settings.sh"
AWAKE_PID="$STATE_DIR/caffeinate.pid"

awake_on() { [ -f "$AWAKE_PID" ] && kill -0 "$(cat "$AWAKE_PID")" 2>/dev/null; }

refresh_rows() {
  local awake bt brand="$BRAND"
  if awake_on; then awake="KEEP AWAKE: ON"; brand="$BRAND*"; else awake="KEEP AWAKE: OFF"; fi
  if [ "$(blueutil -p 2>/dev/null)" = "1" ]; then bt="BLUETOOTH: ON"; else bt="BLUETOOTH: OFF"; fi
  printf '%s' "$awake" > "$STATE_DIR/rows/cc.awake"; printf '%s' "$bt" > "$STATE_DIR/rows/cc.bt"
  sketchybar --set cc.awake label="  $awake  " --set cc.bt label="  $bt  " --set cc label="$brand"
}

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
    refresh_rows; sketchybar --set "$NAME" popup.drawing=toggle ;;
  mouse.entered)
    sketchybar --set "$NAME" label.color="$ACCENT"; "$CONFIG_DIR/plugins/popup_member.sh" ;;
  mouse.exited|mouse.exited.global)
    sketchybar --set "$NAME" label.color="$TEXT_HI"; "$CONFIG_DIR/plugins/popup_member.sh" ;;
  *)
    refresh_rows
    wp="$(osascript -e 'tell application "System Events" to get picture of current desktop' 2>/dev/null)"
    if [ "$(defaults read -g AppleInterfaceStyle 2>/dev/null)" = "Dark" ]; then mode=dark; else mode=light; fi
    if [ -f "$wp" ] && { [ "$wp" != "$(cat "$STATE_DIR/wallpaper" 2>/dev/null)" ] || [ "$mode" != "$SCHEME_MODE" ]; }; then
      "$CONFIG_DIR/scripts/wallpaper.sh" --current >/dev/null 2>&1 &
    fi ;;
esac

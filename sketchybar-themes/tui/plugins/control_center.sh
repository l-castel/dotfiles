#!/opt/homebrew/bin/bash
CONFIG_DIR="${CONFIG_DIR:-$HOME/.config/sketchybar}"
source "$CONFIG_DIR/colors.sh"
source "$CONFIG_DIR/icons.sh"
source "$CONFIG_DIR/settings.sh"
AWAKE_PID="$STATE_DIR/caffeinate.pid"
ACCENT_FILE="$STATE_DIR/tui.accent"

# New accent: borders and the bar pick it up from palette.sh
recolour() {
  sketchybar --reload
  [ -x "$HOME/.config/borders/bordersrc" ] && pgrep -x borders >/dev/null && "$HOME/.config/borders/bordersrc"
}

awake_on() { [ -f "$AWAKE_PID" ] && kill -0 "$(cat "$AWAKE_PID")" 2>/dev/null; }

refresh_rows() {
  if awake_on; then awake=(label="Keep awake: on" icon.color="$TERTIARY"); cc_icon="$ICON_CC_AWAKE"
  else              awake=(label="Keep awake: off" icon.color="$PRIMARY"); cc_icon="$ICON_CC"; fi
  if [ "$(blueutil -p 2>/dev/null)" = "1" ]; then bt=(label="Bluetooth: on" icon="$ICON_BT")
  else                                            bt=(label="Bluetooth: off" icon="$ICON_BT_OFF"); fi
  if [ "$SCHEME_MODE" = "dark" ]; then theme="Switch to light"; else theme="Switch to dark"; fi
  choice="$(cat "$ACCENT_FILE" 2>/dev/null)"; choice="${choice:-auto}"
  if [ "$choice" = auto ]; then accent="Accent: auto ($ACCENT_NAME)"; else accent="Accent: $choice"; fi
  sketchybar --set cc.awake "${awake[@]}" --set cc.bluetooth "${bt[@]}" \
             --set cc.accent label="$accent" icon.color="$ACCENT" \
             --set cc.theme label="$theme" --set cc icon="$cc_icon"
}

# Direct actions (called from popup rows)
case "$1" in
  awake)
    if awake_on; then kill "$(cat "$AWAKE_PID")"; rm -f "$AWAKE_PID"
    else nohup caffeinate -dims >/dev/null 2>&1 & echo $! > "$AWAKE_PID"; fi
    refresh_rows; exit 0 ;;
  accent)
    # next of: auto (follow Exhale) → amber → … → mono → auto
    cur="$(cat "$ACCENT_FILE" 2>/dev/null)"; next="${TUI_ACCENTS[0]}"
    for i in "${!TUI_ACCENTS[@]}"; do
      [ "${TUI_ACCENTS[$i]}" = "${cur:-auto}" ] && next="${TUI_ACCENTS[$(( (i + 1) % ${#TUI_ACCENTS[@]} ))]}"
    done
    echo "$next" > "$ACCENT_FILE"
    recolour; exit 0 ;;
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
    # Watcher: recolour if the wallpaper, light/dark mode or Exhale's accent changed elsewhere
    refresh_rows
    if [ "$(cat "$ACCENT_FILE" 2>/dev/null || echo auto)" = auto ]; then
      exhale="$(defaults read com.lcastel.exhale accent 2>/dev/null)"
      [ -n "$exhale" ] && [ "$exhale" != "$ACCENT_NAME" ] && { recolour; exit 0; }
    fi
    wp="$(osascript -e 'tell application "System Events" to get picture of current desktop' 2>/dev/null)"
    if [ "$(defaults read -g AppleInterfaceStyle 2>/dev/null)" = "Dark" ]; then mode=dark; else mode=light; fi
    if [ -f "$wp" ] && { [ "$wp" != "$(cat "$STATE_DIR/wallpaper" 2>/dev/null)" ] || [ "$mode" != "$SCHEME_MODE" ]; }; then
      "$CONFIG_DIR/scripts/wallpaper.sh" --current >/dev/null 2>&1 &
    fi ;;
esac

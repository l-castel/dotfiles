#!/opt/homebrew/bin/bash
# Popup rows / buttons: instant hover highlight + popup auto-close bookkeeping
source "$CONFIG_DIR/colors.sh"
case "$SENDER" in
  mouse.entered) sketchybar --set "$NAME" background.color="$HOVER_BG" ;;
  mouse.exited)  sketchybar --set "$NAME" background.color="$TRANSPARENT" ;;
esac
"$CONFIG_DIR/plugins/popup_member.sh"

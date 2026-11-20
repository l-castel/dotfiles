#!/opt/homebrew/bin/bash
# Popup rows / buttons: on hover they become the apps' TUIButton
# (accent at 8 % with a 40 % accent border) + popup auto-close bookkeeping
source "$CONFIG_DIR/colors.sh"
case "$SENDER" in
  mouse.entered) sketchybar --set "$NAME" background.color="$(tint 14 "$ACCENT")" background.border_color="$(tint 66 "$ACCENT")" ;;
  mouse.exited)  sketchybar --set "$NAME" background.color="$TRANSPARENT" background.border_color="$TRANSPARENT" ;;
esac
"$CONFIG_DIR/plugins/popup_member.sh"

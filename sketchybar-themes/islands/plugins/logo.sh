#!/opt/homebrew/bin/bash
# Launcher circle: instant hover tone, click toggles the menu, auto-closes
source "$CONFIG_DIR/colors.sh"
case "$SENDER" in
  mouse.entered) sketchybar --set "$NAME" background.color="$PRIMARY_CONTAINER" icon.color="$ON_PRIMARY_CONTAINER" ;;
  mouse.exited)  sketchybar --set "$NAME" background.color="$PRIMARY" icon.color="$ON_PRIMARY" ;;
  mouse.clicked) sketchybar --set "$NAME" popup.drawing=toggle; exit 0 ;;
esac
"$CONFIG_DIR/plugins/popup_member.sh"

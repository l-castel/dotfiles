#!/opt/homebrew/bin/bash
# Launcher: accent outline + tint on hover (a TUIButton), click toggles the menu, auto-closes
source "$CONFIG_DIR/colors.sh"
case "$SENDER" in
  mouse.entered) sketchybar --set "$NAME" background.color="$(tint 14 "$ACCENT")" background.border_color="$(tint 66 "$ACCENT")" ;;
  mouse.exited)  sketchybar --set "$NAME" background.color="$ISLAND_BG" background.border_color="$ISLAND_BORDER" ;;
  mouse.clicked) sketchybar --set "$NAME" popup.drawing=toggle; exit 0 ;;
esac
"$CONFIG_DIR/plugins/popup_member.sh"

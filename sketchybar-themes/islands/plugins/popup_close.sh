#!/opt/homebrew/bin/bash
# Close an item's popup when the mouse leaves it; toggle on click.
case "$SENDER" in
  mouse.exited.global) sketchybar --set "$NAME" popup.drawing=off ;;
  mouse.clicked)       sketchybar --set "$NAME" popup.drawing=toggle ;;
esac

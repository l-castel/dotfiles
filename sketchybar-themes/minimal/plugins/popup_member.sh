#!/opt/homebrew/bin/bash
# Auto-close for popups.
# Owners and rows call this on mouse.exited. After a short delay we look at
# where the pointer actually is: if it's over neither the owner item nor any
# row of its popup, the popup closes. (Checking the real pointer position
# avoids races between the enter/exit events of different items.)
#   popup_member.sh [owner]   (owner defaults to the part of $NAME before the first ".")
OWNER="${1:-${NAME%%.*}}"
STATE="$HOME/.cache/sketchybar/popup.$OWNER"
DELAY=0.3
MARGIN=10   # forgiveness around the owner/popup, in points

case "$SENDER" in
  mouse.exited|mouse.exited.global) ;;
  *) exit 0 ;;
esac

token="$$.$RANDOM"
echo "$token" > "$STATE"
(
  sleep "$DELAY"
  # a newer exit event took over, or the popup is already closed
  [ "$(cat "$STATE" 2>/dev/null)" = "$token" ] || exit 0
  [ "$(sketchybar --query "$OWNER" | jq -r '.popup.drawing')" = "on" ] || exit 0

  read -r mx my < <(osascript -l JavaScript -e 'ObjC.import("AppKit");
    var p = $.NSEvent.mouseLocation;
    var h = $.NSScreen.screens.objectAtIndex(0).frame.size.height;
    Math.round(p.x) + " " + Math.round(h - p.y)')

  inside=0
  for item in "$OWNER" $(sketchybar --query "$OWNER" | jq -r '.popup.items[]?'); do
    if sketchybar --query "$item" | jq -e --argjson x "$mx" --argjson y "$my" --argjson m "$MARGIN" '
        [.bounding_rects[]? | select(
          $x >= .origin[0] - $m and $x <= .origin[0] + .size[0] + $m and
          $y >= .origin[1] - $m and $y <= .origin[1] + .size[1] + $m)] | length > 0' >/dev/null; then
      inside=1; break
    fi
  done

  [ "$inside" -eq 0 ] && sketchybar --set "$OWNER" popup.drawing=off
) >/dev/null 2>&1 &
disown

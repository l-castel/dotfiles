#!/opt/homebrew/bin/bash
source "$CONFIG_DIR/colors.sh"
source "$CONFIG_DIR/icons.sh"
STATE_DIR="$HOME/.cache/sketchybar"
COVER="$STATE_DIR/cover"

case "$SENDER" in
  mouse.clicked)
    if [ "$BUTTON" = "right" ]; then sketchybar --set "$NAME" popup.drawing=toggle
    else media-control toggle-play-pause; fi
    exit 0 ;;
  mouse.scrolled)
    if [ "${SCROLL_DELTA:-0}" -gt 0 ]; then media-control previous-track; else media-control next-track; fi
    exit 0 ;;
  mouse.entered|mouse.exited|mouse.exited.global)
    "$CONFIG_DIR/plugins/popup_member.sh"; exit 0 ;;
esac

json="$(media-control get 2>/dev/null)"
if [ -z "$json" ] || [ "$json" = "null" ]; then
  sketchybar --set "$NAME" drawing=off popup.drawing=off
  exit 0
fi

IFS=$'\t' read -r title artist playing < <(jq -r '[.title // "", .artist // "", (.playing // false | tostring)] | @tsv' <<<"$json")
[ -z "$title" ] && { sketchybar --set "$NAME" drawing=off; exit 0; }

label="$title"
[ -n "$artist" ] && label="$title · $artist"

if [ "$playing" = "true" ]; then
  icon="$ICON_MUSIC"; icon_color="$PRIMARY"; play_icon="$ICON_PAUSE"
else
  icon="$ICON_PAUSE"; icon_color="$ON_SURFACE_VARIANT"; play_icon="$ICON_PLAY"
fi

args=(--set "$NAME" drawing=on icon="$icon" icon.color="$icon_color" label="$label"
      --set media.play icon="$play_icon")

# Album art (only re-decoded when the track changes)
key="$title|$artist"
if [ "$key" != "$(cat "$STATE_DIR/cover.key" 2>/dev/null)" ]; then
  echo "$key" > "$STATE_DIR/cover.key"
  rm -f "$COVER".*
  if jq -e '.artworkData' <<<"$json" >/dev/null 2>&1; then
    jq -r '.artworkData' <<<"$json" | base64 -d > "$COVER.img" 2>/dev/null
    sips -s format png "$COVER.img" --out "$COVER.$(date +%s).png" >/dev/null 2>&1
  fi
fi
img="$(ls "$COVER".*.png 2>/dev/null | head -n1)"
if [ -n "$img" ]; then
  h="$(sips -g pixelHeight "$img" 2>/dev/null | awk '/pixelHeight/ {print $2}')"
  scale="$(awk -v h="${h:-600}" 'BEGIN {printf "%.3f", 64 / h}')"
  args+=(--set media.cover drawing=on background.image="$img" background.image.scale="$scale")
else
  args+=(--set media.cover drawing=off)
fi

sketchybar "${args[@]}"

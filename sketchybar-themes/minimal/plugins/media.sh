#!/opt/homebrew/bin/bash
# Media deck (left: REWIND · PAUSE · PLAY · SOURCE) + now-playing segment (right)
CONFIG_DIR="${CONFIG_DIR:-$HOME/.config/sketchybar}"
source "$CONFIG_DIR/colors.sh"
source "$CONFIG_DIR/settings.sh"
ITEMS=(mrew mpause mplay src now now.end)

info() { media-control get 2>/dev/null; }
open_source() {
  local b; b="$(info | jq -r '.bundleIdentifier // empty')"
  [ -n "$b" ] && open -b "$b"
}

[ "$1" = open ] && { open_source; exit 0; }

case "$SENDER" in
  mouse.clicked)
    case "$NAME" in
      mrew)   media-control previous-track ;;
      mpause) media-control pause ;;
      mplay)  media-control play ;;
      src)    open_source ;;
      now|now.end)
        if [ "$BUTTON" = right ]; then sketchybar --set now popup.drawing=toggle
        else media-control toggle-play-pause; fi ;;
    esac
    exit 0 ;;
  mouse.scrolled)
    if [ "${SCROLL_DELTA:-0}" -gt 0 ]; then media-control previous-track; else media-control next-track; fi
    exit 0 ;;
  mouse.entered|mouse.exited)
    # REWIND / SOURCE get hover brackets; PLAY / PAUSE brackets show state
    if [ "$NAME" = mrew ] || [ "$NAME" = src ]; then
      w="REWIND"; [ "$NAME" = src ] && w="SOURCE"
      if [ "$SENDER" = mouse.entered ]; then sketchybar --set "$NAME" label="[ $w ]" label.color="$TEXT_HI"
      else sketchybar --set "$NAME" label="  $w  " label.color="$TEXT"; fi
    fi
    [ "$NAME" = now ] && "$CONFIG_DIR/plugins/popup_member.sh" now
    exit 0 ;;
  mouse.exited.global)
    [ "$NAME" = now ] && "$CONFIG_DIR/plugins/popup_member.sh" now
    exit 0 ;;
esac

# media_update / startup: only one item does the work
[ "$NAME" != mrew ] && [ "$SENDER" != forced ] && exit 0

json="$(info)"
off=(); for i in "${ITEMS[@]}"; do off+=(--set "$i" drawing=off); done
if [ -z "$json" ] || [ "$json" = null ] || [ -z "$(jq -r '.title // empty' <<<"$json")" ]; then
  sketchybar "${off[@]}" --set now popup.drawing=off; exit 0
fi

# \x1f as separator: tabs are IFS whitespace, so empty fields (no album) would collapse
IFS=$'\x1f' read -r title artist album playing < <(jq -r '[.title // "", .artist // "", .album // "", (.playing // false | tostring)] | join("\u001f")' <<<"$json")
up() { tr '[:lower:]' '[:upper:]' <<<"$1"; }
now_text="$(up "$title")"; [ -n "$artist" ] && now_text="$now_text · $(up "$artist")"

if [ "$playing" = true ]; then
  st=(--set mplay label="[ PLAY ]" label.color="$ACCENT" --set mpause label="  PAUSE  " label.color="$TEXT"
      --set now label.color="$TEXT_HI" icon.color="$ACCENT")
else
  st=(--set mpause label="[ PAUSE ]" label.color="$ACCENT" --set mplay label="  PLAY  " label.color="$TEXT"
      --set now label.color="$TEXT" icon.color="$TEXT")
fi
on=(); for i in "${ITEMS[@]}"; do on+=(--set "$i" drawing=on); done
# popup as wide as the longest line (max 40 chars, min "OPEN SOURCE")
n=15; for t in "$title" "$artist" "$album"; do (( ${#t} + 4 > n )) && n=$(( ${#t} + 4 )); done; (( n > 44 )) && n=44
w=$(( (n * CHAR_W) / 10 + 24 ))
sketchybar "${on[@]}" "${st[@]}" \
  --set now label="$now_text" \
  --set now.title  label="  $(up "$title" | cut -c1-40)  " width=$w \
  --set now.artist label="  $(up "${artist:-unknown artist}" | cut -c1-40)  " width=$w \
  --set now.album  label="  $(up "${album:-no album}" | cut -c1-40)  " width=$w \
  --set now.next width=$w --set now.back width=$w --set now.open width=$w

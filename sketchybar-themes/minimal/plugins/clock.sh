#!/opt/homebrew/bin/bash
CONFIG_DIR="${CONFIG_DIR:-$HOME/.config/sketchybar}"
source "$CONFIG_DIR/colors.sh"
source "$CONFIG_DIR/settings.sh"

case "$SENDER" in
  mouse.entered|mouse.exited|mouse.exited.global)
    "$CONFIG_DIR/plugins/popup_member.sh" clock; exit 0 ;;
  mouse.clicked)
    today=$((10#$(date +%d)))
    first=$(date -j -f "%Y-%m-%d" "$(date +%Y-%m)-01" +%u)
    days=$((10#$(date -j -v1d -v+1m -v-1d +%d)))
    lines=(" MO  TU  WE  TH  FR  SA  SU ")
    row=""; col=1
    for ((c = 1; c < first; c++)); do row+="    "; col=$((col+1)); done
    for ((d = 1; d <= days; d++)); do
      if [ $d -eq $today ]; then row+="$(printf '[%2d]' $d)"; else row+="$(printf ' %2d ' $d)"; fi
      if [ $col -eq 7 ]; then lines+=("$row"); row=""; col=1; else col=$((col+1)); fi
    done
    [ -n "$row" ] && lines+=("$(printf '%-28s' "$row")")
    w=$(( (32 * CHAR_W) / 10 + 24 ))
    args=(--set clock.cal.head label="  $(date '+%A %-d %B %Y' | tr '[:lower:]' '[:upper:]')  " width=$w)
    for i in 1 2 3 4 5 6 7; do
      l="${lines[$((i-1))]}"
      if [ -n "$l" ]; then args+=(--set clock.cal.$i drawing=on label="  $l  " width=$w)
      else args+=(--set clock.cal.$i drawing=off); fi
    done
    sketchybar "${args[@]}" --set "$NAME" popup.drawing=toggle
    exit 0 ;;
esac

sketchybar --set "$NAME" label="[ TIME: $(date '+%H:%M') ]"

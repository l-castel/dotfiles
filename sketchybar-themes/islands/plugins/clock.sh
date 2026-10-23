#!/opt/homebrew/bin/bash
# Clock label + Monday-first month calendar popup (today marked ‹dd›)
case "$SENDER" in
  mouse.entered|mouse.exited|mouse.exited.global)
    "$CONFIG_DIR/plugins/popup_member.sh"; exit 0 ;;
  mouse.clicked)
    today=$((10#$(date +%d)))
    first_dow=$(date -j -f "%Y-%m-%d" "$(date +%Y-%m)-01" +%u)   # 1 = Monday
    days=$((10#$(date -j -v1d -v+1m -v-1d +%d)))

    lines=(" Mo  Tu  We  Th  Fr  Sa  Su ")
    row=""; col=1
    for ((c = 1; c < first_dow; c++)); do row+="    "; col=$((col+1)); done
    for ((d = 1; d <= days; d++)); do
      if [ $d -eq $today ]; then row+="$(printf '‹%2d›' $d)"
      else row+="$(printf ' %2d ' $d)"; fi
      if [ $col -eq 7 ]; then lines+=("$row"); row=""; col=1; else col=$((col+1)); fi
    done
    [ -n "$row" ] && lines+=("$row")

    args=(--set cal.header label="$(date '+%A, %-d %B %Y')")
    for i in 1 2 3 4 5 6 7; do
      if [ -n "${lines[$((i-1))]}" ]; then args+=(--set cal.line.$i drawing=on label="${lines[$((i-1))]}")
      else args+=(--set cal.line.$i drawing=off); fi
    done
    sketchybar "${args[@]}" --set "$NAME" popup.drawing=toggle
    exit 0 ;;
esac

sketchybar --set "$NAME" label="$(date '+%a %-d %b  %H:%M')"

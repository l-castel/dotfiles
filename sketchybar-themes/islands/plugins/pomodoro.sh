#!/opt/homebrew/bin/bash
# Pomodoro timer pill.
#   left click : start / pause / resume        right click : menu
#   scroll     : ±1 min on the running timer   ctrl-alt-p  : start / pause (AeroSpace)
# CLI: pomodoro.sh toggle | focus | short | long | skip | reset
export PATH="/opt/homebrew/bin:/usr/bin:/bin:/usr/sbin:/sbin"
CONFIG_DIR="${CONFIG_DIR:-$HOME/.config/sketchybar}"
source "$CONFIG_DIR/colors.sh"
source "$CONFIG_DIR/icons.sh"

# ── Durations (minutes) ──────────────────────────────────────
FOCUS_MIN=25
SHORT_MIN=5
LONG_MIN=15
LONG_EVERY=4          # long break after every 4th focus session

ITEM=pomo
STATE="$HOME/.cache/sketchybar/pomodoro.state"
mkdir -p "${STATE%/*}"

MODE=idle RUNNING=0 END=0 LEFT=0 DONE=0
[ -f "$STATE" ] && source "$STATE"
now=$(date +%s)

save() { printf 'MODE=%s\nRUNNING=%s\nEND=%s\nLEFT=%s\nDONE=%s\n' "$MODE" "$RUNNING" "$END" "$LEFT" "$DONE" > "$STATE"; }
minutes() { case "$1" in focus) echo "$FOCUS_MIN" ;; short) echo "$SHORT_MIN" ;; long) echo "$LONG_MIN" ;; esac; }
start() { MODE="$1"; RUNNING=1; END=$(( now + $(minutes "$1") * 60 )); LEFT=0; }
notify() { osascript -e "display notification \"$2\" with title \"$1\" sound name \"Glass\"" >/dev/null 2>&1 & }
next_break() { if (( DONE > 0 && DONE % LONG_EVERY == 0 )); then echo long; else echo short; fi; }

# Phase finished (or skipped): focus → break starts by itself, break → idle
advance() {
  if [ "$MODE" = focus ]; then
    [ "$1" = counted ] && DONE=$(( DONE + 1 ))
    local b; b="$(next_break)"
    [ "$1" = counted ] && notify "Focus done" "Take a $(minutes "$b")-minute break. Sessions so far: $DONE"
    start "$b"
  else
    [ "$1" = counted ] && notify "Break over" "Click the timer (or ctrl-alt-p) when you're ready to focus."
    MODE=idle; RUNNING=0; LEFT=0
  fi
}

toggle() {
  case "$MODE:$RUNNING" in
    idle:*) start focus ;;
    *:1)    LEFT=$(( END - now )); RUNNING=0 ;;
    *:0)    END=$(( now + LEFT )); RUNNING=1 ;;
  esac
}

render() {
  if [ "$MODE" = idle ]; then
    sketchybar --set "$ITEM" icon="$ICON_POMO" icon.color="$PRIMARY" \
                     icon.padding_right=11 label.drawing=off update_freq=0
    return
  fi
  local rem dots="" i color icon
  if [ "$RUNNING" = 1 ]; then rem=$(( END - now )); else rem=$LEFT; fi
  (( rem < 0 )) && rem=0
  for (( i = 1; i <= LONG_EVERY; i++ )); do
    if (( i <= DONE % LONG_EVERY || (DONE > 0 && DONE % LONG_EVERY == 0 && MODE != focus) )); then dots+="●"; else dots+="○"; fi
  done
  case "$MODE" in
    focus) color="$PRIMARY";  icon="$ICON_POMO" ;;
    *)     color="$TERTIARY"; icon="$ICON_POMO_BREAK" ;;
  esac
  local label_color="$color"
  # paused: pause glyph stays in the phase colour, the time dims
  [ "$RUNNING" = 0 ] && { icon="$ICON_PAUSE"; label_color="$ON_SURFACE_VARIANT"; }
  sketchybar --set "$ITEM" icon="$icon" icon.color="$color" icon.padding_right=4 \
                   label="$(printf '%02d:%02d  %s' $(( rem / 60 )) $(( rem % 60 )) "$dots")" \
                   label.color="$label_color" label.drawing=on \
                   update_freq="$([ "$RUNNING" = 1 ] && echo 1 || echo 0)"
}

# ── Commands (popup rows, AeroSpace binding, terminal) ─────────
case "${1:-}" in
  toggle)           toggle ;;
  focus|short|long) start "$1" ;;
  skip)             [ "$MODE" != idle ] && advance skipped ;;
  reset)            MODE=idle; RUNNING=0; LEFT=0; DONE=0 ;;
esac

# ── SketchyBar events ─────────────────────────────────────────
if [ -z "${1:-}" ]; then
  case "$SENDER" in
    mouse.clicked)
      if [ "$BUTTON" = right ]; then sketchybar --set "$ITEM" popup.drawing=toggle; exit 0; fi
      toggle ;;
    mouse.scrolled)
      if [ "$MODE" != idle ]; then
        d=$(( ${SCROLL_DELTA:-0} > 0 ? 60 : -60 ))
        if [ "$RUNNING" = 1 ]; then END=$(( END + d )); (( END < now + 1 )) && END=$(( now + 1 ))
        else LEFT=$(( LEFT + d )); (( LEFT < 1 )) && LEFT=1; fi
      fi ;;
    mouse.entered|mouse.exited|mouse.exited.global)
      "$CONFIG_DIR/plugins/popup_member.sh" "$ITEM"; exit 0 ;;
  esac
fi

# Timer ran out?
if [ "$MODE" != idle ] && [ "$RUNNING" = 1 ] && (( now >= END )); then advance counted; fi

save
render

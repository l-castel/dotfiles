#!/opt/homebrew/bin/bash
# Pomodoro pane, backed by the Exhale app and drawn like its timer panel (border tinted
# with the phase colour while running; time + segment bar inside). Exhale: Exhale keeps the timer, notifications and
# blocking; this only shows its state and sends it commands.
#   left click : start / pause / resume        right click : menu
#   scroll     : ±1 min on the running timer   ctrl-alt-p  : start / pause (AeroSpace)
# CLI: pomodoro.sh toggle | focus | short | long | skip | reset
export PATH="/opt/homebrew/bin:/usr/bin:/bin:/usr/sbin:/sbin"
CONFIG_DIR="${CONFIG_DIR:-$HOME/.config/sketchybar}"
source "$CONFIG_DIR/colors.sh"
source "$CONFIG_DIR/icons.sh"

ITEM=pomo
STATUS="$HOME/Library/Application Support/Exhale/status"

# Opens Exhale in the background if it isn't running; it sends exhale_update when done.
exhale() { open -g "exhale://$1"; }

# ── Commands (popup rows, AeroSpace binding, terminal) ─────────
case "${1:-}" in
  toggle|focus|short|long|skip) exhale "$1"; exit 0 ;;
  reset)                        exhale reset; exit 0 ;;
esac

# ── SketchyBar events ─────────────────────────────────────────
case "${SENDER:-}" in
  mouse.clicked)
    if [ "$BUTTON" = right ]; then sketchybar --set "$ITEM" popup.drawing=toggle; else exhale toggle; fi
    exit 0 ;;
  mouse.scrolled)
    exhale "add?seconds=$(( ${SCROLL_DELTA:-0} > 0 ? 60 : -60 ))"; exit 0 ;;
  mouse.entered|mouse.exited|mouse.exited.global)
    "$CONFIG_DIR/plugins/popup_member.sh" "$ITEM"; exit 0 ;;
esac

# ── Render (exhale_update, the 1s tick while running, startup) ─
STATE=off PHASE=focus END=0 LEFT=0 DONE=0 EVERY=4 FOCUS_MIN=25 SHORT_MIN=5 LONG_MIN=15
[ -f "$STATUS" ] && source "$STATUS"

# Keep the menu's durations in step with Exhale's settings.
if [ "${SENDER:-}" != routine ]; then
  sketchybar --set pomo.focus label="Focus · $FOCUS_MIN min" \
             --set pomo.short label="Short break · $SHORT_MIN min" \
             --set pomo.long  label="Long break · $LONG_MIN min"
fi

if [ "$STATE" = idle ] || [ "$STATE" = off ]; then
  sketchybar --set "$ITEM" icon="$ICON_POMO" icon.color="$ACCENT" \
                   icon.padding_right=11 label.drawing=off update_freq=0 \
                   background.border_color="$ISLAND_BORDER"
  exit 0
fi

if [ "$STATE" = running ]; then rem=$(( END - $(date +%s) )); else rem=$LEFT; fi
(( rem < 0 )) && rem=0
case "$PHASE" in
  focus) color="$ACCENT";    icon="$ICON_POMO";       total=$FOCUS_MIN ;;
  short) color="$REST";      icon="$ICON_POMO_BREAK"; total=$SHORT_MIN ;;
  *)     color="$LONG_REST"; icon="$ICON_POMO_BREAK"; total=$LONG_MIN ;;
esac
# Exhale's SegmentBar, in 8 cells
total=$(( total * 60 )); (( total < 1 )) && total=1
filled=$(( (total - rem) * 8 / total )); (( filled > 8 )) && filled=8
bar=""
for (( i = 0; i < 8; i++ )); do if (( i < filled )); then bar+="▰"; else bar+="▱"; fi; done

label_color="$ON_SURFACE" border="$(tint cc "$color")"
# paused: pause glyph stays in the phase colour, the rest dims (the panel goes inactive)
[ "$STATE" = paused ] && { icon="$ICON_PAUSE"; label_color="$ON_SURFACE_VARIANT"; border="$ISLAND_BORDER"; }
sketchybar --set "$ITEM" icon="$icon" icon.color="$color" icon.padding_right=4 \
                 label="$(printf '%02d:%02d %s' $(( rem / 60 )) $(( rem % 60 )) "$bar")" \
                 label.color="$label_color" label.drawing=on \
                 background.border_color="$border" \
                 update_freq="$([ "$STATE" = running ] && echo 1 || echo 0)"

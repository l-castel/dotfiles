#!/opt/homebrew/bin/bash
# Pomodoro pill — left click start/pause · right click menu · scroll ±1 min
P="$PLUGIN_DIR/pomodoro.sh"
sketchybar --add item pomo right \
  --set pomo \
    "${ISLAND[@]}" \
    updates=on \
    update_freq=0 \
    icon.padding_left=11 \
    label.padding_right=12 \
    label.drawing=off \
    popup.align=right \
    script="$P" \
  --subscribe pomo mouse.clicked mouse.scrolled mouse.entered mouse.exited mouse.exited.global system_woke

popup_row pomo.focus pomo "$ICON_POMO"       "Focus · 25 min"        "$P focus"
popup_row pomo.short pomo "$ICON_POMO_BREAK" "Short break · 5 min"   "$P short"
popup_row pomo.long  pomo "$ICON_POMO_BREAK" "Long break · 15 min"   "$P long"
popup_row pomo.skip  pomo "$ICON_NEXT"       "Skip to next phase"    "$P skip"
popup_row pomo.reset pomo "$ICON_RELOAD"     "Reset sessions"        "$P reset"
sketchybar --set pomo.short icon.color="$TERTIARY" --set pomo.long icon.color="$TERTIARY"
popup_fit pomo

gap gap.pomo right

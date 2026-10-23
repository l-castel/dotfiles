#!/opt/homebrew/bin/bash
# [ POMO ] / [ FOCUS: 24:13 ] — click start/pause · right-click menu · scroll ±1 min
P="$PLUGIN_DIR/pomodoro.sh"
sketchybar --add item pomo right \
  --set pomo updates=on update_freq=0 popup.align=right script="$P" \
  --subscribe pomo mouse.clicked mouse.scrolled mouse.entered mouse.exited mouse.exited.global system_woke

popup_text pomo.sessions pomo "SESSIONS: 0" "$TEXT_HI"
popup_row  pomo.focus    pomo "FOCUS 25 MIN"      "$P focus"
popup_row  pomo.short    pomo "SHORT BREAK 5 MIN" "$P short"
popup_row  pomo.long     pomo "LONG BREAK 15 MIN" "$P long"
popup_row  pomo.skip     pomo "SKIP PHASE"        "$P skip"
popup_row  pomo.reset    pomo "RESET SESSIONS"    "$P reset"
popup_fit pomo

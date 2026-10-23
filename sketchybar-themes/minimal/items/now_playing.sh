#!/opt/homebrew/bin/bash
# [ NOW: TITLE · ARTIST ]  — long titles scroll · click play/pause ·
# right-click full title + controls · scroll next / previous. Hidden when idle.
M="$PLUGIN_DIR/media.sh"
NOW_CHARS=12      # visible characters before the text starts scrolling

# added right → left: closing bracket first, then the text
sketchybar --add item now.end right \
  --set now.end drawing=off label="]" label.padding_left=2 script="$M" \
  --subscribe now.end mouse.clicked mouse.scrolled

sketchybar --add item now right \
  --set now drawing=off \
    icon.drawing=on icon="[ NOW:" icon.font="$LABEL_FONT" icon.color="$ACCENT" \
    icon.padding_left="$PAD" icon.padding_right=10 \
    label.max_chars="$NOW_CHARS" scroll_texts=on label.padding_left=0 label.padding_right=4 \
    popup.align=right script="$M" \
  --subscribe now mouse.clicked mouse.scrolled mouse.entered mouse.exited mouse.exited.global

popup_text now.title  now "-" "$TEXT_HI"
popup_text now.artist now "-"
popup_text now.album  now "-" "$LINE"
popup_row  now.next   now "NEXT TRACK"  "media-control next-track"
popup_row  now.back   now "BACK 15 SEC" "media-control go-back-fifteen-seconds"
popup_row  now.open   now "OPEN SOURCE" "$M open"

#!/opt/homebrew/bin/bash
# Now Playing (any app that reports to macOS Now Playing)
#   left click: play/pause · right click: cover + controls · scroll: next/prev
sketchybar --add item media left \
  --set media \
    drawing=off \
    updates=on \
    "${ISLAND[@]}" \
    icon="$ICON_MUSIC" \
    icon.color="$PRIMARY" \
    icon.padding_left="$PAD" \
    label.max_chars=34 \
    label.padding_right=12 \
    scroll_texts=on \
    popup.horizontal=on \
    popup.align=left \
    script="$PLUGIN_DIR/media.sh" \
  --subscribe media media_update mouse.clicked mouse.scrolled mouse.entered mouse.exited mouse.exited.global

sketchybar --add item media.cover popup.media \
  --set media.cover \
    icon.drawing=off \
    label.drawing=off \
    background.drawing=on \
    background.color="$TRANSPARENT" \
    background.image.corner_radius=10 \
    background.image.scale=0.15 \
    padding_left=8 \
    padding_right=6 \
    width=84 \
    script="$PLUGIN_DIR/popup_member.sh" \
  --subscribe media.cover mouse.entered mouse.exited

for btn in prev play next; do
  case $btn in
    prev) icon="$ICON_PREV"; cmd="media-control previous-track" ;;
    play) icon="$ICON_PLAY"; cmd="media-control toggle-play-pause" ;;
    next) icon="$ICON_NEXT"; cmd="media-control next-track" ;;
  esac
  sketchybar --add item media.$btn popup.media \
    --set media.$btn \
      icon="$icon" \
      icon.font="$FONT:Regular:20.0" \
      icon.color="$ON_SURFACE" \
      icon.padding_left=12 \
      icon.padding_right=12 \
      label.drawing=off \
      background.height=40 \
      background.corner_radius=20 \
      background.color="$TRANSPARENT" \
      click_script="$cmd" \
      script="$PLUGIN_DIR/hover.sh" \
    --subscribe media.$btn mouse.entered mouse.exited
done
sketchybar --set media.play background.color="$PRIMARY_CONTAINER" icon.color="$ON_PRIMARY_CONTAINER" script="$PLUGIN_DIR/popup_member.sh" \
           --set media.next padding_right=8

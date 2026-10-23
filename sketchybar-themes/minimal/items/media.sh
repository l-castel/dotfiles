#!/opt/homebrew/bin/bash
# Now Playing deck:  ┌ REWIND  [ PAUSE ]  PLAY  SOURCE ┐   (hidden when nothing plays)
#   REWIND previous track · PLAY / PAUSE (current state is bracketed) ·
#   SOURCE opens the playing app · scroll anywhere on it = next / previous
M="$PLUGIN_DIR/media.sh"
for it in mrew mpause mplay src; do
  sketchybar --add item "$it" left \
    --set "$it" drawing=off updates=on label.padding_left=4 label.padding_right=4 script="$M" \
    --subscribe "$it" mouse.clicked mouse.scrolled mouse.entered mouse.exited
done
sketchybar --set mrew label="  REWIND  " label.width="$(cw 10)" label.padding_left=8 \
           --set mpause label="  PAUSE  " label.width="$(cw 9)" \
           --set mplay label="  PLAY  " label.width="$(cw 8)" \
           --set src label="  SOURCE  " label.width="$(cw 10)" label.padding_right=8 \
           --subscribe mrew media_update

sketchybar --add bracket media mrew mpause mplay src \
  --set media background.drawing=on background.color="$TRANSPARENT" \
        background.border_color="$LINE" background.border_width=1 \
        background.corner_radius=0 background.height=24

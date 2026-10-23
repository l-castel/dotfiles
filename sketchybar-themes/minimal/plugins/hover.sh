#!/opt/homebrew/bin/bash
# Popup rows: "  LABEL  " ⇄ "[ LABEL ]" on hover (same width, no jitter).
# The plain label comes from the cache popup_row writes — querying the item while
# several hover events fire at once could return an empty label and blank the row.
source "$CONFIG_DIR/colors.sh"
source "$CONFIG_DIR/settings.sh"
case "$SENDER" in
  mouse.entered|mouse.exited)
    inner="$(cat "$HOME/.cache/sketchybar/rows/$NAME" 2>/dev/null)"
    if [ -n "$inner" ]; then
      if [ "$SENDER" = mouse.entered ]; then
        sketchybar --set "$NAME" label="[ $inner ]" label.color="$TEXT_HI"
      else
        sketchybar --set "$NAME" label="  $inner  " label.color="$TEXT"
      fi
    fi ;;
esac
"$CONFIG_DIR/plugins/popup_member.sh"

#!/opt/homebrew/bin/bash
source "$CONFIG_DIR/colors.sh"
source "$CONFIG_DIR/settings.sh"

set_volume() { osascript -e "set volume output volume $1"; }

if [ "$NAME" = "volume.slider" ]; then
  case "$SENDER" in
    mouse.clicked) set_volume "$PERCENTAGE" ;;
    *) "$CONFIG_DIR/plugins/popup_member.sh" volume ;;
  esac
  exit 0
fi

render_outputs() {
  sketchybar --remove '/volume\.out\..*/' >/dev/null 2>&1
  local current i=0 dev
  current="$(SwitchAudioSource -c -t output 2>/dev/null)"
  while IFS= read -r dev; do
    [ -z "$dev" ] && continue
    i=$((i+1))
    popup_row volume.out.$i volume "$(tr '[:lower:]' '[:upper:]' <<<"$dev")" "SwitchAudioSource -t output -s \"$dev\" >/dev/null"
    [ "$dev" = "$current" ] && sketchybar --set volume.out.$i label.color="$ACCENT"
  done < <(SwitchAudioSource -a -t output 2>/dev/null)
  popup_fit volume
}

case "$SENDER" in
  mouse.clicked)
    if [ "$BUTTON" = right ]; then
      osascript -e 'set volume output muted not (output muted of (get volume settings))'
    else
      render_outputs; sketchybar --set "$NAME" popup.drawing=toggle; exit 0
    fi ;;
  mouse.scrolled)
    cur="$(osascript -e 'output volume of (get volume settings)')"
    new=$(( cur + (SCROLL_DELTA > 0 ? 5 : -5) )); ((new < 0)) && new=0; ((new > 100)) && new=100
    set_volume "$new"; exit 0 ;;
  mouse.entered|mouse.exited|mouse.exited.global)
    "$CONFIG_DIR/plugins/popup_member.sh" volume; exit 0 ;;
esac

vol="$(osascript -e 'output volume of (get volume settings)')"
muted="$(osascript -e 'output muted of (get volume settings)')"
if [ "$muted" = "true" ]; then label="[ VOL: MUTE ]"; else label="[ VOL: ${vol}% ]"; fi
sketchybar --set "$NAME" label="$label" --set volume.slider slider.percentage="${vol:-0}"

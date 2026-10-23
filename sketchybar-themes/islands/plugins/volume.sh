#!/opt/homebrew/bin/bash
source "$CONFIG_DIR/colors.sh"
source "$CONFIG_DIR/icons.sh"
source "$CONFIG_DIR/settings.sh"

set_volume() { osascript -e "set volume output volume $1"; }

# Slider in the popup
if [ "$NAME" = "volume.slider" ]; then
  case "$SENDER" in
    mouse.clicked) set_volume "$PERCENTAGE" ;;
    *) "$CONFIG_DIR/plugins/popup_member.sh" volume ;;
  esac
  exit 0
fi

render_outputs() {
  sketchybar --remove '/volume\.out\..*/' >/dev/null 2>&1
  current="$(SwitchAudioSource -c -t output 2>/dev/null)"
  i=0
  while IFS= read -r dev; do
    [ -z "$dev" ] && continue
    i=$((i+1))
    case "$dev" in *[Hh]eadphone*|*AirPods*|*Buds*) ic="$ICON_HEADPHONES" ;; *) ic="$ICON_SPEAKER" ;; esac
    popup_row volume.out.$i volume "$ic" "$dev" "SwitchAudioSource -t output -s \"$dev\" >/dev/null"
    [ "$dev" = "$current" ] && sketchybar --set volume.out.$i icon.color="$PRIMARY" label.color="$PRIMARY"
  done < <(SwitchAudioSource -a -t output 2>/dev/null)
  popup_fit volume 224
}

case "$SENDER" in
  mouse.clicked)
    if [ "$BUTTON" = "right" ]; then
      osascript -e 'set volume output muted not (output muted of (get volume settings))'
      vol="$(osascript -e 'output volume of (get volume settings)')"
    else
      render_outputs
      sketchybar --set "$NAME" popup.drawing=toggle
      exit 0
    fi ;;
  mouse.scrolled)
    cur="$(osascript -e 'output volume of (get volume settings)')"
    new=$(( cur + (SCROLL_DELTA > 0 ? 5 : -5) )); ((new < 0)) && new=0; ((new > 100)) && new=100
    set_volume "$new"; exit 0 ;;   # volume_change will redraw
  mouse.entered|mouse.exited|mouse.exited.global)
    "$CONFIG_DIR/plugins/popup_member.sh"; exit 0 ;;
  volume_change) vol="$INFO" ;;
  *) vol="$(osascript -e 'output volume of (get volume settings)')" ;;
esac

muted="$(osascript -e 'output muted of (get volume settings)')"
vol="${vol:-0}"
if [ "$muted" = "true" ] || [ "$vol" -eq 0 ]; then icon="$ICON_VOL_MUTE"; color="$ON_SURFACE_VARIANT"
elif [ "$vol" -ge 60 ]; then icon="$ICON_VOL_HIGH"; color="$ON_SURFACE"
elif [ "$vol" -ge 25 ]; then icon="$ICON_VOL_MED";  color="$ON_SURFACE"
else                         icon="$ICON_VOL_LOW";  color="$ON_SURFACE"; fi

sketchybar --set "$NAME" icon="$icon" icon.color="$color" label="${vol}%" \
           --set volume.slider slider.percentage="$vol"

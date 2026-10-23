#!/opt/homebrew/bin/bash
# ── "minimal" theme: flat text bar, [ BRACKETS ] for state ─────────
export PATH="/opt/homebrew/bin:$HOME/.cargo/bin:/usr/local/bin:/usr/bin:/bin:/usr/sbin:/sbin"

BRAND="lolaOS"            # name shown at the far left (opens the system menu)

BAR_HEIGHT=37             # = the notch / menu-bar height on the built-in display
FONT="Departure Mono"
FONT_SIZE=13.0
LABEL_FONT="$FONT:Regular:$FONT_SIZE"
CHAR_W=81                 # glyph advance ×10 at 13pt (used to size labels/popups)
PAD=7                     # horizontal padding inside a segment

# Palette roles (all from the matugen colours, so they follow the wallpaper)
BAR_BG="$TRANSPARENT"           # bar itself is see-through
TEXT="$ON_SURFACE_VARIANT"
TEXT_HI="$ON_SURFACE"
ACCENT="$PRIMARY"
LINE="$OUTLINE"
WARN="$ERROR"
POPUP_BG="$SURFACE_CONTAINER_HIGHEST"
[ -n "$WALL_BG" ] && POPUP_BG="0xff${WALL_BG#\#}"   # flat wallpaper → popups use its exact colour

# The bar is transparent, so its text must contrast with the WALLPAPER, not the
# system mode: a light wallpaper in dark mode (or a dark one in light mode) would
# make it invisible. wallpaper.sh measures the strip under the bar; if it doesn't
# suit the palette's text, switch to the palette's inverse roles (made for this).
BAR_LUM="$(cat "$HOME/.cache/sketchybar/bar_bg_lum" 2>/dev/null)"
if [ -n "$BAR_LUM" ]; then
  light_bg=$(awk -v l="$BAR_LUM" 'BEGIN { print (l > 0.55) ? 1 : 0 }')
  dark_text=$([ "$SCHEME_MODE" = light ] && echo 1 || echo 0)
  if [ "$light_bg" != "$dark_text" ]; then
    TEXT_HI="$INVERSE_ON_SURFACE"
    TEXT="$OUTLINE_VARIANT"
    ACCENT="$INVERSE_PRIMARY"
    WARN="$ERROR_CONTAINER"
    [ -z "$WALL_BG" ] && POPUP_BG="$INVERSE_SURFACE"
  fi
fi

WALLPAPER_DIR="$HOME/.config/wallpapers"
STATE_DIR="$HOME/.cache/sketchybar"
mkdir -p "$STATE_DIR"

# Popup rows are written "  LABEL  "; hovering swaps the spaces for [ ]
POPUP_ROW=(
  label.font="$LABEL_FONT"
  label.color="$TEXT"
  label.padding_left=8
  label.padding_right=8
  background.height=24
  background.color="$TRANSPARENT"
  script="$HOME/.config/sketchybar/plugins/hover.sh"
)

declare -gA _POPUP_MAXLEN _POPUP_ROWS
_track() { local n=${#3}; (( n > ${_POPUP_MAXLEN[$1]:-0} )) && _POPUP_MAXLEN[$1]=$n; _POPUP_ROWS[$1]+="$2 "; }

# popup_row <name> <parent> <LABEL> <command>      clickable row
popup_row() {
  sketchybar --add item "$1" popup."$2" \
             --set "$1" "${POPUP_ROW[@]}" label="  $3  " \
                   click_script="sketchybar --set $2 popup.drawing=off; $4" \
             --subscribe "$1" mouse.entered mouse.exited
  _track "$2" "$1" "  $3  "
  # remember the plain label for hover.sh (it adds/removes the [ ] around it)
  mkdir -p "$STATE_DIR/rows" && printf '%s' "$3" > "$STATE_DIR/rows/$1"
}
# popup_text <name> <parent> <text> [color]        non-clickable line
popup_text() {
  sketchybar --add item "$1" popup."$2" \
             --set "$1" "${POPUP_ROW[@]}" label="  $3  " label.color="${4:-$TEXT}" \
                   script="$HOME/.config/sketchybar/plugins/popup_member.sh $2" \
             --subscribe "$1" mouse.entered mouse.exited
  _track "$2" "$1" "  $3  "
}
# popup_fit <parent>   give every row of a popup the same width
popup_fit() {
  local w=$(( (${_POPUP_MAXLEN[$1]:-0} * CHAR_W) / 10 + 24 )) args=() r
  for r in ${_POPUP_ROWS[$1]}; do args+=(--set "$r" width="$w"); done
  (( ${#args[@]} )) && sketchybar "${args[@]}"
  _POPUP_MAXLEN[$1]=0; _POPUP_ROWS[$1]=""
}

# sep <name> <left|right>   thin vertical rule between groups
sep() {
  sketchybar --add item "$1" "$2" --set "$1" padding_left=8 padding_right=8 \
    label=" " label.width=1 label.padding_left=0 label.padding_right=0 icon.drawing=off \
    background.drawing=on background.color="$LINE" background.height=22
}
# fixed width for a label of n characters (CoreText ignores trailing spaces,
# so "  PAUSE  " would otherwise be measured too short)
cw() { echo $(( ($1 * CHAR_W + 9) / 10 + 3 )); }
# gap <name> <left|right> [width]
gap() {
  sketchybar --add item "$1" "$2" --set "$1" width="${3:-6}" label.drawing=off icon.drawing=off background.drawing=off
}

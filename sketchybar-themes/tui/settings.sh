#!/opt/homebrew/bin/bash
# ── Layout & fonts ─────────────────────────────────────────────
export PATH="/opt/homebrew/bin:$HOME/.cargo/bin:/usr/local/bin:/usr/bin:/bin:/usr/sbin:/sbin"

BAR_HEIGHT=38
BAR_Y_OFFSET=5   # pane top sits 10pt from the screen edge (= AeroSpace gaps)
ITEM_HEIGHT=28
RADIUS=8      # Theme.radius in the apps
PAD=10        # inner padding of a pane
GAP=10        # space between panes (= AeroSpace inner gap)

FONT="JetBrainsMono Nerd Font"
LABEL_FONT="$FONT:Medium:12.5"
ICON_FONT="$FONT:Regular:15.0"
APP_FONT="sketchybar-app-font:Regular:14.0"
POPUP_FONT="$FONT:Regular:12.5"

WALLPAPER_DIR="$HOME/.config/wallpapers"
STATE_DIR="$HOME/.cache/sketchybar"
mkdir -p "$STATE_DIR"

# Reusable property bundles ------------------------------------
BLUR=24
BORDER_WIDTH=2

# A pane: an outline on frosted glass (the apps' Panel, without the slab)
ISLAND=(
  blur_radius="$BLUR"
  background.drawing=on
  background.color="$ISLAND_BG"
  background.border_color="$ISLAND_BORDER"
  background.border_width="$BORDER_WIDTH"
  background.corner_radius="$RADIUS"
  background.height="$ITEM_HEIGHT"
  background.shadow.drawing=off
)

# A row inside a popup menu (hover turns it into a TUIButton)
POPUP_ROW=(
  icon.font="$FONT:Regular:14.0"
  icon.color="$PRIMARY"
  icon.padding_left=12
  icon.padding_right=8
  icon.width=36
  label.font="$POPUP_FONT"
  label.color="$ON_SURFACE"
  label.padding_right=16
  background.height=30
  background.corner_radius=6
  background.color="$TRANSPARENT"
  background.border_width=1
  background.border_color="$TRANSPARENT"
  updates=on    # popup rows count as hidden under when_shown and miss mouse events
  script="$HOME/.config/sketchybar/plugins/hover.sh"
)

# Adds an invisible spacer between panes: gap <name> <left|right> [width]
gap() {
  sketchybar --add item "$1" "$2" --set "$1" width="${3:-$GAP}" icon.drawing=off label.drawing=off background.drawing=off
}

# Adds a clickable row to an item's popup:
#   popup_row <name> <parent> <icon> <label> <command>
# Rows of one popup are given a common width with popup_fit <parent>.
declare -gA _POPUP_MAXLEN _POPUP_ROWS
popup_row() {
  sketchybar --add item "$1" popup."$2" \
             --set "$1" "${POPUP_ROW[@]}" icon="$3" label="$4" \
                   click_script="sketchybar --set $2 popup.drawing=off; $5" \
             --subscribe "$1" mouse.entered mouse.exited
  local n=${#4}
  (( n > ${_POPUP_MAXLEN[$2]:-0} )) && _POPUP_MAXLEN[$2]=$n
  _POPUP_ROWS[$2]+="$1 "
}

# Make every row of a popup as wide as its longest label (monospace maths:
# 76pt of icon/padding + ~7.6pt per character).  popup_fit <parent> [min_width]
popup_fit() {
  local w=$(( 76 + ${_POPUP_MAXLEN[$1]:-0} * 76 / 10 )) min=${2:-180} args=() r
  (( w < min )) && w=$min
  for r in ${_POPUP_ROWS[$1]}; do args+=(--set "$r" width="$w"); done
  (( ${#args[@]} )) && sketchybar "${args[@]}"
  _POPUP_MAXLEN[$1]=0; _POPUP_ROWS[$1]=""
}

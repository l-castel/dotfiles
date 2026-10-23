#!/opt/homebrew/bin/bash
# Set a wallpaper and regenerate the Material You palette from it.
#   wallpaper.sh <image>     set this image on every desktop + recolour
#   wallpaper.sh --random    random image from ~/.config/wallpapers
#   wallpaper.sh --current   recolour from whatever wallpaper is set now
#   wallpaper.sh --toggle-theme   flip macOS light/dark + recolour
#   ACCENT='#c55b54' wallpaper.sh --current   force a specific accent
CONFIG_DIR="$HOME/.config/sketchybar"
ACCENT_OVERRIDE="${ACCENT:-}"   # read before settings.sh (a theme may define its own ACCENT)
source "$CONFIG_DIR/settings.sh"

current_wallpaper() {
  osascript -e 'tell application "System Events" to get picture of current desktop' 2>/dev/null
}

case "${1:---current}" in
  --random)
    cur="$(current_wallpaper)"
    img="$(find "$WALLPAPER_DIR" -type f \( -iname '*.jpg' -o -iname '*.jpeg' -o -iname '*.png' -o -iname '*.webp' -o -iname '*.heic' \) \
           ! -path "$cur" | sort -R | head -n1)"
    set_it=1 ;;
  --current) img="$(current_wallpaper)" ;;
  --toggle-theme)
    osascript -e 'tell application "System Events" to tell appearance preferences to set dark mode to not dark mode'
    img="$(current_wallpaper)"
    # sketch wallpapers come in pairs: charcoal/ (dark) ⇄ paper/ (light), layouts/X ⇄ paper/layout-X
    W="$WALLPAPER_DIR"; n="$(basename "$img")"; twin=""
    case "$img" in
      "$W/charcoal/"*) twin="$W/paper/$n" ;;
      "$W/layouts/"*)  twin="$W/paper/layout-$n" ;;
      "$W/paper/"*)    twin="$W/charcoal/$n" ;;
    esac
    [ -n "$twin" ] && [ -f "$twin" ] && { img="$twin"; set_it=1; } ;;
  *) img="$(cd "$(dirname "$1")" && pwd)/$(basename "$1")"; set_it=1 ;;
esac

[ -f "$img" ] || { echo "wallpaper.sh: no image found ($img)" >&2; exit 1; }

if [ -n "$set_it" ]; then
  osascript -e "tell application \"System Events\" to tell every desktop to set picture to POSIX file \"$img\""
fi

# matugen can't read HEIC (macOS dynamic wallpapers) — convert to PNG first
src="$img"
case "${img##*.}" in
  jpg|JPG|jpeg|JPEG|png|PNG|webp|WEBP) ;;
  *) sips -s format png "$img" --out "$STATE_DIR/wallpaper.png" >/dev/null 2>&1 && src="$STATE_DIR/wallpaper.png" ;;
esac

if [ "$(defaults read -g AppleInterfaceStyle 2>/dev/null)" = "Dark" ]; then mode=dark; else mode=light; fi

# Accent: the most vivid colour that covers a real area of the image
# (override with ACCENT='#rrggbb' wallpaper.sh ...). matugen on its own picks
# the most *dominant* colour, which is usually the background.
accent="${ACCENT_OVERRIDE:-$("$CONFIG_DIR/scripts/accent.sh" "$src")}"
CFG="$HOME/.config/matugen/config.toml"

# Flat-background wallpapers (white sketches on one colour): pass that exact colour
# to the templates as "wallbg", so nvim / Ghostty / macofi / popups sit seamlessly on
# the wallpaper. Detected from the top and bottom strips: uniform + suits the mode.
wall_bg=""
read -r sd lum hex < <(magick "$src" -resize 400x225! \
  \( -clone 0 -crop 400x16+0+0 +repage \) \( -clone 0 -crop 400x16+0+209 +repage \) -delete 0 -append \
  -format '%[fx:standard_deviation] %[fx:mean] ' info: 2>/dev/null; \
  magick "$src" -resize 400x225! -crop 400x16+0+0 +repage -scale 1x1! -format '%[hex:p{0,0}]' info: 2>/dev/null)
if [ -n "$hex" ] && awk -v s="$sd" -v l="$lum" -v m="$mode" 'BEGIN { exit !(s < 0.02 && ((m == "dark" && l > 0.06 && l < 0.4) || (m == "light" && l > 0.7))) }'; then
  wall_bg="#$(tr '[:upper:]' '[:lower:]' <<<"${hex:0:6}")"
fi
# Brightness of the strip under the bar (top 5%) → a transparent bar picks
# dark or light text from it (read by the minimal theme's settings.sh)
magick "$src" -resize 400x225! -crop 400x12+0+0 +repage -colorspace gray -format '%[fx:mean]' info: \
  > "$STATE_DIR/bar_bg_lum" 2>/dev/null || rm -f "$STATE_DIR/bar_bg_lum"
IMPORT=(--import-json-string "{\"wallbg\": \"$wall_bg\"}")
if [ -n "$accent" ]; then
  matugen -c "$CFG" color hex "$accent" -t scheme-content -m "$mode" -q "${IMPORT[@]}" </dev/null || exit 1
else
  # monochrome wallpaper: keep the palette quiet instead of inventing a hue
  matugen -c "$CFG" image "$src" -t scheme-neutral -m "$mode" --source-color-index 0 -q "${IMPORT[@]}" </dev/null || exit 1
fi

# Window borders follow the palette too (live update if borders is running)
[ -x "$HOME/.config/borders/bordersrc" ] && pgrep -x borders >/dev/null && "$HOME/.config/borders/bordersrc"

echo "$img" > "$STATE_DIR/wallpaper"
echo "$mode" > "$STATE_DIR/mode"
sketchybar --reload

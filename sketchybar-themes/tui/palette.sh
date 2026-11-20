#!/opt/homebrew/bin/bash
# Fixed palette from Copland, Kino, Exhale and Rem (their Theme.swift), sourced at the
# end of colors.sh so it replaces the wallpaper colours. SCHEME_MODE still comes from
# matugen (= macOS light/dark). The accent is one of the apps' accents:
#   ~/.cache/sketchybar/tui.accent       what was picked: auto | amber | phosphor | …
#   ~/.cache/sketchybar/tui.accent.now   what that resolves to (auto = Exhale's accent)
TUI_ACCENTS=(auto amber phosphor ice tokyo violet synthwave sodium mono)
read -r ACCENT_NAME < "$HOME/.cache/sketchybar/tui.accent.now" 2>/dev/null
ACCENT_NAME="${ACCENT_NAME:-amber}"

# pick <var> <light> <dark>  (no subshells: every plugin sources this file)
if [[ ${SCHEME_MODE:-dark} == light ]]; then pick() { printf -v "$1" '0xff%s' "$2"; }
else                                         pick() { printf -v "$1" '0xff%s' "$3"; }; fi

pick BG FAFAF9 09090B
pick SURFACE_ EDEDEA 141417
pick BORDER C9C9C4 2E2E34
pick TEXT 0A0A0A F2F2F0
pick DIM 62625E 8E8E96
pick RED C81E1E FF5C57
pick GREEN 15803D 5AF78E
pick CYAN 0369A1 57C7FF
pick PURPLE 7E22CE D0A8FF
pick YELLOW 854D0E FFE14D

case "$ACCENT_NAME" in
  phosphor)  pick ACCENT 15803D 4AF626 ;;
  ice)       pick ACCENT 0E7490 7FE7FF ;;
  tokyo)     pick ACCENT 1D4ED8 7AA2F7 ;;
  violet)    pick ACCENT 6D28D9 B894FF ;;
  synthwave) pick ACCENT BE185D FF4FB8 ;;
  sodium)    pick ACCENT 854D0E FFE14D ;;
  mono)      ACCENT="$TEXT" ;;
  *)         pick ACCENT C2410C FFA94D ;;
esac
# Same swaps as the apps: "rest"/"playing" is green unless the accent is green,
# "long rest"/"heading" is cyan unless the accent is blue-ish.
if [[ $ACCENT_NAME == phosphor ]]; then REST="$CYAN"; else REST="$GREEN"; fi
if [[ $ACCENT_NAME == ice || $ACCENT_NAME == tokyo ]]; then LONG_REST="$PURPLE"; else LONG_REST="$CYAN"; fi
unset -f pick

# tint <AA> <0xffRRGGBB> → the colour at that alpha (14 ≈ 8 %, 66 = 40 %, cc = 80 %)
tint() { echo "0x$1${2:4}"; }
_tint() { printf -v "$1" '0x%s%s' "$2" "${3:4}"; }   # _tint <var> <AA> <colour>, for this file
_tint ACCENT_08 14 "$ACCENT"; _tint RED_08 14 "$RED"; _tint BG_35 59 "$BG"; _tint BG_70 b3 "$BG"; _tint TEXT_30 4d "$TEXT"

# Material roles, as the shared Islands widgets use them
export PRIMARY="$ACCENT" ON_PRIMARY="$BG"
export PRIMARY_CONTAINER="$ACCENT_08" ON_PRIMARY_CONTAINER="$ACCENT"
export SECONDARY="$LONG_REST" ON_SECONDARY="$BG"
export SECONDARY_CONTAINER="$SURFACE_" ON_SECONDARY_CONTAINER="$TEXT"
export TERTIARY="$REST" ON_TERTIARY="$BG"
export TERTIARY_CONTAINER="$SURFACE_" ON_TERTIARY_CONTAINER="$TEXT"
export ERROR="$RED" ON_ERROR="$BG" ERROR_CONTAINER="$RED_08"
export INVERSE_SURFACE="$TEXT" INVERSE_ON_SURFACE="$BG" INVERSE_PRIMARY="$ACCENT"

export SURFACE="$BG"
export SURFACE_CONTAINER="$SURFACE_" SURFACE_CONTAINER_HIGH="$SURFACE_" SURFACE_CONTAINER_HIGHEST="$BORDER"
export ON_SURFACE="$TEXT" ON_SURFACE_VARIANT="$DIM"
export OUTLINE="$DIM" OUTLINE_VARIANT="$BORDER"   # (borders draws inactive windows with this)

# Panes are outlined frosted glass, so the bar reads on any wallpaper: a veil of the
# apps' background over a blur (settings.sh), and a 2px outline in the text colour.
PANE_BG="$BG_35" POPUP_BG="$BG_70"
OUTLINE_="$TEXT_30"
export ISLAND_BG="$PANE_BG" ISLAND_BORDER="$OUTLINE_" POPUP_BG
export HOVER_BG="$ACCENT_08" SHADOW_COLOR=0x00000000
export ACCENT_NAME ACCENT REST LONG_REST WARN="$YELLOW" BG BORDER="$OUTLINE_" TEXT DIM

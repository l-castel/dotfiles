#!/opt/homebrew/bin/bash
# Writes the Ghostty theme "charcoal" from the matugen palette and tells running
# Ghostty instances to reload (SIGUSR2 = reload config in Ghostty ≥ 1.2).
# Uses the same colour roles as the nvim charcoal theme, so :terminal matches too.
# Run by matugen (post_hook of the "palette" template) — or by hand.
PAL="$HOME/.cache/matugen/palette.sh"
OUT="$HOME/.config/ghostty/themes/charcoal"
[ -f "$PAL" ] || exit 0
source "$PAL"

source "$HOME/.config/matugen/hooks/lib.sh"

# flat-background wallpaper → its exact colour; otherwise the palette grey
BG="${WALL_BG:-$SURFACE_CONTAINER_HIGHEST}"
FG="$ON_SURFACE"
SEL="$(mix "$BG" "$FG" 0.16)"
RED="$ERROR"
GREEN="$(mix "$PRIMARY" "#9ccf9c" 0.45)"
YELLOW="$(mix "$TERTIARY" "#f2c76e" 0.45)"
BLUE="$PRIMARY"
MAGENTA="$TERTIARY"
CYAN="$SECONDARY"
bright() { mix "$1" "#ffffff" 0.25; }

mkdir -p "${OUT%/*}"
cat > "$OUT" <<EOF
# charcoal — generated from the wallpaper palette by ~/.config/matugen/hooks/ghostty-theme.sh
background = $BG
foreground = $FG
cursor-color = $FG
cursor-text = $BG
selection-background = $SEL
selection-foreground = $FG
palette = 0=$(mix "$BG" "#000000" 0.35)
palette = 1=$RED
palette = 2=$GREEN
palette = 3=$YELLOW
palette = 4=$BLUE
palette = 5=$MAGENTA
palette = 6=$CYAN
palette = 7=$ON_SURFACE_VARIANT
palette = 8=$(mix "$BG" "$FG" 0.3)
palette = 9=$(bright "$RED")
palette = 10=$(bright "$GREEN")
palette = 11=$(bright "$YELLOW")
palette = 12=$(bright "$BLUE")
palette = 13=$(bright "$MAGENTA")
palette = 14=$(bright "$CYAN")
palette = 15=$FG
EOF

pkill -USR2 -x ghostty 2>/dev/null
exit 0

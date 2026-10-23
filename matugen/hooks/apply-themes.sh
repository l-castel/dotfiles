#!/opt/homebrew/bin/bash
# matugen post_hook: regenerate app themes that need colour maths, then reload them.
# Runs after every matugen run (wallpaper.sh, macpaper, or by hand), so anything that
# changes the palette recolours the whole rice, bar and borders included.
D="$HOME/.config/matugen/hooks"
"$D/ghostty-theme.sh"
"$D/macofi-theme.sh"
# Window borders read sketchybar/colors.sh (live update if borders is running)
[ -x "$HOME/.config/borders/bordersrc" ] && pgrep -x borders >/dev/null && "$HOME/.config/borders/bordersrc"
pgrep -x sketchybar >/dev/null && sketchybar --reload
exit 0

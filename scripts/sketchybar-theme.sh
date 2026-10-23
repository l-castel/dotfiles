#!/bin/bash
# Switch SketchyBar between themes kept in ~/.config/sketchybar-themes/.
#   sketchybar-theme.sh            show current + available
#   sketchybar-theme.sh minimal    switch (regenerates colours, reloads)
#   sketchybar-theme.sh islands
# ~/.config/sketchybar is a symlink to the active theme folder, so AeroSpace
# bindings, borders and the wallpaper script keep working unchanged.
set -e
CFG="$HOME/.config"
THEMES="$CFG/sketchybar-themes"
cur="$(basename "$(readlink "$CFG/sketchybar" 2>/dev/null || echo "?")")"

if [ -z "${1:-}" ]; then
  echo "current: $cur"
  echo -n "available: "; find "$THEMES" -mindepth 1 -maxdepth 1 -type d -exec basename {} \; | tr '\n' ' '; echo
  exit 0
fi

[ -f "$THEMES/$1/sketchybarrc" ] || { echo "no theme '$1' in $THEMES" >&2; exit 1; }
if [ -e "$CFG/sketchybar" ] && [ ! -L "$CFG/sketchybar" ]; then
  echo "~/.config/sketchybar is a real folder, not a theme link — move it into $THEMES first." >&2; exit 1
fi

ln -sfn "sketchybar-themes/$1" "$CFG/sketchybar"
# colours live in each theme folder: regenerate them for the new one (also reloads the bar)
"$CFG/sketchybar/scripts/wallpaper.sh" --current >/dev/null 2>&1 || /opt/homebrew/bin/sketchybar --reload
echo "sketchybar theme: $1"

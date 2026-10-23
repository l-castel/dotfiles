#!/opt/homebrew/bin/bash
source "$CONFIG_DIR/colors.sh"
source "$CONFIG_DIR/settings.sh"
ncpu="$(sysctl -n hw.ncpu)"
cpu="$(ps -A -o %cpu= | awk -v n="$ncpu" '{s += $1} END {v = s / n; if (v > 100) v = 100; printf "%d", v}')"
free="$(memory_pressure 2>/dev/null | awk -F': ' '/free percentage/ {gsub("%", "", $2); print $2}')"
mem=$(( 100 - ${free:-0} ))
color="$TEXT"; { [ "$cpu" -ge 85 ] || [ "$mem" -ge 90 ]; } && color="$WARN"
sketchybar --set stats label="$(printf '[ CPU %2d%% · MEM %2d%% ]' "$cpu" "$mem")" label.color="$color"

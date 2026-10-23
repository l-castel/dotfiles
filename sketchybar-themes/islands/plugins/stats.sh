#!/opt/homebrew/bin/bash
source "$CONFIG_DIR/colors.sh"

ncpu="$(sysctl -n hw.ncpu)"
cpu="$(ps -A -o %cpu= | awk -v n="$ncpu" '{s += $1} END {v = s / n; if (v > 100) v = 100; printf "%d", v}')"
free="$(memory_pressure 2>/dev/null | awk -F': ' '/free percentage/ {gsub("%", "", $2); print $2}')"
mem=$(( 100 - ${free:-0} ))

pick() { if [ "$1" -ge 85 ]; then echo "$ERROR"; elif [ "$1" -ge 60 ]; then echo "$TERTIARY"; else echo "$ON_SURFACE"; fi; }

sketchybar --set cpu label="${cpu}%" label.color="$(pick "$cpu")" \
           --set mem label="${mem}%" label.color="$(pick "$mem")"

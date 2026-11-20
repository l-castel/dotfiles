#!/opt/homebrew/bin/bash
# Redraw every workspace chip in one sketchybar call (the apps' ChipPicker:
# the focused one filled with the accent, occupied ones outlined).
source "$CONFIG_DIR/colors.sh"

# Fast path: AeroSpace names both workspaces, so swap the fill at once, before the
# slower full redraw below (which asks AeroSpace for windows and maps app icons).
if [ "$SENDER" = "aerospace_workspace_change" ] && [ -n "$FOCUSED_WORKSPACE" ]; then
  fast=(--set "space.$FOCUSED_WORKSPACE" background.color="$ACCENT" background.border_width=0
                                        icon.color="$BG" label.color="$BG")
  [ -n "$PREV_WORKSPACE" ] && [ "$PREV_WORKSPACE" != "$FOCUSED_WORKSPACE" ] &&
    fast+=(--set "space.$PREV_WORKSPACE" background.color="$TRANSPARENT" background.border_width=1
                                        background.border_color="$BORDER"
                                        icon.color="$ON_SURFACE" label.color="$(tint b3 "$TEXT")")
  sketchybar "${fast[@]}"
fi

source "$CONFIG_DIR/helpers/icon_map.sh"

if [ "$SENDER" = "aerospace_workspace_change" ] && [ -n "$FOCUSED_WORKSPACE" ]; then
  focused="$FOCUSED_WORKSPACE"
else
  focused="$(aerospace list-workspaces --focused 2>/dev/null)"
fi

windows="$(aerospace list-windows --all --format '%{workspace}|%{app-name}' 2>/dev/null)"

args=()
first_visible=""
while IFS='|' read -r ws monitor; do
  [[ "$ws" =~ ^([1-9]|10)$ ]] || continue

  icons=""
  while IFS= read -r app; do
    [ -z "$app" ] && continue
    __icon_map "$app"
    icons+="$icon_result "
  done < <(awk -F'|' -v w="$ws" '$1==w {print $2}' <<<"$windows" | sort -u)
  icons="${icons% }"

  if [ -n "$icons" ]; then lbl=(label="$icons" label.drawing=on icon.padding_right=6)
  else                     lbl=(label.drawing=off icon.padding_right=9); fi

  if [ "$ws" = "$focused" ]; then
    args+=(--set "space.$ws" drawing=on display="$monitor" "${lbl[@]}"
           background.color="$ACCENT" background.border_width=0 icon.color="$BG" label.color="$BG")
  elif [ -n "$icons" ]; then
    args+=(--set "space.$ws" drawing=on display="$monitor" "${lbl[@]}"
           background.color="$TRANSPARENT" background.border_width=1 background.border_color="$BORDER"
           icon.color="$ON_SURFACE" label.color="$(tint b3 "$TEXT")")
  else
    args+=(--set "space.$ws" drawing=off)
    continue
  fi
  [ -z "$first_visible" ] && first_visible="$ws"
  last_visible="$ws"
done < <(aerospace list-workspaces --all --format '%{workspace}|%{monitor-appkit-nsscreen-screens-id}' 2>/dev/null)

# keep a small inset on the first visible chip so the pane looks balanced
for i in 1 2 3 4 5 6 7 8 9 10; do
  l=3; r=3
  [ "$i" = "$first_visible" ] && l=4
  [ "$i" = "$last_visible" ] && r=4
  args+=(--set "space.$i" padding_left=$l padding_right=$r)
done

sketchybar --animate tanh 5 "${args[@]}"   # short, so the chip fill follows the key press

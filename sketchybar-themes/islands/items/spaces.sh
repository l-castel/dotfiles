#!/opt/homebrew/bin/bash
# AeroSpace workspaces: only the focused + occupied ones are shown,
# each with the icons of the apps living in it.
for i in 1 2 3 4 5 6 7 8 9 10; do
  sketchybar --add item space."$i" left \
    --set space."$i" \
      drawing=off \
      padding_left=2 \
      padding_right=2 \
      icon="$i" \
      icon.font="$FONT:ExtraBold:12.0" \
      icon.color="$ON_SURFACE_VARIANT" \
      icon.padding_left=9 \
      icon.padding_right=9 \
      label.font="$APP_FONT" \
      label.color="$ON_SURFACE_VARIANT" \
      label.padding_left=0 \
      label.padding_right=10 \
      label.y_offset=-1 \
      label.drawing=off \
      background.height=22 \
      background.corner_radius=11 \
      background.color="$TRANSPARENT" \
      click_script="aerospace workspace $i"
done

# Invisible controller that redraws all workspaces on any relevant event
sketchybar --add item spaces.ctrl left \
  --set spaces.ctrl \
    drawing=off \
    updates=on \
    script="$PLUGIN_DIR/aerospace.sh" \
  --subscribe spaces.ctrl aerospace_workspace_change front_app_switched \
                          space_windows_change display_change system_woke

sketchybar --add bracket spaces '/space\.[0-9]*/' \
  --set spaces "${ISLAND[@]}"

# little inner padding at both ends of the island
sketchybar --set space.1 padding_left=4

gap gap.spaces left

#!/opt/homebrew/bin/bash
# AeroSpace workspaces as text: "[ 2 ]" focused, "  3  " occupied, empty ones hidden
for i in 1 2 3 4 5 6 7 8 9 10; do
  sketchybar --add item space."$i" left \
    --set space."$i" drawing=off label="  $i  " \
      label.padding_left=1 label.padding_right=1 label.width="$(cw 5)" \
      click_script="aerospace workspace $i"
done

sketchybar --add item spaces.ctrl left \
  --set spaces.ctrl drawing=off updates=on script="$PLUGIN_DIR/aerospace.sh" \
  --subscribe spaces.ctrl aerospace_workspace_change front_app_switched \
                          space_windows_change display_change system_woke

#!/bin/bash
# @raycast.schemaVersion 1
# @raycast.title Open Yazi
# @raycast.mode silent

osascript <<'EOF'
tell application "System Events"
  set yaziWindow to false
  tell process "Ghostty"
    repeat with w in windows
      if title of w contains "yazi" then
        set yaziWindow to true
        tell application "Ghostty" to activate
        set frontmost of process "Ghostty" to true
        perform action "AXRaise" of w
        exit repeat
      end if
    end repeat
  end tell
  if not yaziWindow then
    do shell script "/Applications/Ghostty.app/Contents/MacOS/ghostty --title=yazi -e zsh -c 'tmux new-session -As yazi-scratch yazi' &"
  end if
end tell
EOF

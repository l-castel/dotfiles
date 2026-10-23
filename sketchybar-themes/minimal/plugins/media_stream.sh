#!/opt/homebrew/bin/bash
# Long-running: turns `media-control stream` output into sketchybar events.
export PATH="/opt/homebrew/bin:/usr/bin:/bin"

# only one instance at a time (sketchybarrc re-runs this on every reload)
for pid in $(pgrep -f "sketchybar/plugins/media_stream.sh"); do
  [ "$pid" != "$$" ] && kill "$pid" 2>/dev/null
done
pkill -f "media-control stream" 2>/dev/null
sleep 0.2

media-control stream | while IFS= read -r _; do
  sketchybar --trigger media_update
done

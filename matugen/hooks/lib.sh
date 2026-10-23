#!/opt/homebrew/bin/bash
# Shared helpers for the matugen hooks.

# mix <a> <b> <t>  → #rrggbb   (t = 0 → a, t = 1 → b)
mix() {
  local a=${1#\#} b=${2#\#} t=$3 out="#" i x y
  for i in 0 2 4; do
    x=$((16#${a:$i:2})); y=$((16#${b:$i:2}))
    out+=$(printf '%02x' "$(awk -v x="$x" -v y="$y" -v t="$t" 'BEGIN{printf "%d", x + (y - x) * t + 0.5}')")
  done
  echo "$out"
}

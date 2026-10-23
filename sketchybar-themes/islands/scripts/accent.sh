#!/opt/homebrew/bin/bash
# Print the wallpaper's accent colour as #RRGGBB (nothing if it has none).
# Quantises the image to 24 colours and scores each by
#   chroma² × √(pixel count)
# so a vivid colour covering a decent area beats a huge dull background.
# Near-greys, near-blacks and washed-out near-whites are ignored.
#   accent.sh <image> [min_chroma=24]
img="$1"; min="${2:-24}"
[ -f "$img" ] || exit 1
magick "$img" -resize 256x256 -colors 24 -depth 8 -format '%c' histogram:info:- 2>/dev/null |
  sed -E 's/^ *([0-9]+): \(([0-9.]+),([0-9.]+),([0-9.]+)[^#]*(#[0-9A-Fa-f]{6}).*/\1 \2 \3 \4 \5/' |
  awk -v min="$min" '
    NF == 5 {
      n = $1; r = $2; g = $3; b = $4
      mx = r; if (g > mx) mx = g; if (b > mx) mx = b
      mn = r; if (g < mn) mn = g; if (b < mn) mn = b
      c = mx - mn
      if (c < min || mx < 70 || c / mx < 0.2) next
      s = c * c * sqrt(n)
      if (s > best) { best = s; hex = $5 }
    }
    END { if (hex != "") print hex }'

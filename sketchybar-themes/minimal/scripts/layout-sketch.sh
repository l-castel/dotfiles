#!/opt/homebrew/bin/bash
# layout-sketch.sh <photo> <out.jpg> <crop WxH+X+Y in %> [canny_low] [canny_high] [blur]
# Photo → anime "layout sheet" look: white outline drawing on charcoal,
# edges fading softly into the background. Output 3840×2160.
in="$1"; out="$2"; crop="$3"; lo="${4:-6}"; hi="${5:-18}"; bl="${6:-2}"
W=3840; H=2160; BG="${BG:-#3a3d41}"; INK="${INK:-#dcdcda}"   # override: BG='#353536' INK='#eeeeee' layout-sketch.sh ...   light: LIGHT=1 BG='#e7e7e5' INK='#2e3034'
tmp=$(mktemp -d)

read -r sw sh < <(magick identify -format '%w %h' "$in")
IFS='x+' read -r cw ch cx cy <<<"$crop"
magick "$in" -crop "$((sw*cw/100))x$((sh*ch/100))+$((sw*cx/100))+$((sh*cy/100))" +repage "$tmp/c.png"

# 1. outlines: flatten → edges → drop specks → pencil-weight stroke with grain
magick "$tmp/c.png" -resize 2600x2600\> -colorspace gray -kuwahara 4 \
  -canny 0x${bl}+${lo}%+${hi}% -morphology Close Disk:1 "$tmp/e.png"
magick "$tmp/e.png" -define connected-components:area-threshold=70 \
  -define connected-components:mean-color=true -connected-components 8 "$tmp/e.png"
magick "$tmp/e.png" -morphology Dilate Disk:0.6 -blur 0x0.6 -level 0,50% \
  \( +clone +noise Gaussian -colorspace gray -blur 0x0.4 -level 20%,80% \) \
  -compose Multiply -composite -level 0,85% "$tmp/lines.png"

# 2. fit into the field (82% × 78% of the screen), slightly below centre
magick "$tmp/lines.png" -resize "$((W*82/100))x$((H*78/100))" "$tmp/lines.png"
read -r aw ah < <(magick identify -format '%w %h' "$tmp/lines.png")
x=$(( (W-aw)/2 )); y=$(( (H-ah)/2 + H*4/100 ))

# 3. fade the drawing out towards its edges (no hard rectangle)
f=$(( (aw < ah ? aw : ah) * 6 / 100 ))
magick -size $((aw-2*f))x$((ah-2*f)) xc:white -bordercolor black -border "$f" -blur 0x$((f/2)) "$tmp/mask.png"
magick "$tmp/lines.png" "$tmp/mask.png" -compose Multiply -composite "$tmp/lines.png"

# 4. canvas: lines in the ink colour on the background
#    dark (default): light lines screened onto a dark background
#    LIGHT=1:        dark lines multiplied onto a light background
if [ "${LIGHT:-0}" = 1 ]; then
  magick -size ${W}x${H} "xc:$BG" \
    \( "$tmp/lines.png" -negate +level-colors "$INK",white \) \
    -geometry +$x+$y -compose Multiply -composite -quality 93 "$out"
else
  magick -size ${W}x${H} "xc:$BG" \
    \( "$tmp/lines.png" -fill "$INK" -tint 100 -evaluate multiply 0.95 \) \
    -geometry +$x+$y -compose Screen -composite -quality 93 "$out"
fi
rm -rf "$tmp"

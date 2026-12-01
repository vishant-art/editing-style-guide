#!/usr/bin/env bash
# Average the colour of a small patch of one video frame (or image) and print it as
# hex, RGB, hue, saturation and brightness. Use it to sample brand colours off real pixels
# and to check skin tone against a target (for example a lit cheek at 60-70% brightness).
# Needs ffmpeg on PATH.
set -euo pipefail

usage() {
  cat <<'EOF'
Usage: sample_color.sh <file> <time_seconds> <x> <y> [size]

  file          Video or image file.
  time_seconds  Time of the frame to sample (use 0 for an image).
  x y           Top-left corner of the patch, in pixels of the source frame.
  size          Patch size in pixels (default 20, so a 20x20 square).

Prints: hex, R/G/B, HSL hue (degrees), HSV saturation (%), brightness (%, Rec.709 luma),
and G minus B (a quick warm/pink check for skin: above 30 reads orange, below 10 reads pink).

Example:
  ./sample_color.sh talking_head.mp4 4.2 610 880
EOF
}
[ "${1:-}" = "-h" ] || [ "${1:-}" = "--help" ] && { usage; exit 0; }
[ $# -lt 4 ] && { usage; exit 1; }
f="$1"; t="$2"; x="$3"; y="$4"; s="${5:-20}"
command -v ffmpeg >/dev/null || { echo "ffmpeg is required" >&2; exit 1; }

read -r r g b < <(ffmpeg -hide_banner -loglevel error -ss "$t" -i "$f" -frames:v 1 \
  -vf "crop=$s:$s:$x:$y,scale=1:1:flags=area,format=rgb24" -f rawvideo - | od -An -tu1 | tr -s ' ' | sed 's/^ //')

awk -v r="$r" -v g="$g" -v b="$b" 'BEGIN{
  R=r/255; G=g/255; B=b/255
  mx=R; if(G>mx)mx=G; if(B>mx)mx=B
  mn=R; if(G<mn)mn=G; if(B<mn)mn=B
  d=mx-mn; h=0
  if(d>0){ if(mx==R){h=60*(((G-B)/d)%6)} else if(mx==G){h=60*((B-R)/d+2)} else {h=60*((R-G)/d+4)} }
  if(h<0)h+=360
  sv=(mx>0)?100*d/mx:0
  luma=100*(0.2126*R+0.7152*G+0.0722*B)
  printf "Hex #%02X%02X%02X\n", r, g, b
  printf "RGB %d / %d / %d\n", r, g, b
  printf "Hue %.0f deg, saturation (HSV) %.0f%%, brightness %.0f%%\n", h, sv, luma
  printf "G minus B: %d\n", g-b
}'

#!/usr/bin/env bash
# Measure the editing facts of one or more video files, for an old-vs-reference comparison.
# Prints: resolution, fps, length, hard cuts, cuts in the first 10 s, average shot length,
# static tail (frozen end card) length and share of runtime, integrated loudness, loudness range, true peak.
# Needs ffmpeg and ffprobe on PATH.
set -euo pipefail

usage() {
  cat <<'EOF'
Usage: measure_video.sh [--scene 0.30] [--freeze-noise 0.003] file1.mp4 [file2.mp4 ...]

Measures each file and prints one block per file plus a markdown comparison table.

Options:
  --scene N          Scene-change threshold for counting hard cuts (default 0.30).
                     Lower finds more cuts. Check a few by eye before trusting the count.
  --freeze-noise N   Noise tolerance for detecting a frozen end card (default 0.003).
  -h, --help         Show this help.

Example:
  ./measure_video.sh old_ad.mp4 reference.mp4
EOF
}

SCENE=0.30
NOISE=0.003
FILES=()
while [ $# -gt 0 ]; do
  case "$1" in
    -h|--help) usage; exit 0 ;;
    --scene) SCENE="$2"; shift 2 ;;
    --freeze-noise) NOISE="$2"; shift 2 ;;
    *) FILES+=("$1"); shift ;;
  esac
done
[ ${#FILES[@]} -eq 0 ] && { usage; exit 1; }
command -v ffmpeg >/dev/null && command -v ffprobe >/dev/null || { echo "ffmpeg and ffprobe are required" >&2; exit 1; }

ROWS=()
for f in "${FILES[@]}"; do
  [ -f "$f" ] || { echo "Not found: $f" >&2; continue; }
  w=$(ffprobe -v error -select_streams v:0 -show_entries stream=width -of csv=p=0 "$f")
  h=$(ffprobe -v error -select_streams v:0 -show_entries stream=height -of csv=p=0 "$f")
  rate=$(ffprobe -v error -select_streams v:0 -show_entries stream=avg_frame_rate -of csv=p=0 "$f")
  fps=$(awk -F/ '{ if ($2>0) printf "%.2f", $1/$2; else print $1 }' <<<"$rate")
  dur=$(ffprobe -v error -show_entries format=duration -of csv=p=0 "$f")
  dur=$(printf "%.1f" "$dur")

  # Hard cuts by scene score
  cuts=$(ffmpeg -hide_banner -nostats -i "$f" -an -vf "select='gt(scene,$SCENE)',showinfo" -f null - 2>&1 \
    | grep -o 'pts_time:[0-9.]*' | cut -d: -f2 || true)
  ncuts=$(printf "%s\n" "$cuts" | grep -c . || true)
  first10=$(printf "%s\n" "$cuts" | awk 'NF && $1<10' | wc -l | tr -d ' ')
  asl=$(awk -v d="$dur" -v n="$ncuts" 'BEGIN{ printf "%.1f", d/(n+1) }')

  # Frozen tail: a freeze still open at the end of the file, or one ending within 0.2 s of it
  fzlog=$(ffmpeg -hide_banner -nostats -i "$f" -an -vf "freezedetect=n=$NOISE:d=1" -f null - 2>&1 | grep -o 'freeze_\(start\|end\): [0-9.]*' || true)
  nstart=$(printf "%s\n" "$fzlog" | grep -c start || true)
  nend=$(printf "%s\n" "$fzlog" | grep -c end || true)
  fz=$(printf "%s\n" "$fzlog" | grep start | tail -1 | awk '{print $2}' || true)
  fzend=$(printf "%s\n" "$fzlog" | grep end | tail -1 | awk '{print $2}' || true)
  tail_s="0.0"
  if [ -n "$fz" ]; then
    if [ "$nstart" -gt "$nend" ]; then
      tail_s=$(awk -v s="$fz" -v d="$dur" 'BEGIN{ printf "%.1f", d-s }')
    elif awk -v e="$fzend" -v d="$dur" 'BEGIN{exit !(d-e<0.2)}'; then
      tail_s=$(awk -v s="$fz" -v e="$fzend" 'BEGIN{ printf "%.1f", e-s }')
    fi
  fi
  tail_pct=$(awk -v t="$tail_s" -v d="$dur" 'BEGIN{ printf "%.0f", 100*t/d }')

  # Loudness (EBU R128)
  if ffprobe -v error -select_streams a:0 -show_entries stream=index -of csv=p=0 "$f" | grep -q .; then
    loud=$(ffmpeg -hide_banner -nostats -i "$f" -vn -filter_complex ebur128=peak=true -f null - 2>&1 | sed -n '/Summary:/,$p')
    lufs=$(awk '/I:/{print $2; exit}' <<<"$loud")
    lra=$(awk '/LRA:/{print $2; exit}' <<<"$loud")
    tp=$(awk '/Peak:/{print $2; exit}' <<<"$loud")
  else
    lufs="no audio"; lra="-"; tp="-"
  fi

  echo "== $f"
  echo "Frame: ${w}x${h} at ${fps} fps, length ${dur} s"
  echo "Hard cuts: ${ncuts} (first 10 s: ${first10}), average shot ${asl} s"
  echo "Frozen end card: ${tail_s} s (${tail_pct}% of runtime)"
  if [ "$lufs" = "no audio" ]; then echo "Loudness: no audio stream"; else
  echo "Loudness: ${lufs} LUFS integrated, range ${lra} LU, true peak ${tp} dBTP"; fi
  echo
  ROWS+=("| $(basename "$f") | ${w}x${h} | ${fps} | ${dur} s | ${ncuts} | ${first10} | ${asl} s | ${tail_s} s (${tail_pct}%) | ${lufs} | ${lra} | ${tp} |")
done

echo "| File | Frame | fps | Length | Hard cuts | Cuts in first 10 s | Avg shot | Frozen end card | LUFS | LRA | True peak |"
echo "|---|---|---|---|---|---|---|---|---|---|---|"
printf "%s\n" "${ROWS[@]}"

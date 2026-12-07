#!/usr/bin/env bash

# scripts/images.sh — generate webp derivatives for the photography gallery
# Usage: .scripts/images.sh   (from anywhere; paths are relative to repo root)
set -euo pipefail
cd "$(dirname "$0")/.."

# ---------- 1. configuration ----------
SRC="assets/images/photography"
OUT="assets/images/derived-photography"
DATA="_data/photo_dimensions.json"
WIDTHS=(400 800 1200)
Q=80
JOBS="$(nproc 2>/dev/null || echo 4)"

if command -v magick >/dev/null 2>&1; then
  IM=magick
  PROBE=(magick identify -regard-warnings)
elif command -v convert >/dev/null 2>&1; then
  IM=convert
  PROBE=(identify -regard-warnings)
else
  echo "ERROR: ImageMagick not found (apt-get install imagemagick | brew install imagemagick)" >&2
  exit 1
fi
export IM Q

mkdir -p "$OUT" "$(dirname "$DATA")"

# ---------- 2. collect sources ----------
ROWS=()
while IFS= read -r p; do
  base="$(basename "$p")"
  stem="${base%.*}"
  stem="${stem// /-}"                 # 2026-05-02_WSU_ Jordan-...jpg -> ..._Jordan-...
  stem="${stem//[#?&%()]/}"           # drop URL-hostile chars
  dir="$(basename "$(dirname "$p")")"
  type="${dir%%-*}"                   # digital-color -> digital
  ROWS+=("$p|$type|$stem")
done < <(find "$SRC" -mindepth 2 -maxdepth 2 -type f \
          \( -iname '*.jpg' -o -iname '*.jpeg' -o -iname '*.png' \
             -o -iname '*.tif' -o -iname '*.tiff' \) | LC_ALL=C sort)

if ((${#ROWS[@]} == 0)); then
  echo "ERROR: no source images found under $SRC" >&2
  exit 1
fi

dupes="$(printf '%s\n' "${ROWS[@]}" | awk -F'|' '{print $2"--"$3}' | sort | uniq -d)"
if [[ -n "$dupes" ]]; then
  echo "ERROR: duplicate photo keys (same directory + filename stem):" >&2
  echo "$dupes" >&2
  exit 1
fi

# ---------- 2b. validate: quarantine unreadable sources ----------
declare -A DIMS=()
VALID=(); BAD=()

for row in "${ROWS[@]}"; do
  IFS='|' read -r p type key <<<"$row"
  if wh="$("${PROBE[@]}" -format '%w %h' "${p}[0]" 2>/dev/null)" && [[ -n "$wh" ]]; then
    read -r w h <<<"$wh"
    if [[ "$w" =~ ^[0-9]+$ && "$h" =~ ^[0-9]+$ ]]; then
      DIMS["$type--$key"]="$w $h"
      VALID+=("$row")
    else
      BAD+=("$p")
    fi
  else
    BAD+=("$p")
  fi
done

if ((${#BAD[@]})); then
  echo "" >&2
  echo "WARNING: ${#BAD[@]} unreadable source(s) skipped:" >&2
  printf '  %s\n' "${BAD[@]}" >&2
  echo "" >&2
fi

ROWS=("${VALID[@]}")
if ((${#ROWS[@]} == 0)); then
  echo "ERROR: every source image failed validation; refusing to continue" >&2
  exit 1
fi

# ---------- 3. work out what is stale ----------
TODO=(); EXPECTED=()
for row in "${ROWS[@]}"; do
  IFS='|' read -r p type key <<<"$row"
  read -r native _ <<<"${DIMS["$type--$key"]}"
  for w in "${WIDTHS[@]}"; do
    if (( w > native )); then continue; fi          # never upscale
    o="$OUT/${type}--${key}-${w}.webp"
    EXPECTED+=("$o")
    if [[ ! -f "$o" || "$p" -nt "$o" ]]; then
      TODO+=("$p|$o|$w")
    fi
  done
done

echo "images: ${#ROWS[@]} sources, ${#EXPECTED[@]} derivatives, ${#TODO[@]} to (re)build"

# ---------- 4. convert (tolerant: one bad output cannot abort the run) ----------
if ((${#TODO[@]})); then
  printf '%s\n' "${TODO[@]}" | xargs -P "$JOBS" -I{} bash -c '
    IFS="|" read -r src out w <<< "$1"
    if ! "$IM" "${src}[0]" -auto-orient -strip -resize "${w}x>" -quality "$Q" "$out"; then
      echo "FAILED: $out" >&2
      rm -f "$out"
    fi
    exit 0
  ' _ {}
fi

# ---------- 5. prune orphans ----------
comm -13 <(printf '%s\n' "${EXPECTED[@]}" | sort) \
         <(find "$OUT" -name '*.webp' | sort) | xargs -r rm -f

# ---------- 6. write dimensions (atomic) ----------
tmp="${DATA}.tmp"

{
  printf '{\n'
  n=0; total=${#ROWS[@]}
  for row in "${ROWS[@]}"; do
    IFS='|' read -r p type key <<<"$row"
    read -r w h <<<"${DIMS["$type--$key"]}"
    ws=""
    for wd in "${WIDTHS[@]}"; do
      if (( wd > w )); then continue; fi
      ws+="${ws:+, }${wd}"
    done
    n=$((n + 1))
    sep=","; if (( n == total )); then sep=""; fi
    printf '  "%s--%s": { "w": %s, "h": %s, "widths": [%s] }%s\n' \
      "$type" "$key" "$w" "$h" "$ws" "$sep"
  done
  printf '}\n'
} > "$tmp"

mv "$tmp" "$DATA"

# ---------- 7. report ----------
missing=0
for f in "${EXPECTED[@]}"; do
  if [[ ! -f "$f" ]]; then echo "MISSING: $f" >&2; missing=$((missing + 1)); fi
done

echo "wrote $DATA (${#ROWS[@]} entries)"
echo "derivatives: $((${#EXPECTED[@]} - missing))/${#EXPECTED[@]} present, ${#BAD[@]} source(s) skipped"
if (( missing > 0 )); then
  echo "WARNING: $missing derivative(s) not generated" >&2
fi

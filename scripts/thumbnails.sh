#!/usr/bin/env bash
# Create thumbnail*.jpg (max height4200px) from every photo*.jpg in a directory.
# Usage: thumbnails.sh [directory]    (default: current directory)
# Existing thumbnails with the same name are overwritten.

set -euo pipefail

dir=${1:-.}

if [[ ! -d $dir ]]; then
    echo "Error: not a directory: $dir" >&2
    exit 1
fi

if ! command -v magick >/dev/null; then
    echo "Error: ImageMagick ('magick' command) not found" >&2
    exit 1
fi

shopt -s nullglob
photos=("$dir"/photo*.jpg)

if (( ${#photos[@]} == 0 )); then
    echo "No photo*.jpg files in $dir"
    exit 0
fi

for photo in "${photos[@]}"; do
    name=${photo##*/}
    thumb=$dir/thumbnail${name#photo}
    # 'x400>' limits height to 400px, keeps aspect ratio, never enlarges.
    # -auto-orient applies the camera's EXIF rotation before resizing.
    magick "$photo" -auto-orient -resize 'x400>' "$thumb"
    echo "$photo -> $thumb"
done

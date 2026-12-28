#!/usr/bin/env bash
# Create thumbnail*.jpg (max height 400px) from every photo*.jpg in a directory.
# Usage: thumbnails.sh [directory]    (default: current directory)
# Existing thumbnails with the same name are overwritten.
# Also strips GPS and other metadata from the photos, IN PLACE.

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
    # Strip EXIF and XMP (where GPS data lives), keeping the colour profile.
    # Photos without them are left alone, so reruns don't recompress.
    profiles=$(magick identify -format '%[profiles]' "${photo}[0]")
    if [[ $profiles == *exif* || $profiles == *xmp* ]]; then
        # Orient first: stripping removes the camera's rotation tag.
        magick mogrify -auto-orient +profile '!icc,*' "$photo"
    fi
    # 'x400>' limits height to 400px, keeps aspect ratio, never enlarges.
    magick "$photo" -resize 'x400>' "$thumb"
    echo "$photo -> $thumb"
done

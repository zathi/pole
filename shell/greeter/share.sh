#!/usr/bin/env bash
# share.sh <folder> <size> <look, as JSON> <wallpaper, or nothing>
# Leaves in the folder what the login shows. Other people on this computer can read
# it: a small copy of the picture, never where it came from.
set -u
umask 022
folder=${1:?} size=${2:?} look=${3:?} picture=${4:-}
[ -d "$folder" ] && [ -w "$folder" ] || exit 0

printf '%s\n' "$look" > "$folder/look.json.part" && mv "$folder/look.json.part" "$folder/look.json"
if [ -n "$picture" ] && nice ffmpeg -v error -nostats -y -threads 1 -i pipe:0 -frames:v 1 -map_metadata -1 \
    -vf "scale=$size:$size:force_original_aspect_ratio=increase" -pix_fmt rgb24 -c:v png -f image2pipe - \
    < "$picture" > "$folder/wallpaper.png.part" 2> /dev/null && [ -s "$folder/wallpaper.png.part" ]; then
    mv "$folder/wallpaper.png.part" "$folder/wallpaper.png"
else
    rm -f "$folder/wallpaper.png.part" "$folder/wallpaper.png"
fi

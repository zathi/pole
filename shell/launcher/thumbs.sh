#!/usr/bin/env bash
# Small copies of large pictures, made once and again when a picture changes.
# thumbs.sh <folder> <width> <height> <picture>...
# Says "<small copy> <picture>" for each as soon as it is there, or "- <picture>"
# when it cannot be made. Only the folder is written to, never the pictures'.
folder=$1 width=$2 height=$3
shift 3
mkdir -p "$folder" || exit 1

shrink() {
    # by its content, not its name: some .png are WebP
    if nice ffmpeg -v error -nostats -y -threads 1 -i pipe:0 -frames:v 1 \
        -vf "scale=$width:$height:force_original_aspect_ratio=increase" \
        -c:v png -f image2pipe - < "$1" > "$2.part" 2> /dev/null && [ -s "$2.part" ]; then
        mv "$2.part" "$2" && printf '%s %s\n' "$2" "$1"
    else
        rm -f "$2.part"
        printf -- '- %s\n' "$1"
    fi
}

# The name of a small copy is of its picture, when that changed and the size. This runs
# often, so it is one stat and one md5sum for them all.
declare -A kept
missing=() pictures=()
keys=$(mktemp -d) || exit 1
trap 'rm -rf "$keys"' EXIT
while read -r changed bytes picture; do
    printf '%s\n' "$picture" "$changed $bytes" "$width $height" > "$keys/${#pictures[@]}"
    pictures+=("$picture")
done < <(stat -L -c '%Y %s %n' -- "$@" 2> /dev/null)
names=()
[ ${#pictures[@]} -eq 0 ] || mapfile -t names < <(cd "$keys" && eval "md5sum {0..$((${#pictures[@]} - 1))}")
for i in "${!pictures[@]}"; do
    picture=${pictures[i]}
    small=$folder/${names[i]%% *}.png
    kept[$small]=1
    if [ -s "$small" ]; then
        printf '%s %s\n' "$small" "$picture"
    else
        missing+=("$small" "$picture")
    fi
done

# of pictures that changed or are gone
for small in "$folder"/*.png "$folder"/*.part; do
    [ -f "$small" ] && [ -z "${kept[$small]}" ] && rm -f -- "$small"
done

for ((i = 0; i < ${#missing[@]}; i += 2)); do
    while [ "$(jobs -rp | wc -l)" -ge 4 ]; do wait -n; done
    shrink "${missing[i + 1]}" "${missing[i]}" &
done
wait

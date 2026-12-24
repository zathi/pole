#!/bin/sh
# Run by wl-paste for each thing copied. Says what it was, one line each:
#   text <id> <%xx for each byte>
#   image <id> <width> <height>     and the picture is in $1/<id>.png
# Passwords are never kept: wl-paste says "sensitive", and older managers only
# leave their hint among the types.
# What was copied is also on the standard input. Left unread, a large picture fills the
# pipe, and a program that does one thing at a time, as wl-copy, never answers again.
exec </dev/null
[ "${CLIPBOARD_STATE:-data}" = data ] || exit 0
types=$(wl-paste --list-types 2>/dev/null) || exit 0
case $types in *x-kde-passwordManagerHint*) exit 0 ;; esac

umask 077
new="$1/new.$$"
trap 'rm -f "$new"' EXIT

case $types in
*text/plain* | *UTF8_STRING* | *STRING*)
    wl-paste --no-newline --type text 2>/dev/null | head -c 1000001 >"$new"
    size=$(wc -c <"$new")
    # a text this long is not something to pick from a list
    { [ "$size" -gt 0 ] && [ "$size" -le 1000000 ]; } || exit 0
    id=$(sha256sum <"$new" | cut -c1-16)
    printf 'text %s %s\n' "$id" "$(od -An -v -tx1 "$new" | tr -d ' \n' | sed 's/../%&/g')"
    ;;
*image/png*)
    wl-paste --type image/png >"$new" 2>/dev/null || exit 0
    id=$(sha256sum <"$new" | cut -c1-16)
    # the size is in the first bytes of a png
    set -- "$1" $(od -An -tu1 -j16 -N8 "$new")
    [ $# -eq 9 ] || exit 0
    mv "$new" "$1/$id.png"
    printf 'image %s %s %s\n' "$id" $((($2 << 24) + ($3 << 16) + ($4 << 8) + $5)) $((($6 << 24) + ($7 << 16) + ($8 << 8) + $9))
    ;;
esac

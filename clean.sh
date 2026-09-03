#!/bin/bash

find . -type f \( \
    -iname '*.jpg' -o -iname '*.jpeg' -o \
    -iname '*.png' -o -iname '*.gif' \
\) -print0 |
while IFS= read -r -d '' f; do

    ext="${f##*.}"
    tmp="$(mktemp --suffix=".$ext")"

    case "${f,,}" in

        *.jpg|*.jpeg)
            convert "$f" \
                -strip \
                -resize '1280x1280>' \
                -sampling-factor 4:2:0 \
                -quality 18 \
                "$tmp"
            ;;

        *.png)
            convert "$f" \
                -strip \
                -resize '1280x1280>' \
                -colorspace Gray \
                -colors 16 \
                PNG8:"$tmp"
            ;;

        *.gif)
            convert "$f" \
                -coalesce \
                -resize '800x800>' \
                -colors 32 \
                -layers Optimize \
                "$tmp"
            ;;
    esac

    if [ -s "$tmp" ] && [ "$(stat -c%s "$tmp")" -lt "$(stat -c%s "$f")" ]; then
        echo "REDUCIDO: $f"
        mv "$tmp" "$f"
    else
        echo "SIN MEJORA: $f"
        rm -f "$tmp"
    fi
done

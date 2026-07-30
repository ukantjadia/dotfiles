#!/bin/sh
# lf previewer -> SIXEL. Prefers chafa (robust, cell-sized, no tty query),
# falls back to img2sixel.
# args: $1=file  $2=width(cols)  $3=height(rows)  $4=x  $5=y

file="$1"; cols="$2"; rows="$3"

case "$(printf '%s' "$file" | tr '[:upper:]' '[:lower:]')" in
    *.jpg|*.jpeg|*.png|*.webp|*.bmp|*.gif|*.tiff|*.avif)
        # --- preferred: chafa, emits sixel sized directly in cells ---
        if command -v chafa >/dev/null 2>&1; then
            chafa -f sixels -s "${cols}x${rows}" --animate off "$file" 2>/dev/null
            exit 0
        fi

        # --- fallback: img2sixel (needs pixel size from measured cells) ---
        CELL_W=10; CELL_H=20
        cache="$HOME/.cache/wall/cellsize"
        [ -f "$cache" ] && read -r CELL_W CELL_H < "$cache" 2>/dev/null
        [ -n "$CELL_W" ] || CELL_W=10
        [ -n "$CELL_H" ] || CELL_H=20
        wpx=$(( cols * CELL_W )); hpx=$(( rows * CELL_H ))
        wcap=$(( hpx * 16 / 9 ))
        [ "$wpx" -gt "$wcap" ] && wpx=$wcap
        [ "$wpx" -lt 1 ] && wpx=400
        img2sixel -w "$wpx" "$file" </dev/null 2>/dev/null
        exit 0
        ;;
esac

# non-images: let lf fall back to its text preview
exit 0

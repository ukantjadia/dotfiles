#!/bin/sh
# Played by dunst on every notification EXCEPT Spotify (song-change spam).
# dunst passes: $1=appname $2=summary $3=body $4=icon $5=urgency
# and also exports DUNST_APP_NAME.

app="${1:-$DUNST_APP_NAME}"

# skip Spotify (any casing / "Spotify Free" etc.)
case "$app" in
    [Ss]potify*) exit 0 ;;
esac

# debounce: don't overlap sounds fired within DEBOUNCE seconds of each other
DEBOUNCE=1.5
stamp="${XDG_RUNTIME_DIR:-/tmp}/dunst-sound.stamp"
now=$(date +%s.%N)
if [ -f "$stamp" ]; then
    last=$(cat "$stamp" 2>/dev/null)
    # awk handles the float comparison; skip if elapsed < DEBOUNCE
    if awk "BEGIN{exit !($now-$last < $DEBOUNCE)}"; then
        exit 0
    fi
fi
printf '%s' "$now" > "$stamp"

exec mpv --no-video --no-terminal --really-quiet --volume=90 \
    "$HOME/morrowind_level_up.mp3"

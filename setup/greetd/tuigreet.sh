#!/bin/sh
# Rosé Pine Moon. The Linux VT quantizes RGB, so load the Moon colors into
# its per-console palette and address them by ANSI slot instead.
if [ "${TERM:-}" = linux ] && [ "$(tty)" = /dev/tty1 ] && [ -t 1 ]; then
    # ANSI slots 0–7: base, rose, subtle, gold, surface, iris, foam, text.
    printf '\033]P%s' 0232136 1ea9a97 2908caa 3f6c177 42a273f 5c4a7e7 69ccfd8 7e0def4
    theme='container=4;border=5;title=5;text=7;greet=1;prompt=6;input=7;time=2;action=6;button=3'
else
    theme='container=#2a273f;border=#c4a7e7;title=#c4a7e7;text=#e0def4;greet=#ea9a97;prompt=#9ccfd8;input=#e0def4;time=#908caa;action=#9ccfd8;button=#f6c177'
fi

exec /usr/bin/tuigreet --greeting 'Forever FOSS' --greet-align center \
    --time --time-format '%a, %b %d  /  %H:%M' --width 58 --container-padding 2 \
    --asterisks --theme "$theme" "$@"

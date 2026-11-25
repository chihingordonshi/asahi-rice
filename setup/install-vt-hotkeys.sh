#!/usr/bin/env bash
set -euo pipefail

here=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P)
keyboard=/dev/input/by-path/platform-23510c000.spi-cs-0-event-kbd
if [[ ! -c "$keyboard" ]]; then
    printf 'Built-in Apple SPI keyboard not found at %s\n' "$keyboard" >&2
    exit 1
fi
/usr/bin/python3 -I -c 'import evdev'

helper=/usr/local/libexec/asahi-vt-hotkeys.py
unit=/etc/systemd/system/vt-hotkeys.service
sudo install -D -o root -g root -m 0644 "$here/vt-hotkeys.py" "$helper"
sudo install -D -o root -g root -m 0644 "$here/vt-hotkeys.service" "$unit"
sudo restorecon "$helper" "$unit"
sudo systemctl daemon-reload
sudo systemctl enable vt-hotkeys.service
sudo systemctl restart vt-hotkeys.service

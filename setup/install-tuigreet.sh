#!/usr/bin/env bash
# Deploy greetd/tuigreet without stopping the current login manager.
set -euo pipefail

repo_root=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd -P)
source_dir="$repo_root/setup/greetd"
config=/etc/greetd/config.toml
backup="$config.before-tuigreet"
sessions=/etc/greetd/tuigreet-sessions
session=/usr/share/wayland-sessions/hyprland-uwsm.desktop

rpm -q --quiet greetd tuigreet hyprland-uwsm kbd || {
    printf 'Install greetd, tuigreet, hyprland-uwsm and kbd first.\n' >&2
    exit 1
}
test -r "$session"
sh -n "$source_dir/tuigreet.sh"

# Use a single real desktop entry, not --cmd, so tuigreet tells PAM/logind
# that this is a Wayland session. Keep the entry up to date with the RPM.
sudo install -d -o root -g root -m 0755 "$sessions"
sudo ln -sfnT "$session" "$sessions/${session##*/}"
sudo install -o root -g root -m 0644 "$source_dir/tuigreet.sh" /etc/greetd/tuigreet.sh
if sudo test -f "$config" && ! sudo cmp -s "$source_dir/config.toml" "$config" && ! sudo test -e "$backup"; then
    sudo cp -a -- "$config" "$backup"
fi
sudo install -o root -g root -m 0644 "$source_dir/config.toml" "$config"
scale_dropin=/etc/systemd/system/greetd.service.d/20-console-scale.conf
sudo install -D -o root -g root -m 0644 "$source_dir/20-console-scale.conf" "$scale_dropin"
if command -v restorecon >/dev/null 2>&1; then
    sudo restorecon -R /etc/greetd "${scale_dropin%/*}"
fi

# Fedora's SDDM and greetd both use the display-manager.service alias.
# Replace it directly; leave the old packages, files and running session alone.
sudo systemctl enable --force greetd.service
printf 'Tuigreet is configured for the next boot; this session was not stopped.\n'

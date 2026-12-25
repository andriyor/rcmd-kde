#!/bin/sh
# Symlink the user files to this repo and install the keyd config (asks for sudo).
# --user: skip the keyd part
set -eu
cd "$(dirname "$0")"
repo=$(pwd)

link() {
    mkdir -p "$(dirname "$2")"
    if [ -e "$2" ] && [ ! -L "$2" ]; then
        echo "$2 exists and is not a symlink; move it away first" >&2
        exit 1
    fi
    ln -sfn "$repo/$1" "$2"
}

link kwin "$HOME/.local/share/kwin/scripts/rcmd"
link systemd/rcmd-launch@.service "$HOME/.config/systemd/user/rcmd-launch@.service"
link bin/rcmd-reload "$HOME/.local/bin/rcmd-reload"

systemctl --user daemon-reload
kwriteconfig6 --file kwinrc --group Plugins --key rcmdEnabled true
qdbus6 org.kde.KWin /KWin reconfigure
"$repo/bin/rcmd-reload"

[ "${1:-}" = "--user" ] && exit 0

command -v keyd >/dev/null || { echo "Install keyd first, then rerun (Arch/Manjaro: sudo pacman -S keyd)" >&2; exit 1; }
keyd check keyd/default.conf
if [ -e /etc/keyd/default.conf ] && ! cmp -s keyd/default.conf /etc/keyd/default.conf; then
    sudo cp /etc/keyd/default.conf /etc/keyd/default.conf.bak
fi
sudo install -Dm644 keyd/default.conf /etc/keyd/default.conf
sudo systemctl enable --now keyd
sudo keyd reload

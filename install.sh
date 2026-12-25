#!/bin/sh
# Symlink the user files to this repo and install the keyd config (asks for sudo).
# From a release archive, the files are first copied to ~/.local/share/rcmd-kde.
# --user: skip the keyd part
set -eu
cd "$(dirname "$0")"
repo=$(pwd -P)

if [ ! -e .git ]; then
    app="$HOME/.local/share/rcmd-kde"
    mkdir -p "$app"
    app=$(cd "$app" && pwd -P)
    if [ "$repo" != "$app" ]; then
        rm -rf "$app"
        cp -a "$repo" "$app"
        repo=$app
        cd "$repo"
    fi
fi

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
link systemd/rcmd-assign@.service "$HOME/.config/systemd/user/rcmd-assign@.service"
link plasmoid "$HOME/.local/share/plasma/plasmoids/rcmd-kde"
link bin/rcmd-ctl "$HOME/.local/bin/rcmd-ctl"
link bin/rcmd-reload "$HOME/.local/bin/rcmd-reload"

systemctl --user daemon-reload
kwriteconfig6 --file kwinrc --group Plugins --key rcmdEnabled true
qdbus6 org.kde.KWin /KWin reconfigure
"$repo/bin/rcmd-reload"

[ "${1:-}" = "--user" ] && exit 0

command -v keyd >/dev/null || { echo "Install keyd first, then rerun (Arch/Manjaro: sudo pacman -S keyd)" >&2; exit 1; }
conf=$(mktemp)
trap 'rm -f "$conf"' EXIT
bin/rcmd-ctl keyd-config > "$conf" # keeps the trigger keys already chosen
keyd check "$conf"
sudo install -Dm644 -b -S .bak "$conf" /etc/keyd/default.conf
sudo systemctl enable --now keyd
sudo keyd reload

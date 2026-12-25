# rcmd-kde

Run-or-raise for KDE Plasma 6 on Wayland, like [rcmd](https://lowtechguys.com/rcmd/) on macOS:
hold the right Cmd key and press a letter to focus an app, or launch it if it isn't running.

- App already focused: pressing again cycles through its windows.
- Letter not assigned: focuses a running app whose name starts with it.

## Install

Needs Plasma 6 and [keyd](https://github.com/rvaiya/keyd).

    ./install.sh          # everything, asks for sudo
    ./install.sh --user   # without the keyd config

The user files are symlinks to this repo, so keep it in place.

## Configure

- **Apps:** edit `APPS` in `kwin/contents/code/main.js`, then run `rcmd-reload`.
  The WebStorm entry has a machine-specific `.desktop` name.
- **Keys:** edit `keyd/default.conf`, then run `./install.sh`.
  Find what a key sends with `sudo keyd monitor`.

Right Alt also triggers rcmd, because the MX Keys Mini sends it for right Cmd in Windows mode.
Right Alt + U is passed through, for typing `ґ` in the Ukrainian layout.

## How it works

1. KDE shortcuts can't tell right Meta from left, so keyd turns right Cmd + letter into Ctrl+Alt+Meta + letter.
2. The KWin script registers those shortcuts and focuses the matching window.
3. If there is none, it starts `rcmd-launch@<app>.service`, since KWin scripts can't launch programs themselves.

If keyd ever locks up the keyboard, Backspace + Escape + Enter force-quits it.

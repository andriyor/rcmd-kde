# rcmd-kde

Run-or-raise for KDE Plasma 6 on Wayland, like [rcmd](https://lowtechguys.com/rcmd/) on macOS:
hold the right Cmd key and press a letter to focus an app, or launch it if it isn't running.

https://github.com/user-attachments/assets/2797fc72-72c7-41d7-8a7d-75df277b5fef

![Overlay with app letters](https://github.com/user-attachments/assets/137857e4-5ff6-48e5-a1d4-2710f8791c7d)

- **Automatic letters:** every running app gets the first letter of its name. Apps with the same letter take turns,
  starting with the assigned one: with Z assigned to Zen, right Cmd + Z opens Zen and Z again goes to Zed.
  To give the other apps their next free letter instead, turn off sharing in the settings.
- **Assign a letter:** right Cmd + Shift + letter gives it to the focused app; again removes it.
  Assigned apps are launched if they aren't running.
- **Press again when focused:** next window with the same letter, or hide if there is only one. Or choose to
  hide, stay within the app's windows, go from app to app, or show all its windows. The arrow next to an assigned app
  sets this for its letter only.
- **Hold right Cmd:** shows all apps with their letters.
- **Panel widget:** app list, letters, pause switch and settings.

## Panel popup and settings

<img src="https://github.com/user-attachments/assets/1d3d7424-9f2d-4041-9d68-cffa33de57f5" alt="Panel popup" width="280">

<img src="https://github.com/user-attachments/assets/10709e03-ba81-41df-8352-d0f1783cfbca" alt="Settings: General" width="600">

<img src="https://github.com/user-attachments/assets/56513d03-e2d3-4182-a6c0-9e0f2c5ce857" alt="Settings: Apps" width="600">

## Install

Needs Plasma 6 on Wayland and [keyd](https://github.com/rvaiya/keyd). Download the package for your distro from the
[latest release](https://github.com/andriyor/rcmd-kde/releases/latest) and install it:

    sudo pacman -U ./rcmd-kde-*.pkg.tar.zst                         # Arch, Manjaro
    sudo apt install ./rcmd-kde_*.deb                               # Debian 13, Ubuntu 26.04
    sudo dnf install ./rcmd-kde-*.rpm                               # Fedora
    sudo zypper install --allow-unsigned-rpm ./rcmd-kde-*.rpm       # openSUSE Tumbleweed

Fedora doesn't package keyd; there is a third-party [COPR](https://copr.fedorainfracloud.org/coprs/alternateved/keyd/):
`sudo dnf copr enable alternateved/keyd && sudo dnf install keyd`.

Then turn it on, as your own user. This replaces `/etc/keyd/default.conf`, keeping the old one as `default.conf.bak`:

    rcmd-ctl setup

Last, right-click the panel > Add or Manage Widgets, and add "rcmd".

### Other distros

Also needs python-gobject. Extract `rcmd-kde-*.tar.gz` from the release and run in its folder:

    ./install.sh          # everything, asks for sudo
    ./install.sh --user   # without the keyd config

The files are copied to `~/.local/share/rcmd-kde`, so the extracted folder can be deleted.
In a git clone, `install.sh` symlinks to the repo instead, so keep it in place.
Files installed this way take priority over a package, so don't use both.

## Configure

Click the panel icon to change letters, or open its settings for everything else.
Settings are stored in `~/.config/kwinrc`, group `Script-rcmd`; `rcmd-ctl` changes them from a terminal.

Right Alt is a trigger by default, because the MX Keys Mini sends it for right Cmd in Windows mode.
Right Alt + U is passed through, for typing `ґ` in the Ukrainian layout.
`keyd/default.conf` is the template for the keyd config. Find what a key sends with `sudo keyd monitor`.

## How it works

1. KDE shortcuts can't tell right Meta from left, so keyd turns right Cmd + letter into Ctrl+Alt+Meta + letter.
2. The KWin script registers those shortcuts and focuses the matching window.
3. If there is none, it starts `rcmd-launch@<app>.service`, since KWin scripts can't launch programs themselves.
4. The widget (`plasmoid/`) shares the letter rules with the KWin script, and saves settings with `rcmd-ctl`.
   Switching works without the widget.

After editing the KWin script, run `node --test tests/` and `rcmd-reload`. Widget changes need a new Plasma session
(`systemctl --user restart plasma-plasmashell`); `plasmawindowed rcmd-kde` tests them in a window.

If keyd ever locks up the keyboard, Backspace + Escape + Enter force-quits it.

## Todo

Enhancements, most useful first. Most come from [rcmd on macOS](docs/macos-rcmd/README.md).

- [ ] Search while holding right Cmd: keep typing to narrow down, so Z, E, D goes straight to Zed instead of Zen
- [ ] Pick an app in the overlay with a number or Tab
- [ ] Right Cmd + `` ` `` cycles the current app's windows, whatever its letter is set to; Shift goes backwards
- [ ] Right Cmd + `-` hides apps, right Cmd + `=` opens the popup
- [ ] Filter field and window counts in the popup
- [ ] Single App Mode: hide all other apps when switching

Project:

- [ ] Test the full `install.sh` on a clean system
- [ ] Add an uninstall script
- [ ] Publish to the KDE Store and AUR
- [x] [Windows version](https://github.com/andriyor/rcmd-windows) ([plan](docs/windows-plan.md))

## Technical decisions

- **keyd for the trigger key.** It works below the desktop, so it can tell right Cmd from left on Wayland. The cost is
  a system service that needs sudo to set up. Only the key mapping lives there; apps and letters don't.
- **Ctrl+Alt+Meta as the signal.** keyd sends an ordinary shortcut that nothing else is likely to use, so KDE's normal
  global shortcuts do the rest and the widget can see when the trigger is held.
- **A KWin script for switching.** On Wayland an ordinary program can't list or focus other apps' windows; the window
  manager can. It also keeps working when the panel or widget doesn't.
- **systemd user services for launching.** KWin scripts can't start programs, but they can call systemd over D-Bus.
  Launched apps then don't depend on KWin.
- **One file for the letter rules.** The widget imports the KWin script's `main.js`, so the overlay can't show a
  different letter than the one that works. In exchange, code that touches KWin has to stay inside `start()`.
- **Letters depend only on settings,** never on what is running, so an app's letter doesn't move around.
- **The assigned app goes first** on its letter, even if another app was used more recently, so the first press always
  does the same thing.
- **Settings in `kwinrc`,** where KWin scripts can read them. All writes go through `rcmd-ctl`, so the widget, the
  hotkey and the terminal follow the same path.
- **Symlinks instead of a package.** In a clone, edits apply without a build or install step, but the repo has to stay
  in place. `./build.sh` makes the release archive and the deb, rpm and Arch packages from the same files.
- **No window grid or saved layouts.** KDE's Overview already covers most of that; see
  [how rcmd works on macOS](docs/macos-rcmd/README.md) for what the original does.
- **Windows would be a separate repo.** Almost nothing but the letter rules carries over; see the
  [plan](docs/windows-plan.md).

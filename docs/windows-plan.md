# rcmd for Windows

Goal: hold right Alt or right Win and press a letter to focus or launch an app, with the same rules as rcmd-kde.

## Open decisions
- Trigger: right Alt by default, right Win as an option. OK?
- `ґ` in the Ukrainian layout: pass right Alt + U through, as on KDE?
- Separate repo `rcmd-windows`, MIT: private for the prototype, public if it passes the week of testing. OK?
- Testing needs a real Windows PC.

## Step 1: AutoHotkey v2 prototype
- Catch right Alt + letter by physical key, so it works in any layout; handle AltGr's extra Ctrl.
- List normal windows, skipping hidden, tool and cloaked ones; group them by app.
- Port the letter rules: assigned app first, then automatic first letters.
- Port "press again": next window, next app, hide, do nothing, with a choice per letter.
- Launch assigned apps that aren't running, including Store apps.
- Keep assignments in a small config file.

## Go / no-go: use it for a week
- Switching brings the window forward every time, not just a flashing taskbar button.
- Typing, `ґ` and normal shortcuts still work, and no key gets stuck.
- If focus stays unreliable after trying the known workarounds, stop here.

## Step 2: real app in C# (.NET, WPF)
- Keyboard hook, window switching and the letter rules as separate parts; test against switching cases shared with rcmd-kde, which owns that file.
- Tray icon with the app list, letters and pause.
- Overlay while the key is held; right Alt + Shift + letter assigns the focused app.
- Settings window, start with Windows, multiple monitors and display scaling.

## Step 3: release
- GitHub Actions build, a portable zip first, then winget.
- README with a demo; explain the SmartScreen warning and why it reads the keyboard.

## Known limits
- Doesn't work while an administrator window is focused, unless it also runs as administrator.
- Not in the first version: search, window thumbnails, virtual desktops.

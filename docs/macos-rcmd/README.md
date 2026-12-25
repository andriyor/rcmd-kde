# How rcmd works on macOS

Reference for rcmd-kde: what the original [rcmd](https://lowtechguys.com/rcmd/) (version 3.8.14) does.
Settings below are the ones from `rcmd settings schema`, with the values used when these screenshots were taken.

## App switching

Hold the trigger key (right ⌘) and press a letter: rcmd focuses the app with that letter, or launches it if it
isn't running.

- **Letters:** each app gets a letter. An "assign letter" hotkey gives a letter to the focused app.
  Several apps can share a letter; pressing it again goes to the next app with that letter.
- **Letter of the app you're already in:** hides it. Other choices: cycle its windows, show all its windows,
  go to the next app, or do nothing.
- **Which windows come forward:** all windows when the app has one, only those on the current Space when it has
  several.
- **Timing:** in "launcher" mode the app panel appears after holding the key for 350 ms; a quick press and release
  switches with no interface. The app activates on press or on release, adapting to how fast you type.
  A second letter fuzzy-searches app names (for example Zed vs Zen).
- **Action keys:** trigger + `-` hides apps, trigger + `=` opens the rcmd menu.
- **Optional:** Single App Mode (hide every other app on each switch) and a hotkey that focuses an app and hides the
  rest.

## Menu bar popover

![Menu bar popover](menu-bar-popover.png)

Clicking the menu bar icon opens "Assigned Keys":

- **Static (assigned) apps** with their letter on the right. The red button removes the letter; the arrow next to an
  app name opens its options, and a number there (Edge 2, Obsidian 2) counts its windows.
- **Filter apps** field and a sort menu (by name, ascending or descending).
- **Save current windows:** saves the current window layout as a stage.
- **Settings**, **App Info** and **Quit** buttons.
- **How to use rcmd:** a short cheat sheet: right ⌘ + letter focuses the assigned app, right ⌘ + right ⌥ + letter
  assigns a letter to the focused app, right ⌥ + typing searches windows and tabs. A keyboard strip below shows where
  the trigger modifiers are.

## App panel

![App switcher](app-switcher.png)

Running apps with a number each; press the number to pick one. Tab cycles, ⇧ reverses, `.` ignores an app,
Esc cancels.

## Window switcher

![Window switcher](window-switcher.png)

Opened by holding right ⌥. A fuzzy-searchable grid of window thumbnails, each with a number. F1–F5 switch tabs:

- **F1 Lenses:** what's inside an app (tabs, sessions, projects)
- **F2 Windows:** the window grid
- **F3 All Windows:** toggle
- **F4 Stages:** saved window layouts
- **F5 Recently Closed:** windows closed recently

## Command line

The `rcmd` command controls everything from scripts: inspect and control apps, windows, Spaces and stages, read and
change settings, and show the panels (`rcmd osd app`, `rcmd osd window`, ...).

## Compared with rcmd-kde

rcmd-kde covers app switching: automatic letters, shared letters, assigning, pressing again, and the overlay while
the key is held. It has no window switcher, Lenses, Stages, search or command-line tool.

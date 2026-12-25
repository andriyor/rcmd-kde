# Switching tests

    node --test tests/

`switching.json` describes how letters and switching behave, without anything specific to KDE, so other versions can
use the same cases. `switching.test.js` runs them against the KWin script with a simulated desktop.

- `letters`: the letter an app gets. `assignments` and `share` are optional.
- `switching`: `windows` are `[app id, window name]` from bottom to top, `active` is the focused one, and `press` is
  the letters pressed with right Cmd, one after another. `expect` has one result per press: the focused window,
  `hidden`, `launch <app id>` or `show all windows`.
- `assignments` look like `letter=app id|window class|action`, separated by commas. Missing settings have their defaults.

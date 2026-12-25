# Demo video: how to recreate it

Everything needed to rebuild the video in the README, or to brief a person or an AI to make a new version.

## Brief

A 29-second, 1920×1080, 60 fps animated demo of rcmd-kde. No voice or music, only mechanical key sounds, and it must
make sense muted.

**Message:** most of the time you already know which app you want, so there is no need to search through Alt+Tab or
hunt for an icon in the panel. Press right ⌘ and its letter.

It is an animation, not a screen recording: real app icons, but simplified mock windows (grey and coloured bars instead
of text), so nothing private is visible. One browser (Chrome) and one code editor (VS Code).

## Storyboard

| Time (s) | Text on screen | What happens |
|---|---|---|
| 0–3 | You already know / which app you want. | Text rises in, then the Chrome icon pops up below it |
| 3–7.8 | So why search through **Alt+Tab**? | Desktop with Konsole focused. The switcher shows Konsole, Telegram, VS Code, Dolphin, Spotify, Obsidian, Chrome, Discover, Settings. Tab is pressed 7 times, each adding a keycap, and overshoots Chrome to Discover; ⇧Tab goes back |
| 7.8–12 | Or hunt for it in the **panel**? | Zoom in on the panel. The cursor stops at VS Code, Telegram and Spotify, with tooltips, then clicks Chrome, the last icon |
| 12–14 | Just press its letter. | Text only |
| 14–16.9 | [right ⌘] + [C] Chrome | Keys go down and turn blue, Chrome opens at once over Konsole |
| 16.9–21.5 | V VS Code, S Spotify, T Telegram, O Obsidian | One switch about every second |
| 21.5–25.1 | Forgot a letter? Just hold **right ⌘** | The overlay appears: 10 apps with letters, blue for assigned, outlined for automatic |
| 25.2–29 | rcmd-kde / Know the app. Press the letter. | ⌘ logo, "Free and open source, for KDE Plasma 6 on Wayland", github.com/andriyor/rcmd-kde |

Exact press times: Alt 4.1; Tab 4.3, 4.62, 4.94, 5.26, 5.58, 5.86, 6.12; ⇧Tab 6.95; mouse click 11.35;
C 14.7; V 16.9; S 17.95; T 19; O 20.05 (⌘ goes down 0.06 s before each letter); ⌘ held 22.3–25.

## Look

- **Font:** Noto Sans, bold headlines (128 px on text-only scenes, 76 px above the desktop), white with a soft shadow.
- **Colours:** highlighted words `#7fd6ff`, pressed keys and selections `#3daee9` (Breeze blue), keycaps `#f3f5f6`.
- **Background:** dark navy gradient (`#10263f` to `#1a1d3d`) with four large, slowly drifting glows and light grain
  to avoid banding. Two of the glows take the colour of the current app and fade over 0.45 s: Chrome red and yellow,
  VS Code blue, Spotify green, Telegram light blue, Obsidian purple.
- **Desktop:** 1360×765 rounded frame in the lower part, with one large window and a bottom panel.
- **Motion:** text rises 36 px while fading in; windows appear in about 0.1 s, so switching feels instant.

## Sound

NovelKeys Cream recordings from [kbsim](https://github.com/tplai/kbsim) (MIT, `src/assets/audio/cream`): a press and a
quieter release for every key, the larger-key recordings for Alt, Tab and ⌘, small random pitch and volume changes,
a faint room echo. The loudest moment of each press lands exactly on the visible press.
The mouse click is a Box Navy release from the same project, pitched up.

## Build

The animation is one HTML page with a `render(seconds)` function, captured frame by frame, so a rebuild
looks the same. The source is not in this repo; it is kept next to the original video, in `rcmd-kde/source`:

| File | Contains |
|---|---|
| `index.html` | All scenes. `PR` = letters and apps, `TB`/`BACK` = Tab presses, `SW` = switcher, `PN` = panel, `GL` = glow colours, `B` = mock windows |
| `snd.py` | Soundtrack; key times must match `index.html` |
| `qcap.py` | Captures frames with Qt WebEngine and checks a number stamped below each frame, because captures can lag |
| `ico/`, `samples/` | App icons (256 px PNG) and key recordings |
| `build.sh` | Runs it all: `./build.sh out.mp4` |

Needs ffmpeg, numpy, PySide6 with WebEngine, and Noto Sans. If the length changes, update `29` in `qcap.py` and `snd.py`
and the frame count in `build.sh`.

## Publish

GitHub limits videos to 10 MB on free accounts; raise `-crf` in `build.sh` if the file is larger.

    gh issue comment 1 -R andriyor/rcmd-kde --body "Demo video" --attach ./rcmd-kde.mp4

Then put the new `user-attachments` link from that comment on its own line in the README. Keep the comment.

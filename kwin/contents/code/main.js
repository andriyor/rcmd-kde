// Right Meta + letter -> run or raise. After editing, run: rcmd-reload
//
// letter: [window class (substring, lowercase), .desktop name to launch]
// Letters not listed here focus any running app whose name starts with that letter.
const APPS = {
    k: ["konsole",  "org.kde.konsole"],
    o: ["obsidian", "md.obsidian.Obsidian"],
    s: ["spotify",  "com.spotify.Client"],
    t: ["telegram", "org.telegram.desktop"],
    v: ["vivaldi",  "vivaldi-stable"],
    w: ["webstorm", "jetbrains-webstorm-d65ceace-9911-4012-b5c0-c21033981aa8"],
    z: ["zen",      "app.zen_browser.zen"],
};

function names(w) {
    return [String(w.resourceClass), String(w.desktopFileName)].map(s => s.toLowerCase());
}

function matches(w, letter) {
    const app = APPS[letter];
    if (app) return names(w).some(n => n.includes(app[0]));
    // "org.kde.dolphin" -> "dolphin", "org.telegram.desktop" -> "telegram"
    return names(w).some(n => n.replace(/\.desktop$/, "").split(".").pop().startsWith(letter));
}

function runOrRaise(letter) {
    // stackingOrder is bottom -> top
    const wins = workspace.stackingOrder.filter(w => w.normalWindow && !w.skipTaskbar && matches(w, letter));

    if (!wins.length) {
        if (APPS[letter]) {
            callDBus("org.freedesktop.systemd1", "/org/freedesktop/systemd1",
                     "org.freedesktop.systemd1.Manager", "StartUnit",
                     "rcmd-launch@" + APPS[letter][1] + ".service", "replace");
        }
        return;
    }

    // App already focused: go to its bottom window, so repeated presses cycle through all.
    const target = wins.includes(workspace.activeWindow) ? wins[0] : wins[wins.length - 1];
    target.minimized = false;
    workspace.raiseWindow(target);
    workspace.activeWindow = target;
}

for (const c of "abcdefghijklmnopqrstuvwxyz") {
    registerShortcut("rcmd-" + c, "rcmd: " + c.toUpperCase(), "Meta+Ctrl+Alt+" + c.toUpperCase(), () => runOrRaise(c));
}

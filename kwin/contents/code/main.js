// Trigger + letter -> run or raise. Trigger + Shift + letter -> assign letter to the focused app.
//
// Settings live in kwinrc, group [Script-rcmd]; change them from the panel widget or with rcmd-ctl.
// The widget imports this file too (as engine.js) to share the letter rules, so everything that
// touches KWin must stay inside functions called from start().

function norm(id) {
    return String(id || "").toLowerCase()
        .replace(/\.desktop$/, "")
        // JetBrains Toolbox: jetbrains-webstorm-<uuid>
        .replace(/-[0-9a-f]{8}(-[0-9a-f]{4}){3}-[0-9a-f]{12}$/, "");
}

// "org.kde.dolphin" -> "dolphin", "org.telegram.desktop" -> "telegram"
function shortName(id) {
    return norm(id).split(".").pop();
}

// "v=vivaldi-stable|vivaldi|hide,k=org.kde.konsole" -> {v: {id, cls, action}, k: {id, cls, action}}
// action: what pressing the letter again does; empty = the global whenFocused setting
function parseAssignments(text) {
    const result = {};
    for (const part of String(text || "").split(",")) {
        const m = part.match(/^([a-z])=([^|]+)(?:\|([^|]*))?(?:\|([^|]*))?$/);
        if (m) result[m[1]] = { id: m[2], cls: m[3] || "", action: m[4] || "" };
    }
    return result;
}

function isAssignedApp(assignment, ids) {
    const wanted = [norm(assignment.id), norm(assignment.cls)].filter(s => s);
    return ids.some(id => wanted.includes(norm(id)));
}

function assignedLetter(ids, assignments) {
    return Object.keys(assignments).find(l => isAssignedApp(assignments[l], ids)) || "";
}

// First letter of the app's name. With share off, letters assigned to another app are skipped.
// It depends only on the settings, never on what else is running, so an app's letter does not
// move around.
function letterFor(ids, assignments, automatic, share) {
    const assigned = assignedLetter(ids, assignments);
    if (assigned || !automatic) return assigned;
    const id = ids.find(s => s) || "";
    return shortName(id).split("").find(c => c >= "a" && c <= "z" && (share || !assignments[c])) || "";
}

// ---- KWin side ----

const hiddenByUs = {}; // app -> windows minimized by the "hide" action

function setting(key, fallback) {
    return String(readConfig(key, fallback));
}

function windowIds(w) {
    return [String(w.desktopFileName || ""), String(w.resourceClass || "")];
}

function appOf(w) {
    return norm(windowIds(w).find(s => s));
}

function startUnit(unit) {
    callDBus("org.freedesktop.systemd1", "/org/freedesktop/systemd1",
             "org.freedesktop.systemd1.Manager", "StartUnit", unit, "replace");
}

function focus(w) {
    for (const h of hiddenByUs[appOf(w)] || []) {
        if (workspace.stackingOrder.includes(h)) h.minimized = false;
    }
    delete hiddenByUs[appOf(w)];
    w.minimized = false;
    workspace.raiseWindow(w);
    workspace.activeWindow = w;
}

function hide(wins) {
    hiddenByUs[appOf(wins[0])] = wins.filter(w => !w.minimized);
    for (const w of wins) w.minimized = true;
}

function whenFocused(wins, active, action) {
    const app = appOf(active);
    const sameApp = wins.filter(w => appOf(w) === app);

    if (action === "hide") return hide(sameApp);
    if (action === "expose") {
        callDBus("org.kde.kglobalaccel", "/component/kwin", "org.kde.kglobalaccel.Component",
                 "invokeShortcut", "ExposeClass");
        return;
    }
    if (action === "cycle-windows") {
        if (sameApp.length > 1) focus(sameApp[0]);
        return;
    }
    if (action === "cycle-apps") {
        // Top window of each other app, most recent first; take the least recent app.
        const tops = {};
        for (const w of wins.slice().reverse()) {
            if (appOf(w) !== app && !tops[appOf(w)]) tops[appOf(w)] = w;
        }
        const next = Object.values(tops).pop();
        if (next) focus(next);
        return;
    }
    if (action === "adaptive") {
        // Several windows: the bottom one is next, so repeated presses visit them all.
        if (wins.length > 1) focus(wins[0]);
        else hide(sameApp);
    }
}

function switchTo(letter) {
    if (setting("enabled", "true") !== "true") return;
    const assignments = parseAssignments(setting("assignments", ""));
    const automatic = setting("automaticLetters", "true") === "true";
    const share = setting("shareLetters", "true") === "true";
    // stackingOrder is bottom -> top
    const wins = workspace.stackingOrder.filter(w => w.normalWindow && !w.skipTaskbar
        && letterFor(windowIds(w), assignments, automatic, share) === letter);

    const active = workspace.activeWindow;
    if (wins.includes(active)) {
        const own = assignments[letter] ? assignments[letter].action : "";
        // An own action that stays within the assigned app only applies there: from another app
        // with this letter, go to the assigned one.
        const leaves = !own || own === "cycle-apps" || own === "adaptive";
        if (leaves || isAssignedApp(assignments[letter], windowIds(active))) {
            whenFocused(wins, active, own || setting("whenFocused", "adaptive"));
            return;
        }
    }
    // The assigned app goes first, even if another app with this letter was used more recently
    const assigned = assignments[letter]
        ? wins.filter(w => isAssignedApp(assignments[letter], windowIds(w))) : [];
    if (assigned.length) {
        focus(assigned[assigned.length - 1]);
    } else if (assignments[letter] && setting("launch", "true") === "true") {
        startUnit("rcmd-launch@" + assignments[letter].id + ".service");
    } else if (wins.length) {
        focus(wins[wins.length - 1]);
    }
}

function assignActive(letter) {
    const w = workspace.activeWindow;
    if (setting("enabled", "true") !== "true" || !w || !w.normalWindow) return;
    const safe = /^[A-Za-z0-9_.-]+$/; // characters allowed in a systemd instance name
    const ids = windowIds(w).filter(s => safe.test(s));
    if (ids.length) startUnit("rcmd-assign@" + [letter].concat(ids).join(":") + ".service");
}

function start() {
    for (const c of "abcdefghijklmnopqrstuvwxyz") {
        const C = c.toUpperCase();
        registerShortcut("rcmd-" + c, "rcmd: " + C, "Meta+Ctrl+Alt+" + C, () => switchTo(c));
        registerShortcut("rcmd-assign-" + c, "rcmd: assign " + C + " to the focused app",
                         "Meta+Ctrl+Alt+Shift+" + C, () => assignActive(c));
    }
}

if (typeof registerShortcut === "function") start();

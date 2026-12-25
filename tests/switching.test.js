const assert = require("node:assert");
const fs = require("node:fs");
const path = require("node:path");
const test = require("node:test");
const vm = require("node:vm");

const source = fs.readFileSync(path.join(__dirname, "../kwin/contents/code/main.js"), "utf8");
const cases = JSON.parse(fs.readFileSync(path.join(__dirname, "switching.json"), "utf8"));

// Just enough of KWin's scripting API
function desktop({ settings, windows, active }) {
    const stack = windows.map(([id, name]) => ({
        name, desktopFileName: id, resourceClass: id, normalWindow: true, skipTaskbar: false, minimized: false,
    }));
    const workspace = {
        stackingOrder: stack,
        activeWindow: stack.find(w => w.name === active),
        raiseWindow: w => stack.push(...stack.splice(stack.indexOf(w), 1)),
    };
    const shortcuts = {};
    let called = "";
    vm.runInNewContext(source, {
        workspace,
        readConfig: (key, fallback) => settings[key] ?? fallback,
        registerShortcut: (name, title, keys, run) => shortcuts[name] = run,
        callDBus: (service, object, iface, method, argument) => {
            called = argument === "ExposeClass" ? "show all windows"
                : argument.replace(/^rcmd-launch@(.*)\.service$/, "launch $1");
        },
    });
    return letter => {
        called = "";
        shortcuts["rcmd-" + letter]();
        if (workspace.activeWindow?.minimized) workspace.activeWindow = null;
        return called || (workspace.activeWindow?.name ?? "hidden");
    };
}

for (const c of cases.switching) {
    test(c.name, () => {
        const press = desktop(c);
        assert.deepStrictEqual(c.press.split("").map(press), c.expect);
    });
}

const engine = vm.createContext({});
vm.runInContext(source, engine);

for (const c of cases.letters) {
    test("letter: " + c.name, () => {
        const assignments = engine.parseAssignments(c.assignments);
        assert.strictEqual(engine.letterFor([c.app], assignments, true, c.share ?? true), c.letter);
    });
}

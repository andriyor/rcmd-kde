import QtQuick
import org.kde.plasma.plasma5support as P5Support

// Runs rcmd-ctl. `state` holds the last result of `rcmd-ctl state`.
Item {
    id: ctl

    property var state_: ({ settings: {}, assignments: "", apps: {}, triggers: [] })
    property string error: ""
    property int serial: 0
    property var callbacks: ({})

    function run(args, callback) {
        const quoted = args.map(a => "'" + String(a).replace(/'/g, "'\\''") + "'").join(" ");
        // the trailing comment keeps repeated commands distinct
        const command = "\"$HOME/.local/bin/rcmd-ctl\" " + quoted + " # " + (++serial);
        callbacks[command] = callback;
        source.connectSource(command);
    }

    function refresh() {
        run(["state"], out => state_ = JSON.parse(out));
    }

    // Run a command that changes something, then re-read the state
    function change(args) {
        run(args, () => refresh());
    }

    P5Support.DataSource {
        id: source
        engine: "executable"
        onNewData: (command, data) => {
            disconnectSource(command);
            const callback = ctl.callbacks[command];
            delete ctl.callbacks[command];
            ctl.error = data["exit code"] === 0 ? "" : (data["stderr"].trim() || i18n("rcmd-ctl failed"));
            if (data["exit code"] === 0 && callback) callback(data["stdout"]);
            else if (data["exit code"] !== 0) console.warn("rcmd:", ctl.error);
        }
    }

    Component.onCompleted: refresh()
}

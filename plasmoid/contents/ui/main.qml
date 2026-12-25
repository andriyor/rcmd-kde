import QtQuick
import QtQuick.Layouts
import org.kde.kirigami as Kirigami
import org.kde.plasma.plasmoid
import org.kde.plasma.core as PlasmaCore
import org.kde.plasma.private.keyboardindicator as KeyboardIndicator
import org.kde.taskmanager as TaskManager
import "engine.js" as Engine

PlasmoidItem {
    id: root

    readonly property var settings: ctl.state_?.settings ?? {}
    readonly property bool active: settings.enabled !== "false"
    // [{letter, assigned, action, id, name, icon, row}]; row is -1 when the app is not running
    property var apps: []

    Plasmoid.icon: "preferences-desktop-keyboard-shortcut"
    toolTipMainText: "rcmd"
    toolTipSubText: active ? i18n("Hold right Cmd and press a letter") : i18n("Paused")

    function updateApps() {
        const Role = TaskManager.AbstractTasksModel;
        const assignments = Engine.parseAssignments(ctl.state_.assignments);
        const automatic = ctl.state_.settings.automaticLetters !== "false";
        const share = ctl.state_.settings.shareLetters !== "false";
        const list = [];
        const seen = {};
        for (let row = 0; row < tasks.count; row++) {
            const index = tasks.makeModelIndex(row);
            if (!tasks.data(index, Role.IsWindow) || tasks.data(index, Role.SkipTaskbar)) continue;
            const id = String(tasks.data(index, Role.AppId));
            const key = Engine.norm(id);
            if (seen[key]) continue;
            seen[key] = true;
            const ids = [id];
            const letter = Engine.letterFor(ids, assignments, automatic, share);
            list.push({
                letter: letter,
                assigned: Engine.assignedLetter(ids, assignments) !== "",
                action: assignments[Engine.assignedLetter(ids, assignments)]?.action ?? "",
                id: id,
                name: String(tasks.data(index, Role.AppName) || id),
                icon: tasks.data(index, Qt.DecorationRole),
                row: row
            });
        }
        for (const letter of Object.keys(assignments)) {
            if (list.some(a => a.assigned && a.letter === letter)) continue;
            const app = ctl.state_.apps[letter];
            list.push({ letter: letter, assigned: true, id: assignments[letter].id,
                        name: app?.name ?? assignments[letter].id, icon: app?.icon ?? "", row: -1,
                        action: assignments[letter].action });
        }
        list.sort((a, b) => (a.letter || "zz").localeCompare(b.letter || "zz")
            || b.assigned - a.assigned || a.name.localeCompare(b.name));
        apps = list;
    }

    function open(app) {
        if (app.row >= 0) tasks.requestActivate(tasks.makeModelIndex(app.row));
        else ctl.run(["launch", app.id]);
        expanded = false;
    }

    onExpandedChanged: () => { if (root.expanded) ctl.refresh(); }

    Ctl {
        id: ctl
        onState_Changed: root.updateApps()
    }

    TaskManager.TasksModel {
        id: tasks
        groupMode: TaskManager.TasksModel.GroupDisabled
        onCountChanged: updateTimer.restart()
        onDataChanged: updateTimer.restart()
    }

    Timer {
        id: updateTimer
        interval: 100
        onTriggered: root.updateApps()
    }

    // keyd turns the held trigger into Ctrl+Alt+Meta
    KeyboardIndicator.KeyState { id: meta; key: Qt.Key_Meta }
    KeyboardIndicator.KeyState { id: ctrl; key: Qt.Key_Control }
    KeyboardIndicator.KeyState { id: alt; key: Qt.Key_Alt }
    readonly property bool held: meta.pressed && ctrl.pressed && alt.pressed

    onHeldChanged: {
        if (held && active && settings.overlay !== "false") {
            ctl.refresh(); // letters may have been assigned with the hotkey
            overlayTimer.restart();
        } else {
            overlayTimer.stop();
            overlay.visible = false;
        }
    }

    Timer {
        id: overlayTimer
        interval: Number(root.settings.overlayDelay) || 300
        onTriggered: overlay.visible = root.held && root.apps.length > 0
    }

    Overlay {
        id: overlay
        apps: root.apps.filter(a => a.letter)
        screen: Plasmoid.containment.screenGeometry
    }

    Plasmoid.contextualActions: [
        PlasmaCore.Action {
            text: root.active ? i18n("Pause rcmd") : i18n("Resume rcmd")
            icon.name: root.active ? "media-playback-pause" : "media-playback-start"
            onTriggered: ctl.change(["set", "enabled", root.active ? "false" : "true"])
        }
    ]

    compactRepresentation: MouseArea {
        hoverEnabled: true
        onClicked: root.expanded = !root.expanded
        Kirigami.Icon {
            anchors.centerIn: parent
            width: Math.min(parent.width, parent.height, Kirigami.Units.iconSizes.medium)
            height: width
            source: Qt.resolvedUrl("../icons/rcmd.svg")
            isMask: true
            color: Kirigami.Theme.textColor
            active: parent.containsMouse
            opacity: root.active ? 1 : 0.4
        }
    }

    fullRepresentation: Popup {
        apps: root.apps
        active: root.active
        error: ctl.error
        onOpenRequested: app => root.open(app)
        onAssignRequested: (app, letter) => ctl.change(["assign", letter, app.id])
        onActionRequested: (letter, action) => ctl.change(["action", letter, action])
        onUnassignRequested: letter => ctl.change(["unassign", letter])
        onActiveToggled: value => ctl.change(["set", "enabled", value ? "true" : "false"])
        onConfigureRequested: Plasmoid.internalAction("configure").trigger()
    }
}

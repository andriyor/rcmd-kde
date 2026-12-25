import QtQuick
import QtQuick.Controls as QQC2
import QtQuick.Layouts
import org.kde.kcmutils as KCM
import org.kde.kirigami as Kirigami

KCM.SimpleKCM {
    id: page

    property bool loaded: false
    readonly property var saved: ctl.state_.settings
    readonly property var current: ({
        automaticLetters: String(automatic.checked),
        shareLetters: String(share.checked),
        launch: String(launch.checked),
        whenFocused: whenFocused.currentValue ?? "",
        overlay: String(overlay.checked),
        overlayDelay: String(delay.value)
    })
    readonly property var chosenTriggers: triggerRepeater.model.filter((t, i) => triggerRepeater.checks[i]).map(t => t.key)
    readonly property bool triggersChanged: loaded
        && chosenTriggers.slice().sort().join() !== ctl.state_.triggers.slice().sort().join()
    // picked up by Plasma's settings dialog to enable Apply
    readonly property bool unsavedChanges: loaded
        && Object.keys(current).some(k => current[k] !== saved[k])

    function saveConfig() {
        if (!unsavedChanges) return;
        const args = ["set"];
        for (const key of Object.keys(current)) args.push(key, current[key]);
        ctl.change(args);
    }

    Ctl {
        id: ctl
        onState_Changed: {
            if (page.loaded || !state_.settings.whenFocused) return;
            automatic.checked = state_.settings.automaticLetters === "true";
            share.checked = state_.settings.shareLetters === "true";
            launch.checked = state_.settings.launch === "true";
            whenFocused.currentIndex = whenFocused.indexOfValue(state_.settings.whenFocused);
            overlay.checked = state_.settings.overlay === "true";
            delay.value = Number(state_.settings.overlayDelay);
            triggerRepeater.checks = triggerRepeater.model.map(t => state_.triggers.includes(t.key));
            page.loaded = true;
        }
    }

    Kirigami.FormLayout {
        QQC2.CheckBox {
            id: automatic
            Kirigami.FormData.label: i18n("Letters:")
            text: i18n("Give running apps a letter automatically")
        }
        QQC2.CheckBox {
            id: share
            enabled: automatic.checked
            text: i18n("Also use letters that are assigned to another app")
        }
        QQC2.CheckBox {
            id: launch
            text: i18n("Launch assigned apps that are not running")
        }
        QQC2.ComboBox {
            id: whenFocused
            Kirigami.FormData.label: i18n("When already focused:")
            textRole: "text"
            valueRole: "value"
            model: [
                { value: "adaptive", text: i18n("Next window with the same letter, or hide if there is only one") },
                { value: "hide", text: i18n("Hide the app") },
                { value: "cycle-windows", text: i18n("Next window of the app") },
                { value: "cycle-apps", text: i18n("Next app with the same letter") },
                { value: "none", text: i18n("Do nothing") }
            ]
        }

        Item { Kirigami.FormData.isSection: true }

        QQC2.CheckBox {
            id: overlay
            Kirigami.FormData.label: i18n("Overlay:")
            text: i18n("Show apps and letters while the trigger key is held")
        }
        QQC2.SpinBox {
            id: delay
            Kirigami.FormData.label: i18n("Show after:")
            enabled: overlay.checked
            from: 50
            to: 2000
            stepSize: 50
            textFromValue: value => i18n("%1 ms", value)
            valueFromText: text => parseInt(text) || 300
        }

        Item { Kirigami.FormData.isSection: true }

        ColumnLayout {
            Kirigami.FormData.label: i18n("Trigger keys:")
            Kirigami.FormData.labelAlignment: Qt.AlignTop
            Repeater {
                id: triggerRepeater
                property var checks: []
                model: [
                    { key: "rightmeta", text: i18n("Right Cmd / Meta") },
                    { key: "rightalt", text: i18n("Right Alt (right Cmd in the MX Keys' Windows mode)") },
                    { key: "rightcontrol", text: i18n("Right Ctrl") },
                    { key: "capslock", text: i18n("Caps Lock") }
                ]
                delegate: QQC2.CheckBox {
                    required property var modelData
                    required property int index
                    text: modelData.text
                    checked: triggerRepeater.checks[index] ?? false
                    onToggled: {
                        const next = triggerRepeater.checks.slice();
                        next[index] = checked;
                        triggerRepeater.checks = next;
                    }
                }
            }
            QQC2.Button {
                text: i18n("Change trigger keys…")
                icon.name: "dialog-password"
                enabled: page.triggersChanged && page.chosenTriggers.length > 0
                onClicked: ctl.change(["trigger", page.chosenTriggers.join(",")])
            }
            QQC2.Label {
                text: i18n("Asks for the administrator password, because keys are remapped by the keyd system service.")
                font: Kirigami.Theme.smallFont
                opacity: 0.75
                wrapMode: Text.WordWrap
                Layout.maximumWidth: Kirigami.Units.gridUnit * 20
            }
        }

        Kirigami.InlineMessage {
            Layout.fillWidth: true
            visible: ctl.error !== ""
            type: Kirigami.MessageType.Error
            text: ctl.error
        }
    }
}

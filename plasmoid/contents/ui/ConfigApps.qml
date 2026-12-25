import QtQuick
import QtQuick.Controls as QQC2
import QtQuick.Layouts
import org.kde.kcmutils as KCM
import org.kde.kirigami as Kirigami
import "engine.js" as Engine

KCM.ScrollViewKCM {
    id: page

    property var installed: []
    readonly property var assignments: Engine.parseAssignments(ctl.state_.assignments)

    function letterOf(app) {
        return Object.keys(assignments).find(l => assignments[l].id === app.id) ?? "";
    }

    Ctl {
        id: ctl
        Component.onCompleted: run(["apps"], out => page.installed = JSON.parse(out))
    }

    header: ColumnLayout {
        Kirigami.InlineMessage {
            Layout.fillWidth: true
            visible: true
            type: ctl.error ? Kirigami.MessageType.Error : Kirigami.MessageType.Information
            text: ctl.error || i18n("Click a key and press a letter to assign it; Backspace clears it. Changes here apply immediately.")
        }
        Kirigami.SearchField {
            id: search
            Layout.fillWidth: true
        }
    }

    view: ListView {
        clip: true
        // assigned apps first
        model: page.installed
            .filter(a => a.name.toLowerCase().includes(search.text.toLowerCase()))
            .map(a => Object.assign({ letter: page.letterOf(a) }, a))
            .sort((a, b) => (a.letter || "zz").localeCompare(b.letter || "zz") || a.name.localeCompare(b.name))
        delegate: QQC2.ItemDelegate {
            id: row
            required property var modelData
            width: ListView.view.width
            hoverEnabled: false
            down: false
            contentItem: RowLayout {
                spacing: Kirigami.Units.largeSpacing
                Kirigami.Icon {
                    source: row.modelData.icon
                    Layout.preferredWidth: Kirigami.Units.iconSizes.medium
                    Layout.preferredHeight: Kirigami.Units.iconSizes.medium
                }
                QQC2.Label {
                    Layout.fillWidth: true
                    text: row.modelData.name
                    elide: Text.ElideRight
                }
                ActionButton {
                    visible: row.modelData.letter !== ""
                    current: page.assignments[row.modelData.letter]?.action ?? ""
                    onPicked: action => ctl.change(["action", row.modelData.letter, action])
                }
                RemoveButton {
                    visible: row.modelData.letter !== ""
                    onClicked: ctl.change(["unassign", row.modelData.letter])
                }
                LetterButton {
                    letter: row.modelData.letter
                    assigned: letter !== ""
                    onPicked: letter => ctl.change(["assign", letter, row.modelData.id])
                    onCleared: if (assigned) ctl.change(["unassign", letter])
                }
            }
        }
    }
}

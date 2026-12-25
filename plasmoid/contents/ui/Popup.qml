import QtQuick
import QtQuick.Layouts
import org.kde.kirigami as Kirigami
import org.kde.plasma.components as PlasmaComponents
import org.kde.plasma.extras as PlasmaExtras

PlasmaExtras.Representation {
    id: popup

    property var apps: []
    property bool active: true
    property string error: ""
    property Item capturing: null // the letter button waiting for a key

    signal openRequested(var app)
    signal assignRequested(var app, string letter)
    signal unassignRequested(string letter)
    signal actionRequested(string letter, string action)
    signal activeToggled(bool value)
    signal configureRequested()

    Layout.minimumWidth: Kirigami.Units.gridUnit * 16
    Layout.preferredWidth: Kirigami.Units.gridUnit * 19
    Layout.minimumHeight: Kirigami.Units.gridUnit * 14
    Layout.preferredHeight: Kirigami.Units.gridUnit * 26
    collapseMarginsHint: true

    header: PlasmaExtras.PlasmoidHeading {
        RowLayout {
            anchors.fill: parent
            PlasmaComponents.Switch {
                Layout.fillWidth: true
                text: i18n("Switch apps with right Cmd")
                checked: popup.active
                onToggled: popup.activeToggled(checked)
            }
            PlasmaComponents.ToolButton {
                icon.name: "configure"
                display: PlasmaComponents.AbstractButton.IconOnly
                text: i18n("Configure…")
                onClicked: popup.configureRequested()
                PlasmaComponents.ToolTip { text: parent.text }
            }
        }
    }

    footer: PlasmaExtras.PlasmoidHeading {
        position: PlasmaExtras.PlasmoidHeading.Footer
        contentItem: PlasmaComponents.Label {
            wrapMode: Text.WordWrap
            font: Kirigami.Theme.smallFont
            opacity: popup.error ? 1 : 0.75
            color: popup.error ? Kirigami.Theme.negativeTextColor : Kirigami.Theme.textColor
            text: popup.error || (popup.capturing ? i18n("Press the new letter. Backspace removes it, Esc cancels.") : "") || i18n("Click a letter to change it, or press right Cmd + Shift + letter to assign it to the focused app.")
        }
    }

    PlasmaComponents.ScrollView {
        anchors.fill: parent
        contentItem: ListView {
            id: list
            model: popup.apps
            clip: true
            opacity: popup.active ? 1 : 0.5
            delegate: PlasmaComponents.ItemDelegate {
                id: row
                required property var modelData
                width: ListView.view.width
                onClicked: popup.openRequested(modelData)
                contentItem: RowLayout {
                    spacing: Kirigami.Units.largeSpacing
                    Kirigami.Icon {
                        source: row.modelData.icon
                        Layout.preferredWidth: Kirigami.Units.iconSizes.medium
                        Layout.preferredHeight: Kirigami.Units.iconSizes.medium
                        opacity: row.modelData.row >= 0 ? 1 : 0.5
                    }
                    ColumnLayout {
                        spacing: 0
                        PlasmaComponents.Label {
                            Layout.fillWidth: true
                            text: row.modelData.name
                            elide: Text.ElideRight
                        }
                        PlasmaComponents.Label {
                            visible: row.modelData.row < 0
                            text: i18n("Not running")
                            font: Kirigami.Theme.smallFont
                            opacity: 0.7
                        }
                    }
                    ActionButton {
                        visible: row.modelData.assigned
                        current: row.modelData.action
                        onPicked: action => popup.actionRequested(row.modelData.letter, action)
                    }
                    RemoveButton {
                        visible: row.modelData.assigned
                        onClicked: popup.unassignRequested(row.modelData.letter)
                    }
                    LetterButton {
                        letter: row.modelData.letter
                        assigned: row.modelData.assigned
                        onCapturingChanged: {
                            if (capturing) popup.capturing = this;
                            else if (popup.capturing === this) popup.capturing = null;
                        }
                        onPicked: letter => popup.assignRequested(row.modelData, letter)
                        onCleared: if (assigned) popup.unassignRequested(letter)
                    }
                }
            }
        }
    }
}

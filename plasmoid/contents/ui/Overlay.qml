import QtQuick
import QtQuick.Controls as QQC2
import org.kde.kirigami as Kirigami
import org.kde.plasma.core as PlasmaCore

// Shown while the trigger is held: every app with its letter
PlasmaCore.Dialog {
    id: overlay

    property var apps: []
    property rect screen
    readonly property int tile: Kirigami.Units.gridUnit * 5

    type: PlasmaCore.Dialog.OnScreenDisplay
    location: PlasmaCore.Types.Floating
    flags: Qt.FramelessWindowHint | Qt.WindowStaysOnTopHint | Qt.WindowDoesNotAcceptFocus
    outputOnly: true
    x: screen.x + Math.round((screen.width - width) / 2)
    y: screen.y + Math.round((screen.height - height) / 2)

    mainItem: Grid {
        columns: Math.min(overlay.apps.length, 8)
        Repeater {
            model: overlay.apps
            delegate: Column {
                id: cell
                required property var modelData
                width: overlay.tile
                padding: Kirigami.Units.smallSpacing
                spacing: Kirigami.Units.smallSpacing
                opacity: modelData.row >= 0 ? 1 : 0.45

                Kirigami.Icon {
                    anchors.horizontalCenter: parent.horizontalCenter
                    width: Kirigami.Units.iconSizes.large
                    height: width
                    source: cell.modelData.icon
                }
                Rectangle {
                    anchors.horizontalCenter: parent.horizontalCenter
                    width: Kirigami.Units.gridUnit * 1.6
                    height: width
                    radius: Kirigami.Units.cornerRadius
                    color: cell.modelData.assigned ? Kirigami.Theme.highlightColor : "transparent"
                    border.width: 1
                    border.color: cell.modelData.assigned ? color : Qt.alpha(Kirigami.Theme.textColor, 0.35)
                    QQC2.Label {
                        anchors.centerIn: parent
                        text: cell.modelData.letter.toUpperCase()
                        font.bold: true
                        color: cell.modelData.assigned ? Kirigami.Theme.highlightedTextColor : Kirigami.Theme.textColor
                    }
                }
                QQC2.Label {
                    width: parent.width - 2 * parent.padding
                    text: cell.modelData.name
                    elide: Text.ElideRight
                    font: Kirigami.Theme.smallFont
                    horizontalAlignment: Text.AlignHCenter
                }
            }
        }
    }
}

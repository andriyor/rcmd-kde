import QtQuick
import QtQuick.Controls as QQC2
import org.kde.kirigami as Kirigami

// Menu to choose what pressing an assigned letter again does; "" follows the global setting
QQC2.ToolButton {
    id: button

    property string current
    signal picked(string action)

    icon.name: "arrow-down"
    display: QQC2.AbstractButton.IconOnly
    text: i18n("When already focused")
    checkable: true
    checked: menu.visible
    highlighted: current !== ""
    onClicked: menu.visible ? menu.close() : menu.popup(button, 0, button.height)

    QQC2.ToolTip.visible: hovered && !menu.visible
    QQC2.ToolTip.delay: Kirigami.Units.toolTipDelay
    QQC2.ToolTip.text: i18n("When already focused: %1",
        actions.all.find(a => a.value === current)?.text ?? i18n("same as in the settings"))

    Actions { id: actions }

    QQC2.Menu {
        id: menu
        Repeater {
            model: [{ value: "", text: i18n("Same as in the settings") }].concat(actions.all)
            delegate: QQC2.MenuItem {
                required property var modelData
                text: modelData.text
                checkable: true
                checked: button.current === modelData.value
                onTriggered: button.picked(modelData.value)
            }
        }
    }
}

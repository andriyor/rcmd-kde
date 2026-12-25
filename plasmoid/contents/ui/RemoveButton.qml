import QtQuick
import QtQuick.Controls as QQC2
import org.kde.kirigami as Kirigami

// Removes the app's assigned letter
QQC2.ToolButton {
    icon.name: "list-remove"
    icon.color: Kirigami.Theme.negativeTextColor
    display: QQC2.AbstractButton.IconOnly
    text: i18n("Remove the assigned letter")
    QQC2.ToolTip.visible: hovered
    QQC2.ToolTip.delay: Kirigami.Units.toolTipDelay
    QQC2.ToolTip.text: text
}

import QtQuick
import QtQuick.Controls as QQC2
import org.kde.kirigami as Kirigami

// A keycap showing a letter. Click it, then press a key: letter = assign,
// Backspace/Delete = clear, Esc = cancel.
QQC2.AbstractButton {
    id: button

    property string letter
    property bool assigned: false
    readonly property bool capturing: checked

    signal picked(string letter)
    signal cleared()

    // evdev codes + 8, so it works in any keyboard layout
    readonly property var scanCodes: {
        const map = {};
        [[24, "qwertyuiop"], [38, "asdfghjkl"], [52, "zxcvbnm"]].forEach(([first, row]) =>
            row.split("").forEach((c, i) => map[first + i] = c));
        return map;
    }

    checkable: true
    implicitWidth: Kirigami.Units.gridUnit * 1.8
    implicitHeight: implicitWidth
    onActiveFocusChanged: if (!activeFocus) checked = false
    onCheckedChanged: if (checked) forceActiveFocus()

    Keys.onPressed: event => {
        if (!checked) return;
        event.accepted = true;
        if (event.key === Qt.Key_Escape) checked = false;
        else if (event.key === Qt.Key_Backspace || event.key === Qt.Key_Delete) { checked = false; cleared(); }
        else if (scanCodes[event.nativeScanCode]) { checked = false; picked(scanCodes[event.nativeScanCode]); }
    }

    // Its own tooltip: the shared attached one kept the old text after a click
    QQC2.ToolTip {
        visible: button.hovered && !button.capturing
        delay: Kirigami.Units.toolTipDelay
        text: button.assigned ? i18n("Assigned. Click to change")
            : button.letter ? i18n("Automatic. Click to assign a letter") : i18n("Click to assign a letter")
    }
    QQC2.ToolTip {
        visible: button.capturing
        delay: 0
        text: i18n("Press a letter. Backspace clears, Esc cancels")
    }

    background: Rectangle {
        radius: Kirigami.Units.cornerRadius
        color: button.capturing || button.assigned ? Kirigami.Theme.highlightColor : "transparent"
        opacity: button.hovered && !button.capturing ? 0.8 : 1
        border.width: 1
        border.color: button.capturing || button.assigned ? Kirigami.Theme.highlightColor
            : Qt.alpha(Kirigami.Theme.textColor, 0.35)
    }
    contentItem: QQC2.Label {
        text: button.capturing ? "…" : button.letter.toUpperCase()
        font.bold: true
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
        color: button.capturing || button.assigned ? Kirigami.Theme.highlightedTextColor : Kirigami.Theme.textColor
    }
}

import QtQuick

// What pressing the letter of the focused app does
QtObject {
    readonly property var all: [
        { value: "adaptive", text: i18n("Next window with the same letter, or hide if there is only one") },
        { value: "cycle-apps", text: i18n("Next app with the same letter") },
        { value: "cycle-windows", text: i18n("Next window of the app") },
        { value: "expose", text: i18n("Show all windows of the app") },
        { value: "hide", text: i18n("Hide the app") },
        { value: "none", text: i18n("Do nothing") }
    ]
}

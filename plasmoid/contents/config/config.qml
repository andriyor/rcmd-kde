import org.kde.plasma.configuration

ConfigModel {
    ConfigCategory {
        name: i18n("General")
        icon: "preferences-desktop-keyboard-shortcut"
        source: "ConfigGeneral.qml"
    }
    ConfigCategory {
        name: i18n("Apps")
        icon: "applications-all"
        source: "ConfigApps.qml"
    }
}

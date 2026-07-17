pragma Singleton

import Quickshell
import Quickshell.Io
import QtQuick

Singleton {
    id: root

    readonly property alias colors: colors
    readonly property alias iconFont: iconFontLoader.font
    property var superSecretStuff: ({})
    property list<string> pinnedTrayItems: []
    property list<string> appsCollapsedNotification: []
    property alias notificationsVerbosity: persist.notificationsVerbosity
    property alias pillHidden: persist.pillHidden

    PersistentProperties {
        id: persist
        reloadableId: "persistedConfigs"

        property int notificationsVerbosity: 1
        property bool pillHidden: false
        // Component.onCompleted: {
        //     process.exec(['notify-send', 'ass', JSON.stringify(persist)]);
        // }
    }

    readonly property list<string> icons: [
        "arrow-down",
        "triangle-down",
        "shuffle-off",
        "shuffle-on",
        "chevron-right",
        "caffeine",
        "processor",
        "do-not-disturb",
        "movie",
        "firefox",
        "disk",
        "music",
        "memory",
        "mic-low",
        "mic-high",
        "mic-off",
        "notification-on",
        "notification-off",
        "pause",
        "play",
        "poweroff",
        "repeat-one",
        "repeat",
        "record",
        "next",
        "previous",
        "spotify",
        "stop",
        "volume-medium",
        "volume-off",
        "volume-low",
        "volume-high",
        "wallpaper",
        "triangle-left",
        "triangle-right",
        "check",
        "unpin",
        "pin",
        "globe-off",
        "suspend",
        "lock",
        "restart",
        "music-alt",
        "niri",
        "notification",
        "x",
        "notification-important",
        "prayer",
        "alarm",
        "trash",
        "expand",
        "collapse",
        "notification-paused",
    ]
    function tryGetIcon(name): var {
        const iconsBaseAddress = 33
        const index = icons.indexOf(name)
        if (index > -1)
            return String.fromCodePoint(index + iconsBaseAddress)

        return name
    }

    function trayPinItem(item: var) {
        if (!pinnedTrayItems.includes(item)) {
            console.log("pinning", item)

            pinnedTrayItems.push(item);

            console.log(JSON.stringify(pinnedTrayItems))
            trayPinnedItemsFileView.setText(JSON.stringify(pinnedTrayItems))
        }
    }
    function trayUnpinItem(item: var) {
        console.log("unpinning", item)

        var newPinnedTrayItems = []
        for (var i = 0; i < pinnedTrayItems.length; i++)
            if (pinnedTrayItems[i] !== item)
                newPinnedTrayItems.push(pinnedTrayItems[i])

        pinnedTrayItems = newPinnedTrayItems;

        console.log(JSON.stringify(pinnedTrayItems))
        trayPinnedItemsFileView.setText(JSON.stringify(pinnedTrayItems))
    }
    FileView {
        id: trayPinnedItemsFileView
        path: Qt.resolvedUrl("../data/tray-pinned-items")

        watchChanges: true
        onLoaded: {
            root.pinnedTrayItems = JSON.parse(data())
        }
    }

    FontLoader {
        id: iconFontLoader

        source: "../data/fonts/iconFont.ttf"

        onStatusChanged: if (iconFontLoader.status === FontLoader.Error) {console.log('Error while loading font file, retrying..'); iconFontErrorReloadTimer.running = true}
    }
    FileView {
        path: Qt.resolvedUrl("../data/fonts/iconFont.ttf")

        watchChanges: true
        onFileChanged: {
            iconFontLoader.source = ""
            iconFontLoader.source = "../data/fonts/iconFont.ttf"
        }
    }
    Timer {
        id: iconFontErrorReloadTimer

        interval: 1000
        running: iconFontLoader.status == FontLoader.Error

        onTriggered: {
            iconFontLoader.source = ""
            iconFontLoader.source = "../data/fonts/iconFont.ttf"
        }
    }

    FileView {
        path: Qt.resolvedUrl("../data/super-secret-stuff")

        printErrors: false
        watchChanges: true
        onFileChanged: reload()

        onLoaded: {
            root.superSecretStuff = JSON.parse(data());
        }

        onLoadFailed: error => {
            console.warn("Unable to read the super secret stuff:", FileViewError.toString(error))

            Quickshell.execDetached(['sh', '-c', `echo "{}" > '${path.substring(7)}'`])
        }
    }

    FileView {
        path: Qt.resolvedUrl("../data/colors.json")

        watchChanges: true
        onFileChanged: reload()

        JsonAdapter {
            id: colors

            property color primary: "pink"
            property color on_primary: "pink"
            property color primary_container: "pink"
            property color on_primary_container: "pink"
            property color inverse_primary: "pink"
            property color secondary: "pink"
            property color on_secondary: "pink"
            property color secondary_container: "pink"
            property color on_secondary_container: "pink"
            property color tertiary: "pink"
            property color on_tertiary: "pink"
            property color tertiary_container: "pink"
            property color on_tertiary_container: "pink"
            property color error: "pink"
            property color on_error: "pink"
            property color error_container: "pink"
            property color on_error_container: "pink"
            property color surface: "pink"
            property color surface_variant: "pink"
            property color on_surface: "pink"
            property color on_surface_variant: "pink"
            property color surface_bright: "pink"
            property color surface_dim: "pink"
            property color surface_container_lowest: "pink"
            property color surface_container_low: "pink"
            property color surface_container: "pink"
            property color surface_container_high: "pink"
            property color surface_container_highest: "pink"
            property color background: "pink"
            property color on_background: "pink"
            property color shadow: "pink"
            property color red: "pink"
            property color on_red: "pink"
            property color red_container: "pink"
            property color on_red_container: "pink"
            property color magenta: "pink"
            property color on_magenta: "pink"
            property color magenta_container: "pink"
            property color on_magenta_container: "pink"
            property color blue: "pink"
            property color on_blue: "pink"
            property color blue_container: "pink"
            property color on_blue_container: "pink"
            property color cyan: "pink"
            property color on_cyan: "pink"
            property color cyan_container: "pink"
            property color on_cyan_container: "pink"
            property color yellow: "pink"
            property color on_yellow: "pink"
            property color yellow_container: "pink"
            property color on_yellow_container: "pink"
            property color green: "pink"
            property color on_green: "pink"
            property color green_container: "pink"
            property color on_green_container: "pink"
            property color source_color: "pink"
        }
    }
}

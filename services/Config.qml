pragma Singleton

import Quickshell
import Quickshell.Io
import QtQuick

Singleton {
    id: root

    readonly property alias colors: colors
    property list<string> pinnedTrayItems: []

    function trayPinItem(item: var) {
        if (!root.pinnedTrayItems.includes(item)) {
            console.log("pinning", item)

            root.pinnedTrayItems.push(item);
        }
    }
    function trayUnpinItem(item: var) {
        console.log("unpinning", item)

        var newPinnedTrayItems = []
        for (var i = 0; i < root.pinnedTrayItems.length; i++)
            if (root.pinnedTrayItems[i] !== item)
                newPinnedTrayItems.push(root.pinnedTrayItems[i])

        root.pinnedTrayItems = newPinnedTrayItems;
    }

    // Timer {
    //     interval: 1000
    //     running: true
    //     repeat: true
    //     onTriggered: {
    //         console.log(root.pinnedTrayItems)
    //         if (root.pinnedTrayItems.length > 0)
    //             root.trayUnpinItem("spotify")
    //         else
    //             root.trayPinItem("spotify")
    //         console.log(root.pinnedTrayItems)
    //     }
    // }

    FileView {
        path: Qt.resolvedUrl("../colors.json")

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

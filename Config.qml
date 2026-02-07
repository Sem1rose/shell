pragma Singleton

import Quickshell
import Quickshell.Io
import QtQuick

Singleton {
    id: root

    readonly property alias colors: colors

    FileView {
        path: "/home/semirose/.config/quickshell/colors.json"

        watchChanges: true
        onFileChanged: reload()

        JsonAdapter {
            id: colors

            property color primary: "transparent"
            property color on_primary: "transparent"
            property color primary_container: "transparent"
            property color on_primary_container: "transparent"
            property color inverse_primary: "transparent"
            property color secondary: "transparent"
            property color on_secondary: "transparent"
            property color secondary_container: "transparent"
            property color on_secondary_container: "transparent"
            property color tertiary: "transparent"
            property color on_tertiary: "transparent"
            property color tertiary_container: "transparent"
            property color on_tertiary_container: "transparent"
            property color error: "transparent"
            property color on_error: "transparent"
            property color error_container: "transparent"
            property color on_error_container: "transparent"
            property color surface: "transparent"
            property color surface_variant: "transparent"
            property color on_surface: "transparent"
            property color on_surface_variant: "transparent"
            property color surface_bright: "transparent"
            property color surface_dim: "transparent"
            property color surface_container_lowest: "transparent"
            property color surface_container_low: "transparent"
            property color surface_container: "transparent"
            property color surface_container_high: "transparent"
            property color surface_container_highest: "transparent"
            property color background: "transparent"
            property color on_background: "transparent"
            property color shadow: "transparent"
            property color red: "transparent"
            property color on_red: "transparent"
            property color red_container: "transparent"
            property color on_red_container: "transparent"
            property color magenta: "transparent"
            property color on_magenta: "transparent"
            property color magenta_container: "transparent"
            property color on_magenta_container: "transparent"
            property color blue: "transparent"
            property color on_blue: "transparent"
            property color blue_container: "transparent"
            property color on_blue_container: "transparent"
            property color cyan: "transparent"
            property color on_cyan: "transparent"
            property color cyan_container: "transparent"
            property color on_cyan_container: "transparent"
            property color yellow: "transparent"
            property color on_yellow: "transparent"
            property color yellow_container: "transparent"
            property color on_yellow_container: "transparent"
            property color green: "transparent"
            property color on_green: "transparent"
            property color green_container: "transparent"
            property color on_green_container: "transparent"
            property color source_color: "transparent"
        }
    }
}

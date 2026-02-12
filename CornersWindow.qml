import Quickshell

import QtQuick

import qs.services
import qs.widgets

PanelWindow {
    id: corners
    exclusionMode: ExclusionMode.Ignore
    anchors {
        top: true
        bottom: true
        left: true
        right: true
    }
    color: "transparent"

    property double cornerSize: 14

    mask: Region {}

    Item {
        anchors.fill: parent

        Corner {
            size: corners.cornerSize
            color: Config.colors.background
            anchors.left: parent.left
            y: 50

            orientation: "top-left"
        }
        Corner {
            size: corners.cornerSize
            color: Config.colors.background
            anchors.right: parent.right
            y: 50

            orientation: "top-right"
        }
        Corner {
            size: corners.cornerSize
            color: Config.colors.background
            anchors.bottom: parent.bottom

            orientation: "bottom-left"
        }
        Corner {
            size: corners.cornerSize
            color: Config.colors.background
            anchors.bottom: parent.bottom
            anchors.right: parent.right

            orientation: "bottom-right"
        }
    }
}

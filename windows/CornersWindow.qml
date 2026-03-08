import Quickshell

import QtQuick

import qs.services
import qs.widgets

PanelWindow {
    id: corners

    property double barHeight

    mask: Region {}
    color: "transparent"
    exclusionMode: ExclusionMode.Ignore
    anchors {
        top: true
        bottom: true
        left: true
        right: true
    }

    property double cornerSize: 18

    Item {
        anchors.fill: parent

        Corner {
            size: corners.cornerSize
            color: Config.colors.background
            anchors.left: parent.left
            y: barHeight

            orientation: "top-left"
        }
        Corner {
            size: corners.cornerSize
            color: Config.colors.background
            anchors.right: parent.right
            y: barHeight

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

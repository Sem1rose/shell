import Quickshell
import Quickshell.Widgets
import Quickshell.Io
import QtQuick
import QtQuick.Layouts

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

    Rectangle {
        anchors.fill: parent
        color: "transparent"

        Corner {
            size: corners.cornerSize
            color: "black"
            y: 50

            orientation: "top-left"
        }
        Corner {
            size: corners.cornerSize
            color: "black"
            anchors.rightMargin: corners.cornerSize
            y: 50

            orientation: "top-right"
            anchors.right: parent.right
        }
        Corner {
            size: corners.cornerSize
            color: "black"
            y: parent.height - size

            orientation: "bottom-left"
        }
        Corner {
            size: corners.cornerSize
            color: "black"
            y: parent.height - size
            anchors.rightMargin: corners.cornerSize

            orientation: "bottom-right"
            anchors.right: parent.right
        }
    }
}

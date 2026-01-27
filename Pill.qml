import Quickshell
import Quickshell.Widgets
import QtQuick
import Quickshell.Wayland

PanelWindow {
    id: pill

    property int topMargin: 5

    exclusionMode: ExclusionMode.Ignore
    anchors {
        top: true
    }
    WlrLayershell.layer: WlrLayer.Overlay

    implicitWidth: pillContainer.width + 10
    implicitHeight: pillContainer.height + topMargin

    color: "transparent"

    WrapperItem {
        topMargin: pill.topMargin
        anchors.horizontalCenter: parent.horizontalCenter

        Rectangle {
            id: pillContainer

            color: "black"

            implicitHeight: dashboard.implicitHeight
            implicitWidth: dashboard.implicitWidth

            topLeftRadius: dashboard.topLeftRadius
            topRightRadius: dashboard.topRightRadius
            bottomLeftRadius: dashboard.bottomLeftRadius
            bottomRightRadius: dashboard.bottomRightRadius

            Dashboard {
                id: dashboard
                anchors.fill: parent
            }
        }
    }
}

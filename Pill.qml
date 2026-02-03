import Quickshell
import Quickshell.Widgets
import QtQuick
import Quickshell.Wayland

PanelWindow {
    id: pill

    property int margins: 5

    exclusionMode: ExclusionMode.Ignore
    anchors {
        top: true
    }
    WlrLayershell.layer: WlrLayer.Overlay

    implicitWidth: appletContainer.appletWidth
    implicitHeight: appletContainer.appletheight + margins

    mask: Region {
        item: pillContainer
    }

    color: "transparent"

    WrapperItem {
        id: appletContainer

        topMargin: pill.margins
        anchors.horizontalCenter: parent.horizontalCenter

        property real appletWidth: Math.max(dashboard.pillExpandedWidth + 75, dashboard.width)
        property real appletheight: Math.max(300, dashboard.height)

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

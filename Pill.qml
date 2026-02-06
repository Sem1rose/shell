import Quickshell
import Quickshell.Widgets
import QtQuick
import Quickshell.Wayland

PanelWindow {
    id: root

    property int margins: 5

    exclusionMode: ExclusionMode.Ignore
    anchors {
        top: true
    }
    WlrLayershell.layer: WlrLayer.Overlay

    implicitWidth: 1920
    implicitHeight: 1080

    mask: Region {
        item: pill.expanded? full : pillContainer
    }

    MouseArea {
        id: full
        enabled: pill.expanded

        anchors.fill: parent
        onClicked: {
            pill.unexpand();
        }
    }

    color: "transparent"

    Item {
        id: pill

        opacity: hidden? 0 : 1
        visible: opacity > 0

        y: root.margins
        anchors.horizontalCenter: parent.horizontalCenter
        implicitHeight: pillContainer.implicitHeight
        implicitWidth: pillContainer.implicitWidth

        property bool hidden: false
        Behavior on opacity {
            NumberAnimation {
               	duration: 200
               	easing.type: Easing.Linear
            }
        }
        property bool expanded: dashboard.expanded

        function hide() {
            hidden = true;
            pill.unexpand();
        }
        function unhide() {
            hidden = false;
        }
        function toggleHide() {
            hidden = !hidden;
            pill.unexpand();
        }
        function unexpand() {
            dashboard.unexpand()
        }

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

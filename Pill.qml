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

    implicitWidth: 1920
    implicitHeight: 1080

    mask: Region {
        item: appletContainer.expanded? full : pillContainer
    }

    MouseArea {
        id: full
        enabled: appletContainer.expanded

        anchors.fill: parent
        onClicked: {
            appletContainer.unexpand();
        }
    }

    color: "transparent"

    Item {
        id: appletContainer

        opacity: hidden? 0 : 1
        visible: opacity > 0

        y: pill.margins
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

        // Timer {
        //     interval: 2000
        //     running: true
        //     repeat: true

        //     onTriggered: {
        //         appletContainer.toggleHide();
        //     }
        // }

        function hide() {
            hidden = true;
            appletContainer.unexpand();
        }
        function unhide() {
            hidden = false;
        }
        function toggleHide() {
            hidden = !hidden;
            appletContainer.unexpand();
        }
        function unexpand() {
            dashboard.unpeek()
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

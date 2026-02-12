import Quickshell
import Quickshell.Widgets
import Quickshell.Wayland

import QtQuick
import QtQuick.Layouts

import qs.services
import qs.widgets

PanelWindow {
    id: root

    property bool popupVisible: trayMenuVisiblity > 1
    property int trayMenuVisiblity: 0

    anchors.top: true
    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.layer: WlrLayer.Top

    color: "transparent"
    implicitWidth: 1920
    implicitHeight: 1080

    mask: Region {
        item: root.trayMenuVisiblity > 1 ? full : null
    }

    function closePopups() {
        trayMenuPopup.hide();
    }
    function openTrayMenuAt(item: Item) {
        trayMenuPopup.open(item);
    }
    function openTrayItemContextAt() {}

    MouseArea {
        id: full
        enabled: root.trayMenuVisiblity > 1

        anchors.fill: parent
        acceptedButtons: Qt.LeftButton | Qt.RightButton

        onClicked: {
            trayMenuPopup.hide();
        }
    }

    TrayMenuPopup {
        id: trayMenuPopup

        anchor.window: root

        onHidden: {
            root.trayMenuVisiblity = 0
        }
        onHiding: {
            root.trayMenuVisiblity = 1
        }
        onShowing: {
            root.trayMenuVisiblity = 2
        }
        onShown: {
            root.trayMenuVisiblity = 3
        }
    }
}

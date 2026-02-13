import Quickshell
import Quickshell.Widgets
import Quickshell.Services.SystemTray

import QtQuick

import qs.widgets
import qs.services

WrapperMouseArea {
    id: root

    required property var parentWindow
    required property SystemTrayItem modelData
    required property bool pinned
    required property var anchorContainer
    property real iconSize

    signal activated();

    implicitHeight: iconSize
    implicitWidth: iconSize

    Component.onCompleted: {
        // console.log(modelData.id, "-", modelData.title, "-", modelData.tooltipDescription, "-", modelData.tooltipTitle)
    }

    RoundedImage {
        id: trayItem

        property var icon: root.modelData.icon.includes("path=") ? root.modelData.icon.split("path=")[1] + root.modelData.icon.split("icon")[1].split("?")[0] : root.modelData.icon

        source: icon

        MouseArea {
            anchors.fill: parent

            cursorShape: !root.modelData.onlyMenu? Qt.PointingHandCursor: Qt.ArrowCursor
            hoverEnabled: true
            acceptedButtons: Qt.LeftButton | Qt.MiddleButton | Qt.RightButton

            onClicked: mouse => {
                if (!root.modelData.onlyMenu){
                    if (mouse.button === Qt.LeftButton) {
                        root.modelData.activate();
                        root.activated();
                    }
                    else if (mouse.button === Qt.MiddleButton && root.modelData.secondaryActivate) {
                        root.modelData.secondaryActivate();
                        root.activated();
                    }
                    else if (root.modelData.hasMenu)
                        Windows.tryGetPopupsWindow(root.parentWindow.screen).openTrayItemContextPopupAt(root.anchorContainer, root.modelData.id, root.modelData.menu, root.pinned)
                } else if (root.modelData.hasMenu)
                    Windows.tryGetPopupsWindow(root.parentWindow.screen).openTrayItemContextPopupAt(root.anchorContainer, root.modelData.id, root.modelData.menu, root.pinned)
            }
            onWheel: wheel => {
                if (wheel.angleDelta.y > wheel.angleDelta.x){

                } else {

                }
                console.log(wheel.angleDelta.y / 4000)
                wheel.accepted = true;
            }
        }
    }
}

import QtQuick

import Quickshell.Services.SystemTray

import qs.services

Image {
    id: root

    property real iconSize
    required property bool pinned
    required property var parentWindow
    required property var anchorContainer
    required property SystemTrayItem modelData
    property var icon: root.modelData.icon.includes("path=") ? root.modelData.icon.split("path=")[1] + root.modelData.icon.split("icon")[1].split("?")[0] : root.modelData.icon

    source: icon
    width: iconSize
    height: iconSize
    sourceSize: Qt.size(root.iconSize, root.iconSize)

    signal activated();

    MouseArea {
        anchors.fill: parent

        cursorShape: Qt.PointingHandCursor
        hoverEnabled: true
        acceptedButtons: Qt.LeftButton | Qt.MiddleButton | Qt.RightButton

        onClicked: mouse => {
            if (!root.modelData.onlyMenu){
                if (mouse.button === Qt.LeftButton) {
                    root.modelData.activate();
                    root.activated();
                } else if (mouse.button === Qt.MiddleButton && root.modelData.secondaryActivate) {
                    root.modelData.secondaryActivate();
                    root.activated();
                } else if (root.modelData.hasMenu)
                    Windows.tryGetPopupsWindow(root.parentWindow.screen).openTrayItemPopupAt(root.anchorContainer, root.modelData.title, root.modelData.menu, root.pinned)
            } else if (root.modelData.hasMenu)
                Windows.tryGetPopupsWindow(root.parentWindow.screen).openTrayItemPopupAt(root.anchorContainer, root.modelData.title, root.modelData.menu, root.pinned)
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

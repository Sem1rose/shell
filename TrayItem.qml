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
    property real iconSize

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
                    if (mouse.button === Qt.LeftButton)
                        root.modelData.activate();
                    else if (mouse.button === Qt.MiddleButton && root.modelData.secondaryActivate)
                        root.modelData.secondaryActivate();
                    else if (root.modelData.hasMenu)
                        root.modelData.display(root.parentWindow, 0, 0);
                } else if (root.modelData.hasMenu)
                    root.modelData.display(root.parentWindow, 0, 0);
            }
        }
    }
}

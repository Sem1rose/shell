import QtQuick

import qs.services

Rectangle {
    id: root
    visible: scrollview.addScrollBar

    required property var scrollview
    property bool interacting: false
    property alias scrollHandleHeight: scrollHandle.implicitHeight

    color: Config.colors.surface_bright
    radius: implicitWidth / 2

    MouseArea {
        anchors.fill: parent
        cursorShape: Qt.PointingHandCursor

        property real pressPerc: 0
        property real startingPerc: 0

        function getPressPercentage(y: real): real {
            return Math.min(root.implicitHeight - scrollHandle.implicitHeight, Math.max(0, y - scrollHandle.implicitHeight / 2)) / (root.implicitHeight - scrollHandle.implicitHeight)
        }

        onPressed: mouse => {
            if (mouse.button === Qt.LeftButton) {
                root.interacting = true;

                if (mouse.y > scrollHandle.y && mouse.y < scrollHandle.y + scrollHandle.implicitHeight) {
                    pressPerc = mouse.y / (root.implicitHeight - scrollHandle.implicitHeight)
                    startingPerc = root.scrollview.contentY / (root.scrollview.contentHeight - root.scrollview.height)
                } else {
                    root.scrollview.contentY = getPressPercentage(mouse.y) * (root.scrollview.contentHeight - root.scrollview.height)
                    root.scrollview.returnToBounds();

                    pressPerc = mouse.y / (root.implicitHeight - scrollHandle.implicitHeight);
                    startingPerc = getPressPercentage(mouse.y)
                }

                mouse.accepted = true
            }
        }
        onMouseYChanged: mouse => {
            if (root.interacting) {
                const perc = mouse.y / (root.implicitHeight - scrollHandle.implicitHeight)
                const delta = perc - pressPerc
                const newPerc = Math.max(0, Math.min(1, startingPerc + delta))

                root.scrollview.contentY = newPerc * (root.scrollview.contentHeight - root.scrollview.height)
                root.scrollview.returnToBounds();
            }
        }
        onReleased: mouse => {
            if (mouse.button === Qt.LeftButton) {
                root.interacting = false
            }
        }
    }

    Rectangle {
        id: scrollHandle

        color: root.interacting ? Config.colors.tertiary : Config.colors.secondary
        radius: implicitWidth / 2
        implicitWidth: parent.implicitWidth

        y: root.scrollview.contentY / (root.scrollview.contentHeight - root.scrollview.height) * (parent.implicitHeight - implicitHeight)
        anchors.horizontalCenter: parent.horizontalCenter

        transform: Scale {
            origin.x: 0
            origin.y: root.scrollview.atYBeginning? 0 : scrollHandle.implicitHeight

            yScale: Math.exp(-root.scrollview.vOvershoot / 1500)
        }
    }
}

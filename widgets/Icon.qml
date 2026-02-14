import Quickshell.Io

import QtQuick
import QtQuick.Shapes

import qs.services

Item {
    id: root

    property alias icon: iconText.text
    property alias foregroundColor: iconText.color
    property alias backgroundColor: background.color
    property alias radius: background.radius
    property alias scale: iconText.scale
    property alias rotation: iconText.rotation
    property bool vAlignIcon: false

    clip: true

    Rectangle {
        id: background

        anchors.fill: parent
        color: "transparent"
    }

    Text {
        id: iconText

        anchors.verticalCenter: root.vAlignIcon? parent.verticalCenter : undefined

        font.family: Config.iconFont.family
        font.pixelSize: parent.width
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
        z: 1
    }
}

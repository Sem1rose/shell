import Quickshell.Io

import QtQuick
import QtQuick.Shapes

import qs.services

Item {
    id: root

    property string icon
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

        text: Config.tryGetIcon(root.icon)
        // z: 1
        font.family: Config.iconFont.family
        font.pixelSize: parent.width
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter

        anchors.verticalCenter: root.vAlignIcon? parent.verticalCenter : undefined
    }
}

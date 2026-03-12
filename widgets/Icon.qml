import QtQuick

import qs.services

Item {
    id: root

    property string icon
    property bool vAlignIcon: false
    property bool hAlignIcon: false
    property alias scale: iconText.scale
    property alias radius: background.radius
    property alias rotation: iconText.rotation
    property alias foregroundColor: iconText.color
    property alias backgroundColor: background.color

    Rectangle {
        id: background

        anchors.fill: parent
        color: "transparent"
    }

    Text {
        id: iconText

        text: Config.tryGetIcon(root.icon)
        font.pixelSize: parent.height
        font.family: Config.iconFont.family
        verticalAlignment: Text.AlignVCenter
        horizontalAlignment: Text.AlignHCenter

        anchors.verticalCenter: root.vAlignIcon? parent.verticalCenter : undefined
        anchors.horizontalCenter: root.hAlignIcon? parent.horizontalCenter : undefined
    }
}

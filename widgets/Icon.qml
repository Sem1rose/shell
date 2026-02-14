import Quickshell.Io

import QtQuick
import QtQuick.Shapes

import qs.services

Item {
    id: root

    clip: true

    property alias icon: iconText.text
    property alias color: iconText.color

    Text {
        id: iconText

        // textFormat: Text.StyledText
        font.family: Config.iconFont.family
        font.pixelSize: parent.width
        // font.weight: 900
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter

        onLinkHovered: {
            console.log("nigga")
        }
        onLinkActivated: {
            console.warn("NIGGA")
        }

        // Timer {
        //     interval: 1000
        //     running: true
        //     repeat: true
        //     onTriggered: {
        //         iconText.font.weight = iconText.font.weight === 900 ? 100 : 900
        //     }
        // }
    }

    // MouseArea {
    //     anchors.fill: parent
    //     cursorShape: Qt.PointingHandCursor
    //     hoverEnabled: true

    //     onContainsMouseChanged: {
    //         console.log("Ass")
    //     }
    // }
}

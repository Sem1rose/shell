import QtQuick

import qs.services
import qs.widgets

Rectangle {
    id: root

    property int padding: 8
    property int barHeight: 50
    property int alignment: Qt.AlignLeft
    property alias children: content.children
    property double barRadius: 12

    color: Config.colors.background

    implicitHeight: barHeight
    implicitWidth: content.implicitWidth + padding * 2

    bottomRightRadius: alignment === Qt.AlignLeft ? barRadius : 0
    bottomLeftRadius: alignment === Qt.AlignRight ? barRadius : 0

    Row {
        id: content
        spacing: root.padding
        layoutDirection: root.alignment === Qt.AlignLeft ? Qt.LeftToRight : Qt.RightToLeft

        anchors {
            verticalCenter: parent.verticalCenter
            left: root.alignment === Qt.AlignLeft ? parent.left : undefined
            right: root.alignment === Qt.AlignRight ? parent.right : undefined
            leftMargin: root.padding
            rightMargin: root.padding
        }
    }

    Corner {
        size: root.height - root.barRadius - 2
        color: root.color
        orientation: if (root.alignment === Qt.AlignLeft) {
            "top-left";
        } else {
            "top-right";
        }
        x: root.alignment === Qt.AlignLeft ? root.width : -(root.height - root.barRadius - 2)
    }
}

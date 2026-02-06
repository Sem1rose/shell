import Quickshell
import Quickshell.Widgets

import QtQuick
import QtQuick.Layouts

Item {
    id: root

    property real rowHeight: 65
    property real margins: 10

    anchors.bottom: parent.bottom
    implicitWidth: parent.width
    implicitHeight: (rowHeight + root.margins) * children[0].children.length - root.margins

    ColumnLayout {
        anchors.fill: parent
        spacing: root.margins

        RowLayout {
            spacing: root.margins

            QsTile {
                Layout.fillWidth: true
                Layout.fillHeight: true
            }

            Rectangle {
                color: "yellow"

                Layout.fillWidth: true
                Layout.fillHeight: true
            }
        }
    }
}

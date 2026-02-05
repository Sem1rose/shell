import Quickshell
import Quickshell.Widgets

import QtQuick
import QtQuick.Layouts

Rectangle {
    id: root

    property bool toggled: true

    clip: true

    color: "red"
    radius: toggled? tileMouseArea.containsMouse? height / 3 + 3 : height / 3 : tileMouseArea.containsMouse? height / 2 - 3 : height / 2

    Behavior on radius {
        SpringAnimation {
            spring: 8
            damping: 0.3
            mass: 1
        }
    }

    MouseArea {
        id: tileMouseArea

        hoverEnabled: true

        anchors.fill: parent
        cursorShape: Qt.PointingHandCursor

        onClicked: {
            root.toggled = !root.toggled
        }
    }

    RowLayout {
        anchors.fill: parent
        spacing: 5

        WrapperItem {
        // WrapperMouseArea {
            // id: tileIconMouseArea

            margin: 7

            Layout.fillHeight: true
            implicitWidth: height

            // hoverEnabled: true
            // cursorShape: Qt.PointingHandCursor

            Rectangle {
                color: root.toggled? "#FFFF00": "#00FFFF00"
                radius: root.radius - parent.margin

                Behavior on color {
                    ColorAnimation {
                       	duration: 100
                    }
                }
            }
        }

        Item {
            Layout.fillWidth: true
            Layout.fillHeight: true

            Text {
               	text: "Do not disturb"

                anchors.fill: parent

                verticalAlignment: Text.AlignVCenter
                padding: 5
                leftPadding: 0
                rightPadding: 25
                elide: Text.ElideRight
                wrapMode: Text.WrapAtWordBoundaryOrAnywhere

                font.weight: 600
                font.pixelSize: 12
            }
        }
    }
}

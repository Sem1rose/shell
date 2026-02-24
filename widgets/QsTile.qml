import Quickshell
import Quickshell.Widgets

import QtQuick
import QtQuick.Layouts

import qs.services
import qs.widgets
import "../helpers/color.js" as Color

Rectangle {
    id: root

    property bool enabled: true
    property bool toggled: false
    property string text
    property alias icon: icon.icon
    property real _radius: toggled ? tileMouseArea.containsMouse ? height / 3 + 3 : height / 3 : tileMouseArea.containsMouse ? height / 2 - 3 : height / 2
    property real margins: 8

    signal toggle(bool state)

    color: toggled ? (tileMouseArea.containsMouse ? Config.colors.on_secondary : Color.modifyColor(Config.colors.on_secondary, -0.1, -0.05, null)) : (tileMouseArea.containsMouse ? Config.colors.surface_container_high : Config.colors.surface_container)
    radius: _radius

    Behavior on radius {
        SpringAnimation {
            spring: 8
            damping: 0.3
            mass: 1
        }
    }
    Behavior on color {
        ColorAnimation {
            duration: 200
            easing.type: Easing.OutCubic
        }
    }

    MouseArea {
        id: tileMouseArea

        enabled: root.enabled
        hoverEnabled: root.enabled

        anchors.fill: parent
        cursorShape: Qt.PointingHandCursor

        onClicked: {
            root.toggled = !root.toggled;
            root.toggle(root.toggled);
        }
    }

    Rectangle {
        id: iconContainer

        color: root.toggled ? (tileMouseArea.containsMouse ? Color.modifyColor(Config.colors.primary, -0.05, -0.05, null) : Config.colors.primary) : "transparent"
        radius: root.radius - root.margins

        anchors.top: parent.top
        anchors.topMargin: root.margins
        anchors.left: parent.left
        anchors.leftMargin: root.margins
        anchors.rightMargin: root.margins

        implicitHeight: parent.height - 2 * root.margins
        implicitWidth: implicitHeight

        Behavior on color {
            ColorAnimation {
                duration: 200
                easing.type: Easing.OutCubic
            }
        }

        Icon {
            id: icon

            foregroundColor: root.toggled ? Config.colors.on_primary : (tileMouseArea.containsMouse ? Config.colors.on_secondary_container : Config.colors.secondary)

            // anchors.centerIn: parent
            y: (parent.implicitHeight - implicitHeight) / 2
            x: (parent.implicitWidth - implicitWidth) / 2
            implicitHeight: parent.implicitHeight / 1.75
            implicitWidth: implicitHeight

            Behavior on foregroundColor {
                ColorAnimation {
                    duration: 200
                    easing.type: Easing.OutCubic
                }
            }
        }
    }

    Item {
        anchors.left: iconContainer.right
        anchors.verticalCenter: parent.verticalCenter
        anchors.right: parent.right
        implicitHeight: text.contentHeight

        anchors.leftMargin: root.margins

        Text {
            id: text

            text: root.text
            verticalAlignment: Text.AlignVCenter
            padding: 5
            leftPadding: 0
            rightPadding: 20
            elide: Text.ElideRight
            wrapMode: Text.WrapAtWordBoundaryOrAnywhere

            anchors.fill: parent

            font.weight: 600
            font.pixelSize: 13
            font.family: "Lexend"
            color: root.toggled ? (tileMouseArea.containsMouse ? Config.colors.primary : Config.colors.secondary) : (tileMouseArea.containsMouse ? Config.colors.on_secondary_container : Config.colors.secondary)

            Behavior on color {
                ColorAnimation {
                    duration: 200
                    easing.type: Easing.OutCubic
                }
            }
        }
    }
}

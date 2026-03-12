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
    property bool halfTile: false
    property string text
    property real _radius: toggled ? tileMouseArea.containsMouse ? height / 3 + 3 : height / 3 : tileMouseArea.containsMouse ? height / 2 - 3 : height / 2
    property alias icon: icon.icon
    property real margins: 8

    signal toggle(bool state)

    color: {
        if (toggled) {
            if (halfTile)
                return tileMouseArea.containsMouse ? Color.modifyColor(Config.colors.primary, -0.05, -0.05, null) : Config.colors.primary
            else
                return tileMouseArea.containsMouse ? Config.colors.on_secondary : Color.modifyColor(Config.colors.on_secondary, -0.1, -0.05, null)
        } else
            return tileMouseArea.containsMouse ? Config.colors.surface_container_high : Config.colors.surface_container
    }
    radius: _radius
    Layout.fillWidth: true
    Layout.horizontalStretchFactor: halfTile ? 1 : 2
    Layout.preferredWidth: Layout.horizontalStretchFactor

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
            // root.toggled = !root.toggled;
            root.toggle(!root.toggled);
        }
    }

    Icon {
        id: icon

        foregroundColor: root.toggled ? Config.colors.on_primary : (tileMouseArea.containsMouse ? Config.colors.on_secondary_container : Config.colors.secondary)
        backgroundColor: root.halfTile || !root.toggled ? "transparent" : (tileMouseArea.containsMouse ? Color.modifyColor(Config.colors.primary, -0.05, -0.05, null) : Config.colors.primary)
        scale: 0.6
        hAlignIcon: root.halfTile
        radius: root.radius - root.margins
        implicitHeight: parent.height - 2 * root.margins
        implicitWidth: implicitHeight

        anchors.top: parent.top
        anchors.left: parent.left
        anchors.margins: root.margins
        anchors.horizontalCenter: root.halfTile ? root.horizontalCenter : undefined

        Behavior on foregroundColor {
            ColorAnimation {
                duration: 200
                easing.type: Easing.OutCubic
            }
        }
        Behavior on backgroundColor {
            ColorAnimation {
                duration: 200
                easing.type: Easing.OutCubic
            }
        }
    }

    Item {
        visible: !root.halfTile

        implicitHeight: text.contentHeight

        anchors.left: icon.right
        anchors.verticalCenter: parent.verticalCenter
        anchors.right: parent.right
        anchors.leftMargin: root.margins

        Text {
            id: text

            padding: 5
            leftPadding: 0
            rightPadding: 20
            color: root.toggled ? (tileMouseArea.containsMouse ? Config.colors.primary : Config.colors.secondary) : (tileMouseArea.containsMouse ? Config.colors.on_secondary_container : Config.colors.secondary)

            text: root.text
            font.weight: 600
            font.pixelSize: 13
            font.family: "Lexend"
            elide: Text.ElideRight
            verticalAlignment: Text.AlignVCenter
            wrapMode: Text.WrapAtWordBoundaryOrAnywhere

            anchors.fill: parent

            Behavior on color {
                ColorAnimation {
                    duration: 200
                    easing.type: Easing.OutCubic
                }
            }
        }
    }
}

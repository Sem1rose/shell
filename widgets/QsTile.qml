import Quickshell
import Quickshell.Widgets

import QtQuick
import QtQuick.Layouts

import qs.services
import qs.widgets

Rectangle {
    id: root

    property bool enabled: true
    property bool toggled: false
    property string text
    property alias iconName: icon.iconName

    signal toggle(bool state)

    clip: true

    color: toggled ? (tileMouseArea.containsMouse ? Config.colors.on_primary : Config.colors.on_secondary) : (tileMouseArea.containsMouse ? Config.colors.surface_container_high : Config.colors.surface_container)
    radius: toggled ? tileMouseArea.containsMouse ? height / 3 + 3 : height / 3 : tileMouseArea.containsMouse ? height / 2 - 3 : height / 2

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
                color: root.toggled ? (tileMouseArea.containsMouse ? Config.colors.on_primary_container : Config.colors.primary) : "transparent"
                radius: root.radius - parent.margin

                Behavior on color {
                    ColorAnimation {
                        duration: 200
                        easing.type: Easing.OutCubic
                    }
                }

                SvgIcon {
                    id: icon

                    fillColor: root.toggled ? Config.colors.on_primary : (tileMouseArea.containsMouse ? Config.colors.on_secondary_container : Config.colors.secondary)
                    strokeWidth: 0

                    anchors.centerIn: parent
                    height: parent.height / 1.75
                    width: height

                    Behavior on fillColor {
                        ColorAnimation {
                            duration: 200
                            easing.type: Easing.OutCubic
                        }
                    }
                }
            }
        }

        Item {
            Layout.fillWidth: true
            Layout.fillHeight: true

            Text {
                text: root.text

                anchors.fill: parent

                verticalAlignment: Text.AlignVCenter
                padding: 5
                leftPadding: 0
                rightPadding: 25
                elide: Text.ElideRight
                wrapMode: Text.WrapAtWordBoundaryOrAnywhere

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
}

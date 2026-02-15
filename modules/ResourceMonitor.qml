import Quickshell.Widgets

import QtQuick

import qs.services
import qs.widgets
import qs.widgets.progress

Item {
    id: root

    implicitHeight: parent.height
    implicitWidth: 3 * scaleSize + 2 * (separatorThickness + 2 * separatorMargin) + 2 * padding

    readonly property real padding: 0
    readonly property real scaleSize: implicitHeight - padding * 2
    readonly property real separatorThickness: 4
    readonly property real separatorHeight: 20
    readonly property real separatorMargin: 2

    WrapperItem {
        leftMargin: root.padding
        rightMargin: root.padding
        anchors.verticalCenter: parent.verticalCenter

        Row {
            anchors.verticalCenter: parent.verticalCenter

            WavyCircularScale {
                size: root.scaleSize

                progress: ResourceUsage.cpuUsage / 100 + thickness / 3 / root.scaleSize
                acceptsInput: false
                thickness: 5
                handleLength: 0
                handleThickness: 0.001
                handleMargin: -2
                wavy: false
                highlightColor: progress >= 0.95 ? "red" : Config.colors.primary

                Behavior on highlightColor {
                    ColorAnimation {
                       	duration: 200
                    }
                }

                Icon {
                    icon: "\u0027"
                    foregroundColor: Config.colors.secondary

                    anchors.centerIn: parent
                    implicitWidth: parent.implicitWidth - 15
                    implicitHeight: implicitWidth
                }
            }

            WrapperItem {
                leftMargin: root.separatorMargin
                rightMargin: root.separatorMargin

                implicitHeight: root.separatorHeight
                implicitWidth: root.separatorThickness + 2 * root.separatorMargin
                anchors.verticalCenter: parent.verticalCenter

                Rectangle {
                    radius: width / 2
                    color: Config.colors.primary
                }
            }

            WavyCircularScale {
                size: root.scaleSize

                progress: ResourceUsage.memoryUsage / 100 + thickness / 3 / root.scaleSize
                acceptsInput: false
                thickness: 5
                handleLength: 0
                handleThickness: 0.001
                handleMargin: -2
                wavy: false
                highlightColor: progress >= 0.95 ? "red" : Config.colors.primary

                Behavior on highlightColor {
                    ColorAnimation {
                       	duration: 200
                    }
                }

                Icon {
                    icon: "\u002d"
                    foregroundColor: Config.colors.secondary

                    anchors.centerIn: parent
                    implicitWidth: parent.implicitWidth - 20
                    implicitHeight: implicitWidth
                }
            }

            WrapperItem {
                leftMargin: root.separatorMargin
                rightMargin: root.separatorMargin

                implicitHeight: root.separatorHeight
                implicitWidth: root.separatorThickness + 2 * root.separatorMargin
                anchors.verticalCenter: parent.verticalCenter

                Rectangle {
                    radius: width / 2
                    color: Config.colors.primary
                }
            }

            WavyCircularScale {
                size: root.scaleSize

                progress: ResourceUsage.diskUsage / 98 + thickness / 3 / root.scaleSize
                acceptsInput: false
                thickness: 5
                handleLength: 0
                handleThickness: 0.001
                handleMargin: -2
                wavy: false
                highlightColor: progress >= 0.95 ? "red" : Config.colors.primary

                Behavior on highlightColor {
                    ColorAnimation {
                       	duration: 200
                    }
                }

                Icon {
                    icon: "\u002b"
                    foregroundColor: Config.colors.secondary

                    anchors.centerIn: parent
                    implicitWidth: parent.implicitWidth - 20
                    implicitHeight: implicitWidth
                }
            }
        }
    }
}

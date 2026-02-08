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

                SvgIcon {
                    iconName: "cpu"
                    strokeWidth: 0
                    fillColor: Config.colors.on_primary_container

                    anchors.centerIn: parent
                    width: parent.width - 15
                    height: width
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

                SvgIcon {
                    iconName: "memory-alt-outline-rounded"
                    strokeWidth: 0
                    fillColor: Config.colors.on_primary_container

                    anchors.centerIn: parent
                    width: parent.width - 20
                    height: width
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

                SvgIcon {
                    iconName: "hard-disk-rounded"
                    strokeWidth: 0
                    fillColor: Config.colors.on_primary_container

                    anchors.centerIn: parent
                    width: parent.width - 20
                    height: width
                }
            }
        }
    }
}

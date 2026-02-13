import Quickshell
import Quickshell.Widgets

import QtQuick
import QtQuick.Layouts

import qs.services
import qs.widgets
import qs.modules.tray

PanelWindow {
    id: root

    property double barHeight: 50
    property double barPadding: 6
    property double barRadius: 16
    property double barItemRadius: barRadius - barPadding
    property double widgetHeight: barHeight - barPadding * 2

    mask: Region {
        item: leftSection
        Region {
            item: rightSection
        }
    }
    anchors {
        left: true
        top: true
        right: true
    }
    implicitHeight: barHeight

    color: "transparent"

    RowLayout {
        anchors.top: parent.top
        anchors.left: parent.left
        anchors.right: parent.right

        BarSection {
            id: leftSection

            alignment: Qt.AlignLeft
            Layout.alignment: Qt.AlignLeft
            barHeight: root.barHeight
            barRadius: root.barRadius
            padding: root.barPadding

            children: [
                Rectangle {
                    color: Config.colors.primary_container
                    radius: root.barItemRadius

                    height: root.widgetHeight
                    width: workspaces.buttonsWidth + workspaces.margin * 2

                    Workspaces {
                        id: workspaces
                    }
                },
                WrapperMouseArea {
                    width: 20
                    height: root.widgetHeight

                    topMargin: (height - width) / 2
                    bottomMargin: (height - width) / 2

                    onClicked: {
                        Niri.nextKeyboardLayout();
                    }
                    cursorShape: Qt.PointingHandCursor

                    Rectangle {
                        color: Config.colors.primary_container
                        radius: parent.width / 3

                        Text {
                            anchors.centerIn: parent
                            text: Niri.activeKeyboardLayout

                            font.family: "Lexend"
                            font.pixelSize: 11
                            font.weight: 600
                            color: Config.colors.on_primary_container
                        }
                    }
                },
                RoundedImage {
                    source: "/home/semirose/.config/wallpaper/.current-wallpaper"
                    radius: root.barItemRadius
                    height: root.widgetHeight
                    width: root.widgetHeight * 16 / 9
                    watchSourceChange: true
                }
            ]
        }

        BarSection {
            id: rightSection

            alignment: Qt.AlignRight
            Layout.alignment: Qt.AlignRight
            barHeight: root.barHeight
            barRadius: root.widgetHeight / 2 + root.barPadding
            padding: root.barPadding

            children: [
                Tray {
                    parentWindow: root

                    height: root.widgetHeight
                },
                Rectangle {
                    color: Config.colors.primary_container
                    radius: root.widgetHeight / 2

                    height: root.widgetHeight
                    width: resourceMonitor.implicitWidth

                    ResourceMonitor {
                        id: resourceMonitor
                    }
                },
                Rectangle {
                    color: Config.colors.primary_container
                    radius: root.widgetHeight / 2

                    height: root.widgetHeight
                    width: networkMonitor.implicitWidth
                    Behavior on width {
                        SpringAnimation {
                            spring: 5
                            damping: 0.2
                            mass: 1
                        }
                    }

                    WrapperItem {
                        id: networkMonitor

                        margin: 3
                        implicitHeight: parent.height
                        rightMargin: implicitHeight / 3

                        RowLayout {
                            Rectangle {
                                Layout.alignment: Qt.AlignVCenter | Qt.AlignLeft
                                Layout.fillHeight: true
                                implicitWidth: height
                                color: Network.connected ? Config.colors.on_primary : Config.colors.surface_container_highest
                                radius: height / 2

                                SvgIcon {
                                    id: downloadIcon

                                    anchors.centerIn: parent
                                    width: parent.width / 1.8
                                    height: parent.height / 1.8

                                    iconName: "arrow-cool-down-rounded"
                                    fillColor: Config.colors.secondary
                                    strokeColor: Config.colors.secondary
                                    strokeWidth: 1

                                    Behavior on rotation {
                                        SpringAnimation {
                                            spring: 8
                                            damping: 0.3
                                            mass: 1
                                        }
                                    }

                                    Connections {
                                        target: Network

                                        function onDownloadChanged() {
                                            downloadIcon.rotation += Network.download ? 180 : -180;
                                        }
                                    }
                                }
                            }

                            Text {
                                text: Network.connected ? Network.usage : "Disconnected"

                                horizontalAlignment: Qt.AlignRight
                                Layout.leftMargin: 2

                                font.family: "Lexend"
                                font.pixelSize: 12
                                font.weight: 700
                                color: Config.colors.on_primary_container
                            }
                        }
                    }
                },
            ]
        }
    }
}

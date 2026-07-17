import Quickshell
import Quickshell.Widgets

import QtQuick
import QtQuick.Layouts

import qs.services
import qs.widgets
import qs.modules
import qs.modules.tray

PanelWindow {
    id: root

    property double barHeight: 50
    property double barPadding: 6
    property double barRadius: 16
    property double barItemRadius: barRadius - barPadding
    property double widgetHeight: barHeight - barPadding * 2

    color: "transparent"
    implicitHeight: barHeight
    anchors {
        left: true
        top: true
        right: true
    }
    mask: Region {
        item: leftSection

        Region {
            item: rightSection
        }
    }
    exclusionMode: ExclusionMode.Ignore

    RowLayout {
        anchors.fill: parent

        Rectangle {
            id: leftSection

            implicitHeight: root.barHeight
            color: Config.colors.background
            bottomRightRadius: root.barRadius
            implicitWidth: leftContent.implicitWidth + root.barPadding * 2

            Layout.alignment: Qt.AlignLeft

            RowLayout {
                id: leftContent

                spacing: root.barPadding

                anchors.top: parent.top
                anchors.topMargin: root.barPadding
                anchors.left: parent.left
                anchors.leftMargin: root.barPadding

                Rectangle {
                    color: Config.colors.primary_container
                    radius: root.barItemRadius

                    implicitHeight: root.widgetHeight
                    implicitWidth: workspaces.buttonsWidth + workspaces.margin * 2

                    Workspaces {
                        id: workspaces
                    }
                }

                Rectangle {
                    implicitWidth: 20
                    implicitHeight: implicitWidth
                    radius: implicitWidth / 3
                    color: Config.colors.primary_container

                    Text {
                        anchors.centerIn: parent
                        text: Niri.activeKeyboardLayout

                        font.family: "Lexend"
                        font.pixelSize: 11
                        font.weight: 600
                        color: Config.colors.on_primary_container
                    }

                    MouseArea {
                        anchors.fill: parent
                        cursorShape: Qt.PointingHandCursor

                        onClicked: {
                            Niri.nextKeyboardLayout();
                        }
                    }
                }

                RoundedImage {
                    cache: false
                    watchSourceChange: true
                    radius: root.barItemRadius
                    sourceHeight: implicitHeight
                    implicitHeight: root.widgetHeight
                    implicitWidth: root.widgetHeight * 16 / 9
                    source: "/home/semirose/.config/wallpaper/.current-wallpaper"
                }
            }

            Corner {
                color: Config.colors.background
                size: leftSection.height - root.barRadius + 5

                orientation: "top-left";
                anchors.left: leftContent.right
                anchors.leftMargin: root.barPadding
            }
        }

        Rectangle {
            id: rightSection

            implicitHeight: root.barHeight
            color: Config.colors.background
            bottomLeftRadius: implicitHeight / 2
            implicitWidth: rightContent.implicitWidth + root.barPadding * 2

            Layout.alignment: Qt.AlignRight

            RowLayout {
                id: rightContent

                spacing: root.barPadding
                layoutDirection: Qt.RightToLeft

                anchors.top: parent.top
                anchors.topMargin: root.barPadding
                anchors.right: parent.right
                anchors.rightMargin: root.barPadding

                Tray {
                    parentWindow: root

                    implicitHeight: root.widgetHeight
                }

                Rectangle {
                    color: Config.colors.primary_container
                    radius: root.widgetHeight / 2

                    implicitHeight: root.widgetHeight
                    implicitWidth: resourceMonitor.implicitWidth

                    ResourceMonitor {
                        id: resourceMonitor
                    }
                }

                Rectangle {
                    color: Config.colors.primary_container
                    radius: root.widgetHeight / 2

                    implicitHeight: root.widgetHeight
                    implicitWidth: networkMonitor.implicitWidth

                    Behavior on implicitWidth {
                        NumberAnimation {
                           	duration: 300
                           	easing.type: Easing.OutBack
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

                                Icon {
                                    id: downloadIcon
                                    anchors.centerIn: parent
                                    implicitWidth: parent.width / 1.6
                                    implicitHeight: parent.height / 1.6

                                    icon: Network.connected? "arrow-down" : "globe-off"
                                    foregroundColor: Config.colors.secondary
                                    rotation: _rotation

                                    Behavior on rotation {
                                        NumberAnimation {
                                            duration: 500
                                            easing.type: Easing.OutElastic
                                            easing.period: 0.5
                                        }
                                    }

                                    property real _rotation: 0
                                    Connections {
                                        target: Network

                                        function onDownloadChanged() {
                                            downloadIcon._rotation = Network.download ? 0 : 180;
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
                }
            }

            Corner {
                color: Config.colors.background
                size: rightSection.height / 2 + 5

                orientation: "top-right";
                anchors.right: rightContent.left
                anchors.rightMargin: root.barPadding
            }
        }
    }
}

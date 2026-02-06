import Quickshell
import Quickshell.Widgets
import QtQuick
import QtQuick.Layouts

PanelWindow {
    id: bar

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
            barHeight: bar.barHeight
            barRadius: bar.barRadius
            padding: bar.barPadding

            children: [
                Rectangle {
                    color: "red"
                    radius: bar.barItemRadius

                    height: bar.widgetHeight
                    width: workspaces.buttonsWidth + workspaces.margin * 2

                    Workspaces {
                        id: workspaces
                    }
                },
                WrapperMouseArea {
                    width: 20
                    height: bar.widgetHeight

                    topMargin: (height - width) / 2
                    bottomMargin: (height - width) / 2

                    onClicked: {
                        Niri.nextKeyboardLayout();
                    }
                    cursorShape: Qt.PointingHandCursor

                    Rectangle {
                        color: "white"
                        radius: parent.width / 3

                        Text {
                            anchors.centerIn: parent
                            text: Niri.activeKeyboardLayout

                            font.family: "Lexend"
                            font.pixelSize: 11
                            font.weight: 700
                            color: "green"
                        }
                    }
                },
                RoundedImage {
                    source: "/home/semirose/.config/wallpaper/.current-wallpaper"
                    radius: bar.barItemRadius
                    height: bar.widgetHeight
                    width: bar.widgetHeight * 16 / 9
                    watchSourceChange: true
                }
            ]
        }

        /*
        layer.enabled: true
        layer.samplerName: "iSource"
        layer.effect: ShaderEffect {
            readonly property real phase: Time.monotonic / 5.0
            readonly property real frequency: 10
            readonly property real amplitude: 0.05

            fragmentShader: "wiggly.frag.qsb"
        }
 */

        BarSection {
            id: rightSection

            alignment: Qt.AlignRight
            Layout.alignment: Qt.AlignRight
            barHeight: bar.barHeight
            barRadius: bar.widgetHeight / 2 + bar.barPadding
            padding: bar.barPadding

            children: [
                Rectangle {
                    color: "blue"
                    radius: bar.widgetHeight / 2

                    height: bar.widgetHeight
                    width: resourceMonitor.implicitWidth

                    ResourceMonitor {
                        id: resourceMonitor
                    }
                },
                Rectangle {
                    color: "blue"
                    radius: bar.widgetHeight / 2

                    height: bar.widgetHeight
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
                                Layout.alignment: Qt.AlignVCenter| Qt.AlignLeft
                                Layout.fillHeight: true
                                implicitWidth: height
                                color: Network.connected? "green": "gray"
                                radius: height / 2

                                Text {
                                    id: downloadIcon
                                    anchors.centerIn: parent

                                    Connections {
                                        target: Network
                                        function onDownloadChanged() {
                                            downloadIcon.rotation += Network.download? 180: -180
                                        }
                                    }
                                    Behavior on rotation {
                                        SpringAnimation {
                                            spring: 8
                                            damping: 0.3
                                            mass: 1
                                        }
                                    }

                                    text: "&#x10068;"
                                    textFormat: Text.MarkdownText
                                    font.family: "tabler-icons"
                                    font.pixelSize: parent.width / 1.5
                                    color: "white"
                                }
                            }

                            Text {
                               	text: Network.connected? Network.usage: "Disconnected"

                                horizontalAlignment: Qt.AlignRight
                                Layout.leftMargin: 2

                                font.family: "Lexend"
                                font.pixelSize: 12
                                font.weight: 700
                                color: "white"
                            }
                        }
                    }
                },
            ]
        }
    }
}

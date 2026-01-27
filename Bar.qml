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
                        id: ass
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
                    id: x
                    source: "/home/semirose/.config/wallpaper/.current-wallpaper"
                    radius: bar.barItemRadius
                    height: bar.widgetHeight
                    width: bar.widgetHeight * 16 / 9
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
            barRadius: bar.barRadius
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
                }
            ]
        }
    }
}

import Quickshell
import Quickshell.Widgets
import Quickshell.Io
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
                RoundedImage {
                    source: "/home/semirose/.config/wallpaper/.current-wallpaper"
                    radius: bar.barItemRadius
                    height: bar.widgetHeight
                    width: bar.widgetHeight * 16 / 9
                },
                Rectangle {
                    color: "red"
                    radius: bar.barItemRadius

                    height: bar.widgetHeight
                    width: workspaces.implicitWidth

                    MarginWrapperManager {
                        margin: 10
                    }
                    Workspaces {
                        id: workspaces
                    }
                }

                // Rectangle {
                //     width: 100
                //     height: bar.widgetHeight
                //     radius: bar.barItemRadius
                //     color: "green"
                // },
                // Rectangle {
                //     width: 100
                //     height: bar.widgetHeight
                //     radius: bar.barItemRadius
                //     color: "blue"
                // }


            ]
        }

        // RIGHT HALF
        BarSection {
            id: rightSection

            alignment: Qt.AlignRight
            Layout.alignment: Qt.AlignRight
            barHeight: bar.barHeight
            barRadius: bar.barRadius
            padding: bar.barPadding

            // children: [
            // ]
        }
    }
}

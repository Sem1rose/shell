import Quickshell
import Quickshell.Widgets
import Quickshell.Io
import QtQuick
import QtQuick.Layouts
import Quickshell.Wayland

RowLayout {
    id: root
    anchors.fill: parent
    spacing: 0

    Repeater {
        model: Niri.workspaces

        Rectangle {
            id: rect
            required property var modelData

            Layout.alignment: Qt.AlignCenter
            implicitWidth: 12
            implicitHeight: 12
            radius: 6

            Layout.leftMargin: 2
            Layout.rightMargin: 2

            Behavior on implicitWidth {
                NumberAnimation {
                    duration: 200
                    easing.type: Easing.InOutQuad
                }
            }

            color: "green"

            states: [
                State {
                    name: "selected"
                    when: rect.modelData.isFocused
                    PropertyChanges {
                        rect {
                            color: "blue"
                            implicitWidth: 30
                        }
                    }
                }
            ]

            transitions: Transition {
                to: "*"
                reversible: true
                ParallelAnimation {
                    SpringAnimation {
                        spring: 14
                        damping: 0.5
                        mass: 2
                    }
                    ColorAnimation {
                        duration: 100
                    }
                }
            }
        }
    }
}

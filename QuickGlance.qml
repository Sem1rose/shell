import Quickshell
import Quickshell.Widgets
import QtQuick
import QtQuick.Layouts

StackLayout {
    id: root

    property int fontSize: 12
    required property real pillItemWidth
    required property real pillItemHeight
    required property real margins

    Timer {
        interval: 1000
        running: true
        repeat: true

        onTriggered: {
            if (root.currentIndex === 1)
                root.currentIndex = 0
            else
                root.currentIndex = 1
        }
    }

    VolumeOsd {
        id: volumeOsd

        implicitWidth: StackLayout.isCurrentItem? 350 : 10
        implicitHeight: StackLayout.isCurrentItem? 75 : 10

        margin: StackLayout.isCurrentItem? 10 : 1

        Behavior on implicitWidth {
            SpringAnimation {
                spring: 9
                damping: 0.5
                mass: 1
            }
        }
        Behavior on implicitHeight {
            SpringAnimation {
                spring: 9
                damping: 0.5
                mass: 1
            }
        }
        Behavior on margin {
            NumberAnimation {
                duration: 100
            }
        }
    }

    WrapperItem {
        margin: root.margins

        RowLayout {
            anchors.fill: parent

            Rectangle {
                implicitHeight: root.pillItemHeight
                implicitWidth: root.pillItemWidth

                color: "red"
                radius: this.height / 2

                Layout.leftMargin: root.margins
                Layout.alignment: Qt.AlignVCenter | Qt.AlignLeft

                Text {
                    text: Time.day

                    font.family: "Lexend"
                    font.pixelSize: root.fontSize
                    font.weight: 700
                    color: "white"

                    Behavior on font.pixelSize {
                        NumberAnimation {
                            easing.type: Easing.OutCubic
                            duration: 300
                        }
                    }

                    anchors.centerIn: parent
                }
            }
            Rectangle {
                implicitHeight: root.pillItemHeight
                implicitWidth: root.pillItemWidth

                color: "#00FF00"
                radius: this.height / 2

                Layout.alignment: Qt.AlignCenter

                Text {
                    text: Time.time

                    font.family: "Lexend"
                    font.pixelSize: root.fontSize
                    font.weight: 700
                    color: "white"

                    Behavior on font.pixelSize {
                        NumberAnimation {
                            easing.type: Easing.OutCubic
                            duration: 300
                        }
                    }

                    anchors.centerIn: parent
                }
            }
            Rectangle {
                implicitHeight: root.pillItemHeight
                implicitWidth: root.pillItemWidth

                color: "#0000FF"
                radius: this.height / 2

                Layout.rightMargin: root.margins
                Layout.alignment: Qt.AlignVCenter | Qt.AlignRight

                Text {
                    text: Time.date

                    font.family: "Lexend"
                    font.pixelSize: root.fontSize
                    font.weight: 700
                    color: "white"

                    Behavior on font.pixelSize {
                        NumberAnimation {
                            easing.type: Easing.OutCubic
                            duration: 300
                        }
                    }

                    anchors.centerIn: parent
                }
            }
        }
    }
}

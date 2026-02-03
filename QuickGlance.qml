import Quickshell
import QtQuick
import QtQuick.Layouts

Item {
    id: root

    property int fontSize: 12
    required property real pillItemWidth
    required property real pillItemHeight
    required property real margins

    // implicitWidth: Math.max(pillItemWidth * 3 + margins * 4, volumeOsd.width)
    // implicitHeight: Math.max(pillItemHeight + margins * 2, volumeOsd.height)
    implicitWidth: pillItemWidth * 3 + margins * 4
    implicitHeight: pillItemHeight + margins * 2

    // VolumeOsd {
    //     id: volumeOsd
    // }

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

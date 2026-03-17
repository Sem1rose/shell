import Quickshell
import Quickshell.Widgets

import QtQuick
import QtQuick.Layouts

import qs.services
import qs.widgets

Stack {
    id: root

    property int fontSize: 12
    required property real pillItemWidth
    required property real pillItemHeight
    required property real margins
    property bool hold: false

    onHoldChanged: {
        if (hold)
            selectedIndex = 0;
    }

    children: [
        WrapperItem {
            implicitHeight: root.pillItemHeight + 2 * root.margins
            Layout.preferredWidth: root.width

            RowLayout {
                spacing: root.margins

                Rectangle {
                    implicitHeight: root.pillItemHeight
                    implicitWidth: root.pillItemWidth

                    color: Config.colors.surface_container_highest

                    radius: this.height / 2

                    Layout.leftMargin: root.margins
                    Layout.alignment: Qt.AlignVCenter | Qt.AlignLeft

                    Text {
                        text: Time.day

                        font.family: "Lexend"
                        font.pixelSize: root.fontSize
                        font.weight: 700
                        color: Config.colors.secondary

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

                    color: Config.colors.surface_container_highest
                    radius: this.height / 2

                    Layout.alignment: Qt.AlignCenter

                    Text {
                        text: Time.time

                        font.family: "Lexend"
                        font.pixelSize: root.fontSize
                        font.weight: 700
                        color: Config.colors.secondary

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

                    color: Config.colors.surface_container_highest
                    radius: this.height / 2

                    Layout.rightMargin: root.margins
                    Layout.alignment: Qt.AlignVCenter | Qt.AlignRight

                    Text {
                        text: Time.date

                        font.family: "Lexend"
                        font.pixelSize: root.fontSize
                        font.weight: 700
                        color: Config.colors.secondary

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
        },
        MusicTicker {
            selected: visible

            onShow: {
                if (!root.hold)
                    root.selectedIndex = 1
            }
            onHide: {
                if (!root.hold)
                    root.selectedIndex = 0
            }
        },
    ]
}

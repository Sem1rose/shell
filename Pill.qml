import Quickshell
import Quickshell.Widgets
import Quickshell.Io
import QtQuick
import QtQuick.Layouts
import Quickshell.Wayland

PanelWindow {
    id: pill

    exclusionMode: ExclusionMode.Ignore
    anchors {
        top: true
    }
    implicitWidth: container.implicitWidth
    implicitHeight: container.implicitHeight + pill_container.anchors.topMargin

    WlrLayershell.layer: WlrLayer.Overlay

    color: "transparent"

    Rectangle {
        id: pill_container

        property int margins: 10
        property int pill_item_height: 20
        property int pill_item_width: 60
        property int pill_height: pill_item_height + margins * 2
        PersistentProperties {
            id: persist
            reloadableId: "persistedStates"

            property bool payload_visible
        }

        state: "normal"

        Behavior on margins {
            SpringAnimation {
                spring: 14
                damping: 0.5
                mass: 2
            }
        }
        Behavior on pill_item_height {
            SpringAnimation {
                spring: 12
                damping: 0.3
                mass: 3
            }
        }
        Behavior on pill_item_width {
            SpringAnimation {
                spring: 10
                damping: 0.4
                mass: 3
            }
        }

        anchors.fill: parent
        anchors.topMargin: 5

        states: [
            State {
                name: "normal"
                PropertyChanges {
                    pill_container.margins: 10
                    pill_container.pill_item_height: 20
                    pill_container.pill_item_width: 60
                }
                PropertyChanges {
                    clockContainer.fontSize: 12
                }
            },
            // State {
            //     name: "clicked"
            //     when: persist.payload_visible
            //     PropertyChanges {
            //         pill_container.margins: 14
            //         pill_container.pill_item_height: 26
            //         pill_container.pill_item_width: 70
            //     }
            //     PropertyChanges {
            //         clockContainer.fontSize: 14
            //     }
            //     PropertyChanges {
            //         payload.Layout.bottomMargin: 0
            //     }
            // },
            State {
                name: "hovered"
                when: hoverArea.containsMouse || persist.payload_visible
                PropertyChanges {
                    pill_container.margins: 14
                    pill_container.pill_item_height: 26
                    pill_container.pill_item_width: 70
                }
                PropertyChanges {
                    clockContainer.fontSize: 14
                }
            }
        ]

        color: "#000000"
        radius: pill_container.pill_height / 2

        WrapperItem {
            id: container

            margin: pill_container.margins

            ColumnLayout {
                spacing: 0

                Item {
                    id: clockContainer

                    property int fontSize: 12

                    Layout.preferredWidth: pill_container.pill_item_width * 3 + pill_container.margins * 5
                    Layout.preferredHeight: pill_container.pill_item_height + pill_container.margins * 2
                    Layout.fillHeight: true
                    Layout.fillWidth: true

                    Layout.margins: -pill_container.margins

                    MouseArea {
                        id: hoverArea

                        anchors.fill: parent
                        hoverEnabled: true

                        // onEntered: {
                        //     if (!persist.payload_visible) {
                        //         pill_container.state = "hovored";
                        //         // pill_container.margins = 14;
                        //         // pill_container.pill_item_height = 26;
                        //         // pill_container.pill_item_width = 70;

                        //         // left.text.font.pixelSize = 14;
                        //         // center.text.font.pixelSize = 14;
                        //         // right.text.font.pixelSize = 14;
                        //     }
                        // }
                        // onExited: {
                        //     if (!persist.payload_visible) {
                        //         pill_container.state = "normal";
                        //         // pill_container.margins = 10;
                        //         // pill_container.pill_item_height = 20;
                        //         // pill_container.pill_item_width = 60;

                        //         // left.text.font.pixelSize = 12;
                        //         // center.text.font.pixelSize = 12;
                        //         // right.text.font.pixelSize = 12;
                        //     }
                        // }

                        onClicked: {
                            if (persist.payload_visible) {
                                persist.payload_visible = false;
                            } else {
                                persist.payload_visible = true;
                            }
                        }
                    }

                    Rectangle {
                        id: left
                        property Item text: _tr

                        width: pill_container.pill_item_width
                        height: pill_container.pill_item_height

                        color: "red"
                        radius: this.height / 2

                        anchors.leftMargin: pill_container.margins
                        anchors.left: parent.left
                        anchors.verticalCenter: parent.verticalCenter

                        Text {
                            id: _tl

                            text: Time.day

                            font.family: "Lexend"
                            font.pixelSize: clockContainer.fontSize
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
                        id: center
                        property Item text: _tc

                        width: pill_container.pill_item_width
                        height: pill_container.pill_item_height

                        color: "#00FF00"
                        radius: this.height / 2

                        anchors.centerIn: parent

                        Text {
                            id: _tc

                            text: Time.time

                            font.family: "Lexend"
                            font.pixelSize: clockContainer.fontSize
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
                        id: right
                        property Item text: _tr

                        width: pill_container.pill_item_width
                        height: pill_container.pill_item_height

                        color: "#0000FF"
                        radius: this.height / 2

                        anchors.rightMargin: pill_container.margins
                        anchors.right: parent.right
                        anchors.verticalCenter: parent.verticalCenter

                        Text {
                            id: _tr

                            text: Time.date

                            font.family: "Lexend"
                            font.pixelSize: clockContainer.fontSize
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

                ColumnLayout {
                    id: payload
                    spacing: 0

                    WavyCircularProgress {
                        size: 100

                        Layout.topMargin: pill_container.margins

                        Behavior on Layout.bottomMargin {
                            SpringAnimation {
                                spring: 6
                                damping: 0.5
                                mass: 2
                            }
                        }
                    }
                    WavyProgress {
                        size: 400

                        Layout.topMargin: pill_container.margins

                        Behavior on Layout.bottomMargin {
                            SpringAnimation {
                                spring: 6
                                damping: 0.5
                                mass: 2
                            }
                        }
                    }
                }
            }
        }
    }
}

import Quickshell
import Quickshell.Widgets
import Quickshell.Io
import QtQuick
import QtQuick.Layouts
import Quickshell.Wayland

PanelWindow {
    id: pill

    property int topMargin: 5

    exclusionMode: ExclusionMode.Ignore
    anchors {
        top: true
    }
    WlrLayershell.layer: WlrLayer.Overlay

    implicitWidth: pillContainer.width
    implicitHeight: pillContainer.height + topMargin

    color: "transparent"

    WrapperItem {
        topMargin: pill.topMargin

        Rectangle {
            id: pillContainer

            property int margins: 10
            property int pill_item_height: 20
            property int pill_item_width: 60
            property int pill_height: pill_item_height + margins * 2
            property bool payloadVisible: false

            color: "black"
            radius: pillContainer.pill_height / 2

            implicitWidth: contentContainer.width
            implicitHeight: contentContainer.height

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

            states: [
                State {
                    name: "normal"
                    when: !(hoverArea.containsMouse || pillContainer.payloadVisible)
                    PropertyChanges {
                        pillContainer.margins: 10
                        pillContainer.pill_item_height: 20
                        pillContainer.pill_item_width: 60
                    }
                    PropertyChanges {
                        clockContainer.fontSize: 12
                    }
                },
                State {
                    name: "hovered"
                    when: hoverArea.containsMouse || pillContainer.payloadVisible
                    PropertyChanges {
                        pillContainer.margins: 14
                        pillContainer.pill_item_height: 26
                        pillContainer.pill_item_width: 70
                    }
                    PropertyChanges {
                        clockContainer.fontSize: 14
                    }
                }
            ]

            ColumnLayout {
                id: contentContainer

                anchors.top: parent.top
                anchors.horizontalCenter: parent.horizontalCenter
                spacing: 0

                Item {
                    id: clockContainer

                    property int fontSize: 12

                    implicitWidth: pillContainer.pill_item_width * 3 + pillContainer.margins * 5
                    implicitHeight: pillContainer.pill_item_height + pillContainer.margins * 2

                    // anchors.fill: parent
                    // anchors.horizontalCenter: parent.horizontalCenter

                    // Layout.fillHeight: true
                    Layout.fillWidth: true
                    // anchors.fill: parent

                    // Layout.margins: -pillContainer.margins

                    MouseArea {
                        id: hoverArea

                        anchors.fill: parent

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

                        hoverEnabled: true
                        onClicked: {
                            if (pillContainer.payloadVisible) {
                                pillContainer.payloadVisible = false;
                            } else {
                                pillContainer.payloadVisible = true;
                            }
                        }
                    }

                    Rectangle {
                        id: left
                        property Item text: _tr

                        width: pillContainer.pill_item_width
                        height: pillContainer.pill_item_height

                        color: "red"
                        radius: this.height / 2

                        anchors.leftMargin: pillContainer.margins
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

                        width: pillContainer.pill_item_width
                        height: pillContainer.pill_item_height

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

                        width: pillContainer.pill_item_width
                        height: pillContainer.pill_item_height

                        color: "#0000FF"
                        radius: this.height / 2

                        anchors.rightMargin: pillContainer.margins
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

                WrapperItem {
                    id: payloadContainerWrapper

                    margin: pillContainer.margins
                    topMargin: 0
                    Layout.alignment: Qt.AlignHCenter // important
                    visible: height > 0 || pillContainer.payloadVisible

                    states: [
                        State {
                            name: "visible"
                            when: pillContainer.payloadVisible
                            PropertyChanges {
                                target: payloadContainerWrapper

                                implicitWidth: payload.implicitWidth + 2 * margin
                                implicitHeight: payload.implicitHeight + margin
                            }
                        },
                        State {
                            name: "hidden"
                            when: !pillContainer.payloadVisible
                            PropertyChanges {
                                target: payloadContainerWrapper

                                implicitWidth: 0
                                implicitHeight: 0
                            }
                        }
                    ]

                    transitions: [
                        Transition {
                            to: "visible"
                            ParallelAnimation {
                                SpringAnimation {
                                    property: "implicitWidth"
                                    spring: 10
                                    damping: 0.7
                                    mass: 2
                                }
                                SpringAnimation {
                                    property: "implicitHeight"
                                    spring: 6
                                    damping: 0.5
                                    mass: 2
                                }
                            }
                        },
                        Transition {
                            to: "hidden"
                            ParallelAnimation {
                                SmoothedAnimation {
                                    property: "implicitHeight"
                                    velocity: 2000
                                }
                                SmoothedAnimation {
                                    property: "implicitWidth"
                                    velocity: 2000
                                }
                            }
                        }
                    ]

                    Rectangle {
                        id: payloadContainer
                        color: "transparent"
                        clip: true

                        Column {
                            id: payload
                            spacing: pillContainer.margins
                            anchors.horizontalCenter: parent.horizontalCenter // important

                            WavyCircularScale {
                                size: 100
                                anchors.horizontalCenter: parent.horizontalCenter
                            }
                            WavyScale {
                                size: 400

                                anchors.horizontalCenter: parent.horizontalCenter
                                anchors.topMargin: pillContainer.margins
                            }
                            FatScale {
                                size: 400

                                anchors.horizontalCenter: parent.horizontalCenter
                                anchors.topMargin: pillContainer.margins
                            }
                            FatProgress {
                                size: 400

                                anchors.horizontalCenter: parent.horizontalCenter
                                anchors.topMargin: pillContainer.margins
                            }
                        }
                    }
                }
            }
        }
    }
}

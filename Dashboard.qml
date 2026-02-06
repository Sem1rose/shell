import Quickshell
import Quickshell.Widgets
import QtQuick
import QtQuick.Layouts

WrapperMouseArea {
    id: pillContainer

    property real pillHeight: pillItemHeight + margins * 2
    property real pillExpandedWidth: 400

    property bool hovored: false
    property bool expanded: false

    property alias pillItemWidth: quickGlance.pillItemWidth
    property alias margins: quickGlance.margins
    property alias pillItemHeight: quickGlance.pillItemHeight

    property real topLeftRadius
    property real bottomLeftRadius
    property real topRightRadius
    property real bottomRightRadius

    hoverEnabled: true
    onClicked: mouse => {
        if (mouse.y <= quickGlance.height) {
            toggleExpanded();
        }
    }
    onEntered: {
        if (!expanded) {
            peek();
        }
    }
    onExited: {
        if (!expanded) {
            unexpand();
        }
    }

    width: contentContainer.width
    height: contentContainer.height

    topLeftRadius: pillContainer.pillHeight / 2
    topRightRadius: pillContainer.pillHeight / 2
    bottomLeftRadius: pillContainer.hovored ? 50 : pillContainer.pillHeight / 2
    bottomRightRadius: pillContainer.hovored ? 50 : pillContainer.pillHeight / 2

    Behavior on margins {
        NumberAnimation {
           	duration: 300
           	easing.type: Easing.OutQuint
        }
    }
    Behavior on pillItemHeight {
        NumberAnimation {
           	duration: 300
           	easing.type: Easing.OutQuad
        }
    }
    Behavior on pillItemWidth {
        NumberAnimation {
           	duration: 300
           	easing.type: Easing.OutQuad
        }
    }

    function expand() {
        hovored = true;
        expanded = true;
    }
    function toggleExpanded() {
        hovored = true;
        expanded = !expanded;
    }
    function peek() {
        hovored = true
        expanded = false
    }
    function unexpand() {
        hovored = false
        expanded = false
    }

    ColumnLayout {
        id: contentContainer

        anchors.top: parent.top
        anchors.horizontalCenter: parent.horizontalCenter
        spacing: 0

        QuickGlance {
            id: quickGlance

            Layout.fillWidth: true
            hold: pillContainer.hovored || pillContainer.expanded

            fontSize: pillContainer.hovored ? 14 : 12
            pillItemHeight: pillContainer.hovored ? 26 : 20
            pillItemWidth: pillContainer.hovored ? 70 : 60
            margins: pillContainer.hovored ? 15 : 10
        }

        Item {
            id: ass
            clip: true

            Layout.margins: 15
            Layout.topMargin: 0
            Layout.bottomMargin: pillContainer.expanded? 15 : 0
            Layout.fillWidth: true

            visible: height > 0 || pillContainer.expanded
            implicitHeight: pillContainer.expanded? children[0].implicitHeight : 0
            implicitWidth: pillContainer.expanded || pillContainer.hovored && payload.hasPlayers ? pillContainer.pillExpandedWidth : 60 * 3 + 10 * 4

            Behavior on Layout.bottomMargin {
                NumberAnimation {
                   	duration: 200
                   	easing.type: Easing.OutCubic
                }
            }
            Behavior on implicitWidth {
                SpringAnimation {
                    spring: 8
                    damping: 0.55
                    mass: 2
                }
            }
            Behavior on implicitHeight {
                NumberAnimation {
                   	duration: 200
                   	easing.type: Easing.OutCubic
                }
            }


            QuickSettings {
            }
        }
        Rectangle {
            id: payloadContainer

            clip: true
            color: "blue"
            radius: 50 - pillContainer.margins

            Layout.margins: pillContainer.hovored && payload.hasPlayers ? 15 : 0
            Layout.topMargin: 0

            Layout.alignment: Qt.AlignHCenter
            visible: height > 0 || pillContainer.hovored

            implicitWidth: pillContainer.expanded || pillContainer.hovored && payload.hasPlayers ? pillContainer.pillExpandedWidth : 60 * 3 + 10 * 4

            states: [
                State {
                    name: "visible"
                    when: pillContainer.hovored && payload.hasPlayers

                    PropertyChanges {
                       	target: payloadContainer

                        implicitHeight: payload.implicitHeight
                    }
                },
                State {
                    name: "hidden"
                    when: true

                    PropertyChanges {
                       	target: payloadContainer

                        implicitHeight: 0
                    }
                },
            ]

            transitions: [
                Transition {
                    from: "visible"
                    to: "hidden"

                    NumberAnimation {
                        property: "implicitHeight"
                       	duration: 200
                       	easing.type: Easing.OutCubic
                    }
                },
                Transition {
                    from: "hidden"
                    to: "visible"

                    SpringAnimation {
                        property: "implicitHeight"

                        spring: 12
                        damping: 0.8
                        mass: 2
                    }
                },
            ]

            Behavior on Layout.margins {
                NumberAnimation {
                   	duration: 300
                   	easing.type: Easing.OutQuint
                }
            }
            Behavior on implicitWidth {
                SpringAnimation {
                    spring: 8
                    damping: 0.55
                    mass: 2
                }
            }
            // Behavior on implicitHeight {
            //     SpringAnimation {
            //         spring: 12
            //         damping: 0.8
            //         mass: 2
            //     }
            // }

            MediaPlayer {
                id: payload
            }

            // Column {
            //     id: payload

            //     property bool hasPlayers: true

            //     anchors.horizontalCenter: parent.horizontalCenter
            //     anchors.bottom: parent.bottom

            //     width: parent.width
            //     spacing: pillContainer.margins

            //     WavyCircularScale {
            //         size: 100
            //         anchors.horizontalCenter: parent.horizontalCenter
            //     }
            //     WavyScale {
            //         size: parent.width

            //         anchors.horizontalCenter: parent.horizontalCenter
            //         anchors.topMargin: pillContainer.margins
            //     }
            //     FatScale {
            //         size: parent.width

            //         anchors.horizontalCenter: parent.horizontalCenter
            //         anchors.topMargin: pillContainer.margins
            //     }
            //     FatProgress {
            //         size: parent.width

            //         anchors.horizontalCenter: parent.horizontalCenter
            //         anchors.topMargin: pillContainer.margins
            //     }
            // }
        }
    }
}

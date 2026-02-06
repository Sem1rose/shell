import Quickshell
import Quickshell.Widgets
import QtQuick
import QtQuick.Layouts

WrapperMouseArea {
    id: pillContainer

    readonly property real pillExpandedWidth: 400
    readonly property real pillItemHeight: pillContainer.hovored ? 26 : 20
    readonly property real pillItemWidth: pillContainer.hovored ? 70 : 60
    readonly property real margins: pillContainer.hovored ? 15 : 10

    property real _pillItemHeight: pillItemHeight
    property real _pillItemWidth: pillItemWidth
    property real _margins: margins

    property bool hovored: false
    property bool expanded: false

    property real topLeftRadius: pillItemHeight / 2 + margins
    property real topRightRadius: pillItemHeight / 2 + margins
    property real bottomLeftRadius: pillContainer.hovored && payload.hasPlayers ? 50 : pillItemHeight / 2 + margins
    property real bottomRightRadius: pillContainer.hovored && payload.hasPlayers ? 50 : pillItemHeight / 2 + margins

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

    Behavior on _margins {
        NumberAnimation {
           	duration: 200
           	easing.type: Easing.InOutQuad
        }
    }
    Behavior on _pillItemHeight {
        NumberAnimation {
           	duration: 300
           	easing.type: Easing.OutQuad
        }
    }
    Behavior on _pillItemWidth {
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
            pillItemWidth: pillContainer._pillItemWidth
            margins: pillContainer._margins
            pillItemHeight: pillContainer._pillItemHeight
        }

        Item {
            id: quickSettingsContainer
            clip: true

            Layout.margins: 15
            Layout.topMargin: 0
            Layout.bottomMargin: pillContainer.expanded? 15 : 0
            // Layout.fillWidth: true

            visible: height > 0 || pillContainer.expanded

            // implicitHeight: pillContainer.expanded? children[0].implicitHeight : 0
            // implicitWidth: pillContainer.expanded || pillContainer.hovored && payload.hasPlayers ? pillContainer.pillExpandedWidth : 60 * 3 + 10 * 4

            states: [
                State {
                    name: "expanded"
                    when: pillContainer.expanded

                    PropertyChanges {
                       	target: quickSettingsContainer

                        implicitHeight: quickSettings.implicitHeight
                        implicitWidth: pillContainer.pillExpandedWidth
                    }
                },
                State {
                    name: "visible"
                    when: pillContainer.hovored && payload.hasPlayers

                    PropertyChanges {
                       	target: quickSettingsContainer

                        implicitHeight: 0
                        implicitWidth: pillContainer.pillExpandedWidth
                    }
                },
                State {
                    name: "hidden"
                    when: true

                    PropertyChanges {
                       	target: quickSettingsContainer

                        implicitHeight: 0
                        implicitWidth: 60 * 3 + 10 * 4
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
                    NumberAnimation {
                        property: "implicitWidth"

                       	duration: 200
                       	easing.type: Easing.OutCubic
                    }
                },
                Transition {
                    from: "expanded"
                    to: "*"

                    NumberAnimation {
                        property: "implicitHeight"

                       	duration: 200
                       	easing.type: Easing.OutCubic
                    }
                    NumberAnimation {
                        property: "implicitWidth"

                       	duration: 200
                       	easing.type: Easing.OutCubic
                    }
                },
                Transition {
                    from: "*"
                    to: "expanded"

                    // SpringAnimation {
                    //     property: "implicitHeight"

                    //     spring: 12
                    //     damping: 0.8
                    //     mass: 2
                    // }
                    // SpringAnimation {
                    //     property: "implicitWidth"

                    //     spring: 8
                    //     damping: 0.55
                    //     mass: 2
                    // }
                    NumberAnimation {
                        property: "implicitHeight"

                       	duration: 300
                       	easing.type: Easing.OutQuint
                    }
                    NumberAnimation {
                        property: "implicitWidth"

                       	duration: 300
                       	easing.type: Easing.OutQuint
                    }
                },
            ]

            Behavior on Layout.margins {
                NumberAnimation {
                   	duration: 300
                   	easing.type: Easing.OutQuint
                }
            }
            Behavior on Layout.bottomMargin {
                NumberAnimation {
                   	duration: 200
                   	easing.type: Easing.OutCubic
                }
            }

            QuickSettings {
                id: quickSettings
            }
        }

        Rectangle {
            id: payloadContainer

            clip: true
            color: "blue"
            radius: 50 - pillContainer.margins

            Layout.margins: pillContainer.hovored && payload.hasPlayers ? 15 : 0
            Layout.topMargin: pillContainer.hovored && payload.hasPlayers ? 0 : 2

            Layout.alignment: Qt.AlignHCenter
            visible: height > 0 || pillContainer.hovored

            states: [
                State {
                    name: "visible"
                    when: pillContainer.hovored && payload.hasPlayers

                    PropertyChanges {
                       	target: payloadContainer

                        implicitHeight: payload.implicitHeight
                        implicitWidth: pillContainer.pillExpandedWidth
                    }
                },
                State {
                    name: "expanded"
                    when: pillContainer.expanded

                    PropertyChanges {
                       	target: payloadContainer

                        implicitWidth: pillContainer.pillExpandedWidth
                    }
                },
                State {
                    name: "hidden"
                    when: true

                    PropertyChanges {
                       	target: payloadContainer

                        implicitHeight: 0
                        implicitWidth: 60 * 3 + 10 * 4
                    }
                },
            ]

            transitions: [
                Transition {
                    from: "expanded"
                    to: "hidden"

                    NumberAnimation {
                        property: "implicitHeight"

                       	duration: 200
                       	easing.type: Easing.OutCubic
                    }
                    NumberAnimation {
                        property: "implicitWidth"

                       	duration: 200
                       	easing.type: Easing.OutCubic
                    }
                },
                Transition {
                    from: "visible"
                    to: "*"

                    NumberAnimation {
                        property: "implicitHeight"

                       	duration: 200
                       	easing.type: Easing.OutCubic
                    }
                    NumberAnimation {
                        property: "implicitWidth"

                       	duration: 200
                       	easing.type: Easing.OutCubic
                    }
                },
                Transition {
                    from: "*"
                    to: "visible"

                    SpringAnimation {
                        property: "implicitHeight"

                        spring: 12
                        damping: 0.8
                        mass: 2
                    }
                    SpringAnimation {
                        property: "implicitWidth"

                        spring: 8
                        damping: 0.55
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
            Behavior on Layout.topMargin {
                NumberAnimation {
                   	duration: 600
                   	easing.type: Easing.Linear
                }
            }
            // Behavior on implicitWidth {
            //     SpringAnimation {
            //         spring: 8
            //         damping: 0.55
            //         mass: 2
            //     }
            // }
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

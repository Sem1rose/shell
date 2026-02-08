import Quickshell
import Quickshell.Widgets

import QtQuick
import QtQuick.Layouts

import qs.services

WrapperMouseArea {
    id: pillContainer

    readonly property real pillExpandedWidth: 400
    readonly property real pillItemHeight: pillContainer.hovered ? 26 : 20
    readonly property real pillItemWidth: pillContainer.hovered ? 70 : 60
    readonly property real margins: pillContainer.hovered ? 15 : 10

    property real _pillItemHeight: pillItemHeight
    property real _pillItemWidth: pillItemWidth
    property real _margins: margins

    property bool hovered: false
    property bool expanded: false

    property real topLeftRadius: {
        if (quickGlance.selectedIndex === 0)
            return pillItemHeight / 2 + margins;
        else
            return height / 2;
    }
    property real topRightRadius: {
        if (quickGlance.selectedIndex === 0)
            return pillItemHeight / 2 + margins;
        else
            return height / 2;
    }
    property real bottomLeftRadius: {
        if (quickGlance.selectedIndex === 0)
            return pillContainer.hovered ? 50 : pillItemHeight / 2 + margins;
        else
            return height / 2;
    }
    property real bottomRightRadius: {
        if (quickGlance.selectedIndex === 0)
            return pillContainer.hovered ? 50 : pillItemHeight / 2 + margins;
        else
            return height / 2;
    }

    hoverEnabled: true
    onClicked: mouse => {
        if (mouse.y <= quickGlance.height) {
            toggleExpanded(true);
        }
    }
    onEntered: {
        if (!expanded && !hovered) {
            peek();
        }
    }
    onPositionChanged: {
        if (!expanded && !hovered) {
            peek();
        }
    }
    onExited: {
        if (!expanded) {
            unexpand();
        }
    }
    Keys.onPressed: (event)=> {
        if (event.key === Qt.Key_Escape) {
            unexpand();

            event.accepted = true;
        }
    }

    Behavior on _margins {
        NumberAnimation {
           	duration: 300

           	easing.type: Easing.OutBack
            easing.overshoot: 1.8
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

           	easing.type: Easing.OutBack
            easing.overshoot: 1.5
        }
    }

    function show() {
        quickGlance.hold = false;
    }
    function hide() {
        hovered = false;
        expanded = false;

        quickGlance.hold = true;
    }
    function expand() {
        hovered = true;
        expanded = true;

        quickGlance.hold = true;
        forceActiveFocus();
    }
    function toggleExpanded(_peek: bool) {
        if (expanded) {
            if (_peek)
                peek();
            else
                unexpand();
        } else
            expand();
    }
    function peek() {
        hovered = true
        expanded = false

        quickGlance.hold = true;
    }
    function unexpand() {
        hovered = false
        expanded = false

        focus = false

        quickGlance.hold = false;
    }

    ColumnLayout {
        id: contentContainer

        anchors.top: parent.top
        anchors.horizontalCenter: parent.horizontalCenter
        spacing: 0

        QuickGlance {
            id: quickGlance

            Layout.fillWidth: true
            hold: pillContainer.hovered || pillContainer.expanded

            fontSize: pillContainer.hovered ? 14 : 12
            pillItemWidth: pillContainer._pillItemWidth
            margins: pillContainer._margins
            pillItemHeight: pillContainer._pillItemHeight
        }

        Item {
            id: quickSettingsContainer
            clip: true

            Layout.margins: pillContainer.margins
            // Layout.topMargin: -15
            // Layout.bottomMargin: pillContainer.expanded? 15 : 0
            Layout.bottomMargin: 0
            Layout.alignment: Qt.AlignHCenter
            Layout.topMargin: 0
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

                        implicitHeight: quickSettings.implicitHeight + pillContainer.margins
                        implicitWidth: pillContainer.pillExpandedWidth
                    }
                },
                State {
                    name: "visible"
                    when: pillContainer.hovered && payload.hasPlayers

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
                        implicitWidth: 60 * 3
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
                    from: "hidden"
                    to: "visible"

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
                    SpringAnimation {
                        property: "implicitWidth"

                        spring: 8
                        damping: 0.55
                        mass: 2
                    }
                    NumberAnimation {
                        property: "implicitHeight"

                       	duration: 300
                        easing.type: Easing.OutBack
                        easing.overshoot: 1.4
                    }
                    // NumberAnimation {
                    //     property: "implicitWidth"

                    //     duration: 300
                    //     easing.type: Easing.OutBack
                    //     easing.overshoot: 1.5
                    // }
                },
            ]

            Behavior on Layout.margins {
                NumberAnimation {
                   	duration: 300
                   	easing.type: Easing.OutQuint
                }
            }

            QuickSettings {
                id: quickSettings

                anchors.bottom: parent.bottom
                anchors.bottomMargin: pillContainer.margins
            }
        }

        Item {
            id: payloadContainer

            clip: true

            // Layout.margins: pillContainer.hovored && payload.hasPlayers ? 15 : 0
            Layout.margins: 15
            // Layout.topMargin: pillContainer.hovored && payload.hasPlayers ? 0 : 2
            Layout.bottomMargin: 0
            Layout.topMargin: 0

            Layout.alignment: Qt.AlignHCenter
            visible: height > 0 || pillContainer.hovered

            states: [
                State {
                    name: "visible"
                    when: pillContainer.hovered && payload.hasPlayers

                    PropertyChanges {
                       	target: payloadContainer

                        implicitHeight: payload.implicitHeight + 15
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
                        implicitWidth: 60 * 3
                    }
                },
            ]

            transitions: [
                Transition {
                    from: "expanded"
                    to: "hidden"

                    NumberAnimation {
                        property: "implicitHeight"

                       	duration: 300
                       	easing.type: Easing.OutCubic
                    }
                    NumberAnimation {
                        property: "implicitWidth"

                       	duration: 300
                       	easing.type: Easing.OutCubic
                    }
                },
                Transition {
                    from: "hidden"
                    to: "expanded"

                    NumberAnimation {
                        property: "implicitWidth"

                       	duration: 300
                       	easing.type: Easing.OutCubic
                    }
                },
                Transition {
                    from: "visible"
                    to: "*"

                    NumberAnimation {
                        property: "implicitHeight"

                       	duration: 300
                       	easing.type: Easing.OutCubic
                    }
                    NumberAnimation {
                        property: "implicitWidth"

                       	duration: 300
                       	easing.type: Easing.OutCubic
                    }
                },
                Transition {
                    from: "*"
                    to: "visible"

                    // SpringAnimation {
                    //     property: "implicitHeight"

                    //     spring: 12
                    //     damping: 0.8
                    //     mass: 2
                    // }
                    SpringAnimation {
                        property: "implicitWidth"

                        spring: 8
                        damping: 0.55
                        mass: 2
                    }
                    NumberAnimation {
                        property: "implicitHeight"

                       	duration: 300
                       	easing.type: Easing.OutBack
                        easing.overshoot: 0.75
                    }
                    // NumberAnimation {
                    //     property: "implicitWidth"

                    //    	duration: 400
                    //    	easing.type: Easing.OutBack
                    //     easing.overshoot: 1.6
                    // }
                },
            ]

            Behavior on Layout.margins {
                NumberAnimation {
                   	duration: 200
                   	easing.type: Easing.OutCubic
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

                hasPlayers: true

                radius: 50 - pillContainer.margins

                anchors.bottom: parent.bottom
                anchors.bottomMargin: 15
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

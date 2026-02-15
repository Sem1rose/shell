import Quickshell
import Quickshell.Widgets

import QtQuick
import QtQuick.Layouts

import qs.services
import qs.modules
import qs.modules.quickglance

WrapperMouseArea {
    id: root

    property var parentWindow
    readonly property real pillExpandedWidth: 400
    readonly property real pillExpandedRadius: 50
    readonly property real margins: root.hovered ? 15 : 10
    readonly property real pillItemWidth: root.hovered ? 70 : 60
    readonly property real pillItemHeight: root.hovered ? 26 : 20

    property real _margins: margins
    property real _pillItemWidth: pillItemWidth
    property real _pillItemHeight: pillItemHeight

    property bool hovered: false
    property bool expanded: false

    property real topLeftRadius: {
        if (quickGlance.selectedIndex === 0)
            return root.pillItemHeight / 2 + root.margins;
        else
            return root.height / 2;
    }
    property real topRightRadius: {
        if (quickGlance.selectedIndex === 0)
            return root.pillItemHeight / 2 + root.margins;
        else
            return root.height / 2;
    }
    property real bottomLeftRadius: {
        if (payload.hasPlayers && (root.expanded || root.hovered))
            return payload.bottomLeftRadius + root.margins
        else if (!payload.hasPlayers && root.expanded)
            return quickSettings.bottomLeftRadius + root.margins
        else
            return root.height + root.margins;
    }
    property real bottomRightRadius: {
        if (payload.hasPlayers && (root.expanded || root.hovered))
            return payload.bottomRightRadius + root.margins
        else if (!payload.hasPlayers && root.expanded)
            return quickSettings.bottomRightRadius + root.margins
        else
            return root.height + root.margins;
    }

    Behavior on _margins {
        NumberAnimation {
           	duration: 300

           	easing.type: Easing.OutBack
            easing.overshoot: 1.5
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
        Windows.tryGetPopupsWindow(root.parentWindow.screen)?.closePopups()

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
            hold: root.hovered || root.expanded

            fontSize: root.hovered ? 14 : 12
            pillItemWidth: root._pillItemWidth
            margins: root._margins
            pillItemHeight: root._pillItemHeight
        }

        Item {
            id: quickSettingsContainer
            clip: true

            Layout.margins: root.margins
            // Layout.topMargin: -15
            // Layout.bottomMargin: root.expanded? 15 : 0
            Layout.bottomMargin: 0
            Layout.alignment: Qt.AlignHCenter
            Layout.topMargin: 0
            // Layout.fillWidth: true

            visible: height > 0 || root.expanded

            // implicitHeight: root.expanded? children[0].implicitHeight : 0
            // implicitWidth: root.expanded || root.hovored && payload.hasPlayers ? root.pillExpandedWidth : 60 * 3 + 10 * 4

            states: [
                State {
                    name: "expanded"
                    when: root.expanded

                    PropertyChanges {
                       	target: quickSettingsContainer

                        implicitHeight: quickSettings.implicitHeight + root.margins
                        implicitWidth: root.pillExpandedWidth
                    }
                },
                State {
                    name: "visible"
                    when: root.hovered && payload.hasPlayers

                    PropertyChanges {
                       	target: quickSettingsContainer

                        implicitHeight: 0
                        implicitWidth: root.pillExpandedWidth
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
                    // SpringAnimation {
                    //     property: "implicitWidth"

                    //     spring: 8
                    //     damping: 0.55
                    //     mass: 2
                    // }
                    // NumberAnimation {
                    //     property: "implicitHeight"

                    //     duration: 800
                    //     easing.type: Easing.OutElastic
                    //     easing.period: 0.5
                    // }
                    NumberAnimation {
                        property: "implicitHeight"

                        duration: 700
                        easing.type: Easing.OutElastic
                        easing.period: 0.7
                    }
                    NumberAnimation {
                        property: "implicitWidth"

                        duration: 800
                        easing.type: Easing.OutElastic
                        easing.period: 0.6
                    }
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

                rowHeight: (root.pillExpandedRadius - 15/*root.margins*/) * 2

                anchors.bottom: parent.bottom
                anchors.bottomMargin: root.margins
            }
        }

        Item {
            id: payloadContainer

            clip: true

            // Layout.margins: root.hovored && payload.hasPlayers ? 15 : 0
            Layout.margins: 15
            // Layout.topMargin: root.hovored && payload.hasPlayers ? 0 : 2
            Layout.bottomMargin: 0
            Layout.topMargin: 0

            Layout.alignment: Qt.AlignHCenter
            visible: height > 0 || root.hovered

            states: [
                State {
                    name: "visible"
                    when: root.hovered && payload.hasPlayers

                    PropertyChanges {
                       	target: payloadContainer

                        implicitHeight: payload.implicitHeight + 15
                        implicitWidth: root.pillExpandedWidth
                    }
                },
                State {
                    name: "expanded"
                    when: root.expanded

                    PropertyChanges {
                       	target: payloadContainer

                        implicitWidth: root.pillExpandedWidth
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
                    // SpringAnimation {
                    //     property: "implicitWidth"

                    //     spring: 8
                    //     damping: 0.55
                    //     mass: 2
                    // }
                    NumberAnimation {
                        property: "implicitHeight"

                        duration: 500
                        easing.type: Easing.OutElastic
                        easing.period: 1
                    }
                    NumberAnimation {
                        property: "implicitWidth"

                        duration: 700
                        easing.type: Easing.OutElastic
                        easing.period: 0.7
                    }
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

                radius: root.pillExpandedRadius - root.margins

                anchors.bottom: parent.bottom
                anchors.bottomMargin: 15
            }

            // Column {
            //     id: payload

            //     property bool hasPlayers: true

            //     anchors.horizontalCenter: parent.horizontalCenter
            //     anchors.bottom: parent.bottom

            //     width: parent.width
            //     spacing: root.margins

            //     WavyCircularScale {
            //         size: 100
            //         anchors.horizontalCenter: parent.horizontalCenter
            //     }
            //     WavyScale {
            //         size: parent.width

            //         anchors.horizontalCenter: parent.horizontalCenter
            //         anchors.topMargin: root.margins
            //     }
            //     FatScale {
            //         size: parent.width

            //         anchors.horizontalCenter: parent.horizontalCenter
            //         anchors.topMargin: root.margins
            //     }
            //     FatProgress {
            //         size: parent.width

            //         anchors.horizontalCenter: parent.horizontalCenter
            //         anchors.topMargin: root.margins
            //     }
            // }
        }
    }
}

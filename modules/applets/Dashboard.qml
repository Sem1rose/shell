import Quickshell
import Quickshell.Widgets

import QtQuick
import QtQuick.Layouts

import qs.services
import qs.widgets
import qs.modules
import qs.modules.quickglance

WrapperMouseArea {
    id: root

    property var parentWindow
    readonly property string name: "dashboard"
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
        for (var i = contentContainer.children.length - 1; i > 0; i--) {
            const revealer = contentContainer.children[i];
            if (revealer.childVisible)
                return revealer.child.bottomLeftRadius + root.margins;
        }

        return root.height + root.margins;
    }
    property real bottomRightRadius: {
        for (var i = contentContainer.children.length - 1; i > 0; i--) {
            const revealer = contentContainer.children[i];
            if (revealer.childVisible)
                return revealer.child.bottomRightRadius + root.margins;
        }

        return root.height + root.margins;
    }

    hoverEnabled: true
    implicitWidth: contentContainer.implicitWidth
    implicitHeight: contentContainer.implicitHeight

    onClicked: mouse => {
        if (mouse.y <= quickGlance.height) {
            root.toggleExpanded(true);
        }
    }
    onEntered: {
        if (!root.expanded && !root.hovered) {
            root.peek();
        }
    }
    onPositionChanged: {
        if (!root.expanded && !root.hovered) {
            root.peek();
        }
    }
    onExited: {
        if (!root.expanded) {
            root.unexpand();
        }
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

    Keys.onPressed: event => {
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
        Windows.tryGetPopupsWindow(root.parentWindow.screen)?._closePopups();

        if (expanded) {
            if (_peek)
                peek();
            else
                unexpand();
        } else
            expand();
    }
    function peek() {
        hovered = true;
        expanded = false;

        quickGlance.hold = true;
    }
    function unexpand() {
        hovered = false;
        expanded = false;
        focus = false;

        quickGlance.hold = false;
    }

    ColumnLayout {
        id: contentContainer

        spacing: 0
        anchors.top: parent.top
        anchors.horizontalCenter: parent.horizontalCenter

        QuickGlance {
            id: quickGlance

            hold: root.hovered || root.expanded
            fontSize: root.hovered ? 14 : 12
            pillItemWidth: root._pillItemWidth
            margins: root._margins
            pillItemHeight: root._pillItemHeight

            Layout.fillWidth: true
        }

        Revealer {
            id: quickSettingsContainer

            margin: root.margins
            slideDirection: "bottom"
            childVisible: root.expanded
            implicitWidth: (root.hovered && payload.hasPlayers) || childVisible ? root.pillExpandedWidth : root.pillItemWidth * 3

            Layout.topMargin: 0
            Layout.bottomMargin: 0
            Layout.margins: root.margins

            QuickSettings {
                id: quickSettings

                rowHeight: (root.pillExpandedRadius - 15) * 2
            }

            revealAnimation: NumberAnimation {
                duration: 650
                easing.type: Easing.OutElastic
                easing.period: 0.9
            }
            Behavior on implicitWidth {
                NumberAnimation {
                    duration: 650
                    easing.type: Easing.OutElastic
                    easing.period: 0.9
                }
            }
        }

        Revealer {
            id: prayerTimesContainer

            margin: root.margins
            slideDirection: "bottom"
            childVisible: root.expanded && prayers.canShow
            implicitWidth: (root.hovered && payload.hasPlayers) || childVisible ? root.pillExpandedWidth : root.pillItemWidth * 3

            Layout.topMargin: 0
            Layout.bottomMargin: 0
            Layout.margins: root.margins

            Prayers {
                id: prayers

                // canShow: true
                radius: root.pillExpandedRadius - root.margins
            }

            revealAnimation: NumberAnimation {
                duration: 650
                easing.type: Easing.OutElastic
                easing.period: 0.9
            }
            Behavior on implicitWidth {
                NumberAnimation {
                    duration: 650
                    easing.type: Easing.OutElastic
                    easing.period: 0.9
                }
            }
        }

        Revealer {
            id: payloadContainer

            margin: root.margins
            slideDirection: "bottom"
            childVisible: root.hovered && payload.hasPlayers
            implicitWidth: root.expanded || childVisible ? root.pillExpandedWidth : root.pillItemWidth * 3

            Layout.topMargin: 0
            Layout.bottomMargin: 0
            Layout.margins: root.margins

            // Item {
            //    	id: payload
            //    	property bool hasPlayers: false
            // }
            MediaPlayer {
                id: payload

                // hasPlayers: false
                radius: root.pillExpandedRadius - root.margins
            }

            revealAnimation: NumberAnimation {
                duration: 650
                easing.type: Easing.OutElastic
                easing.period: 0.9
            }
            Behavior on implicitWidth {
                NumberAnimation {
                    duration: 650
                    easing.type: Easing.OutElastic
                    easing.period: 0.9
                }
            }
        }
    }
}

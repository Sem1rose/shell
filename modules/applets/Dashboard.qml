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
    readonly property var margins: {
        "expanded": 15,
        "unexpanded": 10
    }
    readonly property var pillItemWidth: {
        "expanded": 70,
        "unexpanded": 60
    }
    readonly property var pillItemHeight: {
        "expanded": 26,
        "unexpanded": 20
    }
    readonly property real m_margins: hovered || expanded ? margins.expanded : margins.unexpanded
    readonly property real m_pillItemWidth: hovered || expanded ? pillItemWidth.expanded : pillItemWidth.unexpanded
    readonly property real m_pillItemHeight: hovered || expanded ? pillItemHeight.expanded : pillItemHeight.unexpanded

    property real a_margins: m_margins
    property real a_pillItemWidth: m_pillItemWidth
    property real a_pillItemHeight: m_pillItemHeight

    property bool hovered: false
    property bool expanded: false

    property real topLeftRadius: {
        if (quickGlance.selectedIndex === 0)
            return root.m_pillItemHeight / 2 + root.m_margins;
        else
            return root.height / 2;
    }
    property real topRightRadius: {
        if (quickGlance.selectedIndex === 0)
            return root.m_pillItemHeight / 2 + root.m_margins;
        else
            return root.height / 2;
    }
    property real bottomLeftRadius: {
        for (var i = contentContainer.children.length - 1; i > 0; i--) {
            const revealer = contentContainer.children[i];
            if (revealer.childVisible)
                return revealer.child.bottomLeftRadius + root.m_margins;
        }

        return root.height + root.m_margins;
    }
    property real bottomRightRadius: {
        for (var i = contentContainer.children.length - 1; i > 0; i--) {
            const revealer = contentContainer.children[i];
            if (revealer.childVisible)
                return revealer.child.bottomRightRadius + root.m_margins;
        }

        return root.height + root.m_margins;
    }

    hoverEnabled: true
    implicitWidth: contentContainer.implicitWidth
    implicitHeight: contentContainer.implicitHeight

    onClicked: mouse => {
        if (mouse.y <= quickGlance.height)
            toggleExpanded();
    }
    onEntered: {
        if (!expanded && !hovered)
            peek();
        else if (expanded)
            hovered = true;
    }
    onPositionChanged: {
        if (!expanded && !hovered)
            peek();
        else if (expanded)
            hovered = true;
    }
    onExited: {
        if (!expanded)
            unexpand();
        else
            hovered = false;
    }

    Behavior on a_margins {
        NumberAnimation {
            duration: 300

            easing.type: Easing.OutBack
            easing.overshoot: 1.5
        }
    }
    Behavior on a_pillItemHeight {
        NumberAnimation {
            duration: 300
            easing.type: Easing.OutQuad
        }
    }
    Behavior on a_pillItemWidth {
        NumberAnimation {
            duration: 300

            easing.type: Easing.OutBack
            easing.overshoot: 1.5
        }
    }

    Keys.onPressed: event => {
        if (event.key === Qt.Key_Escape) {
            toggleExpanded();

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
        expanded = true;

        quickGlance.hold = true;
        forceActiveFocus();
    }
    function toggleExpanded() {
        Windows.tryGetPopupsWindow(root.parentWindow.screen)?._closePopups();

        if (expanded) {
            if (hovered)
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
            fontSize: root.hovered || root.expanded ? 14 : 12
            pillItemWidth: root.a_pillItemWidth
            margins: root.a_margins
            pillItemHeight: root.a_pillItemHeight

            Layout.fillWidth: true
        }

        Revealer {
            id: quickSettingsContainer

            margin: root.m_margins
            slideDirection: "bottom"
            childVisible: root.expanded
            implicitWidth: ((root.hovered || root.expanded) && payload.hasPlayers) || childVisible ? root.pillExpandedWidth : root.m_pillItemWidth * 3

            Layout.topMargin: 0
            Layout.bottomMargin: 0
            Layout.margins: root.m_margins

            QuickSettings {
                id: quickSettings

                rowHeight: (root.pillExpandedRadius - root.margins.expanded) * 2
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

            margin: root.m_margins
            slideDirection: "bottom"
            childVisible: root.expanded && prayers.canShow
            implicitWidth: ((root.hovered || root.expanded) && payload.hasPlayers) || childVisible ? root.pillExpandedWidth : root.m_pillItemWidth * 3

            Layout.topMargin: 0
            Layout.bottomMargin: 0
            Layout.margins: root.m_margins

            Prayers {
                id: prayers

                // canShow: true
                radius: root.pillExpandedRadius - root.m_margins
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

            margin: root.m_margins
            slideDirection: "bottom"
            childVisible: (root.hovered || root.expanded) && payload.hasPlayers
            implicitWidth: root.expanded || childVisible ? root.pillExpandedWidth : root.m_pillItemWidth * 3

            Layout.topMargin: 0
            Layout.bottomMargin: 0
            Layout.margins: root.m_margins

            // Item {
            //    	id: payload
            //    	property bool hasPlayers: false
            // }
            MediaPlayer {
                id: payload

                // hasPlayers: false
                maxWidth: root.pillExpandedWidth
                implicitWidth: payloadContainer.width
                radius: root.pillExpandedRadius - root.m_margins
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

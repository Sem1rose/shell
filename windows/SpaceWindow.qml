import Quickshell
import QtQuick

import qs.services

PanelWindow {
    id: root

    readonly property double barHeight: 50
    property var _overrideBarHeight: null

    color: "transparent"
    implicitHeight: _overrideBarHeight !== null ? _overrideBarHeight : barHeight
    anchors {
        left: true
        top: true
        right: true
    }

    Behavior on implicitHeight {
        NumberAnimation {
           	duration: 100
           	easing.type: Easing.OutExpo
        }
    }

    function overrideBarHeight(val) {
        _overrideBarHeight = val
    }
    function resetBarHeight() {
        _overrideBarHeight = null
    }

    Connections {
        target: Niri

        function onOverviewActiveChanged() {
            if (Niri.overviewActive)
                root.overrideBarHeight(0)
            else
                root.resetBarHeight()
        }
    }
}

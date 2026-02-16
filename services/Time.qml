pragma Singleton

import Quickshell
import QtQuick

Singleton {
    id: root

    readonly property var now: clock.date;

    readonly property string date: {
        return Qt.formatDateTime(clock.date, "MMM d");
    }
    readonly property string day: {
        return Qt.formatDateTime(clock.date, "ddd");
    }
    readonly property string time: {
        return Qt.formatDateTime(clock.date, "h:mm");
    }

    property double monotonic: 0
    FrameAnimation {
        running: true
        onTriggered: {
            root.monotonic += 1;
        }
    }

    function format(format: var): var {
        return Qt.formatDateTime(clock.date, format);
    }

    SystemClock {
        id: clock
        precision: SystemClock.Minutes
    }
}

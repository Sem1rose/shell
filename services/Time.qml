pragma Singleton

import Quickshell
import QtQuick

Singleton {
    id: root
    readonly property string date: {
        Qt.formatDateTime(clock.date, "MMM d");
    }
    readonly property string day: {
        Qt.formatDateTime(clock.date, "ddd");
    }
    readonly property string time: {
        Qt.formatDateTime(clock.date, "h:mm");
    }
    property double monotonic: 0
    FrameAnimation {
        running: true
        onTriggered: {
            root.monotonic += 1;
        }
    }

    SystemClock {
        id: clock
        precision: SystemClock.Minutes
    }
}

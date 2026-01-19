pragma Singleton

import Quickshell
import QtQuick

Singleton {
    readonly property string date: {
        Qt.formatDateTime(clock.date, "MMM d");
    }
    readonly property string day: {
        Qt.formatDateTime(clock.date, "ddd");
    }
    readonly property string time: {
        Qt.formatDateTime(clock.date, "h:mm");
    }

    SystemClock {
        id: clock
        precision: SystemClock.Minutes
    }
}

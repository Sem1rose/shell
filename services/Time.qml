pragma Singleton

import Quickshell
import QtQuick

Singleton {
    id: root

    readonly property alias now: clock.date;

    readonly property string date: {
        return Qt.formatDateTime(clock.date, "MMM d");
    }
    readonly property string day: {
        return Qt.formatDateTime(clock.date, "ddd");
    }
    readonly property string time: {
        return Qt.formatDateTime(clock.date, "hh:mm");
    }

    property double monotonic: 0
    // FrameAnimation {
    //     running: true
    //     onTriggered: {
    //         console.log(1 / frameTime)
    //         root.monotonic += 1;
    //     }
    // }
    Timer {
        interval: 16
        running: true
        repeat: true
        onTriggered: {
            root.monotonic += 1;
        }
    }

    function format(format: var, dateTime = 3): var {
        switch (dateTime) {
        case 3:
            return Qt.formatDateTime(clock.date, format);
        case 2:
            return Qt.formatTime(clock.date, format);
        case 1:
            return Qt.formatDate(clock.date, format);
        default:
            console.error("dateTime should be between 1 and 3")
        }
    }

    SystemClock {
        id: clock

        precision: SystemClock.Seconds
    }
}

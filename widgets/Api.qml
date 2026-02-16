import Quickshell.Io
import QtQuick

Item {
    id: root

    property var url
    property var query: ({})
    property bool initialPoll
    property bool poll
    property real pollInterval

    signal polled(var result)

    Component.onCompleted: {
        if (initialPoll)
            root.doPoll()
    }

    function doPoll() {
        const formattedQuery = Object.entries(query).map(([key, value]) => `${key}=${value}`).join('&')
        const formattedUrl = `${url}?${formattedQuery}`

        process.exec(["curl", "-X", "GET", formattedUrl])
    }
    function doPollDelayed(duration: var) {
        if (poll) return;

        pollTimer.interval = duration;
        pollTimer.start();
    }

    Process {
        id: process

        stdout: StdioCollector {
            onStreamFinished: {
                root.polled(this.text);

                if (root.poll)
                    pollTimer.restart();
            }
        }
    }

    Timer {
        id: pollTimer

        interval: root.pollInterval
        repeat: root.poll

        onTriggered: {
            root.doPoll();
        }
    }
}

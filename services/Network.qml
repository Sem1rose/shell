pragma Singleton

import Quickshell
import Quickshell.Io
import QtQuick

Singleton {
    id: root

    property bool connected: false
    property bool download: true
    property string usage: "0 KB"
    property string connectionName: ""
    property string ipAddress: ""

    Process {
        command: ["vnstat", "-i", "enp6s0", "-l", "--json"]
        running: true

        stdout: SplitParser {
            onRead: line => {
                if (!root.connected) return;

                try {
                    const data = JSON.parse(line);
                    if (data) {
                        if ("jsonversion" in data || !("index" in data)) return;

                        const txRate = parseInt(data.tx.bytespersecond)
                        const rxRate = parseInt(data.rx.bytespersecond)

                        var getHumanReadableRate = (bytes) => {
                            bytes /= 1024;
                            for (const unit of ["KB", "MB"])
                            {
                                if (bytes < 1024)
                                    return (bytes < 1 ? 0 : (bytes <100? Math.round(bytes * 10) / 10 : Math.round(bytes))).toString() + " " + unit;

                                bytes /= 1024
                            }
                        };

                        if (txRate >= rxRate){
                            root.download = false;
                            root.usage = getHumanReadableRate(txRate);
                        } else {
                            root.download = true;
                            root.usage = getHumanReadableRate(rxRate);
                        }
                    } else {
                        console.error("Error while parsing line: ", line)
                    }
                } catch (e) {
                    console.error("Error while parsing vnstat output: ", e, line)
                }
            }
        }
    }

    Timer {
        interval: 2000
        repeat: true
        running: true
        onTriggered: {
            connectionStatusProcess.running = true;
        }
    }

    Process {
        id: connectionStatusProcess

        command: ["nmcli", "-c", "no", "-t", "d", "show", "enp6s0"]
        running: true

        stdout: SplitParser {
            onRead: line => {
                if (line.startsWith("GENERAL.STATE")) {
                    const state = line.split(":")[1]
                    root.connected = state.split(" ")[1] == "(connected)"
                } else if (line.startsWith("GENERAL.CONNECTION")) {
                    root.connectionName = line.split(":")[1]
                } else if (line.startsWith("IP4.ADDRESS")) {
                    root.ipAddress = line.split(":")[1].split("/")[0]
                }
            }
        }
    }
}

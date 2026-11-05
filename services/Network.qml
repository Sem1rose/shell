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
    // property string ipAddress: ""
    property string netInterface: ""
    property bool hasInterface: netInterface != ""

    Process {
        id: networkUsageProcess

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

        command: ["nmcli", "-c", "no", "-t", "d"]
        running: true

        stdout: SplitParser {
            onRead: line => {
                var items = line.split(':');
                if (items[0] == root.netInterface) {
                    if (items[2] != "connected") {
                        root.connected = false;
                        root.netInterface = "";
                        console.log("disconnected from", items[0], items[3]);

                        networkUsageProcess.running = false;
                    }
                } else if (items[2] == "connected") {
                    if (!root.hasInterface || root.hasInterface && items[1] == "ethernet") {
                        root.connected = true;
                        root.netInterface = items[0];
                        root.connectionName = items[3];
                        console.log("connected to", items[0], items[3]);

                        networkUsageProcess.exec(["vnstat", "-i", root.netInterface, "-l", "--json"]);
                    }
                }
            }
        }
    }
}

pragma Singleton

import Quickshell
import Quickshell.Widgets
import Quickshell.Io
import QtQuick
import QtQuick.Layouts

Singleton {
    id: root

    property real cpuUsage
    property real diskUsage
    property real memoryUsage

    Process {
        command: ["iostat", "-sx", " ", "1"]
        running: true

        stdout: SplitParser {
            onRead: line => {
                const parsed = parseFloat(line.split(/\s+/)[1]);
                if (parsed) {
                    root.cpuUsage = parsed;
                }
            }
        }
    }
    Process {
        command: ["iostat", "-sx", "nvme0n1", "1"]
        running: true

        stdout: SplitParser {
            onRead: line => {
                var parts = line.split(/\s+/);
                const parsed = parseFloat(parts[parts.length - 1]);
                if (parts[0] === "nvme0n1" && parsed) {
                    root.diskUsage = parsed;
                }
            }
        }
    }
    Process {
        command: ["free", "-s", "1"]
        running: true

        stdout: SplitParser {
            onRead: line => {
                var parts = line.split(/\s+/);
                const total = parseFloat(parts[1]);
                const used = parseFloat(parts[2]);
                if (parts[0] === "Mem:" && total && used) {
                    root.memoryUsage = used * 100 / total;
                }
            }
        }
    }
}

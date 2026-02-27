pragma Singleton

import Quickshell
import Quickshell.Io
import QtQuick

import qs.services

Singleton {
    id: root

    property bool enabled

    IpcHandler {
        target: "pill"

        function dashboard(): void {
            Object.values(Windows.pillWindows).forEach(x => x.changeApplet("dashboard"))
        }
        function powermenu(): void {
            Object.values(Windows.pillWindows).forEach(x => x.changeApplet("powermenu"))
        }
        function applauncher(): void {
            Object.values(Windows.pillWindows).forEach(x => x.changeApplet("applauncher"))
        }
        function toggleHide() {
            Object.values(Windows.pillWindows).forEach(x => x.toggleHide());
        }
    }

    IpcHandler {
        target: "control"

        function incVolume(): void {
            Volume.outputVolume = Math.min(1, Volume.outputVolume + 0.05);
        }
        function decVolume(): void {
            Volume.outputVolume = Math.max(0, Volume.outputVolume - 0.05);
        }
        function toggleVolumeMute(): void {
            Volume.outputMuted = !Volume.outputMuted;
        }
    }
}

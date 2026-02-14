pragma Singleton

import Quickshell
import Quickshell.Io
import QtQuick

import qs.services

Singleton {
    id: root

    // IpcHandler {
    //     target: "pill"

    //     function dashboard(): void {
    //         Windows.tryGetPopupsWindow(root.screen)?.closePopups()
    //         stackLayout.selectedIndex = 0;
    //         dashboard.toggleExpanded(false);
    //     }
    //     function powerMenu(): void {
    //         Windows.tryGetPopupsWindow(root.screen)?.closePopups()
    //         stackLayout.selectedIndex = 1;
    //     }
    //     function incVolume(): void {
    //         Volume.outputVolume = Math.min(1, Volume.outputVolume + 0.05);
    //     }
    //     function decVolume(): void {
    //         Volume.outputVolume = Math.max(0, Volume.outputVolume - 0.05);
    //     }
    //     function toggleVolumeMute(): void {
    //         Volume.outputMuted = !Volume.outputMuted;
    //     }
    // }
}

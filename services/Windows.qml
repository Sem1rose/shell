pragma Singleton

import Quickshell

import QtQuick

Singleton {
    id: root

    property var barWindows: ({})
    property var pillWindows: ({})
    property var popupsWindows: ({})

    function registerBarWindow(screen, window) {
        barWindows[screen.name] = window;
    }
    function registerPillWindow(screen, window) {
        pillWindows[screen.name] = window;
    }
    function registerPopupsWindow(screen, window) {
        popupsWindows[screen.name] = window
    }

    function tryGetBarWindow(screen) {
        return barWindows[screen.name] || null
    }
    function tryGetPillWindow(screen) {
        return pillWindows[screen.name] || null
    }
    function tryGetPopupsWindow(screen) {
        return popupsWindows[screen.name] || null
    }
}

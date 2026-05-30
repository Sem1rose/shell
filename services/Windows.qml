pragma Singleton

import Quickshell

import QtQuick

Singleton {
    id: root

    property var screens: ({})

    function addAndRegister(screenName, window, type) {
        if (!(screenName in screens))
            screens[screenName] = {
                "bar": null,
                "pill": null,
                "popups": null
            }

        screens[screenName][type] = window;
    }

    function registerBarWindow(screen, window) {
        // for (var key of Object.keys(screens))
        //     if (!key || key === "")
        //         delete screens[key]
        addAndRegister(screen.name, window, "bar")
    }
    function registerPillWindow(screen, window) {
        addAndRegister(screen.name, window, "pill")
    }
    function registerPopupsWindow(screen, window) {
        addAndRegister(screen.name, window, "popups")
    }

    function tryGetBarWindow(screen) {
        return screens[screen.name]?.bar || null
    }
    function tryGetPillWindow(screen) {
        return screens[screen.name]?.pill || null
    }
    function tryGetPopupsWindow(screen) {
        return screens[screen.name]?.popups || null
    }

    function getAllBarWindows() {
        return Object.values(screens).map(x => x.bar)
    }
    function getAllPillWindows() {
        return Object.values(screens).map(x => x.pill)
    }
    function getAllPopupsWindows() {
        return Object.values(screens).map(x => x.popups)
    }
}

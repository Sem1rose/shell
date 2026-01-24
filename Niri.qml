pragma Singleton

import Quickshell
import Quickshell.Io
import QtQuick

// https://github.com/noctalia-dev/noctalia-shell/blob/main/Services/Compositor/NiriService.qml
Singleton {
    id: root

    property var workspaces: []
    property var windows: []
    property var focusedWindow: null
    property bool overviewActive: false
    property string activeKeyboardLayout
    property var keyboardLayouts: []

    signal workspaceChanged
    signal activeWindowChanged
    signal windowListChanged

    property var workspacesDict: ({})

    Component.onCompleted: {
        niriEventStream.connected = true;
        niriCommandSocket.connected = true;

        sendSocketCommand(niriEventStream, "EventStream");
        updateWorkspaces();
        updateWindows();
        Logger.i("NiriService", "Service started");
    }

    // command from https://yalter.github.io/niri/niri_ipc/enum.Request.html
    function sendSocketCommand(sock, command) {
        sock.write(JSON.stringify(command) + "\n");
        sock.flush();
    }

    function updateWorkspaces() {
        sendSocketCommand(niriCommandSocket, "Workspaces");
    }

    function updateWindows() {
        sendSocketCommand(niriCommandSocket, "Windows");
    }

    function recollectWorkspaces(workspacesData) {
        const workspacesList = [];
        workspacesDict = {};

        for (const ws of workspacesData) {
            const wsData = {
                "id": ws.id,
                "idx": ws.idx,
                "name": ws.name || "",
                "isFocused": ws.is_focused === true,
                // "isActive": ws.is_active === true,
                "isUrgent": ws.is_urgent === true,
                "isOccupied": ws.active_window_id ? true : false
            };

            workspacesList.push(wsData);
            workspacesDict[ws.id] = wsData;
        }

        workspacesList.sort((a, b) => {
            return a.idx - b.idx;
        });

        workspaces = [];
        for (var i = 0; i < workspacesList.length; i++) {
            workspaces.push(workspacesList[i]);
        }

        workspaceChanged();
    }

    Socket {
        id: niriCommandSocket
        path: Quickshell.env("NIRI_SOCKET")
        connected: false

        parser: SplitParser {
            onRead: function (line) {
                try {
                    const data = JSON.parse(line);

                    if (data && data.Ok) {
                        const res = data.Ok;
                        if (res.Windows) {
                            recollectWindows(res.Windows);
                        } else if (res.Workspaces) {
                            recollectWorkspaces(res.Workspaces);
                        }
                    } else {
                        Logger.e("NiriService", "Niri returned an error:", data.Err, line);
                    }
                } catch (e) {
                    Logger.e("NiriService", "Failed to parse data from socket:", e, line);
                    return;
                }
            }
        }
    }

    Socket {
        id: niriEventStream
        path: Quickshell.env("NIRI_SOCKET")
        connected: false

        parser: SplitParser {
            onRead: data => {
                try {
                    const event = JSON.parse(data.trim());

                    if (event.WorkspacesChanged) {
                        recollectWorkspaces(event.WorkspacesChanged.workspaces);
                    } else if (event.WorkspaceActivated) {
                        updateWorkspaces();
                    } else if (event.WindowOpenedOrChanged) {
                        handleWindowOpenedOrChanged(event.WindowOpenedOrChanged);
                    } else if (event.WindowClosed) {
                        handleWindowClosed(event.WindowClosed);
                    } else if (event.WindowsChanged) {
                        handleWindowsChanged(event.WindowsChanged);
                    } else if (event.WindowFocusChanged) {
                        handleWindowFocusChanged(event.WindowFocusChanged);
                    } else if (event.OverviewOpenedOrClosed) {
                        handleOverviewOpenedOrClosed(event.OverviewOpenedOrClosed);
                    } else if (event.KeyboardLayoutsChanged) {
                        handleKeyboardLayoutsChanged(event.KeyboardLayoutsChanged);
                    } else if (event.KeyboardLayoutSwitched) {
                        handleKeyboardLayoutSwitched(event.KeyboardLayoutSwitched);
                    }
                } catch (e) {
                    Logger.e("NiriService", "Error parsing event stream:", e, data);
                }
            }
        }
    }

    function getWindowData(win) {
        return {
            "id": win.id,
            "title": win.title || "",
            "appId": win.app_id || "",
            "workspaceId": win.workspace_id || -1,
            "isFocused": win.is_focused === true
        };
    }

    function toSortedWindowList(windowList) {
        return windowList.map(win => {
            const workspace = workspacesDict[win.workspaceId];

            return {
                window: win,
                workspaceIdx: workspace ? workspace.idx : 0
            };
        }).sort((a, b) => {
            if (a.workspaceIdx !== b.workspaceIdx) {
                return a.workspaceIdx - b.workspaceIdx;
            }
            return a.window.id - b.window.id;
        }).map(x => x.window);
    }

    function recollectWindows(windowsData) {
        windows = toSortedWindowList(windowsData.map(x => getWindowData(x)));
        windowListChanged();

        for (var i = 0; i < windows.length; i++) {
            if (windows[i].isFocused && focusedWindow?.id !== windows[i].id) {
                focusedWindow = windows[i];
                break;
            }
        }
        activeWindowChanged();
    }

    function handleWindowOpenedOrChanged(eventData) {
        try {
            const windowData = eventData.window;
            const existingIndex = windows.findIndex(w => w.id === windowData.id);
            const newWindow = getWindowData(windowData);

            if (existingIndex >= 0) {
                windows[existingIndex] = newWindow;
            } else {
                windows.push(newWindow);
            }
            windows = toSortedWindowList(windows);

            if (newWindow.isFocused) {
                // Clear focus on the previously focused window by ID (not index, since list was re-sorted)
                if (focusedWindow === null || focusedWindow.id !== newWindow.id) {
                    const oldFocusedWindow = windows.find(w => w.id === focusedWindow.id);
                    if (oldFocusedWindow) {
                        oldFocusedWindow.isFocused = false;
                    }

                    activeWindowChanged();
                }

                focusedWindow = newWindow;
            }

            windowListChanged();
        } catch (e) {
            Logger.e("NiriService", "Error handling WindowOpenedOrChanged:", e);
        }
    }

    function handleWindowClosed(eventData) {
        try {
            const windowId = eventData.id;
            const windowIndex = windows.findIndex(w => w.id === windowId);

            if (windowIndex >= 0) {
                if (windowId === focusedWindow?.id) {
                    focusedWindow = null;
                    activeWindowChanged();
                }

                windows.splice(windowIndex, 1);
                windowListChanged();
            }
        } catch (e) {
            Logger.e("NiriService", "Error handling WindowClosed:", e);
        }
    }

    function handleWindowsChanged(eventData) {
        try {
            const windowsData = eventData.windows;
            recollectWindows(windowsData);
        } catch (e) {
            Logger.e("NiriService", "Error handling WindowsChanged:", e);
        }
    }

    function handleWindowFocusChanged(eventData) {
        try {
            const focusedId = eventData.id;

            if (focusedId !== focusedWindow?.id) {
                if (focusedWindow) {
                    focusedWindow.isFocused = false;

                    const oldFocusedWindow = windows.find(w => w.id === focusedWindow.id);
                    if (oldFocusedWindow) {
                        oldFocusedWindow.isFocused = false;
                    }
                }

                if (focusedId) {
                    const new_window = windows.find(w => w.id === focusedId);

                    if (new_window) {
                        new_window.isFocused = true;
                    }

                    focusedWindow = new_window ? new_window : null;
                } else {
                    focusedWindow = null;
                }

                activeWindowChanged();
            }
        } catch (e) {
            Logger.e("NiriService", "Error handling WindowFocusChanged:", e);
        }
    }

    function handleOverviewOpenedOrClosed(eventData) {
        try {
            overviewActive = eventData.is_open;
        } catch (e) {
            Logger.e("NiriService", "Error handling OverviewOpenedOrClosed:", e);
        }
    }

    function handleKeyboardLayoutsChanged(eventData) {
        try {
            keyboardLayouts = eventData.keyboard_layouts.names;
            const layoutName = keyboardLayouts[eventData.keyboard_layouts.current_idx];
            activeKeyboardLayout = layoutName.toUpperCase().substring(0, 2);
        } catch (e) {
            Logger.e("NiriService", "Error handling keyboardLayoutsChanged:", e);
        }
    }

    function handleKeyboardLayoutSwitched(eventData) {
        try {
            const layoutName = keyboardLayouts[eventData.idx];
            activeKeyboardLayout = layoutName.toUpperCase().substring(0, 2);
        } catch (e) {
            Logger.e("NiriService", "Error handling KeyboardLayoutSwitched:", e);
        }
    }

    function switchToWorkspace(idx: int) {
        try {
            Quickshell.execDetached(["niri", "msg", "action", "focus-workspace", idx.toString()]);
        } catch (e) {
            Logger.e("NiriService", "Failed to switch workspace:", e);
        }
    }
    function nextWorkspace() {
        try {
            Quickshell.execDetached(["niri", "msg", "action", "focus-workspace-down"]);
        } catch (e) {
            Logger.e("NiriService", "Failed to switch workspace:", e);
        }
    }
    function previousWorkspace() {
        try {
            Quickshell.execDetached(["niri", "msg", "action", "focus-workspace-up"]);
        } catch (e) {
            Logger.e("NiriService", "Failed to switch workspace:", e);
        }
    }

    function switchToKeyboardLayout(name: string) {
        try {
            Quickshell.execDetached(["niri", "msg", "action", "switch-layout", name]);
        } catch (e) {
            Logger.e("NiriService", "Failed to switch workspace:", e);
        }
    }
    function nextKeyboardLayout() {
        try {
            Quickshell.execDetached(["niri", "msg", "action", "switch-layout", "next"]);
        } catch (e) {
            Logger.e("NiriService", "Failed to switch workspace:", e);
        }
    }

    function focusWindow(window) {
        try {
            Quickshell.execDetached(["niri", "msg", "action", "focus-window", "--id", window.id.toString()]);
        } catch (e) {
            Logger.e("NiriService", "Failed to switch window:", e);
        }
    }
    function closeWindow(window) {
        try {
            Quickshell.execDetached(["niri", "msg", "action", "close-window", "--id", window.id.toString()]);
        } catch (e) {
            Logger.e("NiriService", "Failed to close window:", e);
        }
    }
}

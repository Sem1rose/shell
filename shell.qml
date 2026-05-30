import Quickshell

import QtQuick
import Quickshell.Io

import qs.services
import qs.windows

ShellRoot {
    IpcHandler {
        target: "pill"

        function dashboard(): void {
            Windows.getAllPillWindows().forEach(x => x.changeApplet("dashboard"))
        }
        function powermenu(): void {
            Windows.getAllPillWindows().forEach(x => x.changeApplet("powermenu"))
        }
        function applauncher(): void {
            Windows.getAllPillWindows().forEach(x => x.changeApplet("applauncher"))
        }
        function wallpaperselector(): void {
            Windows.getAllPillWindows().forEach(x => x.changeApplet("wallpaperselector"))
        }
        function emojipicker(): void {
            Windows.getAllPillWindows().forEach(x => x.changeApplet("emojipicker"))
        }
        function toggleHide() {
            Windows.getAllPillWindows().forEach(x => x.toggleHide());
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

    Variants {
        model: {
            return Quickshell.screens.filter(x => x.name !== null && x.name.trim() !== "")
        }

        Scope {
            id: scope
            required property var modelData

            CornersWindow {
                screen: scope.modelData

                barHeight: barWindow.barHeight
            }

            PillWindow {
                id: pillWindow

                screen: scope.modelData

                Component.onCompleted: {
                    Windows.registerPillWindow(screen, pillWindow);
                }
            }

            SpaceWindow {
                id: spaceWindow

                screen: scope.modelData
            }

            BarWindow {
                id: barWindow

                screen: scope.modelData

                Component.onCompleted: {
                    Windows.registerBarWindow(screen, barWindow);
                }
            }

            PopupsWindow {
                id: popupsWindow

                screen: scope.modelData

                Component.onCompleted: {
                    Windows.registerPopupsWindow(screen, popupsWindow);
                }
            }
        }
    }
}

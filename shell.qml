import Quickshell

import QtQuick

import qs.services
import qs.windows

ShellRoot {
    Component.onCompleted: {
        IPCHandler.enabled = true;
        NotificationService;
    }

    Variants {
        model: Quickshell.screens

        Loader {
            id: barWindowLoader

            required property ShellScreen modelData
            active: true

            sourceComponent: BarWindow {
                id: barWindow

                screen: barWindowLoader.modelData

                Component.onCompleted: {
                    Windows.registerBarWindow(screen, barWindow);
                }
            }
        }
    }
    Variants {
        model: Quickshell.screens

        Loader {
            id: pillWindowLoader

            required property ShellScreen modelData
            active: true

            sourceComponent: PillWindow {
                id: pillWindow

                screen: pillWindowLoader.modelData

                Component.onCompleted: {
                    Windows.registerPillWindow(screen, pillWindow);
                }
            }
        }
    }
    Variants {
        model: Quickshell.screens

        Loader {
            id: cornersLoader
            active: true

            required property var modelData

            sourceComponent: CornersWindow {
                screen: cornersLoader.modelData
            }
        }
    }
    Variants {
        model: Quickshell.screens

        Loader {
            id: popupsWindowLoader
            active: true

            required property var modelData

            sourceComponent: PopupsWindow {
                id: popupsWindow

                screen: popupsWindowLoader.modelData

                Component.onCompleted: {
                    Windows.registerPopupsWindow(modelData, popupsWindow);
                }
            }
        }
    }
}

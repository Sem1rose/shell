import Quickshell

import QtQuick

import qs.services
import qs.windows

ShellRoot {
    Component.onCompleted: {
        IPCHandler.enabled = true;
        NotificationService;
    }

    // Variants {
    //     model: Quickshell.screens

        Loader {
            id: popupsWindowLoader
            active: true

            // required property var modelData

            sourceComponent: PopupsWindow {
                id: popupsWindow

                // screen: popupsWindowLoader.modelData

                Component.onCompleted: {
                    Windows.registerPopupsWindow(screen, popupsWindow);
                }
            }
        }
    // }
    // Variants {
    //     model: Quickshell.screens

        Loader {
            id: barWindowLoader
            active: true

            // required property ShellScreen modelData

            sourceComponent: BarWindow {
                id: barWindow

                // screen: barWindowLoader.modelData

                Component.onCompleted: {
                    Windows.registerBarWindow(screen, barWindow);
                }
            }
        }
    // }
    // Variants {
    //     model: Quickshell.screens

        Loader {
            id: pillWindowLoader
            active: true

            // required property ShellScreen modelData

            sourceComponent: PillWindow {
                id: pillWindow

                // screen: pillWindowLoader.modelData

                Component.onCompleted: {
                    Windows.registerPillWindow(screen, pillWindow);
                }
            }
        }
    // }
    // Variants {
        // model: Quickshell.screens

        Loader {
            id: cornersLoader
            active: true

            // required property var modelData

            sourceComponent: CornersWindow {
                // screen: cornersLoader.modelData
            }
        }
    // }
}

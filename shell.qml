import Quickshell
import QtQuick

ShellRoot {
    Variants {
        model: Quickshell.screens

        Loader {
            id: barLoader
            active: true

            required property var modelData

            sourceComponent: Bar {
                screen: barLoader.modelData
            }
        }
    }
    Variants {
        model: Quickshell.screens

        Loader {
            id: pillLoader
            active: true

            required property var modelData

            sourceComponent: Pill {
                screen: pillLoader.modelData
            }
        }
    }
    Variants {
        model: Quickshell.screens

        Loader {
            id: cornersLoader
            active: true

            required property var modelData

            sourceComponent: Corners {
                screen: cornersLoader.modelData
            }
        }
    }
}

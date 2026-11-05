import Quickshell

import QtQuick

import qs.widgets
import qs.services
import qs.modules.applets

Revealer {
    id: root

    required property var parentWindow

    property bool expanded: selectedApplet !== "dashboard" || dashboard.expanded
    property string selectedApplet: stackLayout.children[selectedIndex].name
    property alias selectedIndex: stackLayout.selectedIndex
    property alias dashboard: dashboard
    property alias powermenu: powermenu
    property alias applauncher: applauncher

    function selectApplet(name) {
        var index = stackLayout.children.findIndex(x => x.name === name)
        if (index === selectedIndex)
            index = stackLayout.children.findIndex(x => x.name === "dashboard")
        if (index > -1)
            stackLayout.selectedIndex = index
    }

    slideDirection: "bottom"
    marginReversed: true
    opacity: childVisible ? 1 : 0
    Behavior on opacity {
        NumberAnimation {
            duration: 200
            easing.type: Easing.OutCubic
        }
    }

    Rectangle {
        id: pillContainer

        color: Config.colors.background

        topLeftRadius: stackLayout.children[stackLayout.selectedIndex].topLeftRadius
        topRightRadius: stackLayout.children[stackLayout.selectedIndex].topRightRadius
        bottomLeftRadius: stackLayout.children[stackLayout.selectedIndex].bottomLeftRadius
        bottomRightRadius: stackLayout.children[stackLayout.selectedIndex].bottomRightRadius

        implicitWidth: stackLayout.implicitWidth
        implicitHeight: stackLayout.implicitHeight

        Behavior on topLeftRadius {
            NumberAnimation {
                duration: 200
                easing.type: Easing.OutCubic
            }
        }
        Behavior on topRightRadius {
            NumberAnimation {
                duration: 200
                easing.type: Easing.OutCubic
            }
        }
        Behavior on bottomLeftRadius {
            NumberAnimation {
                duration: 200
                easing.type: Easing.OutCubic
            }
        }
        Behavior on bottomRightRadius {
            NumberAnimation {
                duration: 200
                easing.type: Easing.OutCubic
            }
        }

        Stack {
            id: stackLayout

            onSelectedItemChanged: (last, current) => {
                children[last].hide();
                children[current].show();
            }

            selectedIndex: 1
            // Component.onCompleted: {
            //     stackLayout.selectedIndex = 1
            // }

            Applauncher {
                id: applauncher

                onClose: {
                    root.parentWindow.unexpand();
                }
            }
            Dashboard {
                id: dashboard

                parentWindow: root.parentWindow
            }
            Powermenu {
                id: powermenu

                onClose: {
                    root.parentWindow.unexpand();
                }
            }
            WallpaperSelector {
                id: wallpaperSelector

                parentWindow: root.parentWindow

                onClose: {
                    parentWindow.unexpand();
                }
            }
            // EmojiPicker {
            //     id: emojiPicker

            //     parentWindow: root.parentWindow

            //     onClose: {
            //         parentWindow.unexpand();
            //     }
            // }
        }
    }
}

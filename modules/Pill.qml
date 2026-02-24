import QtQuick
import QtQuick.Layouts

import qs.widgets
import qs.services
import qs.modules.applets

Revealer {
    id: root

    required property var parentWindow

    property bool expanded: selectedIndex > 0 || dashboard.expanded
    property alias selectedIndex: stackLayout.selectedIndex
    property alias dashboard: dashboard
    property alias powermenu: powermenu
    property alias applauncher: applauncher

    slideDirection: "top"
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

            // Component.onCompleted: {
            //     stackLayout.selectedIndex = 1
            // }

            children: [
                Dashboard {
                    id: dashboard

                    parentWindow: root.parentWindow
                },
                Powermenu {
                    id: powermenu

                    onClose: {
                        parentWindow.unexpand();
                    }
                },
                Applauncher {
                    id: applauncher

                    onClose: {
                        parentWindow.unexpand();
                    }
                }
            ]
        }
    }
}

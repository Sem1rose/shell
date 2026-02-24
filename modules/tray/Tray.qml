import Quickshell
import Quickshell.Widgets
import Quickshell.Services.SystemTray

import QtQuick
import QtQuick.Layouts

import qs.widgets
import qs.services
import "../../helpers/color.js" as Color

Item {
    id: root

    required property var parentWindow
    property real iconSize: 18
    property real iconRadius: 6
    property real containerPadding: 2
    property real trayPadding: 4
    property bool trayPopupOpened: Windows.tryGetPopupsWindow(parentWindow.screen)?.trayMenuVisibility > 1 || false
    property bool trayPopupCanOpen: Windows.tryGetPopupsWindow(parentWindow.screen)?.trayMenuVisibility > -1 || false

    implicitWidth: mainContainer.implicitWidth

    Rectangle {
        id: mainContainer

        color: Config.colors.primary_container
        radius: root.iconRadius + root.containerPadding + root.trayPadding
        implicitHeight: rowLay.implicitHeight + root.containerPadding * 2
        implicitWidth: rowLay.implicitWidth + root.containerPadding

        anchors.verticalCenter: parent.verticalCenter

        RowLayout {
            id: rowLay

            spacing: 0
            anchors.right: parent.right
            layoutDirection: Qt.RightToLeft
            anchors.verticalCenter: parent.verticalCenter

            Icon {
                id: expandButton

                visible: implicitWidth > 0
                enabled: root.trayPopupCanOpen

                scale: 1.3
                icon: "\u0022"
                foregroundColor: !enabled? Color.modifyValue(Config.colors.surface_bright, 0.3) : root.trayPopupOpened? Config.colors.on_primary : Config.colors.primary
                backgroundColor: root.trayPopupOpened? Config.colors.primary : Color.changeOpacity(Config.colors.background, 0.8)
                rotation: root.trayPopupOpened ? 180 : 0
                radius: root.iconRadius + root.containerPadding
                implicitWidth: enabled ? root.iconSize + root.containerPadding * 2 : 0
                implicitHeight: root.iconSize + root.containerPadding * 2
                vAlignIcon: true

                Layout.rightMargin: enabled ? 2 * root.containerPadding : 0
                Layout.leftMargin: enabled ? root.containerPadding : 0

                Behavior on backgroundColor {
                    ColorAnimation {
                       	duration: 200
                       	easing.type: Easing.OutQuad
                    }
                }
                Behavior on foregroundColor {
                    ColorAnimation {
                       	duration: 200
                       	easing.type: Easing.OutQuad
                    }
                }
                Behavior on implicitWidth {
                    NumberAnimation {
                       	duration: 300
                       	easing.type: Easing.OutBack
                    }
                }
                Behavior on Layout.rightMargin {
                    NumberAnimation {
                       	duration: 300
                       	easing.type: Easing.OutCubic
                    }
                }
                Behavior on Layout.leftMargin {
                    NumberAnimation {
                       	duration: 300
                       	easing.type: Easing.OutCubic
                    }
                }
                Behavior on rotation {
                    NumberAnimation {
                       	duration: 300
                       	easing.type: Easing.OutBack
                    }
                }

                MouseArea {
                    anchors.fill: parent
                    cursorShape: Qt.PointingHandCursor

                    onClicked: {
                        Windows.tryGetPopupsWindow(root.parentWindow.screen)?.openTrayMenuAt(mainContainer);
                    }
                }
            }

            Rectangle {
                color: Config.colors.surface_container
                radius: root.iconRadius + root.trayPadding
                opacity: trayLay.children.length > 1 ? 1 : 0

                implicitHeight: root.iconSize + 2 * root.trayPadding
                implicitWidth: trayLay.children.length > 1 ? trayLay.implicitWidth + 2 * root.trayPadding : 0

                Layout.rightMargin: trayLay.children.length > 1 ? root.containerPadding : 0

                Behavior on opacity {
                    NumberAnimation {
                        duration: 200
                        easing.type: Easing.OutCubic
                    }
                }
                Behavior on implicitWidth {
                    NumberAnimation {
                        duration: 300
                        easing.type: Easing.OutBack
                    }
                }
                Behavior on Layout.rightMargin {
                    NumberAnimation {
                        duration: 300
                        easing.type: Easing.OutBack
                    }
                }

                RowLayout {
                    id: trayLay

                    anchors.right: parent.right
                    anchors.rightMargin: root.trayPadding
                    anchors.verticalCenter: parent.verticalCenter

                    Repeater {
                        id: itemsRepeater

                        model: ScriptModel {
                            values: SystemTray.items.values.filter(x => Config.pinnedTrayItems.includes(x.id))
                        }

                        TrayItem {
                            anchorContainer: mainContainer
                            parentWindow: root.parentWindow
                            iconSize: root.iconSize
                            pinned: true
                        }
                    }
                }
            }
        }
    }
}

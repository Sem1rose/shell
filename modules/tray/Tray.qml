import Quickshell
import Quickshell.Widgets
import Quickshell.Services.SystemTray

import QtQuick
import QtQuick.Layouts

import qs.widgets
import qs.services
import qs.helpers

Item {
    id: root

    required property var parentWindow
    property real iconSize: 18
    property real iconRadius: 6
    property real containerPadding: 2
    property real trayPadding: 4
    property bool trayPopupOpened: Windows.tryGetPopupsWindow(parentWindow.screen)?.trayMenuVisiblity > 1 || false
    property bool trayPopupCanOpen: Windows.tryGetPopupsWindow(parentWindow.screen)?.trayMenuVisiblity > -1 || false

    width: mainContainer.implicitWidth

    Rectangle {
        id: mainContainer

        color: Config.colors.primary_container
        radius: root.iconRadius + root.containerPadding + root.trayPadding
        implicitHeight: rowLay.implicitHeight + root.containerPadding * 2
        implicitWidth: rowLay.implicitWidth + root.containerPadding * 2

        anchors.verticalCenter: parent.verticalCenter

        RowLayout {
            id: rowLay

            spacing: 0
            anchors.right: parent.right
            anchors.rightMargin: root.containerPadding
            layoutDirection: Qt.RightToLeft
            anchors.verticalCenter: parent.verticalCenter

            Rectangle {
                id: expandButton

                enabled: root.trayPopupCanOpen
                color: root.trayPopupOpened? Config.colors.primary : Color.changeOpacity(Config.colors.background, 0.8)

                radius: root.iconRadius + root.containerPadding
                implicitHeight: root.iconSize + root.containerPadding * 2
                implicitWidth: implicitHeight

                Layout.rightMargin: root.containerPadding

                Behavior on color {
                    ColorAnimation {
                       	duration: 200
                       	easing.type: Easing.OutQuad
                    }
                }

                SvgIcon {
                    id: icon

                    scale: 1.3
                    strokeWidth: 0
                    fillColor: root.trayPopupOpened? Config.colors.on_primary : Config.colors.primary
                    iconName: "arrow-drop-down-rounded"

                    anchors.fill: parent
                    rotation: root.trayPopupOpened ? 180 : 0

                    Behavior on rotation {
                        NumberAnimation {
                           	duration: 300
                           	easing.type: Easing.OutBack
                        }
                    }
                    Behavior on fillColor {
                        ColorAnimation {
                           	duration: 200
                           	easing.type: Easing.OutQuad
                        }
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

                Layout.rightMargin: trayLay.children.length > 1 ? 2 * root.containerPadding : 0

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

                        model: {
                            return SystemTray.items.values.filter(x => Config.pinnedTrayItems.includes(x.id))
                        }

                        TrayItem {
                            anchorContainer: expandButton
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

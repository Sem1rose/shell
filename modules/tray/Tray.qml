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
    property real trayPadding: 4
    property bool trayPopupOpened: Windows.tryGetPopupsWindow(parentWindow.screen)?.trayMenuVisibility > 1 || false
    property bool trayPopupCanOpen: Windows.tryGetPopupsWindow(parentWindow.screen)?.trayMenuVisibility > -1 || false

    implicitWidth: mainContainer.implicitWidth

    Rectangle {
        id: mainContainer

        clip: true
        implicitWidth: rowLay.implicitWidth
        color: Config.colors.primary_container
        radius: root.iconRadius + root.trayPadding * 3 / 2
        implicitHeight: pinnedContainer.implicitHeight + root.trayPadding

        anchors.verticalCenter: parent.verticalCenter

        RowLayout {
            id: rowLay
            spacing: 0
            layoutDirection: Qt.RightToLeft
            height: parent.height

            Icon {
                id: expandButton

                visible: implicitWidth > 0
                enabled: root.trayPopupCanOpen

                scale: 1.25
                icon: "triangle-down"
                vAlignIcon: true
                radius: root.iconRadius + root.trayPadding / 2
                implicitHeight: root.iconSize + root.trayPadding
                implicitWidth: enabled ? root.iconSize + root.trayPadding : 0
                foregroundColor: !enabled? Color.modifyValue(Config.colors.surface_bright, 0.3) : root.trayPopupOpened? Config.colors.on_primary : Config.colors.primary
                backgroundColor: root.trayPopupOpened? Config.colors.primary : Color.changeOpacity(Config.colors.background, 0.8)
                rotation: _rotation

                Layout.rightMargin: root.trayPadding
                Layout.leftMargin: trayLay.children.length > 1 ? root.trayPadding / 2 : root.trayPadding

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
                property real _rotation: root.trayPopupOpened ? 180 : 0
                Behavior on _rotation {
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
                id: pinnedContainer
                visible: implicitWidth > 0

                color: Config.colors.surface_container
                radius: root.iconRadius + root.trayPadding
                opacity: trayLay.children.length > 1 ? 1 : 0

                implicitHeight: root.iconSize + 2 * root.trayPadding
                implicitWidth: trayLay.children.length > 1 ? trayLay.implicitWidth + 2 * root.trayPadding : 0

                Layout.rightMargin: root.trayPadding / 2
                Layout.leftMargin: root.trayPadding / 2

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
                            values: SystemTray.items.values.filter(x => Config.pinnedTrayItems.includes(x.title))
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

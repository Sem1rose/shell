import Quickshell
import Quickshell.Widgets
import Quickshell.Services.SystemTray

import QtQuick
import QtQuick.Layouts

import qs.services
import qs.widgets

PopupWindow {
    id: root

    required property var parentWindow
    readonly property real iconSize: 22
    readonly property real iconRadius: Math.min(iconSize / 2, 11)
    readonly property real containerPadding: 8
    readonly property real trayPadding: 6
    readonly property int maxRows: 3
    readonly property int maxColumns: 2
    readonly property alias canOpen: flexLay.hasChildren

    property real cornersRadius: 18
    property real containerRadius: iconRadius + containerPadding + trayPadding
    property real maxHeight: maxRows * iconSize + (maxRows - 1) * trayPadding + 2 * trayPadding + containerPadding + containerRadius;
    property real maxWidth: maxColumns * iconSize + (maxColumns - 1) * trayPadding + 2 * (trayPadding + containerPadding) + containerRadius;

    signal shown();
    signal showing();
    signal hiding();
    signal hidden();

    color: "transparent"
    visible: mainLay.opacity !== 0
    implicitWidth: 1.5 * maxWidth
    implicitHeight: 1.5 * maxHeight

    mask: Region {
        item: background

        Region {
            item: corner1
        }
        Region {
            item: corner2
        }
    }
    anchor.edges: Edges.Bottom | Edges.Right
    anchor.adjustment: PopupAdjustment.SlideY
    anchor.gravity: Edges.Bottom | Edges.Left
    anchor.window: parentWindow


    function open(item: var) {
        // const globalItemRect = item.mapToGlobal(0, 0)
        // anchor.rect.x = globalItemRect.x + 6
        // anchor.rect.y = globalItemRect.y + 10
        const itemRect = parentWindow.itemRect(item)
        anchor.rect.x = itemRect.x + 6
        anchor.rect.y = itemRect.y + 10
        anchor.rect.width = itemRect.width
        anchor.rect.height = itemRect.height

        hideAnimation.stop();
        showing();
        mainLay.opacity = 1;
        showAnimation.start();
    }
    function hide() {
        showAnimation.stop();
        hiding();
        hideAnimation.start();
    }
    function finalizeHide() {
        mainLay.opacity = 0;
    }

    Connections {
        target: flexLay

        function onHasChildrenChanged() {
            if (!flexLay.hasChildren)
                hide();
        }
    }

    ParallelAnimation {
        id: showAnimation

        NumberAnimation {
           	target: background
           	property: "_heightFactor"
            to: 1
           	duration: 500
            easing.type: Easing.OutElastic
            easing.period: 0.7
        }
        NumberAnimation {
           	target: background
           	property: "_widthFactor"
            to: 1
           	duration: 600
            easing.type: Easing.OutElastic
            easing.period: 0.8
            easing.amplitude: 1
        }

        onFinished: {
            root.shown();
        }
    }
    ParallelAnimation {
        id: hideAnimation

        NumberAnimation {
           	target: background
           	property: "_heightFactor"
            to: 0
           	duration: 300
           	easing.type: Easing.OutQuint
        }
        NumberAnimation {
           	target: background
           	property: "_widthFactor"
            to: 0
           	duration: 200
           	easing.type: Easing.OutQuint
        }

        onFinished: {
            root.finalizeHide();
            root.hidden();
        }
    }

    Item {
        id: mainLay

        anchors.right: parent.right
        anchors.top: parent.top

        implicitHeight: columnLay.implicitHeight
        implicitWidth: columnLay.implicitWidth

        clip: true

        opacity: 0

        ColumnLayout {
            id: columnLay
            spacing: 0

            RowLayout {
                id: rowLay
                spacing: 0

                Layout.alignment: Qt.AlignTop | Qt.AlignRight

                Item {
                    id: corner1

                    implicitHeight: root.cornersRadius
                    implicitWidth: root.cornersRadius

                    Layout.alignment: Qt.AlignTop | Qt.AlignRight

                    Corner {
                        size: Math.min(background.height - root.cornersRadius, root.cornersRadius)

                        anchors.right: parent.right
                        anchors.top: parent.top

                        // color: "red"
                        color: Config.colors.background
                        orientation: "top-right"
                    }
                }
                Rectangle {
                    id: background

                    property real _heightFactor: 0
                    property real _widthFactor: 0

                    clip: true
                    bottomLeftRadius: root.containerRadius
                    color: Config.colors.background
                    implicitWidth: _widthFactor * (mainContainer.implicitWidth + (root.containerPadding + root.trayPadding) * 2)
                    implicitHeight: _heightFactor * (mainContainer.implicitHeight + root.trayPadding * 2 + root.containerPadding)

                    Layout.alignment: Qt.AlignRight

                    Rectangle {
                        anchors.bottom: parent.bottom
                        anchors.bottomMargin: root.containerPadding
                        anchors.left: parent.left
                        anchors.leftMargin: root.containerPadding

                        implicitWidth: mainContainer.implicitWidth + 2 * root.trayPadding
                        implicitHeight: mainContainer.implicitHeight + 2 * root.trayPadding

                        radius: root.iconRadius + root.trayPadding

                        color: Config.colors.surface_container_highest

                        Item {
                            id: mainContainer

                            anchors.top: parent.top
                            anchors.topMargin: root.trayPadding
                            anchors.left: parent.left
                            anchors.leftMargin: root.trayPadding

                            implicitWidth: root.iconSize * flexLay.numColumns + (flexLay.numColumns - 1) * root.trayPadding
                            implicitHeight: root.iconSize * flexLay.numRows + (flexLay.numRows - 1) * root.trayPadding

                            Behavior on implicitHeight {
                                NumberAnimation {
                                   	duration: 200
                                   	easing.type: Easing.OutQuad
                                }
                            }
                            Behavior on implicitWidth {
                                NumberAnimation {
                                   	duration: 200
                                   	easing.type: Easing.OutQuad
                                }
                            }

                            FlexboxLayout {
                                id: flexLay

                                property int numRows: Math.ceil(children.length / root.maxColumns)
                                property int numColumns: numRows > 1? root.maxColumns : children.length
                                property bool hasChildren: itemsRepeater.model.values.length > 0

                                onChildrenChanged: {
                                    numRows = Math.ceil((children.length - 1) / root.maxColumns)
                                    numColumns = numRows > 1? root.maxColumns : (children.length - 1)
                                }

                                anchors.fill: parent
                                wrap: FlexboxLayout.Wrap
                                gap: root.trayPadding
                                direction: FlexboxLayout.RowReverse
                                justifyContent: FlexboxLayout.JustifyCenter

                                Repeater {
                                    id: itemsRepeater

                                    model: ScriptModel {
                                        values: SystemTray.items.values.filter(x => !Config.pinnedTrayItems.includes(x.id))
                                    }

                                    TrayItem {
                                        anchorContainer: background
                                        parentWindow: root
                                        iconSize: root.iconSize
                                        pinned: false

                                        onActivated: {
                                            Windows.tryGetPopupsWindow(root.screen).closePopups()
                                        }
                                    }
                                }

                                // Rectangle {
                                //     implicitHeight: root.iconSize
                                //     implicitWidth: root.iconSize
                                //     color: "red"
                                // }
                                // Rectangle {
                                //     implicitHeight: root.iconSize
                                //     implicitWidth: root.iconSize
                                //     color: "green"
                                // }
                                // Rectangle {
                                //     implicitHeight: root.iconSize
                                //     implicitWidth: root.iconSize
                                //     color: "blue"
                                // }
                                // Rectangle {
                                //     implicitHeight: root.iconSize
                                //     implicitWidth: root.iconSize
                                //     color: "orange"
                                // }
                            }
                        }
                    }
                }
            }
            Item {
                id: corner2

                implicitHeight: root.cornersRadius
                implicitWidth: root.cornersRadius
                Layout.alignment: Qt.AlignRight

                Corner {
                    size: Math.min(background.implicitWidth - root.cornersRadius, root.cornersRadius)

                    anchors.right: parent.right
                    anchors.top: parent.top

                    color: Config.colors.background
                    orientation: "top-right"
                }
            }
        }
    }
}

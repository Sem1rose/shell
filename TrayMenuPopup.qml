import Quickshell
import Quickshell.Widgets
import Quickshell.Services.SystemTray

import QtQuick
import QtQuick.Layouts

import qs.services
import qs.widgets

PopupWindow {
    id: root

    readonly property real iconSize: 22
    readonly property real iconRadius: 6
    readonly property real containerPadding: 6
    readonly property real trayPadding: 4
    readonly property int maxRows: 3
    readonly property int maxColumns: 2

    property real _radius: iconRadius + containerPadding + trayPadding
    property real maxHeight: maxRows * iconSize + (maxRows - 1) * trayPadding + 2 * trayPadding + containerPadding + _radius;
    property real maxWidth: maxColumns * iconSize + (maxColumns - 1) * trayPadding + 2 * (trayPadding + containerPadding) + _radius;

    signal shown();
    signal showing();
    signal hiding();
    signal hidden();

    color: "transparent"
    visible: mainLay.opacity !== 0
    mask: Region {
        item: rowLay.children[1]

        Region {
            item: rowLay.children[0]
        }
        Region {
            item: columnLay.children[1]
        }
    }
    anchor.edges: Edges.Bottom | Edges.Right
    anchor.adjustment: PopupAdjustment.SlideY
    anchor.gravity: Edges.Bottom | Edges.Left
    anchor.margins.right: -6
    anchor.margins.bottom: -10

    implicitWidth: 1.5 * maxWidth
    implicitHeight: 1.5 * maxHeight

    function open(item: var) {
        if (!flexLay.hasChildren)
            return;

        anchor.item = item
        // anchor.margins.right = root._radius + 24 / 2 + background.children[0].implicitWidth / 2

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

    ParallelAnimation {
        id: showAnimation

        ScriptAction {
            script: {
                background._heightFactor = 1;
            }
        }
        // NumberAnimation {
        //    	target: background
        //    	property: "_heightFactor"
        //     to: 1
        //    	duration: 500
        //     easing.type: Easing.OutElastic
        //     easing.period: 0.7
        // }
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

        ScriptAction {
            script: {
                background._heightFactor = 0;
            }
        }
        // NumberAnimation {
        //    	target: background
        //    	property: "_heightFactor"
        //     to: 0
        //    	duration: 300
        //    	easing.type: Easing.OutQuint
        // }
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

        implicitHeight: children[0].implicitHeight
        implicitWidth: children[0].implicitWidth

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
                    implicitHeight: root._radius
                    implicitWidth: root._radius

                    Layout.alignment: Qt.AlignTop | Qt.AlignRight

                    Corner {
                        size: Math.min(background.height - root._radius, root._radius)

                        anchors.right: parent.right
                        anchors.top: parent.top

                        // color: "red"
                        color: Config.colors.background
                        orientation: "top-right"
                    }
                }
                // Item {
                Rectangle {
                    id: background

                    property real _heightFactor: 0
                    property real _widthFactor: 0

                    clip: true
                    Layout.alignment: Qt.AlignRight

                    implicitHeight: _heightFactor * (mainContainer.implicitHeight + root.trayPadding * 2 + root.containerPadding)
                    implicitWidth: _widthFactor * (mainContainer.implicitWidth + (root.containerPadding + root.trayPadding) * 2)

                    // on_HeightFactorChanged: {
                    //     console.error(_heightFactor, implicitHeight)
                    //     implicitHeight = _heightFactor * (mainContainer.implicitHeight + root.trayPadding * 2 + root.containerPadding);
                    //     console.warn(implicitHeight)
                    // }
                    // on_WidthFactorChanged: {
                    //     implicitWidth = _widthFactor * (mainContainer.implicitWidth + (root.containerPadding + root.trayPadding) * 2);
                    // }

                    Behavior on _heightFactor {
                        NumberAnimation {
                           	duration: 200
                           	easing.type: Easing.OutQuad
                        }
                    }
                    // Behavior on implicitHeight {
                    //     NumberAnimation {
                    //        	duration: 200
                    //        	easing.type: Easing.OutQuad
                    //     }
                    // }
                    // Behavior on implicitWidth {
                    //     NumberAnimation {
                    //        	duration: 200
                    //        	easing.type: Easing.OutQuad
                    //     }
                    // }

                    // anchors.bottom: parent.bottom
                    // anchors.horizontalCenter: parent.horizontalCenter
                    // anchors.right: parent.right
                    // anchors.top: parent.top

                    color: Config.colors.background
                    // implicitWidth: mainContainer.implicitWidth + (root.containerPadding + root.trayPadding) * 2
                    // implicitWidth: Math.max(background.width, root._radius)
                    // implicitHeight: Math.max(background.height, root._radius)

                    bottomLeftRadius: root._radius
                    // bottomRightRadius: root._radius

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
                                property bool hasChildren: children.length > 0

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

                                    model: {
                                        return SystemTray.items.values.filter(x => !Config.pinnedTrayItems.includes(x.title))
                                    }

                                    TrayItem {
                                        parentWindow: root
                                        iconSize: root.iconSize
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
                    // }
                }
            }
            Item {
                implicitHeight: root._radius
                implicitWidth: root._radius
                Layout.alignment: Qt.AlignRight

                Corner {
                    size: Math.min(background.implicitWidth - root._radius, root._radius)

                    anchors.right: parent.right
                    anchors.top: parent.top

                    color: Config.colors.background
                    orientation: "top-right"
                }
            }
        }
    }
}

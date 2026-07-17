import Quickshell
import Quickshell.Widgets

import QtQuick
import QtQuick.Layouts

import qs.widgets
import qs.services
import "../helpers/color.js" as Color

PopupWindow {
    id: root

    required property var menu
    required property var callback
    required property var anchorItem
    required property var parentWindow

    property bool openOnSelected: true
    property int _selectedIndex: 0
    property real popupPadding: 8
    property real popupItemSpacing: 5
    property real _popupItemWidth
    property real _popupItemHeight
    property color background: Config.colors.background
    property int _hoveredIndex: _selectedIndex

    signal triggered();
    signal shown();
    signal showing();
    signal hiding();
    signal hidden();

    color: "transparent"
    visible: mainLay.opacity > 0
    implicitWidth: mainLay.implicitWidth
    implicitHeight: mainLay.implicitHeight

    mask: Region {
        item: mainLay
    }
    anchor.edges: Edges.Top | Edges.Left
    anchor.gravity: Edges.Bottom | Edges.Right
    anchor.window: parentWindow
    // anchor.adjustment: PopupAdjustment.SlideY

    Component.onCompleted: {
        const itemRect = parentWindow.itemRect(anchorItem)
        const globalItemRect = anchorItem.mapToGlobal(0, 0)

        anchor.rect.x = globalItemRect.x - popupPadding
        anchor.rect.y = globalItemRect.y - popupPadding
        anchor.rect.width = itemRect.width
        anchor.rect.height = itemRect.height

        // anchor.margins.left = -10
        _popupItemHeight = itemRect.height
        _popupItemWidth = itemRect.width

        if (openOnSelected)
            anchor.margins.top = -_selectedIndex * (_popupItemHeight + popupItemSpacing)

        show();
    }

    function show() {
        hideAnimation.stop();
        showing();
        showAnimation.start();
    }
    function hide() {
        showAnimation.stop();
        hiding();
        mask.item = null;
        hideAnimation.start();
    }
    function finalizeHide() {
    }

    NumberAnimation {
        id: showAnimation

       	target: mainLay
       	property: "opacity"
        to: 1
        duration: 200
        easing.type: Easing.OutCubic

        onFinished: {
            root.shown();
        }
    }
    NumberAnimation {
        id: hideAnimation

       	target: mainLay
       	property: "opacity"
        to: 0
        duration: 200
        easing.type: Easing.OutQuint

        onFinished: {
            root.finalizeHide();
            root.hidden();
        }
    }

    Rectangle {
        id: mainLay

        opacity: 0
        color: root.background
        implicitWidth: colLay.implicitWidth + 2 * popupPadding
        implicitHeight: colLay.implicitHeight + 2 * popupPadding
        radius: root._popupItemHeight / 2 + root.popupPadding

        anchors.top: parent.top
        anchors.left: parent.left

        ColumnLayout {
            id: colLay

            spacing: root.popupItemSpacing

            anchors.top: parent.top
            anchors.left: parent.left
            anchors.topMargin: root.popupPadding
            anchors.leftMargin: root.popupPadding

            Repeater {
                model: root.menu

                delegate: Rectangle {
                    id: del

                    required property int index
                    required property var modelData
                    property bool hovered: root._hoveredIndex === index
                    property bool selected: root._selectedIndex === index

                    color: hovered? Config.colors.primary : selected? Config.colors.inverse_primary : Config.colors.surface_container
                    radius: implicitHeight / 2
                    implicitHeight: root._popupItemHeight
                    implicitWidth: root._popupItemWidth

                    Behavior on color {
                        ColorAnimation {
                           	duration: 300
                            easing.type: Easing.OutExpo
                        }
                    }

                    IconImage {
                        id: icon
                        visible: "icon" in del.modelData && del.modelData.icon !== ""

                        source: Quickshell.iconPath(del.modelData.icon, "error")
                        implicitSize: visible ? 30 : 0

                        anchors.left: parent.left
                        anchors.leftMargin: del.radius - implicitSize / 2
                        anchors.verticalCenter: parent.verticalCenter
                    }

                    Text {
                        id: text

                        text: del.modelData.text
                        color: del.hovered ? Config.colors.on_primary : del.selected ? Config.colors.primary : Color.modifyValue(Config.colors.surface_container_highest, 0.5)

                        font.weight: selected? 900 : 600
                        font.pixelSize: 13
                        font.family: "Lexend"
                        elide: Text.ElideRight

                        anchors.verticalCenter: parent.verticalCenter
                        anchors.left: icon.right
                        anchors.leftMargin: icon.visible ? 4 : 0
                        anchors.right: parent.right
                        anchors.rightMargin: icon.visible ? del.radius / 2 : del.radius

                        Behavior on color {
                            ColorAnimation {
                               	duration: 200
                                easing.type: Easing.OutCubic
                            }
                        }
                    }

                    MouseArea {
                        anchors.fill: parent

                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor

                        onContainsMouseChanged: {
                            if (containsMouse)
                                root._hoveredIndex = del.index;
                        }
                        onClicked: mouse => {
                            root.callback(root._hoveredIndex);
                            root.triggered();
                        }
                    }
                }
            }
        }
    }
}

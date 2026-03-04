import Quickshell
import Quickshell.Widgets

import QtQuick
import QtQuick.Layouts

import qs.widgets
import qs.services

Rectangle {
    id: root

    required property var parentWindow

    property real margins: 0
    property color background
    property color backgroundHovered
    property color foreground
    property color foregroundHovered
    property color separatorColor
    property real separatorHeightRatio: 0.6

    property list<var> model: []
    property int selectedIndex: 0

    signal selected(int index);

    function _select(index) {
        selectedIndex = index;

        text.text = model[selectedIndex].text
        if (model[selectedIndex].icon) {
            icon.visible = true
            icon.source = Quickshell.iconPath(model[selectedIndex].icon, "error")
        } else
            icon.visible = false

        selected(selectedIndex);
    }

    color: mouseArea.containsMouse? backgroundHovered : background
    Behavior on color {
        ColorAnimation {
            duration: 100
            easing.type: Easing.OutCubic
        }
    }

    Component.onCompleted: {
        if (model.length === 0) return;
        if (selectedIndex >= model.length) selectedIndex = model.length - 1;

        text.text = model[selectedIndex].text
        if (model[selectedIndex].icon) {
            icon.visible = true
            icon.source = Quickshell.iconPath(model[selectedIndex].icon, "error")
        } else
            icon.visible = false
    }
    onModelChanged: {
        if (selectedIndex >= model.length) selectedIndex = model.length - 1;

        text.text = model[selectedIndex].text
        if (model[selectedIndex].icon) {
            icon.visible = true
            icon.source = Quickshell.iconPath(model[selectedIndex].icon, "error")
        } else
            icon.visible = false
    }
    onSelectedIndexChanged: {
        if (selectedIndex >= model.length) selectedIndex = model.length - 1;

        text.text = model[selectedIndex].text
        if (model[selectedIndex].icon) {
            icon.visible = true
            icon.source = Quickshell.iconPath(model[selectedIndex].icon, "error")
        } else
            icon.visible = false
    }

    MouseArea {
        id: mouseArea

        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor

        onClicked: {
            Windows.tryGetPopupsWindow(root.parentWindow.screen).openDropdownPopupAt(root, root.model, root.selectedIndex, root._select)
        }
    }

    Icon {
        id: dropdownIcon

        width: 20
        height: 20
        scale: 1.5
        icon: "triangle-down"
        foregroundColor: mouseArea.containsMouse? root.foregroundHovered : root.foreground

        anchors.right: parent.right
        anchors.margins: root.margins - width / 2
        anchors.verticalCenter: parent.verticalCenter

        Behavior on foregroundColor {
            ColorAnimation {
                duration: 100
                easing.type: Easing.OutCubic
            }
        }
    }

    Rectangle {
        width: 1
        height: parent.height * root.separatorHeightRatio
        color: mouseArea.containsMouse ? root.backgroundHovered : root.separatorColor

        anchors.margins: 4
        anchors.right: dropdownIcon.left
        anchors.verticalCenter: parent.verticalCenter

        Behavior on color {
            ColorAnimation {
                duration: 100
                easing.type: Easing.OutCubic
            }
        }
    }

    RowLayout {
        anchors.left: parent.left
        anchors.right: dropdownIcon.left
        anchors.rightMargin: 5
        anchors.verticalCenter: parent.verticalCenter

        IconImage {
            id: icon
            visible: false

            implicitSize: 30

            Layout.leftMargin: root.radius - implicitSize / 2
        }

        Text {
            id: text

            font.weight: 600
            font.pixelSize: 13
            font.family: "Lexend"
            elide: Text.ElideRight
            color: mouseArea.containsMouse? root.foregroundHovered : root.foreground

            Layout.fillWidth: true
            Layout.leftMargin: icon.visible? 4 : root.margins

            Behavior on color {
                ColorAnimation {
                    duration: 100
                    easing.type: Easing.OutCubic
                }
            }
        }
    }
}

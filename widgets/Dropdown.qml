import Quickshell
import Quickshell.Widgets

import QtQuick
import QtQuick.Layouts

import qs.widgets
import qs.services

Rectangle {
    id: root

    required property var parentWindow
    property bool active: _popup !== null

    property real margins: 0
    property color background
    property color backgroundHovered
    property color foreground
    property color foregroundHovered
    property color separatorColor
    property color popupBackground
    property real separatorHeightRatio: 0.6
    property bool popupOpenOnSelected: true

    property list<var> model: [{"id": "", "icon": "", "text": ""}]
    property int selectedIndex: 0
    property var _popup: null

    signal selected(var id);

    function selectedItem() {
        return model[selectedIndex]
    }
    function closePopup() {
        if (_popup)
            _popup.hide()
    }

    function _select(index) {
        selectedIndex = index;

        text.text = model[selectedIndex].text
        if (model[selectedIndex].icon) {
            icon.visible = true
            icon.source = Quickshell.iconPath(model[selectedIndex].icon, "error")
        } else
            icon.visible = false

        selected(model[selectedIndex].id ?? selectedIndex);
    }
    function _update() {
        if (model.length === 0) return;
        if (selectedIndex >= model.length) selectedIndex = model.length - 1;

        text.text = model[selectedIndex].text
        if (model[selectedIndex].icon) {
            icon.visible = true
            icon.source = Quickshell.iconPath(model[selectedIndex].icon, "error")
        } else
            icon.visible = false
    }

    color: mouseArea.containsMouse? backgroundHovered : background
    Behavior on color {
        ColorAnimation {
            duration: 100
            easing.type: Easing.OutCubic
        }
    }

    Component.onDestruction: {

    }
    Component.onCompleted: {
        _update();
    }
    onModelChanged: {
        _update();
    }
    onSelectedIndexChanged: {
        _update();
    }

    MouseArea {
        id: mouseArea

        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor

        onClicked: {
            if (root.model.length === 0) return;

            root._popup = Windows.tryGetPopupsWindow(root.parentWindow.screen).openDropdownPopupAt(root, root.model, root.selectedIndex, root._select, root.popupOpenOnSelected, root.popupBackground)
            root._popup.hiding.connect(() => {
                root._popup = null;
            })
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
        id: separator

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

    IconImage {
        id: icon
        visible: false

        implicitSize: visible? 30 : 0

        anchors.left: parent.left
        anchors.leftMargin: root.radius - implicitSize / 2
        anchors.verticalCenter: parent.verticalCenter
    }

    Text {
        id: text

        font.weight: 900
        font.pixelSize: 13
        font.family: "Lexend"
        elide: Text.ElideRight
        color: mouseArea.containsMouse? root.foregroundHovered : root.foreground

        anchors.verticalCenter: parent.verticalCenter
        anchors.right: separator.right
        anchors.rightMargin: 3
        anchors.left: icon.right
        anchors.leftMargin: icon.visible ? 4 : 0

        Behavior on color {
            ColorAnimation {
               	duration: 200
                easing.type: Easing.OutCubic
            }
        }
    }
}

import Quickshell
import Quickshell.Widgets
import QtQuick
import QtQuick.Layouts

Item {
    id: root

    property int selectedIndex: 0
    property real _index: selectedIndex
    property alias children: mainContainer.children
    property alias spacing: mainContainer.spacing

    clip: true

    Behavior on _index {
        SpringAnimation {
            spring: 10
            damping: 0.5
            mass: 2
        }
    }
    Behavior on implicitHeight {
        SpringAnimation {
            spring: 6
            damping: 0.3
            mass: 1
        }
    }
    Behavior on implicitWidth {
        SpringAnimation {
            spring: 6
            damping: 0.3
            mass: 1
        }
    }

    on_IndexChanged: {
        updateLayout();
        updateDimensions();
    }
    onChildrenChanged: {
        for (const child of children) {
            child.implicitHeightChanged.disconnect(root.updateLayout)
            child.implicitWidthChanged.disconnect(root.updateDimensions)
            child.implicitHeightChanged.connect(root.updateLayout)
            child.implicitWidthChanged.connect(root.updateDimensions)
            child.Layout.alignment = Qt.AlignHCenter
        }
    }
    Component.onCompleted: {
        for (const child of children) {
            child.implicitHeightChanged.connect(root.updateLayout)
            child.implicitWidthChanged.connect(root.updateDimensions)
            child.Layout.alignment = Qt.AlignHCenter
        }
        updateLayout();
        updateDimensions();
    }

    function updateLayout() {
        const index = Math.min(children.length - 1, selectedIndex)
        const fraction = _index - index;
        var y = 0;
        if (selectedIndex < 0) {
            y += fraction * children[index].implicitHeight;
        } else {
            for (var i = 0; i < index; i++) {
                y -= children[i].implicitHeight
                y -= spacing
            }
            y -= fraction * children[index].implicitHeight;
        }

        mainContainer.y = y;
    }
    function updateDimensions() {
        if (children.length === 0) {
            implicitHeight = 0
            implicitWidth = 0

            return;
        }

        const index = Math.min(children.length - 1, Math.trunc(selectedIndex))
        implicitHeight = children[index].implicitHeight
        implicitWidth = children[index].implicitWidth
    }

    ColumnLayout {
        id: mainContainer

        spacing: 10
        anchors.horizontalCenter: parent.horizontalCenter
    }
}

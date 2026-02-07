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
    property bool enableAnimations: false

    signal selectedItemChanged(int from, int to);

    clip: true

    property int _lastIndex: 0
    property int _numFrames
    FrameAnimation {
        id: finishedChecker
        running: false

        onTriggered: {
            if (root._index === root.selectedIndex) root._numFrames++;
            if (root._numFrames >= 3) {
                finishedChecker.running = false
                root.enableAnimations = false
            }
        }
    }

    Behavior on _index {
        // SpringAnimation {
        //     spring: 10
        //     damping: 0.5
        //     mass: 2
        // }
        NumberAnimation {
           	duration: 400
           	easing.type: Easing.OutCubic
        }
    }
    Behavior on implicitHeight {
        enabled: root.enableAnimations
        SpringAnimation {
            spring: 7
            damping: 0.4
            mass: 1
        }
        // NumberAnimation {
        //     id: x
        //     onFinished: {
        //         console.log("ass")
        //     }
        //    	duration: 250
        //    	easing.type: Easing.OutQuint
        // }
    }
    Behavior on implicitWidth {
        enabled: root.enableAnimations

        SpringAnimation {
            spring: 7
            damping: 0.4
            mass: 1
        }
    }

    onSelectedIndexChanged: {
        _index = selectedIndex
        enableAnimations = true

        selectedItemChanged(_lastIndex, selectedIndex);
        _lastIndex = selectedIndex
    }
    on_IndexChanged: {
        root._numFrames = 0
        finishedChecker.running = true;

        updateLayout();
        updateDimensions();
    }
    onChildrenChanged: {
        for (const child of children) {
            child.implicitHeightChanged.disconnect(root.updateLayout)
            child.heightChanged.disconnect(root.updateDimensions)
            child.widthChanged.disconnect(root.updateDimensions)
            child.implicitWidthChanged.disconnect(root.updateDimensions)

            child.implicitHeightChanged.connect(root.updateLayout)
            child.heightChanged.connect(root.updateDimensions)
            child.widthChanged.connect(root.updateDimensions)
            child.implicitWidthChanged.connect(root.updateDimensions)

            child.Layout.alignment = Qt.AlignHCenter
        }
    }
    Component.onCompleted: {
        for (const child of children) {
            child.implicitHeightChanged.connect(root.updateLayout)
            child.implicitWidthChanged.connect(root.updateDimensions)
            child.heightChanged.connect(root.updateLayout)
            child.widthChanged.connect(root.updateDimensions)

            child.Layout.alignment = Qt.AlignHCenter
        }
        updateLayout();
        updateDimensions();
    }

    function updateLayout() {
        if (children.length === 0) return;

        const index = Math.min(children.length - 1, selectedIndex)
        // const fraction = _index - index;
        const fraction = _index - Math.trunc(_index);
        var y = 0;
        if (selectedIndex < 0) {
            children[index].visible = true;

            y += fraction * children[index].implicitHeight;
        } else {
            for (var i = 0; i < children.length; i++) {
                children[i].visible = i < _index + 1;
            }

            var i;
            for (i = 0; i < Math.trunc(_index); i++) {
            // for (var i = 0; i < index; i++) {
                // y -= children[i].implicitHeight
                // y -= spacing

                children[i].visible = false;
            }
            children[index].visible = true;

            // y -= fraction * children[index].implicitHeight;
            y -= fraction * (children[i].implicitHeight + spacing);
        }

        mainContainer.y = y;
    }
    function updateDimensions() {
        if (children.length === 0) {
            implicitHeight = 0
            implicitWidth = 0

            return;
        }

        const index = Math.min(children.length - 1, selectedIndex)
        implicitHeight = children[index].implicitHeight
        implicitWidth = children[index].implicitWidth
    }

    ColumnLayout {
        id: mainContainer

        spacing: 10
        anchors.horizontalCenter: parent.horizontalCenter
    }
}

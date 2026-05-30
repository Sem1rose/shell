import QtQuick
import QtQuick.Layouts

import qs.services

Item {
    id: root

    property int selectedIndex: 0
    default property alias children: mainContainer.children
    property alias spacing: mainContainer.spacing
    property bool enableAnimations: false

    signal selectedItemChanged(int from, int to);

    clip: true

    // property int _numFrames
    // FrameAnimation {
    //     id: finishedChecker
    //     running: false

    //     onTriggered: {
    //         if (root._index === root.selectedIndex) root._numFrames++;

    //         if (root._numFrames > 2) {
    //             finishedChecker.running = false
    //             root.enableAnimations = false
    //         }
    //     }
    // }
    // implicitWidth: 0

    property real _widthLerp: 0
    property real _newWidth: 0
    property real _previousWidth: 0
    implicitWidth: _previousWidth + _widthLerp * (_newWidth - _previousWidth)
    Behavior on _widthLerp {
        enabled: root.enableAnimations

        // SpringAnimation {
        //     spring: 7
        //     damping: 0.4
        //     mass: 1
        // }
        // NumberAnimation {
        //    	duration: 500
        //     easing.type: Easing.OutElastic
        //     easing.period: 0.8
        //     easing.amplitude: 0.7
        // }
        NumberAnimation {
           	duration: 250
           	easing.type: Easing.OutQuint
        }
    }

    property real _heightLerp: 0
    property real _newHeight: 0
    property real _previousHeight: 0
    implicitHeight: _previousHeight + _heightLerp * (_newHeight - _previousHeight)
    Behavior on _heightLerp {
        enabled: root.enableAnimations
        NumberAnimation {
           	duration: 250
           	easing.type: Easing.OutQuint
        }
    }

    property int _previousIndex: 0
    property real _index: selectedIndex
    Behavior on _index {
        NumberAnimation {
           	duration: 300
           	easing.type: Easing.OutQuint
        }
    }
    // Behavior on implicitHeight {
    //     enabled: root.enableAnimations

    //     // SpringAnimation {
    //     //     spring: 7
    //     //     damping: 0.4
    //     //     mass: 1
    //     // }
    //     NumberAnimation {
    //        	duration: 500
    //         easing.type: Easing.OutElastic
    //         easing.period: 0.8
    //         easing.amplitude: 0.7
    //     }
    // NumberAnimation {
    //     id: implicitWidthAnimation

    //     target: root
    //     property: "implicitWidth"

    //    	duration: 500
    //     easing.type: Easing.OutElastic
    //     easing.period: 0.8
    //     easing.amplitude: 0.7
    // }
    // }
    // Behavior on implicitWidth {
    //     // enabled: root.enableAnimations

    //     // SpringAnimation {
    //     //     spring: 7
    //     //     damping: 0.4
    //     //     mass: 1
    //     // }
    //     NumberAnimation {
    //        	duration: 500

    //         // easing.type: Easing.OutElastic
    //         // easing.period: 0.8
    //         // easing.amplitude: 0.7
    //     }
    // }

    onSelectedIndexChanged: {
        _previousWidth = implicitWidth
        _previousHeight = implicitHeight
        root.enableAnimations = false
        _widthLerp = 0
        _heightLerp = 0
        root.enableAnimations = true
        _widthLerp = 1
        _heightLerp = 1

        _index = selectedIndex
        selectedItemChanged(_previousIndex, selectedIndex);
        _previousIndex = selectedIndex
    }
    on_IndexChanged: {
        // root._numFrames = 0
        // finishedChecker.running = true;

        // console.log(_widthLerp)
        updateLayout();
        updateDimensions();
    }
    on_WidthLerpChanged: {
        // root._numFrames = 0
        // finishedChecker.running = true;

        // updateLayout();
        // console.log(_widthLerp)
        updateDimensions();
    }
    on_HeightLerpChanged: {
        // root._numFrames = 0
        // finishedChecker.running = true;

        // updateLayout();
        // console.log(_heightLerp)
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
            child.heightChanged.connect(root.updateDimensions)
            child.widthChanged.connect(root.updateDimensions)
            child.implicitWidthChanged.connect(root.updateDimensions)

            child.Layout.alignment = Qt.AlignHCenter
        }

        _widthLerp = 1
        _heightLerp = 1

        updateLayout();
        updateDimensions();
    }

    function updateLayout() {
        if (children.length === 0) return;

        const index = Math.min(children.length - 1, selectedIndex)
        const fraction = _index - Math.trunc(_index);
        var _y = 0;
        if (selectedIndex < 0) {
            children[index].visible = true;

            _y += fraction * children[index].implicitHeight;
        } else {
            for (var i = 0; i < children.length; i++)
                children[i].visible = i < _index + 1;

            var i = 0;
            for (; i < Math.trunc(_index); i++)
                children[i].visible = false;
            children[index].visible = true;

            _y -= fraction * (children[i].implicitHeight + spacing);
        }

        mainContainer.y = _y;
    }
    function updateDimensions() {
        if (children.length === 0) {
            _newHeight = 0
            _previousHeight = 0
            _newWidth = 0
            _previousWidth = 0

            return;
        }

        const index = Math.min(children.length - 1, selectedIndex)
        _newHeight = children[index].implicitHeight
        _newWidth = children[index].implicitWidth

        // if (_previousWidth !== children[index].implicitWidth && children[index].implicitWidth !== 0) {
        //     if (_previousWidth === -1)
        //         implicitWidth = children[index].implicitWidth

        //     _previousWidth = children[index].implicitWidth
        // }

        // console.log(_previousWidth)
        // implicitWidthAnimation.stop()
        // implicitWidthAnimation.to = Qt.binding(() => {return children[index].implicitWidth})
        // implicitWidthAnimation.start()
        // implicitWidth = children[index].implicitWidth

        // if (index === 3)
        //     console.log(children[index].name, children[index].implicitWidth)

        // if (index === 3)
        //     console.log(implicitWidth, implicitHeight)

        // console.log(implicitHeight, implicitWidth)
    }

    ColumnLayout {
        id: mainContainer

        spacing: 10
        anchors.horizontalCenter: parent.horizontalCenter
    }
}

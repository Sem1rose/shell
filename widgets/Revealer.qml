import QtQuick

Item {
    id: root

    required property Item child
    property bool childVisible: false
    property real topMargin: 1
    property var revealAnimation: NumberAnimation {
        duration: 300
        easing.type: Easing.OutQuint
    }
    property var hideAnimation: NumberAnimation {
        duration: 300
        easing.type: Easing.OutQuint
    }

    visible: implicitHeight > 0
    clip: true

    implicitHeight: 0
    Component.onCompleted: {
        revealAnimation.target = root
        hideAnimation.target = root
        revealAnimation.property = "implicitHeight"
        hideAnimation.property = "implicitHeight"
        revealAnimation.to = Qt.binding(() => {return root.child.implicitHeight + root.topMargin;})
        hideAnimation.to = 0
    }

    property bool _previousChildVisible: false
    onChildVisibleChanged: {
        if (_previousChildVisible === childVisible) return

        if (childVisible) {
            hideAnimation.stop();
            revealAnimation.start();
        } else {
            revealAnimation.stop();
            hideAnimation.start();
        }

        _previousChildVisible = childVisible
    }

    children: child
}

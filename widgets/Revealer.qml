import QtQuick

Item {
    id: root

    default property Item child
    property var slideDirection: "bottom"
    property bool childVisible: false
    property real margin: 0
    property bool marginReversed: false
    property var revealAnimation: NumberAnimation {
        duration: 300
        easing.type: Easing.OutQuint
    }
    property var hideAnimation: NumberAnimation {
        duration: 300
        easing.type: Easing.OutQuint
    }

    clip: true
    visible: implicitHeight > 0

    property real _revealPerc
    implicitHeight: slideDirection === "top" || slideDirection === "bottom" ? _revealPerc * (child.implicitHeight + margin) : child.implicitHeight
    implicitWidth: slideDirection === "right" || slideDirection === "left" ? _revealPerc * (child.implicitWidth + margin) : child.implicitWidth

    Component.onCompleted: {
        _revealPerc = childVisible ? 1 : 0;
        revealAnimation.target = root;
        hideAnimation.target = root;
        revealAnimation.property = "_revealPerc";
        hideAnimation.property = "_revealPerc";
        revealAnimation.to = 1;
        hideAnimation.to = 0;

        switch (slideDirection) {
        case "bottom":
            child.anchors.bottom = Qt.binding(() => root.bottom);
            if (!root.marginReversed)
                child.anchors.bottomMargin = Qt.binding(() => root.margin);
            break;
        case "top":
            child.anchors.top = Qt.binding(() => root.top);
            if (!root.marginReversed)
                child.anchors.topMargin = Qt.binding(() => root.margin);
            break;
        case "left":
            child.anchors.left = Qt.binding(() => root.left);
            if (!root.marginReversed)
                child.anchors.leftMargin = Qt.binding(() => root.margin);
            break;
        case "right":
            child.anchors.right = Qt.binding(() => root.right);
            if (!root.marginReversed)
                child.anchors.rightMargin = Qt.binding(() => root.margin);
            break;
        }
    }

    property bool _previousChildVisible: false
    onChildVisibleChanged: {
        if (_previousChildVisible === childVisible)
            return;
        if (childVisible) {
            hideAnimation.stop();
            revealAnimation.start();
        } else {
            revealAnimation.stop();
            hideAnimation.start();
        }

        _previousChildVisible = childVisible;
    }

    children: child
}

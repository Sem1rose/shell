import Quickshell.Io
import Quickshell.Widgets

import QtQuick

ClippingRectangle {
    id: root

    property string source
    property bool cache: true
    property bool vertical: false
    property bool asynchronous: true
    property alias status: image.status
    property bool stretch: false
    property var alignment
    property bool retainWhileLoading: true
    property bool watchSourceChange: false
    property alias rotation: image.rotation
    property bool alignmentAnimations: true
    property real sourceWidth
    property real sourceHeight
    clip: false

    signal imageLoaded

    color: "transparent"

    property real _x: 0.5
    property real _y: 0.5
    Behavior on _x {
        enabled: root.alignmentAnimations

        NumberAnimation {
            duration: 200
            easing.type: Easing.OutQuint
        }
    }
    Behavior on _y {
        enabled: root.alignmentAnimations

        NumberAnimation {
            duration: 200
            easing.type: Easing.OutQuint
        }
    }

    Component.onCompleted: {
        alignmentChanged();
    }
    onAlignmentChanged: {
        if ((alignment & Qt.AlignLeft) === Qt.AlignLeft) {
            _x = 0
        } else if ((alignment & Qt.AlignRight) === Qt.AlignRight) {
            _x = 1
        } else {
            _x = 0.5
        }
        if ((alignment & Qt.AlignTop) === Qt.AlignTop) {
            _y = 0
        } else if ((alignment & Qt.AlignBottom) === Qt.AlignBottom) {
            _y = 1
        } else {
            _y = 0.5
        }
    }

    Image {
        id: image

        x: root._x * (root.width - width)
        y: root._y * (root.height - height)
        width: root.stretch? root.width : root.vertical ? root.width : Math.max(image.implicitWidth, root.width)
        height: root.stretch? root.height : root.vertical ? Math.max(image.implicitHeight, root.height) : root.height

        cache: root.cache
        source: root.source
        asynchronous: root.asynchronous
        fillMode: root.stretch ? Image.Stretch : Image.PreserveAspectCrop
        retainWhileLoading: root.retainWhileLoading

        sourceSize: Qt.size(root.sourceWidth, root.sourceHeight)

        onStatusChanged: {
            if (status !== Image.Loading && status !== Image.Null)
                root.imageLoaded()
        }
    }

    FileView {
        id: sourceWatcher

        preload: false
        path: root.source
        watchChanges: root.watchSourceChange

        onFileChanged: {
            image.source = "";
            image.source = root.source;
        }
    }
}

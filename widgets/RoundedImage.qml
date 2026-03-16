import Quickshell.Io
import Quickshell.Widgets

import QtQuick

ClippingRectangle {
    id: root

    property string source
    property bool cache: true
    property bool asynchronous: true
    property bool retainWhileLoading: true
    property alias status: image.status
    property bool watchSourceChange: false
    property alias rotation: image.rotation
    property bool alignmentAnimations: true
    property bool vertical: false
    property var alignment: Qt.AlignRight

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
        width: root.vertical ? root.width : Math.max(image.implicitWidth, root.width)
        height: root.vertical ? Math.max(image.implicitHeight, root.height) : root.height

        source: root.source
        cache: root.cache
        asynchronous: root.asynchronous
        fillMode: Image.PreserveAspectCrop
        retainWhileLoading: root.retainWhileLoading
        sourceSize: Qt.size(root.vertical? width : 0, root.vertical? 0 : height)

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

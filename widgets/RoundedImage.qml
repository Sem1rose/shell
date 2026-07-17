import Quickshell.Io
import Quickshell.Widgets

import QtQuick.Effects
import QtQuick

ClippingRectangle {
    id: root

    clip: false
    property bool effects: false
    property var alignment
    property string source
    property bool cache: true
    property real sourceWidth
    property real sourceHeight
    property Item image: image
    property bool stretch: false
    property bool vertical: false
    property bool asynchronous: true
    property alias status: image.status
    property bool watchSourceChange: false
    property bool retainWhileLoading: true
    property bool alignmentAnimations: true
    property alias rotation: imageEffect.rotation
    property alias blur: imageEffect.blurMax
    property alias saturation : imageEffect.saturation
    property alias brightness: imageEffect.brightness
    property alias contrast: imageEffect.contrast
    property alias colorization: imageEffect.colorization
    property alias colorizationColor: imageEffect.colorizationColor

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
        visible: !root.effects

        x: root._x * (root.width - width)
        y: root._y * (root.height - height)
        width: root.stretch || root.vertical ? root.width : Math.max(implicitWidth, root.width)
        height: root.stretch || !root.vertical ? root.height : Math.max(implicitHeight, root.height)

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

    MultiEffect {
        id: imageEffect

        visible: root.effects

        source: image
        width: image.width
        height: image.height
        x: image.x
        y: image.y
        autoPaddingEnabled: false
        blur: 1.0
        blurMax: 0
        blurEnabled: blurMax > 0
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

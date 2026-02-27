import Quickshell.Io
import Quickshell.Widgets

import QtQuick

ClippingRectangle {
    id: root

    property string source
    property alias status: image.status
    property alias rotation: image.rotation
    property bool watchSourceChange: false
    property bool cache: true

    signal imageLoaded

    color: "transparent"

    Image {
        id: image

        cache: root.cache
        source: root.source
        anchors.fill: parent
        fillMode: Image.PreserveAspectCrop
        sourceSize: Qt.size(width, height)
        retainWhileLoading: true

        onStatusChanged: {
            if (status !== Image.Loading && status !== Image.Null)
                root.imageLoaded()
        }
    }

    FileView {
        id: sourceWatcher
        path: root.source
        preload: false
        watchChanges: root.watchSourceChange

        onFileChanged: {
            image.source = "";
            image.source = root.source;
        }
    }
}

import Quickshell.Widgets
import Quickshell.Io
import QtQuick

ClippingRectangle {
    id: root

    property string source
    property alias status: image.status
    property bool watchSourceChange: false

    signal imageLoaded

    Image {
        id: image

        cache: false
        source: root.source
        anchors.fill: parent
        fillMode: Image.PreserveAspectCrop
        sourceSize: Qt.size(width, height)
        retainWhileLoading: true

        onStatusChanged: if (status !== Image.Loading && status !== Image.Null)
            root.imageLoaded()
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

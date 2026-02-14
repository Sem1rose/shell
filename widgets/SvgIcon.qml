import Quickshell.Io

import QtQuick
import QtQuick.Shapes

import qs.services

Item {
    id: root

    required property string iconName
    property alias fillColor: shapePath.fillColor
    property alias strokeColor: shapePath.strokeColor
    property alias strokeWidth: shapePath.strokeWidth

    property real _scaleWidth: 1
    property real _scaleHeight: 1

    Shape {
        id: shape

        preferredRendererType: Shape.CurveRenderer
        smooth: true
        antialiasing: true
        // mipmap: true

        transform: Scale { xScale: root.width / root._scaleWidth; yScale: root.height / root._scaleHeight }

        layer.enabled: false
        layer.live: true
        layer.smooth: true
        layer.mipmap: true
        layer.textureSize.height: 32
        layer.textureSize.width: 32

        ShapePath {
            id: shapePath

            PathSvg {
                id: pathSvg
            }
        }
    }

    FileView {
        path: Qt.resolvedUrl("../data/icons/" + root.iconName + ".svg")
        watchChanges: true

        onLoaded: {
            extractPath();
        }
        onFileChanged: {
            reload()
            extractPath();
        }

        function extractPath() {
            const matches = String(data()).match(/viewBox=\"\d+ \d+ (\d+) (\d+)"[^]*d=\"(.*)\"/);

            root._scaleWidth = matches[1];
            root._scaleHeight = matches[2];
            pathSvg.path = matches[3];
        }
    }
}

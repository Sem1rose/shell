import Quickshell
import Quickshell.Widgets
import Quickshell.Io
import QtQuick
import QtQuick.Shapes
import QtQuick.Layouts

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

        transform: Scale { xScale: width / root._scaleWidth; yScale: height / root._scaleHeight }

        ShapePath {
            id: shapePath

            PathSvg {
                id: pathSvg
            }
        }
    }

    FileView {
        path: Qt.resolvedUrl("icons/" + root.iconName + ".svg")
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

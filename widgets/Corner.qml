import QtQuick
import QtQuick.Shapes

Item {
    id: root

    required property string orientation
    property double size
    property color color

    implicitWidth: size
    implicitHeight: size

    layer.enabled: true

    Shape {
        anchors.fill: parent

        preferredRendererType: Shape.CurveRenderer
        enabled: false

        ShapePath {
            id: path

            fillColor: root.color
            strokeWidth: 0

            startX: root.orientation.includes("right")? 0 : root.size
            startY: root.orientation.includes("top")? 0 : root.size

            PathLine {
                x: root.orientation.includes("right")? root.size : 0
                relativeY: 0
            }

            PathLine {
                relativeX: 0
                y: root.orientation.includes("top")? root.size : 0
            }

            PathArc {
                radiusY: root.size
                radiusX: root.size
                y: root.orientation.includes("top")? 0 : root.size
                x: root.orientation.includes("right")? 0 : root.size

                direction: root.orientation === "top-right" || root.orientation === "bottom-left"? PathArc.Counterclockwise : PathArc.Clockwise
            }
        }
    }
}

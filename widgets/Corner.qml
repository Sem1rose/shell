import QtQuick
import QtQuick.Shapes

import qs.services
// Canvas {
//     id: canvas

//     required property string orientation
//     property double size
//     property color color

//     implicitWidth: size
//     implicitHeight: size

//     onPaint: {
//         var ctx = getContext("2d");
//         ctx.fillStyle = color;
//         if (size <= 0)
//             return;

//         ctx.clearRect(0, 0, size, size);
//         if (orientation === "top-left") {
//             ctx.arc(width, height, width, Math.PI, Math.PI * 3 / 2, false);
//             ctx.lineTo(0, 0);
//         } else if (orientation === "top-right") {
//             ctx.arc(0, height, width, Math.PI * 3 / 2, Math.PI * 2, false);
//             ctx.lineTo(width, 0);
//         } else if (orientation === "bottom-left") {
//             ctx.arc(width, 0, width, Math.PI / 2, Math.PI, false);
//             ctx.lineTo(0, height);
//         } else if (orientation === "bottom-right") {
//             ctx.arc(0, 0, width, 0, Math.PI / 2, false);
//             ctx.lineTo(width, height);
//         } else {
//             ctx.fillStyle = Qt.rgba(1, 0, 1, 1);
//             ctx.fillRect(0, 0, width, height);
//         }

//         ctx.fill();
//     }
// }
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

import QtQuick

Item {
    id: corner

    property double size
    property color color: "magenta"
    property string orientation

    Canvas {
        id: canvas

        width: corner.size
        height: corner.size

        onPaint: {
            var ctx = getContext("2d");
            ctx.fillStyle = corner.color;

            if (corner.orientation === "top-left") {
                ctx.arc(width, height, width, Math.PI, Math.PI * 3 / 2, false);
                ctx.lineTo(0, 0);
            } else if (corner.orientation === "top-right") {
                ctx.arc(0, height, width, Math.PI * 3 / 2, Math.PI * 2, false);
                ctx.lineTo(width, 0);
            } else if (corner.orientation === "bottom-left") {
                ctx.arc(width, 0, width, Math.PI / 2, Math.PI, false);
                ctx.lineTo(0, height);
            } else if (corner.orientation === "bottom-right") {
                ctx.arc(0, 0, width, 0, Math.PI / 2, false);
                ctx.lineTo(width, height);
            } else {
                ctx.fillStyle = Qt.rgba(1, 0, 1, 1);
                ctx.fillRect(0, 0, width, height);
            }
            ctx.closePath();
            ctx.fill();
        }
    }
}

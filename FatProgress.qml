import Quickshell
import Quickshell.Widgets
import QtQuick

Item {
    id: root
    implicitWidth: vertical ? canvas.width : size
    implicitHeight: vertical ? size : canvas.height

    required property real size
    property real progress: 0.5
    property bool vertical: false
    property bool reversed: false
    property real troughThickness: 20
    property real highlightThickness: 70
    property real highlightRadius: 30

    onProgressChanged: {
        canvas.requestPaint();
    }
    Behavior on progress {
        // NumberAnimation {
        //     duration: 150
        //     easing.type: Easing.OutQuad
        // }
        SpringAnimation {
            spring: 25
            damping: 1
            mass: 2
        }
    }

    function handleMouse(mouse) {
        var val;
        if (root.vertical) {
            if (root.reversed) {
                val = Math.max(mouse.y - Math.max(root.highlightThickness, root.troughThickness) / 2, 0);
            } else {
                val = Math.max(height - mouse.y - Math.max(root.highlightThickness, root.troughThickness) / 2, 0);
            }
        } else {
            if (root.reversed) {
                val = Math.max(width - mouse.x - Math.max(root.highlightThickness, root.troughThickness) / 2, 0);
            } else {
                val = Math.max(mouse.x - Math.max(root.highlightThickness, root.troughThickness) / 2, 0);
            }
        }

        root.progress = Math.max(0, Math.min(1, val / canvas.sliderLength));
    }

    MouseArea {
        anchors.fill: canvas
        property bool validPress: false

        onWheel: wheel => {
            root.progress = Math.max(0, Math.min(1, root.progress + wheel.angleDelta.y / 4000));

            wheel.accepted = true;
        }
        onPressed: mouse => {
            root.handleMouse(mouse);
        }
        onPositionChanged: mouse => {
            if (pressed) {
                root.handleMouse(mouse);
            }
        }
    }

    Canvas {
        id: canvas
        width: (root.vertical ? Math.max(parent.highlightThickness, parent.troughThickness) : parent.width)
        height: (root.vertical ? parent.height : Math.max(parent.highlightThickness, parent.troughThickness))

        readonly property real sliderSize: root.vertical ? height : width
        readonly property real sliderLength: sliderSize - Math.max(parent.highlightThickness, parent.troughThickness)
        readonly property var startPos: (root.vertical ? height - Math.max(parent.highlightThickness, parent.troughThickness) / 2 : Math.max(parent.highlightThickness, parent.troughThickness) / 2) + (root.reversed ? (root.vertical ? -height + Math.max(parent.highlightThickness, parent.troughThickness) : width - Math.max(parent.highlightThickness, parent.troughThickness)) : 0)
        readonly property var endPos: startPos + (root.vertical ? -1 : 1) * (root.reversed ? -1 : 1) * sliderLength
        readonly property var highlightPos: startPos + (root.vertical ? -1 : 1) * (root.reversed ? -1 : 1) * sliderLength * Math.max(0, Math.min(1, root.progress))

        onPaint: {
            var ctx = getContext("2d");
            ctx.clearRect(0, 0, width, height);
            ctx.lineCap = "round";
            ctx.lineJoin = "round";

            ctx.beginPath();
            ctx.lineWidth = root.troughThickness;
            ctx.strokeStyle = "gray";
            if (root.vertical) {
                ctx.moveTo(width / 2, startPos);
                ctx.lineTo(width / 2, endPos);
            } else {
                ctx.moveTo(startPos, height / 2);
                ctx.lineTo(endPos, height / 2);
            }
            ctx.stroke();

            ctx.beginPath();
            ctx.strokeStyle = "red";
            ctx.lineWidth = root.highlightThickness;
            if (root.progress > 0) {
                if (root.vertical) {
                    ctx.moveTo(width / 2, startPos);
                    ctx.lineTo(width / 2, highlightPos);
                } else {
                    ctx.moveTo(startPos, height / 2);
                    ctx.lineTo(highlightPos, height / 2);
                }
                ctx.stroke();
            } else {
                if (root.vertical) {
                    ctx.arc(width / 2, startPos, root.highlightThickness / 2, 0, Math.PI * 2);
                } else {
                    ctx.arc(startPos, height / 2, root.highlightThickness / 2, 0, Math.PI * 2);
                }
                ctx.fillStyle = "red";
                ctx.fill();
            }
        }
    }
}

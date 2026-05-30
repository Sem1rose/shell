import QtQuick

import qs.services

Item {
    id: root
    implicitWidth: vertical ? canvas.width : Math.max(0, size)
    implicitHeight: vertical ? Math.max(0, size) : canvas.height

    required property real size
    property real progress: 0.5
    property bool vertical: false
    property bool reversed: false
    property real troughThickness: 20
    property real highlightThickness: 70
    property Item icon
    property bool liveChanges: true
    property var cursorShape: Qt.PointingHandCursor
    property bool acceptsInput: true

    property color highlightColor: Config.colors.primary
    property color troughColor: Config.colors.surface_container_low

    property bool interacting: false

    signal valueChanged(real value)

    // TEMPORARY
    property real _prog: progress
    Behavior on _prog {
        enabled: !root.interacting
        SpringAnimation {
            spring: 25
            damping: 1
            mass: 2
        }
    }
    on_ProgChanged: {
        canvas.requestPaint();
    }
    onSizeChanged: {
        canvas.requestPaint();
    }
    onHighlightColorChanged: {
        canvas.requestPaint();
    }
    onTroughColorChanged: {
        canvas.requestPaint();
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
        property bool validPress: false

        anchors.fill: canvas
        cursorShape: root.cursorShape
        visible: root.acceptsInput
        enabled: root.acceptsInput

        onWheel: wheel => {
            if (!root.interacting) {
                const newVal = Math.max(0, Math.min(1, root.progress + wheel.angleDelta.y / 120 / 33));
                root.valueChanged(newVal);
                root.progress = newVal;

                wheel.accepted = true;
            }
        }
        onPressed: mouse => {
            root.handleMouse(mouse);
            root.interacting = true;

            if (root.liveChanges)
                root.valueChanged(root.progress);
        }
        onPositionChanged: mouse => {
            if (pressed) {
                root.handleMouse(mouse);
                root.interacting = true;

                if (root.liveChanges)
                    root.valueChanged(root.progress);
            }
        }
        onReleased: {
            root.interacting = false;
            root.valueChanged(root.progress);
        }
    }

    Canvas {
        id: canvas
        width: (root.vertical ? Math.max(parent.highlightThickness, parent.troughThickness) : parent.width)
        height: (root.vertical ? parent.height : Math.max(parent.highlightThickness, parent.troughThickness))

        property real sliderSize: root.vertical ? height : width
        property real sliderLength: sliderSize - Math.max(parent.highlightThickness, parent.troughThickness)
        property var highlightPos: startPos + (root.vertical ? -1 : 1) * (root.reversed ? -1 : 1) * sliderLength * Math.max(0, Math.min(1, root._prog))
        property var startPos: (root.vertical ? height - Math.max(parent.highlightThickness, parent.troughThickness) / 2 : Math.max(parent.highlightThickness, parent.troughThickness) / 2) + (root.reversed ? (root.vertical ? -height + Math.max(parent.highlightThickness, parent.troughThickness) : width - Math.max(parent.highlightThickness, parent.troughThickness)) : 0)
        property var endPos: startPos + (root.vertical ? -1 : 1) * (root.reversed ? -1 : 1) * sliderLength

        // FIXME
        // Behavior on highlightPos {
        //     // SpringAnimation {
        //     //     spring: 25
        //     //     damping: 1
        //     //     mass: 2
        //     // }
        //     NumberAnimation {
        //        	duration: 1000
        //     }
        // }
        // onHighlightPosChanged: {
        //     requestPaint();
        // }

        onPaint: {
            if (!visible) return;

            if (root.icon)
                root.icon.x = highlightPos - root.highlightThickness / 2;

            var ctx = getContext("2d");
            ctx.clearRect(0, 0, width, height);
            ctx.lineCap = "round";
            ctx.lineJoin = "round";

            ctx.beginPath();
            ctx.lineWidth = root.troughThickness;
            ctx.strokeStyle = root.troughColor;
            if (root.vertical) {
                ctx.moveTo(width / 2, startPos);
                ctx.lineTo(width / 2, endPos);
            } else {
                ctx.moveTo(startPos, height / 2);
                ctx.lineTo(endPos, height / 2);
            }
            ctx.stroke();

            ctx.beginPath();
            ctx.strokeStyle = root.highlightColor;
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
                ctx.fillStyle = root.highlightColor;
                ctx.fill();
            }
        }
    }
}

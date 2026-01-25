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
    property real lineWidth: 10
    property real handleLength: 17
    property real handleWidth: 9
    property real handleMargins: 5
    property bool wavy: true
    property real wavesAmplitude: 3
    property int wavesFrequency: 12
    property real wavesPhase: (reversed ? -1 : 1) * (vertical ? -1 : 1) * Time.monotonic / 20.0

    onProgressChanged: {
        canvas.requestPaint();
    }
    onWavesPhaseChanged: {
        canvas.requestPaint();
    }
    Behavior on progress {
        NumberAnimation {
            duration: 150
            easing.type: Easing.OutQuad
        }
    }

    function handleMouse(mouse) {
        var val;
        if (root.vertical) {
            if (root.reversed) {
                val = Math.max(mouse.y - handleMargins - root.handleWidth / 2, 0);
            } else {
                val = Math.max(height - mouse.y - handleMargins - root.handleWidth / 2, 0);
            }
        } else {
            if (root.reversed) {
                val = Math.max(width - mouse.x - handleMargins - root.handleWidth / 2, 0);
            } else {
                val = Math.max(mouse.x - handleMargins - root.handleWidth / 2, 0);
            }
        }

        root.progress = Math.min(1, val / (canvas.sliderSize - 2 * root.handleMargins - root.handleWidth));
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
        width: (root.vertical ? Math.max(parent.handleLength + parent.handleWidth, parent.lineWidth) : parent.width)
        height: (root.vertical ? parent.height : Math.max(parent.handleLength + parent.handleWidth, parent.lineWidth))

        readonly property real sliderSize: root.vertical ? height : width
        readonly property real sliderLength: sliderSize - root.lineWidth
        readonly property real handlePos: (root.vertical ? height : 0) - (root.reversed ? (root.vertical ? height : -width) : 0) + (root.vertical ? -1 : 1) * (root.reversed ? -1 : 1) * (root.handleWidth / 2 + root.handleMargins + (sliderSize - 2 * root.handleMargins - root.handleWidth) * Math.min(1, root.progress))
        readonly property var highlight: {
            "start": (root.vertical ? height - root.lineWidth / 2 : root.lineWidth / 2) + (root.reversed ? (root.vertical ? -height + root.lineWidth : width - root.lineWidth) : 0),
            "end": handlePos + (root.vertical ? -1 : 1) * (root.reversed ? 1 : -1) * (root.handleWidth / 2 + root.handleMargins + root.lineWidth / 2)
        }
        readonly property var trough: {
            "start": handlePos + (root.vertical ? -1 : 1) * (root.reversed ? -1 : 1) * (root.handleWidth / 2 + root.handleMargins + root.lineWidth / 2),
            "end": (root.vertical ? root.lineWidth / 2 : width - root.lineWidth / 2) + (root.reversed ? (root.vertical ? height - root.lineWidth : -width + root.lineWidth) : 0)
        }

        onPaint: {
            var ctx = getContext("2d");
            ctx.clearRect(0, 0, width, height);
            ctx.lineCap = "round";
            ctx.lineJoin = "round";

            var lineStart, lineEnd;
            if (root.vertical) {
                lineStart = {
                    x: (width - root.handleLength) / 2,
                    y: handlePos
                };
                lineEnd = {
                    x: (width + root.handleLength) / 2,
                    y: handlePos
                };
            } else {
                lineStart = {
                    x: handlePos,
                    y: (height - root.handleLength) / 2
                };
                lineEnd = {
                    x: handlePos,
                    y: (height + root.handleLength) / 2
                };
            }

            ctx.beginPath();
            ctx.strokeStyle = "green";
            ctx.lineWidth = root.handleWidth;
            ctx.moveTo(lineStart.x, lineStart.y);
            ctx.lineTo(lineEnd.x, lineEnd.y);
            ctx.stroke();

            var troughVisible = false;
            var troughBallVisible = false;
            var troughBallDiameter;
            var troughBallOffset;
            if (root.vertical === root.reversed) {
                troughVisible = trough.end > trough.start;
                troughBallVisible = handlePos + root.handleWidth / 2 + root.handleMargins < sliderSize;

                troughBallDiameter = sliderSize - handlePos - root.handleWidth / 2 - root.handleMargins;
                troughBallOffset = trough.end + (root.lineWidth - troughBallDiameter) / 2;
            } else {
                troughVisible = trough.start > trough.end;
                troughBallVisible = handlePos - root.handleWidth / 2 - root.handleMargins > 0;

                troughBallDiameter = handlePos - root.handleWidth / 2 - root.handleMargins;
                troughBallOffset = trough.end - (root.lineWidth - troughBallDiameter) / 2;
            }

            ctx.beginPath();
            ctx.lineWidth = root.lineWidth;
            ctx.strokeStyle = "gray";
            if (troughVisible) {
                if (root.vertical) {
                    ctx.moveTo(width / 2, trough.start);
                    ctx.lineTo(width / 2, trough.end);
                } else {
                    ctx.moveTo(trough.start, height / 2);
                    ctx.lineTo(trough.end, height / 2);
                }
                ctx.stroke();
            } else if (troughBallVisible) {
                if (root.vertical) {
                    ctx.arc(width / 2, troughBallOffset, troughBallDiameter / 2, 0, Math.PI * 2);
                } else {
                    ctx.arc(troughBallOffset, height / 2, troughBallDiameter / 2, 0, Math.PI * 2);
                }
                ctx.fillStyle = "gray";
                ctx.fill();
            }

            var highlightVisible = false;
            var highlightBallVisible = false;
            var highlightBallDiameter;
            var highlightBallOffset;
            if (root.vertical !== root.reversed) {
                highlightVisible = highlight.start > highlight.end;
                highlightBallVisible = handlePos + root.handleWidth / 2 + root.handleMargins < sliderSize;

                highlightBallDiameter = sliderSize - handlePos - root.handleWidth / 2 - root.handleMargins;
                highlightBallOffset = highlight.start + (root.lineWidth - highlightBallDiameter) / 2;
            } else {
                highlightVisible = highlight.end > highlight.start;
                highlightBallVisible = handlePos - root.handleWidth / 2 - root.handleMargins > 0;

                highlightBallDiameter = handlePos - root.handleWidth / 2 - root.handleMargins;
                highlightBallOffset = highlight.start - (root.lineWidth - highlightBallDiameter) / 2;
            }
            ctx.beginPath();
            ctx.strokeStyle = "red";
            if (!root.wavy) {
                if (highlightVisible) {
                    if (root.vertical) {
                        ctx.moveTo(width / 2, highlight.start);
                        ctx.lineTo(width / 2, highlight.end);
                    } else {
                        ctx.moveTo(highlight.start, height / 2);
                        ctx.lineTo(highlight.end, height / 2);
                    }
                    ctx.stroke();
                } else if (highlightBallVisible) {
                    if (root.vertical) {
                        ctx.arc(width / 2, highlightBallOffset, highlightBallDiameter / 2, 0, Math.PI * 2);
                    } else {
                        ctx.arc(highlightBallOffset, height / 2, highlightBallDiameter / 2, 0, Math.PI * 2);
                    }
                    ctx.fillStyle = "red";
                    ctx.fill();
                }

                return;
            }

            const phase = (true ? root.wavesPhase : root.progress * sliderLength / 5);
            if (highlightVisible) {
                const resolution = 200;
                const delta = (highlight.end - highlight.start) / resolution;
                for (let i = 0; i < resolution; i++) {
                    const theta = i * delta / sliderLength * Math.PI * 2;
                    const offset = Math.sin(theta * root.wavesFrequency - phase) * root.wavesAmplitude;
                    if (i == 0) {
                        if (root.vertical) {
                            ctx.moveTo(width / 2 + offset, highlight.start + i * delta);
                        } else {
                            ctx.moveTo(highlight.start + i * delta, height / 2 + offset);
                        }
                    } else {
                        if (root.vertical) {
                            ctx.lineTo(width / 2 + offset, highlight.start + i * delta);
                        } else {
                            ctx.lineTo(highlight.start + i * delta, height / 2 + offset);
                        }
                    }
                }
                ctx.stroke();
            } else if (highlightBallVisible) {
                if (root.vertical) {
                    ctx.arc(width / 2 + Math.sin(-phase) * root.wavesAmplitude, highlightBallOffset, highlightBallDiameter / 2, 0, Math.PI * 2);
                } else {
                    ctx.arc(highlightBallOffset, height / 2 + Math.sin(-phase) * root.wavesAmplitude, highlightBallDiameter / 2, 0, Math.PI * 2);
                }
                ctx.fillStyle = "red";
                ctx.fill();
            }
        }
    }
}

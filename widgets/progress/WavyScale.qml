import QtQuick

import qs.services

Item {
    id: root
    implicitWidth: vertical ? canvas.width : Math.max(1, size)
    implicitHeight: vertical ? Math.max(1, size) : canvas.height

    required property real size
    property real progress: 0.5
    property bool vertical: false
    property bool reversed: false
    property real thickness: 10
    property real handleLength: 17
    property real handleThickness: 9
    property real handleMargin: 5
    property bool liveChanges: true
    property var cursorShape: Qt.PointingHandCursor

    property bool wavy: true
    property real wavesAmplitude: 3
    property int wavesFrequency: 12
    property real wavesPhaseSpeed: 1
    property real wavesPhase: wavy ? (reversed ? -1 : 1) * (vertical ? -1 : 1) * Time.monotonic * wavesPhaseSpeed / -60.0 / 6 : 0

    property color handleColor: Config.colors.on_primary_container
    property color highlightColor: Config.colors.primary
    property color troughColor: Config.colors.surface_container_lowest

    property bool interacting: false

    signal valueChanged(real value)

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
    onWavyChanged: {
        canvas.requestPaint();
    }
    onWavesFrequencyChanged: {
        canvas.requestPaint();
    }
    onWavesAmplitudeChanged: {
        canvas.requestPaint();
    }
    onWavesPhaseChanged: {
        canvas.requestPaint();
    }
    onHandleColorChanged: {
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
                val = Math.max(mouse.y - handleMargin - root.handleThickness / 2, 0);
            } else {
                val = Math.max(height - mouse.y - handleMargin - root.handleThickness / 2, 0);
            }
        } else {
            if (root.reversed) {
                val = Math.max(width - mouse.x - handleMargin - root.handleThickness / 2, 0);
            } else {
                val = Math.max(mouse.x - handleMargin - root.handleThickness / 2, 0);
            }
        }

        root.progress = Math.max(0, Math.min(1, val / (canvas.sliderSize - 2 * root.handleMargin - root.handleThickness)));
    }

    MouseArea {
        anchors.fill: canvas
        cursorShape: root.cursorShape

        onWheel: wheel => {
            root.progress = Math.max(0, Math.min(1, root.progress + wheel.angleDelta.y / 4000));
            root.valueChanged(root.progress);

            wheel.accepted = true;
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
            if (!root.liveChanges)
                root.valueChanged(root.progress);
        }
    }

    Canvas {
        id: canvas
        width: (root.vertical ? Math.max(root.handleLength + root.handleThickness, root.thickness) : root.width)
        height: (root.vertical ? root.height : Math.max(root.handleLength + root.handleThickness, root.thickness))

        property real sliderSize: root.vertical ? height : width
        property real sliderLength: sliderSize - root.thickness
        property real handlePos: (root.vertical ? height : 0) - (root.reversed ? (root.vertical ? height : -width) : 0) + (root.vertical ? -1 : 1) * (root.reversed ? -1 : 1) * (root.handleThickness / 2 + root.handleMargin + (sliderSize - 2 * root.handleMargin - root.handleThickness) * Math.max(0, Math.min(1, root._prog)))
        property var highlight: {
            "start": (root.vertical ? height - root.thickness / 2 : root.thickness / 2) + (root.reversed ? (root.vertical ? -height + root.thickness : width - root.thickness) : 0),
            "end": handlePos + (root.vertical ? -1 : 1) * (root.reversed ? 1 : -1) * (root.handleThickness / 2 + root.handleMargin + root.thickness / 2)
        }
        property var trough: {
            "start": handlePos + (root.vertical ? -1 : 1) * (root.reversed ? -1 : 1) * (root.handleThickness / 2 + root.handleMargin + root.thickness / 2),
            "end": (root.vertical ? root.thickness / 2 : width - root.thickness / 2) + (root.reversed ? (root.vertical ? height - root.thickness : -width + root.thickness) : 0)
        }

        onPaint: {
            if (!visible) return;

            var ctx = getContext("2d");
            ctx.clearRect(0, 0, width, height);
            ctx.lineCap = "round";
            ctx.lineJoin = "round";

            var lineStart, lineEnd;
            if (root.vertical) {
                lineStart = {
                    x: (width - root.handleLength - 0.0001) / 2,
                    y: handlePos
                };
                lineEnd = {
                    x: (width + root.handleLength) / 2,
                    y: handlePos
                };
            } else {
                lineStart = {
                    x: handlePos,
                    y: (height - root.handleLength - 0.0001) / 2
                };
                lineEnd = {
                    x: handlePos,
                    y: (height + root.handleLength) / 2
                };
            }

            ctx.beginPath();
            ctx.strokeStyle = root.handleColor;
            ctx.lineWidth = root.handleThickness;
            ctx.moveTo(lineStart.x, lineStart.y);
            ctx.lineTo(lineEnd.x, lineEnd.y);
            ctx.stroke();

            var troughVisible = false;
            var troughBallVisible = false;
            var troughBallDiameter;
            var troughBallOffset;
            if (root.vertical === root.reversed) {
                troughVisible = trough.end > trough.start;
                troughBallVisible = handlePos + root.handleThickness / 2 + root.handleMargin < sliderSize;

                troughBallDiameter = sliderSize - handlePos - root.handleThickness / 2 - root.handleMargin;
                troughBallOffset = trough.end + (root.thickness - troughBallDiameter) / 2;
            } else {
                troughVisible = trough.start > trough.end;
                troughBallVisible = handlePos - root.handleThickness / 2 - root.handleMargin > 0;

                troughBallDiameter = handlePos - root.handleThickness / 2 - root.handleMargin;
                troughBallOffset = trough.end - (root.thickness - troughBallDiameter) / 2;
            }

            ctx.beginPath();
            ctx.lineWidth = root.thickness;
            ctx.strokeStyle = root.troughColor;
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
                ctx.fillStyle = root.troughColor;
                ctx.fill();
            }

            var highlightVisible = false;
            var highlightBallVisible = false;
            var highlightBallDiameter;
            var highlightBallOffset;
            if (root.vertical !== root.reversed) {
                highlightVisible = highlight.start > highlight.end;
                highlightBallVisible = handlePos + root.handleThickness / 2 + root.handleMargin < sliderSize;

                highlightBallDiameter = sliderSize - handlePos - root.handleThickness / 2 - root.handleMargin;
                highlightBallOffset = highlight.start + (root.thickness - highlightBallDiameter) / 2;
            } else {
                highlightVisible = highlight.end > highlight.start;
                highlightBallVisible = handlePos - root.handleThickness / 2 - root.handleMargin > 0;

                highlightBallDiameter = handlePos - root.handleThickness / 2 - root.handleMargin;
                highlightBallOffset = highlight.start - (root.thickness - highlightBallDiameter) / 2;
            }
            ctx.beginPath();
            ctx.strokeStyle = root.highlightColor;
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
                    ctx.fillStyle = root.highlightColor;
                    ctx.fill();
                }

                return;
            }

            const phase = (true ? root.wavesPhase : (highlight.end - highlight.start) / sliderLength * Math.PI * 2);
            if (highlightVisible) {
                const resolution = Math.min(200, Math.round(100 * Math.min(1, root._prog)));
                const delta = (highlight.end - highlight.start) / resolution;
                for (let i = 0; i <= resolution; i++) {
                    const theta = i * delta / sliderLength * Math.PI * 2;
                    var offset = Math.sin((theta - phase) * root.wavesFrequency) * root.wavesAmplitude;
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
                    ctx.arc(width / 2 + Math.sin(-phase * root.wavesFrequency) * root.wavesAmplitude, highlightBallOffset, highlightBallDiameter / 2, 0, Math.PI * 2);
                } else {
                    ctx.arc(highlightBallOffset, height / 2 + Math.sin(-phase * root.wavesFrequency) * root.wavesAmplitude, highlightBallDiameter / 2, 0, Math.PI * 2);
                }
                ctx.fillStyle = root.highlightColor;
                ctx.fill();
            }
        }
    }
}

import QtQuick

import qs.services

Item {
    id: root
    implicitWidth: Math.max(1, size)
    implicitHeight: Math.max(1, size)

    required property real size
    property real progress: 0.5
    property bool acceptsInput: true
    property string orientation: "bottom"
    property bool centered: true
    property real thickness: 10
    property real handleLength: 17
    property real handleThickness: 9
    property real handleMargin: 5
    property real emptySpace: 0.1

    property bool wavy: true
    property real wavesAmplitude: 3
    property int wavesFrequency: 10
    property real wavesPhaseSpeed: 1
    property real wavesPhase: wavy ? Time.monotonic * wavesPhaseSpeed / -60.0 / 4 : 0

    property color handleColor: Config.colors.tertiary
    property color highlightColor: Config.colors.primary
    property color troughColor: Config.colors.surface_container_low

    property real _prog: progress
    Behavior on _prog {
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
        const x = mouse.x, y = mouse.y;
        const angle = Math.atan2(-y + canvas.center.y, -x + canvas.center.x) + Math.PI;

        var progress = angle - canvas.troughStartAngle - canvas.handleThicknessAngle / 2 - canvas.handleMarginAngle;
        if (progress < 0) {
            progress += 2 * Math.PI;
        }
        progress = Math.min(progress, canvas.sliderLengthAngle);

        root.progress = progress / canvas.sliderLengthAngle;
    }

    MouseArea {
        property bool validPress: false

        anchors.fill: canvas
        visible: root.acceptsInput
        enabled: root.acceptsInput

        onWheel: wheel => {
            root.progress = Math.max(0, Math.min(1, root.progress + wheel.angleDelta.y / 4000));

            wheel.accepted = true;
        }
        onPressed: mouse => {
            if (Math.abs(Math.sqrt((mouse.x - canvas.center.x) ** 2 + (mouse.y - canvas.center.y) ** 2) - canvas.radius) < Math.max(root.handleLength / 2, root.thickness))
                validPress = true;
            else
                validPress = false;

            if (validPress)
                root.handleMouse(mouse);
        }
        onPositionChanged: mouse => {
            if (pressed) {
                if (validPress)
                    root.handleMouse(mouse);
            }
        }
    }

    Canvas {
        id: canvas
        width: parent.width
        height: parent.width

        readonly property var origin: {
            "x": root.thickness / 2 + Math.max(root.handleLength / 2 + root.handleThickness - root.thickness, 0) / 2,
            "y": root.thickness / 2 + Math.max(root.handleLength / 2 + root.handleThickness - root.thickness, 0) / 2
        }
        readonly property var radius: (width - root.thickness) / 2 - Math.max(root.handleLength / 2 + root.handleThickness - root.thickness, 0) / 2
        readonly property var center: {
            "x": origin.x + radius,
            "y": origin.y + radius
        }
        readonly property var troughThicknessAngle: root.thickness / radius
        readonly property var handleThicknessAngle: root.handleThickness / radius
        readonly property var handleMarginAngle: root.handleMargin / radius
        readonly property var emptyAngle: troughThicknessAngle + handleMarginAngle + root.emptySpace * 2 * Math.PI

        property var sliderLengthAngle
        property var handleStartAngle
        property var handleEndAngle
        property var handleAngle

        readonly property var troughLengthAngle: 2 * Math.PI - emptyAngle + troughThicknessAngle
        property var highlightStartAngle
        property var highlightEndAngle
        property var troughStartAngle
        property var troughEndAngle

        onPaint: {
            if (!visible) return;

            switch (root.orientation) {
            case "bottom":
                highlightStartAngle = Math.PI / 2;
                break;
            case "top":
                highlightStartAngle = Math.PI * 3 / 2;
                break;
            case "left":
                highlightStartAngle = Math.PI;
                break;
            case "right":
                highlightStartAngle = 0;
                break;
            default:
                highlightStartAngle = Math.PI / 2;
            }
            if (root.centered) {
                highlightStartAngle += emptyAngle / 2 - troughThicknessAngle / 2;
            }
            troughEndAngle = highlightStartAngle + troughLengthAngle

            sliderLengthAngle = troughLengthAngle + 2 * (troughThicknessAngle / 2 - handleMarginAngle - handleThicknessAngle / 2);
            handleStartAngle = highlightStartAngle - troughThicknessAngle / 2 + handleMarginAngle + handleThicknessAngle / 2
            handleEndAngle = troughEndAngle + troughThicknessAngle / 2 - handleMarginAngle - handleThicknessAngle / 2
            handleAngle = handleStartAngle + sliderLengthAngle * Math.max(0, Math.min(1, root._prog));

            highlightEndAngle = handleAngle - handleThicknessAngle / 2 - handleMarginAngle - troughThicknessAngle / 2
            troughStartAngle = handleAngle + handleThicknessAngle / 2 + handleMarginAngle + troughThicknessAngle / 2

            var rotate = (point, angle) => {
                var cos = Math.cos(-angle);
                var sin = Math.sin(-angle);
                const translatedPoint = {
                    x: point.x - center.x,
                    y: point.y - center.y
                };
                return {
                    x: cos * translatedPoint.x + sin * translatedPoint.y + center.x,
                    y: cos * translatedPoint.y - sin * translatedPoint.x + center.y
                };
            };

            var ctx = getContext("2d");
            ctx.clearRect(0, 0, width, height);
            ctx.lineCap = "round";
            ctx.lineJoin = "round";

            // ctx.beginPath();
            // ctx.strokeStyle = "green";
            // ctx.lineWidth = 1;
            // var og = {
            //     x: center.x,
            //     y: center.y + radius
            // };
            // ctx.moveTo(center.x, center.y);
            // ctx.lineTo(og.x, og.y);

            // og = rotate({
            //     x: center.x + radius,
            //     y: center.y
            // }, handleAngle);
            // ctx.moveTo(center.x, center.y);
            // ctx.lineTo(og.x, og.y);

            // og = rotate({
            //     x: center.x + radius,
            //     y: center.y
            // }, handleAngle + handleThicknessAngle / 2 + handleMarginAngle);
            // ctx.moveTo(center.x, center.y);
            // ctx.lineTo(og.x, og.y);

            // og = rotate({
            //     x: center.x + radius,
            //     y: center.y
            // }, handleAngle - handleThicknessAngle / 2 - handleMarginAngle);
            // ctx.moveTo(center.x, center.y);
            // ctx.lineTo(og.x, og.y);

            // og = rotate({
            //     x: center.x + radius,
            //     y: center.y
            // }, highlightStartAngle);
            // ctx.moveTo(center.x, center.y);
            // ctx.lineTo(og.x, og.y);

            // og = rotate(og, -troughThicknessAngle / 2);
            // ctx.moveTo(center.x, center.y);
            // ctx.lineTo(og.x, og.y);
            // ctx.stroke();

            // og = rotate({
            //     x: center.x + radius,
            //     y: center.y
            // }, troughEndAngle);
            // ctx.moveTo(center.x, center.y);
            // ctx.lineTo(og.x, og.y);

            // og = rotate(og, troughThicknessAngle / 2);
            // ctx.moveTo(center.x, center.y);
            // ctx.lineTo(og.x, og.y);
            // ctx.stroke();

            var lineStart = rotate({
                x: center.x + radius - root.handleLength / 4 - 0.0001,
                y: center.y
            }, handleAngle);
            var lineEnd = rotate({
                x: center.x + radius + root.handleLength / 4,
                y: center.y
            }, handleAngle);

            if (root.handleThickness > 0) {
                ctx.beginPath();
                ctx.strokeStyle = root.handleColor;
                ctx.lineWidth = root.handleThickness;
                ctx.moveTo(lineStart.x, lineStart.y);
                ctx.lineTo(lineEnd.x, lineEnd.y);
                ctx.stroke();
            }

            ctx.beginPath();
            ctx.lineWidth = root.thickness;
            ctx.strokeStyle = root.troughColor;
            ctx.fillStyle = root.troughColor;
            if (troughEndAngle > troughStartAngle) {
                ctx.arc(center.x, center.y, radius, troughStartAngle, troughEndAngle);
                ctx.stroke();
            } else if (handleAngle + handleThicknessAngle / 2 + handleMarginAngle < troughEndAngle + troughThicknessAngle / 2) {
                const r_angle = (troughEndAngle + troughThicknessAngle / 2 - handleAngle - handleThicknessAngle / 2 - handleMarginAngle) / 2;
                const r = r_angle * radius;

                const c = rotate({
                    x: center.x + radius,
                    y: center.y
                }, handleAngle + handleThicknessAngle / 2 + handleMarginAngle + r_angle);
                ctx.arc(c.x, c.y, r, 0, Math.PI * 2);
                ctx.fill();
            }

            ctx.beginPath();
            ctx.strokeStyle = root.highlightColor;
            ctx.fillStyle = root.highlightColor;
            if (!root.wavy) {
                if (highlightEndAngle > highlightStartAngle) {
                    ctx.arc(center.x, center.y, radius, highlightStartAngle, highlightEndAngle);
                    ctx.stroke();
                } else if (handleAngle - handleThicknessAngle / 2 - handleMarginAngle > highlightStartAngle - troughThicknessAngle / 2) {
                    const r_angle = (handleAngle - handleThicknessAngle / 2 - handleMarginAngle - highlightStartAngle + troughThicknessAngle / 2) / 2;
                    const r = r_angle * radius;

                    const c = rotate({
                        x: center.x + radius,
                        y: center.y
                    }, highlightStartAngle - troughThicknessAngle / 2 + r_angle);
                    ctx.arc(c.x, c.y, r, 0, Math.PI * 2);
                    ctx.fill();
                }
            } else {
                const phase = (true ? root.wavesPhase : Math.max(0, Math.min(1, root._prog)) * sliderLengthAngle);
                if (highlightEndAngle > highlightStartAngle) {
                    const resolution = Math.round(100 * root._prog);
                    const delta = (highlightEndAngle - highlightStartAngle) / resolution;
                    for (let i = 0; i <= resolution; i++) {
                        const theta = highlightStartAngle + i * delta;
                        const r = radius + Math.sin((theta - phase) * root.wavesFrequency) * root.wavesAmplitude;
                        // if (i === resolution)
                        //     console.log(theta * root.wavesFrequency - phase, phase)
                        if (i == 0) {
                            ctx.moveTo(center.x + r * Math.cos(theta), center.y + r * Math.sin(theta));
                        } else {
                            ctx.lineTo(center.x + r * Math.cos(theta), center.y + r * Math.sin(theta));
                        }
                    }
                    ctx.stroke();
                } else if (handleAngle - handleThicknessAngle / 2 - handleMarginAngle > highlightStartAngle - troughThicknessAngle / 2) {
                    const r_angle = (handleAngle - handleThicknessAngle / 2 - handleMarginAngle - highlightStartAngle + troughThicknessAngle / 2) / 2;
                    const r = r_angle * radius;

                    const c = rotate({
                        x: center.x + radius + Math.sin(troughStartAngle * root.wavesFrequency - phase) * root.wavesAmplitude,
                        y: center.y
                    }, highlightStartAngle - troughThicknessAngle / 2 + r_angle);
                    ctx.arc(c.x, c.y, r, 0, Math.PI * 2);
                    ctx.fill();
                }
            }
        }
    }
}

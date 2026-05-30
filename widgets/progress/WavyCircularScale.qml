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

    // Rectangle {
    //     anchors.fill: parent
    // }

    // Canvas {
    //     id: canvas
    //     // anchors.fill: parent
    //     width: 100
    //     height: 100

    //     onPaint: {
    //         var origin = {
    //             x: root.troughWidth / 2 + Math.max(root.handleLength + root.handleWidth - root.troughWidth, 0) / 2,
    //             y: root.troughWidth / 2 + Math.max(root.handleLength + root.handleWidth - root.troughWidth, 0) / 2
    //         };
    //         var radius = (width - root.troughWidth) / 2 - Math.max(root.handleLength + root.handleWidth - root.troughWidth, 0) / 2;
    //         if (root.wavy) {
    //             radius -= root.wavesAmplitude;
    //             origin.x += root.wavesAmplitude;
    //             origin.y += root.wavesAmplitude;
    //         }
    //         const handleAngle = (root.handleMargins * 2 + root.handleWidth) / radius / 2;
    //         const startAngle = Math.PI / 2 + handleAngle + (root.troughWidth / 2) / radius;
    //         const endAngle = startAngle + (2 * Math.PI - root.troughWidth / radius - 2 * handleAngle) * Math.min(1, root.progress);

    //         var ctx = getContext("2d");
    //         ctx.clearRect(0, 0, width, height);

    //         ctx.beginPath();
    //         ctx.strokeStyle = "red";
    //         ctx.lineCap = "round";
    //         ctx.lineWidth = root.troughWidth;

    //         ctx.arc(origin.x + radius, origin.y + radius, radius, startAngle, endAngle);
    //         ctx.stroke();
    //     }

    //     layer.enabled: root.wavy
    //     layer.samplerName: "iSource"
    //     layer.effect: ShaderEffect {
    //         enabled: root.wavy
    //         readonly property real phase: root.wavesPhase
    //         readonly property real frequency: root.wavesFrequency
    //         readonly property real amplitude: root.wavesAmplitude

    //         fragmentShader: "wiggly.frag.qsb"
    //     }
    // }

    function handleMouse(mouse) {
        const x = mouse.x, y = mouse.y;
        const angle = Math.atan2(-y + canvas.center.y, -x + canvas.center.x) + Math.PI;

        var progress = angle - canvas.startAngle - canvas.handleThicknessAngle / 2 - canvas.handleMarginAngle;
        if (progress < 0) {
            progress += 2 * Math.PI;
        }
        progress = Math.min(progress, canvas.sliderLengthRad);

        root.progress = progress / canvas.sliderLengthRad;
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
        readonly property var sliderLengthRad: 2 * Math.PI - emptyAngle - handleThicknessAngle - 2 * handleMarginAngle
        property var handleAngle
        property var startAngle
        property var endAngle

        onPaint: {
            if (!visible) return;

            // if (root.wavy) {
            //     radius -= root.wavesAmplitude;
            //     origin.x += root.wavesAmplitude;
            //     origin.y += root.wavesAmplitude;
            // }

            switch (root.orientation) {
            case "bottom":
                startAngle = Math.PI / 2;
                break;
            case "top":
                startAngle = Math.PI * 3 / 2;
                break;
            case "left":
                startAngle = Math.PI;
                break;
            case "right":
                startAngle = 0;
                break;
            default:
                startAngle = Math.PI / 2;
            }
            if (root.centered) {
                startAngle += emptyAngle / 2;
            }

            var rotate = (point, angle) => {
                var cos = Math.cos(-angle);
                var sin = Math.sin(-angle);
                const translatedPoint = {
                    x: point.x - width / 2,
                    y: point.y - height / 2
                };
                return {
                    x: cos * translatedPoint.x + sin * translatedPoint.y + width / 2,
                    y: cos * translatedPoint.y - sin * translatedPoint.x + height / 2
                };
            };

            var ctx = getContext("2d");
            ctx.clearRect(0, 0, width, height);
            ctx.lineCap = "round";
            ctx.lineJoin = "round";

            handleAngle = startAngle + sliderLengthRad * Math.max(0, Math.min(1, root._prog)) + handleThicknessAngle / 2 + handleMarginAngle;
            var lineStart = rotate({
                x: origin.x + 2 * radius - root.handleLength / 4 - 0.0001,
                y: origin.y + radius// - root.handleMargins - root.troughWidth / 2
            }, handleAngle);
            var lineEnd = rotate({
                x: origin.x + 2 * radius + root.handleLength / 4,
                y: origin.y + radius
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
            const troughStartAngle = handleAngle + troughThicknessAngle / 2 + handleThicknessAngle / 2 + handleMarginAngle;
            const troughEndAngle = startAngle + sliderLengthRad + handleThicknessAngle + 2 * handleMarginAngle;
            if (troughEndAngle > troughStartAngle) {
                ctx.arc(center.x, center.y, radius, troughStartAngle, troughEndAngle);
                ctx.stroke();
            } else if (handleAngle + handleThicknessAngle / 2 + handleMarginAngle < troughEndAngle) {
                const r = (troughEndAngle - handleAngle - handleThicknessAngle / 2 - handleMarginAngle) * radius;

                const c = rotate({
                    x: center.x + radius,
                    y: center.y
                }, troughEndAngle);
                ctx.arc(c.x, c.y, r, 0, Math.PI * 2);
                ctx.fillStyle = root.troughColor;
                ctx.fill();
            }

            const highlightEndAngle = handleAngle - troughThicknessAngle / 2 - handleThicknessAngle / 2 - handleMarginAngle;
            ctx.beginPath();
            ctx.strokeStyle = root.highlightColor;
            if (!root.wavy) {
                if (highlightEndAngle > startAngle) {
                    ctx.arc(center.x, center.y, radius, startAngle, highlightEndAngle);
                    ctx.stroke();
                } else if (handleAngle - handleThicknessAngle / 2 - handleMarginAngle > startAngle) {
                    const r = (handleAngle - handleThicknessAngle / 2 - handleMarginAngle - startAngle) * radius;

                    const c = rotate({
                        x: center.x + radius,
                        y: center.y
                    }, startAngle);
                    ctx.arc(c.x, c.y, r, 0, Math.PI * 2);
                    ctx.fillStyle = root.highlightColor;
                    ctx.fill();
                }

                return;
            }

            const phase = (true ? root.wavesPhase : Math.max(0, Math.min(1, root._prog)) * sliderLengthRad);
            if (highlightEndAngle > startAngle) {
                const resolution = Math.round(100 * root._prog);
                const delta = (highlightEndAngle - startAngle) / resolution;
                for (let i = 0; i <= resolution; i++) {
                    const theta = startAngle + i * delta;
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
            } else if (handleAngle - handleThicknessAngle / 2 - handleMarginAngle > startAngle) {
                const r = (handleAngle - handleThicknessAngle / 2 - handleMarginAngle - startAngle) * radius;

                const c = rotate({
                    x: center.x + radius + Math.sin(startAngle * root.wavesFrequency - phase) * root.wavesAmplitude,
                    y: center.y
                }, startAngle);
                ctx.arc(c.x, c.y, r, 0, Math.PI * 2);
                ctx.fillStyle = root.highlightColor;
                ctx.fill();
            }
        }
    }

    // Canvas {
    //     id: aaa
    //     // anchors.fill: parent
    //     width: 100
    //     height: 100

    //     onPaint: {
    //         var origin = {
    //             x: root.troughWidth / 2 + Math.max(root.handleLength + root.handleWidth - root.troughWidth, 0) / 2,
    //             y: root.troughWidth / 2 + Math.max(root.handleLength + root.handleWidth - root.troughWidth, 0) / 2
    //         };
    //         var radius = (width - root.troughWidth) / 2 - Math.max(root.handleLength + root.handleWidth - root.troughWidth, 0) / 2;
    //         // if (root.wavy) {
    //         //     radius -= root.wavesAmplitude;
    //         //     origin.x += root.wavesAmplitude;
    //         //     origin.y += root.wavesAmplitude;
    //         // }

    //         const handleWidth = root.handleWidth / radius;
    //         const handleMargin = root.handleMargins / radius;

    //         var startAngle;
    //         switch (root.orientation) {
    //         case "bottom":
    //             startAngle = Math.PI / 2;
    //             break;
    //         case "top":
    //             startAngle = -Math.PI / 2;
    //             break;
    //         case "left":
    //             startAngle = Math.PI;
    //             break;
    //         case "right":
    //             startAngle = 0;
    //             break;
    //         default:
    //             startAngle = Math.PI / 2;
    //         }
    //         const emptyAngle = root.troughWidth / radius + handleMargin + root.emptySpace * 2 * Math.PI;
    //         const sliderLength = 2 * Math.PI - emptyAngle;
    //         var endAngle = startAngle + sliderLength * Math.min(1, root.progress) - handleWidth - handleMargin;
    //         if (root.centered) {
    //             startAngle += emptyAngle / 2;
    //         }

    //         var rotate = (point, angle) => {
    //             var cos = Math.cos(-angle);
    //             var sin = Math.sin(-angle);
    //             const translatedPoint = {
    //                 x: point.x - width / 2,
    //                 y: point.y - height / 2
    //             };
    //             return {
    //                 x: cos * translatedPoint.x + sin * translatedPoint.y + width / 2,
    //                 y: cos * translatedPoint.y - sin * translatedPoint.x + height / 2
    //             };
    //         };

    //         var ctx = getContext("2d");
    //         ctx.clearRect(0, 0, width, height);
    //         ctx.lineCap = "round";
    //         ctx.lineJoin = "round";

    //         const handleAngle = startAngle + sliderLength * Math.min(1, root.progress);
    //         var lineStart = rotate({
    //             x: origin.x + 2 * radius - root.handleLength / 2,
    //             y: origin.y + radius// - root.handleMargins - root.troughWidth / 2
    //         },handleAngle);
    //         var lineEnd = rotate({
    //             x: origin.x + 2 * radius + root.handleLength / 2,
    //             y: origin.y + radius
    //         },handleAngle);

    //         ctx.beginPath();
    //         ctx.strokeStyle = "green";
    //         ctx.lineWidth = root.handleWidth;
    //         ctx.moveTo(lineStart.x, lineStart.y);
    //         ctx.lineTo(lineEnd.x, lineEnd.y);
    //         ctx.stroke();

    //         ctx.beginPath();
    //         ctx.lineWidth = root.troughWidth;
    //         ctx.strokeStyle = "red";
    //         if (!root.wavy) {
    //             ctx.arc(origin.x + radius, origin.y + radius, radius, startAngle, endAngle);
    //             ctx.stroke();

    //             return;
    //         }

    //         endAngle -= handleWidth / 2 + handleMargin + root.troughWidth / 2 / radius;
    //         const angleDelta = sliderLength / 2 / root.wavesFrequency;
    //         var angle = startAngle;
    //         var crest = rotate({
    //             x: origin.x + 2 * radius + root.wavesAmplitude,
    //             y: origin.y + radius
    //         }, startAngle + angleDelta);
    //         var trough = rotate({
    //             x: origin.x + 2 * radius - root.wavesAmplitude,
    //             y: origin.y + radius
    //         }, startAngle);
    //         var lastPoint = trough;

    //         // ctx.moveTo(trough.x, trough.y);
    //         // trough = rotate(trough, 2 * angleDelta);
    //         // for (var i = 0; i < 2 * root.wavesFrequency; i++) {
    //         //     if (endAngle - angle < 0.0001) {
    //         //         if (i % 2 === 0) {
    //         //             //
    //         //             // ctx.arcTo(lastPoint.x, lastPoint.y, crest.x, crest.y, 0);
    //         //         } else {
    //         //             //
    //         //         }

    //         //         break;
    //         //     }
    //         //     angle += angleDelta;
    //         //     if (i % 2 === 0) {
    //         //         // ctx.lineTo(crest.x, crest.y);
    //         //         // lastPoint = crest;
    //         //         p.push(crest);
    //         //         if (p.length >= 3) {
    //         //             if (p.length > 3) {
    //         //                 p.shift();
    //         //             }

    //         //             // ctx.moveTo(p[0].x, p[0].y);
    //         //             ctx.arcTo(p[1].x, p[1].y, p[2].x, p[2].y, 10);
    //         //             // ctx.lineTo(p[2].x, p[2].y);
    //         //             // ctx.arcTo()
    //         //         }
    //         //         crest = rotate(crest, 2 * angleDelta);
    //         //     } else {
    //         //         p.push(trough);
    //         //         if (p.length >= 3) {
    //         //             if (p.length > 3) {
    //         //                 p.shift();
    //         //             }

    //         //             // ctx.moveTo(p[0].x, p[0].y);
    //         //             ctx.arcTo(p[1].x, p[1].y, p[2].x, p[2].y, 10);
    //         //             // ctx.lineTo(p[2].x, p[2].y);
    //         //             // ctx.arcTo()
    //         //         }
    //         //         // ctx.lineTo(trough.x, trough.y);
    //         //         // lastPoint = trough;
    //         //         trough = rotate(trough, 2 * angleDelta);
    //         //     }
    //         // }
    //         // ctx.stroke();

    //         // ctx.beginPath();
    //         // var angle = startAngle;
    //         // var crest = rotate({
    //         //     x: origin.x + 2 * radius + root.wavesAmplitude,
    //         //     y: origin.y + radius
    //         // }, startAngle + angleDelta);
    //         // var trough = rotate({
    //         //     x: origin.x + 2 * radius - root.wavesAmplitude,
    //         //     y: origin.y + radius
    //         // }, startAngle);

    //         ctx.moveTo(trough.x, trough.y);
    //         trough = rotate(trough, 2 * angleDelta);
    //         for (var i = 0; i < 2 * root.wavesFrequency; i++) {
    //             if (endAngle - angle < 0.0001) {
    //                 // if (endAngle > startAngle) {
    //                     lineStart = rotate({
    //                         x: origin.x + radius,
    //                         y: origin.y + radius
    //                     }, handleAngle - handleMargin - handleWidth - root.troughWidth / 2 / radius);
    //                     lineEnd = rotate({
    //                         x: width,
    //                         y: origin.y + radius
    //                     }, handleAngle - handleMargin - handleWidth - root.troughWidth / 2 / radius);

    //                     // ctx.beginPath();
    //                     // ctx.moveTo(lineStart.x, lineStart.y);
    //                     // ctx.lineTo(lineEnd.x, lineEnd.y);
    //                     // ctx.stroke();

    //                     const x1 = lastPoint.x, y1 = lastPoint.y,
    //                         x3 = lineStart.x, y3 = lineStart.y,
    //                         x4 = lineEnd.x, y4 = lineEnd.y;
    //                     var x2, y2;
    //                     if (i % 2 === 0) {
    //                         x2 = crest.x; y2 = crest.y;
    //                         // const c = (x1 - x2) * (y3 - y4) - (y1 - y2) * (x3 - x4);
    //                         // const u = ((x1 - x2) * (y1 - y3) - (y1 - y2) * (x1 - x3)) / c;
    //                     } else {
    //                         x2 = trough.x; y2 = trough.y;
    //                     }

    //                     const t = ((x1 - x3) * (y3 - y4) - (y1 - y3) * (x3 - x4)) / ((x1 - x2) * (y3 - y4) - (y1 - y2) * (x3 - x4));
    //                     const p = {
    //                         x: x1 + Math.min(t, 1) * (x2 - x1),
    //                         y: y1 + Math.min(t, 1) * (y2 - y1)
    //                     }

    //                     if (t >= 0)
    //                         ctx.lineTo(p.x, p.y);
    //                     else if (i == 0) {

    //                     }
    //                 // }

    //                 break;
    //             }
    //             angle += angleDelta;
    //             if (i % 2 === 0) {
    //                 ctx.lineTo(crest.x, crest.y);
    //                 lastPoint = crest;
    //                 crest = rotate(crest, 2 * angleDelta);
    //             } else {
    //                 ctx.lineTo(trough.x, trough.y);
    //                 lastPoint = trough;
    //                 trough = rotate(trough, 2 * angleDelta);
    //             }
    //         }
    //         ctx.stroke();
    //     }
    // }

    // Rectangle {
    //     anchors.centerIn: parent
    //     width: 100
    //     height: 100

    //     color: "white"
    // }
}

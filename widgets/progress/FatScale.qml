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
    property real thickness: 70
    property real radius: 25
    property real handleExtension: 5
    property real handleThickness: 9
    property real handleMargin: 5

    property color handleColor: Config.colors.on_primary_container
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
    onHandleColorChanged: {
        canvas.requestPaint();
    }
    onHighlightColorChanged: {
        canvas.requestPaint();
    }
    onTroughColorChanged: {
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
                val = Math.max(mouse.y - handleMargin - handleThickness / 2, 0);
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
        width: root.vertical ? root.thickness + 2 * root.handleExtension + root.handleThickness : parent.implicitWidth
        height: root.vertical ? parent.implicitHeight : root.thickness + 2 * root.handleExtension + root.handleThickness

        readonly property real sliderSize: root.vertical ? height : width
        readonly property real sliderThickness: root.vertical ? width : height
        readonly property real sliderLength: sliderSize - root.handleThickness - 2 * root.handleMargin
        readonly property real handlePos: (root.vertical ? height : 0) - (root.reversed ? (root.vertical ? height : -width) : 0) + (root.vertical ? -1 : 1) * (root.reversed ? -1 : 1) * (root.handleThickness / 2 + root.handleMargin + sliderLength * Math.max(0, Math.min(1, root._prog)))

        onPaint: {
            if (!visible) return;

            var ctx = getContext("2d");
            ctx.clearRect(0, 0, width, height);
            ctx.lineCap = "round";
            ctx.lineJoin = "round";

            var lineStart, lineEnd;
            if (root.vertical) {
                lineStart = {
                    x: root.handleThickness / 2,
                    y: handlePos
                };
                lineEnd = {
                    x: width - root.handleThickness / 2,
                    y: handlePos
                };
            } else {
                lineStart = {
                    x: handlePos,
                    y: root.handleThickness / 2
                };
                lineEnd = {
                    x: handlePos,
                    y: height - root.handleThickness / 2
                };
            }

            ctx.beginPath();
            ctx.strokeStyle = root.handleColor;
            ctx.lineWidth = root.handleThickness;
            ctx.moveTo(lineStart.x, lineStart.y);
            ctx.lineTo(lineEnd.x, lineEnd.y);
            ctx.stroke();

            var bigRadius = Math.min(root.radius, root.thickness / 2);
            var smallRadius = Math.min(root.handleThickness / 2, bigRadius);
            ctx.beginPath();
            ctx.fillStyle = root.troughColor;
            if (root.vertical) {
                if (root.reversed) {
                    if (sliderSize - handlePos - root.handleThickness / 2 - root.handleMargin > smallRadius + bigRadius) {} else if (sliderSize - handlePos - root.handleThickness / 2 - root.handleMargin > 2 * smallRadius) {
                        bigRadius = Math.max(0.000001, sliderSize - handlePos - root.handleThickness / 2 - root.handleMargin - smallRadius);
                    } else {
                        bigRadius = Math.max(0.000001, (sliderSize - handlePos - root.handleThickness / 2 - root.handleMargin) / 2);
                        smallRadius = bigRadius;
                    }

                    ctx.arc(root.handleExtension + root.handleThickness / 2 + smallRadius, handlePos + root.handleThickness / 2 + root.handleMargin + smallRadius, smallRadius, Math.PI, Math.PI * 3 / 2);
                    ctx.arc(sliderThickness - root.handleExtension - root.handleThickness / 2 - smallRadius, handlePos + root.handleThickness / 2 + root.handleMargin + smallRadius, smallRadius, Math.PI * 3 / 2, Math.PI * 2);
                    ctx.arc(sliderThickness - root.handleExtension - root.handleThickness / 2 - bigRadius, sliderSize - bigRadius, bigRadius, 0, Math.PI / 2);
                    ctx.arc(root.handleExtension + root.handleThickness / 2 + bigRadius, sliderSize - bigRadius, bigRadius, Math.PI / 2, Math.PI);
                } else {
                    if (handlePos - root.handleThickness / 2 - root.handleMargin > smallRadius + bigRadius) {} else if (handlePos - root.handleThickness / 2 - root.handleMargin > 2 * smallRadius) {
                        bigRadius = Math.max(0.000001, handlePos - root.handleThickness / 2 - root.handleMargin - smallRadius);
                    } else {
                        bigRadius = Math.max(0.000001, (handlePos - root.handleThickness / 2 - root.handleMargin) / 2);
                        smallRadius = bigRadius;
                    }

                    ctx.arc(root.handleExtension + root.handleThickness / 2 + bigRadius, bigRadius, bigRadius, Math.PI, Math.PI * 3 / 2);
                    ctx.arc(sliderThickness - root.handleExtension - root.handleThickness / 2 - bigRadius, bigRadius, bigRadius, Math.PI * 3 / 2, 2 * Math.PI);
                    ctx.arc(sliderThickness - root.handleExtension - root.handleThickness / 2 - smallRadius, handlePos - root.handleThickness / 2 - root.handleMargin - smallRadius, smallRadius, 0, Math.PI / 2);
                    ctx.arc(root.handleExtension + root.handleThickness / 2 + smallRadius, handlePos - root.handleThickness / 2 - root.handleMargin - smallRadius, smallRadius, Math.PI / 2, Math.PI);
                }
            } else {
                if (root.reversed) {
                    if (handlePos - root.handleThickness / 2 - root.handleMargin > smallRadius + bigRadius) {} else if (handlePos - root.handleThickness / 2 - root.handleMargin > 2 * smallRadius) {
                        bigRadius = Math.max(0.000001, handlePos - root.handleThickness / 2 - root.handleMargin - smallRadius);
                    } else {
                        bigRadius = Math.max(0.000001, (handlePos - root.handleThickness / 2 - root.handleMargin) / 2);
                        smallRadius = bigRadius;
                    }

                    ctx.arc(bigRadius, root.handleExtension + root.handleThickness / 2 + bigRadius, bigRadius, Math.PI, Math.PI * 3 / 2);
                    ctx.arc(handlePos - root.handleThickness / 2 - root.handleMargin - smallRadius, root.handleExtension + root.handleThickness / 2 + smallRadius, smallRadius, Math.PI * 3 / 2, Math.PI * 2);
                    ctx.arc(handlePos - root.handleThickness / 2 - root.handleMargin - smallRadius, sliderThickness - root.handleExtension - root.handleThickness / 2 - smallRadius, smallRadius, 0, Math.PI / 2);
                    ctx.arc(bigRadius, sliderThickness - root.handleExtension - root.handleThickness / 2 - bigRadius, bigRadius, Math.PI / 2, Math.PI);
                } else {
                    if (sliderSize - handlePos - root.handleThickness / 2 - root.handleMargin > smallRadius + bigRadius) {} else if (sliderSize - handlePos - root.handleThickness / 2 - root.handleMargin > 2 * smallRadius) {
                        bigRadius = Math.max(0.000001, sliderSize - handlePos - root.handleThickness / 2 - root.handleMargin - smallRadius);
                    } else {
                        bigRadius = Math.max(0.000001, (sliderSize - handlePos - root.handleThickness / 2 - root.handleMargin) / 2);
                        smallRadius = bigRadius;
                    }
                    ctx.arc(handlePos + root.handleThickness / 2 + root.handleMargin + smallRadius, root.handleExtension + root.handleThickness / 2 + smallRadius, smallRadius, Math.PI, Math.PI * 3 / 2);
                    ctx.arc(sliderSize - bigRadius, root.handleExtension + root.handleThickness / 2 + bigRadius, bigRadius, Math.PI * 3 / 2, 2 * Math.PI);
                    ctx.arc(sliderSize - bigRadius, sliderThickness - root.handleExtension - root.handleThickness / 2 - bigRadius, bigRadius, 0, Math.PI / 2);
                    ctx.arc(handlePos + root.handleThickness / 2 + root.handleMargin + smallRadius, sliderThickness - root.handleExtension - root.handleThickness / 2 - smallRadius, smallRadius, Math.PI / 2, Math.PI);
                }
            }
            ctx.fill();

            ctx.beginPath();
            ctx.fillStyle = root.highlightColor;
            bigRadius = Math.min(root.radius, root.thickness / 2);
            smallRadius = Math.min(root.handleThickness / 2, bigRadius);
            if (root.vertical) {
                if (root.reversed) {
                    if (handlePos - root.handleThickness / 2 - root.handleMargin > smallRadius + bigRadius) {} else if (handlePos - root.handleThickness / 2 - root.handleMargin > 2 * smallRadius) {
                        bigRadius = Math.max(0.000001, handlePos - root.handleThickness / 2 - root.handleMargin - smallRadius);
                    } else {
                        bigRadius = Math.max(0.000001, (handlePos - root.handleThickness / 2 - root.handleMargin) / 2);
                        smallRadius = bigRadius;
                    }

                    ctx.arc(root.handleExtension + root.handleThickness / 2 + bigRadius, bigRadius, bigRadius, Math.PI, Math.PI * 3 / 2);
                    ctx.arc(sliderThickness - root.handleExtension - root.handleThickness / 2 - bigRadius, bigRadius, bigRadius, Math.PI * 3 / 2, 2 * Math.PI);
                    ctx.arc(sliderThickness - root.handleExtension - root.handleThickness / 2 - smallRadius, handlePos - root.handleThickness / 2 - root.handleMargin - smallRadius, smallRadius, 0, Math.PI / 2);
                    ctx.arc(root.handleExtension + root.handleThickness / 2 + smallRadius, handlePos - root.handleThickness / 2 - root.handleMargin - smallRadius, smallRadius, Math.PI / 2, Math.PI);
                } else {
                    if (sliderSize - handlePos - root.handleThickness / 2 - root.handleMargin > smallRadius + bigRadius) {} else if (sliderSize - handlePos - root.handleThickness / 2 - root.handleMargin > 2 * smallRadius) {
                        bigRadius = Math.max(0.000001, sliderSize - handlePos - root.handleThickness / 2 - root.handleMargin - smallRadius);
                    } else {
                        bigRadius = Math.max(0.000001, (sliderSize - handlePos - root.handleThickness / 2 - root.handleMargin) / 2);
                        smallRadius = bigRadius;
                    }

                    ctx.arc(root.handleExtension + root.handleThickness / 2 + smallRadius, handlePos + root.handleThickness / 2 + root.handleMargin + smallRadius, smallRadius, Math.PI, Math.PI * 3 / 2);
                    ctx.arc(sliderThickness - root.handleExtension - root.handleThickness / 2 - smallRadius, handlePos + root.handleThickness / 2 + root.handleMargin + smallRadius, smallRadius, Math.PI * 3 / 2, Math.PI * 2);
                    ctx.arc(sliderThickness - root.handleExtension - root.handleThickness / 2 - bigRadius, sliderSize - bigRadius, bigRadius, 0, Math.PI / 2);
                    ctx.arc(root.handleExtension + root.handleThickness / 2 + bigRadius, sliderSize - bigRadius, bigRadius, Math.PI / 2, Math.PI);
                }
            } else {
                if (root.reversed) {
                    if (sliderSize - handlePos - root.handleThickness / 2 - root.handleMargin > smallRadius + bigRadius) {} else if (sliderSize - handlePos - root.handleThickness / 2 - root.handleMargin > 2 * smallRadius) {
                        bigRadius = Math.max(0.000001, sliderSize - handlePos - root.handleThickness / 2 - root.handleMargin - smallRadius);
                    } else {
                        bigRadius = Math.max(0.000001, (sliderSize - handlePos - root.handleThickness / 2 - root.handleMargin) / 2);
                        smallRadius = bigRadius;
                    }
                    ctx.arc(handlePos + root.handleThickness / 2 + root.handleMargin + smallRadius, root.handleExtension + root.handleThickness / 2 + smallRadius, smallRadius, Math.PI, Math.PI * 3 / 2);
                    ctx.arc(sliderSize - bigRadius, root.handleExtension + root.handleThickness / 2 + bigRadius, bigRadius, Math.PI * 3 / 2, 2 * Math.PI);
                    ctx.arc(sliderSize - bigRadius, sliderThickness - root.handleExtension - root.handleThickness / 2 - bigRadius, bigRadius, 0, Math.PI / 2);
                    ctx.arc(handlePos + root.handleThickness / 2 + root.handleMargin + smallRadius, sliderThickness - root.handleExtension - root.handleThickness / 2 - smallRadius, smallRadius, Math.PI / 2, Math.PI);
                } else {
                    if (handlePos - root.handleThickness / 2 - root.handleMargin > smallRadius + bigRadius) {} else if (handlePos - root.handleThickness / 2 - root.handleMargin > 2 * smallRadius) {
                        bigRadius = Math.max(0.000001, handlePos - root.handleThickness / 2 - root.handleMargin - smallRadius);
                    } else {
                        bigRadius = Math.max(0.000001, (handlePos - root.handleThickness / 2 - root.handleMargin) / 2);
                        smallRadius = bigRadius;
                    }

                    ctx.arc(bigRadius, root.handleExtension + root.handleThickness / 2 + bigRadius, bigRadius, Math.PI, Math.PI * 3 / 2);
                    ctx.arc(handlePos - root.handleThickness / 2 - root.handleMargin - smallRadius, root.handleExtension + root.handleThickness / 2 + smallRadius, smallRadius, Math.PI * 3 / 2, Math.PI * 2);
                    ctx.arc(handlePos - root.handleThickness / 2 - root.handleMargin - smallRadius, sliderThickness - root.handleExtension - root.handleThickness / 2 - smallRadius, smallRadius, 0, Math.PI / 2);
                    ctx.arc(bigRadius, sliderThickness - root.handleExtension - root.handleThickness / 2 - bigRadius, bigRadius, Math.PI / 2, Math.PI);
                }
            }
            ctx.fill();
        }
    }
}

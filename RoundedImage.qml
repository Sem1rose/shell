import Quickshell.Io
import QtQuick

Canvas {
    id: canvas

    property string source
    property double radius

    layer.enabled: true
    layer.smooth: true

    onPaint: {
        var ctx = getContext("2d");
        var radius = Math.max(Math.min(Math.min(canvas.width / 2, canvas.radius), canvas.height / 2), 1);

        ctx.clearRect(0, 0, width, height);
        ctx.beginPath();
        ctx.arc(radius, radius, radius, Math.PI, Math.PI * 3 / 2, false);
        // ctx.lineTo(width - radius, 0);
        ctx.arc(width - radius, radius, radius, Math.PI * 3 / 2, Math.PI * 2, false);
        // ctx.lineTo(width, height - radius);
        ctx.arc(width - radius, height - radius, radius, 0, Math.PI / 2, false);
        // ctx.lineTo(radius, height);
        ctx.arc(radius, height - radius, radius, Math.PI / 2, Math.PI, false);
        ctx.closePath();

        ctx.clip();

        if (source !== "")
            ctx.drawImage(source, 0, 0, canvas.width, canvas.height);
    }

    onImageLoaded: {
        requestPaint();
    }

    Component.onCompleted: {
        if (source !== "") {
            canvas.loadImage(canvas.source);
            canvas.requestPaint();
        }
    }

    onSourceChanged: {
        if (source !== "") {
            canvas.loadImage(canvas.source);
            canvas.requestPaint();
        }
    }

    FileView {
        id: sourceWatcher
        path: canvas.source
        preload: false
        watchChanges: true

        onFileChanged: {
            canvas.unloadImage(canvas.source);
            canvas.loadImage(canvas.source);
        }
    }
}

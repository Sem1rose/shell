import Quickshell.Io
import QtQuick
import QtQuick.Effects

Canvas {
    id: canvas

    property string source
    property double radius

    onPaint: {
        var ctx = getContext("2d");
        var radius = Math.max(Math.min(Math.min(canvas.width / 2, canvas.radius), canvas.height / 2), 1);

        ctx.beginPath();
        ctx.arc(radius, radius, radius, Math.PI, Math.PI * 3 / 2, false);
        ctx.lineTo(canvas.width - radius, 0);
        ctx.arc(canvas.width - radius, radius, radius, Math.PI * 3 / 2, Math.PI * 2, false);
        ctx.lineTo(canvas.width, canvas.height - radius);
        ctx.arc(canvas.width - radius, canvas.height - radius, radius, 0, Math.PI / 2, false);
        ctx.lineTo(radius, canvas.height);
        ctx.arc(radius, canvas.height - radius, radius, Math.PI / 2, Math.PI, false);
        ctx.closePath();

        ctx.clip();
        ctx.drawImage(source, 0, 0, canvas.width, canvas.height);
    }

    onImageLoaded: {
        requestPaint();
    }

    Component.onCompleted: {
        loadImage(source);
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

pragma Singleton

import Quickshell

import QtQuick

Singleton {
    id: root

    function changeOpacity(c: color, opacity: real): color {
        return Qt.rgba(c.r, c.g, c.b, Math.min(opacity, 1));
    }
    function modifySaturation(c: color, saturationDelta: real): color {
        var color = Qt.rgba(c.r, c.g, c.b, c.a);
        color.hsvSaturation = Math.min(color.hsvSaturation + saturationDelta, 1);

        return color;
    }
    function modifyValue(c: color, valueDelta: real): color {
        var color = Qt.rgba(c.r, c.g, c.b, c.a);
        color.hsvValue = Math.min(color.hsvValue + valueDelta, 1);

        return color;
    }
    function modifyColor(c: color, saturationDelta, valueDelta, opacity) {
        var color = Qt.rgba(c.r, c.g, c.b, opacity !== null? Math.min(opacity, 1) : c.a);
        if (saturationDelta !== null)
            color = modifySaturation(color, saturationDelta);
        if (valueDelta !== null)
            color = modifyValue(color, valueDelta);

        return color;
    }
}

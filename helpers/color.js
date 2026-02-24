function changeOpacity(c, opacity) {
  return Qt.rgba(c.r, c.g, c.b, Math.min(opacity, 1));
}
function modifySaturation(c, saturationDelta) {
  var color = Qt.rgba(c.r, c.g, c.b, c.a);
  color.hsvSaturation = Math.min(color.hsvSaturation + saturationDelta, 1);

  return color;
}
function modifyValue(c, valueDelta) {
  var color = Qt.rgba(c.r, c.g, c.b, c.a);
  color.hsvValue = Math.min(color.hsvValue + valueDelta, 1);

  return color;
}
function modifyColor(c, saturationDelta, valueDelta, opacity) {
  var color = Qt.rgba(c.r, c.g, c.b, opacity !== null ? Math.min(opacity, 1) : c.a)
  if (saturationDelta !== null)
    color = modifySaturation(color, saturationDelta);
  if (valueDelta !== null)
    color = modifyValue(color, valueDelta);

  return color;
}

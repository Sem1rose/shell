// #version 150
#version 440


layout(location = 0) in vec2 qt_TexCoord0;
layout(location = 0) out vec4 fragColor;
layout(binding = 1) uniform sampler2D iSource;

layout(std140, binding = 0) uniform buf {
    mat4 qt_Matrix;
    float qt_Opacity;

    vec4 targetColor;
};

void main() {
    vec4 pixelColor = texture(iSource, qt_TexCoord0);
    if (pixelColor.a > 0.0) {
        fragColor = vec4(pixelColor.rgb * targetColor.rgb, pixelColor.a);
    } else {
        fragColor = vec4(0.0);
    }
}

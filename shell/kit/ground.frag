#version 440
// The fill of a tile: its corners, the light on it and the one along its top edge. See
// Ground.qml. Compiled by tools/gen-shaders into ground.frag.qsb.
layout(location = 0) in vec2 qt_TexCoord0;
layout(location = 0) out vec4 fragColor;

layout(std140, binding = 0) uniform buf {
    mat4 qt_Matrix;
    float qt_Opacity;
    vec4 corners; // top left, top right, bottom right, bottom left
    vec4 area;    // what the light falls on: x, y, width, height, from this corner
    vec4 light;   // its centre and its reach, in shares of the area
    vec4 near;
    vec4 mid;
    vec4 far;
    vec4 edge;    // along the top
    vec2 size;
    float turn;   // where the mid colour is
};

float inside(vec2 p) {
    vec2 q = p - size / 2.0;
    float r = q.x < 0.0 ? (q.y < 0.0 ? corners.x : corners.w) : (q.y < 0.0 ? corners.y : corners.z);
    vec2 d = abs(q) - size / 2.0 + r;
    float far = min(max(d.x, d.y), 0.0) + length(max(d, vec2(0.0))) - r;
    return clamp(0.5 - far / max(fwidth(p.x), 0.0001), 0.0, 1.0);
}

void main() {
    vec2 p = qt_TexCoord0 * size;
    float at = length(((p - area.xy) / max(area.zw, vec2(1.0)) - light.xy) / light.zw);
    vec3 fill = at < turn ? mix(near.rgb, mid.rgb, at / turn) : mix(mid.rgb, far.rgb, min((at - turn) / (1.0 - turn), 1.0));
    float shape = inside(p);
    fill = mix(fill, edge.rgb, edge.a * shape * (1.0 - inside(p - vec2(0.0, 1.0))));
    // half a step of noise: the colours are so close that their steps would show
    fill += near == far ? 0.0 : (fract(52.9829189 * fract(dot(gl_FragCoord.xy, vec2(0.06711056, 0.00583715)))) - 0.5) / 255.0;
    fragColor = vec4(fill, 1.0) * shape * qt_Opacity;
}

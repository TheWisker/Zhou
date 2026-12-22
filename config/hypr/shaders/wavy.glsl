#version 320 es
precision highp float;
in vec2 v_texcoord;
uniform sampler2D tex;
uniform float time;
out vec4 fragColor;

void main() {
    vec2 uv = v_texcoord;
    float t = mod(time * 3.0, 6.2831853);
    float ampX = 0.018;
    float ampY = 0.006;

    // Fade displacement near window borders to avoid edge smearing
    vec2 edge = smoothstep(vec2(0.0), vec2(0.05), uv) * smoothstep(vec2(1.0), vec2(0.95), uv);
    uv.x += sin(uv.y * 14.0 + t) * ampX * edge.x;
    uv.y += cos(uv.x * 10.0 + t) * ampY * edge.y;

    fragColor = texture(tex, clamp(uv, 0.0, 1.0));
}

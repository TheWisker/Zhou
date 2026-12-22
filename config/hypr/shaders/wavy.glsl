#version 320 es
precision mediump float;
in vec2 v_texcoord;
uniform sampler2D tex;
uniform float time;
out vec4 fragColor;

void main() {
    vec2 uv = v_texcoord;
    float ampX = 0.008;
    float ampY = 0.003;

    // Smooth horizontal + subtle vertical wave; fade displacement near edges to avoid smearing
    vec2 edge = smoothstep(vec2(0.0), vec2(0.04), uv) * smoothstep(vec2(1.0), vec2(0.96), uv);
    uv.x += sin(uv.y * 18.0 + time) * ampX * edge.x;
    uv.y += cos(uv.x * 12.0 + time) * ampY * edge.y;

    fragColor = texture(tex, clamp(uv, 0.0, 1.0));
}

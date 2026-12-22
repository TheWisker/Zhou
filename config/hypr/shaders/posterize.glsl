#version 320 es
precision mediump float;
in vec2 v_texcoord;
uniform sampler2D tex;
out vec4 fragColor;

void main() {
    vec4 src = texture(tex, v_texcoord);
    float a = max(src.a, 1e-5);
    vec3 col = src.rgb / a;

    float levels = 3.0;
    col = clamp((col - 0.5) * 1.15 + 0.5, 0.0, 1.0);
    col = floor(col * levels + 0.5) / levels;

    fragColor = vec4(clamp(col, 0.0, 1.0) * src.a, src.a);
}

#version 320 es
precision mediump float;
in vec2 v_texcoord;
uniform sampler2D tex;
uniform vec2 surface_size;
out vec4 fragColor;

void main() {
    vec2 grid = max(surface_size / 3.0, vec2(160.0, 90.0));
    vec2 uv = (floor(v_texcoord * grid) + 0.5) / grid;
    vec4 src = texture(tex, clamp(uv, 0.0, 1.0));
    fragColor = src;
}

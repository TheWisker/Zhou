#version 320 es
precision mediump float;
in vec2 v_texcoord;
uniform sampler2D tex;
uniform float time;
out vec4 fragColor;

void main() {
    vec2 uv = v_texcoord;
    float amplitude = 0.015;
    float frequency = 15.0;

    // Displace X coordinates based on Y position and time
    uv.x += sin(uv.y * frequency + time) * amplitude;

    // Clamp to prevent out-of-bounds texture fetching
    uv = clamp(uv, 0.0, 1.0);

    fragColor = texture(tex, uv);
}
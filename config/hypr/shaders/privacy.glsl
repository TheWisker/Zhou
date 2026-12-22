#version 320 es
precision mediump float;
in vec2 v_texcoord;
uniform sampler2D tex;
out vec4 fragColor;

void main() {
    // Coarse pixelation + 9-tap box blur so text is completely unreadable
    vec2 uv = (floor(v_texcoord * 48.0) + 0.5) / 48.0;
    vec2 stepUv = vec2(1.0 / 48.0);

    vec4 acc = vec4(0.0);
    for (int x = -1; x <= 1; x++) {
        for (int y = -1; y <= 1; y++) {
            acc += texture(tex, clamp(uv + vec2(float(x), float(y)) * stepUv, 0.0, 1.0));
        }
    }
    acc /= 9.0;

    float a = texture(tex, v_texcoord).a;
    vec3 col = (acc.rgb / max(acc.a, 1e-5)) * 0.65;
    fragColor = vec4(clamp(col, 0.0, 1.0) * a, a);
}

#version 320 es
precision mediump float;
in vec2 v_texcoord;
uniform sampler2D tex;
out vec4 fragColor;

void main() {
    // Smooth 5x5 Gaussian-weighted blur (unreadable text, clean frosted look)
    vec2 stepUv = vec2(0.006, 0.009);
    vec3 acc = vec3(0.0);
    float weightSum = 0.0;

    for (int x = -2; x <= 2; x++) {
        for (int y = -2; y <= 2; y++) {
            float w = exp(-float(x * x + y * y) / 4.5);
            vec4 s = texture(tex, clamp(v_texcoord + vec2(float(x), float(y)) * stepUv, 0.0, 1.0));
            acc += (s.rgb / max(s.a, 1e-5)) * w;
            weightSum += w;
        }
    }

    float a = texture(tex, v_texcoord).a;
    vec3 col = (acc / weightSum) * 0.90;
    fragColor = vec4(clamp(col, 0.0, 1.0) * a, a);
}

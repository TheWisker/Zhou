#version 320 es
precision mediump float;
in vec2 v_texcoord;
uniform sampler2D tex;
out vec4 fragColor;

void main() {
    // Strong 9x9 Gaussian blur (~75-100px radius, smooth frosted look)
    vec2 stepUv = vec2(0.010, 0.014);
    vec3 acc = vec3(0.0);
    float weightSum = 0.0;

    for (int x = -4; x <= 4; x++) {
        for (int y = -4; y <= 4; y++) {
            float w = exp(-float(x * x + y * y) / 10.0);
            vec4 s = texture(tex, clamp(v_texcoord + vec2(float(x), float(y)) * stepUv, 0.0, 1.0));
            acc += (s.rgb / max(s.a, 1e-5)) * w;
            weightSum += w;
        }
    }

    float a = texture(tex, v_texcoord).a;
    vec3 col = (acc / weightSum) * 0.85;
    fragColor = vec4(clamp(col, 0.0, 1.0) * a, a);
}

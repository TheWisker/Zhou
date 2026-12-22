#version 320 es
precision mediump float;
in vec2 v_texcoord;
uniform sampler2D tex;
out vec4 fragColor;

float hash12(vec2 p) {
    vec3 p3 = fract(vec3(p.xyx) * 0.1031);
    p3 += dot(p3, p3.yzx + 33.33);
    return fract((p3.x + p3.y) * p3.z);
}

void main() {
    // Jittered 11x11 Gaussian blur: eliminates grid/stripe artifacts while keeping wide spread
    vec2 stepUv = vec2(0.011, 0.015);
    vec2 jitter = vec2(
        hash12(gl_FragCoord.xy) - 0.5,
        hash12(gl_FragCoord.yx + 17.3) - 0.5
    ) * stepUv;

    vec3 acc = vec3(0.0);
    float weightSum = 0.0;

    for (int x = -5; x <= 5; x++) {
        for (int y = -5; y <= 5; y++) {
            float w = exp(-float(x * x + y * y) / 28.0);
            vec2 sampleUv = clamp(v_texcoord + vec2(float(x), float(y)) * stepUv + jitter, 0.0, 1.0);
            vec4 s = texture(tex, sampleUv);
            acc += (s.rgb / max(s.a, 1e-5)) * w;
            weightSum += w;
        }
    }

    float a = texture(tex, v_texcoord).a;
    vec3 col = (acc / weightSum) * 0.85;
    fragColor = vec4(clamp(col, 0.0, 1.0) * a, a);
}

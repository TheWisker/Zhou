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

// Rotate hue around the luma axis without inverting brightness (keeps dark themes dark)
vec3 hueRotate(vec3 col, float angle) {
    const vec3 k = vec3(0.57735);
    float cosA = cos(angle);
    return col * cosA + cross(k, col) * sin(angle) + k * dot(k, col) * (1.0 - cosA);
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

    // Controlled hue shift (~135 deg) + slight desaturation/tint to obscure recognizable UI colors
    float lum = dot(col, vec3(0.2126, 0.7152, 0.0722));
    col = hueRotate(col, 2.356);
    col = mix(vec3(lum), col, 0.65) * vec3(0.92, 0.96, 1.06);

    fragColor = vec4(clamp(col, 0.0, 1.0) * a, a);
}

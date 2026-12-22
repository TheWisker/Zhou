#version 320 es
precision mediump float;
in vec2 v_texcoord;
uniform sampler2D tex;
out vec4 fragColor;

void main() {
    // Wide 9x9 Gaussian blur (~10-12% window spread) for smooth, unguessable frosted privacy
    vec2 stepUv = vec2(0.024, 0.032);
    vec3 acc = vec3(0.0);
    float weightSum = 0.0;

    for (int x = -4; x <= 4; x++) {
        for (int y = -4; y <= 4; y++) {
            float w = exp(-float(x * x + y * y) / 22.0);
            vec4 s = texture(tex, clamp(v_texcoord + vec2(float(x), float(y)) * stepUv, 0.0, 1.0));
            acc += (s.rgb / max(s.a, 1e-5)) * w;
            weightSum += w;
        }
    }

    float a = texture(tex, v_texcoord).a;
    float frost = (fract(sin(dot(gl_FragCoord.xy, vec2(12.9898, 78.233))) * 43758.5453) - 0.5) * 0.03;
    vec3 col = (acc / weightSum) * 0.85 + frost;
    fragColor = vec4(clamp(col, 0.0, 1.0) * a, a);
}

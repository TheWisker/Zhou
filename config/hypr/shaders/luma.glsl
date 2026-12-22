#version 320 es
precision mediump float;
in vec2 v_texcoord;
uniform sampler2D tex;
out vec4 fragColor;

const float THRESHOLD = 0.70;
const float INTENSITY = 1.25;

void main() {
    vec4 base = texture(tex, v_texcoord);
    vec2 texel = 2.0 / vec2(textureSize(tex, 0));

    vec3 bloom = vec3(0.0);
    float weightSum = 0.0;

    for (int x = -2; x <= 2; x++) {
        for (int y = -2; y <= 2; y++) {
            vec2 sampleUv = clamp(v_texcoord + vec2(float(x), float(y)) * texel, 0.0, 1.0);
            vec3 s = texture(tex, sampleUv).rgb;

            float lum = dot(s, vec3(0.2126, 0.7152, 0.0722));
            float mask = smoothstep(THRESHOLD, 1.0, lum);

            float w = exp(-float(x * x + y * y) / 4.0);
            bloom += s * mask * w;
            weightSum += w;
        }
    }

    bloom /= weightSum;
    fragColor = vec4(clamp(base.rgb + bloom * INTENSITY, 0.0, 1.0), base.a);
}

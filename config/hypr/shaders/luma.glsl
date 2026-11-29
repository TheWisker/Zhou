#version 320 es
precision mediump float;
in vec2 v_texcoord;
uniform sampler2D tex;
out vec4 fragColor;

const float THRESHOLD = 0.75;
const float INTENSITY = 1.4;

void main() {
    vec4 base = texture(tex, v_texcoord);
    vec2 texel = 1.0 / vec2(textureSize(tex, 0));

    vec3 bloom = vec3(0.0);
    float weightSum = 0.0;

    for (int x = -2; x <= 2; x++) {
        for (int y = -2; y <= 2; y++) {
            vec2 offset = vec2(float(x), float(y)) * texel;
            vec3 s = texture(tex, v_texcoord + offset).rgb;

            // Soft knee subtraction isolates high-luminance areas
            vec3 over = max(s - vec3(THRESHOLD), vec3(0.0));

            float w = exp(-float(x * x + y * y) / 4.0);
            bloom += over * w;
            weightSum += w;
        }
    }

    bloom /= weightSum;
    fragColor = vec4(base.rgb + bloom * INTENSITY, base.a);
}
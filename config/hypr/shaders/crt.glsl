#version 320 es
precision mediump float;
in vec2 v_texcoord;
uniform sampler2D tex;
out vec4 fragColor;

void main() {
    vec2 uv = v_texcoord;

    vec2 cc = uv - 0.5;
    vec2 wuv = uv + cc * dot(cc, cc) * 0.18;

    vec2 dx = dFdx(wuv);
    vec2 dy = dFdy(wuv);

    // Replaced if/return with a multiplier to avoid thread divergence
    float boundsMask = (any(lessThan(wuv, vec2(0.0))) || any(greaterThan(wuv, vec2(1.0)))) ? 0.0 : 1.0;

    vec3 col = 0.25 * (
        texture(tex, wuv + 0.25 * dx + 0.25 * dy).rgb +
        texture(tex, wuv - 0.25 * dx + 0.25 * dy).rgb +
        texture(tex, wuv + 0.25 * dx - 0.25 * dy).rgb +
        texture(tex, wuv - 0.25 * dx - 0.25 * dy).rgb
    );

    float H = 1.0 / max(fwidth(uv.y), 1e-6);
    float scan = 0.85 + 0.15 * sin(wuv.y * H * 0.7);

    float ph = mod(gl_FragCoord.x, 3.0);
    vec3 mask = vec3(0.8);
    if (ph < 1.0) {
        mask.r = 1.0;
    } else if (ph < 2.0) {
        mask.g = 1.0;
    } else {
        mask.b = 1.0;
    }

    float vig = smoothstep(0.95, 0.4, length(cc));
    col *= scan * mask * mix(0.7, 1.0, vig);

    fragColor = vec4(col * 1.3 * boundsMask, 1.0);
}
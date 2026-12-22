#version 320 es
precision mediump float;
in vec2 v_texcoord;
uniform sampler2D tex;
out vec4 fragColor;

void main() {
    vec2 uv = v_texcoord;
    vec2 cc = uv - 0.5;

    // Subtle edge-pinned CRT curvature (bulges center slightly without pulling corners away from the window border)
    float k = 0.08;
    vec2 wuv = 0.5 + cc * (1.0 + k * (dot(cc, cc) - 0.25));
    wuv = clamp(wuv, 0.0, 1.0);

    vec4 base = texture(tex, wuv);
    vec2 dx = dFdx(wuv);
    vec2 dy = dFdy(wuv);

    vec3 col = 0.25 * (
        texture(tex, clamp(wuv + 0.25 * dx + 0.25 * dy, 0.0, 1.0)).rgb +
        texture(tex, clamp(wuv - 0.25 * dx + 0.25 * dy, 0.0, 1.0)).rgb +
        texture(tex, clamp(wuv + 0.25 * dx - 0.25 * dy, 0.0, 1.0)).rgb +
        texture(tex, clamp(wuv - 0.25 * dx - 0.25 * dy, 0.0, 1.0)).rgb
    );

    // Pixel-aligned scanlines (no moire)
    float scan = 0.90 + 0.10 * sin(gl_FragCoord.y * 3.14159265);

    // Subtle RGB phosphor aperture grille
    float ph = mod(gl_FragCoord.x, 3.0);
    vec3 mask = vec3(0.90);
    if (ph < 1.0) {
        mask.r = 1.0;
    } else if (ph < 2.0) {
        mask.g = 1.0;
    } else {
        mask.b = 1.0;
    }

    // Soft edge vignette that blends naturally into the window border
    float vig = smoothstep(0.85, 0.35, length(cc));
    col *= scan * mask * mix(0.82, 1.0, vig);

    fragColor = vec4(clamp(col * 1.15, 0.0, 1.0), base.a);
}

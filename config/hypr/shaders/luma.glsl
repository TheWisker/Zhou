#version 320 es
precision mediump float;
in vec2 v_texcoord;
uniform sampler2D tex;
out vec4 fragColor;

void main() {
    vec4 base = texture(tex, v_texcoord);
    vec3 col = base.rgb;

    // Perceptual luminance
    float lum = dot(col, vec3(0.2126, 0.7152, 0.0722));

    // Subtle vibrance boost (enhances muted colors without clipping saturated ones)
    float maxC = max(col.r, max(col.g, col.b));
    float minC = min(col.r, min(col.g, col.b));
    float sat = maxC - minC;
    float vibrance = 0.35 * (1.0 - sat);
    col = mix(vec3(lum), col, 1.0 + vibrance);

    // Subtle cinematic split-tone: cool indigo shadows, warm golden highlights
    vec3 shadowTint = vec3(0.95, 0.97, 1.06);
    vec3 highTint   = vec3(1.05, 1.01, 0.95);
    col *= mix(shadowTint, highTint, smoothstep(0.15, 0.85, lum));

    // Crisp S-curve micro-contrast + gentle highlight lift
    vec3 contrasted = col * col * (3.0 - 2.0 * col);
    col = mix(col, contrasted, 0.22);

    fragColor = vec4(clamp(col, 0.0, 1.0), base.a);
}

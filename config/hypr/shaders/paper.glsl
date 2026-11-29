#version 320 es
precision mediump float;
in vec2 v_texcoord;
uniform sampler2D tex;
out vec4 fragColor;

void main() {
    vec4 c = texture(tex, v_texcoord);

    // Dark Monokai Pro colors (Inverted for dark mode setup)
    const vec3 paper = vec3(0.165, 0.157, 0.153); // Monokai Charcoal (Deep Dark Background)
    const vec3 ink = vec3(0.961, 0.949, 0.914);   // Monokai Cream (Warm Off-White Text)

    // 1. Convert completely to grayscale (perceived luminance)
    float lum = dot(c.rgb, vec3(0.2126, 0.7152, 0.0722));

    // 2. Map the value: Pure white (1.0) gets the Cream, pure black (0.0) gets the Charcoal
    vec3 outColor = mix(paper, ink, lum);

    fragColor = vec4(outColor, c.a);
}


FIX LUMA WAVY AND IMPROVE CRT, FIX COLORS.LUA AND FINISH RULES.LUA AND ANIMATIONS.LUA. Also could use a shader to show open group.

Use my arrow icons in hyprlock. Finish matugen colors for things.

Test portal and other related things.

Add font package (clock hour font) PKGBUILD to our repo.

add keybind to toggle opacity for current window.
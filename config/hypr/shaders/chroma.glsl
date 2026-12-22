#version 320 es
precision mediump float;
in vec2 v_texcoord;
uniform sampler2D tex;
out vec4 fragColor;

void main() {
    vec2 cc = v_texcoord - 0.5;
    float dist = length(cc);
    vec2 offset = cc * dist * 0.008;

    float r = texture(tex, clamp(v_texcoord + offset, 0.0, 1.0)).r;
    vec4  g = texture(tex, v_texcoord);
    float b = texture(tex, clamp(v_texcoord - offset, 0.0, 1.0)).b;

    fragColor = vec4(r, g.g, b, g.a);
}

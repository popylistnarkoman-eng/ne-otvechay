shader_type canvas_item;

uniform float scanline_strength : hint_range(0.0, 1.0) = 0.16;
uniform float noise_strength : hint_range(0.0, 1.0) = 0.035;
uniform float vignette_strength : hint_range(0.0, 1.0) = 0.48;

float hash(vec2 p) {
    return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);
}

void fragment() {
    vec4 col = texture(TEXTURE, UV);
    float scan = sin(UV.y * 900.0) * 0.5 + 0.5;
    float noise = hash(floor(UV * vec2(900.0, 500.0)) + TIME);
    vec2 centered = UV * 2.0 - 1.0;
    float vignette = smoothstep(1.35, 0.2, length(centered));
    col.rgb *= 1.0 - scan * scanline_strength * 0.18;
    col.rgb += (noise - 0.5) * noise_strength;
    col.rgb *= mix(1.0 - vignette_strength, 1.0, vignette);
    COLOR = col;
}

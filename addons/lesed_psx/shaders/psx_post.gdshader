// LESED PSX post-process (canvas_item). Put it on the TextureRect / SubViewportContainer that shows
// the low-res 3D view: 15-bit colour with ordered dithering, optional scanlines.
shader_type canvas_item;

uniform float color_levels = 32.0;          // 32 = PS1 15-bit colour
uniform float dither_strength : hint_range(0.0, 2.0) = 1.0;
uniform vec2 resolution = vec2(320.0, 180.0); // size of the low-res view
uniform float scanlines : hint_range(0.0, 1.0) = 0.0;

const float BAYER[16] = float[16](0.0, 8.0, 2.0, 10.0, 12.0, 4.0, 14.0, 6.0, 3.0, 11.0, 1.0, 9.0, 15.0, 7.0, 13.0, 5.0);

void fragment() {
	vec3 c = texture(TEXTURE, UV).rgb;
	ivec2 p = ivec2(floor(UV * resolution));
	float b = BAYER[(p.y % 4) * 4 + (p.x % 4)] / 16.0 - 0.5;
	c += b * dither_strength / color_levels;
	c = floor(c * color_levels + 0.5) / color_levels;
	c *= 1.0 - scanlines * step(0.5, fract(UV.y * resolution.y * 0.5));
	COLOR = vec4(clamp(c, 0.0, 1.0), 1.0);
}

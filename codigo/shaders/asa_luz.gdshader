shader_type spatial;
render_mode blend_mix, unshaded, cull_disabled, depth_draw_never, shadows_disabled;
uniform vec3 ink : source_color = vec3(0.6, 0.9, 1.0);
uniform float dark = 0.0;
void fragment() {
	// UV.x corre da raiz a ponta; UV.y atravessa a pena.
	float edge = abs(UV.y - 0.5) * 2.0;
	float line = smoothstep(0.75, 1.0, edge);
	float flow = 0.6 + 0.4 * sin(UV.x * 16.0 - TIME * 7.0 + COLOR.r * 9.0);
	float a = mix(0.30 * flow, 0.78, dark) * (1.0 - UV.x * 0.55) + line * 0.75;
	vec3 c = mix(ink * (0.9 + 0.5 * flow), ink * 0.16, dark * (1.0 - line));
	ALBEDO = c * (1.0 + line * 1.2);
	ALPHA = clamp(a, 0.0, 1.0) * smoothstep(0.0, 0.08, UV.x);
}

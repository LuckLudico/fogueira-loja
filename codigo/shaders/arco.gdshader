shader_type spatial;
render_mode blend_add, unshaded, cull_disabled, depth_draw_never, shadows_disabled;
uniform vec3 ink : source_color = vec3(0.6, 0.9, 1.0);
uniform float go = 0.0;
void fragment() {
	// A cabeca do corte passa primeiro; a cauda some atras dela.
	float head = go * 1.7;
	float x = smoothstep(head, head - 0.05, UV.x) * smoothstep(head - 0.95, head - 0.15, UV.x);
	float e = pow(1.0 - UV.y, 1.6);
	ALBEDO = mix(ink, vec3(1.0), pow(1.0 - UV.y, 7.0)) * x * e * 2.0 * smoothstep(1.0, 0.7, go);
}

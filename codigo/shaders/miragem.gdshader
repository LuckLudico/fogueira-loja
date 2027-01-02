shader_type spatial;
// Copia de luz da 2B: linhas de varredura e falhas.
render_mode blend_add, unshaded, cull_back, depth_draw_opaque, shadows_disabled;
varying vec3 w;
void vertex() {
	w = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	float s = step(0.965, fract(sin(floor(w.y * 14.0) * 12.9 + floor(TIME * 9.0) * 78.2) * 43758.5));
	VERTEX.x += s * 0.05;
}
void fragment() {
	float fr = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 1.6);
	float l = 0.65 + 0.35 * sin(w.y * 150.0 - TIME * 12.0);
	ALBEDO = mix(vec3(0.10, 0.42, 0.75), vec3(0.75, 0.97, 1.0), fr) * (0.22 + fr * 1.1) * l;
}

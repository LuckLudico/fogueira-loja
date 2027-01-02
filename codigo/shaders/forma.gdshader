shader_type spatial;
// Camada por cima do corpo nas formas finais: borda acesa que sobe em ondas.
render_mode blend_add, unshaded, depth_draw_never, shadows_disabled;
uniform vec3 ink : source_color = vec3(1.0);
uniform float solid = 0.0;
varying vec3 w;
void vertex() { w = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; VERTEX += NORMAL * 0.006; }
void fragment() {
	float fr = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 2.4);
	float band = smoothstep(0.82, 1.0, sin(w.y * 7.0 - TIME * 6.0));
	float a = fr * 1.1 + band * 0.22 + solid * 0.42;
	ALBEDO = ink * a * (0.9 + 0.1 * sin(TIME * 13.0));
}

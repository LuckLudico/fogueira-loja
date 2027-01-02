shader_type spatial;
// Sombra Gemea: vulto quase preto com a borda roxa, que se desfaz nas pontas.
render_mode unshaded, shadows_disabled;
instance uniform float flash = 0.0; instance uniform float melt = 0.0; instance uniform float cry = 0.0; instance uniform float gild = 0.0; instance uniform float gore = 0.0; instance uniform float runes = 0.0;
varying vec3 w;
float h(vec3 p) { return fract(sin(dot(p, vec3(12.98, 78.23, 37.7))) * 43758.54); }
void vertex() { w = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }
void fragment() {
	float fr = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 2.0);
	vec3 c = floor(w * 42.0 + vec3(0.0, -TIME * 7.0, 0.0));
	if (h(c) > 0.80 + 0.12 * sin(w.y * 4.0 + TIME * 2.0) || melt > 0.5) discard;
	ALBEDO = mix(vec3(0.006, 0.003, 0.012), vec3(0.62, 0.22, 1.0), fr * 0.9);
}

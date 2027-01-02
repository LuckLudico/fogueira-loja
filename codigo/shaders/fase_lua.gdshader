shader_type spatial;
// Luazinha no ombro: 0 nova, 1 crescente, 2 cheia, 3 minguante.
render_mode unshaded, shadows_disabled;
uniform float fase = 0.0;
float h(vec2 p) { return fract(sin(dot(p, vec2(12.98, 78.23))) * 43758.54); }
float n(vec2 p) { vec2 i = floor(p), f = fract(p); f = f * f * (3.0 - 2.0 * f); return mix(mix(h(i), h(i + vec2(1, 0)), f.x), mix(h(i + vec2(0, 1)), h(i + vec2(1, 1)), f.x), f.y); }
void fragment() {
	// A luz da volta em torno de quem olha.
	float a = fase / 4.0 * 6.28318;
	vec3 sol = vec3(sin(a), 0.15, -cos(a));
	float l = smoothstep(-0.05, 0.18, dot(NORMAL, normalize(sol)));
	float m = 0.72 + 0.28 * n(UV * vec2(18.0, 9.0)) - 0.25 * smoothstep(0.55, 0.75, n(UV * vec2(7.0, 4.0)));
	float fr = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 2.5);
	ALBEDO = mix(vec3(0.03, 0.035, 0.07), vec3(1.25, 1.30, 1.45) * m, l) + vec3(0.25, 0.32, 0.55) * fr;
}

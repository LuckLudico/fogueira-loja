shader_type spatial;
render_mode unshaded, blend_mix, depth_draw_never, shadows_disabled;
// Rachaduras que correm pela estatua antes de a gargula acordar.
uniform float vai = 0.0; uniform vec3 centro = vec3(0.0, 1.2, 0.0);
varying vec3 lp;
vec3 h33(vec3 p) { p = fract(p * vec3(0.1031, 0.1030, 0.0973)); p += dot(p, p.yxz + 33.33); return fract((p.xxy + p.yxx) * p.zyx); }
void vertex() { lp = VERTEX; }
void fragment() {
	vec3 p = lp * 3.4; p += (h33(floor(lp * 19.0)) - 0.5) * 0.10; vec3 i = floor(p), f = fract(p); float a = 9.0, b = 9.0;
	for (int x = -1; x <= 1; x++) for (int y = -1; y <= 1; y++) for (int z = -1; z <= 1; z++) {
		vec3 g = vec3(float(x), float(y), float(z)); float d = length(g + h33(i + g) - f);
		if (d < a) { b = a; a = d; } else if (d < b) b = d;
	}
	float chega = smoothstep(0.0, 0.25, vai * 2.3 - length(lp - centro));
	float risco = 1.0 - smoothstep(0.010, 0.022 + 0.05 * vai, b - a);
	float brilho = smoothstep(0.55, 1.0, vai);
	ALBEDO = mix(vec3(0.015), vec3(1.6, 0.16, 0.05), brilho * (1.0 - smoothstep(0.0, 0.03, b - a)));
	ALPHA = risco * chega * 0.95;
}

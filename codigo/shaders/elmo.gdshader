shader_type spatial;
render_mode cull_disabled;
// Capacete da Crianca da Lua: ferro negro granulado, nervuras claras como as da armadura e brasa no sulco da crista.
uniform sampler2D blot : repeat_enable, filter_linear_mipmap;
instance uniform float flash = 0.0; instance uniform float melt = 0.0; instance uniform float cry = 0.0; instance uniform float gild = 0.0;
varying vec3 lp; varying vec3 ln;
void vertex() { lp = VERTEX; ln = NORMAL; }
float tri(float s) { vec3 w = pow(abs(ln), vec3(4.0)); w /= w.x + w.y + w.z; return texture(blot, lp.zy * s).r * w.x + texture(blot, lp.xz * s).r * w.y + texture(blot, lp.xy * s).r * w.z; }
void fragment() {
	float rib = COLOR.r, ao = clamp(COLOR.g / 0.6, 0.35, 1.15), ember = COLOR.b;
	float big = tri(3.0), grain = tri(33.0), fine = tri(74.0);
	// Mesmo ferro da armadura: quase preto, graudo fino, com um fundo de vinho.
	vec3 plate = mix(vec3(0.016, 0.011, 0.016), vec3(0.085, 0.056, 0.072), clamp(grain * 0.55 + fine * 0.75 - 0.22, 0.0, 1.0)) * (0.55 + 0.9 * big);
	vec3 edge = mix(vec3(0.105, 0.070, 0.090), vec3(0.330, 0.245, 0.295), clamp(grain * 0.8 + fine * 0.6 - 0.2, 0.0, 1.0));
	ALBEDO = mix(plate, edge, smoothstep(0.10, 0.95, rib)) * ao;
	ROUGHNESS = clamp(0.30 + 0.34 * big + 0.15 * fine, 0.2, 0.8);
	if (gild > 0.5) {
		float v = clamp(dot(ALBEDO, vec3(1.5)) + 0.08, 0.0, 1.0);
		ALBEDO = gild < 1.5 ? mix(vec3(0.16, 0.065, 0.008), vec3(1.0, 0.62, 0.17), v) : (gild < 2.5 ? mix(vec3(0.10, 0.12, 0.17), vec3(0.88, 0.93, 1.0), v) : gild > 3.5 ? mix(vec3(0.50, 0.54, 0.62), vec3(0.98, 0.99, 1.0), v) : ALBEDO * vec3(0.9, 0.45, 0.42));
	}
	if (!FRONT_FACING) { ALBEDO = vec3(0.004); NORMAL = -NORMAL; ROUGHNESS = 1.0; }
	float fr = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 3.2);
	EMISSION = (FRONT_FACING ? 1.0 : 0.0) * smoothstep(0.30, 0.75, fr) * vec3(0.075, 0.080, 0.115) + vec3(1.0, 0.85, 0.7) * flash * 1.2;
	if (ember > 0.5) { ALBEDO = vec3(0.0); EMISSION = mix(vec3(0.95, 0.012, 0.022), vec3(2.6, 0.16, 0.09), cry) * (1.15 + 0.35 * sin(TIME * 2.6)); }
	// No dominio o sangue desce das fendas pela viseira.
	if (cry > 0.001 && ember < 0.5 && lp.z > 0.02 && FRONT_FACING) {
		float x = abs(lp.x), y = 1.798 - lp.y, t = 0.0;
		for (int i = 0; i < 3; i++) { float k = float(i), cx = 0.018 + 0.013 * k + 0.002 * sin(lp.y * 160.0 + k * 3.0); t = max(t, smoothstep(0.0030, 0.0014, abs(x - cx)) * step(0.0, y + 0.010 * k) * smoothstep((0.085 - 0.018 * k) * cry, (0.075 - 0.018 * k) * cry, y)); }
		ALBEDO = mix(ALBEDO, vec3(0.30, 0.003, 0.006), t); ROUGHNESS = mix(ROUGHNESS, 0.12, t); EMISSION += vec3(0.30, 0.004, 0.006) * t;
	}
	if (melt > 0.0) { float n = tri(9.0) * 0.6 + grain * 0.4; if (n < melt * 1.05) discard; EMISSION *= smoothstep(melt, melt + 0.2, n); }
}
void light() {
	float d = dot(NORMAL, LIGHT) * mix(1.0, ATTENUATION, LIGHT_IS_DIRECTIONAL ? 1.0 : 0.0);
	float b = 0.55 * smoothstep(-0.08, 0.10, d) + 0.45 * smoothstep(0.40, 0.62, d);
	DIFFUSE_LIGHT += b * (LIGHT_IS_DIRECTIONAL ? 1.0 : ATTENUATION) * LIGHT_COLOR / PI;
	float s = pow(max(dot(NORMAL, normalize(LIGHT + VIEW + vec3(1e-5))), 0.0), mix(120.0, 16.0, ROUGHNESS));
	SPECULAR_LIGHT += (smoothstep(0.30, 0.55, s) * 0.55 + s * 0.35) * (1.0 - ROUGHNESS * 0.7) * ATTENUATION * LIGHT_COLOR / PI;
}

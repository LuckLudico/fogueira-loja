shader_type spatial;
render_mode cull_back;
// Crianca da Lua: ferro negro gravado com fios de prata; cabeca lisa e preta. No dominio os olhos abrem e choram sangue.
uniform sampler2D cor : source_color, filter_linear_mipmap_anisotropic;
uniform sampler2D rel : hint_normal, filter_linear_mipmap_anisotropic;
uniform sampler2D mapa : filter_linear_mipmap_anisotropic;
instance uniform float flash = 0.0; instance uniform float melt = 0.0; instance uniform float cry = 0.0;
instance uniform float gild = 0.0; // armadura: 1 ouro, 2 prata, 3 ferro do carrasco, 4 escama branca
varying float head; varying float front; varying float iron;
float h2(vec2 p) { return fract(sin(dot(p, vec2(12.98, 78.23))) * 43758.54); }
float n2(vec2 p) { vec2 i = floor(p), f = fract(p); f = f * f * (3.0 - 2.0 * f); return mix(mix(h2(i), h2(i + vec2(1, 0)), f.x), mix(h2(i + vec2(0, 1)), h2(i + vec2(1, 1)), f.x), f.y); }
void vertex() { head = COLOR.r; front = 1.0 - COLOR.g; }
void fragment() {
	vec3 c = texture(cor, UV).rgb; vec4 m = texture(mapa, UV);
	float g = dot(c, vec3(0.3, 0.6, 0.1));
	// Os fios claros da gravura viram prata de lua; o resto continua ferro escuro.
	float thread = smoothstep(0.045, 0.16, g);
	vec3 arm = mix(c * 1.75 + vec3(0.006, 0.006, 0.010), vec3(0.42, 0.43, 0.52) * (0.55 + g * 1.6), thread * 0.62);
	float shine = 0.0;
	if (gild > 0.5) {
		float v = 0.16 + g * 3.2 + thread * 0.35;
		if (gild < 1.5) { arm = mix(vec3(0.30, 0.13, 0.018), vec3(1.0, 0.66, 0.20), smoothstep(0.1, 0.75, v)) * (0.35 + 0.75 * v); shine = 1.0; }
		else if (gild < 2.5) { arm = mix(vec3(0.15, 0.18, 0.25), vec3(0.86, 0.92, 1.0), smoothstep(0.1, 0.8, v)) * (0.35 + 0.7 * v); shine = 1.0; }
		else if (gild > 3.5) { vec2 e = UV * vec2(95.0, 95.0); e.x += 0.5 * mod(floor(e.y), 2.0); float s = length((fract(e) - vec2(0.5, 0.15)) * vec2(1.0, 0.9)); arm = mix(vec3(0.62, 0.66, 0.74), vec3(0.97, 0.98, 1.0), smoothstep(0.1, 0.7, v)) * (0.62 + 0.38 * smoothstep(0.62, 0.30, s)); shine = 0.55; }
		else { arm = c * 0.55 + vec3(0.010, 0.006, 0.007); arm = mix(arm, vec3(0.42, 0.015, 0.012), thread * 0.9); shine = 0.25; }
	}
	float hd = smoothstep(0.35, 0.65, head);
	ALBEDO = mix(arm, vec3(0.0035, 0.003, 0.005), hd);
	NORMAL_MAP = texture(rel, UV).rgb; NORMAL_MAP_DEPTH = mix(1.0, 0.2, hd);
	ROUGHNESS = mix(clamp(m.r * mix(0.85, 0.55, shine), 0.18, 0.9), 0.42, hd); iron = 1.0 - hd;
	float fr = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 3.2);
	EMISSION = smoothstep(0.30, 0.75, fr) * mix(vec3(0.075, 0.080, 0.115), vec3(0.020, 0.018, 0.030), hd) + vec3(1.0, 0.85, 0.7) * flash * 1.2;
	if (cry > 0.001 && hd > 0.2) {
		// Rosto em metros: x para o lado, y a partir da altura dos olhos.
		vec2 p = vec2(abs(UV2.x), UV2.y - 0.112); float side = sign(UV2.x);
		float face = smoothstep(0.10, 0.35, front) * hd;
		// Fenda inclinada, com a ponta de fora mais alta.
		vec2 q = p - vec2(0.030, 0.0); q.y -= q.x * 0.30; float u = clamp(1.0 - pow(abs(q.x) / 0.0185, 2.0), 0.0, 1.0);
		float open = 0.0068 * u * cry * (0.94 + 0.06 * sin(TIME * 5.0)); float eye = smoothstep(open, open - 0.0016, abs(q.y)) * step(0.01, u);
		float halo = exp(-dot(q * vec2(34.0, 62.0), q * vec2(34.0, 62.0)));
		// Dois fios por olho: descem tortos, engrossam na gota da ponta e continuam correndo.
		float tears = 0.0, wet = 0.0;
		for (int i = 0; i < 2; i++) {
			float k = float(i); float cx = 0.026 + 0.012 * k + (n2(vec2(p.y * 60.0 + k * 9.0, side + 3.0)) - 0.5) * 0.006;
			float y = -p.y - 0.002; float len = (0.085 - 0.03 * k) * smoothstep(0.15, 1.0, cry);
			float w = 0.0024 + 0.0016 * n2(vec2(y * 90.0 - TIME * 1.6, k * 5.0 + side)) + 0.0022 * smoothstep(len - 0.012, len - 0.004, y);
			float s = smoothstep(w, w * 0.45, abs(p.x - cx)) * step(0.0, y) * smoothstep(len, len - 0.006, y);
			tears = max(tears, s); wet = max(wet, s * smoothstep(0.72, 0.95, n2(vec2(k * 3.0 + side, y * 46.0 - TIME * 2.6))));
		}
		vec3 blood = vec3(0.52, 0.006, 0.012); ALBEDO = mix(ALBEDO, blood * 0.55, tears * face); ROUGHNESS = mix(ROUGHNESS, 0.12, tears * face);
		EMISSION += face * (vec3(3.4, 0.16, 0.08) * eye + vec3(1.0, 0.5, 0.35) * 1.6 * smoothstep(0.45, 1.0, eye * u) * 0.6 + vec3(0.42, 0.010, 0.012) * halo * cry * (1.0 - eye) + blood * tears * 0.42 + vec3(0.8, 0.10, 0.09) * wet);
	}
	if (melt > 0.0) { float n = n2(UV * 34.0) * 0.6 + n2(UV * 110.0) * 0.4; if (n < melt * 1.05) discard; EMISSION = mix(vec3(0.0), EMISSION, smoothstep(melt, melt + 0.2, n)); ALBEDO *= smoothstep(melt, melt + 0.25, n); }
}
void light() {
	float d = dot(NORMAL, LIGHT) * mix(1.0, ATTENUATION, LIGHT_IS_DIRECTIONAL ? 1.0 : 0.0);
	float b = 0.55 * smoothstep(-0.08, 0.10, d) + 0.45 * smoothstep(0.40, 0.62, d);
	DIFFUSE_LIGHT += b * (LIGHT_IS_DIRECTIONAL ? 1.0 : ATTENUATION) * LIGHT_COLOR / PI;
	float h = max(dot(NORMAL, normalize(LIGHT + VIEW + vec3(1e-5))), 0.0); float s = pow(h, mix(120.0, 16.0, ROUGHNESS));
	SPECULAR_LIGHT += (smoothstep(0.30, 0.55, s) * 0.55 + s * 0.35) * (1.0 - ROUGHNESS * 0.7) * mix(0.35, 1.0, iron) * ATTENUATION * LIGHT_COLOR / PI;
}

shader_type spatial;
render_mode unshaded, blend_premul_alpha, cull_disabled, depth_draw_never, shadows_disabled;
// Vida dos itens: uma malha so (24 graos, 6 fitas e 1 disco) que cada item usa do seu jeito. Tudo anda aqui, sem conta no processador.
uniform sampler2D blot : repeat_enable, filter_linear_mipmap;
uniform int modo = 0; uniform vec3 b0 = vec3(-0.1); uniform vec3 bs = vec3(0.2); uniform vec3 ponto = vec3(0.5); uniform vec3 fim = vec3(0.5, 1.0, 0.5);
uniform float raio = 0.3; uniform float ligeiro = 1.0; uniform float porte = 1.0; uniform int forma = 0; uniform int graos = 16; uniform int fitas = 0;
uniform vec3 cor_a : source_color = vec3(1.0); uniform vec3 cor_b : source_color = vec3(1.0);
varying flat vec2 quem; varying float vida; varying vec3 tinta;
float hh(float n) { return fract(sin(n * 127.1) * 43758.5453); }
vec3 onde(vec3 f) { return b0 + f * bs; }
vec3 curva(float i, float s, float L, float t) {
	float f = hh(i + 3.0); vec3 a = onde(ponto), b = onde(fim);
	if (modo == 2) { vec3 o = mix(a, b, 0.25 + i * 0.13); return o + vec3(sin(s * 11.0 - t * 5.0 + i) * 0.055 * s, s * (0.40 + 0.20 * f), cos(s * 8.0 - t * 3.7 + i * 2.0) * 0.05 * s + 0.10 * s) * L; }
	if (modo == 5) { vec3 c = onde(vec3(0.44, 0.45, 0.5)); return i < 0.5 ? mix(a, c, s) : mix(c, onde(vec3(1.25, 0.95 - (i - 1.0) * 0.21, 0.5)), s); }
	if (modo == 6) { vec3 e = normalize(b - a), l = normalize(cross(e, vec3(0.0, 0.0, 1.0))); return mix(a, b, 0.86 + sin(t * 1.9) * 0.03) + (l * (s - 0.5) + e * (s - 0.5) * sin(t * 1.9) * 0.5) * raio * L * 1.7; }
	if (modo == 7) { float g = s * 9.0 - t * 2.4 + i * 3.1416; return mix(a, b, s) + vec3(cos(g), 0.0, sin(g)) * raio * L * (0.35 + 0.65 * sin(s * 3.1416)); }
	if (modo == 8) { float k = (i + 1.0) / 6.0, lado = mod(i, 2.0) * 2.0 - 1.0; return mix(a, b, s) + vec3(0.0, -k * 0.85, lado * k * 0.45) * L * sin(s * 3.1416) * raio * 1.6 + vec3((s - 0.5) * k * L * 0.35 * sin(s * 3.1416), 0.0, 0.0); }
	if (modo == 10) { vec3 o = a + (b - a) * (i - 1.0); return o + vec3(sin(s * 6.0 - t * 1.3 + i * 2.0) * 0.09 * s, s * (0.55 + 0.25 * f), cos(s * 5.0 - t * 1.1 + i) * 0.08 * s) * L * raio; }
	if (modo == 11) { float q = floor(t * 13.0 + i * 3.7); float g = hh(q + i * 9.0) * 6.283, h = hh(q * 1.7 + i) * 2.0 - 1.0; vec3 d = normalize(vec3(cos(g), h, sin(g)));
		vec3 p = mix(a, b, hh(q * 2.3 + i)) + mix(d * 0.25, d, s) * raio * L; float k = floor(s * 9.0); vec3 r = vec3(hh(k + q), hh(k * 3.1 + q), hh(k * 5.3 + q)) - 0.5; return p + r * raio * L * 0.42 * sin(s * 3.1416); }
	return a;
}
void vertex() {
	mat4 inv = inverse(MODELVIEW_MATRIX); vec3 rt = normalize(inv[0].xyz), up = normalize(inv[1].xyz), cam = inv[3].xyz;
	float L = max(bs.x, max(bs.y, bs.z)), tipo = UV2.y, i = UV2.x, t = TIME * ligeiro; quem = vec2(i, tipo); vida = 1.0; tinta = vec3(1.0);
	vec2 c = UV - 0.5; vec3 a = onde(ponto), b = onde(fim);
	if (tipo < 0.5) {
		float f = hh(i), g = hh(i + 40.0), e = hh(i + 80.0), u = fract(t * (0.22 + 0.16 * f) + g), tam = 0.032 * (0.55 + 0.9 * e) * porte; vec3 p = a, dir = up; vida = smoothstep(0.0, 0.18, u) * (1.0 - smoothstep(0.55, 1.0, u));
		if (modo == 1) { float q = 1.0 - u, w = g * 6.283 + u * u * 9.0; p = a + vec3(cos(w) * q, q * q * (0.25 + 0.5 * f), sin(w) * q) * L * raio; tam *= 0.4 + q; }
		else if (modo == 6) { vec3 x = normalize(b - a); p = mix(a, b, u * 0.84) + cross(x, vec3(0.0, 0.0, 1.0)) * (f - 0.5 + 0.12 * sin(t * 4.0 + i)) * raio * L + vec3(0.0, 0.0, (e - 0.2) * raio * L * 0.6); }
		else if (modo == 7) { float w = -t * 1.6 + g * 6.283 + u * 7.0; p = mix(a, b, u) + vec3(cos(w), 0.0, sin(w)) * raio * L * (0.6 + 0.7 * f); dir = normalize(vec3(-sin(w), -0.6, cos(w))); }
		else if (modo == 8) { float k = floor(f * float(fitas)); u = fract(t * (0.25 + 0.2 * e) + g); p = curva(k, u, L, t); dir = normalize(curva(k, u + 0.03, L, t) - p); vida = sin(u * 3.1416); }
		else if (modo == 9) { p = mix(a, b, e) + vec3(sin(t * 2.3 + i * 4.0) * 0.06 + (f - 0.5) * raio * 2.0, u * 0.62, (hh(i + 9.0) - 0.5) * raio * 2.0 + cos(t * 1.9 + i) * 0.05) * L; tam *= 1.2 - u; }
		else if (modo == 12) { float w = t * (0.5 + f * 0.7) * (g > 0.5 ? 1.0 : -1.0) + g * 6.283, v = (e - 0.5) * 2.2; vec3 d = vec3(cos(w) * cos(v), sin(v) + 0.12 * sin(t + i), sin(w) * cos(v)); p = a + d * raio * L * (0.75 + 0.4 * f); vida = 0.35 + 0.65 * pow(0.5 + 0.5 * sin(t * 2.7 + i * 5.0), 3.0); }
		else if (modo == 13) { float q = max(u - 0.45, 0.0); p = mix(a, b, f) - vec3(0.0, q * q * 2.6, 0.0) * L; vida = smoothstep(0.0, 0.3, u) * (1.0 - smoothstep(0.9, 1.0, u)); tam *= 0.6 + smoothstep(0.0, 0.45, u); }
		else if (modo == 11) { float w = t * 2.0 + g * 6.283; p = mix(a, b, e) + vec3(cos(w), 0.0, sin(w)) * raio * L * (0.7 + f); vida *= step(0.45, hh(floor(t * 9.0) + i)); }
		if (forma == 3) { vec3 lado = normalize(cross(dir, cam - p)); VERTEX = p + (lado * c.x * 0.35 + dir * c.y * 2.6) * tam * L; } else VERTEX = p + (rt * c.x + up * c.y) * tam * L * 2.0;
		if (i >= float(graos)) VERTEX = vec3(0.0); tinta = mix(cor_a, cor_b, f);
	} else if (tipo < 1.5) {
		float s = UV.y; vec3 p = curva(i, s, L, t), q = curva(i, s + 0.02, L, t), l = cross(q - p + vec3(0.0, 1e-5, 0.0), cam - p); l /= max(length(l), 1e-6);
		float w = modo == 5 ? (i < 0.5 ? 0.020 : 0.012 + 0.07 * s) : modo == 10 ? 0.05 + 0.16 * s : modo == 11 ? 0.020 : modo == 8 ? 0.014 : modo == 6 ? 0.03 : 0.035;
		VERTEX = p + l * c.x * w * L * porte; if (i >= float(fitas)) VERTEX = vec3(0.0);
		tinta = modo == 5 ? (i < 0.5 ? vec3(1.0) : clamp(abs(fract(vec3(0.0, 0.667, 0.333) + (i - 1.0) * 0.17) * 6.0 - 3.0) - 1.0, 0.0, 1.0)) : mix(cor_a, cor_b, s);
		if (modo == 11) vida = step(0.35, hh(floor(t * 13.0 + i * 3.7) + i));
	} else { VERTEX = a + vec3(c.x, 0.06 * length(c), c.y) * 2.0 * raio * 0.62 * L; if (modo != 1) VERTEX = vec3(0.0); }
	NORMAL = vec3(0.0, 1.0, 0.0);
}
void fragment() {
	vec2 c = UV * 2.0 - 1.0; float r = length(c), a = 0.0, tapa = 0.0; vec3 k = tinta;
	if (quem.y < 0.5) {
		if (forma == 1) { a = smoothstep(0.10, 0.0, abs(c.x * c.y) * 2.2 + r * 0.10) * (1.0 - smoothstep(0.35, 1.0, r)); k = mix(k, vec3(1.0), smoothstep(0.35, 0.0, r)); }
		else if (forma == 2) { a = smoothstep(0.16, 0.0, abs(r - 0.66)) * (0.45 + 0.55 * smoothstep(-0.4, 0.9, c.y - c.x)) + smoothstep(0.20, 0.0, length(c - vec2(-0.25, -0.3))); }
		else if (forma == 3) { a = (1.0 - smoothstep(0.3, 1.0, abs(c.x))) * (1.0 - smoothstep(0.4, 1.0, abs(c.y))); }
		else if (forma == 4) { vec2 q = vec2(c.x * (1.35 + max(-c.y, 0.0) * 2.2), c.y * 0.85 - 0.15); float g = length(q); a = 1.0 - smoothstep(0.55, 0.70, g); tapa = a * 0.8; k *= 0.45 + 0.9 * smoothstep(0.35, 0.0, length(q - vec2(-0.2, 0.1))); }
		else { float n = texture(blot, UV * 0.22 + quem.x * 0.173 + vec2(0.0, TIME * 0.35)).r; a = 1.0 - smoothstep(0.18, 0.62, r + (n - 0.5) * 1.3); k = mix(k, vec3(1.0, 0.95, 0.8), smoothstep(0.35, 0.0, r)); }
		a *= vida; k *= 1.8;
	} else if (quem.y < 1.5) {
		float x = abs(c.x), s = UV.y, n = texture(blot, vec2(s * 0.7 - TIME * ligeiro * 0.22, quem.x * 0.31 + UV.x * 0.16)).r;
		if (modo == 10) { a = (1.0 - smoothstep(0.1, 1.0, x + (n - 0.5) * 1.1)) * smoothstep(0.0, 0.08, s) * (1.0 - smoothstep(0.35, 1.0, s)) * 0.42; tapa = a * 0.55; }
		else if (modo == 11) { a = (smoothstep(0.35, 0.0, x) * 1.6 + (1.0 - x) * 0.35) * vida * (1.0 - s * 0.6); k = mix(k, vec3(1.0), smoothstep(0.3, 0.0, x)); }
		else if (modo == 5) { a = (1.0 - smoothstep(0.45, 1.0, x)) * (quem.x < 0.5 ? 0.9 : 0.75 * (1.0 - smoothstep(0.25, 1.0, s))) * (0.75 + 0.5 * n); }
		else if (modo == 8) { a = (1.0 - x) * 0.5 * sin(s * 3.1416) * (0.55 + 0.45 * sin(s * 30.0 - TIME * 7.0)); }
		else if (modo == 6) { a = (1.0 - x) * 0.9 * sin(s * 3.1416); }
		else { a = (1.0 - smoothstep(0.1, 1.0, x)) * smoothstep(0.0, 0.12, s) * (1.0 - smoothstep(0.4, 1.0, s)) * (0.35 + 0.9 * n); }
		k *= 1.5;
	} else {
		float g = atan(c.y, c.x), z = log(max(r, 0.02)) * 1.6; vec2 q = vec2(g / 6.2832 * 2.0 + z * 0.55 + TIME * 0.10, z + TIME * 0.45);
		float n = texture(blot, q * vec2(0.5, 0.30)).r, m = texture(blot, q * vec2(1.5, 0.9) + 0.37).g, borda = 1.0 - smoothstep(0.72, 1.0, r + (n - 0.5) * 0.35);
		float braco = smoothstep(0.48, 0.85, n * 0.65 + m * 0.4) * smoothstep(0.12, 0.45, r), estrela = smoothstep(0.80, 0.93, texture(blot, c * 1.9 + vec2(TIME * 0.02)).b) * 1.4;
		tapa = borda * 0.97; a = borda; k = (mix(cor_a, cor_b, m) * braco * 1.5 + estrela * smoothstep(0.1, 0.4, r)) * borda;
	}
	if (quem.y > 1.5) { ALBEDO = k; } else { ALBEDO = k * a; }
	ALPHA = clamp(tapa, 0.0, 1.0); PREMUL_ALPHA_FACTOR = 1.0;
}

shader_type spatial;
render_mode cull_disabled;
// Pedra antiga das construcoes gigantes: cor por vertice, blocos, fendas, limo e luz em tres faixas.
uniform sampler2D tex : repeat_enable, filter_linear_mipmap_anisotropic; uniform sampler2D blot : repeat_enable, filter_linear_mipmap;
uniform vec3 tinta = vec3(1.0);   // a mesma pedra na cor de cada planeta
uniform vec3 moss : source_color; uniform float moss_k = 0.8; uniform float seam_k = 1.0; uniform float wide = 1.0; uniform float sea_y = -1000.0;
varying vec3 wp; varying vec3 wn; varying vec4 vc; varying float shine;
#include "res://shaders/rachado.gdshaderinc"
// velho: liga as texturas rachadas. pele = pedra ou concreto, tij = parede, lata = metal.
uniform float velho = 0.0; uniform float pele_m = 4.0; uniform float tij_m = 2.4;
uniform sampler2D pele_c : source_color, repeat_enable, filter_linear_mipmap_anisotropic; uniform sampler2D pele_r : repeat_enable, filter_linear_mipmap_anisotropic;
uniform sampler2D tij_c : source_color, repeat_enable, filter_linear_mipmap_anisotropic; uniform sampler2D tij_r : repeat_enable, filter_linear_mipmap_anisotropic;
uniform sampler2D lata_c : source_color, repeat_enable, filter_linear_mipmap_anisotropic; uniform sampler2D lata_r : repeat_enable, filter_linear_mipmap_anisotropic;
varying vec3 lp; varying vec3 ln;
void vertex() { lp = VERTEX * length(MODEL_MATRIX[0].xyz); ln = NORMAL; wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; wn = normalize(mat3(MODEL_MATRIX) * NORMAL); vc = vec4(pow(COLOR.rgb, vec3(1.9)) * tinta, COLOR.a); }
float tri_t(float k, vec3 w, int ch) { return texture(tex, wp.zy * k / wide)[ch] * w.x + texture(tex, wp.xz * k / wide)[ch] * w.y + texture(tex, wp.xy * k / wide)[ch] * w.z; }
float tri_b(float k, vec3 w, int ch) { return texture(blot, wp.zy * k / wide)[ch] * w.x + texture(blot, wp.xz * k / wide)[ch] * w.y + texture(blot, wp.xy * k / wide)[ch] * w.z; }
uniform float joint_k = 0.0; uniform float plain = 0.0; uniform float lamp = 3.0;
uniform sampler2D fine_ : repeat_enable, filter_linear_mipmap_anisotropic; uniform sampler2D det_b : repeat_enable, filter_linear_mipmap_anisotropic, hint_default_black;
// Inclinacao pronta do relevo (poros e lascas), nos tres lados.
vec3 slope(float k, vec3 w, vec3 gn) {
	vec4 bx = texture(det_b, wp.zy * k) * 2.0 - 1.0, by = texture(det_b, wp.xz * k) * 2.0 - 1.0, bz = texture(det_b, wp.xy * k) * 2.0 - 1.0;
	vec2 gx = bx.xy * 0.45 + bx.zw * 0.55, gy = by.xy * 0.45 + by.zw * 0.55, gz = bz.xy * 0.45 + bz.zw * 0.55;
	vec3 g = vec3(0.0, gx.y, gx.x) * w.x + vec3(gy.x, 0.0, gy.y) * w.y + vec3(gz.x, gz.y, 0.0) * w.z; return g - gn * dot(g, gn);
}
// Tijolos pequenos: parede em fiada, piso em espinha de peixe. Devolve distancia ate a junta e um numero por tijolo.
vec2 bricks(vec2 p, float herring) {
	if (herring < 0.5) { float r = floor(p.y); p.x += mod(r, 2.0); float i = floor(p.x * 0.5); vec2 l = vec2(p.x - i * 2.0, p.y - r); return vec2(min(min(l.x, 2.0 - l.x), min(l.y, 1.0 - l.y)), fract(sin(i * 12.9 + r * 78.2) * 437.5)); }
	vec2 i = floor(p), l = p - i; float k = mod(i.x - i.y, 4.0);
	if (k < 1.5) { l.x += step(0.5, k); i.x -= step(0.5, k); return vec2(min(min(l.x, 2.0 - l.x), min(l.y, 1.0 - l.y)), fract(sin(i.x * 12.9 + i.y * 78.2) * 437.5)); }
	float up = step(k, 2.5); l.y += up; i.y -= up; return vec2(min(min(l.y, 2.0 - l.y), min(l.x, 1.0 - l.x)), fract(sin(i.x * 39.3 + i.y * 11.1) * 437.5));
}
void fragment() {
	// Parede de uma face so: o avesso tambem aparece, com a normal virada para quem olha.
	float frente = FRONT_FACING ? 1.0 : -1.0; vec3 nw = wn * frente;
	vec3 w = pow(abs(nw), vec3(5.0)); w /= w.x + w.y + w.z;
	float a = tri_t(0.13, w, 2), b = tri_t(0.031, w, 2), n = tri_b(0.021, w, 0), m = tri_b(0.11, w, 1);
	// O alfa diz de que e feita cada peca: 1 tijolo, .92 estatua, .84 rocha, .76 metal, .68 osso, .60 madeira.
	float q_ = plain > 0.5 && vc.a > 0.96 ? 0.84 : vc.a; float brick = step(0.96, q_), statue = step(0.88, q_) * (1.0 - brick), metal = step(0.72, q_) * step(q_, 0.80), bone = step(0.64, q_) * step(q_, 0.72), lisa = step(0.53, q_) * step(q_, 0.57), wood = step(0.5, q_) * step(q_, 0.64) * (1.0 - lisa), rock = step(0.80, q_) * step(q_, 0.88);
	// Fiadas de blocos gastos.
	float row = wp.y / wide / 1.9 + (n - 0.5) * 0.5; float side = (w.x > w.z ? wp.z : wp.x) / wide / 3.4 + floor(row) * 0.5;
	vec2 g = abs(fract(vec2(side, row)) - 0.5); float seam = smoothstep(0.475, 0.5, max(g.x, g.y) + (a - 0.5) * 0.03) * (1.0 - w.y) * smoothstep(0.36, 0.5, m + 0.08) * seam_k * brick * (1.0 - 0.7 * step(0.5, velho));
	vec3 c = vc.rgb * mix(1.0, 0.5 + a * 0.75 + (b - 0.5) * 0.6, brick + rock * 0.7 + wood * 0.6 + statue * 0.45 + bone * 0.4 + metal * 0.3) * (0.86 + 0.28 * n) * (1.0 - seam * 0.55);
	float near_ = smoothstep(150.0, 40.0, length(wp - CAMERA_POSITION_WORLD)); float cut = 0.0; shine = 0.0;
	float hx = w.x > w.z ? wp.z : wp.x;
	if (statue + rock + bone > 0.5) {
		// Rachaduras finas que vagueiam, em vez de fiadas de tijolo.
		float v1 = abs(tri_b(0.028, w, 0) - 0.5), v2 = abs(tri_b(0.075, w, 1) - 0.5);
		cut = (smoothstep(0.012, 0.003, v1) + smoothstep(0.016, 0.004, v2) * step(0.52, n) * 0.7) * (0.8 - 0.35 * bone) * near_;
		float drip = texture(blot, vec2(hx * 0.09, wp.y * 0.008) / wide).r; c *= 1.0 - 0.30 * smoothstep(0.52, 0.64, drip) * (1.0 - w.y) * (1.0 - 0.5 * rock);
		c = mix(c, c * vec3(1.10, 0.98, 0.78), bone * smoothstep(0.45, 0.62, m)); c *= 1.0 - 0.6 * cut;
		c = mix(c, (vc.rgb * 1.5 + 0.10) * (0.6 + a * 0.6), statue * smoothstep(0.60, 0.66, tri_b(0.05, w, 1) + (a - 0.5) * 0.25) * 0.45);
	} else if (metal > 0.5) {
		// Ferro batido: brilho de aresta, escorridos e pintas de ferrugem.
		float rust = smoothstep(0.50, 0.62, n * 0.45 + m * 0.55 + (a - 0.5) * 0.35), run_ = smoothstep(0.55, 0.66, texture(blot, vec2(hx * 0.16, wp.y * 0.012) / wide).g) * (1.0 - w.y);
		c = mix(c, mix(vec3(0.20, 0.070, 0.024), vec3(0.36, 0.145, 0.045), a), clamp(rust * 0.7 + run_ * 0.35, 0.0, 0.8)); shine = 1.0 - rust * 0.7; cut = (1.0 - a) * 0.25 * near_;
	} else if (wood > 0.5) {
		float grain = texture(tex, vec2(hx * 0.42, wp.y * 0.045) / wide).b, fine = texture(blot, vec2(hx * 1.1, wp.y * 0.07) / wide).g;
		cut = smoothstep(0.52, 0.36, grain * 0.6 + fine * 0.4) * (1.0 - w.y * 0.7) * near_; c *= (0.82 + 0.36 * fine) * (1.0 - 0.45 * cut);
	}
	c *= 1.0 - 0.35 * smoothstep(0.55, 0.62, n + (m - 0.5) * 0.4) * (1.0 - w.y) * (1.0 - lisa);
	float cal = step(0.933, q_) * step(q_, 0.958);   // .945: reboco de barro, mais limpo que a pedra
	vec3 rin = vec3(0.0); float gasto = 0.0;
	if (velho > 0.5 && brick + statue + metal > 0.5) {
		// Coordenada da propria peca: a fiada acompanha a parede e nada escorrega se ela se mexe.
		mat3 rot = mat3(normalize(MODEL_MATRIX[0].xyz), normalize(MODEL_MATRIX[1].xyz), normalize(MODEL_MATRIX[2].xyz));
		vec3 cam = CAMERA_POSITION_WORLD - wp; float away = length(cam); vec3 v = transpose(rot) * (cam / away), nl = (frente * normalize(ln)); vec4 rc; vec3 ri; float ra;
		float pt = smoothstep(40.0, 15.0, away); gasto = smoothstep(260.0, 120.0, away); vec3 base = vc.rgb * (0.86 + 0.28 * n), o = base;
		if (metal > 0.5) {
			rachado(lata_c, lata_r, lp + MODEL_MATRIX[3].xzx * 0.37, nl, v, 2.3, 0.02, 0.0, 6.0, rc, ri, ra);
			o = mix(base * rc.rgb / 0.60, rc.rgb * 0.9, rc.a) * (0.45 + 0.55 * ra); shine = (1.0 - rc.a) * 0.8; ri *= 1.1; cut = 0.0;
		} else if (brick > 0.5) {
			rachado(tij_c, tij_r, lp, nl, v, tij_m, tij_m * 0.014, pt, 14.0, rc, ri, ra);
			o = mix(base * rc.rgb / 0.30, mix(rc.rgb, base * rc.rgb / 0.28, step(3.0, tij_m)), rc.a) * (0.35 + 0.65 * ra) * (1.0 - seam * 0.5); ri *= 1.2;
		} else {
			rachado(pele_c, pele_r, lp, nl, v, pele_m, pele_m * 0.022, pt, 6.0, rc, ri, ra);
			o = base * mix(vec3(1.0), rc.rgb / 0.33 * (0.35 + 0.65 * ra), 1.0 - 0.66 * cal); ri *= 1.25 - 0.55 * cal; cut = 0.0;
		}
		float drip2 = texture(blot, vec2(hx * 0.09, wp.y * 0.008) / wide).r; o *= 1.0 - (0.35 - 0.24 * cal) * smoothstep(0.50, 0.64, drip2) * (1.0 - w.y);
		c = mix(c, o, gasto); rin = rot * ri * gasto;
	}
	if (lisa > 0.5) { c = vc.rgb * (0.75 + 0.35 * m); cut = 0.0; shine = smoothstep(0.03, 0.08, vc.g) * (1.0 - 0.5 * n); }
	// Juntas com terra avermelhada, musgo que transborda e manchas de cal, como calcada velha.
	float lift = 0.0; float close = joint_k * brick * smoothstep(110.0, 45.0, length(wp - CAMERA_POSITION_WORLD));
	if (close > 0.01) {
		float flat_ = step(0.5, w.y); vec2 q = flat_ > 0.5 ? wp.xz : vec2(w.x > w.z ? wp.z : wp.x, wp.y);
		float e = tri_t(0.55, w, 2), wet = tri_b(0.07, w, 0), clump = tri_b(0.33, w, 1);
		vec2 bk = bricks((q + (vec2(clump, e) - 0.5) * 0.07) / 0.62, flat_); float green = smoothstep(0.42, 0.62, wet * 0.55 + clump * 0.45 + 0.04);
		float wide_ = 0.055 + 0.13 * green * smoothstep(0.45, 0.7, clump + (e - 0.5) * 0.5); float gap = smoothstep(wide_, wide_ * 0.55, bk.x + (e - 0.5) * 0.06) * close;
		c *= mix(1.0, 0.84 + 0.30 * bk.y, close); c = mix(c, vec3(0.80, 0.78, 0.70) * (0.7 + e * 0.4), smoothstep(0.64, 0.70, tri_b(0.045, w, 1) + (e - 0.5) * 0.22) * 0.6 * close);
		c *= 1.0 - 0.25 * close * smoothstep(wide_ + 0.10, wide_, bk.x);
		vec3 soil = mix(vec3(0.075, 0.045, 0.030), vec3(0.17, 0.066, 0.032), smoothstep(0.4, 0.65, tri_b(0.19, w, 0))) * (0.6 + e * 0.9);
		vec3 fuzz = mix(vec3(0.045, 0.080, 0.018), vec3(0.15, 0.195, 0.045), e) * (0.75 + 0.5 * clump);
		c = mix(c, mix(soil, fuzz, green), gap); lift = gap * (green * 1.6 - 0.9);
	}
	float grown = smoothstep(0.5, 0.68, nw.y + (m - 0.5) * 0.7 + (a - 0.5) * 0.3) * moss_k * (1.0 - 0.75 * metal - 0.45 * bone) * (1.0 - 0.92 * lisa * step(moss.r * 1.1, moss.g) * step(moss.b * 1.3, moss.g)) * (1.0 - 0.7 * cal) * (1.0 - step(0.89, q_) * step(q_, 0.91));   // .90: pedra de dentro de casa, sem limo
	c = mix(c, moss * (0.6 + a * 0.6), grown);
	if (sea_y > -900.0) c = mix(c, vec3(0.05, 0.13, 0.1) * (0.6 + a), smoothstep(2.2, 0.3, wp.y - sea_y + (m - 0.5) * 2.0) * 0.75);
	// Miudeza da pedra: poro escuro, lasca clara e grao, para nao parecer massa lisa.
	float dist = length(wp - CAMERA_POSITION_WORLD); vec4 f1 = texture(fine_, wp.zy * 0.45) * w.x + texture(fine_, wp.xz * 0.45) * w.y + texture(fine_, wp.xy * 0.45) * w.z; vec4 f2 = texture(fine_, wp.zy * 0.13) * w.x + texture(fine_, wp.xz * 0.13) * w.y + texture(fine_, wp.xy * 0.13) * w.z;
	float kk = (1.0 - 0.6 * grown) * (1.0 - 0.5 * metal) * (1.0 - 0.85 * max(gasto, lisa)); float cl = smoothstep(120.0, 20.0, dist);
	c *= mix(1.0, (0.62 + 0.76 * f2.b) * mix(1.0, 0.74 + 0.52 * f1.b, cl), kk); c *= 1.0 - 0.35 * kk * smoothstep(0.55, 0.85, f2.g) * (1.0 - 0.6 * wood);
	ALBEDO = c; EMISSION = vc.rgb * step(vc.a, 0.5) * lamp;
	float hgt = a * mix(1.3, 0.55, metal + bone + statue * 0.6 + rock * 0.45) * (1.0 - max(gasto, lisa)) - seam * 0.8 + lift - cut * 0.9; vec3 dx = dFdx(wp), dy = dFdy(wp), gn = normalize(nw); vec3 r1 = cross(dy, gn), r2 = cross(gn, dx); float det = dot(dx, r1);
	vec3 gr = sign(det) * (dFdx(hgt) * r1 + dFdy(hgt) * r2); float fade = smoothstep(90.0, 12.0, length(wp - CAMERA_POSITION_WORLD));
	gr *= mix(0.1, 0.045, joint_k * brick) * fade; gr *= min(1.0, 0.75 * abs(det) / max(length(gr), 1e-9));
	vec3 rel = slope(0.13, w, gn) * 1.5 * smoothstep(420.0, 60.0, dist) + slope(0.45, w, gn) * 1.1 * cl;
	NORMAL = normalize((VIEW_MATRIX * vec4(normalize(normalize(abs(det) * gn - gr) - rel * kk * step(0.5, vc.a) + rin * (1.0 - 0.6 * grown)), 0.0)).xyz); ROUGHNESS = 1.0; SPECULAR = 0.0;
}
void light() {
	float d = dot(NORMAL, LIGHT); float b = 0.25 * smoothstep(-0.05, 0.12, d) + 0.45 * smoothstep(0.15, 0.3, d) + 0.3 * smoothstep(0.5, 0.65, d);
	b = mix(b, max(d, 0.0), 0.55);   // a faixa dura sozinha deixava a pedra com cara de massinha
	if (shine > 0.01) { float h = max(dot(NORMAL, normalize(LIGHT + VIEW + vec3(1e-5))), 0.0); DIFFUSE_LIGHT += shine * (smoothstep(0.955, 0.985, h) * 0.9 + smoothstep(0.80, 0.95, h) * 0.18) * ATTENUATION * LIGHT_COLOR / PI * step(0.0, d); }
	DIFFUSE_LIGHT += b * ATTENUATION * LIGHT_COLOR / PI;
}

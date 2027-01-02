shader_type spatial;
#include "res://shaders/rocha19.gdshaderinc"
uniform sampler2D tex : repeat_enable, filter_linear_mipmap_anisotropic;
uniform sampler2D blot : repeat_enable, filter_linear_mipmap;
uniform vec3 grass_a : source_color; uniform vec3 grass_b : source_color;
uniform vec3 dirt : source_color; uniform vec3 rock_a : source_color; uniform vec3 rock_b : source_color;
uniform sampler2D prints : repeat_disable, filter_linear;
uniform vec3 print_at = vec3(0.0, 0.0, 1.0); uniform float print_deep = 0.0;
uniform sampler2D bare : repeat_disable, filter_linear, hint_default_black; uniform float bare_size = 1.0; uniform vec3 earth : source_color = vec3(0.3);
uniform float alp = 0.0; uniform float hold = 0.0; uniform float strata = 0.0; uniform vec3 ledge_c : source_color = vec3(0.8); uniform float snow = 0.0; uniform float dunes = 0.0; uniform vec3 under : source_color = vec3(0.3);
#include "res://shaders/teto.gdshaderinc"
varying vec3 wp; varying vec3 wn;
global uniform float rain; global uniform float wet; global uniform vec3 airy : source_color;
float rh(vec2 p) { vec3 a = fract(vec3(p.xyx) * 0.1031); a += dot(a, a.yzx + 33.33); return fract((a.x + a.y) * a.z); }
// Aneis das gotas: cada celula do chao recebe uma gota por vez.
vec2 ringlets(vec2 p, float sc) {
	vec2 o = vec2(0.0); vec2 g = floor(p * sc);
	for (int j = 0; j <= 1; j++) for (int i = 0; i <= 1; i++) {
		vec2 c = g + vec2(float(i), float(j)); float s = rh(c); float t = TIME * 1.35 + s * 9.0; float k = floor(t); float a = fract(t);
		if (rh(c + k * 0.37) > rain * 0.85) continue;
		vec2 v = p * sc - (c + 0.25 + 0.5 * vec2(rh(c + k), rh(c - k + 7.0)) - 0.25); float r = length(v); float x = (r - a * 0.8) * 26.0;
		o += v / max(r, 0.02) * sin(x) * exp(-x * x * 0.08) * (1.0 - a) * (1.0 - a);
	}
	return o;
}
varying float pool;
void vertex() { wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; wn = normalize(mat3(MODEL_MATRIX) * NORMAL); }
uniform float fort_on = 0.0; uniform vec3 fort_at = vec3(0.0); uniform vec3 fort_x = vec3(1.0, 0.0, 0.0); uniform vec3 fort_z = vec3(0.0, 0.0, 1.0);
uniform vec4 flores = vec4(0.0); uniform vec3 flores_cor : source_color = vec3(0.30, 0.020, 0.032); // monte das flores: x, z, raio cheio, raio do fim
void fragment() {
	if (fort_on > 0.5) { // debaixo da base quem faz o piso e ela: a cova do reator fica aberta
		vec2 q = vec2(dot(wp - fort_at, fort_x), dot(wp - fort_at, fort_z)); if ((abs(q.x) < 36.2 && q.y < 0.0 && q.y > -46.0) || (abs(q.x) < 4.2 && q.y < -40.0 && q.y > -56.0) || length(q - vec2(0.0, -80.0)) < 30.0) discard;
	}
	vec3 big = texture(blot, wp.xz * 0.006).rgb;
	vec3 med = texture(blot, wp.xz * 0.035).rgb;
	vec3 t = texture(tex, wp.xz * 0.16).rgb;
	vec3 t2 = texture(tex, wp.xz * 0.043 + 0.37).rgb;
	vec3 w = pow(abs(wn), vec3(5.0)); w /= w.x + w.y + w.z;
	float rk = texture(tex, wp.zy * 0.11).b * w.x + texture(tex, wp.xz * 0.11).b * w.y + texture(tex, wp.xy * 0.11).b * w.z;
	float rk2 = texture(tex, wp.zy * 0.03).b * w.x + texture(tex, wp.xz * 0.03).b * w.y + texture(tex, wp.xy * 0.03).b * w.z;
	float slope = smoothstep(0.86, 0.74, wn.y + (rk - 0.5) * 0.25 + (med.g - 0.5) * 0.12);
	float worn = smoothstep(0.50, 0.58, big.g * 0.5 + med.r * 0.5 + (t.g - 0.5) * 0.16);
	vec3 g = mix(grass_a, grass_b, smoothstep(0.35, 0.68, big.r + (med.b - 0.5) * 0.5)) * (0.78 + t.r * 0.42);
	vec3 d = dirt * (0.55 + t.g * 0.95) * (0.85 + 0.3 * t2.g);
	float band = smoothstep(0.42, 0.58, fract(wp.y * 0.17 + med.g * 0.35));
	vec3 r = mix(rock_a, rock_b, band * 0.6 + 0.4 * rk2) * (0.4 + rk * 1.15);
	vec3 cliff = wn; if (alp > 0.5 && wn.y < 0.95) {
		// Paredao alpino: a mesma rocha fraturada dos penhascos soltos.
		float white; alpine(wp, normalize(wn), length(wp - CAMERA_POSITION_WORLD), blot, rock_a, rock_b, ledge_c, hold, r, cliff, white);
		float layer = texture(blot, vec2(wp.y * 0.021 + med.g * 0.03, 0.37)).r * 0.6 + texture(blot, vec2(wp.y * 0.083 + med.r * 0.04, 0.71)).g * 0.4; r *= mix(1.0, 0.55 + 0.95 * smoothstep(0.32, 0.66, layer), strata * (1.0 - white)); slope = smoothstep(0.84, 0.70, wn.y + (rk - 0.5) * 0.16 + (med.g - 0.5) * 0.12);
	}
	vec3 c = mix(mix(g, d, worn), r, slope);
	// Terra exposta: neve derretida pelo calor e chao das cavernas.
	vec2 bu = wp.xz / bare_size + 0.5; float be = 0.7 / bare_size;
	float bt = texture(bare, bu).r;
	float mel = step(0.02, bt) * smoothstep(0.34, 0.5, bt + (med.r - 0.5) * 0.7 + (t.g - 0.5) * 0.3) * step(0.0, wn.y);
	float slush = step(0.02, bt) * smoothstep(0.08, 0.36, bt + (med.r - 0.5) * 0.7 + (t.g - 0.5) * 0.3) * (1.0 - mel) * (1.0 - slope);
	vec3 soil = earth * (0.45 + t.g * 0.85) * (0.8 + 0.4 * t2.g) * mix(0.72, 1.0, smoothstep(0.4, 1.0, bt));
	soil = mix(soil, rock_b * (0.5 + rk), smoothstep(0.62, 0.72, t2.r) * 0.5);
	c = mix(c, c * mix(vec3(1.0), vec3(0.62, 0.72, 0.86), snow), slush);
	c = mix(c, soil, mel * (1.0 - slope));
	vec2 bg = vec2(texture(bare, bu + vec2(be, 0.0)).r - texture(bare, bu - vec2(be, 0.0)).r, texture(bare, bu + vec2(0.0, be)).r - texture(bare, bu - vec2(0.0, be)).r) * snow * (1.0 - slope);
	// Neve: reflexos azulados na sombra e brilho; areia: ondas do vento.
	float rip = sin(wp.x * 4.2 + wp.z * 2.3 + med.r * 16.0) * (1.0 - slope);
	c *= 1.0 + dunes * 0.09 * rip;
	c += snow * (1.0 - slope) * (1.0 - mel) * step(0.993, fract(sin(dot(floor(wp.xz * 70.0), vec2(12.98, 78.2))) * 43758.5)) * 0.25;
	vec2 pu = (wp.xz - print_at.xy) / print_at.z + 0.5; vec2 e = vec2(1.6 / 1024.0, 0.0);
	float inside = print_deep * step(0.01, min(min(pu.x, pu.y), min(1.0 - pu.x, 1.0 - pu.y))) * (1.0 - slope);
	float ph = texture(prints, pu).r;
	vec2 pg = vec2(texture(prints, pu + e.xy).r - texture(prints, pu - e.xy).r, texture(prints, pu + e.yx).r - texture(prints, pu - e.yx).r) * inside;
	float dig = clamp(0.5 - ph, 0.0, 0.5) * 2.0 * inside;
	c = mix(c, c * under, dig * 0.85) * (1.0 + max(ph - 0.5, 0.0) * 0.5 * inside);
	// Chuva: chao escuro e pocas nas partes planas.
	pool = 0.0;
	if (wet > 0.01) {
		float mk = texture(blot, wp.xz * 0.021).r * 0.65 + texture(blot, wp.xz * 0.083).g * 0.35;
		float lim = mix(0.30, 0.39, wet);
		pool = smoothstep(lim, lim - 0.012, mk) * smoothstep(0.970, 0.985, wn.y) * smoothstep(0.05, 0.4, wet) * (1.0 - snow);
		// Debaixo de teto o chao fica seco: nada de poca em caverna.
		float open_ = 1.0;
		if (teto_on > 0.5 && length(wp.xz - CAMERA_POSITION_WORLD.xz) < 32.0) {
			vec2 g0 = wp.xz / TETO_C - 0.5, f0 = fract(g0); g0 = (floor(g0) + 0.5) * TETO_C;
			vec4 q0 = step(vec4(teto_h(g0), teto_h(g0 + vec2(TETO_C, 0.0)), teto_h(g0 + vec2(0.0, TETO_C)), teto_h(g0 + TETO_C)), vec4(wp.y + 1.2));
			open_ = smoothstep(0.35, 0.65, mix(mix(q0.x, q0.y, f0.x), mix(q0.z, q0.w, f0.x), f0.y));
		}
		pool *= open_;
		c *= mix(1.0, 0.72, wet * open_ * (1.0 - snow));
		c = mix(c, c * vec3(0.50, 0.55, 0.58), pool);
	}
	if (flores.w > 0.0) { // chao forrado de petalas caidas
		float fl = (1.0 - smoothstep(flores.z, flores.w, length(wp.xz - flores.xy) + (med.r - 0.5) * 46.0)) * (1.0 - slope * 0.9);
		c = mix(c, flores_cor * (0.35 + t.g * 0.9) * (0.75 + 0.5 * t2.r), fl * mix(0.80, 0.96, smoothstep(0.35, 0.6, med.b * 0.6 + t.r * 0.4)));
	}
	ALBEDO = c;
	// Relevo fino pintado.
	vec3 gn = normalize(wn);
	float fade = smoothstep(55.0, 8.0, length(wp - CAMERA_POSITION_WORLD));
	vec3 bn = gn;
	if (fade > 0.01) {
		// Inclinacao lida da propria textura: nitida, sem quadradinhos.
		const float EP = 0.004;
		vec3 tx = texture(tex, wp.xz * 0.16 + vec2(EP, 0.0)).rgb, tz = texture(tex, wp.xz * 0.16 + vec2(0.0, EP)).rgb;
		float h0 = mix(t.r * 0.4, t.g, worn);
		vec3 flat_ = vec3(h0 - mix(tx.r * 0.4, tx.g, worn), 0.0, h0 - mix(tz.r * 0.4, tz.g, worn)) * 1.15;
		vec3 wall = vec3(0.0);
		if (slope > 0.02 && alp < 0.5) {
			vec2 q = abs(wn.x) > abs(wn.z) ? wp.zy : wp.xy; float r0 = texture(tex, q * 0.11).b;
			float ru = r0 - texture(tex, q * 0.11 + vec2(EP, 0.0)).b, rv = r0 - texture(tex, q * 0.11 + vec2(0.0, EP)).b;
			wall = (abs(wn.x) > abs(wn.z) ? vec3(0.0, rv, ru) : vec3(ru, rv, 0.0)) * 0.95;
		}
		vec3 g3 = mix(flat_, wall, slope);
		bn = normalize(gn + (g3 - gn * dot(g3, gn)) * fade);
	}
	if (alp > 0.5) bn = normalize(mix(bn, cliff, slope));
	bn = normalize(bn + vec3(-pg.x, 0.0, -pg.y) * 2.4 + dunes * vec3(cos(wp.x * 4.2 + wp.z * 2.3 + med.r * 16.0) * 0.16 * fade * (1.0 - slope), 0.0, 0.0) + vec3(bg.x, 0.0, bg.y) * 0.9);
	NORMAL = normalize((VIEW_MATRIX * vec4(bn, 0.0)).xyz);
	ROUGHNESS = 1.0; SPECULAR = 0.0;
	if (pool > 0.01) {
		float near = smoothstep(26.0, 14.0, -VERTEX.z);
		vec2 rg = near > 0.0 && rain > 0.02 ? (ringlets(wp.xz, 1.6) + ringlets(wp.xz + 3.7, 2.7)) * near : vec2(0.0);
		vec3 pn = normalize(vec3(-rg.x * 0.16, 1.0, -rg.y * 0.16));
		NORMAL = normalize(mix(NORMAL, (VIEW_MATRIX * vec4(pn, 0.0)).xyz, pool));
		float fr = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 3.0);
		// O ceu refletido; o que esta em volta entra pelo SSR.
		ALBEDO = mix(ALBEDO, ALBEDO * 0.45, pool * fr);
		EMISSION = airy * pool * (0.05 + 0.62 * fr);
		ROUGHNESS = mix(1.0, 0.04, pool); SPECULAR = 0.6 * pool; METALLIC = 0.45 * pool;
	}
}
void light() {
	float d = dot(NORMAL, LIGHT);
	float b = 0.25 * smoothstep(-0.05, 0.12, d) + 0.45 * smoothstep(0.15, 0.3, d) + 0.3 * smoothstep(0.5, 0.65, d);
	b = mix(b, max(d, 0.0), alp * 0.75);
	DIFFUSE_LIGHT += b * ATTENUATION * LIGHT_COLOR / PI;
	if (pool > 0.01) SPECULAR_LIGHT += smoothstep(0.985, 0.998, dot(NORMAL, normalize(LIGHT + VIEW + vec3(1e-5)))) * pool * 0.5 * LIGHT_COLOR / PI * ATTENUATION;
}

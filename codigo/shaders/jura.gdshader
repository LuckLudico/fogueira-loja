shader_type spatial;
// Aco antigo da Jura: arabesco em relevo, ferrugem escorrida, pedra na base e rachaduras que acendem.
render_mode cull_back, diffuse_burley, specular_schlick_ggx;
uniform sampler2D orn : hint_default_black, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D orn_n : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D trinca : hint_default_black, filter_linear_mipmap_anisotropic, repeat_disable;
uniform float racha : hint_range(0.0, 1.0) = 0.25;      // 0 apagada, 1 a ponto de quebrar
uniform vec3 brasa : source_color = vec3(1.0, 0.09, 0.05);
uniform float enfeite = 1.0;                             // 0: peca sem arabesco (corrente, pomo)
uniform float gema = 0.0;
varying vec3 loc;
float h3(vec3 p) { p = fract(p * 0.3183099 + 0.1); p *= 17.0; return fract(p.x * p.y * p.z * (p.x + p.y + p.z)); }
float n3(vec3 x) { vec3 i = floor(x), f = fract(x); f = f * f * (3.0 - 2.0 * f); return mix(mix(mix(h3(i), h3(i + vec3(1, 0, 0)), f.x), mix(h3(i + vec3(0, 1, 0)), h3(i + vec3(1, 1, 0)), f.x), f.y), mix(mix(h3(i + vec3(0, 0, 1)), h3(i + vec3(1, 0, 1)), f.x), mix(h3(i + vec3(0, 1, 1)), h3(i + vec3(1, 1, 1)), f.x), f.y), f.z); }
float fb(vec3 p) { return n3(p) * 0.5 + n3(p * 2.1 + 3.0) * 0.27 + n3(p * 4.3 + 7.0) * 0.15 + n3(p * 8.9) * 0.08; }
void vertex() { loc = VERTEX; }
void fragment() {
	vec3 o = texture(orn, UV).rgb; float rel = o.r * enfeite; float risco = o.g; float couro = smoothstep(0.2, 0.45, COLOR.g) * (1.0 - smoothstep(0.55, 0.8, COLOR.g)); float bronze = smoothstep(0.75, 0.95, COLOR.g);
	float g1 = fb(loc * 0.11), g2 = fb(loc * vec3(0.9, 0.10, 0.9) + 11.0), g3 = fb(loc * 1.7);
	float ferr = smoothstep(0.44, 0.66, g1 * 0.55 + g2 * 0.45 + 0.05 * (o.b - 0.5)); float base = smoothstep(26.0, 0.0, loc.y + (g1 - 0.5) * 22.0);
	vec3 aco = mix(vec3(0.115, 0.112, 0.118), vec3(0.235, 0.225, 0.22), g3) * (0.75 + 0.5 * o.b);
	vec3 c = mix(aco, vec3(0.105, 0.052, 0.032) * (0.6 + g3), ferr * 0.72); c = mix(c, vec3(0.085, 0.078, 0.074) * (0.7 + 0.8 * g3), base * 0.75);
	vec3 ouro = mix(vec3(0.34, 0.27, 0.185), vec3(0.10, 0.085, 0.06), smoothstep(0.35, 0.7, g2)); c = mix(c, ouro, rel * 0.62); c = mix(c, ouro * 0.8, bronze * 0.85); c = mix(c, c * 1.9 + 0.02, risco * 0.25 * (1.0 - couro));
	vec3 pele = mix(vec3(0.045, 0.022, 0.018), vec3(0.10, 0.055, 0.04), fb(loc * 3.3)); c = mix(c, pele, couro);
	float fio = COLOR.b * (1.0 - step(0.9, UV2.y) * 0.0); c = mix(c, vec3(0.36, 0.35, 0.35), smoothstep(0.55, 1.0, fio) * (1.0 - ferr) * 0.7);
	ALBEDO = c * COLOR.r; METALLIC = mix(mix(0.82, 0.25, max(ferr * 0.9, base)), 0.0, couro); ROUGHNESS = clamp(mix(0.44, 0.86, max(ferr, base)) - rel * 0.10 + (g3 - 0.5) * 0.25 + couro * 0.15, 0.18, 1.0); SPECULAR = 0.45;
	NORMAL_MAP = mix(vec3(0.5, 0.5, 1.0), texture(orn_n, UV).rgb, 1.0 - 0.6 * couro); NORMAL_MAP_DEPTH = mix(0.45, 0.85, enfeite);
	vec3 t = texture(trinca, vec2(UV2.x, 1.0 - UV2.y)).rgb * step(0.0005, UV2.y); float pulso = 0.78 + 0.22 * sin(TIME * 1.4 + loc.y * 0.16) * sin(TIME * 0.53 + 1.7); float abre = smoothstep(1.0 - racha * 1.15, 1.25 - racha * 1.15, 0.35 + 0.65 * n3(vec3(UV2 * vec2(5.0, 20.0), 2.0)) + 0.25 * t.r);
	ALBEDO *= 1.0 - 0.85 * t.r; float cor_ = t.r * t.r * (0.45 + 0.9 * n3(loc * 2.6)); float luz = (cor_ * 3.4 + t.g * t.g * 0.30) * abre * pulso; luz += pow(fio, 3.0) * 0.30 * racha * step(0.0005, UV2.y) * pulso;
	EMISSION = brasa * (luz * (0.5 + 1.6 * racha) + gema * (0.10 + 0.9 * pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 2.0) * 0.3 + 1.1 * racha * pulso * smoothstep(0.35, 0.75, fb(loc * 1.1 + TIME * 0.05)))); if (gema > 0.5) { ALBEDO = vec3(0.10, 0.004, 0.006); METALLIC = 0.0; ROUGHNESS = 0.08; }
}

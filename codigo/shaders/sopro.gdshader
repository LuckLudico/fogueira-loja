shader_type spatial;
render_mode unshaded, cull_front, depth_test_disabled, depth_draw_never, shadows_disabled, fog_disabled, blend_mix;
// Sopro de dragao: um cone de chama de verdade, com volume. Sai da origem para +Z e para no que estiver na frente.
uniform sampler2D blot : repeat_enable, filter_linear_mipmap; uniform sampler2D deep : hint_depth_texture, filter_nearest;
uniform float longo = 34.0; uniform float raio = 5.6; uniform float anda = 1.0; uniform float solta = 0.0;
uniform vec3 nucleo = vec3(2.5, 2.7, 3.1); uniform vec3 meio = vec3(0.95, 1.45, 2.5); uniform vec3 borda = vec3(0.14, 0.24, 0.75);
varying vec3 lp;
void vertex() { VERTEX.z += longo * 0.5; lp = VERTEX; }
float heat(vec3 p, float t) {
	float y = p.z / longo; if (y < 0.0 || y > 1.0) return 0.0;
	vec2 s = vec2(textureLod(blot, vec2(0.13, p.z * 0.018 - t * 0.55), 0.0).r, textureLod(blot, vec2(0.61, p.z * 0.018 - t * 0.5), 0.0).r) - 0.5; p.xy += s * y * 5.0;
	float w = mix(0.35, raio, pow(y, 0.9)), r = length(p.xy), a = p.x * 0.7 + p.y * 0.45, e = mix(2.6, 1.0, smoothstep(0.0, 0.35, y));
	float n = textureLod(blot, vec2(a * 0.10 * e, p.z * 0.050 - t * 1.75), 0.0).r * 0.55 + textureLod(blot, vec2((p.y * 0.8 - p.x * 0.4) * 0.12 * e + 0.4, p.z * 0.066 - t * 2.2), 0.0).g * 0.45;
	n = n * 0.74 + textureLod(blot, vec2(a * 0.36 * e, p.z * 0.17 - t * 4.6), 0.0).g * 0.26;
	return clamp((w - r) / w * 1.15 + (n - 0.54) * (1.2 + y * 3.4) - y * 0.22, 0.0, 1.0) * smoothstep(anda, anda - 0.16, y) * smoothstep(solta - 0.14, solta + 0.02, y); }
void fragment() {
	vec3 o = (inverse(MODEL_MATRIX) * vec4(CAMERA_POSITION_WORLD, 1.0)).xyz, d = normalize(lp - o); vec3 b = vec3(raio * 1.35, raio * 1.35, longo * 0.5), c = vec3(0.0, 0.0, longo * 0.5);
	vec3 i = 1.0 / d, x0 = (c - b - o) * i, x1 = (c + b - o) * i, l = min(x0, x1), h = max(x0, x1); float a = max(max(max(l.x, l.y), l.z), 0.0), e = min(min(h.x, h.y), h.z);
	float z = texture(deep, SCREEN_UV).r; vec4 q = INV_PROJECTION_MATRIX * vec4(SCREEN_UV * 2.0 - 1.0, max(z, 1e-6), 1.0); e = min(e, length(q.xyz / q.w)); if (e <= a) discard;
	const int S = 30; float st = (e - a) / float(S), t = TIME; vec3 col = vec3(0.0); float T = 1.0; float j = fract(52.98 * fract(dot(FRAGCOORD.xy, vec2(0.0671, 0.00584))));
	for (int k = 0; k < S; k++) { float s = a + st * (float(k) + j); vec3 p = o + d * s; float f = heat(p, t) * smoothstep(0.6, 3.0, s); if (f < 0.02) continue;
		vec3 hot = mix(borda, meio, smoothstep(0.04, 0.34, f)); hot = mix(hot, nucleo, smoothstep(0.38, 0.85, f - p.z / longo * 0.16));
		float al = 1.0 - exp(-f * st * 1.15); col += T * al * hot; T *= 1.0 - al; if (T < 0.02) break; }
	float al = 1.0 - T; if (al < 0.004) discard; ALBEDO = col / al; ALPHA = min(al * 1.1, 1.0);
}

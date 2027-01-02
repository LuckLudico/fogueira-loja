shader_type spatial;
render_mode unshaded, blend_mix, cull_disabled, depth_draw_never, shadows_disabled, world_vertex_coords;
// Veu do juramento: fios finos e escuros que escorrem das juntas, correm rente ao chao e se torcem.
uniform sampler2D blot : repeat_enable, filter_linear_mipmap; uniform sampler2D deep : hint_depth_texture, filter_nearest;
uniform vec3 junta[9]; uniform vec3 arrasto = vec3(0.0); uniform float chao = 0.0; uniform float porte = 1.0; uniform float forca = 1.0;
varying float fio;
vec3 linha(int i, float s) {
	float k = float(i), t = TIME;
	vec3 p = junta[i]; float a = k * 2.4 + sin(t * 0.23 + k) * 0.5;
	p.y = mix(p.y, chao + 0.10 * porte + 0.10 * porte * sin(s * 6.0 + t * 0.8 + k), smoothstep(0.0, 0.55, s));
	p.xz += vec2(cos(a), sin(a)) * porte * 0.75 * s * s + arrasto.xz * s;
	p += vec3(sin(s * 5.5 - t * 1.10 + k * 2.1), 0.35 * sin(s * 8.0 - t * 1.4 + k), cos(s * 4.7 - t * 0.9 + k * 1.7)) * 0.24 * porte * s;
	return p;
}
void vertex() {
	int i = int(UV2.x + 0.5); fio = UV2.x; float s = UV.y;
	vec3 p = linha(i, s), q = linha(i, s + 0.03);
	vec3 lado = cross(q - p + vec3(0.0, 0.0001, 0.0), CAMERA_POSITION_WORLD - p); lado /= max(length(lado), 0.0001);
	VERTEX = p + lado * (UV.x - 0.5) * porte * mix(0.12, 0.95, smoothstep(0.0, 0.8, s));
	NORMAL = vec3(0.0, 1.0, 0.0);
}
void fragment() {
	float t = TIME, x = UV.x * 2.0 - 1.0;
	float w = texture(blot, vec2(UV.y * 0.55 - t * 0.05 + fio * 0.31, UV.x * 0.22 + fio * 0.17)).r - 0.5;
	float a = texture(blot, vec2(UV.y * 0.34 - t * 0.06 + fio * 0.77, UV.x * 0.16 + w * 0.22)).g, b = texture(blot, vec2(UV.y * 0.20 - t * 0.045, UV.x * 0.42 + fio * 0.43 + w * 0.35)).r;
	float seda = smoothstep(0.34, 0.90, a * 0.6 + b * 0.5);
	float beira = 1.0 - smoothstep(0.25, 1.0, abs(x + w * 0.9));
	float some = smoothstep(0.0, 0.10, UV.y) * (1.0 - smoothstep(0.45, 1.0, UV.y));
	float fundo; { vec4 p = INV_PROJECTION_MATRIX * vec4(SCREEN_UV * 2.0 - 1.0, texture(deep, SCREEN_UV).r, 1.0); fundo = -p.z / p.w; }
	ALBEDO = mix(vec3(0.018, 0.005, 0.007), vec3(0.13, 0.012, 0.012), seda * (1.0 - UV.y));
	ALPHA = clamp(seda * beira * some * forca * 0.62 * smoothstep(0.0, 0.22 * porte, fundo + VERTEX.z) * smoothstep(0.6, 2.0, -VERTEX.z), 0.0, 1.0);
}

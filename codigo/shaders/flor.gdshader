shader_type spatial;
// Flores vermelhas do Monte da Jura. Cor.a: 1 petala, 0 verde. UV e UV2.x: centro da flor; UV2.y: sorte dela.
render_mode cull_disabled, world_vertex_coords;
#include "res://shaders/campo.gdshaderinc"
uniform sampler2D pelada : repeat_disable, filter_linear, hint_default_black; // r: sem petalas, g: queimada
uniform vec2 meio = vec2(0.0); uniform float lado = 340.0;
varying vec3 cor; varying float pet; varying float cinza; varying float alto;
void vertex() {
	vec3 o = MODEL_MATRIX[3].xyz;
	vec2 pe = textureLod(pelada, (o.xz - meio) / lado + 0.5, 0.0).rg;
	float h = fract(sin(dot(floor(o.xz * 9.0), vec2(12.98, 78.2))) * 4375.5);
	pet = COLOR.a; cinza = smoothstep(UV2.y * 0.6 + 0.1, UV2.y * 0.6 + 0.3, pe.g);
	vec3 w = VERTEX - o;
	if (pet > 0.5 && pe.r > 0.05) w = mix(w, mat3(MODEL_MATRIX) * vec3(UV.x, UV.y, UV2.x), smoothstep(UV2.y * 0.8 + 0.1, UV2.y * 0.8 + 0.18, pe.r) * 0.86);
	w.y *= mix(1.0, 0.45, cinza);
	alto = w.y;
	// Vento: ondas largas que atravessam o campo.
	float on = sin(agora * 1.25 - dot(o.xz, vec2(0.10, 0.045))) * 0.5 + 0.5;
	vec2 vento = vec2(0.9, 0.42) * (0.10 + 0.24 * on * on) + vec2(sin(agora * 2.3 + o.x * 1.7 + o.z), cos(agora * 1.9 + o.z * 1.3)) * 0.055;
	vec2 em = vento + sopro(o, 1.5, 1.0).xz * mix(0.85, 1.15, h);
	float l = length(em); float ang = 1.42 * (1.0 - exp(-l * 0.95)) * clamp(w.y / 0.5, 0.0, 1.25);
	w.xz += em / max(l, 0.001) * sin(ang) * w.y; w.y *= cos(ang);
	VERTEX = o + w * mix(0.15, 1.0, smoothstep(0.5, 1.5, distance(o, CAMERA_POSITION_WORLD)));
	cor = COLOR.rgb * mix(0.60, 1.15, h);
	NORMAL = normalize(mix(NORMAL, vec3(0.0, 1.0, 0.0), 0.45));
}
void fragment() {
	// No pe da moita quase nao entra luz.
	vec3 c = cor * mix(0.30, 1.0, smoothstep(0.02, 0.42, alto));
	ALBEDO = mix(c, vec3(0.020, 0.016, 0.016), cinza);
	if (!FRONT_FACING) NORMAL = -NORMAL;
	ROUGHNESS = 0.9; SPECULAR = 0.1;
	BACKLIGHT = ALBEDO * mix(0.25, 0.75, pet);
}
void light() {
	float d = dot(NORMAL, LIGHT);
	float b = (0.55 * smoothstep(-0.25, 0.25, d) + 0.45 * smoothstep(0.3, 0.7, d)) * ATTENUATION;
	float back = pow(clamp(dot(-LIGHT, VIEW), 0.0, 1.0), 3.0) * ATTENUATION * pet;
	DIFFUSE_LIGHT += (b + back * 0.8) * LIGHT_COLOR / PI;
}

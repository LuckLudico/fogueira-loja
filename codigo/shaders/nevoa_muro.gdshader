shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, shadows_disabled, fog_disabled;
// Muro de nevoa vermelha em volta da espada.
uniform sampler2D blot : repeat_enable, filter_linear_mipmap;
uniform vec3 tint : source_color = vec3(0.62, 0.07, 0.05);
uniform float abre = 0.0;
uniform sampler2D depth_tex : hint_depth_texture, filter_nearest;
void fragment() {
	vec2 u = vec2(UV.x * 9.0, UV.y * 1.6);
	float a = texture(blot, u + vec2(TIME * 0.011, TIME * 0.018)).r;
	float b = texture(blot, u * 2.3 - vec2(TIME * 0.017, -TIME * 0.03)).r;
	float h = 1.0 - UV.y;                       // 0 no chao, 1 em cima
	float k = smoothstep(0.30, 0.85, a * 0.65 + b * 0.5 + 0.30 * (1.0 - h));
	k *= 1.0 - smoothstep(0.25, 1.0, h);
	k *= 1.0 - smoothstep(0.0, 1.0, abre * 1.6 - a * 0.6);
	// Some perto do chao e das pedras, sem corte reto.
	float z = texture(depth_tex, SCREEN_UV).r;
	vec4 q = INV_PROJECTION_MATRIX * vec4(SCREEN_UV * 2.0 - 1.0, z, 1.0);
	float gap = -q.z / q.w + VERTEX.z;
	k *= smoothstep(0.0, 4.0, gap) * smoothstep(0.5, 6.0, -VERTEX.z);
	ALBEDO = mix(tint * 0.5, tint * 1.7, b);
	ALPHA = clamp(k * 0.78, 0.0, 0.9);
}

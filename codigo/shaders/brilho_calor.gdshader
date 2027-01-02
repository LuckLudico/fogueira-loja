shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, shadows_disabled;
// Boca do tubo: o ar quente treme e sobe, e cada nota grave empurra um anel quase invisivel.
uniform sampler2D tela : hint_screen_texture, filter_linear_mipmap, repeat_disable; uniform sampler2D blot : repeat_enable, filter_linear_mipmap;
void vertex() { mat4 inv = inverse(MODELVIEW_MATRIX); vec3 rt = normalize(inv[0].xyz); VERTEX = vec3(0.0, VERTEX.y, 0.0) + rt * VERTEX.x; NORMAL = vec3(0.0, 1.0, 0.0); }
void fragment() {
	vec2 u = UV; float x = abs(u.x - 0.5) * 2.0, h = 1.0 - u.y, t = TIME;
	float m = (1.0 - smoothstep(0.35 + 0.4 * h, 0.55 + 0.45 * h, x)) * smoothstep(0.0, 0.08, h) * (1.0 - smoothstep(0.45, 1.0, h));
	vec2 n = vec2(texture(blot, vec2(u.x * 0.5, u.y * 0.45 + t * 0.34)).r, texture(blot, vec2(u.x * 0.7 + 0.4, u.y * 0.6 + t * 0.47)).g) - 0.5;
	float nota = 0.0; for (int i = 0; i < 3; i++) { float f = fract(t * 0.45 + float(i) / 3.0), y = h - f * 0.9 - 0.07 * (1.0 - x * x / max(0.16 + f * 0.5, 0.01)); nota += (1.0 - smoothstep(0.0, 0.035, abs(y))) * (1.0 - f) * step(x, 0.42 + f * 0.45); }
	vec3 c = textureLod(tela, SCREEN_UV + (n * 0.030 + vec2(0.0, nota * 0.006)) * m, 0.0).rgb;
	ALBEDO = c + vec3(0.55, 0.85, 1.0) * nota * m * 0.28; ALPHA = clamp(m * 1.6, 0.0, 1.0);
}

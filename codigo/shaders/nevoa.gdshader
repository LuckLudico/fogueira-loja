shader_type spatial;
render_mode blend_mix, cull_disabled, depth_draw_never, shadows_disabled, specular_disabled, diffuse_lambert_wrap;
// Nevoa do Reino: farrapos macios de frente para a camera. Some perto do chao, das paredes e dos olhos.
uniform sampler2D blot : repeat_enable, filter_linear_mipmap; uniform sampler2D deep : hint_depth_texture, filter_nearest;
varying float idade; varying float sorte; varying float porte;
void vertex() {
	idade = INSTANCE_CUSTOM.x; sorte = INSTANCE_CUSTOM.y; porte = length(MODEL_MATRIX[0].xyz);
	float a = sorte * 6.28 + idade * (sorte - 0.5) * 1.6; VERTEX.xy = mat2(vec2(cos(a), sin(a)), vec2(-sin(a), cos(a))) * VERTEX.xy;
	MODELVIEW_MATRIX = VIEW_MATRIX * mat4(INV_VIEW_MATRIX[0] * porte, INV_VIEW_MATRIX[1] * porte, INV_VIEW_MATRIX[2] * porte, MODEL_MATRIX[3]);
	NORMAL = normalize((INV_VIEW_MATRIX * vec4(0.0, 0.5, 1.0, 0.0)).xyz);
}
void fragment() {
	vec2 q = UV - 0.5; vec2 s = vec2(sorte * 7.3, sorte * 3.1);
	vec2 w = (texture(blot, UV * 0.35 + s + idade * 0.07).rg - 0.5) * 0.55;
	float n = texture(blot, UV * 0.55 + s.yx + w - idade * 0.10).r, m = texture(blot, UV * 1.35 - s + w * 1.6).g;
	float r = length(q + w * 0.35) * 2.0, d = smoothstep(1.0, 0.10, r);
	float a = d * smoothstep(0.30 + idade * 0.28, 0.95, n * 0.62 + m * 0.38 + d * 0.42);
	vec3 v = vec3(SCREEN_UV * 2.0 - 1.0, texture(deep, SCREEN_UV).r); vec4 p = INV_PROJECTION_MATRIX * vec4(v, 1.0); float fundo = -p.z / p.w, aqui = -VERTEX.z;
	a *= smoothstep(0.0, 0.35 + porte * 0.45, fundo - aqui) * smoothstep(0.5, 1.5 + porte, aqui);
	a *= smoothstep(0.0, 0.14, idade) * (1.0 - smoothstep(0.38, 1.0, idade));
	vec3 c = pow(COLOR.rgb, vec3(1.9)); ALBEDO = c * (0.45 + 0.85 * m); EMISSION = c * 0.10; ROUGHNESS = 1.0; ALPHA = clamp(a * COLOR.a, 0.0, 1.0);
}

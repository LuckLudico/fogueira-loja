shader_type spatial;
render_mode blend_add, unshaded, cull_disabled, depth_draw_never, shadows_disabled;
uniform sampler2D depth_ : hint_depth_texture, filter_nearest;
varying vec3 p;
void vertex() { p = VERTEX; }
float comb(vec2 q) {
	const vec2 s = vec2(1.0, 1.7320508);
	vec4 c = floor(vec4(q, q - vec2(0.5, 1.0)) / s.xyxy) + 0.5;
	vec4 h = vec4(q - c.xy * s, q - (c.zw + 0.5) * s);
	vec2 v = abs(dot(h.xy, h.xy) < dot(h.zw, h.zw) ? h.xy : h.zw); return 0.5 - max(dot(v, s * 0.5), v.x);
}
void fragment() {
	vec3 n = normalize(p); vec3 b = pow(abs(n), vec3(8.0)); b /= b.x + b.y + b.z;
	float c = comb(n.zy * 7.0) * b.x + comb(n.xz * 7.0) * b.y + comb(n.xy * 7.0) * b.z;
	float line = smoothstep(0.06, 0.0, c);
	float fr = pow(1.0 - abs(dot(NORMAL, VIEW)), 3.0);
	float z = texture(depth_, SCREEN_UV).r; vec4 v = INV_PROJECTION_MATRIX * vec4(SCREEN_UV * 2.0 - 1.0, z, 1.0);
	float touch = smoothstep(0.7, 0.0, abs(-v.z / v.w + VERTEX.z));
	float band = smoothstep(0.92, 1.0, sin(n.y * 9.0 - TIME * 2.5));
	ALBEDO = vec3(0.22, 0.62, 1.0) * (fr * 0.55 + line * (0.12 + 0.30 * band) + touch * 0.8 + 0.02);
}

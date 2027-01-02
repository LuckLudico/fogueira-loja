shader_type spatial;
render_mode cull_disabled;
// Petala de lirio-aranha: fita estreita e enrolada, com nervura no meio. Perto da camera encolhe, para nunca virar um remendo na tela.
varying vec2 uv_;
void vertex() {
	uv_ = UV;
	float longe = distance((MODEL_MATRIX * vec4(0.0, 0.0, 0.0, 1.0)).xyz, CAMERA_POSITION_WORLD);
	VERTEX *= mix(0.34, 1.0, smoothstep(1.5, 13.0, longe));
}
void fragment() {
	float nerv = 1.0 - smoothstep(0.0, 0.22, abs(uv_.x)), risco = 0.5 + 0.5 * cos(uv_.x * 24.0);
	vec3 c = COLOR.rgb * (0.78 + 0.30 * uv_.y) * (1.0 - 0.28 * nerv - 0.08 * risco);
	ALBEDO = c;
	if (!FRONT_FACING) NORMAL = -NORMAL;
	ROUGHNESS = 0.62; SPECULAR = 0.3;
	BACKLIGHT = c * 0.7;
	EMISSION = c * 0.035;
}

shader_type spatial;
render_mode unshaded, blend_add, cull_disabled, depth_draw_never, shadows_disabled, world_vertex_coords;
// Chama azul: fitas de frente para a camera que sobem, se rasgam e deitam para tras com o vento.
uniform sampler2D blot : repeat_enable, filter_linear_mipmap; uniform sampler2D deep : hint_depth_texture, filter_nearest;
uniform vec3 vento = vec3(0.0); uniform float forca = 1.0; uniform float porte = 1.0;
uniform vec3 nucleo = vec3(0.75, 0.95, 1.0); uniform vec3 meio = vec3(0.10, 0.42, 1.0); uniform vec3 borda = vec3(0.06, 0.05, 0.55);
varying float hy; varying float id;
void vertex() {
	hy = UV.y; id = UV2.x;
	vec3 o = MODEL_MATRIX[3].xyz; float s = fract(id * 0.618 + 0.13), t = TIME * (2.1 + s * 1.3) + id * 11.0;
	float alto = porte * (0.62 + 0.55 * s) * (0.85 + 0.15 * sin(t * 1.7)) * mix(0.25, 1.0, forca);
	vec3 raiz = vec3(cos(id * 2.4), 0.0, sin(id * 2.4)) * porte * 0.13 * step(0.5, id);
	float sopro = length(vento); float h = hy;
	vec3 p = o + raiz * (1.0 - h * 0.6) + vec3(0.0, h * alto / sqrt(1.0 + sopro * sopro * h), 0.0) + vento * alto * pow(h, 1.35);
	p += vec3(sin(t * 1.3 - h * 5.0), 0.0, cos(t * 1.1 - h * 4.2)) * alto * 0.10 * h;
	vec3 eixo = normalize(vec3(0.0, 1.0, 0.0) + vento * 1.3 * sqrt(h)), lado = normalize(cross(eixo, CAMERA_POSITION_WORLD - p));
	VERTEX = p + lado * (UV.x - 0.5) * porte * (0.60 + 0.25 * s);
	NORMAL = normalize(CAMERA_POSITION_WORLD - p);
}
void fragment() {
	float s = id * 0.37, t = TIME * (0.85 + 0.25 * fract(s * 3.0));
	float a = texture(blot, vec2(UV.x * 0.42 + s, hy * 0.38 + t * 0.55)).r, b = texture(blot, vec2(UV.x * 0.95 - s, hy * 0.80 + t * 1.15)).g;
	float n = a * 0.6 + b * 0.4, x = UV.x - 0.5 + (a - 0.5) * 0.55 * hy;
	float perfil = mix(0.34, 0.05, pow(hy, 0.8)) * smoothstep(-0.10, 0.16, hy);
	float e = 1.0 - abs(x) / max(perfil, 0.01) + (n - 0.5) * 2.4 * (0.25 + hy) - hy * 0.55;
	float corpo = smoothstep(0.0, 0.55, e) * smoothstep(0.0, 0.22, hy + (a - 0.5) * 0.12) * (1.0 - smoothstep(0.72, 1.0, hy + (n - 0.5) * 0.5));
	float quente = smoothstep(0.45, 1.25, e - hy * 0.35);
	vec3 c = mix(borda, meio, smoothstep(0.05, 0.6, e)); c = mix(c, nucleo, quente * quente);
	float fundo; { vec4 p = INV_PROJECTION_MATRIX * vec4(SCREEN_UV * 2.0 - 1.0, texture(deep, SCREEN_UV).r, 1.0); fundo = -p.z / p.w; }
	ALBEDO = c * (1.15 + quente * 1.5);
	ALPHA = clamp(corpo * forca * 0.62 * smoothstep(0.0, 0.10 * porte, fundo + VERTEX.z), 0.0, 1.0);
}

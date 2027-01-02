shader_type particles;
// Petalas soltas: deitam no chao, sobem com qualquer sopro, rodopiam e deitam outra vez. Nunca acabam.
#include "res://shaders/campo.gdshaderinc"
uniform sampler2D alturas : repeat_disable, filter_linear;
uniform vec3 meio = vec3(0.0); uniform float lado = 340.0; uniform float raio = 120.0;
uniform int base_ = 1000; uniform int por = 140; // da base_ em diante, uma reserva que salta para onde algo estourou
uniform int n_est = 0; uniform vec4 est[24];
float h1(float n) { return fract(sin(n * 91.345 + 47.853) * 47453.545); }
float chao(vec2 p) { return textureLod(alturas, (p - meio.xz) / lado + 0.5, 0.0).r + 0.03; }
vec3 lugar(float s) { float a = h1(s) * TAU, r = raio * sqrt(h1(s + 0.37)); vec2 p = meio.xz + vec2(cos(a), sin(a)) * r; return vec3(p.x, chao(p), p.y); }
mat3 roda(float a, float b) { float c = cos(a), s = sin(a), d = cos(b), e = sin(b); return mat3(vec3(c, 0.0, -s), vec3(0.0, 1.0, 0.0), vec3(s, 0.0, c)) * mat3(vec3(1.0, 0.0, 0.0), vec3(0.0, d, e), vec3(0.0, -e, d)); }
void start() {
	float s = h1(float(INDEX) * 0.731 + 3.1);
	CUSTOM = vec4(s, 1.0, s * 40.0, -1.0);
	TRANSFORM = mat4(1.0); TRANSFORM[3].xyz = lugar(s * 77.0 + float(INDEX) * 0.013);
	VELOCITY = vec3(0.0);
	COLOR = vec4(mix(vec3(0.34, 0.006, 0.018), vec3(0.66, 0.030, 0.038), h1(s + 5.0)) * (h1(s + 8.0) > 0.93 ? vec3(1.1, 5.0, 4.6) : vec3(1.0)), 1.0);
}
void process() {
	float s = CUSTOM.x; vec3 p = TRANSFORM[3].xyz; bool quieta = CUSTOM.y > 0.5;
	int res = int(INDEX) - base_;
	if (res >= 0 && n_est > 0) {
		int ult = n_est - 1, id = ult - ((ult - res / por) % 24 + 24) % 24;
		if (id >= 0 && float(id) > CUSTOM.w + 0.5) {
			CUSTOM.w = float(id); vec4 e = est[id % 24]; float k = s * 13.0 + float(id) * 0.37 + float(res) * 0.01; float a = h1(k) * TAU, r = e.w * sqrt(h1(k + 0.5));
			p = vec3(e.x + cos(a) * r, 0.0, e.z + sin(a) * r); p.y = max(chao(p.xz), e.y - 1.0) + 0.25 + h1(k + 0.7) * 0.5; quieta = false;
			VELOCITY = vec3(cos(a), 0.0, sin(a)) * (1.0 + 3.0 * h1(k + 0.9)) * (0.5 + e.w * 0.28) + vec3(0.0, (1.6 + 5.0 * h1(k + 1.3)) * (0.45 + min(e.w, 12.0) * 0.14), 0.0);
		}
	}
	float g = chao(p.xz); vec3 f = sopro(p, 2.2, 0.0) * (1.0 - smoothstep(8.0, 26.0, p.y - g));
	float forca = length(f.xz), sorte = h1(s * 31.0 + floor(agora * 0.4 + s * 9.0));
	if (quieta) {
		VELOCITY = vec3(0.0); p.y = g;
		if (forca > 0.20 + s * 0.45 || sorte > 0.975) {
			quieta = false; p.y = g + 0.06;
			VELOCITY = vec3(f.x, 0.0, f.z) * (2.0 + 4.0 * sorte) + vec3(0.5, 0.8 + 1.4 * h1(s + sorte) + forca * (1.5 + 4.5 * h1(s + sorte + 0.3)), 0.2);
		}
	} else {
		vec3 ar = vec3(1.5, 0.0, 0.7) * (0.6 + 0.4 * sin(agora * 0.8 + p.x * 0.04)) + vec3(sin(agora * 2.7 + s * 50.0), 0.55 * sin(agora * 3.9 + s * 80.0), cos(agora * 2.2 + s * 70.0)) * 1.1;
		VELOCITY += ((ar - VELOCITY) * 1.35 + vec3(f.x * 16.0, f.y * 13.0, f.z * 16.0)) * DELTA; VELOCITY.y -= 1.55 * DELTA;
		if (p.y < g && VELOCITY.y < 0.6) { quieta = true; p.y = g; VELOCITY = vec3(0.0); }
	}
	if (distance(p.xz, meio.xz) > raio * 1.35) { p = lugar(s * 7.0 + agora); quieta = true; VELOCITY = vec3(0.0); }
	if (!quieta) CUSTOM.z += DELTA * (2.0 + 5.0 * s) * (0.5 + min(length(VELOCITY) * 0.35, 2.5));
	CUSTOM.y = quieta ? 1.0 : 0.0;
	mat3 b = quieta ? roda(s * 90.0, (h1(s + 2.0) - 0.5) * 0.5) : roda(s * 90.0 + CUSTOM.z * 0.6, CUSTOM.z);
	float t = 0.085 + 0.075 * h1(s + 4.0);
	TRANSFORM = mat4(vec4(b[0] * t, 0.0), vec4(b[1] * t, 0.0), vec4(b[2] * t, 0.0), vec4(p, 1.0));
}

// Cor do fogo do Rex: 0 laranja, 1 azul, 2 verde, 3 branco, 4 negro. O miolo da chama continua mais claro que a ponta.
vec3 matiz(vec3 c, float h) {
	if (h < 0.5) return c;
	float v = max(c.r, max(c.g, c.b));
	float miolo = smoothstep(0.25, 0.95, c.g / max(v, 0.0001));
	if (h > 3.5) return v * mix(vec3(0.020, 0.008, 0.035), vec3(0.50, 0.16, 0.85), smoothstep(0.35, 1.0, miolo));
	vec3 a = h < 1.5 ? vec3(0.04, 0.24, 1.0) : (h < 2.5 ? vec3(0.05, 0.80, 0.13) : vec3(0.50, 0.62, 0.92));
	vec3 b = h < 1.5 ? vec3(0.45, 0.88, 1.0) : (h < 2.5 ? vec3(0.72, 1.0, 0.40) : vec3(1.0, 1.0, 0.98));
	return v * mix(a, b, miolo);
}

// Forcas que mexem o campo de flores: ondas (explosao, pouso, tiro que passa) e sopros que andam (dragao, jogadores).
uniform int n_ev = 0;
uniform vec4 ev_a[20]; // segmento no chao: x, z ate x, z
uniform vec4 ev_b[20]; // instante, raio, forca, -
uniform int n_fo = 0;
uniform vec4 fo_a[12]; // x, z, raio, forca
uniform vec4 fo_b[12]; // velocidade x, z
uniform float agora = 0.0;
vec3 sopro(vec3 p, float gasta, float mola) {
	vec3 s = vec3(0.0);
	for (int i = 0; i < n_ev; i++) {
		vec4 a = ev_a[i], b = ev_b[i];
		vec2 v = a.zw - a.xy; float q = dot(v, v);
		vec2 d = p.xz - a.xy - v * (q > 0.01 ? clamp(dot(p.xz - a.xy, v) / q, 0.0, 1.0) : 0.0);
		float r = length(d);
		if (r >= b.y) continue;
		float u = r / b.y;
		// A frente da onda corre para fora e cada flor balanca quando ela chega.
		float tau = agora - b.x + log(1.0 - u * 0.97) / (b.y > 8.0 ? 2.4 : 8.0);
		if (tau < 0.0) continue;
		float f = b.z * (1.0 - u * u) * exp(-tau * gasta);
		s.y += f;
		s.xz += d / max(r, 0.15) * f * mix(1.0, cos(tau * 6.5), mola);
	}
	for (int i = 0; i < n_fo; i++) {
		vec4 a = fo_a[i];
		vec2 d = p.xz - a.xy; float r = length(d);
		if (r >= a.z) continue;
		float f = a.w * (1.0 - smoothstep(0.25, 1.0, r / a.z)); vec2 v = fo_b[i].xy; float l = length(v);
		s.y += f * min(l * 0.12, 1.0);
		s.xz += (d / max(r, 0.15) * 0.75 + v / max(l, 1.0) * min(l * 0.1, 1.0)) * f;
	}
	return s;
}

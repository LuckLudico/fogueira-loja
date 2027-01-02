shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, shadows_disabled;
// Duas copias que se soltam do item e voltam, cada uma para um lado.
instance uniform float lado = 1.0; uniform vec4 cor : source_color = vec4(0.62, 0.40, 1.0, 1.0); uniform float largo = 0.2;
varying float ido;
void vertex() { float u = fract(TIME * 0.38 + (lado > 0.0 ? 0.0 : 0.12)); ido = sin(u * 3.1416) * sin(u * 3.1416); VERTEX.x += lado * ido * largo; VERTEX.y += sin(VERTEX.y * 40.0 + TIME * 9.0) * 0.002 * ido; VERTEX += NORMAL * 0.0015; }
void fragment() { float f = pow(1.0 - abs(dot(normalize(NORMAL), normalize(VIEW))), 1.6); ALBEDO = cor.rgb * (0.16 + f * 1.3); ALPHA = clamp(smoothstep(0.03, 0.25, ido) * (1.0 - ido * 0.72), 0.0, 1.0); }

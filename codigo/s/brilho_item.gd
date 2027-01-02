class_name BrilhoItem
## Da vida aos itens: luz, fios e graos que se mexem em volta ou dentro deles.
## As posicoes sao fracoes da caixa do modelo (0 a 1), entao continuam valendo se o modelo mudar.
## veste(no, id) serve para o item no chao, no corpo, na Galeria e no bau. Lib.item ja chama sozinho.

const LONGE := 25.0
# m: jeito do shader  p/f: ponto e fim  r: raio  n: graos  x: fitas  q: forma do grao (0 brasa 1 estrela 2 bolha 3 risco 4 gota)
const FICHA := {
	mochila = {m = 1, p = Vector3(0.5, 0.80, 0.52), r = 0.52, n = 18, q = 1, v = 1.5, a = Color(0.42, 0.20, 0.95), b = Color(0.25, 0.75, 1.0), t = 1.1},
	flauta = {m = 2, p = Vector3(0.05, 0.12, 0.6), f = Vector3(0.95, 0.80, 0.6), n = 0, x = 5, a = Color(0.55, 1.0, 0.85), b = Color(0.15, 0.55, 0.70)},
	eco = {eco = true},
	tubo = {calor = true, p = Vector3(0.55, 0.78, 0.5), r = 0.75},
	prisma = {m = 5, p = Vector3(-0.25, 0.42, 0.5), n = 0, x = 6, a = Color.WHITE, b = Color.WHITE},
	ampola = {m = 6, p = Vector3(0.36, 0.34, 0.85), f = Vector3(0.66, 0.72, 0.85), r = 0.05, n = 12, x = 1, q = 2, v = 1.3, a = Color(1.0, 0.85, 0.45), b = Color(1.0, 0.55, 0.25), t = 0.9},
	seringa = {m = 6, p = Vector3(0.36, 0.34, 0.85), f = Vector3(0.66, 0.72, 0.85), r = 0.05, n = 12, x = 1, q = 2, v = 1.0, a = Color(0.55, 1.0, 0.45), b = Color(0.20, 0.95, 0.30), t = 0.9},
	pluma = {m = 7, p = Vector3(0.5, 1.0, 0.5), f = Vector3(0.45, 0.05, 0.5), r = 0.22, n = 10, x = 2, q = 3, v = 0.9, a = Color(0.75, 1.0, 1.0), b = Color(0.35, 0.80, 0.90), t = 0.9},
	ima = {m = 8, p = Vector3(0.14, 0.02, 0.5), f = Vector3(0.86, 0.02, 0.5), r = 0.30, n = 20, x = 6, q = 3, v = 1.6, a = Color(0.65, 0.85, 1.0), b = Color(1.0, 0.55, 0.35), t = 0.8},
	brasa = {m = 9, p = Vector3(0.3, 0.45, 0.5), f = Vector3(0.7, 0.6, 0.5), r = 0.25, n = 16, a = Color(1.0, 0.42, 0.08), b = Color(1.0, 0.16, 0.03), t = 1.3},
	fenix = {m = 9, p = Vector3(0.2, 0.55, 0.5), f = Vector3(0.8, 0.85, 0.5), r = 0.22, n = 18, a = Color(1.0, 0.62, 0.15), b = Color(1.0, 0.25, 0.05), t = 1.1},
	obsidiana = {m = 9, p = Vector3(0.38, 0.9, 0.5), f = Vector3(0.66, 1.0, 0.5), r = 0.07, n = 14, x = 0, a = Color(1.0, 0.45, 0.08), b = Color(0.9, 0.12, 0.02), t = 1.1},
	vela = {m = 10, p = Vector3(0.48, 1.0, 0.5), f = Vector3(0.49, 1.0, 0.5), r = 0.8, n = 0, x = 2, v = 1.0, a = Color(0.55, 0.50, 0.48), b = Color(0.16, 0.15, 0.17), t = 0.6},
	incenso = {m = 10, p = Vector3(0.5, 0.95, 0.5), f = Vector3(0.62, 0.93, 0.5), r = 1.0, n = 0, x = 3, v = 0.9, a = Color(0.60, 0.68, 0.80), b = Color(0.20, 0.24, 0.34), t = 0.75},
	elmo_vazio = {m = 10, p = Vector3(0.5, 0.50, 0.92), f = Vector3(0.68, 0.50, 0.90), r = 0.8, n = 0, x = 3, v = 1.1, a = Color(0.85, 0.06, 0.05), b = Color(0.14, 0.01, 0.02), t = 0.7},
	ions = {m = 11, p = Vector3(0.5, 0.22, 0.5), f = Vector3(0.5, 0.78, 0.5), r = 0.34, n = 6, x = 4, q = 1, v = 1.0, a = Color(0.35, 0.80, 1.0), b = Color(0.20, 0.45, 1.0), t = 1.3},
	bobina = {m = 11, p = Vector3(0.5, 0.92, 0.5), f = Vector3(0.5, 0.92, 0.5), r = 0.30, n = 5, x = 4, q = 1, v = 1.15, a = Color(0.50, 0.90, 1.0), b = Color(0.30, 0.50, 1.0), t = 1.3},
	reator = {m = 11, p = Vector3(0.5, 0.5, 1.25), f = Vector3(0.5, 0.5, 1.25), r = 0.30, n = 6, x = 4, q = 1, v = 0.9, a = Color(0.50, 0.90, 1.0), b = Color(0.95, 0.55, 0.25), t = 1.3},
	nucleo = {m = 11, p = Vector3(0.5, 0.45, 0.5), f = Vector3(0.5, 0.55, 0.5), r = 0.56, n = 10, x = 3, q = 1, v = 0.8, a = Color(1.0, 0.75, 0.25), b = Color(0.65, 0.35, 1.0), t = 1.3},
	cometa = {m = 12, p = Vector3(0.5, 0.30, 0.5), r = 0.42, n = 14, q = 1, v = 1.0, a = Color(0.80, 0.70, 1.0), b = Color(0.45, 0.60, 1.0), t = 1.3},
	aurora = {m = 12, p = Vector3(0.5, 0.45, 0.5), r = 0.42, n = 16, q = 1, v = 0.8, a = Color(1.0, 0.85, 0.40), b = Color(0.45, 1.0, 0.75), t = 1.4},
	ceu = {m = 12, p = Vector3(0.5, 0.48, 0.5), r = 0.38, n = 14, q = 1, v = 0.6, a = Color(1.0, 0.45, 0.90), b = Color(0.65, 0.30, 1.0), t = 1.4},
	anel = {m = 12, p = Vector3(0.5, 0.5, 0.5), r = 0.50, n = 10, q = 1, v = 0.5, a = Color(1.0, 0.85, 0.20), b = Color(0.60, 0.40, 0.95), t = 1.1},
	escama_alva = {m = 12, p = Vector3(0.5, 0.55, 0.6), r = 0.42, n = 12, q = 1, v = 0.5, a = Color(0.85, 0.95, 1.0), b = Color(0.55, 0.80, 1.0), t = 1.4},
	lua_partida = {m = 13, p = Vector3(0.44, 0.42, 0.6), f = Vector3(0.54, 0.34, 0.6), r = 0.1, n = 6, q = 4, v = 0.9, a = Color(0.85, 0.03, 0.05), b = Color(0.55, 0.01, 0.03), t = 0.75},
	gota = {m = 13, p = Vector3(0.46, 0.12, 0.6), f = Vector3(0.54, 0.10, 0.6), r = 0.1, n = 4, q = 4, v = 0.7, a = Color(1.0, 0.40, 0.35), b = Color(0.95, 0.25, 0.25), t = 1.1},
	calice = {m = 9, p = Vector3(0.3, 0.92, 0.5), f = Vector3(0.7, 0.95, 0.5), r = 0.14, n = 12, q = 1, v = 0.7, a = Color(1.0, 0.80, 0.35), b = Color(0.95, 0.25, 0.15), t = 1.1},
}
static var malha: ArrayMesh
static var pano: QuadMesh
static var mats := {}


static func tudo() -> ArrayMesh:
	if malha:
		return malha
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var n := 0
	for i in 31:
		var tipo := 0 if i < 24 else (1 if i < 30 else 2)
		var passos := 20 if tipo == 1 else 1
		for h in passos + 1:
			for x in 2:
				st.set_uv(Vector2(x, float(h) / passos))
				st.set_uv2(Vector2(i if tipo == 0 else i - 24 if tipo == 1 else 0, tipo))
				st.add_vertex(Vector3.ZERO)
		for h in passos:
			var a := n + h * 2
			for q: int in [a, a + 1, a + 2, a + 1, a + 3, a + 2]:
				st.add_index(q)
		n += (passos + 1) * 2
	malha = st.commit()
	return malha


static func material(id: String, caixa: AABB) -> ShaderMaterial:
	## Um so por tipo de item, repartido entre todos os iguais.
	if id in mats:
		return mats[id]
	var f: Dictionary = FICHA[id]
	var s := ShaderMaterial.new()
	s.shader = load("res://shaders/brilho_%s.gdshader" % ("eco" if f.has("eco") else "calor" if f.has("calor") else "item"))
	if f.has("eco"):
		s.set_shader_parameter("largo", caixa.size.x * 0.75)
	else:
		s.set_shader_parameter("blot", load("res://assets/world/noise.png"))
	if f.has("m"):
		var v := {modo = f.m, b0 = caixa.position, bs = caixa.size, ponto = f.p, fim = f.get("f", f.p), raio = f.get("r", 0.3), ligeiro = f.get("v", 1.0),
			porte = f.get("t", 1.0), forma = f.get("q", 0), graos = mini(f.n, 24), fitas = f.get("x", 0), cor_a = f.a, cor_b = f.b}
		for k: String in v:
			s.set_shader_parameter(k, v[k])
	mats[id] = s
	return s


static func veste(no: Node3D, id: String) -> void:
	id = id.trim_suffix("_corpo")
	if id not in FICHA or not no is MeshInstance3D or no.has_node("brilho"):
		return
	var base := no as MeshInstance3D
	var f: Dictionary = FICHA[id]
	var caixa := base.mesh.get_aabb()
	var lado := caixa.get_longest_axis_size()
	for i in 2 if f.has("eco") else 1:
		var m := MeshInstance3D.new()
		m.name = "brilho" if i == 0 else "brilho2"
		m.material_override = material(id, caixa)
		m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		m.layers = base.layers
		m.visibility_range_end = LONGE
		if f.has("eco"):
			m.mesh = base.mesh
			m.extra_cull_margin = lado
			base.add_child(m)
			m.set_instance_shader_parameter("lado", 1.0 - 2.0 * i)
			continue
		if f.has("calor"):
			if not pano:
				pano = QuadMesh.new()
				pano.size = Vector2.ONE
				pano.center_offset = Vector3(0, 0.5, 0)
			m.mesh = pano
			m.scale = Vector3.ONE * lado * f.r
			m.position = caixa.position + caixa.size * f.p
		else:
			m.mesh = tudo()
			m.custom_aabb = caixa.grow(lado * 0.8)
		base.add_child(m)

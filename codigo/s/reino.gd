class_name Reino
extends World
## Reino do Juramento: castelo, catedral, vila e a Jura, a espada de 210 metros que Alvorn guarda.
## O desenho do mapa vem de assets/world/reino41 (altura.res, mapa.json, pecas). O que faltar usa pedra de outros mundos.

const NOME := "Reino do Juramento"
const POVO := ["vazio", "padre", "gargula", "mimico", "ginete", "ogro", "espadachim"]
const MODELOS := ["vazio", "padre", "gargula", "mimico", "ginete", "ogro", "espadachim", "carrasco", "alvorn"]
const PASTA := "res://assets/world/reino41/"
const ARENA := 75.0
const MURO := 84.0
## peca -> lugar (x, z), giro, raio plano, altura e a pedra provisoria
const LUGAR := {
	portao = [Vector2(0, 350), 0.0, 24.0, 46.0, "aqueduto"],
	castelo = [Vector2(-215, 60), 1.3, 46.0, 62.0, "fortaleza"],
	catedral = [Vector2(225, 45), -1.4, 40.0, 70.0, "orgao"],
	arvore = [Vector2(-150, 115), 0.6, 26.0, 60.0, "toco_mae"],
	torre = [Vector2(290, -150), -0.9, 20.0, 60.0, "torreira"],
	cemiterio = [Vector2(-280, -140), 0.8, 42.0, 40.0, "dragoneira"],
	jura = [Vector2(0, -200), 0.0, ARENA, 210.0, "espada"],
}
const VILA := Vector2(120, 140)
const PONTE := Vector2(0, 235)
const JURA := Vector3(0, 0, -200)
const ESTRADA := 110.0
static var mapa_ := {}

var mapa := {}
var onde := {}                 # peca -> Transform3D
var punho := 150.0             # altura da base do punho da Jura
var estrada: Array[Vector3] = []
var sinos: Array[Vector3] = []
var velas: Array[Vector3] = []
var cranios: Array[Vector3] = []
var fonte := Vector3.ZERO
var mago := Vector3.ZERO       # alto da torre
var muro: ShaderMaterial
var muro_no: MeshInstance3D
var correntes: Array[Dictionary] = []


static func card() -> Dictionary:
	return BIOMES[7]


func _init(_stage := 7, seed_ := 1) -> void:
	super(7, seed_)
	if mapa_.is_empty() and FileAccess.file_exists(PASTA + "mapa.json"):
		var j: Variant = JSON.parse_string(FileAccess.get_file_as_string(PASTA + "mapa.json"))
		if j is Dictionary:
			mapa_ = j
	mapa = mapa_


func lugar(id: String) -> Vector2:
	var q: Dictionary = mapa.get("pecas", {}).get(id, {})
	if "p" in q:
		return Vector2(q.p[0], q.p[-1])
	return LUGAR[id][0] if id in LUGAR else VILA if id == "vila" else PONTE


func giro(id: String) -> float:
	return float(mapa.get("pecas", {}).get(id, {}).get("giro", LUGAR[id][1] if id in LUGAR else 0.0))


func jura() -> Vector3:
	var q := lugar("jura")
	return on(q.x, q.y)


func build() -> void:
	me = self
	Corpo.chama(MODELOS)
	var j := lugar("jura")
	var c: Array = mapa.get("chegada", [0, 388])
	start = Vector2(c[0], c[-1])
	temple_at = Vector3(j.x, 0, j.y)
	keep = [Vector3(start.x, start.y, 14), Vector3(j.x, j.y, ARENA + 6)]
	for id: String in LUGAR:
		if id != "jura":
			var q := lugar(id)
			altars.append(Vector4(q.x, q.y, LUGAR[id][2], 0))
			keep.append(Vector3(q.x, q.y, LUGAR[id][2] + 4))
	var v := lugar("vila")
	altars.append(Vector4(v.x, v.y, 30, 0))
	keep.append(Vector3(v.x, v.y, 34))
	for i in 3:
		# Lagos rasos onde nao ha construcao.
		var q: Vector2 = [Vector2(-60, 90), Vector2(60, -60), Vector2(-150, -300)][i]
		lakes.append(Vector4(q.x, q.y, [20.0, 15.0, 26.0][i], 0))
		keep.append(Vector3(q.x, q.y, [20.0, 15.0, 26.0][i]))
	var via: Array = mapa.get("estrada", [])
	if via.is_empty():
		for i in 48:
			var a := i * TAU / 48
			via.append([cos(a) * ESTRADA, sin(a) * ESTRADA])
	for q: Array in via:
		estrada.append(Vector3(q[0], 0, q[-1]))
	add_child(prints)
	sky()
	await rest()
	await terrain()
	await rest()
	water()
	titans()
	await rest()
	ponte()
	vila()
	await rest()
	for i in estrada.size():
		var a := estrada[i]
		var b := estrada[(i + 1) % estrada.size()]
		for k in ceili(a.distance_to(b) / 6.0):
			var p := a.lerp(b, k * 6.0 / maxf(a.distance_to(b), 0.1))
			claim(p.x, p.z, 3.4)
		estrada[i] = on(a.x, a.z)
	pontos()
	rocks()
	await rest()
	trees()
	await rest()
	trunks()
	await rest()
	for i in 2400:
		var q := spot(2.2)
		if q != Vector3.INF and level(q) == -INF and way_out(q):
			spots.append(q)
			claim(q.x, q.z, 1.7)
		if spots.size() > 150:
			break
	skyline()
	await cover()
	muralha()
	weather()
	air()
	add_child(Clima.new(self))
	add_child(Teto.new(self))
	tumble()
	show_bare()
	temple_at = jura()
	ready_ = true


func height_raw(a: FastNoiseLite, b: FastNoiseLite, _w: FastNoiseLite, x: float, z: float) -> float:
	# Colinas largas; o desfiladeiro da ponte corta o mapa de lado a lado e acaba perto das beiradas.
	var s: float = b.get_noise_2d(x, z)
	var t: float = a.get_noise_2d(x, z) * 3.0 + 1.0
	var y: float = 9.0 + a.get_noise_2d(x * 0.35, z * 0.35) * 13.0 + s * 0.6 + (floorf(t) + smoothstep(0.55, 0.95, t - floorf(t))) * 2.6
	var meio: float = 235.0 + sin(x * 0.011) * 14.0
	var fundo: float = 1.0 - smoothstep(26.0, 58.0, absf(z - meio))
	y -= 34.0 * fundo * (1.0 - smoothstep(210.0, 330.0, absf(x)))
	return y


func terrain() -> void:
	await super()
	if not ResourceLoader.exists(PASTA + "altura.res"):
		return
	# Terreno esculpido: 721 x 721 alturas, de metro e meio em metro e meio.
	var r: Resource = load(PASTA + "altura.res")
	var novo := PackedFloat32Array()
	if r is Image:
		var im: Image = r
		if im.get_format() != Image.FORMAT_RF:
			im = im.duplicate()
			im.convert(Image.FORMAT_RF)
		novo = im.get_data().to_float32_array()
	elif r.get("alturas") is PackedFloat32Array:
		novo = r.get("alturas")
	if novo.size() != N * N:
		push_warning("altura.res: esperava %d alturas, vieram %d" % [N * N, novo.size()])
		return
	for n in find_children("Chao*", "", false, false):
		n.queue_free()
	# Costura com o chao distante na beirada.
	for j in N:
		for i in N:
			var x := i * STEP - SIZE / 2
			var z := j * STEP - SIZE / 2
			var m := maxf(absf(x), absf(z))
			if m > SIZE / 2 - 50:
				novo[j * N + i] = lerpf(novo[j * N + i], hs[j * N + i], smoothstep(SIZE / 2 - 50, SIZE / 2 - 3, m))
	hs = novo
	await skin_ground()


func sky() -> void:
	super()
	roof.set_shader_parameter("clouds", 0.72)
	env.fog_density = mist_ * 1.1
	env.adjustment_saturation = 1.0


# ------------------------------------------------------------------ Construcoes
func titans() -> void:
	for id: String in LUGAR:
		var q := lugar(id)
		var d: Array = LUGAR[id]
		var s := 1.0
		var qual := id
		if not Titas.tem(id):
			qual = d[4]
			var box := Titas.malha(qual).get_aabb()
			s = float(d[3]) / maxf(box.end.y, 1.0)
			if id != "jura":
				s = minf(s, float(d[2]) * 1.15 / maxf(maxf(box.size.x, box.size.z) / 2, 1.0))
		ergue(id, qual, Transform3D(Basis(Vector3.UP, giro(id)).scaled(Vector3.ONE * s), on(q.x, q.y)))
	var p: Dictionary = Titas.info.get("jura", {}).get("pontos", {})
	punho = float(mapa.get("punho", p.get("punho", [0, 150.0, 0])[1]))


func ergue(id: String, qual: String, t: Transform3D) -> void:
	onde[id] = t
	var mat := ruin()
	var m := Lib.piece(self, Titas.arquivo(qual), qual, mat)
	m.transform = t
	m.set_meta("tita", id)
	m.add_to_group("gigante")
	m.lod_bias = 4.0
	Titas.vivo(m, qual, self)
	var f := (Lib.parts(Titas.arquivo(qual))[qual + "_c"] as Mesh).get_faces()
	for v in f.size():
		f[v] = t.basis * f[v]
	var cs := ConcavePolygonShape3D.new()
	cs.backface_collision = true
	cs.set_faces(f)
	solid_seen.append([f, Transform3D(Basis(), t.origin)])
	block(cs, Transform3D(Basis(), t.origin), "pedra")
	for o: Array in Titas.planta(qual):
		var c := t * Vector3(o[0], 0, o[1])
		claim(c.x, c.z, 2.2 * t.basis.get_scale().x)


func caixa(tam: Vector3, t: Transform3D, mat: Material) -> void:
	var m := MeshInstance3D.new()
	var b := BoxMesh.new()
	b.size = tam
	m.mesh = b
	m.material_override = mat
	m.transform = t
	add_child(m)
	var s := BoxShape3D.new()
	s.size = tam
	block(s, t, "pedra")


func ponte() -> void:
	## Ponte do Juramento: 150 m por cima do desfiladeiro.
	var q := lugar("ponte")
	if Titas.tem("ponte"):
		ergue("ponte", "ponte", Transform3D(Basis(Vector3.UP, giro("ponte")), on(q.x, q.y + 75)))
		return
	var mat := ruin()
	var a := on(q.x, q.y + 74)
	var b := on(q.x, q.y - 74)
	onde["ponte"] = Transform3D(Basis(), (a + b) / 2)
	for i in 15:
		var u := (i + 0.5) / 15.0
		var p := a.lerp(b, u) + Vector3.UP * (sin(u * PI) * 5.0 - 0.9)
		var p2 := a.lerp(b, u + 0.02) + Vector3.UP * (sin((u + 0.02) * PI) * 5.0 - 0.9)
		var g := Transform3D(Basis.looking_at(p2 - p, Vector3.UP), p)
		caixa(Vector3(9.5, 1.8, 10.3), g, mat)
		for x: float in [-4.6, 4.6]:
			caixa(Vector3(0.7, 1.1, 10.3), g * Transform3D(Basis(), Vector3(x, 1.4, 0)), mat)
		var y := h(p.x, p.z) - 2
		if i % 3 == 1 and p.y - y > 1.5:
			caixa(Vector3(6.0, p.y - y, 3.2), Transform3D(Basis(), Vector3(p.x, (p.y + y) / 2 - 0.8, p.z)), mat)


func vila() -> void:
	## Vila Calada: nove casas em volta de um poco.
	var q := lugar("vila")
	if Titas.tem("vila"):
		ergue("vila", "vila", Transform3D(Basis(Vector3.UP, giro("vila")), on(q.x, q.y)))
		return
	onde["vila"] = Transform3D(Basis(), on(q.x, q.y))
	var mat := ruin()
	for i in 9:
		var a := i * TAU / 9 + 0.2
		var r := 20.0 + 5.0 * (i % 2)
		var p := on(q.x + cos(a) * r, q.y + sin(a) * r)
		var g := Transform3D(Basis(Vector3.UP, -a + PI / 2), p)
		for x: float in [-3.0, 3.0]:
			caixa(Vector3(0.5, 4.2, 7.0), g * Transform3D(Basis(), Vector3(x, 1.7, 0)), mat)
			caixa(Vector3(4.2, 0.35, 8.0), g * Transform3D(Basis(Vector3.BACK, -0.7 * signf(x)), Vector3(x * 0.53, 4.9, 0)), mat)
		caixa(Vector3(6.0, 4.2, 0.5), g * Transform3D(Basis(), Vector3(0, 1.7, 3.3)), mat)
		claim(p.x, p.z, 5)


func lado(id: String, longe: float, a := 0.0) -> Vector3:
	## Ponto livre ao pe de uma construcao, do lado que olha para o meio do mapa.
	var q := lugar(id)
	var v := (-q).normalized().rotated(a) * longe
	return on(q.x + v.x, q.y + v.y)


func lista(nome_: String) -> Array[Vector3]:
	var o: Array[Vector3] = []
	for q: Array in mapa.get(nome_, []):
		o.append(Vector3(q[0], q[1], q[2]) if q.size() > 2 else on(q[0], q[1]))
	return o


func pontos() -> void:
	sinos = lista("sinos")
	if sinos.size() < 2:
		sinos = [lado("castelo", 50), lado("catedral", 46)]
	velas = lista("velas")
	if velas.size() < 13:
		velas.clear()
		for i in 13:
			velas.append(lado("catedral", 52, (i - 6) * 0.07))
	cranios = lista("cranios")
	if cranios.size() < 7:
		cranios.clear()
		for i in 7:
			cranios.append(lado("cemiterio", 40.0 + 7.0 * (i % 2), (i - 3) * 0.33))
	var f := lista("fonte")
	fonte = f[0] if f else lado("arvore", 30)
	f = lista("mago")
	mago = f[0] if f else (onde["torre"] as Transform3D).origin + Vector3.UP * 42
	for p in sinos + velas + cranios + [fonte]:
		claim(p.x, p.z, 2.0)


# ------------------------------------------------------------------ Nevoa e correntes da Jura
func muralha() -> void:
	var o := jura()
	muro_no = MeshInstance3D.new()
	var c := CylinderMesh.new()
	c.top_radius = MURO + 6
	c.bottom_radius = MURO
	c.height = 64
	c.cap_top = false
	c.cap_bottom = false
	c.radial_segments = 96
	c.rings = 1
	muro_no.mesh = c
	muro = ShaderMaterial.new()
	muro.shader = load("res://shaders/nevoa_muro.gdshader")
	muro.set_shader_parameter("blot", load("res://assets/world/noise.png"))
	muro_no.material_override = muro
	muro_no.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	muro_no.position = o + Vector3.UP * 26
	add_child(muro_no)
	var ferro := StandardMaterial3D.new()
	ferro.albedo_color = Color(0.20, 0.18, 0.18)
	ferro.metallic = 0.75
	ferro.roughness = 0.5
	var elo := TorusMesh.new()
	elo.inner_radius = 0.85
	elo.outer_radius = 1.45
	elo.rings = 14
	elo.ring_segments = 8
	elo.material = ferro
	for i in 4:
		var a := PI / 4 + i * PI / 2
		var pe := on(o.x + cos(a) * (MURO + 9), o.z + sin(a) * (MURO + 9))
		var alto := o + Vector3(cos(a) * 3.0, punho * 0.78, sin(a) * 3.0)
		var n := 62
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.mesh = elo
		mm.instance_count = n
		var m := MultiMeshInstance3D.new()
		m.multimesh = mm
		m.custom_aabb = AABB(Vector3(-130, -30, -330), Vector3(260, 260, 260))
		add_child(m)
		correntes.append({no = m, a = alto, b = pe, n = n, solta = -1.0})
		pendura(correntes[-1], 0.0)


func pendura(c: Dictionary, cai: float) -> void:
	## Curva da corrente; "cai" em segundos desde que arrebentou la em cima.
	var mm: MultiMesh = (c.no as MultiMeshInstance3D).multimesh
	var a: Vector3 = c.a
	var b: Vector3 = c.b
	var antes := a
	for i in int(c.n):
		var u := (i + 0.5) / float(c.n)
		var p := a.lerp(b, u) - Vector3.UP * sin(u * PI) * 16.0
		if cai > 0:
			p.y = maxf(p.y - 14.0 * cai * cai * (1.1 - u), h(p.x, p.z) + 0.5)
		var v := (p - antes).normalized() if p.distance_to(antes) > 0.01 else Vector3.DOWN
		antes = p
		var z := v.cross(Vector3.UP).normalized() if absf(v.y) < 0.99 else Vector3.RIGHT
		var y := z.cross(v).normalized()
		if i % 2:
			var q := y
			y = z
			z = -q
		mm.set_instance_transform(i, Transform3D(Basis(v * 1.35, y, z), p))


func rompe(i: int) -> void:
	if i >= correntes.size() or correntes[i].solta >= 0:
		return
	correntes[i].solta = 0.0
	var a: Vector3 = correntes[i].a
	Fx.boom(a, Jurado.NEVOA, 9)
	Fx.sparks(a, Color(1, 0.6, 0.3), 40, 16, 0.25, 1.4)
	Sfx.far("crack", a, 8, 0.6)
	Sfx.far("boom", a, 6, 0.5)
	Fx.jolt(0.9)


func _process(d: float) -> void:
	super(d)
	for c in correntes:
		if c.solta >= 0 and c.solta < 5:
			c.solta += d
			pendura(c, c.solta)

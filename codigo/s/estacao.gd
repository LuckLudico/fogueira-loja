class_name Estacao
extends World
## Estacao da Atlas em orbita: sala criogenica, ponte com a janela para o mundo escolhido e a baia de lancamento.

const SEATS := [-3.0, 3.0, -9.0, 9.0]     # x de cada lugar, no quarto e nas escotilhas
const HATCH := -23.1
const CA := Vector3(0, 0, 10.5)      # sala criogenica
const CB := Vector3(0, 0, -15)       # ponte
const RA := 10.8
const SIDE := 97.5            # rumo do corredor em T, visto do meio da sala criogenica
const WAY := SIDE + 90        # rumo da sala da espada, visto do corredor
const CC := Vector3(26.233, 0, -8.587)    # sala da espada, numa ponta do corredor em T
const CM := Vector3(30.279, 0, 22.147)    # sala dos mutagenicos, na outra
const RB := 15.0
const BED := [-19.0, 19.0, -57.0, 57.0]     # angulo de cada berco em volta da maquina
const LAMP := 6.75            # altura da lente dos farois das escotilhas
const DECK := -9.0            # piso da baia de lancamento
const POD_Z := -26.3
const TUBE_Z := -29.1
const SUN := Vector3(0.74, 0.46, 0.30)
const RASGO := Vector3(-0.18, 0.97, -0.17)     # lado arrancado da Terra: no alto, longe da queda da capsula
var id := 0
var game: Game
var deck_y := 0.0
var beds_ := []               # um berco por lugar: {kind, n, lid...}
var leaves: Array[Node3D] = []
var gap_ := 0.0               # porta entre as salas
var gap2 := 0.0               # porta do corredor
var gates2 := {}              # corredor, espada e mutagenicos: {n, leaves, gap, at, yaw}
var vault := Node3D.new()     # a sala da espada
var mut: Mutagenicos
var sign2: Label3D
var bar2: Node                 # tranca da porta da espada
var holo_: Node3D
var annex := Node3D.new()     # so aparece com a porta aberta ou com alguem dentro
var relic: Relicario
var porta_ := false              # as tres Lascas estao abrindo a rota do Reino
var tele: Teleporte           # sala do teleporte, do outro lado
var signs: Array[Label3D] = []
var hues: Array[OmniLight3D] = []
var plates: Array[Node3D] = []
var seats_: Array[Node3D] = []
var hatches: Array[Interact] = []
var gates := []
var claws: Array[Node3D] = []
var naves := {}
var globe: Planeta
var tiny: Planeta
var out_ := Node3D.new()      # por fora
var in_ := Node3D.new()
var ring_: Node3D
var film: Filme
var act := ""
var at := 0.0
var did := {}
var alarm: Array[OmniLight3D] = []
var bridges: Array[Node3D] = []
var rails: Array[Node3D] = []
var drops := []               # por lugar: altura da doca e a rampa do Rex


func _init(n := 0) -> void:
	id = n if n >= 6 else n % 6
	biome = World.deal(id)
	rng.seed = 7


func h(x: float, z: float) -> float:
	if act != "queda" or deck_y < -100 or plates.is_empty():
		return deck_y
	# Na baia o piso tem tres alturas: a plataforma, a ponte (ou a rampa do Rex) e o chao.
	for i in 4:
		var w := absf(x - SEATS[i])
		if w > 2.9:
			continue
		var p := holder(i)
		if not p:
			continue
		var y: float = plates[i].position.y
		var out := HATCH - z
		if Vector2(w, out).length() < 1.9 or land_t < 0:
			return y
		if p is Rex:
			var run := sqrt(maxf(1.75 * 1.75 - drops[i] * drops[i], 0.1))
			return lerpf(y, DECK, clampf((out - 1.74) / run, 0, 1)) if out > 0 and w < 1.5 else DECK
		return y if out > 0 and w < 1.25 else DECK
	return DECK if land_t > 0 else deck_y


func up(_x: float, _z: float) -> Vector3:
	return Vector3.UP


func heaven(_d: float) -> void:
	pass


func build() -> void:
	me = self
	light = 0.9
	hs.resize(N * N)
	hs.fill(0)
	temple_at = Vector3(0, 0, -400)
	add_child(prints)
	sky()
	add_child(in_)
	add_child(out_)
	await rest()
	await rooms_()
	await rest()
	things()
	await rest()
	reliquary()
	await rest()
	mut = Mutagenicos.new(self)
	mut.build()
	await rest()
	tele = Teleporte.new(self)
	tele.build()
	await rest()
	for i in 4:
		berth(i)
		await rest()
	bay()
	shells(self)
	outside()
	solids_()
	ready_ = true
	RenderingServer.global_shader_parameter_set("airy", Color(0.05, 0.07, 0.10))


func sky() -> void:
	super()
	roof = ShaderMaterial.new()
	roof.shader = load("res://shaders/espaco.gdshader")
	roof.set_shader_parameter("blot", load("res://assets/world/noise.png"))
	roof.set_shader_parameter("sun", SUN)
	env.sky.sky_material = roof
	env.fog_enabled = false
	env.volumetric_fog_enabled = false
	env.ambient_light_color = Color(0.30, 0.44, 0.66)
	env.ambient_light_energy = 0.42
	env.adjustment_saturation = 1.05
	env.sdfgi_enabled = false
	env.ssr_enabled = false
	sun.basis = Basis.looking_at(-SUN.normalized(), Vector3.UP)
	sun.light_color = Color(1.0, 0.93, 0.82)
	sun.light_energy = 1.3


# ------------------------------------------------------------------ Construcao

func piece(sala: int, part_: String, p: Vector3, yaw := 0.0, on_: Node3D = null) -> Node3D:
	var n := Node3D.new()
	(on_ if on_ else in_).add_child(n)
	n.position = p
	n.rotation.y = yaw
	var m := Lib.crafted(n, "world/estacao_sala%d" % sala, part_, 0.30, 1.0, 2.4, 0.4)
	m.set_instance_shader_parameter("tint", Vector3(0.40, 0.46, 0.55) if sala == 1 else Vector3(0.62, 0.68, 0.76))
	return n


func glow_(p: Vector3, c: Color, r: float, e: float, on_: Node3D = null) -> OmniLight3D:
	var l := OmniLight3D.new()
	l.light_color = c
	l.omni_range = r
	l.light_energy = e
	l.position = p
	l.light_specular = 0.6
	(on_ if on_ else in_).add_child(l)
	return l


func beside(g: float, doors: Array) -> String:
	## Gomo vizinho de uma porta de correr: a moldura entra 1,5 m nele, entao vai uma parede aparada no lugar.
	for d: float in doors:
		var o := wrapf(g - d, -180, 180)
		if absf(absf(o) - 15) < 4:
			var k := Lib.parts("world/est_muroA")
			if "pa" not in k:
				k.pa = load("res://assets/world/est_pa.res")
				k.pb = load("res://assets/world/est_pb.res")
			return "pa" if o > 0 else "pb"
	return ""


func round_(set_: String, part_: String, c: Vector3, deg: float, y := 0.0, on_: Node3D = null) -> Node3D:
	## Peca em gomo: o meio da sala e a origem dela. Zero grau olha para +z.
	var n := Node3D.new()
	(on_ if on_ else in_).add_child(n)
	n.position = c + Vector3.UP * y
	n.rotation.y = deg_to_rad(deg)
	Lib.crafted(n, "world/est_" + set_, part_, 0.30, 0.9, 2.6, 0.35)
	return n


func polar(c: Vector3, deg: float, r: float, y := 0.0) -> Vector3:
	return c + Vector3(sin(deg_to_rad(deg)) * r, y, cos(deg_to_rad(deg)) * r)


func screen(p: Vector3, yaw: float, tilt: float, w: float, h_: float, tone := Color(0.30, 0.80, 1.0), power := 1.0) -> void:
	var m := MeshInstance3D.new()
	var q := QuadMesh.new()
	q.size = Vector2(w, h_)
	m.mesh = q
	m.material_override = holo_mat
	m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	m.basis = Basis(Vector3.UP, yaw) * Basis(Vector3.RIGHT, tilt)
	m.position = p
	m.set_instance_shader_parameter("seed", rng.randf())
	m.set_instance_shader_parameter("tone", tone)
	m.set_instance_shader_parameter("power", power)
	m.set_instance_shader_parameter("ratio", Vector2(w / h_, 1))
	in_.add_child(m)


func shaft(p: Vector3, r0: float, r1: float, tall_: float, tone: Color, k: float) -> void:
	var m := MeshInstance3D.new()
	var q := CylinderMesh.new()
	q.top_radius = r0
	q.bottom_radius = r1
	q.height = tall_
	q.cap_top = false
	q.cap_bottom = false
	q.radial_segments = 48
	m.mesh = q
	var s := ShaderMaterial.new()
	s.shader = load("res://shaders/facho.gdshader")
	s.set_shader_parameter("blot", load("res://assets/world/noise.png"))
	s.set_shader_parameter("tone", tone)
	s.set_shader_parameter("k", k)
	m.material_override = s
	m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	m.position = p - Vector3.UP * tall_ / 2
	in_.add_child(m)


func spot_(p: Vector3, c: Color, r: float, e: float, wide_: float, shade := false) -> SpotLight3D:
	var l := SpotLight3D.new()
	l.light_color = c
	l.spot_range = r
	l.light_energy = e
	l.spot_angle = wide_
	l.spot_attenuation = 0.8
	l.shadow_enabled = shade and Cfg.v.shade > 0
	l.shadow_blur = 1.6
	l.light_volumetric_fog_energy = 2.0
	l.position = p
	l.rotation.x = -PI / 2
	in_.add_child(l)
	return l


func deck(c: Vector3, r: float, gap_r: float, wedges_: float, holes: Array) -> void:
	var m := MeshInstance3D.new()
	var q := PlaneMesh.new()
	q.size = Vector2.ONE * r * 2
	m.mesh = q
	var s := ShaderMaterial.new()
	s.shader = load("res://shaders/conves.gdshader")
	s.set_shader_parameter("detail", load("res://assets/world/detalhe.png"))
	s.set_shader_parameter("blot", load("res://assets/world/noise.png"))
	s.set_shader_parameter("radius", r)
	s.set_shader_parameter("step_r", gap_r)
	s.set_shader_parameter("wedges", wedges_)
	s.set_shader_parameter("holes", holes)
	m.material_override = s
	m.position = c
	in_.add_child(m)


const BLUE := Color(0.42, 0.78, 1.0)
const COLD := Color(0.74, 0.90, 1.0)
var holo_mat := ShaderMaterial.new()
var core_: Node3D


func rooms_() -> void:
	holo_mat.shader = load("res://shaders/tela.gdshader")
	holo_mat.set_shader_parameter("blot", load("res://assets/world/noise.png"))
	# Sala criogenica: 24 gomos, a porta fica em -z.
	var a := ["a", "c", "b", "a", "d", "b"]
	for i in 24:
		var g := i * 15.0 + 7.5
		round_("tetoA", "g%d" % (i % 2), CA, g)
		if absf(g - 180) < 8 or absf(absf(wrapf(g, -180, 180)) - SIDE) < 4:
			continue
		var kind_: String = "b" if absf(absf(wrapf(g, -180, 180)) - 97.5) < 16 else a[i % 6]
		kind_ = beside(g, [SIDE, -SIDE]) if beside(g, [SIDE, -SIDE]) else kind_
		round_("muroA", kind_, CA, g)
		if kind_ == "b":
			screen(polar(CA, g, RA - 0.12, 2.32), deg_to_rad(g) + PI, 0, 1.95, 1.25)
	round_("tetoA", "anel", CA, 0)
	deck(CA, 11.0, 1.55, 24, [Vector4(), Vector4(), Vector4(), Vector4()])
	await rest()
	# Ponte: 30 gomos; 216 graus sao janela.
	for i in 30:
		var g := i * 12.0 + 6.0
		var front := absf(g - 180) < 108
		round_("tetoB", "f" if front else "g%d" % (i % 2), CB, g)
		if front or g < 12 or g > 348:
			continue
		var kind_: String = ["b", "d", "b", "c", "b"][int((g if g < 180 else 360 - g) / 12) - 1]
		round_("muroB", kind_, CB, g)
		if kind_ == "b":
			screen(polar(CB, g, RB - 0.12, 2.25), deg_to_rad(g) + PI, 0, 2.2, 1.5)
			screen(polar(CB, g, RB - 0.12, 4.35), deg_to_rad(g) + PI, 0, 2.2, 1.9, Color(0.30, 0.80, 1.0) if i % 2 else Color(0.42, 0.62, 1.0))
	round_("tetoB", "anel", CB, 0)
	round_("janela", "moldura", CB, 180)
	round_("janela", "proa", CB, 180)
	for q in [["janela", "vidro_c", 180.0], ["ponte", "guarda_vidro", 90.0], ["ponte", "guarda_vidro", -90.0]]:
		var n := Lib.piece(in_, "world/est_" + q[0], q[1], pane())
		n.position = CB
		n.rotation.y = deg_to_rad(q[2])
		n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var shine := Lib.piece(in_, "world/est_janela", "vidro_c", pane())
	shine.position = CB
	shine.rotation.y = PI
	shine.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(Espelho.new(self, shine))
	var holes := []
	for x: float in SEATS:
		holes.append(Vector4(x, HATCH - CB.z, 1.62, 0))
	deck(CB + Vector3.DOWN * 0.004, 15.25, 1.9, 30, holes)
	# Porta entre as duas e o que sobra em cima dela.
	piece(1, "porta", Vector3(0, 0, -0.15))
	for s in [-1.0, 1.0]:
		leaves.append(piece(1, "folha", Vector3(1.0 * s, 0, -0.15), 0.0 if s < 0 else PI))
		piece(1, "parede_c", Vector3(1.5 * s, 4.1, -0.35), PI)
		var n := piece(1, "parede_a", Vector3(1.5 * s, 4.1, 0.05), 0)
		n.scale.y = 0.35


static func pane() -> StandardMaterial3D:
	var g := StandardMaterial3D.new()
	g.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	g.albedo_color = Color(0.45, 0.75, 0.95, 0.07)
	g.roughness = 0.04
	g.metallic_specular = 0.8
	g.rim_enabled = true
	g.rim = 0.35
	g.cull_mode = BaseMaterial3D.CULL_DISABLED
	return g


func things() -> void:
	# Maquina pendurada: o coracao que mantem todo mundo vivo no gelo.
	round_("nucleo", "coluna", CA, 0)
	core_ = round_("nucleo", "ourico", CA, 0, 5.05)
	spot_(CA + Vector3.UP * 6.3, COLD, 12, 7.0, 62, true)
	glow_(CA + Vector3(0, 3.6, 0), BLUE, 9.5, 1.7)
	shaft(CA + Vector3.UP * 6.2, 3.1, 5.6, 6.2, BLUE, 0.13)
	for s in [-1.0, 1.0]:
		glow_(polar(CA, 97 * s, 8.6, 2.4), BLUE, 5.5, 1.3)
		glow_(polar(CA, 150 * s, 8.0, 3.8), Color(1.0, 0.70, 0.42), 5.0, 0.7)
		piece(2, "caixa", polar(CA, 146 * s, 8.4), 0.5 * s)
		piece(2, "caixa", polar(CA, 137 * s, 8.6), 0.9 * s)
		piece(2, "caixa", polar(CA, 142 * s, 8.6, 0.75), 0.2 * s)
		piece(2, "armario", polar(CA, 121 * s, 9.3), deg_to_rad(121 * s) + PI)
	# Ponte: estrado, mesas curvas, telas no ar e o mundo no meio.
	round_("ponte", "estrado", CB, 0)
	round_("ponte", "projetor", CB, 0)
	for s in [-1.0, 1.0]:
		round_("ponte", "mesa_c", CB, 90 * s, 0.13)
		round_("ponte", "guarda", CB, 90 * s)
		for j in [-30.0, 0.0, 30.0]:
			var g: float = 90 * s + j
			screen(polar(CB, g, 4.02, 1.98), deg_to_rad(g) + PI, -0.20, 1.75, 0.95, Color(0.30, 0.80, 1.0) if j else Color(0.45, 0.70, 1.0), 1.0)
		for j in [-20.0, 20.0]:
			piece(2, "cadeira", polar(CB, 90 * s + j, 2.75, 0.13), deg_to_rad(90 * s + j) + PI)
		glow_(polar(CB, 90 * s, 3.4, 2.3), BLUE, 4.6, 1.3)
		glow_(polar(CB, 46 * s, 12.6, 3.0), BLUE, 8.0, 1.5)
	spot_(CB + Vector3.UP * 7.0, COLD, 13, 6.0, 64, true)
	glow_(CB + Vector3(0, 6.0, 0), BLUE, 13.0, 1.5)
	shaft(CB + Vector3.UP * 6.7, 5.3, 6.6, 6.7, BLUE, 0.075)
	var hue: Color = Planeta.LOOK[Planeta.OF[id]][0]
	hues.append(glow_(Vector3(-5, 4.2, -26.0), hue.lerp(COLD, 0.35), 13.0, 1.5))
	hues.append(glow_(Vector3(7, 4.2, -25.0), hue.lerp(COLD, 0.35), 12.0, 1.1))
	for x: float in SEATS:
		# A luz da escotilha sai de um farol preso no teto.
		round_("miudos", "farol", Vector3(x, LAMP, HATCH), 0)
		spot_(Vector3(x, LAMP - 0.15, HATCH), Color(1.0, 0.78, 0.50), 9, 5.0, 20)
		shaft(Vector3(x, LAMP - 0.06, HATCH), 0.44, 1.75, LAMP - 0.06, Color(1.0, 0.72, 0.40), 0.12)
	fittings()
	in_.add_child(Oficina.new(self))
	tiny = Planeta.new(Planeta.OF[id], SUN)
	tiny.position = CB + Vector3.UP * 2.55
	tiny.scale = Vector3.ONE * 0.92
	in_.add_child(tiny)
	shaft(CB + Vector3.UP * 3.6, 1.35, 0.55, 2.6, BLUE, 0.35)
	glow_(CB + Vector3.UP * 2.0, Color(0.45, 0.9, 1.0), 5.0, 1.6)
	var l := Label3D.new()
	l.text = Planeta.title(id)
	l.font = load("res://assets/ui/Bold.ttf")
	l.font_size = 96
	l.pixel_size = 0.0032
	l.modulate = Color(0.62, 0.96, 1.0)
	l.outline_size = 0
	l.billboard = BaseMaterial3D.BILLBOARD_FIXED_Y
	l.position = CB + Vector3.UP * 4.15
	in_.add_child(l)
	var l2 := l.duplicate() as Label3D
	l2.text = biome.name
	l2.font_size = 52
	l2.position.y = 3.88
	l2.modulate = Color(1, 0.72, 0.36)
	in_.add_child(l2)
	signs = [l, l2]
	globe = Planeta.new(Planeta.OF[id], SUN)
	globe.position = Vector3(-560, -1080, -2900)
	globe.scale = Vector3.ONE * 1950
	add_child(globe)
	globe.land(RASGO)


func orbit(n: int) -> void:
	## A estacao agora gira em volta de outro mundo.
	id = n
	biome = World.deal(id)
	if game and not game.recall:
		game.first = id
	for q: Planeta in [tiny, globe]:
		var o := Planeta.new(Planeta.OF[id], SUN)
		o.transform = q.transform
		q.add_sibling(o)
		o.land(RASGO)
		if q == tiny:
			tiny = o
		else:
			globe = o
		q.queue_free()
	signs[0].text = Planeta.title(id)
	signs[1].text = biome.name
	var hue: Color = Planeta.LOOK[Planeta.OF[id]][0]
	for l in hues:
		l.light_color = hue.lerp(COLD, 0.35)


func reliquary() -> void:
	## Sala da espada: mesma forma da criogenica, luz vermelha, e a plataforma no meio.
	in_.add_child(annex)
	door_("corredor", in_, Mutagenicos.at(0, RA - 0.15), SIDE, COLD, "CORREDOR LESTE")
	sign2 = door_("espada", annex, Mutagenicos.at(Mutagenicos.END, Mutagenicos.J), WAY, Color(1.0, 0.22, 0.14), "")
	door_("mutar", annex, Mutagenicos.at(-Mutagenicos.END, Mutagenicos.J), SIDE - 90, Mutagenicos.CYAN, "ESTAÇÃO DE MUTAGÊNICOS")
	annex.add_child(vault)
	var keep := in_
	in_ = vault
	var a := ["d", "a", "c", "a", "d", "a"]
	for i in 24:
		var g := i * 15.0 + 7.5
		round_("tetoA", "g%d" % (i % 2), CC, g)
		if absf(wrapf(g - WAY - 180, -180, 180)) < 4:
			continue
		var kind_: String = "b" if absf(wrapf(g - WAY, -180, 180)) < 24 else a[i % 6]
		kind_ = beside(g, [WAY + 180]) if beside(g, [WAY + 180]) else kind_
		round_("muroA", kind_, CC, g)
		if kind_ == "b":
			screen(polar(CC, g, RA - 0.12, 2.32), deg_to_rad(g) + PI, 0, 1.95, 1.25, Color(1.0, 0.32, 0.22))
	round_("tetoA", "anel", CC, 0)
	round_("miudos", "coroaA", CC, 0)
	round_("miudos", "chao", CC, 0)
	deck(CC, 11.0, 3.1, 24, [Vector4(), Vector4(), Vector4(), Vector4()])
	shaft(CC + Vector3.UP * 4.3, 0.75, 1.5, 3.9, Color(1.0, 0.42, 0.32), 0.16)
	for q in [[40.0, BLUE], [-40.0, BLUE], [150.0, Color(1.0, 0.30, 0.20)], [-150.0, Color(1.0, 0.30, 0.20)]]:
		glow_(polar(CC, WAY + q[0], 7.6, 2.8), q[1], 7.5, 1.5)
	for s in [-1.0, 1.0]:
		piece(2, "armario", polar(CC, WAY + 62 * s, 9.3), deg_to_rad(WAY + 62 * s) + PI)
		piece(2, "caixa", polar(CC, WAY + 118 * s, 8.6), 0.4 * s)
		piece(2, "caixa", polar(CC, WAY + 126 * s, 8.8), 0.9 * s)
		round_("miudos", "feixeA", polar(CC, WAY + 90.0 * s, 9.9), WAY + 90.0 * s)
	relic = Relicario.new()
	relic.game = game
	relic.position = CC
	relic.rotation.y = deg_to_rad(WAY) + PI
	in_ = keep
	add_child(relic)
	for id in gates2:
		sill(gates2[id].n)


func sill(door: Node3D) -> void:
	## Soleira de aco: o piso da sala e redondo e o do corredor e reto, e sem ela sobrava uma fresta para o espaco.
	var steel := StandardMaterial3D.new()
	steel.albedo_color = Color(0.30, 0.32, 0.35)
	steel.metallic = 0.85
	steel.roughness = 0.40
	steel.roughness_texture = load("res://assets/world/noise.png")
	steel.uv1_triplanar = true
	steel.uv1_scale = Vector3.ONE * 0.5
	var dark := steel.duplicate() as StandardMaterial3D
	dark.albedo_color = Color(0.06, 0.065, 0.075)
	var bars := [[Vector3(0, -0.11, 0), Vector3(6.4, 0.18, 4.2), dark], [Vector3(0, -0.004, 0), Vector3(3.5, 0.04, 1.66), steel]]
	for s in [-1.0, 1.0]:
		bars.append([Vector3(0, 0.014, 0.80 * s), Vector3(3.5, 0.028, 0.10), steel])
		bars.append([Vector3(0, 0.017, 0.13 * s), Vector3(3.5, 0.016, 0.05), dark])
	for i in 5:
		bars.append([Vector3(0, 0.021, 0.28 + 0.10 * i), Vector3(2.9, 0.012, 0.035), steel])
		bars.append([Vector3(0, 0.021, -0.28 - 0.10 * i), Vector3(2.9, 0.012, 0.035), steel])
	for q in bars:
		var m := MeshInstance3D.new()
		var b := BoxMesh.new()
		b.size = q[1]
		m.mesh = b
		m.material_override = q[2]
		m.position = q[0]
		m.set_meta("luz", true)     # fina demais para a camera esbarrar nela
		door.add_child(m)


func door_(id: String, on_: Node3D, p: Vector3, deg: float, tone: Color, title_: String) -> Label3D:
	## Porta de correr com letreiro do lado de quem chega.
	var door := Node3D.new()
	on_.add_child(door)
	door.position = p
	door.rotation.y = deg_to_rad(deg)
	piece(1, "porta", Vector3.ZERO, 0, door)
	var l := []
	for s in [-1.0, 1.0]:
		l.append(piece(1, "folha", Vector3(1.0 * s, 0, 0), 0.0 if s < 0 else PI, door))
		piece(1, "parede_c", Vector3(1.5 * s, 4.1, -0.05), PI, door)
		piece(1, "parede_a", Vector3(1.5 * s, 4.1, 0.05), 0, door).scale.y = 0.35
		if id == "corredor":
			glow_(Vector3(1.7 * s, 2.9, -0.7), tone, 3.2, 1.0, door)
	if id != "corredor":
		glow_(Vector3(0, 2.9, -0.8), tone, 3.0, 1.2, door)
	var t := Label3D.new()
	t.font = load("res://assets/ui/Bold.ttf")
	t.font_size = 40
	t.pixel_size = 0.0034 if id == "corredor" else 0.0030
	t.outline_size = 0
	t.text = title_
	t.modulate = tone.lerp(Color.WHITE, 0.35)
	t.position = Vector3(0, 3.52, -0.62) if id == "corredor" else Vector3(0, 3.02, -0.55)
	t.rotation.y = PI
	door.add_child(t)
	gates2[id] = {n = door, leaves = l, gap = 0.0, at = p, yaw = deg_to_rad(deg)}
	return t


func fittings() -> void:
	## Lampadas, tubos e cabos que enchem as duas salas.
	round_("miudos", "coroaA", CA, 0)
	round_("miudos", "coroaB", CB, 0)
	round_("miudos", "chao", CA, 0)
	round_("miudos", "parapeito", CB, 0)
	for g: float in [-120.0, -60.0, 0.0, 60.0, 120.0]:
		round_("miudos", "pendente", polar(CA, g, 7.4, 4.75), g)
	for g: float in [-54.0, -18.0, 18.0, 54.0]:
		round_("miudos", "pendente", polar(CB, g, 10.6, 7.1), g)
	for g: float in [-114.0, -146.0, 180.0, 146.0, 114.0]:
		round_("miudos", "poste", polar(CB, g, 13.2), g)
		if absf(g) != 146:
			glow_(polar(CB, g, 12.9, 0.9), BLUE, 3.6, 0.9)
	for s in [-1.0, 1.0]:
		round_("miudos", "feixe", polar(CB, 73.0 * s, 14.1), 73.0 * s)
		round_("miudos", "feixeA", polar(CA, 165.0 * s, 9.9), 165.0 * s)


func berth(i: int) -> void:
	## Lugar de onde cada um sai: capsula criogenica, jaula ou cela.
	var p: Player = null
	if game:
		for q: Player in game.squad:
			if q.seat == i:
				p = q
	var q := {kind = "rex" if p is Rex else "lua" if p is Crianca else "paz" if p is Paz else "2b", who = p, a = deg_to_rad(BED[i])}
	var o := polar(CA, BED[i], 7.7 if q.kind == "rex" else 8.35)
	var c := BLUE
	match q.kind:
		"rex":
			c = Color(1.0, 0.25, 0.12)
			q.n = piece(3, "jaula", o, q.a + PI)
			q.doors = []
			for s in [-1.0, 1.0]:
				# Dobradicas nas pontas; a folha de la e girada para fechar no meio.
				var d := piece(3, "jaula_porta", Vector3(1.72 * s, 0.24, 1.72), 0.0 if s < 0 else PI, q.n)
				q.doors.append(d)
		"lua":
			c = Color(1.0, 0.16, 0.10)
			q.n = piece(3, "cela", o, q.a + PI)
			q.doors = []
			for s in [1.0, -1.0]:
				var d := Node3D.new()
				q.n.add_child(d)
				var m := piece(3, "cela_folha", Vector3.ZERO, 0, d)
				m.scale.x = s
				q.doors.append(d)
			q.rings = [piece(3, "cela_anel", Vector3(0, 1.2, 0), 0, q.n), piece(3, "cela_anel", Vector3(0, 2.3, 0), 0, q.n)]
		"paz":
			# A antiga capsula do K-9: fechada, escura, e o visor dele apagado la dentro.
			c = Color(1.0, 0.40, 0.18)
			var b := Berco.new()
			in_.add_child(b)
			b.position = o
			b.rotation.y = q.a + PI
			b.room = true
			q.n = b
			q.doors = []
		_:
			q.n = piece(2, "crio", o, q.a + PI)
			q.doors = [piece(2, "crio_tampa", Vector3(0, 2.60, 0.55), 0, q.n)]
	# Piso de verdade na base e uma rampa que sai de baixo dela.
	if p is Paz:
		Lib.wedge(q.n, 0.50, 0.62, 0.84, 2.75, 1.05)
	elif p:
		var r: Array = {"2b": ["crio", 0.37, 1.02, 1.14, 0.62, 1.05], "rex": ["jaula", 0.265, 1.80, 1.30, 1.55, 2.9], "lua": ["cela", 0.435, 1.24, 1.32, 1.0, 1.45]}[q.kind]
		q.ramp = Lib.Prancha.new(r[0], r[1], r[2], r[3])
		q.n.add_child(q.ramp)
		Lib.wedge(q.n, r[1], r[4], r[2], r[2] + sqrt(r[3] * r[3] - r[1] * r[1]), r[5])
	q.lamp = glow_(Vector3(0, 2.4 if q.kind != "rex" else 3.1, 0.2), c, 4.6, 1.3 if p else 0.7, q.n)
	beds_.append(q)


func bay() -> void:
	for i in 4:
		var x: float = SEATS[i]
		var r := piece(3, "escotilha", Vector3(x, 0, HATCH))
		r.scale = Vector3(1.08, 1, 1.08)
		var n := gear("plataforma", Vector3(x, 0, HATCH))
		# As duas colunas ficam atras, para a capsula e a camera terem a frente livre.
		for s in [deg_to_rad(-52), deg_to_rad(-128)]:
			gear("carro", Vector3.ZERO, s, n)
			var c := gear("coluna", Vector3(x, DECK, HATCH), s)
			c.scale = Vector3(1.09, 1, 1.09)
			for k: Array in [["coluna_pe", 0.0], ["coluna_no", 2.6], ["coluna_no", 5.2], ["coluna_no", 7.7]]:
				gear(k[0], Vector3(x, DECK + k[1], HATCH), s).scale = Vector3(1.09, 1, 1.09)
		n.scale = Vector3(1.09, 1, 1.09)
		plates.append(n)
		var s := Node3D.new()
		n.add_child(s)
		s.position.y = -0.47
		seats_.append(s)
		var o := Interact.new()
		o.type = "capsula"
		o.game = game
		o.reach = 1.9
		o.set_meta("i", i)
		o.position = Vector3(x, 0, HATCH)
		add_child(o)
		hatches.append(o)
		# A doca espera a plataforma na altura do piso da capsula de quem vai nela.
		var tall := 0.16 + 0.5 * 1.0
		var who: Player = null
		if game:
			for q: Player in game.squad:
				if q.seat == i:
					who = q
		if who is Crianca:
			tall = 0.16 + 0.5 * 1.30
		drops.append(tall)
		var dock := gear("doca", Vector3(x, DECK + tall, HATCH))
		dock.scale = Vector3(1, tall, 1)
		dock.set_meta("doca", i)
		bridges.append(gear("ponte", Vector3(x, DECK + tall, HATCH - 0.55), PI))
		rails.append(gear("trilho", Vector3(x, DECK, -26.05)))
		piece(3, "tubo", Vector3(x, DECK, TUBE_Z))
		var g := []
		for z in [0.0, PI]:
			g.append(piece(3, "comporta", Vector3(x, DECK + 0.02, TUBE_Z), z))
		gates.append(g)
		claws.append(piece(3, "garra", Vector3(x, DECK + 7.4, POD_Z)))
		alarm.append(glow_(Vector3(x, DECK + 5.2, -25.6), Color(1.0, 0.72, 0.42), 8.5, 1.1))
	# Paredes, piso e teto da baia.
	for i in 9:
		var x := -12.0 + 3 * i
		var half := absf(x) > 10
		for j in 6:
			var z := -20.1 - 3 * j
			if not (x in SEATS and is_equal_approx(z, HATCH)):
				piece(1, "teto", Vector3(x, -1.0, z))
			if x in SEATS and is_equal_approx(z, TUBE_Z):
				continue
			var n := piece(1, "piso", Vector3(11.25 * signf(x) if half else x, DECK, z))
			if half:
				n.scale.x = 0.5
	for i in 8:
		var x := -10.5 + 3 * i
		for y in [DECK, DECK + 4]:
			piece(1, "parede_b" if i % 3 == 1 and y == DECK else "parede_a", Vector3(x, y, -36.6), 0)
			piece(1, "parede_c" if i % 2 else "parede_a", Vector3(x, y, -18.6), PI)
	for j in 6:
		for s in [-1.0, 1.0]:
			for y in [DECK, DECK + 4]:
				piece(1, "parede_c" if j % 2 and y == DECK else "parede_a", Vector3(12 * s, y, -20.1 - 3 * j), -PI / 2 * s)
	for z in [-21.2, -25.0, -31.4]:
		piece(1, "viga", Vector3(0, -0.85, z))


func gear(part_: String, p: Vector3, yaw := 0.0, on_: Node3D = null) -> MeshInstance3D:
	var m := Lib.crafted(on_ if on_ else in_, "world/rampas", part_, 0.45, 1.6, 2.6, 0.10)
	m.position = p
	m.rotation.y = yaw
	return m


func outside() -> void:
	var b := MeshInstance3D.new()
	out_.add_child(b)
	Lib.crafted(b, "world/estacao_fora", "corpo", 0.25, 0.10, 3.2)
	ring_ = Node3D.new()
	out_.add_child(ring_)
	Lib.crafted(ring_, "world/estacao_fora", "anel", 0.25, 0.10, 3.2)
	out_.visible = false


const EYE := 1 << 9            # so as cameras batem nisto: a forma exata de paredes, portas e moveis
const NEST := 1 << 10          # os bercos, que as cameras de cena ignoram


func shells(n: Node, layer_ := EYE) -> void:
	## Casca das pecas de verdade, para a camera nunca entrar numa parede ou num movel.
	if n == out_ or n == globe or n == tiny or n == holo_:
		return
	for q in beds_:
		if q.n == n:
			layer_ = NEST
	if n is MeshInstance3D and n.mesh is ArrayMesh:
		var box: AABB = n.mesh.get_aabb()
		if box.get_longest_axis_size() > 0.35 and not n.has_meta("luz"):
			var c := ConcavePolygonShape3D.new()
			if n.mesh.has_meta("casca"):
				c = n.mesh.get_meta("casca")
			else:
				c.backface_collision = true
				c.set_faces(n.mesh.get_faces())
				n.mesh.set_meta("casca", c)
			var b := StaticBody3D.new()
			b.collision_layer = layer_
			b.collision_mask = 0
			var k := CollisionShape3D.new()
			k.shape = c
			b.add_child(k)
			n.add_child(b)
	for c in n.get_children():
		if not c is StaticBody3D:
			shells(c, layer_)


func solid_(c: Vector3, s: Vector3, yaw := 0.0) -> void:
	var b := StaticBody3D.new()
	b.set_meta("mat", "metal")
	var k := CollisionShape3D.new()
	k.shape = BoxShape3D.new()
	(k.shape as BoxShape3D).size = s
	k.set_meta("mat", "metal")
	b.add_child(k)
	b.position = c
	b.rotation.y = yaw
	add_child(b)


func solids_() -> void:
	solid_(CC + Vector3(0, 7.6, 0), Vector3(23, 0.6, 24))
	for i in 24:
		var g := i * 15.0 + 7.5
		if absf(g - WAY - 180) > 4 and absf(g - WAY + 180) > 4:
			solid_(polar(CC, g, RA + 0.05, 4), Vector3(2.95, 8, 1.0), deg_to_rad(g))
	for s in [-1.0, 1.0]:
		solid_(polar(CC, WAY + 62 * s, 9.4, 1.2), Vector3(1.2, 2.4, 0.8), deg_to_rad(WAY + 62 * s))
		solid_(polar(CC, WAY + 122 * s, 8.7, 0.6), Vector3(2.4, 1.2, 1.1), deg_to_rad(WAY + 122 * s))
		solid_(polar(CC, WAY + 90 * s, 9.9, 2), Vector3(1.1, 4, 0.7), deg_to_rad(WAY + 90 * s))
	for id in gates2:
		var g: Dictionary = gates2[id]
		for s in [-1.0, 1.0]:
			solid_(g.at + Vector3.UP * 2 + Basis(Vector3.UP, g.yaw) * Vector3(2.0 * s, 0, 0), Vector3(1.6, 4, 1.0), g.yaw)
		solid_(g.at + Vector3.UP * 6.6, Vector3(8, 5, 1.0), g.yaw)
	if not relic_open():
		solid_(gates2.espada.at + Vector3.UP * 2, Vector3(3, 4, 0.7), gates2.espada.yaw)
		bar2 = get_child(get_child_count() - 1)
	relic_label()
	solid_(Vector3(0, -0.5, -8), Vector3(34, 1, 62))
	solid_(Vector3(0, DECK - 0.5, -27.6), Vector3(26, 1, 20))
	for i in 24:
		var g := i * 15.0 + 7.5
		if absf(g - 180) > 8 and absf(absf(wrapf(g, -180, 180)) - SIDE) > 4:
			solid_(polar(CA, g, RA + 0.05, 4), Vector3(2.95, 8, 1.0), deg_to_rad(g))
	for i in 30:
		var g := i * 12.0 + 6.0
		if g > 12 and g < 348:
			solid_(polar(CB, g, RB - 0.05 if absf(g - 180) > 108 else 14.65, 4), Vector3(3.3, 8, 1.0), deg_to_rad(g))
	for s in [-1.0, 1.0]:
		solid_(Vector3(2.55 * s, 2, -0.15), Vector3(0.95, 4, 1.0))
		solid_(polar(CA, 141 * s, 8.6, 0.6), Vector3(2.6, 1.2, 1.1), deg_to_rad(141 * s))
		solid_(polar(CA, 121 * s, 9.4, 1.2), Vector3(1.2, 2.4, 0.8), deg_to_rad(121 * s))
		for j in [-31.0, 0.0, 31.0]:
			solid_(polar(CB, 90 * s + j, 4.1, 0.6), Vector3(2.25, 1.2, 1.6), deg_to_rad(90 * s + j))
		solid_(Vector3(12.2 * s, DECK + 4, -27), Vector3(0.6, 9, 22))
		solid_(Vector3(0, DECK + 4, -27.6 + 9.3 * s), Vector3(26, 9, 0.6))
	solid_(Vector3(0, 6.6, -0.2), Vector3(8, 5, 1.0))
	solid_(Vector3(0, 7.6, -5), Vector3(34, 0.6, 60))
	for q in [[CA, 2.1, 0.35], [CA, 0.75, 3.4], [CA + Vector3.UP * 5, 2.2, 3.0], [CB, 5.2, 0.13], [CB, 1.35, 1.0]]:
		var b := StaticBody3D.new()
		var k := CollisionShape3D.new()
		k.shape = CylinderShape3D.new()
		k.shape.radius = q[1]
		k.shape.height = q[2]
		k.position.y = q[2] / 2
		b.add_child(k)
		b.position = q[0]
		add_child(b)
	for s in [-1.0, 1.0]:
		solid_(polar(CB, 73.0 * s, 14.1, 2), Vector3(1.1, 4, 0.7), deg_to_rad(73.0 * s))
		solid_(polar(CA, 165.0 * s, 9.9, 2), Vector3(1.1, 4, 0.7), deg_to_rad(165.0 * s))
	for g: float in [-114.0, -146.0, 180.0, 146.0, 114.0]:
		solid_(polar(CB, g, 13.2, 0.6), Vector3(0.4, 1.2, 0.4), deg_to_rad(g))
	for q in beds_:
		if not q.who:
			solid_(q.n.position + Vector3.UP * 1.5, Vector3(2.1, 3, 2.0), q.n.rotation.y)


# ------------------------------------------------------------------ Vida da sala

func beds() -> void:
	Sfx.bed("estacao", -14.0)


func once(k: String) -> bool:
	if k in did:
		return false
	did[k] = true
	return true


func _process(d: float) -> void:
	tide += d
	beds()
	if not game or not ready_:
		return
	RenderingServer.global_shader_parameter_set("airy", Color(0.05, 0.07, 0.10))
	ring_.rotation.y += d * 0.03
	tiny.rotation.y += d * 0.25
	# De perto o holograma taparia a tela inteira.
	var eye_ := Fx.eye(tiny.global_position)
	tiny.visible = not eye_ or eye_.global_position.distance_to(tiny.global_position) > 3.0
	core_.rotation.y += d * 0.02
	var near_ := game.squad.any(func(p: Player): return absf(p.global_position.z + 0.8) < 8.5 and absf(p.global_position.x) < 5 and p.global_position.y > -1)
	var was := gap_
	gap_ = move_toward(gap_, 1.0 if near_ else 0.0, d * 2.2)
	if was == 0 and gap_ > 0 or was == 1 and gap_ < 1:
		Sfx.at("eq_giro", Vector3(0, 1.5, -0.3), -4, 0.8)
	var e := smoothstep(0, 1, gap_)
	leaves[0].position.x = -1.0 - 1.86 * e
	leaves[1].position.x = 1.0 + 1.86 * e
	side_door(d)
	for q in beds_:
		if q.has("rings"):
			for i in 2:
				q.rings[i].rotation.y += d * (0.9 if i else -0.7) * q.get("spin", 1.0)
	at += d
	match act:
		"chegada": chegada()
		"volta": volta()
		"queda": queda(d)
		"dobra": tele.film(d)
	if game.phase == "lobby":
		wait_all()


func side_door(d: float) -> void:
	## As tres portas da ala leste. Cada parte so aparece com a porta aberta ou com alguem dentro.
	var inside := {}
	for id in gates2:
		var q: Dictionary = gates2[id]
		var o := Basis(Vector3.UP, q.yaw).inverse()
		var by := false
		inside[id] = false
		for p: Player in game.squad:
			var v: Vector3 = o * (p.global_position - q.at)
			inside[id] = inside[id] or v.z > -0.4 and not p.remote and v.y > -1 and (id == "corredor" or v.z < 24 and absf(v.x) < 12)
			by = by or v.z > -4.5 and v.z < 3.6 and absf(v.x) < 3.4 and v.y > -1
		var was: float = q.gap
		q.gap = move_toward(was, 1.0 if by and act == "" and (id != "espada" or relic_open()) else 0.0, d * 2.2)
		if was == 0 and q.gap > 0 or was == 1 and q.gap < 1:
			Sfx.at("eq_giro", q.at + Vector3.UP * 1.5, -4, 0.8)
		var e := smoothstep(0, 1, q.gap)
		q.leaves[0].position.x = -1.0 - 1.86 * e
		q.leaves[1].position.x = 1.0 + 1.86 * e
	gap2 = gates2.corredor.gap
	# Tudo sempre montado: pelos vidros dava para ver o espaco no lugar da sala.
	annex.visible = in_.visible
	vault.visible = annex.visible
	if game.phase == "lobby" and act == "" and not porta_ and Porta.precisa(self):
		porta_ = true
		game.add_child(Porta.new(game, self))
	relic.visible = porta_ or vault.visible and relic_open()
	mut.room.visible = annex.visible


func relic_open() -> bool:
	## A sala da espada so abre depois que a Crianca da Lua e liberada por alguem do grupo.
	return Elenco.open("lua") or game != null and (game.lua_ok or game.squad.any(func(p: Player): return p is Crianca))


func relic_label() -> void:
	var ok := relic_open()
	sign2.text = "ESTAÇÃO DE ARMAMENTO" if ok else "ACESSO BLOQUEADO"
	sign2.modulate = Color(1.0, 0.45, 0.36) if ok else Color(1.0, 0.70, 0.35)
	if ok and is_instance_valid(bar2):
		bar2.queue_free()


func hall() -> void:
	## Todo mundo no seu berco, ainda fechado.
	for p in game.squad:
		var q: Dictionary = beds_[p.seat]
		p.frozen = true
		p.velocity = Vector3.ZERO
		p.global_position = q.n.global_position + Vector3.UP * (0.38 if q.kind == "2b" else 0.27 if q.kind == "rex" else 0.58 if q.kind == "paz" else 0.44)
		p.land = p.global_position
		p.last_safe = polar(CA, BED[p.seat], 5.0, 0.1)
		p.yaw = q.a
		p.pitch = -0.05
		p.facing = q.a + PI
		p.boarded = -1
		if p is Crianca:
			(p as Crianca).g.fade = 0.85
			(p as Crianca).disarm()
		if p.hero.cape:
			p.hero.cape.fresh = true
		p.pivot.global_position = p.global_position + Vector3.UP * p.eye
		p.reset_physics_interpolation()


var desk: Destino             # monitor de destino, so na volta
var ship: Cargueiro


func back() -> void:
	## De volta no meio da missao: ja acordados, de pe, com tudo o que traziam.
	for p in game.squad:
		var q: Dictionary = beds_[p.seat]
		p.hero.visible = true
		p.boarded = -1
		p.global_position = polar(CA, BED[p.seat], 5.0, 0.1)
		p.land = p.global_position
		p.last_safe = p.global_position
		p.yaw = 0.0
		p.facing = PI
		p.pitch = -0.05
		p.pivot.global_position = p.global_position + Vector3.UP * p.eye
		p.reset_physics_interpolation()
	relic.gone = true
	if desk:
		return
	desk = Destino.new(self)
	in_.add_child(desk)


func volta() -> void:
	## La fora: o cargueiro chega com a estacao crescendo na frente dele.
	if at < 6.0:
		if not ship:
			ship = Cargueiro.new()
			ship.act = "voo"
			ship.game = game
			out_.add_child(ship)
			for n in ship.puffs:
				n.rotation.x = 0.0
		var x := at / 6.0
		ship.position = Vector3(150, 34, 250).lerp(Vector3(18, 4, 62), 1 - pow(1 - x, 1.5))
		ship.look_at(Vector3(4, 0, 20))
		ship.burn(1.0 - 0.6 * x, 0.016)
		film.fade(maxf(1 - at / 0.9, smoothstep(5.5, 6.0, at)))
		var p_ := ship.global_position
		for p in film.cams:
			film.look(p, p_ + ship.global_basis * Vector3(-23 + 9 * x, 5 + 2 * x, 21 + 5 * x), p_.lerp(Vector3(4, 0, 10), 0.10 + 0.22 * x), 50)
		return
	if once("dentro"):
		ship.queue_free()
		within()
	film.fade(1 - (at - 6.0) / 0.6)
	if once("solto"):
		act = ""
		film.finish()
		for h in game.huds:
			h.visible = true
		game.phase = "lobby"
		for p in game.squad:
			p.walk_to = Vector3.INF
			p.frozen = false
			if p is Crianca:
				(p as Crianca).g.fade = 0
			if not p.remote:
				p.cam.make_current()
		for q in beds_:
			if q.who and is_instance_valid(q.who):
				open_(q, 1.0)
				solid_(q.n.position + Vector3(0, 1.5, 0), Vector3(3.8, 3, 3.4) if q.kind == "rex" else Vector3(2.1, 3, 1.8), q.n.rotation.y)
		game.tell("Estação Atlas", "Relógio parado. Mutagênicos e equipamentos liberados")
		game.shout("Escolha o destino no monitor das escotilhas")
		tele.label()


func intro() -> void:
	if game.recall:
		back()
	else:
		hall()
	film = Filme.new(game)
	add_child(film)
	film.can_skip = not Rede.playing
	film.skipped = func(): at = maxf(at, 9.6)
	film.fade(1)
	act = "chegada" if not game.recall else "volta"
	at = 0
	in_.visible = false
	out_.visible = true


const CUT := 3.6


func chegada() -> void:
	if at < CUT:
		film.fade(maxf(1 - at / 0.9, smoothstep(CUT - 0.45, CUT, at)))
		var a := 0.55 + at * 0.05
		var from := Vector3(sin(a) * 205, 46 - at * 3.0, cos(a) * 205) * (1.0 - at * 0.03)
		for p in film.cams:
			film.look(p, from, Vector3(-14, -8, 0), 46)
		return
	if once("dentro"):
		within()
	var x := at - CUT
	film.fade(1 - x / 0.5)
	for q in beds_:
		if q.who and is_instance_valid(q.who):
			wake(q, x)
	if x > 6.0 and once("solto"):
		act = ""
		film.finish()
		game.phase = "lobby"
		for p in game.squad:
			p.walk_to = Vector3.INF
			p.frozen = false
			if p is Crianca:
				(p as Crianca).g.fade = 0
		for q in beds_:
			if q.who and is_instance_valid(q.who):
				open_(q, 1.0)
				if (q.who.global_position - CA).length() > 6.0:
					q.who.global_position = polar(CA, BED[q.who.seat], 5.0, 0.1)
				solid_(q.n.position + Vector3(0, 1.5, 0), Vector3(3.8, 3, 3.4) if q.kind == "rex" else Vector3(2.1, 3, 1.8), q.n.rotation.y)
		game.tell("Estação Atlas", "Destino: %s, %s" % [Planeta.title(id), biome.name])
		game.shout("Suba em uma escotilha na sala da janela")
		for p in game.squad:
			if p is Crianca and not p.remote:
				p.hud.say("Sua espada está na sala da porta vermelha")
		if Elenco.open("lua"):
			Rede.tell("cofre")
		if Teleporte.open():
			Rede.tell("teleporte")
			game.warp_ok = true
			tele.welcome()
			if not Conta.told_:
				Conta.told_ = true
				Conta.save()
				get_tree().create_timer(5.0).timeout.connect(func():
					if is_instance_valid(game):
						Sfx.ui("level", -4)
						game.tell("Teleporte da Atlas liberado", "Com os dados e materiais que você trouxe, descobriram o segredo dele. Porta azul"))


func within() -> void:
	## Troca para o lado de dentro: lampadas, ar enevoado e reflexo de cada sala.
	in_.visible = true
	out_.visible = false
	# La dentro quem ilumina sao as lampadas; do sol fica so um sopro.
	sun.light_energy = 0.22
	sun.shadow_enabled = false
	# Ar enevoado, e um retrato de cada sala para o piso molhado espelhar.
	env.fog_enabled = true
	env.fog_mode = Environment.FOG_MODE_DEPTH
	env.fog_depth_begin = 5
	env.fog_depth_end = 46
	env.fog_density = 0.42
	env.fog_light_color = Color(0.050, 0.105, 0.165)
	env.fog_height_density = 0
	# A sala dos mutagenicos fica sem: o retrato dela saia com pixel invalido e virava uma mancha preta na porta.
	for q in [[CA, RA], [CB, RB], [CC, RA], [Teleporte.CD, RA]]:
		var r := ReflectionProbe.new()
		r.size = Vector3(q[1] * 2 + 1.5, 10, q[1] * 2 + 1.5)
		r.position = q[0] + Vector3.UP * 4.5
		r.origin_offset = Vector3(0, -2.4, q[1] * 0.45)
		r.interior = true
		r.box_projection = true
		r.max_distance = 60
		r.ambient_mode = ReflectionProbe.AMBIENT_DISABLED
		(vault if q[0] == CC else tele.room if q[0] == Teleporte.CD else in_).add_child(r)


func open_(q: Dictionary, e: float) -> void:
	if q.has("ramp"):
		q.ramp.put(e)
	match q.kind:
		"2b":
			q.doors[0].rotation.x = -1.75 * e
		"rex":
			q.doors[0].rotation.y = -1.95 * e
			q.doors[1].rotation.y = PI + 1.95 * e
		"paz":
			(q.n as Berco).unfold(e)
		"lua":
			q.doors[0].rotation.y = 1.28 * e
			q.doors[1].rotation.y = -1.28 * e
			q.rings[0].position.y = lerpf(1.2, 0.34, e * e)
			q.rings[1].position.y = lerpf(2.3, 0.52, e * e)
			q.spin = 1 - e


func wake(q: Dictionary, x: float) -> void:
	var p: Player = q.who
	var k: String = str(p.seat)
	var o: Vector3 = q.n.global_position
	var out := Basis(Vector3.UP, q.a) * Vector3.FORWARD
	# Abre entre 1.4 e 2.3 s; anda ate 5.4 s.
	var e := clampf((x - 1.5) / (0.55 if q.kind == "rex" else 1.0), 0, 1)
	e = e * e * (3 - 2 * e) + (sin(e * PI) * 0.06 if q.kind == "rex" else 0.0)
	open_(q, e)
	q.lamp.light_energy = (2.4 if randf() < 0.86 else 0.5) if x < 1.2 else 1.6
	if x > 0.5 and once("ar" + k):
		Sfx.at("crio" if q.kind != "rex" else "jaula", o, 2 if q.kind != "rex" else -6, 1.0 if q.kind != "lua" else 0.7)
	if x < 1.6 and x > 0.4 and q.kind != "rex":
		for i in 2:
			var a := randf() * TAU
			Vfx.puff(o + Vector3(cos(a) * 0.7, randf_range(0.4, 0.9), sin(a) * 0.7), Vector3(cos(a), 0.4, sin(a)) * 0.8, 0.2, 0.9, 1.2, Color(0.80, 0.92, 1.0) if q.kind in ["2b", "paz"] else Color(0.5, 0.08, 0.06))
	if x > 1.5 and once("abre" + k):
		Fx.jolt(0.5 if q.kind == "rex" else 0.2)
		Sfx.at("jaula" if q.kind == "rex" else "chest", o, 6, 0.8)
		if q.kind == "rex":
			Sfx.at("impacto", o, 4, 0.8)
			Fx.sparks(o + out * 1.8 + Vector3.UP * 1.8, Color(1, 0.7, 0.3), 40, 8, 0.05, 0.7, out, 70)
		for i in 26:
			var v := out.rotated(Vector3.UP, randf_range(-0.9, 0.9)) * randf_range(1.2, 4.0)
			Vfx.puff(o + out * 0.9 + Vector3.UP * randf_range(0.2, 2.4), v, 0.2, randf_range(0.8, 1.5), randf_range(1.0, 1.9), Color(0.86, 0.94, 1.0) if q.kind in ["2b", "paz"] else Color(0.40, 0.36, 0.34) if q.kind == "rex" else Color(0.45, 0.06, 0.05), false, 2.2, 0.2)
	if q.kind == "lua":
		(p as Crianca).g.fade = lerpf(0.85, 0.0, smoothstep(1.2, 2.8, x))
		if x > 2.45 and once("anel" + k):
			Sfx.at("impacto", o, 0, 1.2)
			Fx.ring(o + Vector3.UP * 0.4, Color(1, 0.15, 0.1), 3, 0.5)
	if q.has("ramp") and x > 1.5 and once("rampa" + k):
		Sfx.at("mech", o, -4, 1.1)
	if q.kind == "paz":
		# Aberta a capsula, o visor pisca, firma, e so entao ele se mexe.
		var v := clampf((x - 2.45) / 0.55, 0, 1)
		(q.n as Berco).eyes(p, 1.0 if v > 0.7 else (0.7 if v > 0 and fmod(v, 0.28) > 0.16 else 0.03))
		if v > 0 and once("visor" + k):
			Sfx.at("bipe", p.global_position + Vector3.UP * 2, 2, 0.7)
	if x > (3.1 if q.kind == "paz" else 2.5) and x < 5.7:
		p.stroll = 1.75 if q.kind == "paz" else 1.55 if not p is Rex else 2.1
		p.walk_to = polar(CA, BED[p.seat], 4.9)
	if p is Rex and x > 2.7 and once("urro" + k):
		Sfx.at("rugido", o, -2, 0.75)
		Fx.jolt(0.4)
	# Camera: longe, do meio da sala, dando a volta na maquina enquanto a pessoa sai.
	# O caminho e fixo e sempre livre: nada de parede, nada de pulo.
	var c := smoothstep(0.4, 5.8, x)
	var eye_ := p.global_position + Vector3.UP * lerpf(1.35, 1.15, c) * (1.2 if p is Rex else 1.0)
	var sd := signf(BED[p.seat])
	var from := polar(CA, BED[p.seat] + sd * lerpf(36, 66, c), lerpf(3.3, 2.9, c), lerpf(2.15, 1.75, c))
	film.look(p, from, eye_, lerpf(56, 52, c))


# ------------------------------------------------------------------ Escotilhas

func holder(i: int) -> Player:
	for p in game.squad:
		if p.boarded == i:
			return p
	return null


func board(p: Player, i: int) -> void:
	## Entra na posicao, ou sai dela.
	if p.boarded == i:
		p.boarded = -1
		Sfx.at("eq_giro", p.global_position, -6, 0.8)
		return
	if holder(i):
		return
	p.boarded = i
	Sfx.at("encaixe", p.global_position, -2, 1.1)
	Fx.ring(Vector3(SEATS[i], 0.1, HATCH), Color(1, 0.62, 0.22), 2.4, 0.5)


func note(p: Player) -> String:
	if p is Crianca and not (p as Crianca).armed:
		return "Pegue sua espada primeiro"
	var n := game.up().filter(func(q: Player): return q.boarded >= 0).size()
	return "Sair da posição      %d de %d prontos" % [n, game.up().size()] if p.boarded >= 0 else "Saltar para o planeta" if p is Rex else "Entrar na cápsula"


func wait_all() -> void:
	if Rede.client() or game.up().is_empty() or game.up().any(func(p: Player): return p.boarded < 0 or Vector2(p.global_position.x - SEATS[p.boarded], p.global_position.z - HATCH).length() > 0.5):
		at = 0
		return
	if at > 0.7:
		Rede.news("lanca", game.squad.map(func(p: Player): return [p.seat, p.boarded]))
		launch()


func launch() -> void:
	if act == "queda":
		return
	act = "queda"
	land_t = 0.0
	at = 0
	game.phase = "intro"
	Sfx.music("")
	film = Filme.new(game)
	add_child(film)
	film.guard = true
	for p in game.squad:
		if p is Crianca:
			(p as Crianca).take_sword()
		if p.boarded < 0:
			p.boarded = p.seat
		p.frozen = true
		p.velocity = Vector3.ZERO
		p.aim_t = 0
		p.aboard = seats_[p.boarded]
		p.facing = PI
		p.yaw = 0
		if not p is Rex:
			var n := Berco.of(p)
			if n is Berco:
				(n as Berco).docked = true
			in_.add_child(n)
			n.global_position = Vector3(SEATS[p.boarded], DECK + 0.16, POD_Z)
			naves[p] = n
		if Arca.any(p):
			p.ark = Arca.new(p, naves.get(p))
			p.ark.side = signf(SEATS[p.boarded])
			p.ark.hole = Vector3(SEATS[p.boarded], DECK, TUBE_Z)
			if is_instance_valid(p.r34):
				p.r34.global_position = p.ark.hole + Vector3(p.ark.side * 2.3 * p.r34.k, 0, 4.4)
				p.r34.visible = true
				p.r34.go("doca")
		# Quem escolhe outro lugar leva a doca na medida da sua capsula.
		var i := p.boarded
		drops[i] = 0.16 + 0.5 * (1.30 if p is Crianca else 1.15 if p is Paz else 1.0)
		bridges[i].position.y = DECK + drops[i]
		for c in in_.get_children():
			if c.has_meta("doca") and c.get_meta("doca") == i:
				c.position.y = DECK + drops[i]
				c.scale.y = drops[i]
		var floor_ := Node3D.new()
		in_.add_child(floor_)
		floor_.position = Vector3(SEATS[i], DECK, HATCH)
		floor_.rotation.y = PI
		if p is Rex:
			rails[i].visible = false
			bridges[i].visible = false
			var r := Lib.Prancha.new("doca_rex", drops[i], 1.74, 1.75)
			floor_.add_child(r)
			r.put(1)
			Lib.wedge(floor_, drops[i], 1.7, 1.74, 1.74 + sqrt(1.75 * 1.75 - drops[i] * drops[i]), 2.6)
		else:
			# Da doca, pela ponte, ate dentro da capsula: tudo no mesmo nivel.
			Lib.wedge(floor_, drops[i], 1.7, HATCH - POD_Z + 0.8, HATCH - POD_Z + 0.81, 2.4)
		if p.hero.cape:
			p.hero.cape.fresh = true


const LIFT := 3.6
const SILL := POD_Z + 0.80     # soleira: aqui ela para de andar e comeca a virar para dentro
var turns := {}                # quem esta virando de costas na capsula
var land_t := 0.0      # tempo desde que o elevador assentou


func queda(d: float) -> void:
	## Elevador, capsula, trilho, tubo.
	var k := smoothstep(0.35, LIFT, at)
	if at > 0.3 and once("motor"):
		for p in game.squad:
			Sfx.at("elevador", Vector3(SEATS[p.boarded], -1, HATCH), 4)
		Fx.jolt(0.25)
	land_t = land_t + d if at > LIFT else at - LIFT
	# As capsulas so abrem com o elevador ja parado na doca; todos esperam a porta terminar.
	if at > LIFT + 0.12 and at < LIFT + 0.6 and naves and land_t < 1.25:
		at = LIFT + 0.13
	# O passeio ate a soleira e a virada tem o tempo delas: a cena espera todo mundo acabar.
	if naves and land_t > 1.3 and not did.has("viradas"):
		at = minf(at, LIFT + 0.5)
		if did.has("anda"):
			var all_ := true
			for p: Player in naves:
				if not is_instance_valid(p):
					continue
				if p not in turns:
					var gap := Vector2(p.global_position.x - SEATS[p.boarded], p.global_position.z - SILL).length()
					if gap < 0.07 or p.global_position.z < SILL or land_t > 4.2:
						turns[p] = Vira.new(p, (naves[p] as Nave).global_transform * Vector3(0, 0.5, 0), 0.0, signf(-SEATS[p.boarded]) * -1.0)
					else:
						all_ = false
						continue
				(turns[p] as Vira).step(d)
				if p.ark and (turns[p] as Vira).t > 1.3 and p.ark.mode == "junto":
					p.ark.go("entra")
				all_ = all_ and (turns[p] as Vira).done and (not p.ark or p.ark.ready_())
			if all_:
				did["viradas"] = true
				at = 5.74
	if land_t > 0.25 and at < 5.0 and once("capsulas"):
		for n: Nave in naves.values():
			n.swing(true, 0.75)
	if at > LIFT + 0.14 and once("anda"):
		for p in game.squad:
			p.aboard = null
			p.fall_v = 0
			p.stroll = 1.75 if not p is Rex else 2.6
			p.walk_to = Vector3(SEATS[p.boarded], DECK, TUBE_Z if p is Rex else SILL)
	if at > LIFT and once("chao"):
		for p in game.squad:
			Sfx.at("impacto", p.global_position, -4, 0.9)
			for j in 9:
				var a := randf() * TAU
				Vfx.puff(p.global_position + Vector3(cos(a) * 1.7, -0.05, sin(a) * 1.7), Vector3(cos(a), 0.25, sin(a)) * 1.5, 0.15, 0.7, 0.8, Color(0.80, 0.86, 0.92))
		Fx.jolt(0.25)
	for i in 4:
		var p := holder(i)
		if not p:
			continue
		var x: float = SEATS[i]
		if p.ark:
			p.ark.step(d)
			p.ark.fall = maxf(at - 8.75, 0)
		# Freia no fim e assenta na doca, com um leve amassar.
		var sink := 0.035 * exp(-maxf(land_t, 0) * 9.0) * sin(maxf(land_t, 0) * 26.0)
		plates[i].position.y = lerpf(0, DECK + drops[i] - 0.02, k) - sink
		var span: float = 1.05 if p is Crianca else 1.28
		var laid := smoothstep(0.3, 1.1, land_t) * (1 - smoothstep(5.95, 6.35, at))
		bridges[i].position.z = HATCH - 0.55 - 1.15 * laid
		bridges[i].scale.z = span
		deck_y = plates[i].position.y if at < 9.0 else -200.0
		var foot := Vector3(x, plates[i].position.y, HATCH)
		var big := 1.45 if p is Rex else 1.12 if p is Crianca else 1.0
		var n: Nave = naves.get(p)
		var x5 := at - 6.0       # portas fecham
		if n:
			if x5 > -0.25 and did.has("viradas") and once("fecha%d" % i):
				p.walk_to = Vector3.INF
				p.aboard = n
				p.facing = 0
				p.yaw = PI
				n.swing(false, 0.6)
				if p is Crianca:
					(p as Crianca).g.pent = true
			if x5 > 0.55 and once("garra%d" % i):
				Sfx.at("mech", n.global_position, 2, 0.7)
			claws[i].position.y = DECK + lerpf(7.4, 5.45 * (1.12 if p is Crianca or p is Paz else 1.0), smoothstep(0.2, 0.8, x5) * smoothstep(3.1, 2.7, x5))
			var s := smoothstep(0.9, 2.2, x5)
			n.global_position.z = lerpf(POD_Z, TUBE_Z, s)
			claws[i].position.z = n.global_position.z
			if s > 0 and s < 1 and randf() < d * 30:
				Fx.sparks(n.global_position + Vector3(randf_range(-0.8, 0.8), 0.05, 0.8), Color(1, 0.75, 0.35), 3, 3, 0.04, 0.3)
		elif x5 > 1.0 and once("para%d" % i):
			p.walk_to = Vector3.INF
			p.velocity = Vector3.ZERO
			Sfx.at("rugido", p.global_position, -2, 0.7)
		# Comportas
		var o := smoothstep(2.25, 2.6, x5)
		for j in 2:
			gates[i][j].position.z = TUBE_Z + (1.72 * o if j == 0 else -1.72 * o)
		if x5 > 2.2 and once("abre%d" % i):
			Sfx.at("jaula", Vector3(x, DECK, TUBE_Z), 0, 1.2)
			alarm[i].light_color = Color(1, 0.2, 0.12)
			for j in 18:
				var a := randf() * TAU
				Vfx.puff(Vector3(x + cos(a) * 1.7, DECK + 0.2, TUBE_Z + sin(a) * 1.7), Vector3(cos(a), 1.2, sin(a)) * 1.6, 0.3, 1.2, 1.3, Color(0.85, 0.9, 0.95))
		var f := maxf(x5 - 2.75, 0)
		if f > 0:
			if once("solta%d" % i):
				Sfx.at("drop", Vector3(x, DECK, TUBE_Z), 6)
				Fx.jolt(0.8)
				if not n:
					p.aboard = seats_[i]
			var y := DECK + 0.16 - 26 * f * f
			if n:
				n.global_position.y = y
			else:
				seats_[i].global_position = Vector3(x, y - 0.47, TUBE_Z)
		# Camera de cada um
		if p.aboard:
			p.global_position = p.aboard.global_transform * Vector3(0, 0.5, 0)
			p.reset_physics_interpolation()
		if p.remote:
			continue
		var head := p.global_position + Vector3.UP * 1.2 * big
		var to_in := -signf(x)     # a camera fica sempre do lado do meio da baia
		film.guard = at >= 1.7     # no poco a colisao do piso da sala atrapalha
		if at < 1.7:
			# De frente enquanto esta na sala; quando o piso desce, sobe e olha por dentro do poco.
			film.look(p, Vector3(x + to_in * 1.5 * big, 1.9 + at * 0.1, HATCH - 3.4 * big).lerp(Vector3(x + to_in * 0.35, 3.0, HATCH - 0.75), smoothstep(0.45, 0.95, at)), head, 46)
		elif at < LIFT + 0.4:
			film.look(p, Vector3(x + to_in * 3.3 * big, DECK + 1.9, HATCH - 1.9 * big), head + Vector3.DOWN * 0.3, 52)
		elif at < 6.6:
			var g := smoothstep(1.3, 5.2, land_t)
			film.look(p, Vector3(x + to_in * 2.3 * big, DECK + 2.1, lerpf(HATCH + 1.6, HATCH - 0.4, g)), head.lerp(Vector3(x, DECK + 1.6, POD_Z), 0.4), 50)
		elif f <= 0:
			var c := (n.global_position if n else p.global_position) + Vector3.UP * 1.5
			film.look(p, Vector3(x + to_in * 2.1 * big, DECK + 2.3 + x5 * 0.12, TUBE_Z + 5.4 * big), c, 50)
		else:
			var c := (n.global_position if n else p.global_position) + Vector3.UP * 1.0
			film.look(p, Vector3(x + to_in * 1.4, DECK + 4.0, TUBE_Z + 1.9), c + Vector3.DOWN * f, 58)
		film.fade(smoothstep(0.55, 1.0, f))
	if at > 9.75 and once("fim"):
		game.dropped = true
		game.main.travel()

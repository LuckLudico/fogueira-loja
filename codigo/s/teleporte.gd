class_name Teleporte
extends Node3D
## Sala do teleporte da Atlas. Libera depois de cinco finais.
## O monitor escolhe um planeta e a estacao inteira dobra o espaco ate ele: riscos de estrela, tudo se esticando.
## A Atlas manda a conta.

const NEED := 5
const FEE := 7000000
const SIDE := -97.5
const CD := Vector3(-21.267, 0, 7.700)
const START := 3.4             # cena na sala
const JUMP := START + 6.0
const LAND := START + 14.2
const LONG := START + 19.0
const BLUE := Color(0.25, 0.68, 1.0)
const RUNES := [1, 3, 0, 4, 2]
var home: Estacao
var game: Game
var room := Node3D.new()
var gate := Node3D.new()
var runes: Array[MeshInstance3D] = []
var vortex: MeshInstance3D
var whirl: ShaderMaterial
var leaves: Array[Node3D] = []
var gap := 0.0
var sign_: Label3D
var use_ := Interact.new()
var who: Player                # quem esta no monitor deste PC
var hold := 0.0
var pick := 0
var holo := Node3D.new()
var ball: Planeta
var name_ := Label3D.new()
var sub := Label3D.new()
var tip_ := Label3D.new()
var lamp: OmniLight3D
var rows: Array[Label3D] = []   # lista de mundos no vidro do monitor
var bar: MeshInstance3D
var heat := 0.35               # energia do anel
var goal := 0
var stars: MultiMeshInstance3D
var tunnel: MeshInstance3D
var star_mat := ShaderMaterial.new()
var tun_mat := ShaderMaterial.new()
var lenses: Array[ShaderMaterial] = []
var glass: Array[MeshInstance3D] = []
var run_ := 0.0
var song: AudioStreamPlayer
var hum: AudioStreamPlayer3D
var bar_: Node                 # tranca da porta


static func open() -> bool:
	return Conta.ends >= NEED


func _init(h: Estacao = null) -> void:
	home = h
	game = h.game if h else null


func out_() -> Vector3:
	return Vector3(sin(deg_to_rad(SIDE)), 0, cos(deg_to_rad(SIDE)))


func build() -> void:
	var h := home
	var out := out_()
	h.add_child(self)
	var door := Node3D.new()
	h.in_.add_child(door)
	door.position = h.CA + out * (h.RA - 0.15)
	door.rotation.y = deg_to_rad(SIDE)
	h.piece(1, "porta", Vector3.ZERO, 0, door)
	for s in [-1.0, 1.0]:
		leaves.append(h.piece(1, "folha", Vector3(1.0 * s, 0, 0), 0.0 if s < 0 else PI, door))
		h.piece(1, "parede_c", Vector3(1.5 * s, 4.1, -0.05), PI, door)
		h.piece(1, "parede_a", Vector3(1.5 * s, 4.1, 0.05), 0, door).scale.y = 0.35
		h.glow_(Vector3(1.7 * s, 2.9, -0.7), BLUE if ready_() else Color(1.0, 0.55, 0.15), 3.2, 1.0, door)
	sign_ = text_(44, 0.0034, BLUE)
	sign_.billboard = BaseMaterial3D.BILLBOARD_DISABLED
	sign_.position = Vector3(0, 3.52, -0.62)
	sign_.rotation.y = PI
	door.add_child(sign_)
	h.in_.add_child(room)
	var keep := h.in_
	h.in_ = room
	var a := ["d", "a", "c", "a", "d", "a"]
	for i in 24:
		var g := i * 15.0 + 7.5
		h.round_("tetoA", "g%d" % (i % 2), CD, g)
		if absf(wrapf(g - SIDE - 180, -180, 180)) < 4:
			continue
		var kind_: String = "b" if absf(absf(wrapf(g - SIDE, -180, 180)) - 90) < 24 else a[i % 6]
		kind_ = h.beside(g, [SIDE + 180]) if h.beside(g, [SIDE + 180]) else kind_
		h.round_("muroA", kind_, CD, g)
		if kind_ == "b":
			h.screen(h.polar(CD, g, h.RA - 0.12, 2.32), deg_to_rad(g) + PI, 0, 1.95, 1.25)
	h.round_("tetoA", "anel", CD, 0)
	h.round_("miudos", "coroaA", CD, 0)
	h.round_("miudos", "chao", CD, 0)
	h.deck(CD, 11.0, 3.1, 24, [Vector4(), Vector4(), Vector4(), Vector4()])
	for q in [40.0, -40.0, 140.0, -140.0]:
		h.glow_(h.polar(CD, SIDE + q, 7.6, 2.9), BLUE if absf(q) < 90 else Color(1.0, 0.86, 0.68), 7.5, 1.4)
	h.spot_(CD + out * 1.0 + Vector3.UP * 6.4, Color(0.78, 0.9, 1.0), 11, 5.0, 58, true)
	h.piece(2, "armario", h.polar(CD, SIDE + 110, 9.3), deg_to_rad(SIDE + 110) + PI)
	for q in [-128.0, -120.0]:
		h.piece(2, "caixa", h.polar(CD, SIDE + q, 8.8), q)
	h.in_ = keep
	# O anel, em cima da base de pedra, com a rampa para a porta.
	room.add_child(gate)
	gate.position = CD + out * 2.7
	gate.rotation.y = deg_to_rad(SIDE) + PI
	gate.scale = Vector3.ONE * 0.86
	var q_ := model(gate)
	runes = q_.runes
	whirl = q_.whirl
	vortex = q_.vortex
	lamp = h.glow_(Vector3(0, 4.1, 1.4), BLUE, 9.0, 1.0, gate)
	# Monitor na frente dele, de costas para o anel.
	var desk := Node3D.new()
	room.add_child(desk)
	desk.position = CD - out * 4.9
	desk.rotation.y = deg_to_rad(SIDE) + PI
	Lib.crafted(desk, "world/portal", "painel", 0.5, 1.8, 2.6)
	var face := Node3D.new()
	desk.add_child(face)
	face.position = Vector3(0, 1.18, 0.02)
	face.rotation_degrees.x = -34
	face.add_child(plate(Vector2(1.68, 0.82), Vector3(0, 0, 0.074), Color(0.02, 0.09, 0.16)))
	bar = plate(Vector2(1.56, 0.094), Vector3(0, 0, 0.077), Color(0.10, 0.42, 0.66))
	face.add_child(bar)
	for i in 9:
		var y := 0.350 - i * 0.087
		for s in [-1.0, 1.0]:
			var l := text_(40, 0.0016, Color.WHITE)
			l.billboard = BaseMaterial3D.BILLBOARD_DISABLED
			l.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT if s < 0 else HORIZONTAL_ALIGNMENT_RIGHT
			l.position = Vector3(0.74 * s, y, 0.080)
			l.text = Planeta.title(i) if s < 0 else World.named(i)
			face.add_child(l)
			rows.append(l)
	hum = AudioStreamPlayer3D.new()
	hum.stream = Sfx.loops["teleporte"]
	hum.bus = "Efeitos"
	hum.unit_size = 4
	hum.max_distance = 20
	hum.volume_db = -14
	gate.add_child(hum)
	hum.position.y = 4
	desk.add_child(holo)
	holo.position = Vector3(0, 2.25, -0.1)
	name_ = text_(64, 0.0026, Color(0.62, 0.96, 1.0))
	name_.position.y = 0.66
	sub = text_(40, 0.0026, Color(1, 0.72, 0.36))
	sub.position.y = 0.50
	tip_ = text_(30, 0.0024, Color(0.85, 0.95, 1.0))
	tip_.position.y = -0.52
	for l in [name_, sub, tip_]:
		holo.add_child(l)
	use_.type = "dobra"
	use_.game = game
	use_.reach = 2.3
	use_.set_meta("lar", self)
	h.add_child(use_)
	use_.global_position = desk.global_position - out * 1.1 if desk.is_inside_tree() else CD - out * 6.0
	room.visible = false
	solids()
	show_(h.id)
	label()


static func model(gate: Node3D, live := true) -> Dictionary:
	## Base, rampa, bracos, anel, runas e a boca de luz.
	var runes: Array[MeshInstance3D] = []
	var whirl := ShaderMaterial.new()
	var vortex := MeshInstance3D.new()
	for id in ["degraus", "rampa", "cabos"]:
		Lib.crafted(gate, "world/portal", id, 0.5, 1.8, 2.6)
	for s in [-1.0, 1.0]:
		var n := Node3D.new()
		gate.add_child(n)
		n.position = Vector3(3.15 * -s, 1.40, 0)
		n.rotation.y = 0.0 if s > 0 else PI
		Lib.crafted(n, "world/portal", "suporte", 0.5, 1.8, 2.6)
	var ring := Node3D.new()
	gate.add_child(ring)
	ring.position.y = 4.12
	Lib.crafted(ring, "world/portal", "aro", 0.5, 1.8, 2.6)
	for i in 5:
		runes.append(Lib.crafted(ring, "world/portal", "runa_%d" % i, 0.5, 1.8, 2.6))
	var qm := QuadMesh.new()
	qm.size = Vector2.ONE * 4.5
	vortex.mesh = qm
	whirl.shader = load("res://shaders/vortice.gdshader")
	whirl.set_shader_parameter("blot", load("res://assets/world/noise.png"))
	vortex.material_override = whirl
	vortex.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	ring.add_child(vortex)
	whirl.set_shader_parameter("k", 1.0)
	vortex.visible = live
	return {runes = runes, whirl = whirl, vortex = vortex}


func ready_() -> bool:
	return open() or game != null and game.warp_ok


func welcome() -> void:
	## Um parceiro da sala tem o acesso: a porta destrava para todos.
	label()
	if is_instance_valid(bar_):
		bar_.queue_free()


func label() -> void:
	sign_.text = "TELEPORTE DA ATLAS" if ready_() else "TELEPORTE EM ESTUDO     %d de %d finais" % [mini(Conta.ends, NEED), NEED]
	sign_.modulate = BLUE.lerp(Color.WHITE, 0.4) if ready_() else Color(1.0, 0.70, 0.35)


func text_(size: int, px: float, c: Color) -> Label3D:
	var l := Label3D.new()
	l.font = load("res://assets/ui/Bold.ttf")
	l.font_size = size
	l.pixel_size = px
	l.outline_size = 0
	l.modulate = c
	l.billboard = BaseMaterial3D.BILLBOARD_FIXED_Y
	return l


func plate(size: Vector2, p: Vector3, c: Color) -> MeshInstance3D:
	var m := MeshInstance3D.new()
	var q := QuadMesh.new()
	q.size = size
	m.mesh = q
	var s := StandardMaterial3D.new()
	s.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	s.disable_fog = true
	s.albedo_color = c
	m.material_override = s
	m.position = p
	m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return m


func solids() -> void:
	var h := home
	var out := deg_to_rad(SIDE)
	h.solid_(CD + Vector3(-0.6, -0.5, 0), Vector3(23, 1, 24))
	h.solid_(CD + Vector3(-0.6, 7.6, 0), Vector3(23, 0.6, 24))
	for i in 24:
		var g := i * 15.0 + 7.5
		if absf(wrapf(g - SIDE - 180, -180, 180)) > 4:
			h.solid_(h.polar(CD, g, h.RA + 0.05, 4), Vector3(2.95, 8, 1.0), deg_to_rad(g))
	for s in [-1.0, 1.0]:
		h.solid_(h.polar(h.CA, SIDE, h.RA - 0.15, 2) + Basis(Vector3.UP, out) * Vector3(2.0 * s, 0, 0), Vector3(1.6, 4, 1.0), out)
	h.solid_(h.polar(h.CA, SIDE, h.RA - 0.15, 6.6), Vector3(8, 5, 1.0), out)
	if not ready_():
		h.solid_(h.polar(h.CA, SIDE, h.RA - 0.15, 2), Vector3(3, 4, 0.7), out)
		bar_ = h.get_child(h.get_child_count() - 1)
	h.solid_(h.polar(CD, SIDE + 110, 9.4, 1.2), Vector3(1.2, 2.4, 0.8), deg_to_rad(SIDE + 110))
	h.solid_(h.polar(CD, SIDE - 124, 8.8, 0.6), Vector3(2.4, 1.2, 1.1), deg_to_rad(SIDE - 124))
	h.solid_(CD - out_() * 4.9 + Vector3.UP * 0.7, Vector3(1.7, 1.4, 0.7), out)
	# Base do anel: tres degraus redondos, a rampa e o proprio anel fechado.
	var c := CD + out_() * 2.7
	for q in [[5.0, 0.48], [4.2, 0.96], [3.4, 1.42]]:
		var b := StaticBody3D.new()
		b.set_meta("mat", "pedra")
		var k := CollisionShape3D.new()
		k.shape = CylinderShape3D.new()
		k.shape.radius = q[0] * 0.86
		k.shape.height = q[1] * 0.86
		k.position.y = q[1] * 0.43
		b.add_child(k)
		b.position = c
		h.add_child(b)
	var f := Node3D.new()
	h.add_child(f)
	f.position = c
	f.rotation.y = out + PI
	Lib.wedge(f, 1.24, 1.05, 2.4, 4.5, 0.1)
	h.solid_(c + Vector3.UP * 3.5, Vector3(5.2, 5.0, 0.5), out)


# ------------------------------------------------------------------ Dia a dia

func _process(d: float) -> void:
	if not game or not home.ready_ or not lamp:
		return
	door(d)
	var idle := home.act != "dobra"
	if idle:
		heat = move_toward(heat, 0.35 if ready_() else 0.0, d * 0.4)
		for i in 5:
			glow(i, 1.2 + 0.8 * sin(home.tide * 1.3 + i * 1.7) if ready_() else 0.0)
	whirl.set_shader_parameter("k", heat)
	vortex.visible = heat > 0.01
	lamp.light_energy = 0.5 + heat * 3.4
	if ball:
		ball.rotation.y += d * 0.4
	if who:
		choose(d)
	var near_ := idle and game.squad.any(func(p: Player): return not p.remote and p.global_position.distance_to(use_.global_position) < 7)
	holo.visible = near_ or who != null
	tip_.visible = who != null


func glow(i: int, k: float) -> void:
	var m := runes[i].material_override as ShaderMaterial
	if m:
		m.set_shader_parameter("glow", k)


func door(d: float) -> void:
	var o := Basis(Vector3.UP, deg_to_rad(SIDE)).inverse()
	var inside := false
	var by := false
	for p: Player in game.squad:
		var v: Vector3 = o * (p.global_position - home.CA) - Vector3(0, 0, home.RA - 0.15)
		inside = inside or v.z > -0.4 and not p.remote
		by = by or v.z > -4.5 and v.z < 3.6 and absf(v.x) < 3.4 and v.y > -1
	var was := gap
	gap = move_toward(gap, 1.0 if by and ready_() and home.act == "" else 0.0, d * 2.2)
	if was == 0 and gap > 0 or was == 1 and gap < 1:
		Sfx.at("eq_giro", home.polar(home.CA, SIDE, home.RA, 1.5), -4, 0.8)
	var e := smoothstep(0, 1, gap)
	leaves[0].position.x = -1.0 - 1.86 * e
	leaves[1].position.x = 1.0 + 1.86 * e
	if room.visible != hum.playing and ready_():
		hum.playing = room.visible
	hum.volume_db = -14 + heat * 8
	room.visible = home.in_.visible and (gap > 0 or inside or home.act == "dobra")


# ------------------------------------------------------------------ Monitor

func worlds() -> Array:
	## O ultimo mundo so aparece para quem pode comecar nele.
	## A Terra, so para quem ja consertou o Protetor da Paz.
	var l := range(7) if game.main.pick_any or Game.DIFF[game.main.diff].has("free") else range(6)
	# O Reino, para quem juntou as tres Lascas.
	return l + ([7] if Conta.paz and l.size() == 7 else []) + ([8] if Conta.reino and game.main.diff != 0 else [])


func note() -> String:
	return "Escolher o planeta" if ready_() and home.act == "" and not who else ""


func use(p: Player) -> void:
	if not ready_() or home.act != "" or who or p.remote or game.phase != "lobby":
		return
	who = p
	hold = 0.25
	p.frozen = true
	p.velocity = Vector3.ZERO
	pick = home.id
	step(1)
	Sfx.ui("ui_click", -4)


func leave() -> void:
	if who and home.act != "dobra":
		who.frozen = false
	who = null
	show_(home.id)


func step(s: int) -> void:
	var l := worlds()
	var i := l.find(pick)
	for n in l.size():
		i = posmod(i + s, l.size())
		if l[i] != home.id:
			break
	pick = l[i]
	show_(pick)


func show_(n: int) -> void:
	if ball:
		ball.queue_free()
	ball = Planeta.new(Planeta.OF[n], Estacao.SUN)
	ball.scale = Vector3.ONE * 0.34
	holo.add_child(ball)
	name_.text = Planeta.title(n)
	var can := worlds() if game else range(9)
	for i in 9:
		var c := Color(1, 1, 1) if i == n else Color(1.0, 0.72, 0.36) if i == home.id else Color(0.42, 0.80, 0.95)
		rows[i * 2].modulate = c if i in can else Color(c, 0.25)
		rows[i * 2 + 1].modulate = Color(c, 0.75) if i in can else Color(c, 0.2)
	bar.position.y = 0.350 - n * 0.087
	sub.text = World.named(n) + ("   ·   órbita atual" if n == home.id else "")


func choose(d: float) -> void:
	if not is_instance_valid(who) or home.act != "":
		who = null
		return
	who.listen(d)
	var to := out_()
	who.yaw = lerp_angle(who.yaw, atan2(-to.x, -to.z), 1 - exp(-5 * d))
	who.facing = lerp_angle(who.facing, atan2(to.x, to.z), 1 - exp(-8 * d))
	tip_.text = "Esquerda e direita: trocar     %s: viajar     %s: sair" % [Cfg.key("use", who.slot), Cfg.key("jump", who.slot)]
	hold = maxf(hold - d, 0)
	var c: Dictionary = who.cmd
	if hold <= 0 and absf(c.move.x) > 0.5:
		hold = 0.28
		step(1 if c.move.x > 0 else -1)
		Sfx.ui("ui_move", -6)
	elif absf(c.move.x) < 0.3 and hold < 0.2 and c.use and pick != home.id:
		c.use = false
		ask(pick)
	elif c.jump and hold < 0.1:
		c.jump = false
		leave()


func ask(n: int) -> void:
	## O dono da sala decide; os outros pedem a ele.
	if Rede.client():
		Rede.tell("dobra", n)
		return
	order(n)


func order(n: int) -> void:
	if home.act != "" or game.phase != "lobby" or not ready_() or n == home.id or n not in worlds():
		return
	Rede.news("dobra", [n])
	warp(n)


# ------------------------------------------------------------------ A dobra

var deck_ := false             # salto pedido no monitor das escotilhas: comeca direto la fora


func warp(n: int, from_deck := false) -> void:
	goal = n
	deck_ = from_deck
	who = null
	game.phase = "intro"
	home.act = "dobra"
	home.at = START if deck_ else 0.0
	for k in ["d_som", "d_fora", "d_salto", "d_ponte", "d_frente", "d_chega", "d_fim"]:
		home.did.erase(k)
	for p in game.squad:
		p.frozen = true
		p.velocity = Vector3.ZERO
	if not deck_:
		Sfx.at("portal_liga", gate.global_position + Vector3.UP * 3, 4)
	var f := Filme.new(game)
	home.film = f
	home.add_child(f)
	f.can_skip = not Rede.playing
	f.skipped = func(): home.at = maxf(home.at, LAND + 3.6)
	stars_()
	for c: Camera3D in f.cams.values():
		var m := MeshInstance3D.new()
		var q := QuadMesh.new()
		m.mesh = q
		var s := ShaderMaterial.new()
		s.shader = load("res://shaders/dobra_lente.gdshader")
		s.render_priority = 127
		m.material_override = s
		m.extra_cull_margin = 16000
		m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		m.position.z = -0.5
		m.visible = false
		c.add_child(m)
		lenses.append(s)
		glass.append(m)


func stars_() -> void:
	star_mat.shader = load("res://shaders/dobra_estrelas.gdshader")
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_custom_data = true
	mm.use_colors = true
	mm.mesh = QuadMesh.new()
	mm.instance_count = 7000
	var r := RandomNumberGenerator.new()
	r.seed = 9
	for i in mm.instance_count:
		var a := r.randf() * TAU
		var w := 75.0 + 1100.0 * pow(r.randf(), 1.5)
		var big := pow(r.randf(), 5.0)
		mm.set_instance_transform(i, Transform3D.IDENTITY)
		mm.set_instance_custom_data(i, Color(cos(a) * w, sin(a) * w, r.randf() * 5200.0, big))
		mm.set_instance_color(i, [Color(0.6, 0.8, 1.0), Color(0.85, 0.93, 1.0), Color(1.0, 0.86, 0.66), Color(0.72, 0.62, 1.0)][r.randi() % 4] * r.randf_range(0.35, 1.0))
	stars = MultiMeshInstance3D.new()
	stars.multimesh = mm
	stars.material_override = star_mat
	stars.custom_aabb = AABB(Vector3.ONE * -6000, Vector3.ONE * 12000)
	stars.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	home.add_child(stars)
	stars.visible = false
	tunnel = MeshInstance3D.new()
	var c := CylinderMesh.new()
	c.top_radius = 1500
	c.bottom_radius = 1500
	c.height = 9000
	c.radial_segments = 64
	c.rings = 12
	# Deitado: o eixo do cano e o rumo da nave (-z).
	var am := ArrayMesh.new()
	var ar := c.get_mesh_arrays()
	var vs: PackedVector3Array = ar[Mesh.ARRAY_VERTEX]
	for i in vs.size():
		vs[i] = Vector3(vs[i].x, vs[i].z, -vs[i].y)
	ar[Mesh.ARRAY_VERTEX] = vs
	am.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, ar)
	tunnel.mesh = am
	tun_mat.shader = load("res://shaders/dobra_tunel.gdshader")
	tun_mat.set_shader_parameter("blot", load("res://assets/world/noise.png"))
	tun_mat.set_shader_parameter("goal", (Planeta.LOOK[Planeta.OF[goal]][0] as Color).lerp(Color(0.6, 0.9, 1.0), 0.4))
	tunnel.material_override = tun_mat
	tunnel.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	home.add_child(tunnel)
	tunnel.visible = false


func outside(on: bool) -> void:
	## Troca a luz: la fora manda o sol, dentro mandam as lampadas.
	var h := home
	h.out_.visible = on
	h.in_.visible = not on
	h.sun.light_energy = 1.3 if on else 0.22
	h.sun.shadow_enabled = on
	h.env.fog_enabled = not on


func lens(k: float, flash := 0.0) -> void:
	for i in lenses.size():
		if is_instance_valid(glass[i]):
			glass[i].visible = k > 0.01 or flash > 0.01
			lenses[i].set_shader_parameter("k", k)
			lenses[i].set_shader_parameter("flash", flash)


func aim(from: Vector3, to: Vector3, fov: float) -> void:
	for p in home.film.cams:
		home.film.look(p, from, to, fov)


func film(d: float) -> void:
	var h := home
	var t := h.at
	var x := t - START
	# Velocidade da viagem: arranca devagar, dispara no salto e freia na chegada.
	var pull := smoothstep(0.5, 6.0, x)
	var fly := smoothstep(5.9, 6.5, x) * (1 - smoothstep(13.95, 14.25, x))
	run_ += d * (30 * pull + 5200 * fly)
	star_mat.set_shader_parameter("run", run_)
	star_mat.set_shader_parameter("long_", 2.0 + 260.0 * pow(pull, 4.0) + 1100.0 * fly)
	star_mat.set_shader_parameter("lit", lerpf(pull * 0.8, 0.75, fly) if x < 14.1 else 0.0)
	star_mat.set_shader_parameter("few", 1.0 - 0.78 * fly)
	star_mat.set_shader_parameter("blue", fly * 0.8)
	star_mat.set_shader_parameter("wide", 1.0 - fly * 0.35)
	tun_mat.set_shader_parameter("run", fmod(run_ / 5200.0, 400.0))
	tun_mat.set_shader_parameter("k", fly)
	if x < 0:
		portal_(t, d)
		return
	if h.once("d_som"):
		song = AudioStreamPlayer.new()
		song.bus = "Efeitos"
		song.stream = Sfx.pick("dobra")
		song.volume_db = 3
		h.add_child(song)
		song.play(maxf(x, 0))
		outside(true)
		stars.visible = true
	if x < 6.0:
		charge(x, pull)
	elif x < 14.2:
		tunnel_(x, fly)
	else:
		arrive(x - 14.2)
	if x > 17.9 and h.once("d_fim"):
		end()


func portal_(t: float, d: float) -> void:
	## Na sala: as runas acendem uma a uma e a boca abre.
	var h := home
	var out := out_()
	for i in 5:
		glow(RUNES[i], 1.0 + 7.0 * smoothstep(0.15 + i * 0.5, 0.35 + i * 0.5, t))
	heat = lerpf(0.35, 1.7, smoothstep(2.4, 3.1, t))
	var c := gate.global_position + Vector3.UP * 3.3
	var k := smoothstep(0, START, t)
	var flat_ := out.rotated(Vector3.UP, PI / 2)
	aim(CD - out * lerpf(8.6, 5.6, k) + flat_ * lerpf(2.6, 1.0, k) + Vector3.UP * lerpf(2.5, 2.9, k), c - Vector3.UP * 0.5 * (1 - k), lerpf(56, 74, smoothstep(2.5, START, t)))
	h.film.fade(maxf(1 - t / 0.35, smoothstep(START - 0.2, START, t)))
	lens(smoothstep(2.5, START, t) * 0.9)
	if t > 2.5:
		Fx.jolt(0.25)
		if randf() < d * 14:
			var a := randf() * TAU
			Fx.bolt(c, c + (flat_ * cos(a) + Vector3.UP * sin(a)) * randf_range(2.4, 4.2), BLUE)


func charge(x: float, pull: float) -> void:
	## La fora: o planeta velho fica para tras e a estacao comeca a esticar.
	var h := home
	var e := pow(clampf(x / 6.0, 0, 1), 3.0)
	# Encolhe como mola e dispara.
	var s := 1.0 - 0.16 * smoothstep(3.5, 5.3, x) + 2.4 * pow(smoothstep(5.25, 6.0, x), 2.0)
	h.out_.scale = Vector3(1, 1, s)
	h.ring_.rotation.y += pull * 0.05
	h.globe.position = Vector3(-560, -1080, -2900).lerp(Vector3(-900, -1500, 900), e)
	h.globe.scale = Vector3(1, 1, 1.0 + 2.2 * e) * 1950
	var cut := x > 3.1
	if not cut:
		var a := 0.50 + x * 0.10
		aim(Vector3(sin(a) * 126, 34 - x * 3, cos(a) * 126), Vector3(-6, -6, -10), 50)
	else:
		var y := (x - 3.1) / 2.9
		aim(Vector3(46 - 8 * y, 13 - 5 * y, -92 - 14 * y), Vector3(0, 0, 8), lerpf(52, 92, y * y))
	h.film.fade(maxf(1 - x / 0.3, 0))
	lens(0.75 * e, smoothstep(5.8, 6.0, x))
	Fx.jolt(0.12 + 0.5 * e)


func tunnel_(x: float, fly: float) -> void:
	var h := home
	if h.once("d_salto"):
		h.globe.visible = false
		tunnel.visible = true
		swap()
	var y := x - 6.0
	var flash := 1 - smoothstep(0.0, 0.28, y)
	var wob := sin(x * 9.0) * 0.03 + sin(x * 23.0) * 0.012
	h.out_.scale = Vector3(1 - wob, 1 - wob, 1.18 + 2.3 * exp(-y * 1.6) + wob * 2)
	h.film.fade(0)
	if y < 2.9:
		# Atras dela, mergulhando no tunel.
		var a := y * 0.16
		aim(Vector3(sin(a) * 60 - 18, 30 - y * 4, 150 - y * 9), Vector3(0, 2, -60), lerpf(112, 78, smoothstep(0, 1.6, y)))
		lens(0.45 + 0.55 * exp(-y * 1.5), flash)
	elif y < 5.6:
		if h.once("d_ponte"):
			outside(false)
			h.env.fog_enabled = false
		var z := (y - 2.9) / 2.7
		aim(h.CB + Vector3(sin(x * 0.5) * 0.4, 2.6, 8.2 - z * 2.2), h.CB + Vector3(0, 3.0, -14), lerpf(66, 96, z * z))
		h.tiny.scale = Vector3(1, 1, 1) * 0.92 * (1 + 0.15 * sin(x * 31.0))
		lens(0.28 + 0.4 * z, 1 - smoothstep(0, 0.12, y - 2.9))
	else:
		if h.once("d_frente"):
			outside(true)
		var z := (y - 5.6) / 2.6
		aim(Vector3(-34 + 20 * z, -9 + 16 * z, -105 + 12 * z), Vector3(0, 0, 20), lerpf(70, 100, z * z))
		h.out_.scale.z += 1.6 * z * z * z
		lens(0.35 + 0.5 * z * z, maxf(1 - smoothstep(0, 0.12, y - 5.6), smoothstep(0.93, 1.0, z)))
	Fx.jolt(0.22)


func swap() -> void:
	## Troca de verdade: globo, holograma, nomes, luz da janela e o destino da partida.
	var h := home
	h.orbit(goal)
	h.globe.visible = false
	if not deck_ and (Rede.lead() or not Rede.playing):
		Conta.orbit = goal if goal != 6 else 0
		Conta.save()
		game.main.planet = goal
	for q in [h.tiny, h.globe]:
		q.process_mode = PROCESS_MODE_INHERIT


func arrive(y: float) -> void:
	var h := home
	if h.once("d_salto"):
		swap()
	if h.once("d_chega"):
		outside(true)
		tunnel.visible = false
		stars.visible = false
		h.globe.visible = true
		Fx.jolt(1.4)
	# Freia: a estacao encolhe e balanca, o planeta chega esticado e assenta.
	var b := exp(-y * 4.0)
	h.out_.scale = Vector3(1, 1, 1 + 2.0 * b * cos(y * 9.0))
	var e := 1 - pow(1 - clampf(y / 1.5, 0, 1), 4)
	h.globe.position = Vector3(-400, -700, -13000).lerp(Vector3(-560, -1080, -2900), e)
	h.globe.scale = Vector3(1, 1, lerpf(6.0, 1.0, e)) * 1950
	var a := 0.10 + y * 0.10
	aim(Vector3(sin(a) * 140 + 10, 34 + y * 2, cos(a) * 140), Vector3(-26, -22, -50), lerpf(84, 50, smoothstep(0, 1.6, y)))
	h.film.fade(smoothstep(3.3, 3.7, y))
	lens(0.9 * b, exp(-y * 5.0))


func end() -> void:
	var h := home
	outside(false)
	h.out_.scale = Vector3.ONE
	h.tiny.scale = Vector3.ONE * 0.92
	h.globe.position = Vector3(-560, -1080, -2900)
	h.globe.scale = Vector3.ONE * 1950
	h.globe.visible = true
	stars.queue_free()
	tunnel.queue_free()
	lenses.clear()
	glass.clear()
	heat = 1.2
	h.act = ""
	h.at = 0
	var f := h.film
	f.can_skip = false
	f.fade(1)
	var w := f.create_tween()
	w.tween_method(f.fade, 1.0, 0.0, 0.5)
	for p in f.cams:
		p.cam.make_current()
	w.tween_callback(f.finish)
	if is_instance_valid(song):
		var s := song.create_tween()
		s.tween_property(song, "volume_db", -60.0, 1.4)
		s.tween_callback(song.queue_free)
	game.phase = "lobby"
	for p in game.squad:
		p.frozen = false
		p.fall_v = 0
	show_(h.id)
	game.tell(Planeta.title(h.id), "%s: nova órbita da estação" % h.biome.name)
	if deck_:
		game.shout("Escotilhas liberadas")
	else:
		get_tree().create_timer(4.2).timeout.connect(bill)


func bill() -> void:
	## A conta chega.
	if not is_inside_tree():
		return
	Conta.debt += FEE
	Conta.save()
	Sfx.ui("atlas_conta", 0, 0)
	game.tell("Mensagem da Atlas", "Adicionamos 7 milhões de nanites ao seu débito")
	if not game.calm():
		Registro.open(Registro.GATE, game.squad.filter(func(p): return not p.remote).map(func(p): return Elenco.who(p)))
	for p in game.squad:
		if not p.remote:
			p.hud.say("Débito com a Atlas: %d milhões de nanites" % (Conta.debt / 1000000))

class_name R34
extends Node3D
## Robo de guerra: cai como meteoro, anda atras do dono, soca quem chega perto, apara ataques de longe contra chefes e, no aperto, fecha uma barreira em volta dele.

const LAST := 0.10            # vida em que ele fecha a barreira
const TROOP := 300.0          # espera entre barreiras
const HOLD := 10.0
const REST := 40.0
const BUILD := 2.1
const UNDO := 1.5
const CLIMB := 0.62
const HIP := 0.90
const TH := 0.46
const SH := 0.50
const SOLE := 0.115
const PUNCH := 0.55           # duracao de um soco
const POW := 0.21             # quando o punho chega
const ORDER := [0, 4, 2, 6, 1, 5, 3, 7]
var who: Player
var mode := "wait"
var t := 0.0
var vel := Vector3.ZERO
var yaw := 0.0
var step_ := 0.0
var core := Node3D.new()      # bacia
var head := Node3D.new()
var arms: Array = []
var legs: Array = []
var fort := Node3D.new()
var plates: Array[Node3D] = []
var petals: Array[Node3D] = []
var slam := {}
var curl := 0.0               # agachado
var up_ := 0.0                # escudos erguidos
var parry_t := 0.0
var cool := 0.0
var jab := 0.0
var from_ := Vector3.ZERO
var prey: Foe = null          # quem ele esta socando
var fist := 0                 # braco da vez
var blow := -1.0              # segundos dentro do soco; -1 = parado
var breath_ := 0.0            # folga entre socos
var seek := 0.0
var land := Vector3.ZERO
var lamp := OmniLight3D.new()
var gap := 0.0
var k := 1.0                  # tamanho da barreira
var last_floor := 0.0
var form := 0.0               # quanto do domo ja existe, em segundos
var shell := Node3D.new()     # carapaca do dorso
var rods: Array[Node3D] = []
# Brincadeiras: postura pedida por Brinca.
var sit := 0.0
var flat := 0.0                # deitado de costas
var joy := 0.0                 # bracos abertos
var bow := 0.0                 # abaixa a cabeca
var stumble := 0.0             # tropecando para tras
var reel := Vector2.ZERO       # tonto
var nod_ := Vector3.ZERO


func calm() -> void:
	sit = 0
	flat = 0
	joy = 0
	bow = 0
	stumble = 0
	reel = Vector2.ZERO
	nod_ = Vector3.ZERO
	if mode == "follow":
		blow = -1


func goal_() -> Vector3:
	return who.global_position + Basis(Vector3.UP, who.yaw) * Vector3(1.6 + who.wide, 0, 1.3)


func _init(p: Player) -> void:
	who = p


func part(on: Node3D, id: String) -> MeshInstance3D:
	return Lib.crafted(on, "world/r34", id, 0.35, 1.6, 3.4)


func _ready() -> void:
	top_level = true
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	k = 1.75 if who is Rex else 1.0
	add_child(core)
	part(core, "tronco")
	core.add_child(shell)
	part(shell, "carapaca")
	head.position = Vector3(0, 0.86, 0.14)
	core.add_child(head)
	part(head, "cabeca")
	for x in [1.0, -1.0]:
		var a := Node3D.new()
		a.position = Vector3(x * 0.70, 0.66, 0)
		core.add_child(a)
		part(a, "braco")
		var b := Node3D.new()
		b.position = Vector3(0, -0.45, 0)
		a.add_child(b)
		part(b, "antebraco")
		var s := Node3D.new()
		core.add_child(s)
		part(s, "ombreira")
		arms.append({x = x, a = a, b = b, s = s})
		var h := Node3D.new()
		var n := Node3D.new()
		var f := Node3D.new()
		for q in [[h, "coxa"], [n, "canela"], [f, "pe"]]:
			add_child(q[0])
			part(q[0], q[1])
		if x < 0:
			# A placa da coxa fica sempre do lado de fora.
			(h.get_child(0) as Node3D).rotation.y = PI
		legs.append({x = x, h = h, n = n, f = f, on = true})
	fort.top_level = true
	fort.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	fort.visible = false
	add_child(fort)
	for i in 8:
		for roof in [false, true]:
			var n := Node3D.new()
			fort.add_child(n)
			part(n, "petala" if roof else "placa_%d" % (i % 2))
			(petals if roof else plates).append(n)
	for i in 8:
		var n := Node3D.new()
		n.top_level = true
		n.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
		n.visible = false
		add_child(n)
		part(n, "pistao")
		rods.append(n)
	lamp.light_color = Color(1, 0.2, 0.1)
	lamp.omni_range = 3.0
	lamp.light_energy = 0.22
	lamp.position = Vector3(0, 0.1, 0.6)
	head.add_child(lamp)
	global_position = who.global_position
	visible = false


# ------------------------------------------------------------------ Estado

func go(s: String) -> void:
	mode = s
	t = 0


func fight(d: float) -> void:
	## Socos simples, um braco de cada vez, em quem chega perto do dono.
	breath_ -= d
	seek -= d
	if prey and (not is_instance_valid(prey) or prey.dead or prey.spared() or prey.global_position.distance_to(who.global_position) > 9 or not who.alive):
		prey = null
	if not prey and seek <= 0 and who.alive and parry_t <= 0:
		seek = 0.2
		var best := 5.5
		for f: Foe in get_tree().get_nodes_in_group("foe"):
			var x := f.global_position.distance_to(global_position) - f.size * 0.5
			if x < best and not f.dead and not f.spared() and f.global_position.distance_to(who.global_position) < 7.5 and absf(f.closest(global_position + Vector3.UP * 1.2).y - global_position.y - 1.2) < 1.7:
				best = x
				prey = f
	if blow < 0:
		if prey and breath_ <= 0 and parry_t <= 0 and near_(prey) < 2.1:
			blow = 0
			fist = 1 - fist
			Sfx.at("mech", global_position, -10, 1.5)
		return
	var was := blow
	blow += d
	if was < POW and blow >= POW and prey and near_(prey) < 2.7:
		var c := prey.closest(global_position + Vector3.UP * 1.25)
		var dir := ((prey.global_position - global_position) * Vector3(1, 0, 1)).normalized()
		Fx.flash(c, Color(1, 0.8, 0.45), 0.8, 0.1)
		Fx.sparks(c, Color(1, 0.75, 0.35), 12, 7, 0.05, 0.35, dir, 60)
		Sfx.at("impacto", c, -5, randf_range(1.25, 1.45))
		if not who.remote:
			prey.hit_by(who.seat)
			prey.take(Pets.full(who, "r34", 20) * Achados.bite(who, "r34", prey), dir * 4 + Vector3.UP, c)
	if blow >= PUNCH:
		blow = -1
		breath_ = 0.35


func near_(f: Foe) -> float:
	## Do peito dele ate a pele do alvo, no plano.
	return ((f.closest(global_position + Vector3.UP * 1.25) - global_position) * Vector3(1, 0, 1)).length()


func ready_() -> bool:
	return mode == "follow" and who.r34_t <= 0


func locks() -> bool:
	## O dono nao sofre nada enquanto a barreira existe.
	return mode in ["climb", "cage", "open"]


func saves() -> bool:
	## Pronta para fechar, ou ainda chegando: segura a vida do dono ate la.
	return who.alive and who.r34_t <= 0 and mode in ["wait", "fall", "follow"]


func holds() -> bool:
	return mode == "cage" or mode == "climb" and t > CLIMB * 0.5 or mode == "open" and t < UNDO * 0.7


func floor_(p: Vector3) -> float:
	var y := World.me.h(p.x, p.z)
	var hit := get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(Vector3(p.x, maxf(who.global_position.y, global_position.y) + 1.4, p.z), Vector3(p.x, y - 1, p.z), 1))
	if hit and hit.normal.y > 0.55 and hit.position.y > y and hit.position.y < maxf(who.global_position.y, global_position.y) + 0.7:
		y = hit.position.y
	return y


func block(from: Vector3) -> bool:
	## Ataque de longe em luta com chefe: ele se mete na frente. Um golpe a cada 2 segundos.
	if mode != "follow" or not who.game or who.game.bosses.is_empty() or from.distance_to(who.global_position) < 7.5 or global_position.distance_to(who.global_position) > 9:
		return false
	if parry_t > 0:
		return true
	if cool > 0:
		return false
	parry(from)
	Rede.tell("apara", from)
	return true


func parry(from: Vector3) -> void:
	parry_t = 0.4
	cool = 2.0
	from_ = from
	jab = 1.0
	var d := ((from - who.global_position) * Vector3(1, 0, 1)).normalized()
	global_position = who.global_position + d * (1.5 + who.wide)
	global_position.y = floor_(global_position)
	yaw = atan2(d.x, d.z)
	var c := global_position + d * 0.8 + Vector3.UP * 1.4
	Fx.flash(c, Color(1, 0.8, 0.45), 1.3, 0.14)
	Fx.sparks(c, Color(1, 0.75, 0.35), 26, 9, 0.06, 0.5, d, 70)
	Fx.ring(c, Color(1, 0.7, 0.35), 2.4, 0.3)
	Sfx.at("impacto", c, 0, 1.25)
	Fx.jolt(0.3, c)


func cage() -> void:
	## Sobe em cima do dono e comeca a barreira.
	who.r34_t = TROOP
	slam.clear()
	land = global_position
	go("climb")
	Sfx.at("mech", global_position, 2, 0.7)
	if who.hud:
		who.hud.say("R34: protocolo de proteção")


func _process(d: float) -> void:
	d = clampf(d, 0.0005, 0.05)
	t += d
	cool -= d
	parry_t -= d
	jab = maxf(jab - d * 3.5, 0)
	who.r34_t -= d
	var was := global_position
	match mode:
		"wait": wait_()
		"doca": dock(d)
		"fall": fall(d)
		"follow": follow(d)
		"climb": climb()
		"cage": build(d)
		"open": undo()
		"down": down()
		"rest": rest(d)
		"solda": weld(d)
	if mode != "wait":
		vel = vel.lerp((global_position - was) / d, 1 - exp(-12 * d)) if mode in ["follow", "solda", "doca"] and curl < 0.5 else Vector3.ZERO
		body(d)


func wait_() -> void:
	if who.game and who.game.phase not in ["hunt", "boss", "clear"] or not who.alive:
		t = 0
	elif who.ark:
		t = 0
	elif t > 2.0:
		var b := Basis(Vector3.UP, who.yaw)
		land = who.global_position + b * Vector3(3.2 + who.wide, 0, -2.2)
		land.y = floor_(land)
		global_position = land + Vector3.UP * 170
		visible = true
		curl = 1
		go("fall")
		Sfx.ui("drop", -6, 0)


func dock(d: float) -> void:
	## Na baia: nao cabe na capsula. Espera na doca, acompanha ate a beira do tubo e pula atras dela.
	var a := who.ark
	if not a:
		go("wait")
		visible = false
		return
	const LEAP := 0.42
	var edge := a.hole + Vector3(a.side * 2.05 * k, 0, 1.0)
	if a.fall <= 0.06:
		var goal := edge if a.mode == "dentro" else a.hole + Vector3(a.side * 2.3 * k, 0, 4.4)
		var v := (goal - global_position) * Vector3(1, 0, 1)
		global_position += v.limit_length(1) * minf(v.length() * 3.0, 3.4) * d
		global_position.y = a.hole.y
		var see := (who.global_position - global_position) * Vector3(1, 0, 1)
		if v.length() > 0.5:
			see = v
		yaw = lerp_angle(yaw, atan2(see.x, see.z), 1 - exp(-7 * d))
		curl = move_toward(curl, 0.0, d * 2)
		slam.erase("pulo")
		land = global_position
		return
	if not slam.has("pulo"):
		slam.pulo = true
		Sfx.at("r34_passo", global_position, 2, 0.8)
	var x := (a.fall - 0.06) / LEAP
	curl = smoothstep(0.1, 0.8, x)
	yaw += d * 6 * curl
	if x < 1:
		global_position = land.lerp(a.hole, x) + Vector3.UP * sin(x * PI) * 1.9
	else:
		var f := (x - 1) * LEAP
		global_position = a.hole + Vector3.DOWN * (6.0 * f + 20.0 * f * f)


func fall(d: float) -> void:
	const T := 1.35
	if t < T:
		var x := t / T
		global_position = land + Vector3(-34, 170, 20) * (1 - x) * (1 - x * 0.2)
		yaw += d * 5
		var up := Vector3(-0.2, 1, 0.1)
		Fx.beam(global_position + up, global_position + up * 10, Fx.EMBER, 0.7, 0.3)
		for i in 2:
			Vfx.puff(global_position + Vfx.around(Vector3.UP, 1.5) * 0.7, up * 9, 0.5, 1.7, 0.5, Color.WHITE, true)
		return
	if not slam.has("chao"):
		slam.chao = true
		global_position = land
		Fx.boom(land + Vector3.UP * 0.5, Fx.EMBER, 8)
		Vfx.burst(World.me.biome.soil, land, 3.5, 34, 20)
		Vfx.flames(land, 2.4, 16, 7)
		Fx.jolt(1.1, land)
		Sfx.at("boom", land, 5, 0.75)
		Sfx.at("impacto", land, 4, 0.7)
		if not who.remote:
			for f: Foe in get_tree().get_nodes_in_group("foe"):
				if not f.dead and not f.spared() and f.mid().distance_to(land) < 7:
					f.hit_by(who.seat)
					f.take(Pets.full(who, "r34", 60) * Achados.bite(who, "r34", f), (f.mid() - land).normalized() * 6, f.mid())
	if randf() < d * 30:
		smoke(0.5)
	if t > T + 1.1:
		curl = move_toward(curl, 0, d * 1.5)
	if t > T + 1.9:
		go("follow")


func torch() -> Vector3:
	return head.to_global(Vector3(0, 0.1, 0.4))


func weld(d: float) -> void:
	## Emprestado ao satelite: planta os pes na frente dele e solda ate acabar.
	var o := Antena.me
	if who.lent != "r34" or not o:
		go("follow")
		return
	curl = move_toward(curl, 0.0, d * 1.4)
	up_ = move_toward(up_, 0.0, d * 4)
	var out := (global_position - o.global_position) * Vector3(1, 0, 1)
	var v := out.normalized() * o.stand - out if out.length() > 0.5 else Vector3(o.stand, 0, 0)
	if v.length() > 0.2:
		global_position += v.normalized() * minf(minf(4 + v.length() * 2, 16) * d, v.length())
	global_position.y = lerpf(global_position.y, floor_(global_position), 1 - exp(-14 * d))
	yaw = lerp_angle(yaw, atan2(-out.x, -out.z), 1 - exp(-6 * d))


func follow(d: float) -> void:
	if who.lent == "r34" and Antena.me:
		go("solda")
		return
	if who.skit.with("r34"):
		who.skit.bot(self, d)
		return
	if sit + flat + joy + bow + stumble > 0:
		sit = move_toward(sit, 0, d * 2.5)
		flat = move_toward(flat, 0, d * 2.0)
		joy = move_toward(joy, 0, d * 3)
		bow = move_toward(bow, 0, d * 3)
		stumble = move_toward(stumble, 0, d * 3)
		reel = reel.move_toward(Vector2.ZERO, d)
		nod_ = nod_.move_toward(Vector3.ZERO, d)
	curl = move_toward(curl, 0.0 if who.alive else 0.7, d * 1.4)
	var b := Basis(Vector3.UP, who.yaw)
	var goal := who.global_position + b * Vector3(1.6 + who.wide, 0, 1.3)
	var boss: Foe = null
	if who.game:
		for f in who.game.bosses:
			if is_instance_valid(f) and not f.dead and not f.spared():
				boss = f
	var look := Vector3.ZERO
	if boss and who.alive:
		# Entre o chefe e o dono, um pouco de lado para nao tapar a mira.
		look = (boss.mid() - who.global_position) * Vector3(1, 0, 1)
		var n := look.normalized()
		goal = who.global_position + n * (1.7 + who.wide) + n.cross(Vector3.UP) * 1.3
	up_ = move_toward(up_, 1.0 if parry_t > -0.6 and cool > 0 and jab + parry_t > -0.6 else 0.35 if boss else 0.0, d * 7)
	fight(d)
	if prey:
		look = (prey.global_position - global_position) * Vector3(1, 0, 1)
		goal = prey.global_position - look.normalized() * (1.15 + prey.size * 0.55)
	var v := (goal - global_position) * Vector3(1, 0, 1)
	if v.length() > 42:
		global_position = goal
		global_position.y = floor_(goal)
		Fx.ring(global_position, Fx.EMBER, 3, 0.4)
	elif parry_t <= 0 and v.length() > (0.25 if vel.length() > 1.5 else 0.9):
		global_position += v.normalized() * minf(clampf(v.length() * 2.8, 2.0, 17.0) * d, v.length())
	var y := floor_(global_position)
	global_position.y = lerpf(global_position.y, y, 1 - exp(-14 * d))
	var face := vel * Vector3(1, 0, 1)
	if parry_t <= 0:
		if look.length() > 0.5 and face.length() < 5:
			yaw = lerp_angle(yaw, atan2(look.x, look.z), 1 - exp(-8 * d))
		elif face.length() > 0.8:
			yaw = lerp_angle(yaw, atan2(face.x, face.z), 1 - exp(-8 * d))
		else:
			yaw = lerp_angle(yaw, who.yaw + PI, 1 - exp(-2 * d))
	if not who.remote and who.alive and not who.frozen and who.hp <= who.max_hp * LAST * 1.001 and who.r34_t <= 0:
		if v.length() > 12:
			global_position = who.global_position + Vector3(1.4, 0, 1.0)
			global_position.y = floor_(global_position)
		Rede.tell("barreira")
		cage()


# ------------------------------------------------------------------ Barreira

func base() -> Vector3:
	## Pe da barreira: o ponto mais baixo do chao em volta, para nao sobrar fresta.
	var c := who.global_position
	var y := c.y
	for i in 8:
		var a := i * TAU / 8
		var g := World.me.h(c.x + cos(a) * 1.5 * k, c.z + sin(a) * 1.5 * k)
		if g > c.y - 0.7:
			y = minf(y, g)
	return Vector3(c.x, y - 0.06, c.z)


func crown_() -> Vector3:
	return fort.global_position + Vector3.UP * (2.85 * k)


func climb() -> void:
	fort.global_position = base()
	fort.rotation.y = yaw
	fort.scale = Vector3.ONE * k
	var x := clampf(t / CLIMB, 0, 1)
	global_position = land.lerp(crown_(), x) + Vector3.UP * sin(x * PI) * 1.6
	curl = lerpf(curl, 1, x * 0.4)
	up_ = 0
	if x >= 1:
		Fx.jolt(0.3, global_position)
		Sfx.at("barreira", fort.global_position, 3)
		fort.visible = true
		go("cage")
		pose_fort(0)


func pose_fort(x: float) -> void:
	## x em segundos: os membros se espalham, as chapas escorrem de tras deles e o teto abre como leque debaixo da carapaca.
	form = x
	for i in 8:
		var own: float = i * TAU / 8
		var host: float = own
		if i == 0:
			host = TAU / 8
		elif i == 4:
			host = 3 * TAU / 8
		var o: float = 0.42 + ORDER.find(i) * 0.07 + (0.12 if i in [0, 4] else 0.0)
		var z := clampf((x - o) / 0.42, 0, 1)
		var e := z * z * (2.2 - 1.2 * z)
		var w := smoothstep(0.0, 0.38, x - o - 0.36) if i in [0, 4] else 1.0
		var n := plates[i]
		n.visible = z > 0
		if z > 0:
			# Desce telescopica atras do membro; as da frente e de tras ainda correm para o lado.
			var s := Vector3(lerpf(0.8, 1, z), lerpf(0.12, 1, e), lerpf(0.8, 1, z)) * Vector3(1 + 0.05 * (1 - w), 1, 1 + 0.05 * (1 - w))
			n.transform = Transform3D(Basis(Vector3.UP, lerpf(host, own, w)) * Basis.from_scale(s), Vector3(0, 2.33 * (1 - s.y), 0))
		if z >= 1 and w >= 1 and not slam.has(i):
			slam[i] = true
			var p := fort.global_transform * (Basis(Vector3.UP, own) * Vector3(0, 0.1, 1.6))
			Vfx.burst(World.me.biome.soil, World.me.on(p.x, p.z), 0.9, 7, 5)
			Fx.sparks(p + Vector3.UP * 1.2 * k, Color(1, 0.75, 0.35), 10, 5, 0.05, 0.4)
			Sfx.at("encaixe", p, 2, randf_range(0.7, 0.9))
			Fx.jolt(0.16, p)
		z = clampf((x - 1.05) / 0.85, 0, 1)
		e = z * z * (3 - 2 * z)
		n = petals[i]
		n.visible = z > 0
		if z > 0:
			var a := lerpf(PI, own if i <= 4 else own, e)
			var grow := lerpf(0.45, 1.0, minf(z * 2.2, 1))
			n.transform = Transform3D(Basis(Vector3.UP, a) * Basis.from_scale(Vector3(grow, grow, grow)), Vector3(0, 2.33 + (1 - grow) * 0.55 + 0.02 * absf(i - 4) * (1 - e), 0))
	if x >= BUILD and not slam.has("teto"):
		slam.teto = true
		Sfx.at("impacto", global_position, 2, 0.8)
		Fx.ring(fort.global_position + Vector3.UP, Color(0.45, 0.95, 1), 5 * k, 0.6)
		Fx.lamp(fort.global_position + Vector3.UP * 2, Color(0.45, 0.95, 1), 9, 5, 0.6)
	for q in [["pes", 0.5], ["maos", 0.62]]:
		if x > q[1] and mode == "cage" and not slam.has(q[0]):
			slam[q[0]] = true
			Sfx.at("mech", fort.global_position, 2, 0.85)
			Sfx.at("impacto", fort.global_position, -2, 1.0)
			for s in [-1.0, 1.0]:
				var p := fort.global_transform * (Basis(Vector3.UP, s * PI / 2) * Vector3(0, 0.1, 1.95))
				Vfx.burst(World.me.biome.soil, World.me.on(p.x, p.z), 1.2, 10, 7)


# ------------------------------------------------------------------ O corpo vira o domo

func ease_(at: float, span: float) -> float:
	## Ida com um tranco no fim.
	var z := clampf((form - at) / span, 0, 1)
	return z * z * (3 - 2 * z) + sin(z * PI) * z * 0.10


func spot(phi: float, r: float, y: float, tilt := 0.0, size := 1.0, twist := 0.0) -> Transform3D:
	## Lugar no domo: angulo em volta, raio e altura; a peca desce em -y e olha para fora.
	var t := Basis(Vector3.UP, phi)
	return fort.global_transform * Transform3D(t * Basis(Vector3.RIGHT, tilt) * Basis(Vector3.UP, twist) * Basis.from_scale(Vector3.ONE * size), t * Vector3(0, y, r))


static func meld(n: Node3D, to: Transform3D, m: float) -> void:
	if m > 0:
		n.global_transform = n.global_transform.interpolate_with(to, m)


func rod(i: int, a: Vector3, b: Vector3, on: float, fat := 1.0) -> void:
	## Pistao que estica entre duas pecas.
	var n := rods[i]
	n.visible = on > 0.03 and a.distance_to(b) > 0.05
	if not n.visible:
		return
	var y := b - a
	var u := y.normalized()
	var x := u.cross(Vector3.UP if absf(u.y) < 0.95 else Vector3.RIGHT).normalized()
	n.global_transform = Transform3D(Basis(x * k * fat, y, x.cross(u) * k * fat), a)


func morph() -> void:
	## Os proprios membros soltam das juntas, descem pela cupula e viram as travas da parede.
	if mode not in ["cage", "open"]:
		for n in rods:
			n.visible = false
		shell.transform = Transform3D()
		return
	var mc := ease_(0.0, 0.5)
	meld(core, spot(0, 0, 2.70, 0, 1.0), mc)
	meld(shell, core.global_transform * Transform3D(Basis(Vector3.RIGHT, -0.12) * Basis.from_scale(Vector3.ONE * 1.22), Vector3(0, -0.30, -0.10)), ease_(0.9, 0.5))
	var r := 0
	for i in 2:
		var g: Dictionary = legs[i]
		var x: float = g.x
		var phi := x * PI / 2
		var m := ease_(0.06, 0.44)
		meld(g.h, spot(phi, 0.66, 2.96, -1.10, 1.25, -x * PI / 2), m)
		meld(g.n, spot(phi, 1.74, 1.72, 0.0, 1.45), m)
		meld(g.f, spot(phi, 1.86, 0.18, 0.0, 1.5), m)
		rod(r, g.h.global_transform * Vector3(0, -0.40, 0), g.n.global_transform * Vector3(0, -0.02, 0), m)
		rod(r + 1, g.n.global_transform * Vector3(0, -0.45, 0), g.f.global_transform * Vector3(0, -0.02, 0), m, 1.3)
		r += 2
		var q: Dictionary = arms[i]
		m = ease_(0.16, 0.46)
		phi = x * PI * 0.75
		meld(q.a, spot(phi, 0.62, 2.98, -1.10, 1.2), m)
		meld(q.b, spot(phi, 1.76, 1.95, 0.0, 1.45), m)
		rod(r, q.a.global_transform * Vector3(0, -0.40, 0), q.b.global_transform * Vector3(0, -0.02, 0), m)
		r += 1
		m = ease_(0.26, 0.48)
		phi = x * PI * 0.25
		meld(q.s, spot(phi, 1.80, 1.28, 0.0, 1.62), m)
		rod(r, core.global_transform * Vector3(x * 0.40, 0.45, 0.25), q.s.global_transform * Vector3(0, 0.34, -0.05), m)
		r += 1


func build(d: float) -> void:
	global_position = crown_()
	curl = move_toward(curl, 1, d * 4)
	pose_fort(t)
	var on := t - BUILD
	if on > 0:
		if not who.remote:
			who.mend(minf(who.max_hp * d / HOLD * 1.05, who.max_hp - who.hp))
		gap -= d
		if gap <= 0:
			gap = 0.55
			for i in 5:
				var a := randf() * TAU
				Fx.sparks(fort.global_position + Vector3(cos(a) * 1.7 * k, randf_range(0.3, 2.4) * k, sin(a) * 1.7 * k), Color(0.45, 1, 0.55), 2, 1.4, 0.06, 0.9, Vector3.UP, 20, 1.0)
	# Quem encosta e empurrado para fora.
	if Rede.lead() or not Rede.client():
		for f: Foe in get_tree().get_nodes_in_group("foe"):
			var v := (f.global_position - fort.global_position) * Vector3(1, 0, 1)
			if not f.boss and not f.dead and v.length() < 2.1 * k + 0.3:
				f.push += (v.normalized() if v.length() > 0.1 else Vector3.RIGHT) * 60 * d
	if on > HOLD:
		go("open")
		slam = {"teto": true, "pes": true, "maos": true, 0: 1, 1: 1, 2: 1, 3: 1, 4: 1, 5: 1, 6: 1, 7: 1}
		Sfx.at("barreira", fort.global_position, 0, 1.25)
		if not who.remote:
			who.hp = who.max_hp


func undo() -> void:
	global_position = crown_()
	pose_fort(BUILD * (1 - t / UNDO))
	if t >= UNDO:
		fort.visible = false
		var b := Basis(Vector3.UP, who.yaw)
		from_ = global_position
		land = who.global_position + b * Vector3(1.8 + who.wide, 0, 1.6)
		land.y = floor_(land)
		go("down")


func down() -> void:
	var x := clampf(t / 0.7, 0, 1)
	global_position = from_.lerp(land, x) + Vector3.UP * sin(x * PI) * 0.9
	yaw = lerp_angle(yaw, who.yaw + PI, 0.2)
	if x >= 1:
		Vfx.burst(World.me.biome.soil, land, 1.4, 12, 8)
		Sfx.at("impacto", land, 0, 0.85)
		Fx.jolt(0.3, land)
		go("rest")


func smoke(s: float) -> void:
	for x in [0.24, -0.24]:
		Vfx.puff(core.global_transform * Vector3(x, 1.0, -0.42), Vector3(randf_range(-0.3, 0.3), 1.6, randf_range(-0.3, 0.3)), 0.12, 0.75 * s + 0.3, 1.5, Color(0.42, 0.42, 0.45), false, 1.0, 1.0)


func rest(d: float) -> void:
	curl = move_toward(curl, 1, d * 2)
	gap -= d
	if gap <= 0:
		gap = lerpf(0.09, 0.4, t / REST)
		smoke(1.0 - 0.6 * t / REST)
		if randf() < 0.12:
			Fx.sparks(core.global_transform * Vector3(randf_range(-0.4, 0.4), 0.7, 0.3), Color(1, 0.75, 0.35), 6, 3, 0.04, 0.4)
			Sfx.at("choque", global_position, -16, 1.4)
	if t > REST or global_position.distance_to(who.global_position) > 120:
		if t > REST:
			Sfx.at("starup", global_position, -8, 1.3)
			go("follow")


# ------------------------------------------------------------------ Corpo

static func bend(h: Node3D, n: Node3D, a: Vector3, g: Vector3, pole: Vector3) -> Vector3:
	## Duas pecas ligadas: devolve o tornozelo de verdade.
	var v := g - a
	var l := clampf(v.length(), 0.18, TH + SH - 0.01)
	v = v.normalized()
	var c := (TH * TH + l * l - SH * SH) / (2 * l)
	var o := (pole - v * pole.dot(v)).normalized()
	var m := a + v * c + o * sqrt(maxf(TH * TH - c * c, 0))
	var e := a + v * l
	for q in [[h, a, m], [n, m, e]]:
		var y: Vector3 = (q[1] - q[2]).normalized()
		var z := (o - y * o.dot(y)).normalized()
		q[0].transform = Transform3D(Basis(y.cross(z), y, z), q[1])
	return e


func body(d: float) -> void:
	if mode != "follow":
		blow = -1
		prey = null
	# Recuo do braco (-1), punho estendido (1) e volta.
	var hook := 0.0
	if blow >= 0:
		hook = -sin(clampf(blow / 0.14, 0, 1) * PI / 2) if blow < 0.14 else lerpf(-1, 1, smoothstep(0.14, POW, blow)) if blow < POW + 0.07 else 1 - smoothstep(POW + 0.07, PUNCH, blow)
	var roof := mode in ["climb", "cage", "open", "down"]
	global_basis = Basis(Vector3.UP, yaw)
	var fast := (vel * Vector3(1, 0, 1)).length()
	var fwd := signf((vel * global_basis).z + 0.01)
	var lap := clampf(0.9 + fast * 0.27, 1.0, 4.0)      # metros por volta das duas pernas
	step_ = fposmod(step_ + fast * d / lap * fwd, 1.0)
	var go_ := smoothstep(0.3, 1.6, fast)
	var duty := clampf(1.0 / lap, 0.28, 0.6)
	var tm := Time.get_ticks_msec() * 0.001
	var hip := HIP - curl * 0.42 - go_ * 0.05 + sin(tm * 1.8) * 0.012 * (1 - go_) + absf(sin(step_ * TAU)) * 0.06 * go_ - jab * 0.12
	core.position = Vector3(sin(step_ * TAU) * 0.05 * go_, hip, -0.05 * curl - jab * 0.15)
	core.rotation = Vector3(0.10 + clampf(fast * 0.022, 0, 0.24) * fwd + curl * 0.22 - jab * 0.2, cos(step_ * TAU) * 0.10 * go_, sin(step_ * TAU) * 0.05 * go_)
	var side_: float = arms[fist].x
	core.rotation.y += -side_ * hook * 0.55
	core.rotation.x += maxf(hook, 0) * 0.16
	core.position.z += hook * 0.14
	core.position.y -= absf(hook) * 0.05
	var lie := Basis(Vector3.RIGHT, -PI * 0.5 * 0.97 * flat)
	var rise := lie.inverse() * Vector3(0, 0.42 * flat, 0)
	if sit + flat + bow + stumble + reel.length() > 0.001:
		core.position.y = lerpf(core.position.y, 0.36, sit)
		core.position.z = lerpf(core.position.z, -0.10, sit)
		core.rotation.x = lerpf(core.rotation.x + bow - 0.42 * stumble, -0.10, maxf(sit, flat)) + reel.y
		core.rotation.z += reel.x
		core.position += Vector3(-reel.x * 0.5, 0, reel.y * 0.5) + rise
		global_basis = Basis(Vector3.UP, yaw) * lie
	for i in 2:
		var g: Dictionary = legs[i]
		var p := fposmod(step_ + i * 0.5, 1.0)
		var reach := minf(lap * duty * 0.5, 0.52)
		var z := 0.0
		var up := 0.0
		var tip := 0.0
		if p < duty:
			z = lerpf(reach, -reach, p / duty)
		else:
			var u := (p - duty) / (1 - duty)
			z = lerpf(-reach, reach, u * u * (3 - 2 * u))
			up = sin(u * PI) * (0.16 + minf(fast * 0.02, 0.22))
			tip = sin(u * TAU) * 0.5
		if p < duty and not g.on and go_ > 0.5 and visible:
			Sfx.at("r34_passo", global_position, -13, randf_range(0.95, 1.1))
			if fast > 6:
				Vfx.puff(global_position, Vector3.UP * 0.8, 0.15, 0.6, 0.6, Vfx.MAT.get(World.me.biome.soil, {dust = Color(0.6, 0.55, 0.5)}).dust)
			Fx.jolt(0.03, global_position)
		g.on = p < duty
		var at := Vector3(g.x * (0.28 + curl * 0.12), SOLE + up * go_, 0.03 + z * go_ + (0.10 if i == 0 else -0.10) * (1 - go_))
		if roof:
			at = Vector3(g.x * 0.60, SOLE, 0.16)
		elif sit + flat > 0.001:
			at = at.lerp(Vector3(g.x * 0.36, SOLE + 0.04, 0.86), sit)
			at = at.lerp(Vector3(g.x * 0.32, 0.30, 0.40 + 0.10 * sin(tm * 7 + g.x)) if flat > 0.6 else Vector3(g.x * 0.30, SOLE, 0.30), flat * (1 - sit)) + rise
		elif mode != "fall":
			var w := global_transform * at
			at.y += clampf(World.me.h(w.x, w.z) - global_position.y, -0.22, 0.25) if absf(World.me.h(global_position.x, global_position.z) - global_position.y) < 0.3 else 0.0
		var a := core.transform * Vector3(g.x * 0.26, 0.02, 0)
		var e := bend(g.h, g.n, a, at, Vector3(g.x * (0.15 + curl * 0.7), 0.1, 1).normalized())
		g.f.transform = Transform3D(Basis(Vector3.UP, g.x * (0.14 + 0.2 * sit)) * Basis(Vector3.RIGHT, tip * go_ - 1.15 * sit + 0.5 * flat), e)
	for q in arms:
		var sw: float = sin(step_ * TAU + (0.0 if q.x > 0 else PI)) * 0.55 * go_
		var x: float = q.x
		var idle := Vector3(0.12 + sw, 0, x * (0.10 + 0.10 * curl))
		var low := Vector3(-0.55, 0, x * 0.35) if mode == "rest" else Vector3(-0.9, 0, x * 0.8)
		var guard := Vector3(-1.25 + jab * 0.25, x * -0.30, 0)
		q.a.rotation = idle.lerp(low, curl).lerp(guard, up_)
		q.b.rotation = Vector3(-0.35 - 0.35 * go_, 0, 0).lerp(Vector3(-0.35 if mode == "rest" else -1.3, 0, 0), curl).lerp(Vector3(-1.35, 0, 0), up_)
		if sit + joy + flat > 0.001:
			q.a.rotation = (q.a.rotation as Vector3).lerp(Vector3(-0.50, 0, x * 0.16), sit).lerp(Vector3(-0.3, 0, x * 1.25), flat).lerp(Vector3(-0.35 + 0.25 * sin(tm * 10 + x), 0, x * 1.45), joy)
			q.b.rotation = (q.b.rotation as Vector3).lerp(Vector3(-0.55, 0, 0), sit).lerp(Vector3(-0.3, 0, 0), flat).lerp(Vector3(-0.6, 0, 0), joy)
		if blow >= 0:
			# O outro braco fica em guarda baixa.
			var on := x == side_
			var w := smoothstep(0, 0.1, blow) * (1 - smoothstep(PUNCH - 0.16, PUNCH, blow))
			var s := (hook + 1) * 0.5
			q.a.rotation = q.a.rotation.lerp(Vector3(lerpf(0.75, -1.62, s), 0, x * lerpf(0.30, -0.10, s)) if on else Vector3(-0.55, 0, x * 0.15), w)
			q.b.rotation = q.b.rotation.lerp(Vector3(lerpf(-1.95, -0.04, s) if on else -1.5, 0, 0), w)
		var side := Transform3D(Basis(Vector3.UP, x * PI / 2) * Basis(Vector3.RIGHT, -0.10 + 0.0), Vector3(x * 0.90, 0.70, 0.0))
		var front := Transform3D(Basis(Vector3.UP, x * 0.22) * Basis.from_scale(Vector3(1.15, 1.45, 1.15)), Vector3(x * 0.42, 0.62 + 0.1 * up_, 0.86 - jab * 0.15))
		side = side.rotated_local(Vector3.RIGHT, sw * -0.12)
		q.s.transform = side.interpolate_with(front, smoothstep(0, 1, up_))
	var gaze := sin(tm * 0.7) * 0.5 * (1 - go_) * (1 - curl)
	head.rotation = head.rotation.lerp(Vector3(-0.1 - fast * 0.01 + (0.55 if mode == "rest" else 0.0), sin(tm * 1.6) * 0.8 if mode == "cage" else gaze, 0), 1 - exp(-6 * d))
	head.rotation += nod_ * (1 - exp(-6 * d)) * 1.6
	morph()
	lamp.light_energy = 0.04 if mode == "rest" else 0.22 + sin(tm * 3) * 0.05

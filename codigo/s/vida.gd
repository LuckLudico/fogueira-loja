class_name Critters
extends Node3D
## Bichinhos do cenario: so vivem a vida deles. Qualquer dano e viram uma nuvenzinha.

const NAMES := {ave = "Passarinho", sapo = "Sapinho", formiga = "Formigas", lesma = "Lesma-lume", caracol = "Caracol", tatu = "Tatuzinho", borboleta = "Borboleta"}
## Quantos vivem em volta da jogadora em cada planeta.
const PLAN := {
	"Mata do Sussurro": {ave = 11, sapo = 8, formiga = 16, lesma = 3, caracol = 4, tatu = 3, borboleta = 7},
	"Ermo Branco": {ave = 10, sapo = 4, formiga = 0, lesma = 4, caracol = 3, tatu = 6, borboleta = 3},
	"Mar de Areia": {ave = 9, sapo = 3, formiga = 24, lesma = 0, caracol = 4, tatu = 8, borboleta = 2},
	"Planalto Rubro": {ave = 10, sapo = 6, formiga = 16, lesma = 4, caracol = 3, tatu = 5, borboleta = 6},
	"Mar das Mil Ilhas": {ave = 18, sapo = 5, formiga = 8, lesma = 4, caracol = 8, tatu = 2, borboleta = 5},
	"Deserto de Sangue": {ave = 9, sapo = 0, formiga = 24, lesma = 3, caracol = 0, tatu = 5, borboleta = 4},
	"Terra": {ave = 12, sapo = 0, formiga = 22, lesma = 2, caracol = 0, tatu = 3, borboleta = 0},
	"Reino do Juramento": {ave = 14, sapo = 2, formiga = 10, lesma = 2, caracol = 3, tatu = 2, borboleta = 12},
}
const COAT := {
	"Mata do Sussurro": {ave = [Vector3(0.35, 0.95, 1.1), Vector3(1.4, 0.75, 0.3)], sapo = [Vector3.ONE, Vector3(1.5, 0.75, 0.6)]},
	"Ermo Branco": {ave = [Vector3(1.4, 1.5, 1.6), Vector3(0.5, 0.75, 1.3)], sapo = [Vector3(0.9, 1.15, 3.2)], lesma = [Vector3(0.9, 1.3, 1.4)], caracol = [Vector3(0.8, 1.1, 1.7)]},
	"Mar de Areia": {ave = [Vector3(1.5, 1.1, 0.6), Vector3(1.35, 0.55, 0.35)], sapo = [Vector3(2.0, 0.95, 0.9)], tatu = [Vector3(2.6, 1.3, 0.6)]},
	"Planalto Rubro": {ave = [Vector3(1.5, 0.3, 0.3), Vector3(0.35, 0.3, 0.4)], sapo = [Vector3(2.3, 0.45, 0.5), Vector3(0.5, 0.5, 0.9)], tatu = [Vector3(2.4, 0.6, 0.45)], borboleta = [Vector3(1.0, 0.5, 0.9)]},
	"Mar das Mil Ilhas": {ave = [Vector3(1.6, 1.6, 1.6), Vector3(1.4, 1.5, 1.6)], sapo = [Vector3(0.7, 1.3, 1.6)], lesma = [Vector3(1.6, 0.7, 1.2)], caracol = [Vector3(1.5, 0.8, 0.6), Vector3(0.6, 1.1, 1.5)], borboleta = [Vector3(0.5, 0.9, 1.5)]},
	"Deserto de Sangue": {ave = [Vector3(0.28, 0.22, 0.26), Vector3(0.6, 0.15, 0.15)], formiga = [Vector3(1.6, 0.4, 0.4)], lesma = [Vector3(1.7, 0.3, 0.35)], tatu = [Vector3(1.5, 0.5, 0.5)], borboleta = [Vector3(1.6, 0.25, 0.2), Vector3(0.3, 0.25, 0.3)]},
	"Reino do Juramento": {ave = [Vector3(0.14, 0.13, 0.15), Vector3(0.9, 0.9, 0.95)], borboleta = [Vector3(1.0, 0.98, 0.95), Vector3(0.9, 0.3, 0.25)], tatu = [Vector3(0.7, 0.7, 0.75)]},
	"Terra": {ave = [Vector3(0.16, 0.15, 0.17), Vector3(0.24, 0.2, 0.2)], formiga = [Vector3(0.6, 0.4, 0.35)], lesma = [Vector3(1.5, 0.6, 0.2)], tatu = [Vector3(0.6, 0.5, 0.5)]},
}
const NEAR := 58.0
static var me: Critters
static var tops := {}
var all: Array[Dictionary] = []
var who: Player
var twin: Critters
var few := 1.0
var tick := 0


func _ready() -> void:
	me = self
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	var plan: Dictionary = PLAN[World.me.biome.name]
	var k: float = Cfg.much([0.3, 0.5, 0.8, 1.0])
	for id: String in plan:
		var lead := {}
		for i in ceili(plan[id] * k * few):
			var e := make(id, self)
			if id == "formiga":
				# Fila de oito: cada uma segue o rastro da lider.
				if i % 8 == 0:
					lead = e
					e.path = []
				else:
					e.lead = lead
					e.rank = i % 8
			all.append(e)
			drop(e, 6)


static func make(id: String, parent: Node) -> Dictionary:
	var n := Node3D.new()
	parent.add_child(n)
	var coat: Array = COAT[World.me.biome.name].get(id, [Vector3.ONE]) if not World.me.stage_only else [Vector3(0.4, 0.95, 1.1) if id == "ave" else Vector3.ONE]
	var tint: Vector3 = coat.pick_random()
	var ms := []
	for part: String in {ave = ["ave_v", "ave_p"], sapo = ["sapo_v", "sapo_p"]}.get(id, [id]):
		var flap: bool = part in ["ave_v", "borboleta"]
		var m := Lib.piece(n, "world/vida", part, Lib.toon(1.8, 0.3, 0.3 if part == "ave_v" else (0.11 if flap else 0.0), 0.52 if part == "ave_v" else (0.17 if flap else 1.0)))
		m.set_instance_shader_parameter("tint", tint)
		m.visibility_range_end = 75
		m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if id not in ["formiga", "borboleta"] else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		ms.append(m)
	var s: float = randf_range(0.85, 1.2) * {ave = 1.05, sapo = 1.0, formiga = 1.0, lesma = 0.95, caracol = 1.0, tatu = 1.0, borboleta = 1.0}[id]
	return {id = id, n = n, ms = ms, s = s, p = Vector3.ZERO, v = Vector3.ZERO, yaw = randf() * TAU, st = "idle", t = randf() * 2, wing = randf() * TAU, goal = Vector3.ZERO, out = false, tree = -1, tint = tint, wait = 0.0, up = Vector3.UP}


func drop(e: Dictionary, close := 26.0) -> void:
	## Aparece num lugar livre, de preferencia fora da vista.
	var w := World.me
	for i in 8:
		var a := randf() * TAU
		var r := randf_range(close, NEAR * 0.85)
		var x := who.global_position.x + cos(a) * r
		var z := who.global_position.z + sin(a) * r
		if Vector2(x, z).length() > World.PLAY or w.rock_at(x, z) or w.up(x, z).y < 0.8 or w.level(w.on(x, z)) > -INF and e.id != "ave":
			continue
		if e.id not in ["ave", "borboleta"] and not w.open_at(x, z, 0.2) and not w.roofed(w.on(x, z) + Vector3.UP):
			continue
		e.p = w.on(x, z)
		e.out = false
		e.n.visible = true
		e.t = randf() * 2
		e.st = "idle"
		if "path" in e:
			e.path = []
		if e.id == "ave":
			e.tree = -1
			if randf() < 0.55 and perch(e):
				e.p = e.goal
				e.st = "sit"
				e.t = randf_range(3, 12)
			else:
				e.p.y += randf_range(9, 18)
				e.st = "fly"
				plan_flight(e)
		elif e.id == "borboleta":
			e.p.y += 1.2
			e.goal = e.p
		return
	e.out = true
	e.wait = 3.0
	e.n.visible = false


func perch(e: Dictionary) -> bool:
	## Escolhe a ponta de um galho de verdade numa arvore proxima.
	var w := World.me
	var c := Vector2i(floori(e.p.x / 16) + randi_range(-1, 1), floori(e.p.z / 16) + randi_range(-1, 1))
	var l: Array = w.wood_at.get(c, [])
	if l.is_empty():
		return false
	var i: int = l.pick_random()
	var t := w.woods[i]
	if t.hp <= 0:
		return false
	e.tree = i
	e.goal = t.t * (branch(t.id) as Array).pick_random()
	return true


static func branch(id: String) -> Array:
	if id not in tops:
		var d := Lib.parts("world/natureza" if id == "cacto" else "world/" + id)
		var m: Mesh = d.cacto if id == "cacto" else d.get("leaf", d.wood)
		var v: PackedVector3Array = m.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]
		var top := {}
		for q in v:
			# O ponto mais alto em cada coluna de 1 m da copa.
			var c := Vector2i(floori(q.x), floori(q.z))
			if c not in top or top[c].y < q.y:
				top[c] = q
		var l := top.values()
		l.sort_custom(func(a, b): return a.y > b.y)
		tops[id] = l.slice(0, maxi(l.size() / 3, 1))
	return tops[id]


func plan_flight(e: Dictionary) -> void:
	e.tree = -1
	var a := randf() * TAU
	var o := who.global_position + Vector3(cos(a), 0, sin(a)) * randf_range(8, 40)
	e.goal = World.me.on(o.x, o.z) + Vector3.UP * randf_range(9, 20)
	e.t = randf_range(4, 9)


func scare(p: Vector3, r: float) -> void:
	for e in all:
		if e.id == "ave" and e.st == "sit" and (e.p as Vector3).distance_to(p) < r:
			e.st = "fly"
			plan_flight(e)
			e.v = Vector3(randf_range(-2, 2), 5, randf_range(-2, 2))


func harm(p: Vector3, r: float) -> void:
	## Explosao, fogo ou golpe.
	if is_instance_valid(twin):
		twin.harm(p, r)
	for e in all:
		if not e.out and (e.p as Vector3).distance_to(p) < r + 0.3:
			pop(e)
	scare(p, r + 14)


func harm_line(a: Vector3, b: Vector3) -> void:
	if is_instance_valid(twin):
		twin.harm_line(a, b)
	for e in all:
		if not e.out:
			var q: Vector3 = e.p + Vector3.UP * 0.12
			if Geometry3D.get_closest_point_to_segment(q, a, b).distance_to(q) < 0.42:
				pop(e)
	scare(b, 9)


func pop(e: Dictionary) -> void:
	e.out = true
	e.wait = randf_range(18, 40)
	e.n.visible = false
	var p: Vector3 = e.p + Vector3.UP * 0.12
	var t: Vector3 = e.tint
	var c := Color(0.55 * t.x, 0.6 * t.y, 0.55 * t.z).clamp()
	Fx.flash(p, Color(1, 0.85, 0.6), 0.42, 0.14)
	Fx.ring(p, c.lightened(0.4), 0.7, 0.25)
	Fx.sparks(p, c.lightened(0.3), 7, 4, 0.05, 0.4)
	for i in 5:
		Vfx.puff(p, Vfx.around(Vector3.UP, 1.0) * randf_range(0.8, 2.0), 0.07, randf_range(0.18, 0.34), randf_range(0.35, 0.6), Color(0.95, 0.94, 0.9))
	if e.id == "ave":
		Vfx.leaves(p, 0.2, 5, c, 1.0)
	Sfx.at("plop", p, -8, randf_range(1.3, 1.8))


func _process(d: float) -> void:
	if not is_instance_valid(who) or not World.me.ready_:
		return
	tick += 1
	d = minf(d, 0.05)
	var at := who.global_position
	for i in all.size():
		var e := all[i]
		if e.out:
			e.wait -= d
			if e.wait <= 0:
				drop(e)
			continue
		if (i + tick) % 40 == 0 and Vector2(e.p.x - at.x, e.p.z - at.z).length() > NEAR + 12:
			drop(e)
			continue
		e.t -= d
		match e.id:
			"ave": bird(e, d, at)
			"sapo": frog(e, d, at)
			"borboleta": moth(e, d)
			"formiga": ant(e, d)
			_: crawl(e, d)


func set_pose(e: Dictionary, b: Basis, p: Vector3) -> void:
	e.n.transform = Transform3D(b * Basis.from_scale(Vector3.ONE * e.s), p)


func bird(e: Dictionary, d: float, at: Vector3) -> void:
	var sit: bool = e.st == "sit"
	e.ms[0].visible = not sit
	e.ms[1].visible = sit
	if sit:
		if e.tree >= 0 and World.me.woods[e.tree].hp <= 0 or e.t <= 0 or (e.p as Vector3).distance_to(at) < 6:
			e.st = "fly"
			plan_flight(e)
			e.v = Vector3(randf_range(-2, 2), 4.5, randf_range(-2, 2))
			return
		# Bica, vira a cabeca e da pulinhos.
		e.wait -= d
		if e.wait <= 0:
			e.wait = randf_range(0.6, 2.6)
			e.yaw += randf_range(-1.2, 1.2)
			e.wing = 1.0
			if randf() < 0.12 and (e.p as Vector3).distance_to(at) < 30:
				Sfx.at("chirp", e.p, -16, randf_range(0.9, 1.35))
		e.wing = maxf(e.wing - d * 4, 0)
		var peck := maxf(sin(e.t * 1.3 + e.s * 20) - 0.75, 0) * 2.6 * absf(sin(e.t * 11)) if e.tree < 0 else 0.0
		set_pose(e, Basis(Vector3.UP, e.yaw) * Basis(Vector3.RIGHT, peck), e.p + Vector3.UP * sin(e.wing * PI) * 0.07)
		return
	var to: Vector3 = e.goal - e.p
	if e.st == "fly":
		if to.length() < 5 or e.t <= 0:
			var ground := randf() < 0.3
			if randf() < 0.6 and (perch(e) or ground):
				if e.tree < 0:
					var q := World.me.on(e.p.x + randf_range(-9, 9), e.p.z + randf_range(-9, 9))
					if not World.me.open_at(q.x, q.z, 0.3) or World.me.level(q) > -INF:
						plan_flight(e)
						return
					e.goal = q
				e.st = "land"
				e.t = 9.0
			else:
				plan_flight(e)
	else:
		if to.length() < 0.25:
			e.st = "sit"
			e.p = e.goal
			e.t = randf_range(5, 18)
			return
		if e.t <= 0:
			e.st = "fly"
			plan_flight(e)
			return
	var speed := 8.5
	if e.st == "land":
		speed = clampf(to.length() * 1.5, 1.2, 8.5)
	e.v = (e.v as Vector3).lerp(to.normalized() * speed, 1 - exp(-(2.0 if e.st == "fly" else 5.0) * d))
	e.p += e.v * d
	var low := World.me.h(e.p.x, e.p.z) + (2.5 if e.st == "fly" else 0.0)
	if e.p.y < low:
		e.p.y = lerpf(e.p.y, low, 1 - exp(-6 * d))
	var f: Vector3 = e.v
	var goal := atan2(f.x, f.z)
	var turn := wrapf(goal - e.yaw, -PI, PI)
	e.yaw += turn * (1 - exp(-7 * d))
	# Bate as asas ao subir e frear, plana ao descer.
	var glide := clampf((-f.y - 0.6) * 0.6, 0, 0.8) if e.st == "fly" else 0.0
	e.wing += d * lerpf(19, 3, glide)
	e.ms[0].set_instance_shader_parameter("phase", e.wing)
	set_pose(e, Basis(Vector3.UP, e.yaw) * Basis(Vector3.RIGHT, clampf(-f.y * 0.07, -0.6, 0.6)) * Basis(Vector3.BACK, clampf(-turn * 0.9, -0.7, 0.7)), e.p)


func ok(x: float, z: float) -> bool:
	var w := World.me
	return Vector2(x, z).length() < World.PLAY and not w.rock_at(x, z) and w.level(w.on(x, z)) == -INF and w.up(x, z).y > 0.72 and (w.open_at(x, z, 0.1) or w.roofed(w.on(x, z) + Vector3.UP))


func lie(e: Dictionary, d: float) -> Basis:
	e.up = (e.up as Vector3).lerp(World.me.up(e.p.x, e.p.z), 1 - exp(-8 * d)).normalized()
	return Basis(Quaternion(Vector3.UP, e.up)) * Basis(Vector3.UP, e.yaw)


func frog(e: Dictionary, d: float, at: Vector3) -> void:
	if e.st == "idle":
		e.ms[0].visible = false
		e.ms[1].visible = true
		var away: Vector3 = e.p - at
		away.y = 0
		var fear := away.length() < 4
		if e.t <= 0 or fear and e.t < 1.4:
			# Escolhe o proximo pulo; foge de quem chega perto.
			for i in 4:
				var a: float = e.yaw + randf_range(-1.1, 1.1) if not fear else atan2(away.x, away.z) + randf_range(-0.7, 0.7)
				var l := randf_range(0.8, 1.7) * (1.4 if fear else 1.0)
				var q := World.me.on(e.p.x + sin(a) * l, e.p.z + cos(a) * l)
				if ok(q.x, q.z):
					e.yaw = a
					e.goal = q
					e.v = e.p
					e.st = "hop"
					e.t = 0.0
					if randf() < 0.1:
						Sfx.at("croak", e.p, -14, randf_range(0.9, 1.3))
					return
			e.yaw += PI * randf_range(0.6, 1.4)
			e.t = 0.5
		var crouch := smoothstep(0.25, 0.0, e.t) * 0.25
		var br := sin(e.wing + e.t * 7) * 0.025
		e.n.transform = Transform3D(lie(e, d) * Basis.from_scale(Vector3(1 + br + crouch * 0.4, 1 + br - crouch, 1) * e.s), e.p)
		return
	e.t += d * 2.3
	var k: float = minf(e.t, 1)
	e.ms[0].visible = k > 0.08 and k < 0.82
	e.ms[1].visible = not e.ms[0].visible
	var a: Vector3 = e.v
	var b: Vector3 = e.goal
	e.p = a.lerp(b, k) + Vector3.UP * sin(k * PI) * (0.35 + a.distance_to(b) * 0.28)
	set_pose(e, Basis(Vector3.UP, e.yaw) * Basis(Vector3.RIGHT, lerpf(-0.6, 0.55, k)), e.p)
	if k >= 1:
		e.p = b
		e.up = World.me.up(b.x, b.z)
		e.st = "idle"
		e.t = randf_range(0.35, 0.8) if randf() < 0.55 else randf_range(1.5, 5)
		if World.me.biome.soil in ["neve", "areia", "sangue"]:
			Vfx.puff(b + Vector3.UP * 0.05, Vector3.UP * 0.4, 0.04, 0.16, 0.4, Vfx.MAT[World.me.biome.soil].dust)


func moth(e: Dictionary, d: float) -> void:
	if e.t <= 0:
		e.t = randf_range(0.8, 2.2)
		var q: Vector3 = e.p + Vector3(randf_range(-4, 4), 0, randf_range(-4, 4))
		e.goal = World.me.on(q.x, q.z) + Vector3.UP * randf_range(0.5, 2.4)
	e.v = (e.v as Vector3).lerp(((e.goal - e.p) as Vector3).limit_length(1) * 1.7 + Vector3(0, sin(e.wing * 0.5) * 0.9, 0), 1 - exp(-2.5 * d))
	e.p += e.v * d
	e.p.y = maxf(e.p.y, World.me.h(e.p.x, e.p.z) + 0.3)
	e.yaw = lerp_angle(e.yaw, atan2(e.v.x, e.v.z), 1 - exp(-4 * d))
	e.wing += d * 24
	e.ms[0].set_instance_shader_parameter("phase", e.wing)
	set_pose(e, Basis(Vector3.UP, e.yaw) * Basis(Vector3.RIGHT, -0.35), e.p)


func ant(e: Dictionary, d: float) -> void:
	if "lead" in e:
		# Refaz o caminho da lider alguns passos atras.
		var l: Array = e.lead.get("path", [])
		var i: int = l.size() - 1 - e.rank * 5
		if i < 0 or e.lead.out and l.is_empty():
			e.n.visible = false
			e.p = e.lead.p
			return
		var q: Vector3 = l[i]
		e.n.visible = true
		var v: Vector3 = q - e.p
		if v.length() > 3:
			e.p = q
		if v.length() > 0.02:
			e.yaw = lerp_angle(e.yaw, atan2(v.x, v.z), 1 - exp(-10 * d))
		e.p = (e.p as Vector3).move_toward(q, d * 0.85)
		e.p.y = World.me.h(e.p.x, e.p.z)
	else:
		wander(e, d, 0.6, 1.4)
		if e.path.is_empty() or (e.path[-1] as Vector3).distance_to(e.p) > 0.06:
			e.path.append(e.p)
			if e.path.size() > 60:
				e.path.pop_front()
	e.wing += d * 26
	set_pose(e, lie(e, d) * Basis(Vector3.UP, sin(e.wing) * 0.09) * Basis(Vector3.BACK, cos(e.wing) * 0.06), e.p + Vector3.UP * absf(sin(e.wing)) * 0.008)


func wander(e: Dictionary, d: float, speed: float, bend: float) -> void:
	if e.t <= 0:
		e.t = randf_range(1.0, 3.0)
		e.wait = randf_range(-bend, bend) * 0.5
	e.yaw += e.wait * d
	var q := World.me.on(e.p.x + sin(e.yaw) * speed * d, e.p.z + cos(e.yaw) * speed * d)
	if (tick + int(e.s * 100)) % 6 == 0 and not ok(e.p.x + sin(e.yaw) * 0.4, e.p.z + cos(e.yaw) * 0.4):
		e.yaw += 1.4 if e.wait >= 0 else -1.4
		return
	e.p = q


func crawl(e: Dictionary, d: float) -> void:
	var slow: bool = e.id != "tatu"
	var go_: float = 1.0 if slow else float(sin(e.wing * 0.12) > -0.2)
	wander(e, d, (0.1 if slow else 0.75) * go_, 0.6 if slow else 2.2)
	e.wing += d * (3.0 if slow else 18.0)
	var w := sin(e.wing)
	if slow:
		# Contrai e estica o corpo.
		e.n.transform = Transform3D(lie(e, d) * Basis.from_scale(Vector3(1 - w * 0.05, 1 - w * 0.06, 1 + w * 0.12) * e.s), e.p)
	else:
		set_pose(e, lie(e, d) * Basis(Vector3.BACK, w * 0.07 * go_), e.p + Vector3.UP * absf(w) * 0.012 * go_)

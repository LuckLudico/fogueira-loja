class_name Boss
extends Foe
## Os quatro bosses. Com metade da vida, partes do corpo caem e a segunda fase comeca.

var home := Vector3.ZERO
var title := ""
var sub := ""
var step_n := 0
var pick := -1
var beam_dir := Vector3.FORWARD
var core: Node3D
var tail: Array[Node3D] = []
var hum := AudioStreamPlayer3D.new()
var foot_aim := Vector3.ZERO
var waves: Array[Dictionary] = []
var dive_to := Vector3.ZERO
var bomb_t := 0.0
var air_v := Vector3.ZERO
signal call_help(n: int)
signal enraged
const INFO := {
	colosso = {hp = 2300.0, dmg = 22.0, glow = Color(1, 0.6, 0.2), gold = 160.0, xp = 260.0, t = "Colosso Oco", s = "O que restou de um deus de pedra", r = "coroa"},
	soberana = {hp = 2500.0, dmg = 18.0, glow = Color(0.55, 0.95, 0.14), gold = 180.0, xp = 280.0, t = "Seiva Carniceira", s = "A flor que aprendeu a mastigar", r = "veu"},
	yeti = {hp = 2500.0, dmg = 22.0, glow = Color(0.45, 0.85, 1), gold = 170.0, xp = 270.0, t = "Urgan, o Avô do Gelo", s = "A avalanche que aprendeu a odiar", r = "presa"},
	tubarao = {hp = 2700.0, dmg = 22.0, glow = Color(0.35, 0.9, 1), gold = 180.0, xp = 290.0, t = "Rei Tubarão", s = "Dono de toda água até o joelho", r = "dente"},
	urso = {hp = 2600.0, dmg = 18.0, glow = Color(1, 0.45, 0.1), gold = 180.0, xp = 290.0, t = "Brasnar, o Urso Pira", s = "Queimou até sobrar só a raiva", r = "brasa"},
	verme = {hp = 2500.0, dmg = 20.0, glow = Color(1, 0.45, 0.1), gold = 170.0, xp = 270.0, t = "Fornalha", s = "A devoradora sob as dunas", r = "escama"},
	rei = {hp = 5200.0, dmg = 32.0, glow = Color(1, 0.10, 0.07), gold = 400.0, xp = 900.0, t = "Rei de Sangue", s = "O dono da coroa que nunca caiu", r = "ovo"},
	apex = {hp = 3300.0, dmg = 23.0, glow = Color(0.95, 0.10, 0.08), gold = 230.0, xp = 380.0, t = "Mutante Apex", s = "Trinta mil anos aprendendo a não morrer", r = "mutagenico_x"},
	draco = {hp = 3100.0, dmg = 23.0, glow = Color(1, 0.12, 0.08), gold = 210.0, xp = 340.0, t = "Dragão de Sangue", s = "O que a Luz de Sangue fez com o último guardião", r = "ovo"},
	carrasco = {hp = 3900.0, dmg = 25.0, glow = Color(1, 0.35, 0.18), gold = 220.0, xp = 420.0, t = "Carrasco de Alvorada", s = "Ele carrega quem ninguém quis julgar", r = "guizo"},
	alvorn = {hp = 5600.0, dmg = 27.0, glow = Color(0.9, 0.95, 1), gold = 420.0, xp = 950.0, t = "Alvorn, o Último Juramento", s = "O guardião da Jura", r = "ovo"},
}

static func stock() -> Array:
	## Chefes que podem aparecer sorteados em qualquer mundo.
	return INFO.keys().filter(func(q): return q not in ["rei", "apex", "carrasco", "alvorn"])


static func born(id: String) -> Boss:
	if id == "rei":
		return load("res://s/rei.gd").new()
	if id == "soberana":
		return load("res://s/seiva.gd").new()
	if id == "apex":
		return load("res://s/apex.gd").new()
	if id in ["carrasco", "alvorn"]:
		return load("res://s/%s.gd" % id).new()
	if id == "draco":
		return load("res://s/draco.gd").new()
	return load("res://s/feras.gd").new() if id in ["tubarao", "urso"] else Boss.new()


func brute() -> bool:
	## Gigantes de duas pernas e dois bracos.
	return kind == "yeti"


func mist() -> Color:
	return Color(0.78, 0.92, 1)


func menu(gap: float) -> Array:
	var o := ["slam", "throw", "leap"]
	if gap < 8:
		o = ["slam", "swipe", "swipe"]
	if raged:
		o += ["spikes", "breath", "rush"] if gap > 7 else ["frenzy", "spikes", "breath"]
	return o


var raged := false
var clock_all := 0.0
var moves: Array = []
var loose: Array[MeshInstance3D] = []   # partes que caem na segunda fase
var parts := {}
var reps := 0
var shapes: Array[CollisionShape3D] = []


func rise(id: String, boost: float, p: Player, where: Vector3, rich: float) -> void:
	## Em dupla so a vida dobra; o dano segue a dificuldade.
	var hard: float = boost / (p.game.crowd() if p.game else 1.0)
	kind = id
	target = p
	boss = true
	home = where
	k = INFO[id]
	title = k.t
	sub = k.s
	var rule: Dictionary = p.game.rules() if p and p.game else {}
	full = k.hp * 1.5 * boost * rule.get("boss", rule.get("tough", 1.0))
	hp = full
	dmg = k.dmg * 1.5 * (1 + (hard - 1) * 0.4) * rule.get("hit", 1.0)
	gold = k.gold * rich
	size = 3


func mid() -> Vector3:
	if brute():
		return rig.body.global_transform * Vector3(0, 2.4, 0.4)
	match kind:
		"verme": return head_p
	return core.global_position if core else global_position


func closest(p: Vector3) -> Vector3:
	var best := mid()
	if kind == "verme":
		for t in tail:
			if t.global_position.distance_to(p) < best.distance_to(p) and not buried(t.global_position):
				best = t.global_position
	elif brute():
		best = global_position + Vector3.UP * clampf(p.y - global_position.y, 1.0, 7.5)
	return best


func weak(at: Vector3) -> bool:
	if brute():
		return raged and at.distance_to(rig.head.global_position) < 1.7 * rig.scale.x
	if kind == "verme":
		return raged and at.distance_to(head_p) < 2.4
	return core != null and at.distance_to(core.global_position) < 1.5


func head_at() -> Vector3:
	if brute():
		return rig.head.global_position
	match kind:
		"verme": return head_p
	return mid()


func head_r() -> float:
	return {yeti = 1.5, verme = 2.2, colosso = 1.4}.get(kind, 1.5)


func build() -> void:
	collision_mask = 0
	add_child(hum)
	hum.stream = Sfx.bank["beam"][0]
	hum.bus = "Efeitos"
	hum.unit_size = 25
	rig = Rig.new()
	add_child(rig)
	if brute():
		build_yeti()
	elif kind == "verme":
		build_worm()
	elif kind == "colosso":
		var hips := []
		var feet := []
		for i in 4:
			var a: float = PI / 4 + [0, 1, 3, 2][i] * PI / 2
			hips.append(Vector3(cos(a) * 2.3, 0, sin(a) * 2.3))
			feet.append(Vector3(cos(a) * 6.2, 0, sin(a) * 6.2))
		rig.make("colosso", 8.2, hips, feet, 5.6, 7.4)
		rig.stride = 3.0
		rig.lift = 2.6
		rig.beat = 0.5
		core = Node3D.new()
		core.position.y = -1.7
		rig.body.add_child(core)
		rig.meshes.append(Lib.piece(core, "alien/colosso", "core", Lib.toon(4.5, 0.4)))
		for i in 6:
			var a := Node3D.new()
			a.rotation.y = i * TAU / 6
			rig.body.add_child(a)
			loose.append(rig.add(a, "plate"))
		for q in [[2.9, 8.2], [1.15, 6.5]]:
			var cs := CollisionShape3D.new()
			cs.shape = SphereShape3D.new()
			cs.shape.radius = q[0]
			cs.position.y = q[1]
			add_child(cs)
		rig.plant()
		rig.stepped.connect(func(p: Vector3):
			heavy_step(p))
		rig.foot_w = 0.7
	Sfx.at({yeti = "yeti", urso = "urso", verme = "worm", draco = "rugido", colosso = "colosso", tubarao = "tubarao", soberana = "screech"}.get(kind, "roar"), target.global_position + (global_position - target.global_position).limit_length(20), 8)
	Fx.jolt(0.8)
	rest = 2.0


func _physics_process(d: float) -> void:
	if dead:
		return
	clock += d
	clock_all += d
	rest -= d
	hunt(d)
	smolder(d)
	if dead:
		return
	if bleed > 0:
		bleed_t -= d
		if bleed_t <= 0:
			bleed_t = 0.35
			var b := minf(bleed, maxf(bleed * 0.25, 4 * maxf(target.power, 1)))
			bleed -= b
			hurt(b, mid(), 0)
			if dead:
				return
	pull = Vector3.ZERO
	push = Vector3.ZERO
	if (kind == "colosso" or brute()) and fmod(clock_all, 0.25) < d and velocity.length() > 1:
		World.me.wreck(global_position, 2.6, 260)
	shock(d)
	if hp < full * 0.5 and not raged:
		rage()
	if state == "rage":
		rage_step(d)
		return
	call({colosso = "giant", soberana = "queen", verme = "worm"}.get(kind, "yeti"), d)


func angry() -> bool:
	return raged


func pick_move(opts: Array) -> void:
	step_n += 1
	if demo:
		opts = [demo]
	if opts.size() > 1 and pick >= 0:
		opts.erase(moves[pick] if pick < moves.size() else "")
	var c: String = opts.pick_random()
	if c not in moves:
		moves.append(c)
	pick = moves.find(c)
	step_i = 0
	reps = 0
	go(c)
	if raged and step_n % 4 == 0:
		call_help.emit(3)


func rage() -> void:
	## Segunda fase: ruge, treme e perde pedacos do corpo.
	raged = true
	hum.stop()
	step_i = 0
	waves.clear()
	rig.raise_leg = -1
	go("rage")
	enraged.emit()
	Fx.hitstop(160)
	Fx.jolt(1.0)
	Sfx.at({yeti = "yeti", urso = "urso", verme = "worm", draco = "rugido", colosso = "colosso", tubarao = "tubarao", soberana = "screech"}.get(kind, "roar"), mid(), 12, 0.85)
	Sfx.at("crack", mid(), 6)


func rage_step(d: float) -> void:
	velocity = Vector3.ZERO
	var tight := 2.6
	if fmod(clock, 0.22) < d:
		Fx.jolt(0.5, mid())
		Fx.ring(mid(), k.glow, 9, 0.4)
	if kind == "verme":
		if hole == Vector3.INF:
			hole = World.me.on(head_p.x, head_p.z)
			if head_p.y > hole.y:
				head_dir = head_dir.slerp(Vector3.UP, 0.5).normalized()
		head_goal = hole + Vector3.UP * 9
		slither(d, head_goal, 14, 3.0)
		head_dir = head_dir.slerp((Vector3.UP + Vector3(sin(clock * 9), 0, cos(clock * 7)) * 0.4).normalized(), 1 - exp(-6 * d))
	elif brute():
		pose_arms(Vector3(4.9, 3.6, 1.8), Vector3(4.9, 3.6, 1.8), 9)
		rig.rear = lerpf(rig.rear, 0.7, 1 - exp(-6 * d))
	if clock > 0.7 and loose.size() and fmod(clock, 0.12) < d:
		shed(loose.pop_front())
	if clock > tight and loose.is_empty():
		if kind == "verme":
			for m in rig.meshes:
				m.set_instance_shader_parameter("heat", 1.0)
		rest = 0.3
		go("chase" if kind != "verme" else "sink")


func shed(m: MeshInstance3D) -> void:
	if not is_instance_valid(m):
		return
	rig.meshes.erase(m)
	var c := m.global_transform * m.mesh.get_aabb().get_center()
	var out := c - (mid() if not brute() else rig.head.global_position - rig.global_basis.z * 0.6)
	out = out.normalized() if out.length() > 0.1 else Vector3.UP
	Vfx.burst({yeti = "gelo", verme = "pedra", colosso = "pedra", soberana = "pedra"}.get(kind, "pedra"), c, 1.2, 12, 6)
	Fx.boom(c, k.glow, 2.5)
	Sfx.at("crack", c, 0, randf_range(0.9, 1.3))
	Shard.tear(m, out * randf_range(6, 10) + Vector3.UP * randf_range(5, 9), get_parent())
	if kind == "yeti" and m == parts.face:
		parts.skull.set_instance_shader_parameter("tint", Vector3(1.15, 1.1, 1.0))
		for e in [parts.eyes]:
			e.set_instance_shader_parameter("tint", Vector3(1.4, 1.2, 1.2))
			e.scale = Vector3.ONE * 1.15


func heavy_step(p: Vector3) -> void:
	if hot():
		World.me.thaw(p, 2.2)
	Fx.jolt(0.35, p)
	Sfx.at("stomp", p, -5)
	Vfx.burst(World.me.biome.soil, p, 1.5, 8, 9)
	World.me.wreck(p, 1.6, 60)


func quake(p: Vector3, near := 5.0, big := 1.0) -> void:
	## Pancada no chao com onda de choque.
	p = World.me.on(p.x, p.z)
	waves.append({p = p, r = 1.0, t = 0.0, got = []})
	Vfx.burst(World.me.biome.soil, p, 4.0 * big, 30, 18)
	Fx.boom(p, k.glow, 4.5 * big)
	World.me.wreck(p, 6 * big, 300)
	barge(p, near + 1.0, 0.8)
	Fx.jolt(0.95, p)
	Sfx.at("stomp", p, 5)
	Sfx.at("crack", p, 1)
	for t: Player in prey():
		if t.global_position.distance_to(p) < near:
			t.hit(dmg * 1.3, p, 14, Player.hot(k.glow))


func shock(d: float) -> void:
	# Ondas no chao: pule para escapar.
	for i in range(waves.size() - 1, -1, -1):
		var w := waves[i]
		w.r += 21 * d
		w.t -= d
		if w.t <= 0:
			w.t = 0.045
			for j in 5:
				var a := randf() * TAU
				var x: float = w.p.x + cos(a) * w.r
				var z: float = w.p.z + sin(a) * w.r
				if kind == "verme":
					Vfx.puff(World.me.on(x, z) + Vector3.UP * 0.4, Vector3.UP * 3, 0.35, 1.0, 0.45, Color.WHITE, true)
				else:
					Vfx.puff(World.me.on(x, z) + Vector3.UP * 0.2, Vector3.UP * 4, 0.3, 1.1, 0.5, Vfx.MAT[World.me.biome.soil].dust)
					Fx.beam(World.me.on(x, z), World.me.on(x, z) + Vector3.UP * 1.3, k.glow, 0.25, 0.22)
		for t: Player in prey():
			var g := Vector2(t.global_position.x - w.p.x, t.global_position.z - w.p.z).length()
			var high := t.global_position.y - World.me.h(t.global_position.x, t.global_position.z)
			if t not in w.got and absf(g - w.r) < 1.0 and high < 1.0:
				w.got.append(t)
				t.hit(dmg, w.p, 9, Player.hot(k.glow))
		if w.r > 38:
			waves.remove_at(i)


func giant(d: float) -> void:
	var to := target.global_position - global_position
	to.y = 0
	var gap := to.length()
	var dir := to.normalized()
	var move := Vector3.ZERO
	match state:
		"spawn":
			if clock > 2:
				go("chase")
		"chase":
			var goal := target.global_position if target.global_position.distance_to(home) < 34 else home
			var g := goal - global_position
			g.y = 0
			if g.length() > 7:
				move = g.normalized() * (6.2 if angry() else 4.6)
			face(dir, d, 1.6)
			if rest <= 0 and target.alive:
				pick_move((["stomp", "beam", "rain"] if gap < 24 else ["beam", "rain"]) + (["leap", "spin", "leap"] if raged else []))
				Sfx.at("charge" if state in ["beam", "spin"] else "growl", mid(), 3, 1.0 if state in ["beam", "spin"] else 0.45)
				foot_aim = target.global_position
		"stomp":
			if clock < 1.0:
				if rig.raise_leg < 0:
					var best := 0
					for i in 4:
						if rig.legs[i].foot.distance_to(target.global_position) < rig.legs[best].foot.distance_to(target.global_position):
							best = i
					rig.raise_leg = best
				rig.raise_h = 7.0
				foot_aim = rig.legs[rig.raise_leg].foot
			elif not struck:
				struck = true
				var g := rig.legs[rig.raise_leg]
				var hitp := World.me.on(foot_aim.x, foot_aim.z)
				rig.raise_leg = -1
				g.from = g.foot
				g.to = hitp
				g.foot = hitp
				quake(hitp)
			elif angry() and clock > 1.45 and waves.size() < 2 and step_n > 0:
				step_n = -absi(step_n)
				waves.append({p = foot_aim, r = 1.0, t = 0.0, got = []})
				Fx.jolt(0.5)
				Sfx.at("stomp", foot_aim, 2)
			if clock > 2.1:
				step_n = absi(step_n)
				wait(0.9, 1.8)
		"beam":
			var c := core.global_position
			var want := (target.global_position + Vector3.UP - c).normalized()
			if clock < 1.4:
				beam_dir = want
				Fx.beam(c, c + want * 60, k.glow, 0.05, 0.05)
			elif clock < 4.4:
				if not hum.playing:
					hum.play()
				beam_dir = beam_dir.slerp(want, 1 - exp(-(1.5 if angry() else 1.15) * d)).normalized()
				var h := get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(c, c + beam_dir * 90, 1))
				var end: Vector3 = h.position if h else c + beam_dir * 90
				Fx.beam(c, end, k.glow, 0.6, 0.09)
				Fx.beam(c, end, Color(1, 1, 0.9), 0.22, 0.06)
				bomb_t -= d
				if bomb_t <= 0:
					bomb_t = 0.09
					Fx.sparks(end, k.glow, 8, 8, 0.15, 0.4)
					Fx.flash(end, k.glow, 1.4, 0.15)
					var bp := target.global_position + Vector3.UP
					if Geometry3D.get_closest_point_to_segment(bp, c, end).distance_to(bp) < 1.15 or end.distance_to(bp) < 1.7:
						target.hit(dmg * 0.42, c, 2, Player.hot(k.glow))
			else:
				hum.stop()
				wait(1.0, 1.9)
		"leap":
			# Segunda fase: salta e esmaga.
			if clock < 0.8:
				rig.crouch = lerpf(rig.crouch, 0.8, 1 - exp(-8 * d))
				if not struck and clock > 0.35:
					struck = true
					foot_aim = target.global_position + target.velocity * 0.5
					Fx.zone(World.me.on(foot_aim.x, foot_aim.z), 7.5, 1.55, k.glow)
			elif clock < 1.9:
				var x := (clock - 0.8) / 1.1
				rig.crouch = -0.15
				if step_i == 0:
					step_i = 1
					dive_to = global_position
					Vfx.burst(World.me.biome.soil, World.me.on(global_position.x, global_position.z), 4, 22, 16)
					Sfx.at("boom", global_position, 2)
				var g := World.me.on(foot_aim.x, foot_aim.z)
				global_position = dive_to.lerp(g, x) + Vector3.UP * sin(x * PI) * 13
				for l in rig.legs:
					l.foot = (l.foot as Vector3).lerp(rig.global_transform * ((l.rest as Vector3) * 0.75 + Vector3.UP * 1.5), 1 - exp(-12 * d))
					l.to = l.foot
				velocity = Vector3.ZERO
				return
			else:
				if step_i == 1:
					step_i = 2
					global_position = World.me.on(foot_aim.x, foot_aim.z)
					rig.plant()
					rig.bob_v = -9
					quake(global_position, 7.5, 1.5)
				rig.crouch = lerpf(rig.crouch, 0.0, 1 - exp(-5 * d))
				if clock > 2.3 and step_i == 2:
					step_i = 3
					waves.append({p = global_position, r = 1.0, t = 0.0, got = []})
				if clock > 3.0:
					rig.crouch = 0
					step_i = 0
					wait(0.7, 1.4)
		"spin":
			# Tres feixes girando em volta do corpo.
			var c := core.global_position
			var ready := clock > 1.2
			if ready and not hum.playing:
				hum.play()
			for i in 3:
				var a := clock * (0.55 + clock * 0.06) + i * TAU / 3
				var p := World.me.on(c.x + cos(a) * 26, c.z + sin(a) * 26) + Vector3.UP * 0.6
				var q := World.me.on(c.x + cos(a) * 5, c.z + sin(a) * 5) + Vector3.UP * 0.6
				Fx.beam(c, q, k.glow, 0.45 if ready else 0.05, 0.07)
				Fx.beam(q, p, k.glow, 0.55 if ready else 0.05, 0.07)
				if ready and randf() < 0.3:
					var m := q.lerp(p, randf())
					Vfx.impact(World.me.biome.soil, World.me.on(m.x, m.z), Vector3.UP, 0.8)
				var bp := target.global_position + Vector3.UP * 0.4
				if ready and bomb_t <= 0 and Geometry3D.get_closest_point_to_segment(bp, q, p).distance_to(bp) < 1.1:
					bomb_t = 0.4
					target.hit(dmg * 0.8, c, 6, Player.hot(k.glow))
			bomb_t -= d
			if clock > 5.6:
				hum.stop()
				wait(1.0, 1.7)
		"rain":
			var n := 12 if angry() else 8
			if clock > 0.7 + step_i * 0.13 and step_i < n:
				step_i += 1
				var a := randf() * TAU
				var off := Vector3(cos(a), 0, sin(a)) * randf_range(0, 9) + target.velocity * 0.7
				var b := Orb.new()
				b.arc(core.global_position + Vector3.UP * 5, target.global_position + off, 1.5, dmg * 0.8, 3.2, k.glow, target)
				get_parent().add_child(b)
				Sfx.at("spit", core.global_position, 2, 0.6)
			if step_i >= n:
				step_i = 0
				wait(1.4, 2.2)
	velocity = velocity.lerp(move, 1 - exp(-2.5 * d))
	global_position += velocity * d
	global_position.y = lerpf(global_position.y, World.me.h(global_position.x, global_position.z), 1 - exp(-3 * d))


var step_i := 0


func queen(_d: float) -> void:
	pass


func _process(d: float) -> void:
	if dead:
		return
	flash = maxf(flash - d * 8, 0)
	rig.show_flash(flash * 0.6)
	if brute():
		rig.rotation.y = yaw
		rig.look = target.global_position + Vector3.UP
		rig.animate(d, velocity)
		return
	if kind == "verme":
		return
	if kind == "colosso":
		rig.rotation.y = yaw
		core.rotation += Vector3(0.5, 1.1, 0.3) * d * (4.0 if state == "beam" else 1.0)
		var s := 1.0 + sin(rig.time * 3) * 0.05 + (0.3 * minf(clock, 1) if state == "beam" else 0.0)
		core.scale = Vector3.ONE * s
		rig.animate(d, velocity)
		return


func die() -> void:
	remove_from_group("foe")
	collision_layer = 0
	hum.stop()
	killed.emit(self)
	Sfx.at("roar", mid(), 8, 0.8)
	Fx.hitstop(220)
	Fx.jolt(1.0)
	var t := create_tween()
	for i in 7:
		t.tween_callback(func():
			var p := mid() + Vector3(randf_range(-3, 3), randf_range(-2, 2), randf_range(-3, 3))
			Fx.boom(p, k.glow, 3.5)
			Fx.jolt(0.4, p)
			Sfx.at("boom", p, 0))
		t.tween_interval(0.2)
	var fall := create_tween()
	if kind == "verme":
		fall.tween_method(func(_x: float):
			head_goal = World.me.on(head_p.x, head_p.z) + Vector3.UP * 1.2
			slither(get_process_delta_time(), head_goal + head_dir * 3 * Vector3(1, 0, 1), 9, 3.0), 0.0, 1.0, 1.8)
	elif kind == "colosso" or brute():
		fall.tween_method(func(x: float):
			rig.curl = x
			rig.animate(get_process_delta_time(), Vector3.ZERO), 0.0, 0.85, 1.5).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD)
	else:
		fall.tween_property(self, "global_position:y", World.me.h(global_position.x, global_position.z) + 0.8, 1.5).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD)
	fall.tween_callback(func():
		Vfx.burst(World.me.biome.soil, World.me.on(mid().x, mid().z), 5, 34, 22)
		Fx.boom(mid(), k.glow, 10)
		Fx.jolt(1.0)
		Sfx.at("boom", global_position, 6, 0.7))
	fall.tween_method(rig.melt, 0.0, 1.0, 1.8)
	fall.tween_callback(queue_free)


# ------------------------------------------------------------------ Yeti

func build_yeti() -> void:
	rig.start("yeti", 3.3)
	for x in [-1, 1]:
		rig.limb(Vector3(x * 0.8, -0.1, 0), Vector3(x * 1.3, 0, 0.1), 1.7, 1.75, ["thigh", "shin", "foot"], Vector3(x * 0.45, 0.1, 1), int(x > 0), 0.62)
	rig.gait = 0.62
	for x in [-1, 1]:
		rig.limb(Vector3(x * 2.05, 3.0, 0.35), Vector3(x * 3.0, -0.5, 1.2), 2.3, 2.4, ["arm", "fore", "claw"], Vector3(x * 1.0, 0.1, -0.9), 0, 0.0, true).arm = true
	var hd := rig.head
	hd.position = Vector3(0, 3.6, 1.35)
	for q in ["skull", "eyes", "face", "hood"]:
		parts[q] = rig.add(hd, q)
	parts.eyes.material_override = Lib.toon(6.0, 0.0)
	rig.jaw_n = Node3D.new()
	rig.jaw_n.position = Vector3(0, -0.45, 0.32)
	hd.add_child(rig.jaw_n)
	rig.add(rig.jaw_n, "jaw")
	parts.beard = rig.add(rig.jaw_n, "beard")
	parts.horn_l = rig.add(hd, "horn", Vector3(0.62, 0.72, -0.15))
	parts.horn_r = rig.add(hd, "horn", Vector3(-0.62, 0.72, -0.15), true)
	loose = [parts.face, parts.beard, parts.horn_r]
	rig.beat = 0.42
	rig.stride = 1.7
	rig.lift = 1.0
	rig.foot_w = 0.75
	for q in [[1.7, 5.6], [1.35, 3.2], [1.0, 1.3], [1.15, 7.3]]:
		var cs := CollisionShape3D.new()
		cs.shape = SphereShape3D.new()
		cs.shape.radius = q[0]
		cs.position.y = q[1]
		add_child(cs)
		shapes.append(cs)
	rig.plant()
	for g in rig.legs:
		if g.free:
			g.foot = rig.body.global_transform * (g.goal as Vector3)
	rig.stepped.connect(heavy_step)


func pose_arms(l: Vector3, r: Vector3, rate := 7.0) -> void:
	# Alvos no espaco do tronco; x positivo = para fora.
	rig.legs[2].goal = Vector3(-l.x, l.y, l.z)
	rig.legs[3].goal = r
	rig.legs[2].rate = rate
	rig.legs[3].rate = rate


func front(dist: float) -> Vector3:
	return global_position + Vector3(sin(yaw), 0, cos(yaw)) * dist


func yeti(d: float) -> void:
	var to := target.global_position - global_position
	to.y = 0
	var gap := to.length()
	var dir := to.normalized()
	var move := Vector3.ZERO
	var rear := 0.0
	var crouch := 0.0
	var tilt := 0.12
	var twist := 0.0
	rig.jaw = lerpf(rig.jaw, 1.0 if state not in ["chase", "spawn"] else 0.15, 1 - exp(-6 * d))
	match state:
		"spawn":
			rear = 0.5
			pose_arms(Vector3(4.9, 2.4, 2.0), Vector3(4.9, 2.4, 2.0))
			if clock > 2.0:
				go("chase")
		"chase":
			var sw := sin(rig.time * 4.2) * minf(velocity.length() * 0.22, 1.3)
			pose_arms(Vector3(2.7, -0.95, 1.1 + sw), Vector3(2.7, -0.95, 1.1 - sw))
			twist = sw * 0.12
			var goal := target.global_position if target.global_position.distance_to(home) < 40 else home
			var g := goal - global_position
			g.y = 0
			if g.length() > 4.5:
				move = g.normalized() * (7.6 if raged else 5.4)
			face(dir, d, 3.0)
			if rest <= 0 and target.alive:
				pick_move(menu(gap))
				Sfx.at("growl", mid(), 6, 0.6)
				dive_to = dir
		"swipe":
			var t := fmod(clock, 0.8)
			var left := int(clock / 0.8) % 2 == 0
			face(dir, d, 4)
			move = dir * 3.5
			if t < 0.42:
				twist = -0.7 if left else 0.7
				pose_arms(Vector3(3.7, 4.4, 0.8) if left else Vector3(2.5, 0.4, 2.1), Vector3(3.7, 4.4, 0.8) if not left else Vector3(2.5, 0.4, 2.1), 9)
				struck = false
			else:
				twist = 0.8 if left else -0.8
				pose_arms(Vector3(-1.6, -0.6, 3.2) if left else Vector3(2.5, 0.4, 2.1), Vector3(-1.6, -0.6, 3.2) if not left else Vector3(2.5, 0.4, 2.1), 22)
				if not struck and t > 0.5:
					struck = true
					Sfx.at("dash", front(4), 2, 0.6)
					for i in 6:
						Vfx.puff(front(3.5) + Vector3.UP * (1 + i * 0.35), dir.cross(Vector3.UP) * (9 if left else -9), 0.3, 0.9, 0.5, mist(), hot())
					for v: Player in prey():
						if Vector2(v.global_position.x - global_position.x, v.global_position.z - global_position.z).length() < 7 and v.global_position.y - global_position.y < 4:
							v.hit(dmg, global_position, 13, Player.hot(k.glow))
			if clock > (2.4 if raged else 1.6):
				wait(0.7, 1.4)
		"slam", "frenzy":
			var total := 1.0 if state == "slam" else 0.62
			face(dir, d, 3 if clock < total * 0.7 else 0.0)
			if clock < total:
				rear = 0.65
				pose_arms(Vector3(1.1, 7.0, 1.7), Vector3(1.1, 7.0, 1.7), 10)
				if state == "frenzy":
					move = dir * 5
			else:
				tilt = 0.75
				crouch = 0.35
				pose_arms(Vector3(0.9, -1.4, 3.6), Vector3(0.9, -1.4, 3.6), 30)
				if not struck and clock > total + 0.1:
					struck = true
					quake(front(4.6), 5.5)
				if clock > total + 0.5 and state == "frenzy" and reps < 3:
					reps += 1
					go("frenzy")
				elif clock > total + 1.0:
					wait(0.8, 1.6)
		"throw":
			face(dir, d, 4)
			if clock < 0.55:
				tilt = 0.8
				crouch = 0.5
				pose_arms(Vector3(0.8, -1.8, 2.8), Vector3(0.8, -1.8, 2.8), 12)
			elif clock < 1.25:
				if step_i == 0:
					step_i = 1
					Vfx.burst(World.me.biome.soil, World.me.on(front(4).x, front(4).z), 2.5, 16, 10)
					var b := Lib.piece(rig.body, "world/rocks", "r1", Lib.toon(1.0, 0.8))
					b.set_instance_shader_parameter("tint", Vector3(1.5, 2.2, 3.0))
					parts.boulder = b
					b.scale = Vector3.ONE * 1.3
				rear = 0.5
				pose_arms(Vector3(1.1, 6.9, 1.2), Vector3(1.1, 6.9, 1.2), 11)
				parts.boulder.position = Vector3(0, 6.0, 0.2) if clock > 0.8 else Vector3(0, 6.0, 0.2) * ((clock - 0.55) / 0.25) + Vector3(0, -1.5, 3) * (1 - (clock - 0.55) / 0.25)
			else:
				tilt = 0.4
				pose_arms(Vector3(1.0, 1.5, 3.8), Vector3(1.0, 1.5, 3.8), 26)
				if step_i == 1:
					step_i = 2
					var from: Vector3 = parts.boulder.global_position
					parts.boulder.queue_free()
					for i in (3 if raged else 1):
						var b := Orb.new()
						b.rock = "gelo"
						b.arc(from, target.global_position + target.velocity * 0.7 + dir.cross(Vector3.UP) * (i - 1 if raged else 0) * 6, 1.1, dmg * 1.2, 4.2, k.glow, target)
						b.r = 1.3 if not raged else 1.0
						get_parent().add_child(b)
					Sfx.at("dash", mid(), 4, 0.5)
				if clock > 2.0:
					wait(0.7, 1.5)
		"leap":
			if clock < 0.75:
				crouch = 0.9
				tilt = 0.4
				pose_arms(Vector3(2.3, -1.4, 1.4), Vector3(2.3, -1.4, 1.4))
				face(dir, d, 6)
				if not struck and clock > 0.35:
					struck = true
					foot_aim = target.global_position + target.velocity * 0.45
					Fx.zone(World.me.on(foot_aim.x, foot_aim.z), 6.5, 1.35, k.glow)
			elif clock < 1.7:
				var x := (clock - 0.75) / 0.95
				if step_i == 0:
					step_i = 1
					dive_to = global_position
					quake_dust(global_position)
				global_position = dive_to.lerp(World.me.on(foot_aim.x, foot_aim.z), x) + Vector3.UP * sin(x * PI) * 12
				pose_arms(Vector3(1.2, 7.0, 1.8), Vector3(1.2, 7.0, 1.8), 10)
				for i in 2:
					var l := rig.legs[i]
					l.foot = (l.foot as Vector3).lerp(rig.global_transform * ((l.rest as Vector3) + Vector3(0, 1.0, -0.8)), 1 - exp(-12 * d))
					l.to = l.foot
				velocity = Vector3.ZERO
				settle(d, 0.3, 0.0, 0.3, 0.0)
				return
			else:
				crouch = 0.6
				tilt = 0.6
				pose_arms(Vector3(1.4, -1.4, 3.0), Vector3(1.4, -1.4, 3.0), 28)
				if step_i == 1:
					step_i = 2
					for i in 2:
						rig.legs[i].foot = rig.ground(rig.global_transform * (rig.legs[i].rest as Vector3))
						rig.legs[i].to = rig.legs[i].foot
					quake(global_position, 6.5, 1.3)
				if clock > 2.5:
					if raged and reps < 1:
						reps += 1
						step_i = 0
						go("leap")
					else:
						wait(0.8, 1.6)
		"spikes":
			# Estacas de gelo rompem o chao em tres linhas.
			face(dir, d, 3 if clock < 0.7 else 0.0)
			if clock < 0.8:
				rear = 0.5
				pose_arms(Vector3(2.6, 0.5, 1.5), Vector3(1.1, 7.0, 1.6), 11)
				dive_to = Vector3(sin(yaw), 0, cos(yaw))
			else:
				tilt = 0.7
				crouch = 0.4
				pose_arms(Vector3(2.6, 0.5, 1.5), Vector3(0.6, -1.4, 3.6), 30)
				bomb_t -= d
				if step_i < 11 and bomb_t <= 0:
					bomb_t = 0.06
					step_i += 1
					if step_i == 1:
						Fx.jolt(0.9, mid())
						Sfx.at("crack", front(4), 6)
					for i in [-1, 0, 1]:
						var v := dive_to.rotated(Vector3.UP, i * 0.38)
						spike(global_position + v * (3.5 + step_i * 2.5), 0.9 + step_i * 0.09)
				if clock > 2.4:
					wait(0.8, 1.6)
		"breath":
			face(dir, d, 1.5)
			pose_arms(Vector3(3.4, -0.4, 1.3), Vector3(3.4, -0.4, 1.3))
			if clock < 0.8:
				rear = 0.6
			elif clock < 3.6:
				tilt = 0.35
				var from := rig.head.global_transform * Vector3(0, -0.3, 1.3)
				var aim := (target.global_position + Vector3.UP * 0.8 - from).normalized()
				aim = (Vector3(sin(yaw), aim.y, cos(yaw))).normalized()
				for i in 3:
					Vfx.puff(from, Vfx.around(aim, 0.13) * randf_range(20, 27), 0.3, randf_range(1.2, 2.4), 0.75, mist(), hot(), 0.5, 0.0)
				Fx.sparks(from, k.glow.lightened(0.3), 6, 24, 0.1, 0.8, aim, 12, -2)
				if step_i == 0:
					step_i = 1
					Sfx.at("fire", from, 8, 1.4)
				bomb_t -= d
				var p := target.global_position + Vector3.UP - from
				if bomb_t <= 0 and p.length() < 20 and p.normalized().dot(aim) > 0.93:
					bomb_t = 0.3
					target.hit(dmg * 0.4, from, 5, Player.hot(k.glow))
			else:
				wait(0.8, 1.5)
		"rush":
			# Investida de quatro.
			if clock < 0.6:
				crouch = 0.6
				tilt = 0.8
				face(dir, d, 7)
				dive_to = Vector3(sin(yaw), 0, cos(yaw))
				pose_arms(Vector3(1.8, -1.6, 2.6), Vector3(1.8, -1.6, 2.6))
			elif clock < 2.1:
				crouch = 0.45
				tilt = 0.85
				var sw := sin(clock * 15)
				pose_arms(Vector3(1.7, -1.3 + maxf(-sw, 0), 2.6 + sw * 1.5), Vector3(1.7, -1.3 + maxf(-sw, 0), 2.6 + sw * 1.5), 24)
				move = dive_to * 21
				velocity = velocity.lerp(move, 1 - exp(-8 * d))
				if fmod(clock, 0.12) < d:
					Vfx.burst(World.me.biome.soil, World.me.on(global_position.x, global_position.z), 1.8, 4, 6)
				if not struck and gap < 4.6 and to.y < 4:
					struck = true
					target.hit(dmg * 1.4, global_position, 17, Player.hot(k.glow))
			else:
				if reps < 1:
					reps += 1
					go("rush")
				else:
					wait(0.9, 1.6)
	settle(d, rear, crouch, tilt, twist)
	velocity = velocity.lerp(move, 1 - exp(-3.5 * d))
	global_position += velocity * d
	global_position.y = lerpf(global_position.y, World.me.h(global_position.x, global_position.z), 1 - exp(-6 * d))
	if raged and randf() < d * 14:
		Vfx.puff(rig.head.global_position + rig.global_basis.z * 1.2, Vector3(0, 1, 0) + rig.global_basis.z * 2, 0.15, 0.7, 0.9, mist(), hot())


func settle(d: float, rear: float, crouch: float, tilt: float, twist: float) -> void:
	var q := 1 - exp(-9 * d)
	rig.rear = lerpf(rig.rear, rear, q)
	rig.crouch = lerpf(rig.crouch, crouch, q)
	rig.tilt = lerpf(rig.tilt, tilt, q)
	rig.twist = lerpf(rig.twist, twist, q)


func quake_dust(p: Vector3) -> void:
	Vfx.burst(World.me.biome.soil, World.me.on(p.x, p.z), 3.5, 20, 14)
	Sfx.at("thump", p, 6, 0.6)


func spike(p: Vector3, s: float) -> void:
	p = World.me.on(p.x, p.z)
	var m := Lib.piece(get_parent(), "world/natureza", "gelo", Lib.toon(0.6, 0.9))
	m.global_position = p
	m.rotation.y = randf() * TAU
	m.scale = Vector3(s, 0.05, s)
	Vfx.burst("gelo", p, 1.1, 6, 4)
	var t := m.create_tween()
	t.tween_property(m, "scale", Vector3(s, s * 1.5, s), 0.12).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_BACK)
	t.tween_interval(1.3)
	t.tween_property(m, "scale", Vector3(s, 0.02, s), 0.35)
	t.tween_callback(m.queue_free)
	for v: Player in prey():
		var q := v.global_position - p
		if Vector2(q.x, q.z).length() < 1.7 and q.y < 2.4:
			v.hit(dmg * 0.9, p, 11, Player.hot(k.glow))


# ------------------------------------------------------------------ Verme

const SEGS := 17
const GAP := 2.25
var head_p := Vector3.ZERO
var head_dir := Vector3.UP
var head_goal := Vector3.ZERO
var trail: Array[Vector3] = []
var petals: Array[Node3D] = []
var open := 0.0
var under := true
var air_v3 := Vector3.ZERO
var breath_dir := Vector3.FORWARD


func buried(p: Vector3) -> bool:
	return p.y < World.me.h(p.x, p.z) - 0.6


func build_worm() -> void:
	rig.id = "verme"
	var lava := ShaderMaterial.new()
	lava.shader = load("res://shaders/lava.gdshader")
	var make := func(part: String, parent: Node3D, mat: Material = null) -> MeshInstance3D:
		var m := Lib.piece(parent, "alien/verme", part, mat if mat else Pele.coat("verme"))
		rig.meshes.append(m)
		return m
	head_p = global_position - Vector3.UP * 8
	parts.head = Node3D.new()
	parts.head.top_level = true
	parts.head.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	add_child(parts.head)
	make.call("head", parts.head, lava)
	make.call("teeth", parts.head)
	make.call("fire", parts.head, Lib.toon(7.0, 0.0))
	parts.mask = make.call("mask", parts.head)
	for i in 4:
		var n := Node3D.new()
		var a := i * TAU / 4 + PI / 4
		n.position = Vector3(cos(a) * 1.35, sin(a) * 1.35, 0.95)
		n.rotation.z = a - PI / 2
		parts.head.add_child(n)
		var h := Node3D.new()
		n.add_child(h)
		make.call("petal", h)
		petals.append(h)
	for i in SEGS:
		var n := Node3D.new()
		n.top_level = true
		n.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
		add_child(n)
		tail.append(n)
		if i == SEGS - 1:
			make.call("tail", n, lava)
		else:
			make.call("seg", n, lava)
			loose.append(make.call("plate", n))
	loose.push_front(parts.mask)
	for i in 10:
		var cs := CollisionShape3D.new()
		cs.shape = SphereShape3D.new()
		cs.shape.radius = 1.7 if i else 2.0
		add_child(cs)
		shapes.append(cs)
	for i in 600:
		trail.append(head_p - Vector3.UP * i * 0.25)
	slither(0.016, head_p, 0, 1)


func slither(d: float, goal: Vector3, speed: float, turn: float) -> void:
	## A cabeca guia e o corpo segue o rastro exato que ela deixou.
	var v := goal - head_p
	air_v3 = air_v3.lerp(v.limit_length(1) * speed, 1 - exp(-turn * d))
	drag_body(d, head_p + air_v3 * d)


func drag_body(d: float, to: Vector3) -> void:
	var was := buried(head_p)
	var mv := to - head_p
	head_p = to
	if mv.length() > 0.02 and state not in ["breath", "spew", "ring", "sink", "rage"]:
		head_dir = head_dir.slerp(mv.normalized(), 1 - exp(-14 * d)).normalized()
	if hole != Vector3.INF:
		cobra()
	while trail[0].distance_to(head_p) > 0.25:
		trail.push_front(trail[0].move_toward(head_p, 0.25))
		trail.pop_back()
	var hd: Node3D = parts.head
	hd.global_transform = Transform3D(frame(head_dir), head_p)
	for i in tail.size():
		var s := clampf(1.05 - pow(i / float(SEGS), 2.0) * 0.62, 0.3, 1.0)
		var k_ := 8 + int(i * GAP * 4 * lerpf(1.0, 0.8, i / float(SEGS)))
		var p := trail[mini(k_, trail.size() - 5)]
		var q := trail[maxi(k_ - 4, 0)]
		var z := q - p
		var g := tail[i]
		var hid := buried(p)
		if g.has_meta("u") and g.get_meta("u") != hid and randf() < 0.55:
			Vfx.burst(World.me.biome.soil, World.me.on(p.x, p.z), 1.5, 4, 3)
		g.set_meta("u", hid)
		g.global_transform = Transform3D(frame(z.normalized() if z.length() > 0.05 else Vector3.UP).scaled_local(Vector3.ONE * s), p)
		g.visible = p.y > World.me.h(p.x, p.z) - 4
	for i in shapes.size():
		shapes[i].global_position = head_p if i == 0 else tail[mini(i * 2 - 1, SEGS - 1)].global_position
	for h in petals:
		h.rotation.x = -(open * 1.05) + 0.62 + sin(clock * 9 + h.get_index()) * 0.03
	if was != buried(head_p) and d > 0 and state != "chase":
		breach(World.me.on(head_p.x, head_p.z), was)


var hole := Vector3.INF     # buraco de onde o corpo sai quando fica de pe


func cobra() -> void:
	## De pe, o corpo e uma curva unica do buraco ate a cabeca: nunca enrola em si mesmo.
	var tall := maxf(head_p.y - hole.y, 0.0)
	var under := hole - Vector3.UP * 3.0
	var arm := clampf(tall * 0.55, 0.5, 5.5)
	var a := head_p
	var b := head_p - head_dir * arm
	b.y = maxf(b.y, hole.y + 0.5) if tall > 2 else b.y
	var c := under + Vector3.UP * (3.0 + tall * 0.5)
	trail.clear()
	trail.append(a)
	var walk := a
	var left := 0.25
	for i in range(1, 41):
		var q := a.bezier_interpolate(b, c, under, i / 40.0)
		var gap := walk.distance_to(q)
		while gap >= left:
			walk = walk.move_toward(q, left)
			trail.append(walk)
			gap = walk.distance_to(q)
			left = 0.25
		left -= gap
		walk = q
	while trail.size() < 200:
		trail.append(trail[-1] - Vector3.UP * 0.25)


func frame(z: Vector3) -> Basis:
	var x := (Vector3.UP if absf(z.y) < 0.95 else Vector3.FORWARD).cross(z).normalized()
	return Basis(x, z.cross(x), z)


func breach(p: Vector3, out: bool) -> void:
	World.me.wreck(p, 4.5, 300)
	## Buraco de entrada ou saida: explosao, faiscas e fogo que continua queimando.
	Vfx.burst(World.me.biome.soil, p, 4.2, 40, 20)
	Vfx.burst("pedra", p, 2.4, 14, 0)
	Vfx.flames(p, 4.5, 20, 13 if out else 8)
	Fx.boom(p, k.glow, 7)
	Fx.lamp(p + Vector3.UP * 3, k.glow, 30, 8, 1.0)
	Fx.jolt(1.0, p)
	Sfx.at("boom", p, 6, 0.7)
	Sfx.at("fire", p, 7)
	var n := 8 if raged else 6
	for i in n:
		var a := i * TAU / n + randf() * 0.4
		var r := randf_range(2.6, 4.6)
		Vfx.fire(p + Vector3(cos(a) * r, 0, sin(a) * r), randf_range(1.3, 1.9), randf_range(6, 9), dmg * 0.3)
	Vfx.fire(p, 2.4, 9.0, dmg * 0.3)
	for t: Player in prey():
		if t.global_position.distance_to(p) < 5:
			t.hit(dmg * 1.4, p, 16, Player.hot(k.glow))


func worm(d: float) -> void:
	var tp := target.global_position
	var gy := World.me.h(head_p.x, head_p.z)
	if state not in ["breath", "spew", "ring", "sink"]:
		hole = Vector3.INF
	open = lerpf(open, 1.0 if state in ["erupt", "breath", "spew"] else 0.25, 1 - exp(-6 * d))
	match state:
		"spawn", "chase":
			# Cruza por baixo da areia levantando um rastro.
			phase += d * 0.7
			var c := tp if tp.distance_to(home) < 45 else home
			var g := c + Vector3(cos(phase), 0, sin(phase)) * 15
			slither(d, Vector3(g.x, World.me.h(g.x, g.z) - 6.5, g.z), 17, 2.5)
			if fmod(clock, 0.07) < d:
				var q := World.me.on(head_p.x, head_p.z)
				Vfx.puff(q + Vector3(randf_range(-1.5, 1.5), 0.2, randf_range(-1.5, 1.5)), Vector3.UP * 3, 0.4, 1.7, 0.8, Vfx.MAT[World.me.biome.soil].dust)
				Vfx.impact(World.me.biome.soil, q, Vector3.UP, 1.4)
				World.me.thaw(q, 1.9)
				Fx.jolt(0.12, q)
			if clock > (1.4 if not raged else 0.9) and rest <= 0 and target.alive:
				pick_move(["erupt", "erupt", "breath", "spew"] + (["fissure", "erupt", "ring"] if raged else []))
				foot_aim = tp + target.velocity * 0.6
				reps = 0
		"erupt":
			if step_i == 0:
				step_i = 1
				aim_erupt(tp + target.velocity * 0.7, 1.15 if not raged else 0.8)
			var wait_t := 1.15 if not raged else 0.8
			if clock < wait_t:
				slither(d, Vector3(foot_aim.x, World.me.h(foot_aim.x, foot_aim.z) - 9, foot_aim.z), 34, 6)
				if clock > wait_t - 0.1:
					var f := tp - foot_aim
					f.y = 0
					breath_dir = f.normalized() if f.length() > 2 else Vector3(cos(phase), 0, sin(phase))
				if fmod(clock, 0.09) < d:
					Vfx.impact(World.me.biome.soil, World.me.on(foot_aim.x + randf_range(-3, 3), foot_aim.z + randf_range(-3, 3)), Vector3.UP, 1.6)
					Fx.sparks(World.me.on(foot_aim.x, foot_aim.z), k.glow, 10, 9, 0.1, 0.8, Vector3.UP, 40)
			else:
				if step_i == 1:
					step_i = 2
					head_p = World.me.on(foot_aim.x, foot_aim.z) - Vector3.UP * 8
					air_v3 = breath_dir * 17 + Vector3.UP * 32
					head_dir = air_v3.normalized()
					for i in trail.size():
						trail[i] = head_p - head_dir * i * 0.25
				air_v3.y -= 27 * d
				if air_v3.y < 0 and head_p.y < gy - 7:
					# Ja mergulhou: nivela por baixo da terra enquanto o resto do corpo entra.
					air_v3 = air_v3.lerp(breath_dir * 30 + Vector3.DOWN * 3, 1 - exp(-7 * d))
				drag_body(d, head_p + air_v3 * d)
				if not buried(head_p):
					if randf() < d * 26:
						Vfx.puff(head_p, -head_dir * 3, 0.6, 1.8, 0.8, Color.WHITE, true)
					if randf() < d * 5:
						var b := Orb.new()
						b.fire = 5.0
						b.arc(head_p, World.me.on(head_p.x + randf_range(-7, 7), head_p.z + randf_range(-7, 7)), 1.0, dmg * 0.7, 2.2, k.glow, target)
						get_parent().add_child(b)
				touch()
				if air_v3.y < 0 and head_p.y < gy - 7 and tail.all(func(x: Node3D) -> bool: return buried(x.global_position)):
					step_i = 0
					if reps < (2 if raged else 0):
						reps += 1
						go("erupt")
					else:
						wait(1.2, 2.2)
		"breath", "spew", "ring":
			if step_i == 0:
				step_i = 1
				var a := randf() * TAU
				aim_erupt(tp + Vector3(cos(a), 0, sin(a)) * 13, 1.0)
			if clock < 1.0:
				slither(d, Vector3(foot_aim.x, World.me.h(foot_aim.x, foot_aim.z) - 9, foot_aim.z), 36, 6)
				breath_dir = (tp - foot_aim).normalized()
				if clock > 0.95:
					head_p = World.me.on(foot_aim.x, foot_aim.z) - Vector3.UP * 9
					head_dir = Vector3.UP
					air_v3 = Vector3.UP * 20
					hole = World.me.on(foot_aim.x, foot_aim.z)
					for i in trail.size():
						trail[i] = head_p - Vector3.UP * i * 0.25
			elif clock < 5.2:
				var base := World.me.on(foot_aim.x, foot_aim.z)
				var out := (tp - base)
				out.y = 0
				out = out.normalized()
				var up_t := base + Vector3.UP * 9.5 + out * 2.5 + Vector3(sin(clock * 2.1), 0, cos(clock * 1.7)) * 1.4
				if clock < 1.7:
					slither(d, base + Vector3.UP * 11, 22, 8)
				else:
					slither(d, up_t, 7, 3)
				var look := (tp + Vector3.UP * 0.6 - head_p).normalized()
				breath_dir = breath_dir.slerp(look, 1 - exp(-(1.7 if raged else 1.25) * d)).normalized()
				head_dir = head_dir.slerp(breath_dir if clock > 1.5 else Vector3.UP, 1 - exp(-6 * d)).normalized()
				if clock > 2.1:
					call({breath = "spit_fire", spew = "spit_magma", ring = "fire_ring"}[state], d)
				touch()
			else:
				go("sink")
		"fissure":
			# Tres rachaduras de fogo correm pelo chao.
			slither(d, Vector3(foot_aim.x, World.me.h(foot_aim.x, foot_aim.z) - 7, foot_aim.z), 26, 5)
			bomb_t -= d
			if clock > 0.7 and bomb_t <= 0 and step_i < 15:
				bomb_t = 0.075
				if step_i == 0:
					breath_dir = (tp - head_p) * Vector3(1, 0, 1)
					breath_dir = breath_dir.normalized()
					dive_to = head_p
					Sfx.at("rumble", World.me.on(head_p.x, head_p.z), 8, 1.2)
				step_i += 1
				for i in [-1, 0, 1]:
					var v := breath_dir.rotated(Vector3.UP, i * 0.42 + sin(step_i * 0.7 + i) * 0.06)
					var p := dive_to + v * step_i * 2.3
					p = World.me.on(p.x, p.z)
					Vfx.flames(p, 1.8, 3, 9)
					Vfx.fire(p, 1.35, 4.5, dmg * 0.3)
					for t: Player in prey():
						if t.global_position.distance_to(p) < 1.9:
							t.hit(dmg * 0.7, p, 6, Player.hot(k.glow))
				Fx.jolt(0.35, dive_to)
			if clock > 2.6:
				wait(0.8, 1.5)
		"sink":
			# Recolhe para dentro do proprio buraco, de re.
			if hole == Vector3.INF:
				hole = World.me.on(tail[3].global_position.x, tail[3].global_position.z)
			head_dir = head_dir.slerp(Vector3.UP, 1 - exp(-5 * d)).normalized()
			var fall := minf(4 + clock * 26, 26.0) * d
			var into := head_p.move_toward(Vector3(hole.x, head_p.y - fall, hole.z), fall * 1.2)
			air_v3 = Vector3.ZERO
			var keep := head_dir
			drag_body(d, into)
			head_dir = keep
			if head_p.y < World.me.h(hole.x, hole.z) - 9:
				step_i = 0
				hole = Vector3.INF
				wait(1.0, 2.0)


func aim_erupt(p: Vector3, t: float) -> void:
	if Vector2(p.x, p.z).length() > World.PLAY:
		p = home
	foot_aim = p
	Fx.zone(World.me.on(p.x, p.z), 5.0, t, k.glow)
	Sfx.at("rumble", p, 8)


var touch_t := 0.0


func touch() -> void:
	if clock_all - touch_t < 0.9:
		return
	for t: Player in prey():
		var bp := t.global_position + Vector3.UP
		for g in [head_p] + tail.map(func(x: Node3D) -> Vector3: return x.global_position):
			if g.distance_to(bp) < 2.35:
				touch_t = clock_all
				t.hit(dmg, g, 13, Player.hot(k.glow))
				return


func maw() -> Vector3:
	return head_p + head_dir * 2.2


func spit_fire(d: float) -> void:
	var from := maw()
	if not struck:
		struck = true
		Sfx.at("fire", from, 10, 0.75)
		Sfx.at("worm", from, 4, 1.3)
	for i in 4:
		Vfx.puff(from, Vfx.around(head_dir, 0.09) * randf_range(24, 32), 0.35, randf_range(1.1, 2.2), 0.8, Color.WHITE, true, 0.6, 1.5)
	Fx.sparks(from, k.glow, 6, 28, 0.1, 0.9, head_dir, 10, -5)
	bomb_t -= d
	if bomb_t <= 0:
		bomb_t = 0.16
		var h := get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(from, from + head_dir * 34, 1))
		if h:
			Vfx.fire(h.position, 1.5, 5.0, dmg * 0.3)
			Fx.lamp(h.position + Vector3.UP, k.glow, 14, 5, 0.3)
		var p := target.global_position + Vector3.UP - from
		if p.length() < 26 and p.normalized().dot(head_dir) > 0.965:
			target.hit(dmg * 0.4, from, 3, Player.hot(k.glow))


func spit_magma(d: float) -> void:
	bomb_t -= d
	if bomb_t > 0 or clock > 4.6:
		return
	bomb_t = 0.2 if raged else 0.3
	var b := Orb.new()
	b.fire = 6.0
	var a := randf() * TAU
	b.arc(maw(), target.global_position + target.velocity * 0.6 + Vector3(cos(a), 0, sin(a)) * randf_range(0, 8), 1.3, dmg * 0.8, 2.8, k.glow, target)
	b.r = 0.55
	get_parent().add_child(b)
	Vfx.flames(maw(), 1.4, 4, 3)
	Sfx.at("spit", maw(), 5, 0.55)


func fire_ring(d: float) -> void:
	# Aneis de fogo que se abrem no chao: pule por cima.
	bomb_t -= d
	if bomb_t > 0 or clock > 4.4:
		return
	bomb_t = 1.0
	quake(foot_aim, 4.0)
	Vfx.flames(World.me.on(foot_aim.x, foot_aim.z), 5, 14, 8)

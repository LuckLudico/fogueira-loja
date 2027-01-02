class_name Beast
extends Foe
## As criaturas proprias de cada planeta: tres por bioma.

const BY_SOIL := {
	"Mata do Sussurro": ["javali", "cuspidor", "planador", "crocodilo", "hipopotamo"],
	"Ermo Branco": ["lobo", "medusa", "carneiro", "verme_neve"],
	"Topo do Mundo": ["lobo"],
	"Mar de Areia": ["gaviao", "escorpiao", "larva"],
	"Planalto Rubro": ["rasgador", "arraia", "louva", "caranguejo", "bruto"],
	"Mar das Mil Ilhas": ["tamarutaca", "tubarinho", "ermitao", "leviata"],
	"Deserto de Sangue": ["queimado", "vespa", "sorriso"],
	"Terra": ["carniceiro", "farejador", "beta"],
	"Reino do Juramento": ["vazio", "padre", "gargula", "ginete", "ogro", "espadachim"],
}
var chain: Array[Node3D] = []      # cauda
var thumbs: Array[Node3D] = []     # pincas
var blades: Array[Node3D] = []
var tents := []                    # tentaculos: [no de cima, no de baixo, fase]
var spin := 0.0
var count := 0
var beat_t := 0.0
var open_ := 0.0
var goal_at := Vector3.ZERO
var flop_t := 2.0                  # ate poder se jogar de novo
const DOWN := 2.5
const AIR := 0.8


func mid() -> Vector3:
	if flies():
		return global_position
	return global_position + Vector3.UP * k.get("tall", 0.8) * size


func tone() -> float:
	return {hipopotamo = 0.55, carneiro = 0.7, caranguejo = 0.6, crocodilo = 0.75, javali = 0.95, gaviao = 1.7, medusa = 1.9, lobo = 1.1, leviata = 0.5, ermitao = 0.7, tubarinho = 0.9, tamarutaca = 1.35}.get(kind, 1.25)


func four(hx: float, hy: float, zf: float, zb: float, rx: float, a: Array, b: Array, ank: Vector2, wide := 0.0, nf := ["arm", "fore", "paw"], nb := ["arm", "fore", "paw"]) -> void:
	## Quatro patas: traseiras primeiro.
	for x in [-1, 1]:
		var g := rig.limb(Vector3(x * hx, hy, zb), Vector3(x * rx, 0, zb - 0.08), b[0], b[1], nb, Vector3(x * (0.15 + wide), 0.25 + wide, 1), int(x > 0), ank.y)
		g.off = 0.0 if x < 0 else 0.5
	for x in [-1, 1]:
		var g := rig.limb(Vector3(x * hx, hy, zf), Vector3(x * rx, 0, zf + 0.08), a[0], a[1], nf, Vector3(x * (0.15 + wide), 0.1 + wide, -1), int(x < 0), ank.x)
		# Passo lateral dos quadrupedes: traseira, dianteira do mesmo lado, e entao o outro lado.
		g.off = 0.75 if x < 0 else 0.25
	rig.gait = 0.6


func jaw_at(p: Vector3) -> void:
	rig.jaw_n = Node3D.new()
	rig.jaw_n.position = p
	rig.head.add_child(rig.jaw_n)
	rig.add(rig.jaw_n, "jaw")


func link(parent: Node3D, part: String, at: Vector3) -> Node3D:
	var n := Node3D.new()
	n.position = at
	parent.add_child(n)
	rig.add(n, part)
	return n


func shape() -> void:
	match kind:
		"leviata":
			rig.id = kind
			rig.add_child(rig.body)
			rig.add(rig.body, "body")
			rig.jaw_n = Node3D.new()
			rig.jaw_n.position = Vector3(0, -0.20, 0.92)
			rig.body.add_child(rig.jaw_n)
			rig.add(rig.jaw_n, "jaw")
			chain.append(link(rig.body, "ta", Vector3(0, 0.02, -1.2)))
			for id in ["tb", "tc", "td"]:
				chain.append(link(chain[-1], id, Vector3(0, 0, -0.82)))
			for q in [[1, 0.45, 1.0], [-1, 0.45, 1.0], [1, -0.95, 0.5], [-1, -0.95, 0.5]]:
				var n := Node3D.new()
				n.position = Vector3(q[0] * (0.66 if q[1] > 0 else 0.5), -0.16, q[1])
				rig.body.add_child(n)
				var m := rig.add(n, "fin", Vector3.ZERO, q[0] < 0)
				m.scale = Vector3(q[0], 1, 1) * q[2]
				blades.append(n)
		"tamarutaca":
			# Corpo deitado, seis patas finas, abdomen em aneis e duas clavas dobradas na frente.
			rig.start(kind, 0.52)
			for i in 6:
				var x := -1.0 if i % 2 == 0 else 1.0
				var z := 0.18 - (i / 2) * 0.17
				var g := rig.limb(Vector3(x * 0.2, -0.08, z), Vector3(x * 0.52, 0, z * 1.7 + 0.04), 0.36, 0.42, ["thigh", "shin", "foot"], Vector3(x * 0.8, 1, 0), (i / 2 + i % 2) % 2, 0.08)
				g.off = 0.5 * ((i / 2 + i % 2) % 2) + (i / 2) * 0.08
			for x in [-1, 1]:
				var g := rig.limb(Vector3(x * 0.17, -0.06, 0.40), Vector3(x * 0.2, -0.05, 0.62), 0.4, 0.36, ["arm", "fore", ""], Vector3(x * 0.5, -0.9, -0.35), 0, 0.0, true)
				blades.append(link(g.l, "clava", Vector3(0, 0, 0.36)))
			rig.head.position = Vector3(0, 0.10, 0.50)
			chain.append(link(rig.body, "aa", Vector3(0, 0.02, -0.42)))
			for id in ["ab", "ac", "cauda"]:
				chain.append(link(chain[-1], id, Vector3(0, 0, -0.33)))
			rig.gait = 0.6
			rig.stride = 0.3
			rig.foot_w = 0.05
			rig.beat = 0.10
			rig.lift = 0.1
		"crocodilo", "tubarinho":
			rig.start(kind, 0.52 if kind == "crocodilo" else 0.58)
			four(0.36, -0.05, 0.42, -0.52, 0.62, [0.34, 0.32], [0.34, 0.32], Vector2(0.1, 0.1), 0.9)
			rig.head.position = Vector3(0, 0.05, 0.98 if kind == "crocodilo" else 0.8)
			jaw_at(Vector3(0, -0.03, 0.05))
			chain.append(link(rig.body, "ta", Vector3(0, 0.03, -0.9)))
			chain.append(link(chain[0], "tb", Vector3(0, 0, -0.52)))
			chain.append(link(chain[1], "tc", Vector3(0, 0, -0.52)))
			rig.stride = 0.35
			rig.lift = 0.14
			rig.beat = 0.13
		"hipopotamo":
			rig.start(kind, 1.02)
			four(0.42, -0.32, 0.5, -0.6, 0.44, [0.42, 0.38], [0.42, 0.38], Vector2(0.16, 0.16))
			rig.head.position = Vector3(0, 0.1, 1.05)
			jaw_at(Vector3(0, -0.12, 0.16))
			rig.stride = 0.45
			rig.lift = 0.18
			rig.foot_w = 0.24
			rig.stepped.connect(func(p: Vector3): Sfx.at("land", p, -16, 0.7))
		"javali":
			rig.start(kind, 0.8)
			four(0.2, -0.08, 0.36, -0.4, 0.2, [0.36, 0.34], [0.38, 0.36], Vector2(0.13, 0.13), 0.0, ["arm", "fore", "foot"], ["thigh", "shin", "foot"])
			rig.head.position = Vector3(0, 0.02, 0.78)
			jaw_at(Vector3(0, -0.1, 0.12))
			rig.gait = 0.42
			rig.gallop = 0.7
			rig.foot_w = 0.1
			rig.beat = 0.12
			rig.stride = 0.3
		"escorpiao":
			rig.start(kind, 0.5)
			for i in 6:
				var x := -1.0 if i % 2 == 0 else 1.0
				var z := 0.34 - (i / 2) * 0.28
				var g := rig.limb(Vector3(x * 0.3, 0, z), Vector3(x * 0.95, 0, z * 1.9 - 0.05), 0.42, 0.5, ["thigh", "shin", "foot"], Vector3(x * 0.5, 1, 0), (i / 2 + i) % 2, 0.12)
				g.off = 0.5 * ((i / 2 + i) % 2) + (i / 2) * 0.07
			pincers(Vector3(0.3, 0.0, 0.55), 0.36, 0.34, Vector3(-0.07, 0, 0.24))
			var at: Node3D = rig.body
			for i in 6:
				at = link(at, "tail" if i < 5 else "sting", Vector3(0, 0.06, -0.86) if i == 0 else Vector3(0, 0, -0.3))
				chain.append(at)
			rig.gait = 0.55
			rig.stride = 0.4
			rig.lift = 0.2
			rig.beat = 0.1
			rig.foot_w = 0.07
		"caranguejo", "ermitao":
			rig.start(kind, 0.66)
			for i in 6:
				var x := -1.0 if i % 2 == 0 else 1.0
				var z := 0.22 - (i / 2) * 0.26
				var g := rig.limb(Vector3(x * 0.6, -0.08, z), Vector3(x * 1.2, 0, z * 2.0), 0.44, 0.52, ["thigh", "shin", "foot"], Vector3(x * 0.5, 1, 0), (i / 2 + i) % 2, 0.14)
				g.off = 0.5 * ((i / 2 + i) % 2) + (i / 2) * 0.08
			if kind == "ermitao":
				link(rig.body, "boca", Vector3(0, 0.80, 0.86))
			pincers(Vector3(0.52, -0.02, 0.38), 0.36, 0.3, Vector3(-0.11, 0, 0.36))
			rig.gait = 0.58
			rig.stride = 0.42
			rig.foot_w = 0.1
			rig.beat = 0.13
		"louva":
			rig.start(kind, 1.02)
			for i in 4:
				var x := -1.0 if i % 2 == 0 else 1.0
				var z := 0.16 if i < 2 else -0.14
				var g := rig.limb(Vector3(x * 0.1, 0.0, z), Vector3(x * 0.68, 0, 0.42 if i < 2 else -0.62), 0.6, 0.62, ["thigh", "shin", "foot"], Vector3(x * 0.6, 1, 0), [0, 1, 1, 0][i], 0.09)
				g.off = 0.5 * [0, 1, 1, 0][i]
			for x in [-1, 1]:
				var g := rig.limb(Vector3(x * 0.11, 0.58, 0.44), Vector3(x * 0.25, 0.75, 0.9), 0.46, 0.5, ["arm", "fore", ""], Vector3(x * 0.6, -0.4, -0.4), 0, 0.0, true)
				blades.append(link(g.l, "blade", Vector3(0, 0, 0.48)))
			rig.head.position = Vector3(0, 0.7, 0.5)
			rig.gait = 0.55
			rig.stride = 0.4
			rig.foot_w = 0.07
			rig.beat = 0.12
		"lobo":
			rig.start(kind, 1.0)
			rump = Node3D.new()
			rump.position = Vector3(0, 0, -0.12)
			rig.body.add_child(rump)
			rig.add(rump, "rump")
			for x in [-1, 1]:
				var g := rig.limb(Vector3(x * 0.14, 0.02, -0.24), Vector3(x * 0.18, 0, -0.42), 0.52, 0.5, ["thigh", "shin", "foot"], Vector3(x * 0.12, 0.25, 1), int(x > 0), 0.32)
				g.on = rump
				g.off = 0.0 if x < 0 else 0.1
			for x in [-1, 1]:
				var g := rig.limb(Vector3(x * 0.16, -0.04, 0.42), Vector3(x * 0.18, 0, 0.48), 0.46, 0.46, ["arm", "fore", "paw"], Vector3(x * 0.15, 0.05, -1), int(x < 0), 0.15)
				g.off = 0.52 if x < 0 else 0.64
			rig.head.position = Vector3(0, 0.36, 0.88)
			jaw_at(Vector3(0, -0.035, 0.05))
			rig.beat = 0.13
			rig.stride = 0.34
			rig.lift = 0.3
			rig.foot_w = 0.12
			rig.gait = 0.34
			rig.gallop = 1.0
		"carneiro":
			rig.start(kind, 1.02)
			four(0.27, -0.12, 0.36, -0.42, 0.28, [0.46, 0.44], [0.48, 0.46], Vector2(0.165, 0.165), 0.0, ["arm", "fore", "foot"], ["thigh", "shin", "foot"])
			rig.head.position = Vector3(0, 0.26, 0.92)
			rig.gait = 0.5
			rig.gallop = 0.4
			rig.stride = 0.36
			rig.foot_w = 0.13
		"gaviao", "arraia":
			rig.id = kind
			rig.add_child(rig.body)
			rig.meshes.append(Lib.piece(rig.body, "alien/" + kind, "body", Pele.coat(kind, false, k.wing[0], k.wing[1])))
		"medusa":
			rig.id = kind
			rig.add_child(rig.body)
			rig.add(rig.body, "body")
			for i in 8:
				var a := i * TAU / 8
				var up := link(rig.body, "ta", Vector3(cos(a) * 0.42, -0.1, sin(a) * 0.42))
				tents.append([up, link(up, "tb", Vector3(-0.02, -0.5, 0)), a])


func pincers(hip: Vector3, a: float, b: float, thumb: Vector3) -> void:
	for x in [-1, 1]:
		var g := rig.limb(Vector3(x * hip.x, hip.y, hip.z), Vector3(x * 0.6, 0.1, 1.1), a, b, ["arm", "fore", "claw"], Vector3(x, 0.4, -0.3), 0, 0.0, true)
		thumbs.append(link(g.e, "thumb", thumb))


func walk(d: float, to: Vector3, gap: float, dir: Vector3) -> Vector3:
	var move := Vector3.ZERO
	if demo and state == "chase":
		return puppet(d)
	flop_t -= d
	match state:
		"down":
			# Estatelado no chao: ate se levantar, nao faz nada.
			if clock > DOWN:
				wait(0.2, 0.5)
		"spawn", "stagger":
			if clock > (0.8 if state == "spawn" else 0.4):
				go("chase")
		"chase":
			var want := (dir + dir.cross(Vector3.UP) * side * clampf((gap - 5) * 0.05, 0, 0.5)).normalized()
			if not target.alive:
				want = -dir
			elif kind in ["caranguejo", "ermitao"] and gap < 13:
				# Anda de lado, girando em volta da presa.
				want = (dir.cross(Vector3.UP) * side + dir * clampf((gap - 6) * 0.2, -0.4, 0.6)).normalized()
				if randf() < d * 0.25:
					side = -side
			if gap > 2.2 * size or kind in ["caranguejo", "ermitao"]:
				move = want * k.speed
			face(dir, d, 8 if size < 1.3 else 5)
			if rest <= 0 and target.alive and absf(to.y) < 9:
				pick(gap, absf(to.y))
		"wind":
			face(dir, d, 7)
			charge_dir = Vector3(sin(yaw), 0, cos(yaw))
			if move_id == "rush":
				# Raspa o chao antes de disparar.
				move = -dir * 0.8
				beat_t -= d
				if beat_t <= 0:
					beat_t = 0.12
					Vfx.impact(World.me.biome.soil, World.me.on(global_position.x, global_position.z) - charge_dir * 0.5, Vector3.UP - charge_dir, 0.9)
			if clock > {bite = 0.45, tail = 0.5, chomp = 0.38, flop = 0.55, spit = 0.7, rush = 0.7, sting = 0.5, venom = 0.6, leap = 0.42, spikes = 0.7, pinch = 0.5, shot = 0.85, lob = 0.8, slash = 0.42, flit = 0.4}.get(move_id, 0.5):
				count = 0
				go("hit")
		"hit":
			move = strike(d, to, gap)
	return move


func pick(gap: float, high: float) -> void:
	var ok := []
	for m in k.moves:
		if m.size() > 4 and not elite or m[0] == "flop" and flop_t > 0:
			continue
		if gap >= m[1] and gap <= m[2] * (size / k.size) and (high < 3.5 or m[2] > 15):
			ok.append(m[0])
	if ok.is_empty() or (gap > 9 and not sees()):
		return
	move_id = "flop" if "flop" in ok and randf() < 0.6 else ok.pick_random()
	go("wind")
	Sfx.at("growl" if size > 1.3 else "alien", global_position, -5, tone())


func spores(fw: Vector3) -> void:
	## Tres esporos em arco, saindo da boca.
	if count >= 3 or clock < 0.12 + count * 0.18:
		return
	var b := Orb.new()
	var off := Vector3(randf_range(-1, 1), 0, randf_range(-1, 1)) * 2.4 * count
	b.arc(rig.head.global_position + fw * 1.0 * size, target.global_position + target.velocity * 0.5 + off, 1.1, dmg * 0.75, 2.6, k.glow, target)
	get_parent().add_child(b)
	Sfx.at("spit", global_position, 0, 0.75)
	rig.bob_v -= 2.0
	count += 1


func near_hit(radius: float, power := 1.0, front := 0.2, shove := 8.0) -> bool:
	var any := false
	for t: Player in prey():
		var to := t.global_position - global_position
		var flat := Vector3(to.x, 0, to.z)
		if flat.length() > radius * size or absf(to.y) > 2.6 or flat.length() > 0.8 and flat.normalized().dot(charge_dir) < front:
			continue
		t.hit(dmg * power, global_position, shove, Player.hot(k.glow))
		if is_instance_valid(Critters.me):
			Critters.me.harm(t.global_position, 1.5)
		any = true
	return any


func strike(d: float, _to: Vector3, gap: float) -> Vector3:
	var fw := charge_dir
	var soil: String = World.me.biome.soil
	match move_id:
		"bite", "chomp":
			var fast := move_id == "bite"
			if not struck and clock > (0.1 if fast else 0.14):
				struck = near_hit(3.0 if fast else 2.9, 1.0, 0.4, 10.0) or clock > 0.3
				if struck:
					Vfx.impact(soil, World.me.on(global_position.x + fw.x * 2 * size, global_position.z + fw.z * 2 * size), Vector3.UP, 1.3)
			if not fast and elite:
				spores(fw)
			if clock > (0.7 if fast else 0.55):
				wait(0.7 if fast else 0.25, 1.6 if fast else 0.6)
			return fw * (15.0 if fast else 13.0) if clock < 0.28 else Vector3.ZERO
		"tail":
			# Giro completo: a cauda varre tudo em volta.
			spin = sin(clampf(clock / 0.55, 0, 1) * PI * 0.5) * TAU
			if clock < 0.55 and fmod(clock, 0.06) < d:
				var a := yaw + spin + PI
				var p := global_position + Vector3(sin(a), 0, cos(a)) * 2.6 * size
				Vfx.puff(World.me.on(p.x, p.z) + Vector3.UP * 0.3, Vector3(sin(a), 0.6, cos(a)) * 2, 0.15, 0.6, 0.6, Vfx.MAT[soil].dust)
			if not struck and clock > 0.18:
				struck = true
				near_hit(3.1, 0.85, -2.0, 13.0)
			if clock > 0.8:
				spin = 0
				wait(0.7, 1.5)
		"flop":
			# Pula de barriga em cima da presa e fica estatelado.
			if not struck:
				struck = true
				var to := (target.global_position + target.velocity * 0.4 - global_position) * Vector3(1, 0, 1)
				goal_at = global_position + to.limit_length(12.0)
				goal_at = World.me.on(goal_at.x, goal_at.z)
				velocity.y = 26.0 * AIR / 2
				Fx.zone(goal_at, 2.5 * size, AIR, k.glow)
				Vfx.burst(soil, World.me.on(global_position.x, global_position.z), 1.2 * size, 9, 7)
				Sfx.at("growl", global_position, 0, tone() * 1.2)
			if clock > 0.3 and is_on_floor() or clock > 1.6:
				var p := World.me.on(global_position.x, global_position.z)
				near_hit(2.5, 1.4, -2.0, 14.0)
				Vfx.burst(soil, p, 2.4 * size, 18, 11)
				Fx.ring(p + Vector3.UP * 0.2, k.glow, 3.4 * size, 0.45)
				Fx.jolt(0.7, p)
				World.me.wreck(p, 2.0 * size, 120)
				Sfx.at("stomp", p, 4, 0.7)
				if elite:
					for i in 5:
						var b := Orb.new()
						var a := i * TAU / 5 + randf()
						b.arc(mid(), p + Vector3(cos(a), 0, sin(a)) * randf_range(5.5, 8.5), 0.9, dmg * 0.6, 2.2, k.glow, target)
						get_parent().add_child(b)
				flop_t = 6.0
				go("down")
				return Vector3.ZERO
			return ((goal_at - global_position) * Vector3(1, 0, 1) / maxf(AIR - clock, 0.12)).limit_length(18.0)
		"spit":
			spores(fw)
			if clock > 0.95:
				wait(1.8, 3.0)
		"venom":
			if not struck and clock > 0.1:
				struck = true
				var b := Orb.new()
				b.arc(chain[5].global_transform * Vector3(0, 0, -0.5), target.global_position + target.velocity * 0.45, 1.0, dmg * 0.8, 2.7, k.glow, target)
				get_parent().add_child(b)
				Sfx.at("spit", global_position, -2, 1.3)
			if clock > 0.5:
				wait(1.4, 2.4)
		"sting":
			if not struck and clock > 0.1:
				struck = true
				var p := global_position + fw * 2.7 * size
				Fx.sparks(World.me.on(p.x, p.z) + Vector3.UP * 0.2, k.glow, 12, 6, 0.07, 0.5)
				Vfx.impact(soil, World.me.on(p.x, p.z), Vector3.UP, 1.2)
				near_hit(3.5, 1.1, 0.5, 9.0)
			if clock > 0.6:
				wait(0.7, 1.5)
			return fw * 6 if clock < 0.18 else Vector3.ZERO
		"pinch":
			if not struck and clock > 0.12:
				struck = true
				near_hit(3.0, 1.0, 0.35, 11.0)
				Sfx.at("crack", global_position, -8, 1.4)
			if clock > 0.6:
				wait(0.7, 1.4)
			return fw * 9 if clock < 0.22 else Vector3.ZERO
		"rush":
			if not struck and gap < 2.0 * size and absf(_to.y) < 2.4:
				struck = true
				target.hit(dmg, global_position, 14, Player.hot(k.glow))
				Fx.jolt(0.4)
				Vfx.impact("gelo" if kind == "carneiro" else soil, target.global_position + Vector3.UP, fw, 1.4)
			if fmod(clock, 0.08) < d:
				Vfx.impact("gelo" if kind == "carneiro" else soil, World.me.on(global_position.x, global_position.z), Vector3.UP - fw * 0.5, 0.9)
			if clock > 1.05 or is_on_wall() and clock > 0.2:
				if is_on_wall():
					World.me.wreck(global_position + fw * 1.4 * size, 1.4, 90 * size)
					Sfx.at("stomp", global_position, -8, 1.2)
				wait(1.0, 2.0)
			return fw * (18.0 if kind == "javali" else 16.0)
		"leap":
			if clock < d * 1.5:
				velocity.y = 6.2
				velocity.x = fw.x * 13
				velocity.z = fw.z * 13
				Vfx.impact(soil, World.me.on(global_position.x, global_position.z), Vector3.UP, 1.0)
			if not struck and gap < 1.7 * size and absf(_to.y) < 2.2:
				struck = true
				target.hit(dmg, global_position, 4.0, Player.hot(k.glow))
			if clock > 0.3 and is_on_floor() or clock > 1.2:
				wait(0.6, 1.5)
			return fw * 13
		"spikes":
			# Bate os cascos e uma fileira de gelo corre ate a presa.
			if not struck:
				struck = true
				Sfx.at("stomp", global_position, 0, 1.2)
				Fx.jolt(0.4, global_position)
			if count < 7 and clock > 0.06 * count:
				var p := global_position + fw * (1.8 + count * 1.35)
				p = World.me.on(p.x, p.z)
				Ice.grow(get_parent(), p, 0.9 + count * 0.09, fw)
				var got := false
				for t: Player in prey():
					if Vector2(t.global_position.x - p.x, t.global_position.z - p.z).length() < 1.6 and t.global_position.y - p.y < 1.9 and beat_t <= 0:
						t.hit(dmg, p, 9, Player.hot(k.glow))
						got = true
				if got:
					beat_t = 1.0
				count += 1
			beat_t -= d
			if clock > 0.95:
				beat_t = 0
				wait(1.0, 1.9)
		"lob":
			if count < 4 and clock > 0.1 + count * 0.14:
				var b := Orb.new()
				var off := Vector3(randf_range(-1, 1), 0, randf_range(-1, 1)) * (2.2 + count)
				b.fire = 2.2
				var from := rig.body.global_transform * Vector3(0, 0.75, -0.1)
				b.arc(from, target.global_position + target.velocity * 0.6 + off * float(count > 0), 1.3, dmg * 0.7, 2.4, k.glow, target)
				get_parent().add_child(b)
				Fx.flash(from, k.glow, 0.9, 0.15)
				Fx.sparks(from, k.glow, 10, 7, 0.07, 0.7, Vector3.UP, 35)
				Sfx.at("spit", global_position, 0, 0.6)
				rig.bob_v -= 2.4
				count += 1
			if clock > 1.0:
				wait(1.8, 3.0)
		"shot":
			# Bala de agua reta, com coice.
			if not struck and clock > 0.05:
				struck = true
				var from := rig.body.global_transform * Vector3(0, 0.84, 1.0)
				var aim := (target.global_position + Vector3.UP * 0.8 + target.velocity * gap / 34 - from).normalized()
				var b := Orb.new()
				b.straight(from, aim * 32, dmg, k.glow, target)
				b.r = 0.55
				get_parent().add_child(b)
				Fx.flash(from, k.glow, 1.4, 0.15)
				Fx.sparks(from, Color(0.7, 0.95, 1), 14, 11, 0.09, 0.5, aim, 25)
				Sfx.at("splash", global_position, 4, 0.8)
				rig.bob_v -= 2.6
				push = -fw * 6
			if clock > 0.7:
				wait(1.5, 2.6)
		"punch", "burst":
			# Um-dois mais rapido que uma bala: a agua ferve na ponta da clava e o estalo empurra.
			var dash := 0.26 if move_id == "burst" else 0.10
			for i in 2:
				if count == i and clock > dash * 0.8 + i * 0.20:
					count += 1
					var p := rig.body.global_transform * Vector3(-0.1 if i == 0 else 0.1, 0.02, 1.35)
					near_hit(3.0 + 0.9 * i, 0.8 + 0.2 * i, 0.25, 11.0 + 9.0 * i)
					Mach.blow(get_parent(), p, fw, size * (1.0 + 0.35 * i), k.glow)
					Sfx.at("soco", p, 5, 1.45 - 0.2 * i)
					Sfx.at("boom", p, 0, 1.75 - 0.25 * i)
					Sfx.at("crack", p, 2, 1.5)
					Fx.jolt(0.45 + 0.2 * i, p)
			if clock > 0.8:
				wait(0.7, 1.5)
			return fw * (28.0 if move_id == "burst" else 9.0) if clock < dash else (fw * 3 if clock < 0.35 else Vector3.ZERO)
		"slash", "flit":
			var lunge := 0.24 if move_id == "flit" else 0.14
			for i in 2:
				if count == i and clock > lunge * 0.6 + i * 0.26:
					count += 1
					near_hit(3.1, 0.85, 0.25, 6.0)
					var x := -1.0 if i == 0 else 1.0
					var p := global_position + Vector3.UP * 1.3 * size + fw * 1.5 * size
					var rt := fw.cross(Vector3.UP)
					Fx.beam(p + rt * x * 1.3 + Vector3.UP * 0.8, p - rt * x * 1.1 - Vector3.UP * 0.7, k.glow, 0.09, 0.16)
					Sfx.at("dash", global_position, -8, 1.7)
			if clock > 0.75:
				wait(0.6, 1.4)
			return fw * (30.0 if move_id == "flit" else 11.0) if clock < lunge else (fw * 4 if clock < 0.4 else Vector3.ZERO)
	return Vector3.ZERO


var course := Vector3.ZERO
var lap_t := randf() * 20


func whale(d: float, to: Vector3, gap: float) -> Vector3:
	## O Leviata nunca para: nada em voltas largas, sobe e desce, muda de lado e ataca sem perder o embalo.
	var out := (global_position - target.global_position) * Vector3(1, 0, 1)
	var far := maxf(out.length(), 0.1)
	out /= far
	if course == Vector3.ZERO:
		course = Vector3.UP.cross(out) * side
	lap_t += d
	var fast: float = k.speed
	var turn_ := 1.7
	var low := maxf(World.me.h(global_position.x, global_position.z), World.me.level(global_position)) + 3.5
	var high: float = maxf(target.global_position.y + k.fly + sin(lap_t * 0.9) * 5.0, low)
	var ring_ := 19.0 + sin(lap_t * 0.43) * 7.0
	var want := Vector3.UP.cross(out) * side + out * clampf((ring_ - far) * 0.14, -1.3, 1.0)
	want.y = clampf((high - global_position.y) * 0.14, -0.7, 0.7)
	match state:
		"spawn", "stagger":
			if clock > (0.8 if state == "spawn" else 0.4):
				go("chase")
			fast *= 0.6
		"chase":
			if randf() < d * 0.07:
				side = -side
			if rest <= 0 and target.alive and gap < k.reach and sees():
				pick(gap, 0)
		"wind":
			if move_id == "dive":
				# Sobe em curva mirando a presa, boca aberta.
				want = -out * 0.7 + Vector3.UP * 0.75 + want * 0.4
				turn_ = 2.6
			if clock > {dive = 0.75, bombs = 0.45, spray = 0.4}.get(move_id, 0.5):
				count = 0
				go("hit")
				Sfx.at("growl", global_position, 3, 0.55)
		"hit":
			match move_id:
				"dive":
					want = target.global_position + Vector3.UP + target.velocity * 0.25 - global_position
					fast = 31
					turn_ = 5.0 if clock < 0.75 else 0.7
					if not struck and global_position.distance_to(target.global_position + Vector3.UP) < 1.6 * size:
						struck = true
						target.hit(dmg * 1.25, global_position, 13, Player.hot(k.glow))
						Fx.sparks(global_position, k.glow, 26, 11)
						Fx.jolt(0.6, global_position)
					if fmod(clock, 0.05) < d:
						Vfx.puff(global_position - course * 2.0, -course * 3 + Vector3.UP, 0.6, 1.6, 0.5, Color.WHITE, true)
					var deep := global_position.y < World.me.h(global_position.x, global_position.z) + 0.8 * size
					if clock > 1.5 or struck or deep or is_on_wall():
						if deep:
							var g := World.me.on(global_position.x, global_position.z)
							Vfx.impact(World.me.biome.soil, g, Vector3.UP, 2.0)
							Fx.ring(g + Vector3.UP * 0.3, k.glow, 6, 0.5)
						# Sai rasgando para cima, sem parar.
						course = (course * Vector3(1, 0, 1)).normalized() * 0.8 + Vector3.UP * 0.75
						side = -side if randf() < 0.5 else side
						wait(0.9, 1.8)
				"bombs":
					# Passa por cima da presa soltando lava.
					want = (target.global_position + target.velocity * 0.4 + Vector3.UP * 9.0 - global_position) if clock < 0.8 else course * Vector3(1, 0, 1)
					fast = 21
					turn_ = 3.0
					if count < 8 and clock > 0.3 + count * 0.19:
						count += 1
						var b := Orb.new()
						b.fire = 1.6
						b.arc(global_position - Vector3.UP * 0.8, global_position + course * Vector3(1, 0, 1) * 5, 0.9, dmg * 0.75, 2.6, k.glow, target)
						get_parent().add_child(b)
						Sfx.at("spit", global_position, -4, 0.7)
					if clock > 1.9:
						wait(0.9, 1.8)
				"spray":
					# Continua dando a volta enquanto cospe uma rajada na frente da presa.
					fast *= 1.15
					if count < 7 and clock > count * 0.13:
						count += 1
						var from := muzzle_()
						var aim := (target.global_position + Vector3.UP * 0.8 + target.velocity * (gap / 30.0) * randf_range(0.5, 1.2) - from).normalized()
						var b := Orb.new()
						b.straight(from, aim * 26, dmg * 0.55, k.glow, target)
						b.r = 0.5
						get_parent().add_child(b)
						Fx.flash(from, k.glow, 1.4, 0.1)
						Sfx.at("spit", from, -3, 1.0)
					if clock > 1.2:
						wait(0.8, 1.7)
	if global_position.y < low and not (state == "hit" and move_id == "dive"):
		want.y = maxf(want.y, 0.8)
	course = course.slerp(want.normalized(), 1 - exp(-turn_ * d)).normalized() if course.normalized().dot(want.normalized()) > -0.98 else (course + Vector3.UP.cross(course) * 0.2).normalized()
	var flat := course * Vector3(1, 0, 1)
	if flat.length() > 0.15:
		face(flat.normalized(), d, 7)
	return course * fast


func muzzle_() -> Vector3:
	return rig.global_transform * (rig.body.transform * Vector3(0, 0, 1.75))


func fly(d: float, to: Vector3, gap: float, dir: Vector3) -> Vector3:
	if kind == "leviata" and not (demo and state == "chase"):
		return whale(d, to, gap)
	phase += d * 0.5 * side
	var orbit: float = {gaviao = 15.0, medusa = 10.0, arraia = 17.0, leviata = 24.0}.get(kind, 12.0)
	var goal: Vector3 = target.global_position + Vector3(cos(phase), 0, sin(phase)) * orbit + Vector3.UP * k.fly
	goal.y = maxf(goal.y, World.me.h(global_position.x, global_position.z) + 2.5)
	var move: Vector3 = (goal - global_position).limit_length(1) * k.speed
	if demo and state == "chase":
		return puppet(d)
	match state:
		"spawn":
			if clock > 0.8:
				go("chase")
		"stagger":
			move = Vector3.DOWN * 2
			if clock > 0.4:
				go("chase")
		"chase":
			if rest <= 0 and target.alive and gap < k.reach and sees():
				pick(gap, 0)
		"wind":
			face(dir, d, 9)
			match move_id:
				"dive": move = Vector3.UP * 5 - dir * 3
				"pulse":
					move = to.limit_length(1) * 2
					if clock < d * 1.5:
						Fx.zone(World.me.on(global_position.x, global_position.z), 5.2, 0.85, k.glow)
				_: move *= 0.3
			if clock > {dive = 0.6, pulse = 0.85, shards = 0.5, bombs = 0.4}.get(move_id, 0.5):
				count = 0
				goal_at = target.global_position + target.velocity * 0.35 + Vector3.UP * 1.0
				charge_dir = (goal_at - global_position).normalized()
				go("hit")
				if move_id == "dive":
					Sfx.at("alien", global_position, 0, 2.1)
		"hit":
			match move_id:
				"dive":
					move = charge_dir * 27
					face(Vector3(charge_dir.x, 0, charge_dir.z).normalized(), d, 14)
					if not struck and global_position.distance_to(target.global_position + Vector3.UP) < 1.7 * size:
						struck = true
						target.hit(dmg, global_position, 9, Player.hot(k.glow))
						Fx.sparks(global_position, k.glow, 10, 6)
					if clock > 1.2 or struck or global_position.y < World.me.h(global_position.x, global_position.z) + 1.0 * size or is_on_wall():
						if is_on_floor() or not struck:
							Vfx.impact(World.me.biome.soil, World.me.on(global_position.x, global_position.z), Vector3.UP, 1.2)
						velocity = Vector3(charge_dir.x * 12, 9, charge_dir.z * 12)
						wait(1.6, 3.0)
				"bombs":
					var v := Vector3(charge_dir.x, 0, charge_dir.z).normalized()
					move = v * 17 + Vector3.UP * (target.global_position.y + k.fly - global_position.y)
					face(v, d, 9)
					if count < 5 and clock > 0.25 + count * 0.22:
						count += 1
						var b := Orb.new()
						b.fire = 1.4
						b.arc(global_position - Vector3.UP * 0.4, global_position + v * 5, 0.9, dmg * 0.75, 2.3, k.glow, target)
						get_parent().add_child(b)
						Sfx.at("spit", global_position, -4, 0.8)
					if clock > 1.6:
						wait(1.6, 2.8)
				"shards":
					move *= 0.2
					face(dir, d, 9)
					if not struck and clock > 0.08:
						struck = true
						var aim := (target.global_position + Vector3.UP + target.velocity * gap / 40 - global_position).normalized()
						for i in 5:
							var b := Orb.new()
							b.straight(global_position + aim * 0.6, aim.rotated(Vector3.UP, (i - 2) * 0.13) * 19, dmg * 0.7, k.glow, target)
							get_parent().add_child(b)
						Sfx.at("spit", global_position, -4, 1.9)
					if clock > 0.5:
						wait(1.7, 3.0)
				"pulse":
					move = Vector3.UP
					if not struck:
						struck = true
						var p := World.me.on(global_position.x, global_position.z)
						Fx.ring(p + Vector3.UP * 0.3, k.glow, 5.4, 0.5)
						Vfx.burst("gelo", p, 1.6, 18, 8)
						Sfx.at("crack", p, -4, 1.4)
						for t: Player in prey():
							if Vector2(t.global_position.x - p.x, t.global_position.z - p.z).length() < 5.4 and absf(t.global_position.y - p.y) < 4:
								t.hit(dmg * 1.2, global_position, 8, Player.hot(k.glow))
					if clock > 0.5:
						wait(1.8, 3.2)
	if state in ["chase", "spawn"]:
		var v := Vector3(velocity.x, 0, velocity.z)
		if kind == "medusa":
			face(dir, d, 2)
		elif v.length() > 1:
			face(v.normalized(), d, 5)
	return move


func arms(d: float) -> void:
	var wind := state == "wind"
	var blow := state == "hit"
	var t := rig.time
	open_ = lerpf(open_, 1.0 if wind else 0.0, 1 - exp(-(10 if wind else 22) * d))
	match kind:
		"leviata":
			swim(d, wind, blow)
		"crocodilo", "tubarinho":
			rig.tilt = lerpf(rig.tilt, 0.24 if (wind or blow) and move_id == "rush" else 0.0, 1 - exp(-12 * d))
			rig.rotation.y = yaw + spin
			var sweep := 1.0 if move_id == "tail" and (wind or blow) else 0.0
			for i in 3:
				chain[i].rotation.y = lerpf(chain[i].rotation.y, sin(t * 2.2 - i * 0.9) * (0.13 + 0.16 * rig.going) + sweep * (0.45 if wind else -0.35), 1 - exp(-10 * d))
				chain[i].rotation.x = -0.05 - 0.02 * i + open_ * 0.08
			rig.crouch = lerpf(rig.crouch, 0.3 if wind else 0.0, 1 - exp(-14 * d))
			rig.jaw = lerpf(rig.jaw, 1.25 if (wind or blow and clock < 0.12) and move_id == "bite" else 0.05, 1 - exp(-(9 if wind else 30) * d))
		"hipopotamo":
			var gape := (wind or blow and clock < (0.13 if move_id == "chomp" else 0.7))
			rig.jaw = lerpf(rig.jaw, 1.5 if gape else 0.0, 1 - exp(-(7 if wind else 26) * d))
			var air := blow and move_id == "flop"
			var flat := state == "down" and clock < DOWN - 0.5
			rig.rear = lerpf(rig.rear, 0.55 if air else 0.32 if wind else 0.0, 1 - exp(-8 * d))
			rig.curl = lerpf(rig.curl, 0.55 if flat else 0.35 if air else 0.0, 1 - exp(-(16 if flat else 7) * d))
			if rig.curl < 0.02:
				rig.curl = 0.0
		"javali", "carneiro":
			rig.tilt = lerpf(rig.tilt, 0.24 if (wind or blow) and move_id == "rush" else 0.0, 1 - exp(-12 * d))
			rig.rear = lerpf(rig.rear, 0.85 if wind and move_id == "spikes" else 0.0, 1 - exp(-(7 if wind else 20) * d))
			if wind and move_id == "spikes":
				for g in rig.legs.slice(2):
					g.t = minf(g.t, 0.5)
		"lobo":
			var w := rig.cycle * TAU
			var g := rig.going
			rump.rotation.x = -sin(w + 0.2) * 0.3 * g + sin(t * 3.0) * 0.025 * (1 - g)
			rump.rotation.y = sin(t * 2.6) * 0.09 * (1 - g)
			rig.crouch = lerpf(rig.crouch, 0.6 if wind else 0.0, 1 - exp(-16 * d))
			rig.rear = lerpf(rig.rear, 0.5 if blow and clock < 0.25 else 0.0, 1 - exp(-18 * d))
			rig.head.position = Vector3(0, 0.36 - (0.14 if wind else 0.0) - sin(w + 1.4) * 0.05 * g, 0.88)
			beat_t -= d
			if beat_t <= 0 and rig.going > 0.5:
				beat_t = 0.12
				Vfx.puff(rig.body.global_position + Vector3.UP * 0.2, Vector3.UP * 0.3 + velocity * 0.7, 0.05, 0.16, 0.4, Color(0.8, 0.94, 1), false, 1.0, 0.35)
		"escorpiao":
			var hit_ := blow and clock < 0.3 and move_id == "sting"
			var bend := [0.75, 0.55, 0.5, 0.48, 0.5, 0.55]
			var arm := [0.45, 0.6, 0.6, 0.6, 0.62, 0.35]
			var lash := [1.75, 0.5, 0.25, 0.12, 0.1, 0.35]
			for i in 6:
				var a: float = arm[i] if wind else (lash[i] if hit_ else bend[i])
				chain[i].rotation.x = lerpf(chain[i].rotation.x, a + sin(t * 2 + i * 0.7) * 0.04, 1 - exp(-(38 if hit_ else 9) * d))
				chain[i].rotation.y = sin(t * 1.4 + i * 0.5) * 0.05
			claws(d, 0.62, 0.12, 1.02, wind, blow and move_id == "sting")
		"ermitao":
			claws(d, 0.8, 0.2, 0.95, wind and move_id == "pinch", blow and move_id == "pinch")
			rig.rear = lerpf(rig.rear, 0.18 if wind and move_id == "shot" else 0.0, 1 - exp(-9 * d))
			if wind and move_id == "shot" and randf() < d * 40:
				Fx.sparks(rig.body.global_transform * Vector3(0, 0.84, 1.0), k.glow, 2, 3, 0.05, 0.3)
		"caranguejo":
			claws(d, 0.8, 0.2, 0.95, wind and move_id == "pinch", blow and move_id == "pinch")
			rig.crouch = lerpf(rig.crouch, 0.35 if wind and move_id == "lob" else 0.0, 1 - exp(-9 * d))
			if wind and move_id == "lob" and randf() < d * 40:
				Fx.sparks(rig.body.global_transform * Vector3(0, 0.7, -0.1), k.glow, 2, 4, 0.05, 0.6, Vector3.UP, 25)
			elif randf() < d * 3:
				Vfx.puff(rig.body.global_transform * Vector3(0, 0.75, -0.1), Vector3.UP * 1.1, 0.08, 0.32, 1.2, Color(0.32, 0.26, 0.28), false, 0.6, 0.6)
		"tamarutaca":
			for i in 2:
				var g := rig.legs[6 + i]
				var x := -1.0 if i == 0 else 1.0
				var t0 := (0.26 if move_id == "burst" else 0.10) * 0.8 + i * 0.20
				var hit_ := blow and clock > t0 - 0.05 and clock < t0 + 0.09
				g.rate = 60.0 if hit_ else 12.0
				# Guarda fechada junto do peito; recolhe para carregar e dispara reto.
				g.goal = Vector3(x * 0.07, 0.04, 1.22) if hit_ else (Vector3(x * 0.27, 0.10, 0.50) if wind or blow and clock < t0 else Vector3(x * 0.21, -0.05 + sin(t * 3 + i * PI) * 0.02, 0.72))
				blades[i].rotation.x = lerpf(blades[i].rotation.x, 0.0 if hit_ else (-1.9 if wind else -1.25), 1 - exp(-(70 if hit_ else 12) * d))
			for i in 4:
				chain[i].rotation.x = lerpf(chain[i].rotation.x, (0.34 if move_id == "burst" and wind else 0.06) + sin(t * 2.2 - i * 0.7) * 0.05, 1 - exp(-(26 if blow else 8) * d))
				chain[i].rotation.y = sin(t * 1.7 - i * 0.6) * 0.05 * (1 + rig.going)
			rig.head.rotation.z = sin(t * 1.3) * 0.12
			rig.rear = lerpf(rig.rear, 0.34 if wind else (0.12 if state == "chase" else 0.0), 1 - exp(-12 * d))
		"louva":
			for i in 2:
				var g := rig.legs[4 + i]
				var x := -1.0 if i == 0 else 1.0
				var cut := blow and clock > i * 0.26 and clock < 0.24 + i * 0.26
				g.rate = 26.0 if cut else 11.0
				g.goal = Vector3(x * 0.1, 0.35, 1.25) if cut else (Vector3(x * 0.42, 1.25, 0.72) if wind or blow and i == 1 and clock < 0.26 else Vector3(x * 0.2, 0.72 + sin(t * 2.4 + i) * 0.03, 0.86))
				blades[i].rotation.x = lerpf(blades[i].rotation.x, -2.7 if cut else (-1.5 if wind else -0.25), 1 - exp(-(34 if cut else 12) * d))
			rig.rear = lerpf(rig.rear, 0.3 if wind else 0.0, 1 - exp(-12 * d))
			rig.body.rotation.z += sin(t * 1.6) * 0.03
		"gaviao":
			rig.rotation.x = lerpf(rig.rotation.x, 0.75 if blow else (-0.35 if wind else 0.0), 1 - exp(-10 * d))
			if blow:
				phase_w = lerpf(phase_w, snappedf(phase_w, TAU) + 1.2, 1 - exp(-12 * d))
		"arraia":
			phase_w -= d * 4.5
			if randf() < d * 14:
				Fx.sparks(global_position + Vector3(randf_range(-1, 1), -0.1, randf_range(-1, 1)), k.glow, 1, 1.2, 0.05, 0.8, Vector3.DOWN, 60, -2)
		"medusa":
			rig.rotation.z = clampf(-velocity.x * 0.02, -0.25, 0.25)
			rig.rotation.x = clampf(velocity.z * 0.02, -0.25, 0.25)
			beat_t += d * (2.4 + 5.0 * open_)
			var p := sin(beat_t)
			rig.body.scale = Vector3(1 + p * 0.07 + open_ * 0.18, 1 - p * 0.08 - open_ * 0.12, 1 + p * 0.07 + open_ * 0.18)
			rig.body.position.y = -p * 0.06
			for q in tents:
				var a: float = q[2]
				var s := sin(beat_t - 0.9 + a * 0.4) * 0.22 + 0.12 + open_ * 0.7
				(q[0] as Node3D).rotation = Vector3(-sin(a) * s, 0, cos(a) * s)
				var s2 := sin(beat_t - 1.9 + a * 0.4) * 0.35
				(q[1] as Node3D).rotation = Vector3(-sin(a) * s2, 0, cos(a) * s2)


var swim_yaw := 0.0
var swim_bend := 0.0
var swim_t := randf() * TAU


func swim(d: float, wind: bool, blow: bool) -> void:
	## Nado pesado no ar: cauda ondula na vertical, nadadeiras remam.
	var t := rig.time * (2.4 if blow else 1.5)
	var up := clampf(velocity.y * 0.05, -0.6, 0.6)
	rig.rotation.x = lerpf(rig.rotation.x, -up * (1.4 if blow and move_id == "dive" else 0.8), 1 - exp(-5 * d))
	rig.body.position.y = sin(t) * 0.12
	var go := clampf(velocity.length() / 14.0, 0.25, 1.3)
	var turn := wrapf(yaw - swim_yaw, -PI, PI) / maxf(d, 0.001)
	swim_yaw = yaw
	swim_bend = lerpf(swim_bend, clampf(turn * 0.35, -0.5, 0.5), 1 - exp(-3 * d))
	swim_t += d * (2.6 + 3.4 * go)
	# O corpo inteiro serpenteia: a cabeca mexe pouco, a cauda muito.
	rig.body.rotation.y = sin(swim_t + 0.5) * 0.07 * go
	rig.body.rotation.z = lerpf(rig.body.rotation.z, -swim_bend * 0.7, 1 - exp(-3 * d))
	for i in 4:
		chain[i].rotation.y = sin(swim_t - 0.7 - i * 0.85) * (0.10 + 0.085 * i) * (0.5 + 0.6 * go) - swim_bend * (0.35 + 0.1 * i)
		chain[i].rotation.x = lerpf(chain[i].rotation.x, up * 0.22, 1 - exp(-4 * d))
	for i in 4:
		var x := 1.0 if i % 2 == 0 else -1.0
		blades[i].rotation = Vector3(0, x * 0.12 * cos(t - i * 0.4), x * (sin(t * 0.8 + 0.5 - (i / 2) * 1.1) * 0.16 - 0.16 - swim_bend * x * 0.5))
	rig.jaw_n.rotation.x = lerpf(rig.jaw_n.rotation.x, 0.95 if wind or blow else 0.22 + 0.1 * sin(t * 0.7), 1 - exp(-8 * d))
	beat_t -= d
	if beat_t <= 0:
		beat_t = 0.11
		var s := rig.global_transform * rig.body.transform
		Vfx.puff(s * Vector3([-0.33, 0.33].pick_random(), 1.2, [0.2, -0.24, -0.68].pick_random()), Vector3.UP * 1.6 - velocity * 0.1, 0.12, 0.55, 1.0, Color(0.24, 0.24, 0.27), false, 0.7, 0.7)
		if wind or blow:
			Fx.sparks(s * Vector3(0, -0.2, 1.7), k.glow, 3, 5, 0.08, 0.6)


func claws(d: float, x0: float, y0: float, z0: float, wind: bool, blow: bool) -> void:
	for i in 2:
		var g := rig.legs[6 + i]
		var x := -1.0 if i == 0 else 1.0
		g.rate = 24.0 if blow else 10.0
		var idle := Vector3(x * x0, y0 + sin(rig.time * 2.1 + i * 1.7) * 0.05, z0)
		g.goal = Vector3(x * 0.16, y0, z0 + 0.45) if blow and clock < 0.3 else (Vector3(x * (x0 + 0.18), y0 + 0.32, z0 - 0.15) if wind else idle)
		var a := 0.55 if wind else (0.0 if blow else 0.16 + 0.12 * maxf(sin(rig.time * 5 + i * 2), 0))
		thumbs[i].rotation.y = lerpf(thumbs[i].rotation.y, -a, 1 - exp(-(30 if blow else 10) * d))

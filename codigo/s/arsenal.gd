class_name Arsenal
extends Node3D
## O que os pontos e equipamentos fazem em jogo. Um por jogador; no boneco de outro PC so desenha.

const AZUL := Color(0.20, 0.62, 1.0)
const GELO := Color(0.70, 0.92, 1.0)
const ROXO := Color(0.62, 0.30, 1.0)
const SANGUE := Color(0.95, 0.05, 0.05)
var p: Player
var on := {}                 # id -> verdadeiro
var pts := {}
# Somas prontas, lidas pelo jogador a todo instante.
var haste := 0.0
var hop := 0.0
var guard := 0.0
var run := 0.0
var edge := 0.0
var cure := 0.0
var luck := 1.0
var pace_k := 1.0
var hits_k := 1.0
var boom := 1.0              # dano das explosoes
var boom_area := 1.0
var guard_k := 1.0           # escudo total
var waits0 := {}
var zoom := 1.0              # escala do golpe
var clock := 0.0
var sent := 0.0
var world_ := 0

var shots: Array[Dictionary] = []   # plasma e misseis
var waves: Array[Dictionary] = []   # tapa e lua crescente
var lava: Array[Dictionary] = []
var hits_ := []              # quem o Arpao acertou agora
var turn_ := 0
var floaty := false          # descendo devagar das botas
var ghost_t := 0.0           # dash omega em andamento
var ghost_v := Vector3.ZERO
var ghost_n := 0.0
var melt_ := 0.0
var rose := false            # ja levantou neste mundo
var rise_t := -1.0
var t := {sol = 0.0, scan = 6.0, seen = 0.0, drone = 0.0, campo = 3.0, aura = 0.0, chuva = 5.0, vulcao = 0.0, cura = 0.0, corvo = 0.0, eclipse = 8.0, pinga = 0.0, nevoa = 0.0, chama = 0.0}
var marked := []
var pal := []                # corpos que voam em volta
var glow: OmniLight3D
var dog: Cao
var worn_ := []
var own := false             # dano que nao vem da espada
var mais: Mutagen            # equipamentos do nivel 60 ao 100


func _init(who: Player) -> void:
	p = who
	mais = Mutagen.new(self)
	add_child(mais)
	top_level = true
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF


func has(id: String) -> bool:
	return id in on


func up(a: String) -> float:
	return pts.get(a, 0) * Equipa.soma(Elenco.who(p), a)


# ------------------------------------------------------------------ Vestir

func wear(a: Dictionary) -> void:
	if waits0.is_empty():
		waits0 = p.waits.duplicate()
		p.born_hp = p.max_hp
	var was := (p.born_hp + up("vida")) * p.life_k
	strip()
	pts = a.pts
	var old := on
	on = {}
	for s in a.eq:
		on[a.eq[s]] = true
	if old != on:
		mais.wear()
	haste = pts.get("golpes", 0) * Equipa.soma(Elenco.who(p), "golpes") / Equipa.base(Elenco.who(p)).golpes
	hop = up("salto")
	guard = up("escudo") + (150.0 if has("casca") else 0.0) + (40.0 if has("prata") else 0.0) + (50.0 if has("blindagem") else 0.0)
	run = up("corrida")
	edge = up("dano")
	cure = up("cura")
	luck = 1.33 if has("dourada") else 1.0
	pace_k = 0.92 if has("prata") else 1.0
	boom = 2.0 if has("vulcao") else (1.7 if has("bombas") else 1.0)
	boom_area = 1.3 if has("bombas") else 1.0
	guard_k = 1.25 if has("blindagem") else 1.0
	hits_k = 1.0
	for q in [["verde", 0.8], ["branca", 2.2], ["dourada", 0.8], ["sangria", 0.65], ["negra", 0.75]]:
		if has(q[0]):
			hits_k *= q[1]
	p.life_k = 1.0
	for q in [["verde", 1.5], ["sangria", 1.2], ["carrasco", 0.85]]:
		if has(q[0]):
			p.life_k *= q[1]
	p.waits.lance = maxf(waits0.lance + up("habil"), 0.4)
	p.waits.star = maxf(waits0.star + up("especial") - (10.0 if has("eterno") else 0.0), 6.0)
	if not p.remote:
		var gain := (p.born_hp + up("vida")) * p.life_k - was
		p.max_hp = maxf(p.max_hp + gain, 1)
		p.hp = clampf(p.hp + gain, 1, p.max_hp)
		p.shield = p.max_shield()
		Rede.tell("equipa", {pts = pts, eq = a.eq, nv = Equipa.nivel()})
	dress()


func strip() -> void:
	for id in worn_:
		p.hero.wear(id, 0)
	worn_.clear()
	for x in pal:
		if is_instance_valid(x):
			x.queue_free()
	pal.clear()
	if is_instance_valid(glow):
		glow.queue_free()
	if is_instance_valid(dog):
		dog.queue_free()
	for m in marked:
		if is_instance_valid(m):
			Marca.off(m)
	marked.clear()


func dress() -> void:
	## Poe as pecas no corpo de agora (o corpo e trocado quando a pessoa renasce).
	if not p.is_inside_tree():
		return
	strip()
	fit(p.hero, Elenco.who(p), on)
	mais.dress()
	for id in on:
		if Equipa.veste("eq_" + id):
			worn_.append("eq_" + id)
	if has("lamparina"):
		glow = OmniLight3D.new()
		glow.light_color = Color(1, 0.12, 0.08)
		glow.omni_range = 9
		glow.light_energy = 2.2
		add_child(glow)
	if has("cao") and p.get_parent():
		dog = Cao.new(p)
		p.get_parent().add_child.call_deferred(dog)
	if has("drone"):
		pal.append(Lib.item(self, "eq_drone"))
	if has("sol"):
		pal.append(sun())
	if has("corvos"):
		for i in 3:
			pal.append(crow())


static func fit(h: Hero, who: String, kit: Dictionary) -> void:
	## So a aparencia: serve no jogo, no menu e na estacao.
	for id in kit:
		h.wear("eq_" + id, 1)
	if h is Golem:
		(h as Golem).hue = 1 if "azul" in kit else (2 if "verde" in kit else (3 if "branca" in kit else (4 if "negra" in kit else 0)))
		(h as Golem).locked = "azul" in kit
		# Lava e brasa das pecas vestidas seguem a cor das chamas.
		for id in kit:
			for m: MeshInstance3D in h.worn.get("eq_" + id, []):
				m.set_instance_shader_parameter("hue", float((h as Golem).hue))
	elif h is Lua:
		var l := h as Lua
		var k := 1.0 if "dourada" in kit else (2.0 if "prata" in kit else (3.0 if "carrasco" in kit else (4.0 if "alva" in kit else 0.0)))
		l.skin.set_instance_shader_parameter("gild", k)
		if l.helm:
			l.helm.set_instance_shader_parameter("gild", k)
		l.gore = 1.0 if "sangria" in kit else 0.0
	else:
		for id in ["plasma", "chamas", "misseis"]:
			if h.parts.has("arma_" + id) and id not in kit:
				h.parts["arma_" + id].get_parent().queue_free()
				h.skins.erase(h.parts["arma_" + id])
				h.parts.erase("arma_" + id)
			if id in kit and not h.parts.has("arma_" + id):
				var b := BoneAttachment3D.new()
				h.skel.add_child(b)
				b.bone_name = "forearm.R"
				var m := Lib.item(b, "eq_" + id)
				var z := Violeta.AXIS.normalized()
				var x := z.cross(Vector3.RIGHT).normalized()
				m.transform = h.skel.get_bone_global_rest(h.skel.find_bone("forearm.R")).affine_inverse() * Transform3D(Basis(x, z.cross(x), z), Violeta.CORE)
				h.parts["arma_" + id] = m
				h.skins.append(m)


func sun() -> MeshInstance3D:
	var m := MeshInstance3D.new()
	var s := SphereMesh.new()
	s.radius = 0.24
	s.height = 0.48
	s.radial_segments = 32
	s.rings = 16
	m.mesh = s
	var c := ShaderMaterial.new()
	c.shader = load("res://shaders/sol.gdshader")
	c.set_shader_parameter("power", 0.55)
	var k := (p as Rex).g.hue if p is Rex else 0
	c.set_shader_parameter("hue", float(k))
	m.material_override = c
	m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var l := OmniLight3D.new()
	l.light_color = Golem.LUZ[k] if k else Color(1, 0.62, 0.25)
	l.omni_range = 6
	l.light_energy = 1.8
	m.add_child(l)
	add_child(m)
	return m


func crow() -> Node3D:
	var n := Node3D.new()
	add_child(n)
	Lib.item(n, "eq_corvo")
	for x in [1.0, -1.0]:
		var w := Node3D.new()
		n.add_child(w)
		w.name = "asa%d" % x
		var m := Lib.item(w, "eq_corvo_asa")
		m.scale.x = x
	n.set_meta("fase", randf() * TAU)
	n.set_meta("bote", 0.0)
	return n


# ------------------------------------------------------------------ Contas que o jogador pede

func regen_k() -> float:
	return 2.0 if has("prata") else 1.0


func blow(e: Foe) -> float:
	return hits_k * (2.0 if has("carrasco") and e.hp < e.full * 0.3 else 1.0) * mais.might(e)


func soften() -> float:
	return (0.7 if has("nevoa") and p.sprinting else 1.0) * (2.0 if has("branca") else 1.0) * mais.soften()


func brace() -> float:
	## Fivelas e casca de obsidiana cortam juntas, e juntas param em 60%.
	return maxf(Items.brace_of(p.n("fivela")) * (0.9 if has("casca") else 1.0), 0.4)


func dealt(e: Foe, x: float) -> void:
	mais.dealt(e, x)
	if p.by == "lance":
		hits_.append(e)
	if has("sangria") and not own and p is Crianca and (p as Crianca).ray_t < 0 and x > 0:
		p.mend(x)
		Fx.sparks(p.chest(), SANGUE, 5, 3, 0.05, 0.5, Vector3.UP, 90, 1)


func gun() -> bool:
	return has("plasma") or has("chamas") or has("misseis") or has("katana") or has("satelite2")


func still() -> bool:
	## Na estacao, no Explorador imortal e nas cenas nada disso ataca.
	return p.frozen or not p.alive or p.game != null and p.game.phase in ["lobby", "intro", "leave", "fim", "dead"]


func near(at: Vector3, far: float, skip := []) -> Foe:
	var best: Foe = null
	var d := far
	for f: Foe in get_tree().get_nodes_in_group("foe"):
		if f.dead or f in skip or f.friend >= 0 or f.spared():
			continue
		var x: float = f.closest(at).distance_to(at)
		if x < d:
			d = x
			best = f
	return best


func hurt(e: Foe, dmg: float, push: Vector3, at: Vector3, proc: float) -> void:
	own = true
	p.strike(e, dmg * mais.k(), push, at, proc)
	own = false


func blast(at: Vector3, r: float, dmg: float, push: float, proc := 0.0) -> void:
	own = true
	p.splash(at, r, dmg * mais.k(), push, proc)
	own = false


# ------------------------------------------------------------------ 2B: armas

func fire() -> bool:
	## Verdadeiro quando um equipamento cuidou do tiro.
	if mais.fire():
		return true
	if not gun():
		return false
	p.aim_t = 0.9
	p.track()
	p.shots += 1
	p.primed = maxi(p.primed - 1, 0)
	p.hero.pose.aim = 1.0
	var a := p.chest()
	var dir := (p.aim_point() - a).normalized()
	var m := p.hero.muzzle_at()
	if p.ray(a, m, 1):
		m = a + dir * 0.4
	var rare := 1.5 if p.violet else 1.0
	if has("chamas"):
		p.fire_t = 0.12 / p.quick()
		flame(a, m, dir, 9.0 * rare * 0.12 / 0.15 * 1.5)
		return true
	if has("misseis"):
		p.fire_t = 0.52 / p.quick()
		shots.append({k = "missil", p = m, v = (dir + Vfx.around(Vector3.UP, 1.0) * 0.12).normalized() * 30.0, t = 0.0, dmg = 46.0 * rare, seen = [], jumps = 0, goal = null, aim = dir})
		p.hero.pose.recoil = 2.0
		p.kick += 0.012
		Fx.flash(m, Fx.EMBER, 0.4, 0.08)
		Sfx.at("lance", m, -6, 1.5)
		for i in 4:
			Vfx.puff(m, -dir * randf_range(2, 5) + Vfx.around(Vector3.UP, 1) * 0.6, 0.06, 0.4, 0.6, Color(0.8, 0.8, 0.82))
		return true
	p.fire_t = 0.15 / p.quick()
	var heavy := p.shots % 5 == 0
	dir = (dir + Vector3(randf_range(-1, 1), randf_range(-1, 1), randf_range(-1, 1)) * 0.006).normalized()
	shots.append({k = "plasma", p = m, v = dir * 180.0, t = 0.0, dmg = (26.0 if heavy else 12.0) * rare, seen = [], jumps = 3, goal = null, heavy = heavy, from = a, aim = dir})
	p.hero.pose.recoil = 1.7 if heavy else 1.0
	p.kick += 0.011 if heavy else 0.0045
	var c := ROXO if p.violet else AZUL
	Fx.flash(m, c, 0.36 if heavy else 0.22, 0.07)
	Fx.lamp(m, c, 5, 2.5, 0.08)
	Fx.jolt(0.16 if heavy else 0.07)
	Sfx.ui("heavy" if heavy else "shot", -9.0 if heavy else -10.0, 0.12)
	return true


func flame(a: Vector3, m: Vector3, dir: Vector3, dmg: float) -> void:
	const FAR := 9.5
	var h := p.ray(a, a + dir * FAR, 1)
	var far: float = a.distance_to(h.position) if h else FAR
	Fx.hue = 1
	for i in 5:
		var v := (dir + Vfx.around(Vector3.UP, 1.0) * 0.17).normalized()
		Vfx.puff(m + dir * randf_range(0.0, 0.5), v * randf_range(20, 27) * clampf(far / FAR, 0.35, 1.0) + p.velocity * 0.6, 0.07, randf_range(0.9, 1.6), randf_range(0.36, 0.52), Color.WHITE, true, 1.6, 3.0)
		if p.violet:
			Vfx.tinge()
	Fx.hue = 0
	if randf() < 0.5:
		Fx.lamp(m + dir * minf(3.0, far * 0.6), ROXO if p.violet else AZUL, 11, 4.0, 0.16)
	if h:
		World.me.thaw(h.position, 1.2)
		World.me.chop(h, dmg * p.brawn(), dir)
		if randf() < 0.2:
			Vfx.impact(p.surface(h), h.position, h.normal, 0.5)
	if is_instance_valid(Critters.me):
		Critters.me.harm_line(a, a + dir * far)
	for e: Foe in get_tree().get_nodes_in_group("foe"):
		if e.dead or e == p.carried:
			continue
		var q := e.closest(a + dir * clampf((e.mid() - a).dot(dir), 0.5, FAR))
		var v := q - a
		var x := v.length() - e.size * 0.5
		if x > FAR or v.normalized().dot(dir) < (0.80 if x > 1.6 else 0.2):
			continue
		if p.ray(a, q, 1):
			continue
		hurt(e, dmg, dir * 1.6, q, 0.6)
		if is_instance_valid(e) and not e.dead:
			e.burn = maxf(e.burn, 6 * p.power * p.fire_k())


func fly(d: float) -> void:
	## Plasma e misseis no ar.
	for i in range(shots.size() - 1, -1, -1):
		var s := shots[i]
		s.t += d
		if s.k == "missil":
			if not is_instance_valid(s.goal) or s.goal.dead:
				s.goal = null
				var best := 0.80
				for f: Foe in get_tree().get_nodes_in_group("foe"):
					if f.dead or f.friend >= 0 or f.spared():
						continue
					var w: Vector3 = f.mid() - s.p
					var k: float = w.normalized().dot((s.v as Vector3).normalized()) - w.length() * 0.003
					if w.length() < 70 and k > best:
						best = k
						s.goal = f
			var sp := minf(30.0 + s.t * 60, 62.0)
			var to: Vector3 = (s.goal.mid() - s.p).normalized() if s.goal else s.aim
			s.v = (s.v as Vector3).normalized().slerp(to, 1 - exp(-(3.0 + s.t * 9) * d)).normalized() * sp if absf((s.v as Vector3).normalized().dot(to)) < 0.9999 else to * sp
		elif is_instance_valid(s.goal) and not s.goal.dead:
			s.v = (s.goal.mid() - s.p).normalized() * 180.0
		var a: Vector3 = s.p
		var b: Vector3 = a + s.v * d
		var dir: Vector3 = (s.v as Vector3).normalized()
		var h := p.ray(a, b, 1 | 4)
		var gap := a.distance_to(h.position) if h else a.distance_to(b)
		var e: Foe = p.head_on(a, dir, gap)
		var skull: bool = e != null and e not in s.seen
		if not skull:
			e = h.collider if h and h.collider is Foe and h.collider not in s.seen else null
		if e == null and is_instance_valid(s.goal) and s.goal.closest(a).distance_to(a) < gap + 0.5:
			e = s.goal
		if e == null and h and h.collider is Foe:
			h = {}       # ja acertou esse: passa por ele
		var end: Vector3 = (e.head_at() if skull else (h.position if h else e.closest(a))) if e else (h.position if h else b)
		var c := ROXO if p.violet else AZUL
		if s.k == "plasma":
			Fx.beam(a, end, c, 0.13 if s.heavy else 0.08, 0.11)
			Fx.beam(a, end, GELO, 0.05 if s.heavy else 0.03, 0.09)
		else:
			Fx.lamp(a, Fx.EMBER, 5, 2, 0.08)
			Vfx.puff(a, -dir * 2, 0.07, 0.34, 0.5, Color(0.78, 0.78, 0.80), false, 1.5)
			Vfx.puff(a, -dir * 4, 0.10, 0.2, 0.16, Color.WHITE, true)
		s.p = end
		if e or h:
			if s.k == "missil":
				boom_(end, s.dmg)
				shots.remove_at(i)
				continue
			if e:
				if p.real() and s.seen.is_empty():
					Feats.shot(skull)
				hurt(e, s.dmg, dir * 1.5, end, 1.0)
				Fx.sparks(end, c, 7, 7, 0.06, 0.3, -dir, 70)
				if s.heavy:
					Fx.flash(end, c, 0.8, 0.12)
					blast(end, 2.6, 12, 4, 0.0)
				s.seen.append(e)
				s.jumps -= 1
				s.goal = near(end, 18.0, s.seen) if s.jumps > 0 else null
				if s.goal == null or p.ray(end, s.goal.mid(), 1):
					shots.remove_at(i)
				continue
			Fx.sparks(end, c, 6, 6, 0.06, 0.28, h.normal, 55)
			Vfx.impact(p.surface(h), end, h.normal, 1.5 if s.heavy else 0.8)
			World.me.thaw(end, 0.8)
			World.me.chop(h, s.dmg * p.brawn(), dir)
			shots.remove_at(i)
		elif s.t > (3.5 if s.k == "missil" else 1.3):
			if s.k == "missil":
				boom_(end, s.dmg)
			shots.remove_at(i)


func boom_(at: Vector3, dmg: float) -> void:
	Fx.boom(at, Fx.EMBER, 2.8)
	Vfx.flames(at, 1.0, 5, 4)
	Sfx.at("boom", at, -8, 1.5)
	blast(at, 3.4, dmg, 7, 0.8)


func lanced(_end: Vector3) -> void:
	## O Arpao pula para quem esta por perto.
	mais.lanced()
	var first := hits_.duplicate()
	hits_.clear()
	if not has("corrente") or first.is_empty():
		return
	var from: Foe = first[0]
	if not is_instance_valid(from):
		return
	var at := from.mid()
	var seen := first
	for i in 3:
		var f := near(at, 16.0, seen)
		if not f:
			return
		Fx.bolt(at, f.mid(), Fx.LIGHT)
		Fx.beam(at, f.mid(), Fx.LIGHT, 0.12, 0.3)
		Sfx.at("choque", f.mid(), -6, 1.2)
		seen.append(f)
		var next := f.mid()
		hurt(f, 39 * p.volt(), (at - next).normalized() * 9, next, 0.5)
		at = next


func twin(from: Vector3, dir: Vector3) -> void:
	get_tree().create_timer(0.32, false).timeout.connect(func():
		if not p.alive:
			return
		var s := Star.new()
		s.who = p
		s.force = 0.6
		s.radius = 8.0
		p.get_parent().add_child(s)
		s.global_position = from
		s.vel = (dir + Vector3.UP * 0.05).normalized() * 56
		Fx.flash(from, Fx.EMBER, 0.8, 0.12)
		Sfx.ui("starfire", -5, 0.03))


# ------------------------------------------------------------------ 2B: impulso

func dash() -> bool:
	## Botas: super salto no lugar do impulso.
	if not has("botas"):
		return false
	p.charges -= 1
	if p.cool.dash <= 0:
		p.cool.dash = p.waits.dash
	p.velocity.y = 24.0
	p.fall_v = 0
	p.coyote = 0
	floaty = true
	p.dip_v = -3.0
	p.jet(0.7)
	Sfx.ui("djump", -2)
	Sfx.ui("dash", -7)
	Fx.jolt(0.25)
	var low := p.global_position
	Fx.ring(low + Vector3.UP * 0.1, Fx.EMBER, 3.0, 0.4)
	Vfx.burst(World.me.biome.soil, low, 1.4, 8, 10)
	Fx.sparks(low + Vector3.UP * 0.3, Fx.EMBER, 40, 13, 0.1, 0.5, Vector3.DOWN, 35)
	return true


func drift(d: float) -> void:
	## Quedas suaves: botas e jetpack.
	mais.glide(d)
	if p.velocity.y >= 0 or p is Rex or p is Crianca:
		return
	if has("botas") and floaty and not p.cmd.hop:
		p.velocity.y = maxf(p.velocity.y, lerpf(p.velocity.y, -5.5, 1 - exp(-12 * d)))
		if randf() < d * 14:
			burn_feet()
	elif has("jato") and p.velocity.y < -7:
		var a := p.global_position + Vector3.UP * 0.2
		var far := clampf(-p.velocity.y * 0.34, 3.5, 11.0)
		if p.ray(a, a + Vector3.DOWN * far, 1):
			if melt_ <= 0:
				p.jet(0.45)
				Sfx.ui("djump", -10)
				melt_ = 0.5
			p.velocity.y = lerpf(p.velocity.y, -4.5, 1 - exp(-11 * d))
			p.fall_v = p.velocity.y
			burn_feet()


func burn_feet() -> void:
	for s in ["L", "R"]:
		var at := p.hero.foot_at(s)
		Vfx.puff(at, Vector3(randf_range(-0.5, 0.5), -5, randf_range(-0.5, 0.5)), 0.12, 0.05, 0.16, Color.WHITE, true, 0.5, 0.0)


func phase() -> void:
	## Dash Omega: o corpo some, atravessa a parede e volta inteiro do outro lado.
	var far := 6.45 * 1.35
	var a := p.global_position
	var best := a
	var shut := 0.0
	var q := PhysicsShapeQueryParameters3D.new()
	var c := CapsuleShape3D.new()
	c.radius = p.wide * 0.9
	c.height = p.tall - 0.45
	q.shape = c
	q.collision_mask = 1
	q.exclude = [p.get_rid()]
	var space := get_world_3d().direct_space_state
	for i in range(1, int(far / 0.25) + 1):
		var x := a + p.dash_dir * 0.25 * i
		var low := World.me.h(x.x, x.z)
		if low > x.y + 0.9 + 0.12 * i:
			break           # morro: terreno nao se atravessa
		x.y = maxf(x.y, low + 0.05)
		q.transform.origin = x + Vector3.UP * (p.tall / 2 + 0.24)
		if space.intersect_shape(q, 1).is_empty():
			best = x
			shut = 0
		else:
			shut += 0.25
			if shut > 3.6:
				break       # grande demais
	ghost_n = 0.30
	ghost_t = ghost_n
	ghost_v = (best - a) / ghost_n
	p.dash_t = ghost_n
	p.collision_mask = 0
	Sfx.at("desintegra", a, -4, 1.7)
	shards(a)


func shards(at: Vector3) -> void:
	for i in 14:
		Vfx.puff(at + Vector3(randf_range(-0.3, 0.3), randf_range(0.2, 1.8), randf_range(-0.3, 0.3)), p.dash_dir * randf_range(4, 16), 0.09, 0.02, randf_range(0.2, 0.4), Color(0.55, 0.92, 1.0), false, 1.5, 0.0)
	Fx.sparks(at + Vector3.UP, Fx.LIGHT, 30, 9, 0.06, 0.4, p.dash_dir, 60, -2)


func gliding(d: float) -> bool:
	if ghost_t <= 0:
		return false
	ghost_t -= d
	p.velocity = ghost_v
	p.trail_t -= d
	if p.trail_t <= 0:
		p.trail_t = 0.03
		shards(p.global_position)
	if ghost_t <= 0:
		p.collision_mask = 1
		p.velocity = p.dash_dir * 9
		var at := p.global_position + Vector3.UP
		Fx.boom(at, Fx.LIGHT, 3.6)
		Fx.ring(p.global_position + Vector3.UP * 0.2, Fx.LIGHT, 4.0, 0.35)
		Sfx.at("boom", at, -8, 1.7)
		Fx.jolt(0.4)
		blast(at, 4.2, p.base_hit * 1.5, 11, 0.5)
	return true


# ------------------------------------------------------------------ Rex

func slap() -> void:
	## Tapa Estelar: 0,6 s de tapa e uma onda de chamas.
	var r := p as Rex
	p.spend_lance(p.waits.lance)
	r.strike_in = -1
	p.fire_t = 0.6
	p.aim_t = 0.75
	p.track()
	r.g.swing(4, 1.0)
	Sfx.ui("soco", -5)
	get_tree().create_timer(0.27, false).timeout.connect(func():
		if not p.alive:
			return
		Fx.hue = r.g.hue
		var dir := (r.look() * Vector3(1, 0, 1)).normalized()
		Apex.heed(p, p.chest(), dir, 20.0)
		waves.append({k = "fogo", p = p.global_position + dir * 1.4, d = dir, t = 0.0, seen = [], y = p.global_position.y})
		Sfx.at("asa", p.chest(), 4, 0.7)
		Sfx.at("lanca_chamas", p.chest(), 0, 0.8)
		Sfx.at("martelo", p.chest(), -3, 1.4)
		p.kick += 0.03
		Fx.jolt(0.5)
		Fx.lamp(p.chest() + dir * 2, Fx.EMBER, 13, 7, 0.35)
		Fx.hue = 0)


func roll(d: float) -> void:
	for i in range(waves.size() - 1, -1, -1):
		var w := waves[i]
		w.t += d
		var fire := w.k == "fogo" as bool
		var span := 0.95 if fire else 0.85
		var speed := 25.0 if fire else 30.0
		w.p += w.d * speed * d
		var side: Vector3 = (w.d as Vector3).cross(Vector3.UP)
		var half: float = 1.5 + w.t * 3.6 if fire else 1.7
		var low := World.me.h(w.p.x, w.p.z)
		if absf(low - w.y) < 3.5 and not World.me is Estacao:
			w.y = lerpf(w.y, low, 1 - exp(-14 * d))
		w.p.y = w.y
		if fire:
			Fx.hue = (p as Rex).g.hue
			for j in 7:
				var o: Vector3 = w.p + side * lerpf(-half, half, (j + randf()) / 7.0) - w.d * randf() * 1.1
				Vfx.puff(o + Vector3.UP * 0.5, w.d * speed * 0.35 + Vector3.UP * randf_range(3, 7), 0.30, randf_range(0.8, 1.5), randf_range(0.28, 0.5), Color.WHITE, true, 1.6, 3.5)
				if p.violet:
					Vfx.tinge()
			if randf() < d * 14:
				Vfx.fire(w.p + side * randf_range(-half, half), 0.7, 1.4, 0)
			Fx.lamp(w.p + Vector3.UP, Fx.EMBER, 9, 4, 0.12)
			World.me.thaw(w.p, half)
			Fx.hue = 0
		else:
			crescent(w, side)
		for e: Foe in get_tree().get_nodes_in_group("foe"):
			if e in w.seen or e.dead:
				continue
			var o: Vector3 = e.closest(w.p + Vector3.UP) - w.p
			if absf(o.dot(side)) < half + e.size * 0.4 and absf(o.dot(w.d)) < 1.4 and o.y < 3.6 and o.y > -1.5:
				w.seen.append(e)
				if fire:
					p.by = "lance"
					hurt(e, 72, w.d * 11 + Vector3.UP * 4, w.p + o, 1.0)
					p.by = ""
					if is_instance_valid(e) and not e.dead:
						p.ignite(e, 26 * p.power)
				else:
					hurt(e, w.get("dmg", 46.0), w.d * 5 + Vector3.UP * 2, w.p + o, 0.5)
				Sfx.at("impacto", w.p, -5, 1.2)
		var h := p.ray(w.p + Vector3.UP * 1.2 - w.d * speed * d, w.p + Vector3.UP * 1.2, 1)
		if h:
			World.me.chop(h, 60 * p.brawn(), w.d)
		if w.t > span or h and h.normal.y < 0.6:
			if is_instance_valid(w.get("m")):
				w.m.queue_free()
			waves.remove_at(i)


func crescent(w: Dictionary, side: Vector3) -> void:
	if not is_instance_valid(w.get("m")):
		var m := MeshInstance3D.new()
		m.mesh = moon()
		var c := StandardMaterial3D.new()
		c.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		c.cull_mode = BaseMaterial3D.CULL_DISABLED
		c.vertex_color_use_as_albedo = true
		c.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		c.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
		if w.k == "foton":
			c.vertex_color_use_as_albedo = false
			c.albedo_color = Color(ROXO if p.violet else Mutagen.LUZ, 0.8)
		m.material_override = c
		m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(m)
		w.m = m
	var up := Vector3.UP.rotated(w.d, 0.35)
	w.m.global_transform = Transform3D(Basis(up.cross(w.d).normalized(), up, w.d), w.p + Vector3.UP * 1.1)
	w.m.scale = Vector3.ONE * (1.0 + w.t * 0.5)
	if randf() < 0.6:
		Fx.sparks(w.p + Vector3.UP + side * randf_range(-1.5, 1.5), SANGUE if w.k == "lua" else Mutagen.LUZ, 3, 3, 0.05, 0.5, -w.d, 40)


static var moon_: ArrayMesh
static func moon() -> ArrayMesh:
	if not moon_:
		var st := SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		for i in 24:
			var q := []
			for k in [i, i + 1]:
				var x: float = k / 24.0
				var a := lerpf(-1.35, 1.35, x)
				var fat := sin(x * PI) * 0.62
				q.append([Vector3(sin(a) * 1.9, 0, cos(a) * 1.9 - 1.2), Vector3(sin(a) * (1.9 - fat), 0, cos(a) * (1.9 - fat) - 1.2)])
			for v in [[0, 0], [1, 0], [1, 1], [0, 0], [1, 1], [0, 1]]:
				st.set_color(Color(1.0, 0.55, 0.5, 0.95) if v[1] == 0 else Color(0.85, 0.02, 0.03, 0.15))
				st.add_vertex(q[v[0]][v[1]])
		moon_ = st.commit()
	return moon_


func aura(d: float) -> void:
	## Chama azul: queima tudo em volta o tempo todo.
	var far := 15.0 + (p.level - 1)
	if randf() < d * 26:
		var a := randf() * TAU
		var o := p.global_position + Vector3(cos(a), 0, sin(a)) * sqrt(randf()) * minf(far, 22)
		o.y = World.me.h(o.x, o.z)
		if absf(o.y - p.global_position.y) < 5:
			Vfx.puff(o + Vector3.UP * 0.2, Vector3.UP * randf_range(1.5, 3.5), 0.12, randf_range(0.4, 0.8), randf_range(0.4, 0.7), Color.WHITE, true, 0.8, 2.0)
	t.aura -= d
	if t.aura > 0:
		return
	t.aura = 0.42 / p.quick()
	turn_ += 1
	if turn_ % 5 == 0:
		Fx.ring(p.global_position + Vector3.UP * 0.15, Fx.EMBER, far, 0.7)
	for e in (p as Rex).caught(p.chest(), far):
		if e.friend >= 0 or e.spared():
			continue
		var at: Vector3 = e.closest(p.chest())
		var f: float = e.flash
		hurt(e, Rex.PUNCH[0] * 0.4 * (1.5 if p.violet else 1.0), Vector3.ZERO, at, 0.4)
		if is_instance_valid(e) and not e.dead:
			e.flash = maxf(f, 0.3)
			(p as Rex).warm_up(e, 5 * p.power)
			Vfx.puff(at, Vector3.UP * 2.5, 0.1, 0.5, 0.35, Color.WHITE, true, 1.0, 2.0)


func quake(at: Vector3) -> void:
	if not has("sismo"):
		return
	Fx.ring(at + Vector3.UP * 0.2, Fx.EMBER, 8.0, 0.5)
	for i in 14:
		var a := i * TAU / 14
		var o := World.me.on(at.x + cos(a) * 5.5, at.z + sin(a) * 5.5)
		Vfx.burst(World.me.biome.soil, o, 0.8, 3, 2)
		Vfx.puff(o, Vector3.UP * 5, 0.2, 0.8, 0.4, Color.WHITE, true, 1.4, 2.0)
	Sfx.at("stomp", at, 5, 0.7)
	Fx.jolt(0.6)
	for e in (p as Rex).caught(at, 8.0):
		if not e.flies():
			hurt(e, 52, ((e.mid() - at) * Vector3(1, 0, 1)).normalized() * 7 + Vector3.UP * 9, e.closest(at), 0.4)


func cracked() -> void:
	## O escudo quebrou.
	if not has("casca"):
		return
	var at := p.global_position + Vector3.UP * 1.2
	Fx.boom(at, Fx.EMBER, 6)
	Vfx.burst("pedra", p.global_position, 2.6, 26, 12)
	Sfx.at("boom", at, -2, 1.1)
	blast(at, 6.5, 85, 15, 0.3)


func struck() -> void:
	## Levou dano na vida.
	if has("vulcao") and t.vulcao <= 0:
		t.vulcao = 4.0
		var at := p.chest() + Vector3.UP * 0.8
		Sfx.at("boom", at, -5, 1.4)
		for i in 6:
			var a := i * TAU / 6 + randf() * 0.6
			lava.append({p = at, v = Vector3(cos(a) * randf_range(4, 9), randf_range(9, 13), sin(a) * randf_range(4, 9)), t = 0.0, dmg = 48.0})


func rain_(d: float) -> void:
	t.chuva -= d
	if t.chuva > 0:
		return
	var many := get_tree().get_nodes_in_group("foe").filter(func(f: Foe) -> bool: return not f.dead and f.friend < 0 and not f.spared() and f.mid().distance_to(p.global_position) < 26)
	if many.is_empty():
		t.chuva = 0.5
		return
	t.chuva = 8.0
	Sfx.at("starfire", p.chest(), -6, 0.8)
	for i in 5:
		var f: Foe = many[i % many.size()]
		var to := f.global_position + f.velocity * 0.7 + (Vector3(randf_range(-2, 2), 0, randf_range(-2, 2)) if i >= many.size() else Vector3.ZERO)
		to.y = World.me.h(to.x, to.z) if not f.flies() else f.mid().y
		var from := to + Vector3(randf_range(-7, 7), 24, randf_range(-7, 7))
		lava.append({p = from, v = (to - from) / (0.75 + i * 0.14), t = 0.0, dmg = 52.0, rain = true})


func pour(d: float) -> void:
	for i in range(lava.size() - 1, -1, -1):
		var s := lava[i]
		s.t += d
		if not s.has("rain"):
			s.v.y -= 20 * d
		var a: Vector3 = s.p
		var b: Vector3 = a + s.v * d
		var h := p.ray(a, b, 1 | 4)
		Vfx.puff(a, s.v * 0.05, 0.22, 0.55, 0.32, Color.WHITE, true, 1.0, 1.0)
		if randf() < 0.4:
			Fx.lamp(a, Fx.EMBER, 7, 3, 0.1)
		s.p = b
		if h or b.y < World.me.h(b.x, b.z) or s.t > 4:
			var at: Vector3 = h.position if h else b
			Fx.boom(at, Fx.EMBER, 2.6)
			Vfx.flames(at, 1.1, 6, 5)
			Sfx.at("boom", at, -9, 1.5)
			blast(at, 3.2, s.dmg, 8, 0.3)
			lava.remove_at(i)


# ------------------------------------------------------------------ Chamas verdes: levanta sozinho

func fall() -> void:
	## Caiu. Verdadeiro caso as chamas verdes ainda possam levanta-lo.
	if has("verde") and not rose:
		rose = true
		rise_t = 60.0 if Player.squad.size() > 1 else 5.0


func rising() -> bool:
	return rise_t > 0


# ------------------------------------------------------------------ Todo quadro

func _physics_process(d: float) -> void:
	var red := p as Rex
	Sfx.from = p if p.remote else null
	if red:
		Fx.hue = red.g.hue
	tick(d)
	Fx.hue = 0
	Sfx.from = null


func tick(d: float) -> void:
	clock += d
	melt_ -= d
	if World.me and World.me.get_instance_id() != world_:
		world_ = World.me.get_instance_id()
		rose = false
		shots.clear()
		lava.clear()
		for w in waves:
			if is_instance_valid(w.get("m")):
				w.m.queue_free()
		waves.clear()
		marked.clear()
		if ghost_t > 0:
			ghost_t = 0
			p.collision_mask = 1
		if has("cao"):
			dress()
	if not p.remote and Rede.playing:
		sent -= d
		if sent <= 0:
			sent = 8.0
			Rede.tell("equipa", {pts = pts, eq = eq_now(), nv = Equipa.nivel()})
	if rise_t > 0:
		if p.alive:
			rise_t = -1
		else:
			rise_t -= d
			if randf() < d * 12:
				Vfx.puff(p.global_position + Vector3(randf_range(-1, 1), 0.2, randf_range(-1, 1)), Vector3.UP * 3, 0.15, 0.7, 0.6, Color.WHITE, true)
			if rise_t <= 0 and not p.remote:
				Vfx.flames(p.global_position, 2.5, 20, 7)
				Sfx.at("sol", p.global_position, 0, 1.2)
				p.revive(0.5)
	if p.is_on_floor():
		floaty = false
	if shots:
		fly(d)
	if waves:
		roll(d)
	if lava:
		pour(d)
	mais.tick(d)
	if on.is_empty() or still():
		return
	var here := p.global_position
	if has("scanner") and not p.remote:
		scan(d)
	if has("drone"):
		t.drone -= d
		if t.drone <= 0 and pal:
			var f := near(here, 24)
			t.drone = 0.55 / p.quick() / mais.often("pod")
			if f and not p.ray(pal[0].global_position, f.mid(), 1):
				Fx.beam(pal[0].global_position, f.mid(), AZUL, 0.05, 0.14)
				Fx.flash(pal[0].global_position, AZUL, 0.2, 0.08)
				Sfx.at("shot", pal[0].global_position, -10, 1.5)
				hurt(f, Pets.raw(p, "drone", 15) * Achados.bite(p, "drone", f), Vector3.ZERO, f.mid(), 0.3)
	if has("sol") and pal:
		# O mini sol cospe uma lingua de fogo em quem chega perto.
		t.sol -= d
		if t.sol <= 0:
			var c: Vector3 = pal[0].global_position
			var f := near(here, 13)
			t.sol = 0.9 / p.quick() if f else 0.2
			if f and not p.ray(c, f.mid(), 1):
				Fx.beam(c, f.mid(), Fx.EMBER, 0.10, 0.20)
				Fx.flash(c, Fx.GOLD, 0.45, 0.1)
				Fx.sparks(f.mid(), Fx.EMBER, 8, 5, 0.05, 0.35)
				Sfx.at("spit", c, -12, 0.8)
				hurt(f, Pets.raw(p, "sol", 15) * Achados.bite(p, "sol", f), Vector3.ZERO, f.mid(), 0.3)
	if has("campo"):
		t.campo -= d
		if t.campo <= 0:
			var f := near(p.chest(), 4.2)
			if f:
				t.campo = 12.0
				Fx.ring(here + Vector3.UP, Fx.LIGHT, 7, 0.4)
				Fx.take("ball", Fx.LIGHT, 0.3, Vector3.ONE, Vector3.ONE * 5).global_position = p.chest()
				Sfx.at("barreira", here, -4, 1.2)
				if not p.remote:
					p.shield = minf(p.shield + 20, p.max_shield())
				for e: Foe in get_tree().get_nodes_in_group("foe"):
					var v := e.closest(p.chest()) - p.chest()
					if v.length() < 7 and not e.dead:
						hurt(e, 20, (v * Vector3(1, 0, 1)).normalized() * 26 + Vector3.UP * 5, e.mid(), 0.0)
	if has("azul"):
		aura(d)
	if has("chuva"):
		rain_(d)
	t.vulcao -= d
	if has("lamparina"):
		t.cura -= d
		if t.cura <= 0:
			t.cura = 1.0
			for q in Player.squad:
				if is_instance_valid(q) and q.alive and not q.remote and q.global_position.distance_to(here) < 10:
					q.mend(5)
			Fx.ring(here + Vector3.UP * 0.1, Color(0.8, 0.02, 0.03), 10, 0.8)
	if has("corvos"):
		t.corvo -= d
		if t.corvo <= 0 and pal.size() == 3:
			t.corvo = 0.6 / p.quick()
			var f := near(here, 18)
			if f:
				turn_ += 1
				var c: Node3D = pal[turn_ % 3]
				c.set_meta("bote", 1.0)
				c.set_meta("alvo", f)
				Sfx.at("ave1", c.global_position, -8, 0.6)
	if has("eclipse"):
		t.eclipse -= d
		if t.eclipse <= 0:
			eclipse()
	if has("sangria") and p is Crianca:
		t.pinga -= d
		var g := (p as Crianca).g
		if t.pinga <= 0 and g.blade_b != Vector3.INF:
			t.pinga = 0.07
			Fx.sparks(g.blade_a.lerp(g.blade_b, randf()), Color(0.7, 0.01, 0.02), 3, 0.8, 0.035, 0.7, Vector3.DOWN, 25, -12)
	if has("nevoa") and p.sprinting:
		t.nevoa -= d
		if t.nevoa <= 0:
			t.nevoa = 0.14
			for i in 2:
				Vfx.puff(here + Vector3(randf_range(-0.6, 0.6), 0.3, randf_range(-0.6, 0.6)), -p.velocity * 0.08, 0.4, randf_range(1.3, 2.0), 1.7, Color(0.36, 0.34, 0.44), false, 0.8, 0.1)
			for e: Foe in get_tree().get_nodes_in_group("foe"):
				if not e.dead and not e.boss and e.cold <= 0 and e.global_position.distance_to(here - p.velocity * 0.25) < 3.0 and not p.remote:
					e.chill(p, 0.7)


func eq_now() -> Dictionary:
	var e := {}
	for id in on:
		e[Equipa.ficha(Elenco.who(p), id)[2]] = id
	return e


func scan(d: float) -> void:
	t.scan -= d
	if t.seen > 0:
		t.seen -= d
		if t.seen <= 0:
			for m in marked:
				if is_instance_valid(m) and not m.found:
					Marca.off(m)
			marked.clear()
	if t.scan > 0 or p.game and p.game.at_top():
		return
	t.scan = 30.0
	t.seen = 5.0
	for o: Interact in get_tree().get_nodes_in_group("use"):
		if o.type == "pod" and not o.themed() and not o.used and not o.found:
			Marca.put(o, Marca.CALM)
			marked.append(o)
	if marked:
		Sfx.ui("antena_pulso", -12, 0)
		Fx.ring(p.global_position + Vector3.UP * 1.6, Fx.LIGHT, 5, 0.6)


func eclipse() -> void:
	var here := p.global_position
	var many := []
	for e: Foe in get_tree().get_nodes_in_group("foe"):
		if not e.dead and e.friend < 0 and e.mid().distance_to(here) < 14:
			many.append(e)
	if many.size() < 3:
		t.eclipse = 0.5
		return
	t.eclipse = 20.0
	Sfx.at("coracao", here, 6, 0.8)
	Sfx.at("lamento", here, -4, 1.1)
	Fx.jolt(0.5)
	for i in 34:
		var a := i * TAU / 34
		Vfx.puff(here + Vector3.UP * 0.8, Vector3(cos(a), 0.12, sin(a)) * 24, 0.6, 2.6, 1.0, Color(0.03, 0.005, 0.01), false, 1.7, 0.3)
	Fx.ring(here + Vector3.UP * 0.3, SANGUE, 14, 0.7)
	for e: Foe in many:
		if not p.remote:
			e.chill(p, 1.5)
		hurt(e, 60, Vector3.ZERO, e.mid(), 0.3)


func slash() -> void:
	## Lua crescente: um a cada tres golpes.
	mais.whoosh()
	if not has("crescente"):
		return
	turn_ += 1
	if turn_ % 3:
		return
	var dir := (p as Crianca).flat_look()
	waves.append({k = "lua", p = p.global_position + dir * 1.5, d = dir, t = 0.0, seen = [], y = p.global_position.y})
	Sfx.at("asa", p.chest(), 0, 1.6)


func _process(d: float) -> void:
	if pal.is_empty() and not is_instance_valid(glow) and melt_n <= 0 and ghost_t <= 0:
		return
	var o := p.get_global_transform_interpolated().origin
	if is_instance_valid(glow):
		glow.global_position = o + Vector3.UP * 1.1 + Basis(Vector3.UP, p.facing) * Vector3(-0.3, 0, 0.3)
		glow.light_energy = 2.0 + 0.35 * sin(clock * 5.0) + 0.2 * sin(clock * 13.0)
	if ghost_t > 0 or melt_n > 0:
		melt_n = 1.0 if ghost_t > 0.05 else maxf(melt_n - d * 5, 0)
		for m in p.hero.skins:
			if is_instance_valid(m):
				m.set_instance_shader_parameter("melt", melt_n)
	if pal.is_empty():
		return
	if p.ark:
		# Dentro da capsula todos se apertam em volta do dono.
		for i in pal.size():
			var s := p.ark.small
			var a := clock * 1.6 + i * TAU / pal.size()
			var to := o + Vector3(cos(a) * 1.8 * s, 2.3 * lerpf(0.55, 1.0, s) + sin(clock * 2.0 + i) * 0.12 * s, sin(a) * 1.8 * s)
			var c: Node3D = pal[i]
			c.global_position = c.global_position.lerp(to, 1 - exp(-9 * d)) if p.ark.mode != "dentro" and c.global_position.distance_to(to) < 6 else to
			c.rotation.y += d * 1.6
		return
	if p.skit.flock(pal, d):
		return
	if has("drone"):
		var b := Basis(Vector3.UP, p.yaw)
		var to := o + b * Vector3(-0.95, 2.1 + sin(clock * 2.0) * 0.1, 0.35)
		pal[0].global_position = (pal[0].global_position as Vector3).lerp(to, 1 - exp(-8 * d)) if pal[0].global_position.distance_to(to) < 12 else to
		pal[0].rotation = Vector3(p.pitch * 0.5, p.yaw + PI, sin(clock * 1.3) * 0.1)
	if has("sol"):
		var a := clock * 1.6
		var to := o + Vector3(cos(a) * 1.9, 2.3 + sin(clock * 2.3) * 0.25, sin(a) * 1.9)
		pal[0].global_position = (pal[0].global_position as Vector3).lerp(to, 1 - exp(-14 * d)) if pal[0].global_position.distance_to(to) < 6 else to
		pal[0].scale = (pal[0].scale as Vector3).lerp(Vector3.ONE, 1 - exp(-5 * d))
		pal[0].rotation.y += d * 2
	if has("corvos"):
		for i in pal.size():
			fly_crow(pal[i], i, o, d)


var melt_n := 0.0


func fly_crow(c: Node3D, i: int, o: Vector3, d: float) -> void:
	var a := clock * 1.7 + i * TAU / 3
	var home := o + Vector3(cos(a) * 1.7, 2.5 + sin(clock * 2 + i * 2) * 0.3, sin(a) * 1.7)
	var bite: float = c.get_meta("bote")
	var foe: Variant = c.get_meta("alvo") if c.has_meta("alvo") else null
	var goal := home
	if bite > 0 and is_instance_valid(foe) and not foe.dead:
		goal = foe.mid()
		if c.global_position.distance_to(foe.closest(c.global_position)) < 0.9 + foe.size * 0.3:
			c.set_meta("bote", 0.0)
			hurt(foe, Pets.raw(p, "corvos", 26) * Achados.bite(p, "corvos", foe), (goal - o).normalized() * 2, c.global_position, 0.3)
			Fx.sparks(c.global_position, SANGUE, 10, 6, 0.05, 0.4)
	elif bite > 0:
		c.set_meta("bote", 0.0)
	var was := c.global_position
	if was.distance_to(home) > 40:
		c.global_position = home
	else:
		c.global_position = was.move_toward(goal, (26.0 if bite > 0 else 9.0) * d)
	var v := c.global_position - was
	if v.length() > 0.001:
		c.global_basis = c.global_basis.orthonormalized().slerp(Basis.looking_at(-v.normalized(), Vector3.UP if absf(v.normalized().y) < 0.98 else Vector3.RIGHT), 1 - exp(-10 * d))
	var flap := sin(clock * (16 if bite > 0 else 9) + c.get_meta("fase")) * 0.7
	for k: int in 2:
		var w_ := c.get_child(k + 1) as Node3D
		w_.rotation.z = flap * (1.0 - 2.0 * k)
		w_.rotation.y = move_toward(w_.rotation.y, 0.0, 5.0 * d)

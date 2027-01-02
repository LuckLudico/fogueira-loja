class_name Mutagen
extends Node3D
## Equipamentos do nivel 60 ao 100. Um por jogador, preso ao Arsenal. No boneco de outro PC so desenha:
## Player.strike ja nao fere quando o boneco e remoto, e o que e sorteado ou contado chega por "mut".

const LUZ := Color(0.55, 0.90, 1.0)
const BRANCO := Color(0.92, 0.97, 1.0)
const SANGUE := Color(0.95, 0.05, 0.05)
const ROXO := Color(0.55, 0.20, 0.95)
const NEGRO := Color(0.42, 0.20, 0.62)
const LAVA := Color(1.0, 0.42, 0.10)
const PEDIDO := 40           # abates para a forma final
const FORMA := 12.0
const LUAS := ["Lua Nova", "Lua Crescente", "Lua Cheia", "Lua Minguante"]
var g: Arsenal
var p: Player
var clock := 0.0
var world_ := 0

# Formas finais
var souls := 0
var form_t := 0.0
var coat: ShaderMaterial
var wings: Array[Node3D] = []
var guns: Array[Node3D] = []
var big := 1.0               # tamanho do Tita

# 2B
var triple := false
var triple_t := 0.0
var dodge_cd := 0.0
var blades_t := 0.0
var blades: Array[MeshInstance3D] = []
var bite := {}               # criatura -> tempo ate a lamina poder cortar de novo
var saber: MeshInstance3D
var step_ := 0
var swing_t := -1.0
var swing_side := 1.0
var holo: Engodo
var hole := {}               # ponto de gravidade: {p, t}
var hole_cd := 6.0
var load_t := -1.0           # feixe ou soco carregando
var orb_: MeshInstance3D
var gliding := false
var glide_cd := 0.0
var proto_t := 0.0
var proto_cd := 0.0

# Rex
var ira := 0.0
var ira_t := 0.0
var whip_cd := 2.0
var whips: Array[Dictionary] = []
var spears: Array[Dictionary] = []
var pools: Array[Dictionary] = []
var pool_t := 0.0
var ember_t := 0.0
var ember_n := 0
var ember_b := 0.0
var used := {}               # o que ja foi gasto neste mundo

# Crianca da Lua
var wound := 0.0             # vida que ainda da para recuperar
var wound_t := 0.0
var bites := 0
var skulls: Array[Dictionary] = []
var deep_cd := 0.0
var moon := 0
var moon_t := 15.0
var moon_: MeshInstance3D
var rays: Array[Raio] = []
var ray_n := 0.0
var twin_: Sombra
var scythe := false

# Protetor da Paz
var caught: Array[Dictionary] = []
var mines: Array[Dictionary] = []
var mine_cd := 2.0
var spin := 0.0
var spin_a := 0.0
var barrel: MeshInstance3D
var steel_t := 0.0           # blindagem total da Armadura Terminal
var swarm_cd := 4.0
var cut_t := -1.0
var cut_dir := Vector3.ZERO
var cut_seen := []
var plasma: MeshInstance3D
var rammed := {}
var dome_cd := 6.0
var domes: Array[Dictionary] = []
var gun_cd := 0.0


func _init(a: Arsenal) -> void:
	g = a
	p = a.p
	top_level = true
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF


func has(id: String) -> bool:
	return id in g.on


func any_() -> bool:
	## Ha algum mutagenico do 60 ao 100 vestido?
	for id: String in g.on:
		var q := Equipa.ficha(Elenco.who(p), id)
		if q and q[1] >= 60:
			return true
	return false


func k() -> float:
	## Seringa Instavel: tudo o que vem dos mutagenicos fica mais forte.
	return 1.0 + 0.15 * p.n("seringa")


func often(item: String) -> float:
	return 1.3 if p.n(item) > 0 else 1.0


func form() -> bool:
	return form_t > 0


func base() -> float:
	## Golpe medio de cada um, para os numeros novos crescerem com o dono.
	return {"2b": 20.0, "rex": 42.0, "lua": 52.0, "paz": 90.0}[Elenco.who(p)]


func tell(what: String, a: Variant = null) -> void:
	if not p.remote:
		p.tell_("mut", [what, a])


func echo(what: String, a: Variant) -> void:
	## O dono avisou o que aconteceu no PC dele.
	match what:
		"forma": begin_form()
		"esquiva": slow_around(p.global_position, 15.0, 1.5, 0.25)
		"caveiras": hatch()
		"terminal": steel_on()
		"brasa": ember_on()
		"brasa_fim": ember_off(a is bool and a)
		"lua" when a is int:
			moon = clampi(a, 0, 3)
			moon_t = 15.0


# ------------------------------------------------------------------ Vestir

func wear() -> void:
	## Chamado a cada troca de equipamento: larga tudo do anterior.
	drop_form()
	souls = 0
	ira = 0
	load_t = -1
	form_t = 0
	proto_t = 0
	steel_t = 0
	blades_t = 0
	hole = {}
	moon_t = 15.0
	for l: Array in [whips, spears, skulls, mines, domes]:
		for q: Dictionary in l:
			if is_instance_valid(q.get("m")):
				q.m.queue_free()
		l.clear()
	pools.clear()
	caught.clear()
	for m in blades:
		m.queue_free()
	blades.clear()
	for x: Node in [saber, orb_, moon_, twin_, barrel, plasma, holo]:
		if is_instance_valid(x):
			x.queue_free()
	for r in rays:
		r.queue_free()
	rays.clear()
	saber = null
	orb_ = null
	moon_ = null
	twin_ = null
	barrel = null
	plasma = null
	holo = null


func dress() -> void:
	## O corpo foi trocado: as pecas presas nele voltam.
	if scythe and not has("foice"):
		scythe = false
	if has("foice") and p.hero is Lua:
		var l := p.hero as Lua
		l.sword.mesh = Pecas.mesh("foice")
		l.sword.material_override = Lib.fine(false, 0.3, 5.0, 3.2) if Pecas.ready_("foice") else Lib.toon(3.2, 0.9)
		scythe = true
	if form():
		paint_form()


# ------------------------------------------------------------------ Contas que o resto do jogo pede

func might(e: Foe) -> float:
	## Multiplica todo golpe.
	var x := 1.0
	if has("ira"):
		x *= 1.0 + 0.6 * ira * k()
	if has("fases") and moon == 2:
		x *= 1.0 + 0.35 * k()
	if form() and has("tita"):
		x *= 1.0 + 0.6 * k()
	if triple and not g.own and p.by == "" and e.friend < 0:
		x *= 3.0
	return x


func rush() -> float:
	## Soma na velocidade de ataque.
	return (0.5 if proto_t > 0 else 0.0) + (1.0 if form() and has("celeste") else 0.0) - (0.2 if has("foice") else 0.0)


func pace() -> float:
	return (0.2 * k() if has("fases") and moon == 1 else 0.0) - (0.1 if has("alva") else 0.0) + (0.25 if ember_t > 0 else 0.0)


func cool(id: String) -> float:
	## Recarga de cada habilidade: 1 e o normal.
	var x := 1.0
	if proto_t > 0 and id != "star":
		x = 999.0
	if form() and has("celeste") and id == "dash":
		x = 999.0
	return x


func soften() -> float:
	var x := 1.0
	if form():
		x *= 0.5 if has("celeste") or has("colosso2") else 0.6 if has("tita") else 0.75
	if has("fases") and moon == 0:
		x *= 0.7
	if has("alva"):
		x *= 0.8
	return x


func heal_k() -> float:
	return 2.0 if form() and has("rainha") else 1.0


func wide() -> float:
	## Alcance do soco do Rex.
	return 1.6 if form() and has("tita") else 1.0


func warm() -> bool:
	## Imune ao frio e ao calor de fora do mapa.
	return has("alva")


func gauge() -> Array:
	## O que mostrar perto da vida: [nome, quanto 0..1, cor]
	var out := []
	var f := Equipa.forma(Elenco.who(p))
	if has(f):
		if form():
			out.append([Equipa.ficha(Elenco.who(p), f)[3], form_t / FORMA, Fx.GOLD])
		else:
			out.append(["%s  %d/%d" % [Equipa.ficha(Elenco.who(p), f)[3], souls, PEDIDO], souls / float(PEDIDO), Color(0.75, 0.80, 0.90)])
	if has("ira") and ira > 0.01:
		out.append(["Ira +%d%%" % roundi(60 * ira * k()), ira, Color(1, 0.30, 0.12)])
	if has("fases"):
		out.append([LUAS[moon], moon_t / 15.0, Color(0.72, 0.80, 1.0)])
	if proto_t > 0:
		out.append(["Protocolo B", proto_t / 10.0, Color(1, 0.35, 0.30)])
	if steel_t > 0:
		out.append(["Blindagem total", steel_t / 5.0, LUZ])
	if ember_t > 0:
		out.append(["Brasa: %d de 3" % ember_n, ember_t / 5.0, LAVA])
	if has("revide") and wound > 1:
		out.append(["Revide: %d de vida" % ceili(wound), wound_t / 3.0, SANGUE])
	if load_t >= 0:
		out.append(["Carga", charge(), LUZ if not p is Rex else LAVA])
	return out


# ------------------------------------------------------------------ Golpes: dados e levados

func dealt(e: Foe, x: float) -> void:
	if p.remote:
		return
	if triple and not g.own and p.by == "":
		triple = false
		Fx.hitstop(40)
		Fx.flash(e.mid(), BRANCO, 1.6, 0.16)
		Sfx.at("crit", e.mid(), -2, 0.7)
	if has("ira") and x > 0:
		ira = minf(ira + 0.03, 1.0)
		ira_t = 4.0
	if has("revide") and wound_t > 0 and wound > 0 and x > 0:
		var y := minf(wound, maxf(p.max_hp * 0.03, wound * 0.25))
		wound -= y
		p.mend(y)
		Fx.sparks(p.chest(), SANGUE, 6, 3, 0.05, 0.5, Vector3.UP, 90, 2)


func struck(lost: float) -> void:
	## Perdeu vida.
	if has("ira"):
		ira = minf(ira + 0.12, 1.0)
		ira_t = 4.0
	if has("revide"):
		wound = minf(wound + lost * 0.6 * k(), p.max_hp * 0.6)
		wound_t = 3.0


func dodged(from: Vector3) -> void:
	## O golpe passou no meio do impulso.
	if not has("esquiva") or dodge_cd > 0 or p.remote:
		return
	dodge_cd = 1.5
	triple = true
	triple_t = 4.0
	tell("esquiva")
	slow_around(p.global_position, 15.0, 1.5 * k(), 0.25)
	Sfx.ui("escaner", -4, 0)
	Fx.hitstop(70)
	if p.hud:
		p.hud.say("Esquiva perfeita")
	Fx.flash(from, BRANCO, 0.8, 0.12)


func shrug(from: Vector3) -> bool:
	## Verdadeiro quando o golpe nao entra.
	if ember_t > 0:
		return true
	if steel_t > 0:
		p.guard.hit(from)
		Sfx.at("barreira", p.chest(), -8, 1.4)
		return true
	return false


func saves() -> bool:
	## Ia cair agora: alguma coisa segura?
	if steel_t > 0 or ember_t > 0:
		p.hp = maxf(p.hp, 1.0)
		return true
	if has("terminal") and not used.has("terminal"):
		tell("terminal")
		steel_on()
		return true
	if has("cinzas") and not used.has("cinzas"):
		tell("brasa")
		ember_on()
		return true
	return false


func steel_on() -> void:
	used.terminal = true
	steel_t = 5.0 * k()
	p.hp = 1.0
	p.guard.wake()
	if not p.remote:
		p.shield = p.max_shield()
	Fx.ring(p.global_position + Vector3.UP, LUZ, 7, 0.5)
	Fx.take("ball", LUZ, 0.35, Vector3.ONE, Vector3.ONE * 4).global_position = p.chest()
	Sfx.at("barreira", p.chest(), 2, 0.8)
	if p.hud:
		p.hud.title("Armadura Terminal", "5 segundos de blindagem")


func ember_on() -> void:
	used.cinzas = true
	ember_t = 5.0
	ember_n = 0
	ember_b = 0.0
	p.hp = 1.0
	p.star_off()
	Fx.boom(p.chest(), LAVA, 5)
	Vfx.flames(p.global_position, 1.6, 16, 6)
	Sfx.at("boom", p.global_position, -2, 0.8)
	g.blast(p.chest(), 5.0, 90, 12)
	if p.hud:
		p.hud.title("Cinzas Teimosas", "3 inimigos em 5 segundos trazem você de volta")


func ember_off(back: bool) -> void:
	ember_t = 0.0
	if p.hero:
		p.hero.scale = Vector3.ONE * big
	if back:
		Fx.boom(p.chest(), LAVA, 8)
		Vfx.flames(p.global_position, 2.4, 22, 8)
		Sfx.at("sol", p.global_position, 0, 1.2)
		if not p.remote:
			p.hp = p.max_hp * 0.4
			p.shield = p.max_shield()
			g.blast(p.chest(), 7.0, 120, 14)
	elif not p.remote:
		p.hp = 0
		p.perish()


func slain(f: Foe) -> void:
	## Cada abate do grupo que conta para este jogador (so no PC dele).
	if p.remote or g.still() and ember_t <= 0:
		return
	if has("caldeira") and p.cool.star > 0:
		p.cool.star = maxf(p.cool.star - 1.0 * k(), 0)
	if ember_t > 0:
		ember_n += 1
		if ember_n >= 3:
			tell("brasa_fim", true)
			ember_off(true)
	if has("caveiras"):
		bites += 1
		if bites >= 4:
			bites = 0
			tell("caveiras")
			hatch()
	if has(Equipa.forma(Elenco.who(p))) and not form():
		souls += 1
		if souls >= PEDIDO:
			tell("forma")
			begin_form()
			if p.real():
				Feats.win("helice")
	if has("negra") and is_instance_valid(f) and f.negro > 0:
		pass          # o proprio Foe passa o fogo adiante ao morrer


func slow_around(at: Vector3, far: float, t: float, x: float) -> void:
	Fx.ring(at + Vector3.UP * 0.4, LUZ, far, 0.6)
	for e: Foe in get_tree().get_nodes_in_group("foe"):
		if not e.dead and e.friend < 0 and e.mid().distance_to(at) < far:
			e.slow(t, x)


# ------------------------------------------------------------------ Todo quadro

func still() -> bool:
	return g.still()


func tick(d: float) -> void:
	clock += d
	if World.me and World.me.get_instance_id() != world_:
		world_ = World.me.get_instance_id()
		used.clear()
		pools.clear()
		hole = {}
		for l: Array in [spears, skulls, mines, domes, whips]:
			for q: Dictionary in l:
				if is_instance_valid(q.get("m")):
					q.m.queue_free()
			l.clear()
	dodge_cd -= d
	deep_cd -= d
	proto_cd -= d
	wound_t -= d
	if wound_t <= 0:
		wound = 0
	if triple:
		triple_t -= d
		if triple_t <= 0:
			triple = false
	if steel_t > 0:
		steel_t -= d
		if randf() < d * 20:
			Fx.sparks(p.chest() + Vfx.around(Vector3.UP, 1.5), LUZ, 2, 2, 0.04, 0.4)
	if form() and not p.alive:
		drop_form()
	if p.is_on_floor():
		gliding = false
		if not form():
			fold()
	if form():
		form_t -= d
		form_tick(d)
		if form_t <= 0:
			drop_form()
	embers(d)
	fly_spears(d)
	fly_skulls(d)
	burn_pools(d)
	lash(d)
	tend_domes(d)
	tend_mines(d)
	well(d)
	if p.hero and absf(p.hero.scale.x - goal_big()) > 0.001 and ember_t <= 0:
		big = move_toward(big, goal_big(), d * 2.5)
		p.hero.scale = Vector3.ONE * big
	if g.on.is_empty() or still():
		load_t = -1
		blades_show(0)
		return
	if has("ira"):
		ira_t -= d
		if ira_t <= 0:
			ira = maxf(ira - d * 0.15, 0)
		elif randf() < d * 18 * ira:
			Vfx.puff(p.chest() + Vfx.around(Vector3.UP, 1.5) * 0.7, Vector3.UP * 2.4, 0.1, 0.35, 0.5, Color.WHITE, true, 1.0, 2.0)
	if has("laminas"):
		whirl(d)
	if has("katana"):
		cutlass(d)
	if has("gravidade"):
		hole_cd -= d * often("pod")
		if hole_cd <= 0:
			open_well()
	if has("satelite2"):
		aim_beam(d)
	if has("protocolo"):
		proto_t = maxf(proto_t - d, 0)
		if p.hp < p.max_hp * 0.3 and proto_cd <= 0 and p.alive:
			proto_t = 10.0
			proto_cd = 60.0
			p.cool.lance = 0.0
			Sfx.at("bipe", p.chest(), -2, 0.7)
			Fx.ring(p.chest(), Color(1, 0.35, 0.3), 5, 0.5)
			if p.hud:
				p.hud.title("Protocolo B", "Sem recarga por 10 segundos")
		if proto_t > 0 and randf() < d * 16:
			Fx.sparks(p.chest() + Vfx.around(Vector3.UP, 1.5) * 0.5, Color(1, 0.35, 0.3), 2, 3, 0.03, 0.3)
	if has("correntes"):
		whip_cd -= d * p.quick()
		if whip_cd <= 0:
			whip()
	if has("fases"):
		phases(d)
	if has("sombra") and p is Crianca:
		if not is_instance_valid(twin_):
			twin_ = Sombra.new(p as Crianca)
			add_child(twin_)
	if p is Paz:
		guardian(d)


func goal_big() -> float:
	return 2.0 if form() and has("tita") else 1.0


# ------------------------------------------------------------------ Formas finais

func begin_form() -> void:
	souls = 0
	form_t = FORMA * k()
	gun_cd = 0.3
	var at := p.global_position
	var c: Color = {"2b": BRANCO, "rex": LAVA, "lua": SANGUE, "paz": LUZ}[Elenco.who(p)]
	Fx.boom(p.chest(), c, 6)
	Fx.ring(at + Vector3.UP * 0.2, c, 11, 0.7)
	Fx.sparks(p.chest(), c, 60, 14, 0.09, 1.0)
	Fx.lamp(p.chest(), c, 18, 8, 0.6)
	Fx.jolt(0.8, at)
	Fx.hitstop(90)
	Sfx.at({"2b": "starup", "rex": "r_grunhido", "lua": "lamento", "paz": "transforma"}[Elenco.who(p)], p.chest(), 4, 1.0)
	Sfx.at("boom", p.chest(), -4, 0.9)
	if p.hud:
		p.hud.title(Equipa.ficha(Elenco.who(p), Equipa.forma(Elenco.who(p)))[3], "12 segundos")
	if p is Rex:
		(p as Rex).g.iron.visible = false
		Vfx.burst("metal", p.chest(), 1.6, 20, 4)
	g.blast(p.chest(), 6.0, base() * 2.0, 14)
	paint_form()


func paint_form() -> void:
	## Brilho por cima do corpo, asas e canhoes.
	if not p.hero:
		return
	if not coat:
		coat = ShaderMaterial.new()
		coat.shader = load("res://shaders/forma.gdshader")
	var c: Color = {"2b": Color(0.80, 0.93, 1.0), "rex": Color(1.0, 0.32, 0.06), "lua": Color(0.90, 0.02, 0.05), "paz": Color(0.35, 0.80, 1.0)}[Elenco.who(p)]
	coat.set_shader_parameter("ink", c)
	coat.set_shader_parameter("solid", 0.55 if p.label == "2B" else 0.0)
	for m in p.hero.skins:
		if is_instance_valid(m):
			m.material_overlay = coat
	for w in wings:
		if is_instance_valid(w):
			w.queue_free()
	wings.clear()
	for w in guns:
		if is_instance_valid(w):
			w.queue_free()
	guns.clear()
	if has("celeste") or has("rainha"):
		for s: float in [1.0, -1.0]:
			wings.append(Pecas.wing(self, s, c, has("rainha")))
	if has("colosso2"):
		for s: float in [1.0, -1.0]:
			var n := Node3D.new()
			add_child(n)
			n.set_meta("lado", s)
			Pecas.put(n, "colosso_canhao")
			guns.append(n)


func form_tick(d: float) -> void:
	if has("rainha") and randf() < d * 20:
		Fx.sparks(p.chest() + Vfx.around(Vector3.UP, 1.5), SANGUE, 2, 2, 0.05, 0.7, Vector3.DOWN, 60, -4)
	if has("tita") and randf() < d * 22:
		Vfx.puff(p.chest() + Vfx.around(Vector3.UP, 1.5) * 1.4, Vector3.UP * 3, 0.2, 0.8, 0.6, Color.WHITE, true, 1.0, 2.0)
	if has("celeste"):
		p.charges = maxi(p.charges, p.max_charges())
	if not has("colosso2") or still():
		return
	gun_cd -= d
	if gun_cd > 0:
		return
	gun_cd = 0.5 / p.quick()
	var f := g.near(p.global_position, 34.0)
	if not f:
		return
	for i in guns.size():
		var n := guns[i]
		var m: Vector3 = n.global_position + n.global_basis.z.normalized() * 0.8
		var to := f.mid() + Vfx.around(Vector3.UP, 1.5) * 0.3 * f.size
		Fx.beam(m, to, LUZ, 0.10, 0.16)
		Fx.flash(m, LUZ, 0.5, 0.08)
		Fx.boom(to, LUZ, 2.2)
		n.set_meta("coice", 1.0)
		g.blast(to, 2.4, 46, 5)
	Sfx.at("paz_tiro", p.chest(), 0, 0.8)


func drop_form() -> void:
	form_t = 0
	for l: Array in [wings, guns]:
		for w: Node3D in l:
			if is_instance_valid(w):
				w.queue_free()
		l.clear()
	if p.hero:
		for m in p.hero.skins:
			if is_instance_valid(m) and m.material_overlay == coat:
				m.material_overlay = null
		if p is Rex and (p.hero as Golem).iron:
			(p.hero as Golem).iron.visible = true


# ------------------------------------------------------------------ 2B

func fire() -> bool:
	## Troca do tiro. Verdadeiro quando cuidou dele.
	if has("katana"):
		slash()
		return true
	return has("satelite2")     # o feixe carrega sozinho em aim_beam


func lanced() -> void:
	if has("laminas"):
		blades_t = 6.0
		Sfx.at("espada", p.chest(), -6, 1.5)


func blades_show(n: int) -> void:
	while blades.size() < n:
		var m := Pecas.put(self, "lamina_luz")
		blades.append(m)
	for i in blades.size():
		blades[i].visible = i < n


func whirl(d: float) -> void:
	blades_t -= d * (1.0 / often("pod"))
	blades_show(4 if blades_t > 0 else 0)
	for e in bite.keys():
		bite[e] -= d
		if bite[e] <= 0 or not is_instance_valid(e):
			bite.erase(e)
	if blades_t <= 0:
		return
	var o := p.global_position + Vector3.UP * 1.0
	var r := 2.7 * smoothstep(0.0, 0.5, 6.0 - blades_t) + 0.3
	for i in 4:
		var a := clock * 7.5 + i * TAU / 4
		var at := o + Vector3(cos(a), sin(clock * 3 + i) * 0.12, sin(a)) * r
		var way := Vector3(-sin(a), 0, cos(a))
		blades[i].global_transform = Transform3D(Basis.looking_at(-way, Vector3.UP), at)
	for e: Foe in get_tree().get_nodes_in_group("foe"):
		if e.dead or e in bite or e.friend >= 0 or e.spared():
			continue
		var v := e.closest(o) - o
		if v.length() < r + 0.6 + e.size * 0.3 and absf(v.y) < 2.4:
			bite[e] = 0.35
			g.hurt(e, 22, v.normalized() * 3, o + v, 0.3)
			Fx.sparks(o + v, LUZ, 8, 7, 0.05, 0.3)
			Sfx.at("espada", o + v, -10, 1.7)


func slash() -> void:
	## Katana de Fotons: quatro cortes; o ultimo solta uma onda.
	p.aim_t = 0.9
	p.track()
	p.shots += 1
	var i := step_ % 4
	step_ += 1
	p.fire_t = (0.30 if i < 3 else 0.52) / p.quick()
	swing_t = 0.0
	swing_side = -1.0 if i % 2 else 1.0
	var a := p.chest()
	var dir := (p.aim_point() - a).normalized()
	var rare := 1.5 if p.violet else 1.0
	var dmg: float = [34.0, 34.0, 40.0, 82.0][i] * rare * k()
	var long := 4.0 if i < 3 else 4.8
	var skull := p.head_on(a, dir, long, 1.5)
	if p.real():
		Feats.shot(skull != null)
	var any := false
	for e: Foe in get_tree().get_nodes_in_group("foe"):
		if e.dead or e == p.carried or e.friend >= 0:
			continue
		var m := e.closest(a + dir * 1.6)
		var v := m - a
		var x := v.length() - e.size * 0.5
		if x > long or x > 1.2 and v.normalized().dot(dir) < 0.35 or p.ray(a, e.mid(), 1) and x > 1.5:
			continue
		p.strike(e, dmg, dir * 5 + Vector3.UP * 2, e.head_at() if e == skull else m, 1.0)
		Fx.sparks(m, LUZ, 12, 10, 0.05, 0.35, dir, 45)
		any = true
	if any:
		Fx.hitstop(36 if i < 3 else 60)
	if is_instance_valid(Critters.me):
		Critters.me.harm_line(a, a + dir * long)
	var h := p.ray(a, a + dir * long, 1)
	if h:
		World.me.chop(h, dmg * p.brawn(), dir)
		World.me.thaw(h.position, 1.0)
		Vfx.impact(p.surface(h), h.position, h.normal, 1.2)
	Pecas.arc(self, a + dir * 0.4, dir, [0.5, -0.5, 0.05, 1.45][i], long * 0.62, LUZ if not p.violet else ROXO, 0.20)
	p.kick += 0.008
	Fx.jolt(0.18 if i < 3 else 0.4)
	Sfx.at("espada", a, -3 if i < 3 else 2, [1.35, 1.5, 1.25, 0.95][i])
	if i == 3:
		var flat := (dir * Vector3(1, 0, 1)).normalized()
		g.waves.append({k = "foton", p = p.global_position + flat * 1.6, d = flat, t = 0.0, seen = [], y = p.global_position.y, dmg = 62.0 * rare})


func cutlass(d: float) -> void:
	## A lamina sai da boca do canhao; o braco varre de um lado ao outro em cada corte.
	if swing_t >= 0:
		swing_t += d
		if swing_t > 0.24:
			swing_t = -1.0
		elif p.aim_t > 0:
			var q := lerpf(-1.1, 1.1, smoothstep(0.0, 0.16, swing_t)) * swing_side
			var a := p.chest()
			p.aim_at = a + (p.aim_point() - a).normalized().rotated(Vector3.UP, q) * 12.0


func aim_beam(d: float) -> void:
	## Canhao Orbital: segura, carrega e solta.
	if p.cmd.fire and p.dash_t <= 0 and p.star_t < 0 and not p.carried:
		if load_t < 0 and p.fire_t <= 0:
			load_t = 0.0
			Sfx.at("charge", p.chest(), -10, 1.3)
		if load_t >= 0:
			load_t += d * p.quick()
			p.aim_t = 0.9
			p.hero.pose.aim = 1.0
			Fx.shake = maxf(Fx.shake, 0.10 * charge())
	elif load_t >= 0:
		beam(charge())
		load_t = -1.0


func charge() -> float:
	return clampf(load_t / (1.5 if p is Rex else 1.4), 0.0, 1.0)


func beam(x: float) -> void:
	p.fire_t = 0.22 / p.quick()
	p.shots += 1
	p.track()
	var a := p.chest()
	var dir := (p.aim_point() - a).normalized()
	var h := p.ray(a, a + dir * 160, 1)
	var end: Vector3 = h.position if h else a + dir * 160
	var c := ROXO if p.violet else LUZ
	var r := lerpf(0.05, 0.34, x)
	var dmg := lerpf(18.0, 250.0, x * x) * (1.5 if p.violet else 1.0) * k()
	p.hero.queue.append(func() -> void:
		var m := p.hero.muzzle_at()
		Fx.beam(m, end, c, r, 0.34)
		Fx.beam(m, end, Color.WHITE, r * 0.4, 0.22)
		Fx.flash(m, c, 0.4 + x, 0.12)
		Fx.lamp(m, c, 8 + 8 * x, 3 + 5 * x, 0.25)
		p.hero.shot(1.0 + 2.4 * x))
	p.hero.pose.recoil = 1.2 + 2.6 * x
	p.kick += 0.006 + 0.03 * x
	Fx.jolt(0.12 + 0.5 * x)
	Sfx.at("sniper" if x > 0.6 else "heavy", a, -6 + 7 * x, 1.2 - 0.35 * x)
	if h:
		Vfx.impact(p.surface(h), end, h.normal, 1 + 2 * x)
		World.me.thaw(end, 0.8 + 1.4 * x)
		World.me.chop(h, dmg * p.brawn(), dir)
	if is_instance_valid(Critters.me):
		Critters.me.harm_line(a, end)
	var skull := p.head_on(a, dir, a.distance_to(end))
	if p.real():
		Feats.shot(skull != null)
	var first := Vector3.INF
	for e: Foe in get_tree().get_nodes_in_group("foe"):
		if e.dead or e == p.carried or e.friend >= 0:
			continue
		var m := e.closest(Geometry3D.get_closest_point_to_segment(e.mid(), a, end))
		var q := Geometry3D.get_closest_point_to_segment(m, a, end)
		if q.distance_to(m) < 0.25 + r + e.size * 0.6:
			if first == Vector3.INF or q.distance_to(a) < first.distance_to(a):
				first = q
			p.strike(e, dmg, dir * (3 + 9 * x), e.head_at() if e == skull else q, lerpf(0.5, 1.0, x))
	if x > 0.97:
		# Carga cheia: o ceu responde.
		sky(first if first != Vector3.INF else end)
		Fx.hitstop(50)


func sky(at: Vector3) -> void:
	var c := ROXO if p.violet else LUZ
	Fx.zone(Vector3(at.x, World.me.h(at.x, at.z), at.z), 3.6, 0.45, c)
	get_tree().create_timer(0.45, false).timeout.connect(func() -> void:
		if not is_instance_valid(self) or not World.me:
			return
		Fx.beam(at + Vector3.UP * 70, at, c, 0.9, 0.4)
		Fx.beam(at + Vector3.UP * 70, at, Color.WHITE, 0.35, 0.3)
		Fx.boom(at, c, 4.2)
		Fx.lamp(at + Vector3.UP, c, 18, 8, 0.4)
		Sfx.at("starfire", at, 0, 1.3)
		Fx.jolt(0.6, at)
		g.blast(at, 3.8, 90, 9, 0.3))


func decoy(at: Vector3, face: float) -> void:
	## Miragem: fica uma copia de luz no lugar.
	if not has("miragem"):
		return
	if is_instance_valid(holo):
		holo.burst()
	holo = Engodo.new(self, at, face)
	p.get_parent().add_child(holo)


func open_well() -> void:
	var all: Array[Foe] = []
	var c := Vector3.ZERO
	for e: Foe in get_tree().get_nodes_in_group("foe"):
		if not e.dead and e.friend < 0 and not e.spared() and e.mid().distance_to(p.global_position) < 20:
			all.append(e)
			c += e.mid()
	if all.size() < 2:
		hole_cd = 0.5
		return
	hole_cd = 14.0
	c /= all.size()
	c.y = maxf(c.y, World.me.h(c.x, c.z) + 1.4)
	hole = {p = c, t = 0.0, n = 0.0}
	Sfx.at("pull", c, 2, 0.9)
	Fx.ring(c, ROXO, 11, 0.6)


func well(d: float) -> void:
	if hole.is_empty():
		return
	hole.t += d
	hole.n -= d
	var c: Vector3 = hole.p
	Fx.lamp(c, ROXO, 10, 4, 0.1)
	if randf() < d * 50:
		var o := c + Vfx.around(Vector3.UP, 1.5).normalized() * randf_range(3, 9)
		Fx.beam(o, o.lerp(c, 0.35), ROXO.lerp(LUZ, randf()), 0.04, 0.16)
	var hit_: bool = hole.n <= 0
	if hit_:
		hole.n = 0.3
		Fx.take("ring", ROXO, 0.3, Vector3(8, 0.5, 8), Vector3.ONE * 0.3).global_position = c
		Fx.take("ball", Color(0.25, 0.08, 0.5), 0.34, Vector3.ONE * 1.1, Vector3.ONE * 0.7).global_position = c
	for e: Foe in get_tree().get_nodes_in_group("foe"):
		if e.dead or e.friend >= 0:
			continue
		var to := c - e.mid()
		var x := to.length()
		if x > 13:
			continue
		if not e.boss and x > 1.0:
			e.pull = to.normalized() * 17.0 / maxf(e.size, 0.8)
		if hit_ and x < 5:
			g.hurt(e, 12, Vector3.ZERO, e.mid(), 0.2)
	if hole.t > 2.6:
		Fx.boom(c, ROXO, 5)
		Sfx.at("boom", c, -4, 1.3)
		g.blast(c, 5.0, 60, 10)
		hole = {}


func glide(d: float) -> void:
	## Asas de Voo e a capa da Armadura Alva: segurar o pulo no ar plana.
	gliding = false
	glide_cd -= d
	if not (has("planar") or has("alva")) or not p.cmd.get("up", false) or p.is_on_floor() or p.velocity.y > -1.0 or p.dash_t > 0:
		if not form():
			fold()
		return
	gliding = true
	p.velocity.y = lerpf(p.velocity.y, -1.4, 1 - exp(-22 * d))
	p.fall_v = p.velocity.y
	if not has("planar"):
		return
	if wings.is_empty():
		for s: float in [1.0, -1.0]:
			wings.append(Pecas.wing(self, s, LUZ, false))
		Sfx.at("asa", p.chest(), -4, 1.5)
	if glide_cd <= 0:
		glide_cd = 0.6 / p.quick()
		var f := g.near(p.global_position, 34.0)
		if f:
			g.shots.append({k = "missil", p = p.chest() + Vector3.UP * 0.3, v = (Vector3.UP + Vfx.around(Vector3.UP, 1.0)).normalized() * 24.0, t = 0.0, dmg = 30.0, seen = [], jumps = 0, goal = f, aim = (f.mid() - p.chest()).normalized()})
			Sfx.at("lance", p.chest(), -10, 1.8)


func fold() -> void:
	if wings.is_empty():
		return
	for w in wings:
		if is_instance_valid(w):
			w.queue_free()
	wings.clear()


# ------------------------------------------------------------------ Rex

func load_punch(d: float) -> void:
	## Soco Carregado: segurar carrega, soltar bate. Chamado pelo Rex no lugar do soco direto.
	var r := p as Rex
	if p.cmd.fire and p.dash_t <= 0 and r.load_t < 0 and r.leap_t < 0:
		if load_t < 0 and p.fire_t <= 0:
			load_t = 0.0
		if load_t >= 0:
			var was := level_()
			load_t += d * p.quick()
			p.aim_t = maxf(p.aim_t, 0.3)
			if level_() > was:
				var c: Color = [Fx.EMBER, Fx.EMBER, Fx.GOLD, Color(1, 0.95, 0.8)][level_()]
				Fx.ring(p.chest(), c, 1.6 + level_(), 0.3)
				Fx.flash(p.chest(), c, 0.6 + 0.3 * level_(), 0.12)
				Sfx.at("charge", p.chest(), -6 + 2 * level_(), 0.9 + 0.25 * level_())
			Fx.shake = maxf(Fx.shake, 0.12 * charge())
			if load_t < 2.2:
				return
	if load_t < 0:
		return
	var n := level_()
	load_t = -1.0
	if p.fire_t > 0:
		return
	if n == 0:
		r.fire()
		return
	r.combo = 3
	r.force = [1.0, 1.5, 2.4, 4.0][n]
	r.deep = n == 3
	r.fire()


func level_() -> int:
	return 0 if load_t < 0.30 else 1 if load_t < 0.75 else 2 if load_t < 1.35 else 3


func rift(at: Vector3, dir: Vector3) -> void:
	## A fenda do terceiro nivel corre pelo chao.
	for i in 6:
		var o := at + dir * (2.0 + i * 2.3)
		get_tree().create_timer(0.06 * i, false).timeout.connect(func() -> void:
			if not is_instance_valid(self) or not World.me:
				return
			Fx.hue = (p as Rex).g.hue
			var q := World.me.on(o.x, o.z)
			if absf(q.y - at.y) < 5:
				Vfx.burst(World.me.biome.soil, q, 1.8, 12, 7)
				Vfx.flames(q, 1.4, 10, 9)
				Vfx.mark(q, World.me.up(q.x, q.z), 2.4)
				Fx.lamp(q + Vector3.UP, LAVA, 9, 5, 0.3)
				Sfx.at("boom", q, -8, 1.2)
				pool(q, 1.5, 3.0)
				g.blast(q + Vector3.UP * 0.6, 2.8, 62, 10, 0.2)
			Fx.hue = 0)


func pool(at: Vector3, r: float, t: float) -> void:
	var x := 1.25 if p.n("obsidiana") else 1.0
	if pools.size() > 24:
		pools.pop_front()
	pools.append({p = at, r = r * sqrt(x), t = t, k = x})
	Vfx.fire(at, r * 0.55, t, 0, 0.35)


func trod(at: Vector3) -> void:
	## Cada apoio do Rex no chao.
	if has("solo"):
		pool(at, 1.3, 3.0)
	elif form() and has("tita"):
		pool(at, 2.2, 2.5)
	if form() and has("tita"):
		Vfx.burst(World.me.biome.soil, at, 1.4, 5, 6)


func burn_pools(d: float) -> void:
	if pools.is_empty():
		return
	for i in range(pools.size() - 1, -1, -1):
		pools[i].t -= d
		if pools[i].t <= 0:
			pools.remove_at(i)
	pool_t -= d
	if pool_t > 0:
		return
	pool_t = 0.3
	for e: Foe in get_tree().get_nodes_in_group("foe"):
		if e.dead or e.flies() or e.friend >= 0:
			continue
		for q in pools:
			if ((e.closest(q.p) - q.p) * Vector3(1, 0.5, 1)).length() < q.r + e.size * 0.3:
				var f := e.flash
				g.hurt(e, 13 * q.k, Vector3.ZERO, e.closest(q.p), 0.1)
				if is_instance_valid(e) and not e.dead:
					e.flash = maxf(f, 0.3)
					(p as Rex).warm_up(e, 8 * p.power)
				break


func whip() -> void:
	## A ponta das duas correntes acerta quem estiver perto.
	var f := g.near(p.chest(), 8.0 * big)
	if not f:
		whip_cd = 0.3
		return
	whip_cd = 3.0
	whips.append({f = f, t = 0.0, hit = false, a = p.chest(), s = 1.0 if randf() < 0.5 else -1.0})
	Sfx.at("corte_r", p.chest(), -2, 0.8)


func lash(d: float) -> void:
	for i in range(whips.size() - 1, -1, -1):
		var w := whips[i]
		w.t += d
		if not is_instance_valid(w.f) or w.t > 0.34:
			whips.remove_at(i)
			continue
		var to: Vector3 = w.f.mid()
		var x := clampf(w.t / 0.18, 0, 1)
		var gl := (p as Rex).g
		for s in 2:
			var from: Vector3 = gl.skel.global_transform * gl.skel.get_bone_global_pose(gl.skel.find_bone(["hand.L", "hand.R"][s])).origin
			var tip := from.lerp(to, x)
			var bow := (to - from).cross(Vector3.UP).normalized() * (1.0 if s else -1.0) * sin(x * PI) * 1.8 + Vector3.UP * sin(x * PI) * 1.2
			var last := from
			for j in range(1, 9):
				var u := j / 8.0
				var q := from.lerp(tip, u) + bow * sin(u * PI)
				Fx.beam(last, q, Color(0.55, 0.42, 0.34) if j % 2 else Fx.EMBER, 0.085, 0.05)
				last = q
		if not w.hit and x >= 1:
			w.hit = true
			var z := 1.25 if p.n("obsidiana") else 1.0
			Fx.boom(to, Fx.EMBER, 2.2 * z)
			Vfx.flames(to, 0.9, 6, 5)
			Sfx.at("impacto", to, 0, 1.1)
			Fx.jolt(0.25, to)
			g.blast(to, 2.4 * z, 54 * z, 9, 0.4)
			if is_instance_valid(w.f) and not w.f.dead:
				p.ignite(w.f, 14 * p.power)


func throw_spear() -> void:
	## Lanca de Obsidiana, no lugar da Pedrada.
	var r := p as Rex
	p.spend_lance(p.waits.lance)
	p.aim_t = maxf(p.aim_t, 0.6)
	p.track()
	r.strike_in = -1
	p.fire_t = maxf(p.fire_t, 0.34)
	r.g.swing(1, 1.5)
	Sfx.ui("dash", -8)
	get_tree().create_timer(0.13, false).timeout.connect(func() -> void:
		if not is_instance_valid(self) or not p.alive:
			return
		var a := p.chest() + Vector3.UP * 0.5
		var dir := (p.aim_point() - a).normalized()
		Apex.heed(p, a, dir, 85.0)
		var m := Pecas.put(self, "lanca")
		m.global_transform = Transform3D(Basis.looking_at(-dir, Vector3.UP if absf(dir.y) < 0.98 else Vector3.RIGHT), a)
		spears.append({p = a, v = dir * 85.0, t = 0.0, m = m, f = null, off = Vector3.ZERO, stuck = -1.0})
		Sfx.at("soco", a, -4, 1.4)
		p.kick += 0.02)


func fly_spears(d: float) -> void:
	for i in range(spears.size() - 1, -1, -1):
		var s := spears[i]
		s.t += d
		if s.stuck >= 0:
			s.stuck += d
			if is_instance_valid(s.f) and not s.f.dead:
				s.p = s.f.mid() + s.off
				if is_instance_valid(s.m):
					s.m.global_position = s.p
			if randf() < d * 30:
				Fx.sparks(s.p, LAVA, 3, 4, 0.05, 0.3)
			if s.stuck > 0.9:
				var z := 1.25 if p.n("obsidiana") else 1.0
				Fx.hue = (p as Rex).g.hue
				Fx.boom(s.p, Fx.EMBER, 4.4 * z)
				Vfx.flames(s.p, 1.6, 12, 8)
				Vfx.burst("pedra", s.p, 1.6, 16, 6)
				Fx.hue = 0
				Sfx.at("boom", s.p, 0, 1.0)
				Fx.jolt(0.45, s.p)
				p.by = "lance"
				g.blast(s.p, 4.0 * z, 110 * z, 12, 0.5)
				p.by = ""
				if is_instance_valid(s.m):
					s.m.queue_free()
				spears.remove_at(i)
			continue
		s.v.y -= 7 * d
		var a: Vector3 = s.p
		var b: Vector3 = a + s.v * d
		var dir: Vector3 = s.v.normalized()
		var h := p.ray(a, b, 1 | 4)
		var gap := a.distance_to(h.position) if h else a.distance_to(b)
		var e: Foe = p.head_on(a, dir, gap)
		var skull := e != null
		if not e and h:
			e = h.collider as Foe
		if not e:
			for f: Foe in get_tree().get_nodes_in_group("foe"):
				if f.dead or f.friend >= 0 or f == p.carried:
					continue
				var m := f.closest(Geometry3D.get_closest_point_to_segment(f.mid(), a, b))
				if Geometry3D.get_closest_point_to_segment(m, a, b).distance_to(m) < 0.6 + f.size * 0.4:
					e = f
					break
		Vfx.puff(a, -dir * 2, 0.1, 0.3, 0.3, Color.WHITE, true)
		s.p = b
		if is_instance_valid(s.m):
			s.m.global_transform = Transform3D(Basis.looking_at(-dir, Vector3.UP if absf(dir.y) < 0.98 else Vector3.RIGHT), b)
		if e or h:
			s.stuck = 0.0
			s.p = (e.head_at() if skull else e.closest(a)) if e else h.position
			Sfx.at("impacto", s.p, 0, 1.3)
			if e:
				s.f = e
				s.off = s.p - e.mid()
				if p.real():
					Feats.shot(skull)
				e.slow(1.6 * k(), 0.0)
				p.by = "lance"
				p.strike(e, 74 * k(), dir * 2, s.p, 1.0)
				p.by = ""
				if is_instance_valid(e) and not e.dead:
					p.ignite(e, 20 * p.power)
			else:
				World.me.chop(h, 60 * p.brawn(), dir)
		elif s.t > 3:
			if is_instance_valid(s.m):
				s.m.queue_free()
			spears.remove_at(i)


func embers(d: float) -> void:
	## Brasa rasteira: corre e queima ate reacender ou apagar.
	if ember_t <= 0:
		return
	ember_t -= d
	p.hp = 1.0
	p.shield = 0.0
	if p.hero:
		p.hero.scale = Vector3.ONE * 0.34
	if randf() < d * 40:
		Vfx.puff(p.global_position + Vfx.around(Vector3.UP, 1.5) * 0.5 + Vector3.UP * 0.4, Vector3.UP * 3, 0.2, 0.8, 0.5, Color.WHITE, true, 1.0, 2.0)
	ember_b -= d
	if ember_b <= 0:
		ember_b = 0.25
		Fx.ring(p.global_position + Vector3.UP * 0.2, LAVA, 6.5, 0.3)
		for e: Foe in get_tree().get_nodes_in_group("foe"):
			if not e.dead and e.friend < 0 and e.closest(p.chest()).distance_to(p.chest()) < 6.5:
				g.hurt(e, 46, Vector3.ZERO, e.mid(), 0.1)
	if ember_t <= 0 and not p.remote:
		tell("brasa_fim", false)
		ember_off(false)


# ------------------------------------------------------------------ Crianca da Lua

func deep(e: Foe, dir: Vector3) -> float:
	## Golpe Visceral: quanto multiplica este golpe de espada.
	if not has("visceral") or deep_cd > 0 or p.remote:
		return 1.0
	var open := e.cold > 0 or e.state in ["stagger", "down", "stun", "caido"] or e.lag > 0 and e.lag_k < 0.1
	var back := (dir * Vector3(1, 0, 1)).normalized().dot(Vector3(sin(e.yaw), 0, cos(e.yaw))) > 0.55
	if not open and not back:
		return 1.0
	deep_cd = 1.6
	p.mend(15 * k())
	Fx.hitstop(110)
	Fx.jolt(0.6)
	Fx.sparks(e.mid(), SANGUE, 50, 15, 0.09, 0.9, dir, 40, -12)
	Fx.flash(e.mid(), SANGUE, 1.6, 0.16)
	Sfx.at("sangue_estoura", e.mid(), 4, 0.9)
	return 2.5 if e.boss else 5.0


func whoosh() -> void:
	## Cada corte de espada que comeca.
	if form() and has("rainha"):
		var dir := (p as Crianca).flat_look()
		g.waves.append({k = "lua", p = p.global_position + dir * 1.5, d = dir, t = 0.0, seen = [], y = p.global_position.y, dmg = 52.0})
		Sfx.at("asa", p.chest(), -4, 1.4)


func shade(e: Foe, dmg: float, at: Vector3) -> void:
	## Sombra Gemea: repete o golpe com atraso.
	if not has("sombra") or p.remote:
		return
	get_tree().create_timer(0.24, false).timeout.connect(func() -> void:
		if is_instance_valid(self) and is_instance_valid(e) and not e.dead and p.alive:
			Fx.sparks(at, ROXO, 10, 7, 0.06, 0.4)
			g.hurt(e, dmg * 0.4, Vector3.ZERO, e.closest(at), 0.2))


func hatch() -> void:
	## Caveiras Famintas.
	Sfx.at("lamento", p.chest(), -6, 1.7)
	for i in 3:
		var n := Node3D.new()
		add_child(n)
		var s := Sprite3D.new()
		s.texture = load("res://assets/ui/caveira.png")
		s.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		s.pixel_size = 0.62 / 128
		s.modulate = Color(1.0, 0.45, 0.35)
		n.add_child(s)
		n.add_child(Lingua.make([[Vector3(0, -0.1, 0), Vector3.UP, 0.8, 0.26]]))
		var a := p.yaw + (i - 1) * 0.9
		var at := p.chest() + Vector3.UP * 0.5
		n.global_position = at
		skulls.append({m = n, p = at, v = Vector3(-sin(a), 0.8, -cos(a)) * 9, t = -0.1 * i, f = null, ate = 0})


func fly_skulls(d: float) -> void:
	for i in range(skulls.size() - 1, -1, -1):
		var s := skulls[i]
		s.t += d
		if not is_instance_valid(s.f) or s.f.dead:
			s.f = null
			if s.t > 0.35:
				var others := []
				for o in skulls:
					if o != s and is_instance_valid(o.f):
						others.append(o.f)
				s.f = g.near(s.p, 30.0, others)
				if not s.f:
					s.f = g.near(s.p, 30.0)
		var want: Vector3 = (s.f.mid() - s.p).normalized() * 21 if s.f else (p.chest() + Vector3(sin(clock * 3 + i * 2), 1.0, cos(clock * 3 + i * 2)) * 1.6 - s.p) * 4
		s.v = (s.v as Vector3).lerp(want, 1 - exp(-6 * d))
		s.p += s.v * d
		s.m.global_position = s.p
		if randf() < d * 16:
			Fx.sparks(s.p, SANGUE, 2, 1.5, 0.05, 0.4)
		if s.f and s.f.closest(s.p).distance_to(s.p) < 0.9 + s.f.size * 0.3:
			g.hurt(s.f, 52, s.v.normalized() * 4, s.p, 0.4)
			Fx.boom(s.p, SANGUE, 1.8)
			Sfx.at("osso", s.p, -4, 1.4)
			s.ate += 1
			s.t = 0.0
			s.v = Vfx.around(Vector3.UP, 1.0) * 12
			s.f = null
			if s.ate >= 3:
				s.t = 99
		if s.t > 9:
			Fx.flash(s.p, SANGUE, 0.5, 0.12)
			s.m.queue_free()
			skulls.remove_at(i)


func phases(d: float) -> void:
	moon_t -= d
	if moon_t <= 0:
		moon_t = 15.0
		moon = (moon + 1) % 4
		tell("lua", moon)
		Fx.ring(p.global_position + Vector3.UP * 0.3, Color(0.7, 0.8, 1.0), 5, 0.6)
		Sfx.at("sino", p.chest(), -14, 1.3)
		if p.hud:
			p.hud.say(LUAS[moon])
	if moon == 3:
		p.mend(4 * k() * d)
	if not is_instance_valid(moon_):
		moon_ = MeshInstance3D.new()
		var s := SphereMesh.new()
		s.radius = 0.16
		s.height = 0.32
		s.radial_segments = 24
		s.rings = 12
		moon_.mesh = s
		var m := ShaderMaterial.new()
		m.shader = load("res://shaders/fase_lua.gdshader")
		moon_.material_override = m
		moon_.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(moon_)
	(moon_.material_override as ShaderMaterial).set_shader_parameter("fase", float(moon) + 1.0 - moon_t / 15.0)


func trident(from: Vector3, end: Vector3, hit_: bool) -> void:
	## Raio Trino: dois raios a mais, cada um atras do seu alvo. Chamado a cada mordida do raio.
	if not has("tres_raios"):
		return
	var dir := (end - from).normalized()
	while rays.size() < 2:
		var r := Raio.new()
		add_child(r)
		rays.append(r)
	var seen := []
	for e: Foe in get_tree().get_nodes_in_group("foe"):
		if not e.dead and Geometry3D.get_closest_point_to_segment(e.mid(), from, end).distance_to(e.mid()) < 0.6 + e.size * 0.7:
			seen.append(e)
	for i in 2:
		var best: Foe = null
		var bd := 0.72
		for e: Foe in get_tree().get_nodes_in_group("foe"):
			if e.dead or e in seen or e.friend >= 0 or e.spared():
				continue
			var v := e.mid() - from
			var x := v.normalized().dot(dir)
			if v.length() < 45 and x > bd and not p.ray(from, e.mid(), 1):
				best = e
				bd = x
		rays[i].set_meta("alvo", best)
		if not best or not hit_:
			continue
		seen.append(best)
		p.by = "lance"
		p.strike(best, 9 * k(), dir, best.mid(), 0.2)
		p.by = ""
		var next := g.near(best.mid(), 11.0, seen)
		if next:
			Fx.bolt(best.mid(), next.mid(), SANGUE)
			g.hurt(next, 7, Vector3.ZERO, next.mid(), 0.1)


func ray_show() -> void:
	## Todo quadro, junto com o desenho do raio principal.
	var c := p as Crianca
	if rays.is_empty():
		return
	if c.ray_t < c.RAY_UP or not p.alive:
		for r in rays:
			if r.core.visible or r.ball.visible:
				r.off()
		return
	var from := c.g.palm_at()
	var main_ := (c.ray_end - from).normalized()
	for i in 2:
		var f: Variant = rays[i].get_meta("alvo") if rays[i].has_meta("alvo") else null
		var to: Vector3
		if is_instance_valid(f) and not f.dead:
			to = f.mid()
		else:
			var dir := main_.rotated(Vector3.UP, 0.16 if i else -0.16)
			var h := p.ray(from, from + dir * 40, 1)
			to = h.position if h else from + dir * 40
		rays[i].lay(from, to, 0.075, 0.2)


# ------------------------------------------------------------------ Protetor da Paz

func guardian(d: float) -> void:
	var z := p as Paz
	# Punho Vortice
	if has("vortice") and z.punch_t >= 0 and z.punch_t < 0.30:
		for o in get_tree().get_nodes_in_group("orb"):
			if o is Orb and not (o as Orb).mine and (o as Orb).global_position.distance_to(p.chest()) < 7.5:
				(o as Orb).turned(p, k())
				Fx.beam((o as Orb).global_position, p.chest(), LUZ, 0.06, 0.2)
				Sfx.at("choque", p.chest(), -6, 1.5)
	# Minas
	if has("minas") and not z.giant() and p.is_on_floor() and Vector2(p.velocity.x, p.velocity.z).length() > 3:
		mine_cd -= d
		if mine_cd <= 0:
			mine_cd = 5.0
			if mines.size() >= 3:
				blow_mine(0)
			var at := World.me.on(p.global_position.x, p.global_position.z)
			var m := Pecas.put(self, "mina")
			m.global_position = at + Vector3.UP * 0.05
			mines.append({p = at, m = m, t = 0.0})
			Sfx.at("encaixe", at, -8, 1.6)
	# Canhao Rotativo
	if has("rotativo") and not z.giant():
		var on: bool = p.cmd.fire and z.punch_t < 0 and cut_t < 0
		spin = move_toward(spin, 1.0 if on else 0.0, d / 0.6)
		spin_a += spin * d * 34
		if on:
			p.aim_t = 1.1
			p.hero.pose.aim = 1.0
			if spin < 1 and randf() < d * 18:
				Sfx.at("servo", p.chest(), -14, 1.0 + spin)
	# Enxame
	if has("enxame"):
		swarm_cd -= d * (1.25 if p.n("reator") else 1.0)
		if swarm_cd <= 0:
			swarm()
	# Lamina de Plasma
	if cut_t >= 0:
		plasma_cut(d)
	# Propulsor de Assalto
	for e in rammed.keys():
		rammed[e] -= d
		if rammed[e] <= 0 or not is_instance_valid(e):
			rammed.erase(e)
	if has("assalto") and z.flying and p.velocity.length() > 13:
		var dir := p.velocity.normalized()
		for e: Foe in get_tree().get_nodes_in_group("foe"):
			if e.dead or e in rammed or e.friend >= 0 or e == p.carried:
				continue
			var v := e.closest(p.chest()) - p.chest()
			if v.length() < 2.3 + e.size * 0.3 and (v.length() < 1.2 or v.normalized().dot(dir) > 0.1):
				rammed[e] = 1.0
				g.hurt(e, Paz.TIRO * 2.0, dir * 16 + Vector3.UP * 5, p.chest() + v, 0.6)
				Fx.boom(p.chest() + v, z.tint(), 3)
				Fx.jolt(0.5)
				Fx.hitstop(40)
				Sfx.at("martelo", p.chest(), 0, 1.3)
		if randf() < d * 30:
			Fx.beam(p.chest() + Vfx.around(Vector3.UP, 1.5), p.chest() - dir * 3, z.tint(), 0.05, 0.16)
	# Domo de Apoio
	if has("domo"):
		dome_cd -= d
		if dome_cd <= 0:
			if g.near(p.global_position, 25.0):
				dome_cd = 45.0
				domes.append({p = World.me.on(p.global_position.x, p.global_position.z) if p.is_on_floor() else p.global_position, t = 0.0, m = null})
				Sfx.at("barreira", p.global_position, 2, 0.9)
			else:
				dome_cd = 0.5


func spun() -> bool:
	## Tiro do Canhao Rotativo. Verdadeiro quando cuidou do disparo.
	if not has("rotativo"):
		return false
	if spin < 0.98:
		return true
	p.fire_t = 0.085 / p.quick()
	p.shots += 1
	p.aim_t = 1.1
	p.track()
	var a := p.chest()
	var dir := (p.aim_point() - a).normalized()
	dir = (dir + Vector3(randf_range(-1, 1), randf_range(-1, 1), randf_range(-1, 1)) * 0.014).normalized()
	var h := p.ray(a, a + dir * 200, 1 | 4)
	var skull := p.head_on(a, dir, a.distance_to(h.position) if h else 200.0)
	if skull and (not h or h.collider != skull):
		h = {collider = skull, position = skull.head_at() - dir * skull.head_r() * 0.6, normal = -dir}
	if p.real() and p.shots % 3 == 0:
		Feats.shot(skull != null)
	var end: Vector3 = h.position if h else a + dir * 200
	var c := (p as Paz).tint()
	p.hero.queue.append(func() -> void:
		var m := p.hero.muzzle_at()
		Fx.beam(m, end, c, 0.05, 0.08)
		Fx.flash(m, c, 0.34, 0.05)
		Fx.lamp(m, c, 6, 3, 0.06))
	p.hero.pose.recoil = 0.8
	p.kick += 0.004
	Fx.jolt(0.09)
	Sfx.at("shot", a, -5, randf_range(0.72, 0.82))
	if not h:
		return true
	Fx.sparks(end, c, 5, 7, 0.05, 0.25, h.normal, 55)
	if h.collider is Foe:
		var f: float = h.collider.flash
		p.strike(h.collider, 15 * (1.3 if p.violet else 1.0) * k(), dir * 1.6, end, 0.35)
		if is_instance_valid(h.collider) and not h.collider.dead:
			h.collider.flash = maxf(f, 0.4)
	else:
		Vfx.impact(p.surface(h), end, h.normal, 0.9)
		World.me.chop(h, 15 * p.brawn(), dir)
		World.me.thaw(end, 0.7)
	return true


func swarm() -> void:
	var all: Array[Foe] = []
	var seen := []
	for i in 6:
		var f := g.near(p.global_position, 36.0, seen)
		if not f:
			break
		seen.append(f)
		all.append(f)
	if all.is_empty():
		swarm_cd = 0.5
		return
	swarm_cd = 8.0
	var at := p.chest() + Vector3.UP * (0.5 if not (p as Paz).giant() else 2.5)
	for i in 6:
		var f := all[i % all.size()]
		var a := i * TAU / 6
		g.shots.append({k = "missil", p = at, v = Vector3(cos(a) * 0.8, 1.4, sin(a) * 0.8).normalized() * 26.0, t = 0.0, dmg = 44.0, seen = [], jumps = 0, goal = f, aim = Vector3.UP})
	Fx.flash(at, LUZ, 0.8, 0.14)
	Sfx.at("lance", at, 0, 0.9)
	Sfx.at("dash", at, -4, 1.3)


func plasma_start() -> bool:
	## Lamina de Plasma, no lugar do soco.
	if not has("plasma2"):
		return false
	if cut_t >= 0:
		return true
	p.spend_lance(p.waits.lance)
	cut_t = 0.0
	cut_seen.clear()
	var v := p.aim_point() - p.chest()
	cut_dir = (v * Vector3(1, 0, 1)).normalized() if p.is_on_floor() else v.normalized()
	p.aim_t = 0.7
	p.track()
	p.fire_t = maxf(p.fire_t, 0.45)
	if not is_instance_valid(plasma):
		plasma = Pecas.put(self, "lamina_plasma")
	plasma.visible = true
	Sfx.at("soco_foguete", p.chest(), 1, 1.3)
	Sfx.at("espada", p.chest(), 2, 0.8)
	return true


func plasma_cut(d: float) -> void:
	cut_t += d
	var c := (p as Paz).tint() if p.violet else LUZ
	if cut_t < 0.28:
		p.velocity = cut_dir * 43.0
		p.fall_v = 0
		var o := p.chest()
		for e: Foe in get_tree().get_nodes_in_group("foe"):
			if e.dead or e in cut_seen or e.friend >= 0 or e == p.carried:
				continue
			var m := e.closest(o + cut_dir * 1.5)
			if m.distance_to(o + cut_dir * 1.5) < 2.9 + e.size * 0.3:
				cut_seen.append(e)
				p.by = "lance"
				p.strike(e, 235 * k(), cut_dir * 6 + Vector3.UP * 4, m, 1.0)
				p.by = ""
				Fx.sparks(m, c, 26, 13, 0.07, 0.5, cut_dir, 40)
				Fx.hitstop(40)
				Sfx.at("impacto", m, 0, 1.3)
		Fx.beam(o - cut_dir * 1.2, o + cut_dir * 1.5, c, 0.5, 0.22)
		World.me.raze(o + cut_dir * 1.5, 2.2, 160 * p.brawn())
	elif cut_t - d < 0.28:
		p.velocity = cut_dir * 7
		Pecas.arc(self, p.chest() + cut_dir * 0.5, cut_dir, 0.1, 3.2, c, 0.28)
		Fx.jolt(0.5)
	if cut_t > 0.55:
		cut_t = -1
		if is_instance_valid(plasma):
			plasma.visible = false


func blow_mine(i: int) -> void:
	var q := mines[i]
	var at: Vector3 = q.p + Vector3.UP * 0.5
	Fx.boom(at, LUZ, 4.2)
	Fx.lamp(at, LUZ, 12, 6, 0.3)
	Sfx.at("boom", at, -3, 1.3)
	if is_instance_valid(q.m):
		q.m.queue_free()
	mines.remove_at(i)
	g.blast(at, 4.2, 125, 11, 0.3)


func tend_mines(d: float) -> void:
	for i in range(mines.size() - 1, -1, -1):
		var q := mines[i]
		q.t += d
		if q.t < 0.6:
			continue
		if fmod(q.t, 1.2) < d:
			Fx.flash(q.p + Vector3.UP * 0.25, LUZ, 0.35, 0.12)
		for e: Foe in get_tree().get_nodes_in_group("foe"):
			if not e.dead and e.friend < 0 and not e.spared() and ((e.closest(q.p) - q.p) * Vector3(1, 0.6, 1)).length() < 2.4:
				blow_mine(i)
				break


func tend_domes(d: float) -> void:
	for i in range(domes.size() - 1, -1, -1):
		var q := domes[i]
		q.t += d
		if not is_instance_valid(q.m):
			q.m = Pecas.dome(self, 8.0)
			q.m.global_position = q.p
		var x := smoothstep(0.0, 0.35, q.t) * smoothstep(6.0 * k(), 6.0 * k() - 0.4, q.t)
		(q.m as Node3D).scale = Vector3.ONE * maxf(x, 0.01)
		for o in get_tree().get_nodes_in_group("orb"):
			if o is Orb and not (o as Orb).mine and (o as Orb).global_position.distance_to(q.p) < 8.3 * x:
				Fx.flash((o as Orb).global_position, LUZ, 0.9, 0.16)
				Fx.sparks((o as Orb).global_position, LUZ, 8, 5)
				Sfx.at("barreira", (o as Orb).global_position, -10, 1.6)
				o.queue_free()
		if q.t > 6.0 * k():
			q.m.queue_free()
			domes.remove_at(i)


# ------------------------------------------------------------------ Desenho das pecas que seguem o corpo

func _process(d: float) -> void:
	if not p.hero or not p.is_inside_tree():
		return
	var o := p.get_global_transform_interpolated().origin
	var b := Basis(Vector3.UP, p.facing)
	var tall_ := p.bust * big
	if p is Paz and (p as Paz).giant():
		tall_ = K9.BUST + 1.0
	for i in wings.size():
		var w := wings[i]
		if not is_instance_valid(w):
			continue
		var s: float = w.get_meta("lado")
		var beat := sin(clock * (3.0 if gliding else 5.0)) * (0.10 if gliding else 0.22)
		w.global_transform = Transform3D(b * Basis(Vector3.UP, s * 0.25) * Basis(Vector3.BACK, s * (0.35 + beat)), o + Vector3.UP * (tall_ + 0.1) - b.z * 0.18)
	for n in guns:
		if not is_instance_valid(n):
			continue
		var s: float = n.get_meta("lado")
		var kick: float = n.get_meta("coice") if n.has_meta("coice") else 0.0
		n.set_meta("coice", maxf(kick - d * 6, 0))
		var giant := p is Paz and (p as Paz).giant()
		var dir := -Basis.from_euler(Vector3(p.pitch, p.yaw, 0)).z
		var at := o + Vector3.UP * (tall_ + (0.28 if not giant else 1.4)) + b * Vector3((0.42 if not giant else 2.3) * s, 0, -0.12)
		n.global_transform = Transform3D(Basis.looking_at(-dir, Vector3.UP).scaled(Vector3.ONE * (1.0 if not giant else 2.6)), at - dir * kick * 0.15)
	if is_instance_valid(moon_):
		var a := clock * 0.7
		moon_.global_position = o + b * Vector3(0.55, 0, -0.1) + Vector3.UP * (p.tall + 0.25 + sin(a * 2) * 0.05)
	if has("katana") and p.alive:
		if not is_instance_valid(saber):
			saber = Pecas.put(self, "katana")
		var on := p.aim_t > 0 and p.dash_t <= 0
		saber.visible = on
		if on:
			p.hero.queue.append(func() -> void:
				if is_instance_valid(saber):
					var m := p.hero.muzzle_at()
					var dir := (p.aim_at - p.chest()).normalized()
					saber.global_transform = Transform3D(Basis.looking_at(-dir, Vector3.UP if absf(dir.y) < 0.98 else Vector3.RIGHT), m))
	if has("satelite2") and load_t > 0.05:
		if not is_instance_valid(orb_):
			orb_ = MeshInstance3D.new()
			var s := SphereMesh.new()
			s.radius = 1
			s.height = 2
			s.radial_segments = 20
			s.rings = 10
			orb_.mesh = s
			orb_.material_override = Fx.soft
			orb_.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			orb_.set_instance_shader_parameter("ink", LUZ)
			add_child(orb_)
		orb_.visible = true
		p.hero.queue.append(func() -> void:
			if is_instance_valid(orb_):
				orb_.global_position = p.hero.muzzle_at()
				orb_.scale = Vector3.ONE * (0.05 + 0.24 * charge()) * (1 + 0.08 * sin(clock * 40)))
		if randf() < d * 40 * charge():
			var c := p.hero.muzzle_at()
			var q := c + Vfx.around(Vector3.UP, 1.5) * randf_range(0.6, 1.3)
			Fx.beam(q, q.lerp(c, 0.5), LUZ, 0.02, 0.1)
	elif is_instance_valid(orb_):
		orb_.visible = false
	if has("carga2") and load_t > 0.25 and p is Rex:
		var gl := (p as Rex).g
		var at: Vector3 = gl.skel.global_transform * gl.skel.get_bone_global_pose(gl.skel.find_bone("hand.R")).origin
		Fx.lamp(at, LAVA, 6 + 6 * charge(), 2 + 5 * charge(), 0.06)
		if randf() < d * 40:
			Vfx.puff(at, Vector3.UP * 1.5, 0.15, 0.35 + 0.5 * charge(), 0.3, Color.WHITE, true, 1.0, 2.0)
	if has("rotativo") and not (p as Paz).giant() and p.alive:
		if not is_instance_valid(barrel):
			barrel = Pecas.put(self, "canos")
		barrel.visible = p.aim_t > 0
		if barrel.visible:
			p.hero.queue.append(func() -> void:
				if is_instance_valid(barrel):
					var dir := (p.aim_at - p.chest()).normalized()
					barrel.global_transform = Transform3D(Basis.looking_at(-dir, Vector3.UP if absf(dir.y) < 0.98 else Vector3.RIGHT) * Basis(Vector3.BACK, spin_a), p.hero.muzzle_at() - dir * 0.22))
	elif is_instance_valid(barrel):
		barrel.visible = false
	if is_instance_valid(plasma) and plasma.visible:
		var x := smoothstep(0.24, 0.42, cut_t)
		var dir := cut_dir.rotated(Vector3.UP, lerpf(0.9, -1.2, x))
		var side := b * Vector3(0.45, 0, 0.35)
		plasma.global_transform = Transform3D(Basis.looking_at(-dir, Vector3.UP if absf(dir.y) < 0.98 else Vector3.RIGHT), o + Vector3.UP * (p.bust - 0.15) + side)

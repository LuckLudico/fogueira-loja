class_name Achados
extends Node3D
## Itens da versao 41: tudo o que eles fazem. Um por jogador. Cada funcao e chamada de um ponto so do jogador.

const PRATA := Color(0.80, 0.90, 1.0)
const OURO := Color(1.0, 0.84, 0.45)
const SOM := Color(0.95, 0.88, 0.70)
const PAZ_ := 6.0                 # segundos sem bater nem apanhar para a luta acabar

var p: Player
var fight := 0.0                  # segundos que ainda contam como luta
var fight_t := 0.0                # ha quanto tempo esta luta dura
var calm_t := 9.0                 # segundos sem atacar
var pao_cd := 0.0
var casca_ok := true
var still_t := 0.0
var fence := false                # o proximo golpe depois do impulso
var fence_t := 0.0
var was_dash := false
var ward := 0.0                   # Elmo do Vazio
var rain := 5.0                   # Lamina dos Caidos
var souls := 0                    # Lamina do Juramento
var beat := 0                     # Tubo do Orgao
var stop_cd := 30.0               # Ampulheta
var springs := 0                  # Mola Solta
var hidden := false               # Pomba de Papel
var ghost_: Vulto
var aided := 0                    # Kit de Socorro: mundo em que ja usou
var under := false                # debaixo de um teto
var look_t := 0.0
var stares := {}                  # Palpebra: quem esta mirando em mim, e ha quanto tempo
var pals := 0
var star_was := 0.0
var bound: Dictionary = {}        # Mapa Rabiscado: {n, p}
var extra := ""                   # Segunda Helice
var blades: Array[Dictionary] = []


func _init(who: Player) -> void:
	p = who


func _ready() -> void:
	top_level = true
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF


func n(id: String) -> int:
	return p.n(id)


static func day() -> bool:
	return World.hour < World.DAY


func tell(what: String, at: Vector3, a := 0.0) -> void:
	if not p.remote:
		p.tell_("achado", [what, at, a])
	show_(what, at, a)


func show_(what: String, at: Vector3, a := 0.0) -> void:
	## Imagem e som, iguais em todos os PCs.
	match what:
		"sino":
			Sfx.at("temple", at, -4, 2.2)
			Fx.ring(at, OURO, 6, 0.6)
			Fx.flash(at, OURO, 1.0, 0.15)
			if p.remote:
				p.gear.mais.slow_around(at, 6.0, 2.0, 0.6)
		"elmo":
			Sfx.at("choque", at, -2, 0.8)
			Fx.ring(at, PRATA, 2.6, 0.4)
			Fx.sparks(at, PRATA, 26, 7, 0.06, 0.5)
		"caidos":
			blade(at, 5.2, 0.34)
		"jura":
			cut_line(at, a)
		"tubo":
			Sfx.at("temple", at, -6, 0.6)
			Fx.ring(at, SOM, 6.5, 0.45)
			Fx.ring(at + Vector3.UP * 0.5, SOM, 4.5, 0.6)
		"ampulheta":
			Sfx.at("crio", at, 0, 0.5)
			Fx.ring(at, OURO, 10, 0.9)
			Fx.sparks(at, OURO, 40, 3, 0.07, 1.6, Vector3.UP, 180, 0.0)
			if p.remote:
				p.gear.mais.slow_around(at, 10.0, 2.0, 0.05)
		"pomba":
			Sfx.at("crio", at, -12, 2.0)
			for i in 7:
				Vfx.puff(at + Vfx.around(Vector3.UP, 1.5) * 0.5, Vfx.around(Vector3.UP, 1.0) * 1.2, 0.12, 0.5, 0.8, Color(0.95, 0.96, 1.0))
		"socorro":
			Sfx.at("item", at, -4, 1.2)
			Fx.ring(at, Color(0.55, 1.0, 0.65), 3, 0.6)
		"chama":
			Fx.hue = 4
			Vfx.flames(at, 0.9, 6, 4)
			Fx.hue = 0


# ------------------------------------------------------------------ Numeros

func might(e: Foe) -> float:
	## Quanto o golpe cresce. Entra em Player.strike, uma vez por golpe.
	var x := 1.0
	if n("vela") and (not day() or under):
		x += 0.06 * n("vela")
	if n("jura"):
		x += 0.40 * n("jura")
	if n("mochila"):
		x += 0.01 * n("mochila") * p.items.keys().filter(func(q: String) -> bool: return p.items[q] > 0).size()
	if n("aurora") and day():
		x += 0.20 * n("aurora")
	if n("laco"):
		x += 0.10 * n("laco") * pals
	if n("mola"):
		x += 0.08 * n("mola") * springs
	if n("esgrima") and fence:
		x += 0.60 * n("esgrima")
	if hidden:
		x += 1.0
	if n("palpebra") and stares.get(e, 0.0) >= 3.0:
		x += 0.15 * n("palpebra")
	if n("bigorna") and (e.flies() or not e.is_on_floor() and e.velocity.y != 0 or e.push.length() > 9):
		x += 0.50 * n("bigorna")
	if n("cronometro") and (e.boss or e.elite) and clock_of(e) < 12.0:
		x += 0.40 * n("cronometro")
	return x


func clock_of(e: Foe) -> float:
	## Segundos desde o primeiro golpe que ele levou.
	if not e.has_meta("t41"):
		e.set_meta("t41", Time.get_ticks_msec())
	return (Time.get_ticks_msec() - int(e.get_meta("t41"))) / 1000.0


func quick() -> float:
	## Agulha de Vitrola: sobe com a luta.
	if not n("agulha"):
		return 0.0
	return minf(fight_t * 0.01, 0.12 + 0.06 * (n("agulha") - 1)) if fight > 0 else 0.0


func pace() -> float:
	return 0.10 * n("mapa") if fight <= 0 else 0.0


func heal_k() -> float:
	return 1.0 + 0.30 * n("lua_partida") if p is Crianca else 1.0


func spill(x: float) -> void:
	## Lua Partida: a cura que passa do maximo vira escudo.
	if x > 0 and p is Crianca and n("lua_partida") and p.shield < p.max_shield():
		if p.shield <= 0:
			p.tell_("escudo")
			p.guard.wake()
		p.shield = minf(p.shield + x, p.max_shield())


func spare_cast() -> bool:
	## Grimorio: a habilidade saiu de graca.
	if p.remote or not n("grimorio") or randf() > 1.0 - pow(0.8, n("grimorio")):
		return false
	Sfx.ui("item", -8, 0)
	Fx.ring(p.global_position + Vector3.UP * 0.3, Color(0.55, 0.45, 1.0), 2.4, 0.5)
	return true


# ------------------------------------------------------------------ Golpes

func landed(e: Foe, x: float, at: Vector3, proc: float) -> void:
	## Um golpe do jogador acertou. Os de pet e de explosao chegam com proc baixo.
	engage()
	if e.boss:
		clock_of(e)
	if proc >= 0.3:
		calm_t = 0
		fence = false
		if hidden:
			reveal()
	if proc <= 0:
		return
	if n("sino") and randf() < 0.08 * n("sino") * proc:
		tell("sino", at)
		p.gear.mais.slow_around(at, 6.0, 2.0, 0.6)
	if n("tubo") and proc >= 0.3:
		beat += 1
		if beat >= 6:
			beat = 0
			tell("tubo", at)
			for f: Foe in get_tree().get_nodes_in_group("foe"):
				var v := f.mid() - at
				if f.dead or f.friend >= 0 or f.spared() or v.length() > 6.0 + f.size:
					continue
				p.gear.hurt(f, 12.0 * n("tubo"), ((v * Vector3(1, 0, 1)).normalized() if v.length() > 0.2 else Vector3.ZERO) * 14 + Vector3.UP * 4, f.mid(), 0.0)
	if n("guizo") and not e.boss and not e.elite and not e.dead and e.hp - x > 0 and e.hp - x < e.full * minf(0.12 + 0.04 * (n("guizo") - 1), 0.28):
		get_tree().create_timer(0.06, false).timeout.connect(func() -> void:
			if is_instance_valid(e) and not e.dead:
				Fx.beam(e.mid() + Vector3(-1.2, 1.4, 0) * e.size, e.mid() + Vector3(1.2, -0.8, 0) * e.size, Color(1, 0.25, 0.2), 0.12, 0.25)
				Sfx.at("espada", e.mid(), -4, 0.8)
				e.hit_by(p.seat)
				e.take(e.hp + 1, Vector3.ZERO, e.mid()))


func engage() -> void:
	if fight <= 0:
		fight_t = 0
		casca_ok = true
		if n("pao") and pao_cd <= 0 and p.alive and not p.remote:
			pao_cd = 15.0
			p.mend(12.0 * n("pao"))
			Fx.sparks(p.chest(), Color(1, 0.85, 0.5), 10, 2.5, 0.05, 0.7, Vector3.UP, 60, 1)
	fight = PAZ_


func shrug(from: Vector3) -> bool:
	## Elmo do Vazio: um golpe inteiro nao conta.
	if not n("elmo_vazio") or ward > 0:
		return false
	ward = maxf(12.0 - 1.5 * (n("elmo_vazio") - 1), 4.0)
	var c := p.chest()
	tell("elmo", c + (from - c).normalized() * 0.7)
	engage()
	return true


func soften() -> float:
	## Quanto do golpe passa.
	var x := 1.0
	if n("casca") and (fight <= 0 or casca_ok):
		x *= pow(0.5, n("casca"))
	if n("escama_alva"):
		x *= maxf(pow(0.8, n("escama_alva")), 0.4)
	if n("laco"):
		x *= maxf(1.0 - 0.05 * n("laco") * pals, 0.5)
	return x


func struck(dmg: float, from: Vector3) -> void:
	## O golpe passou: devolve, queima e marca o comeco da luta.
	engage()
	casca_ok = false
	still_t = 0
	if Proezas.me:
		Proezas.me.hurt(p)
	if not n("torto") and not n("escama_alva"):
		return
	var e := p.gear.near(from, 5.0)
	if not e:
		return
	if n("torto"):
		p.gear.hurt(e, dmg * 0.25 * n("torto"), Vector3.ZERO, e.mid(), 0.0)
		Fx.beam(p.chest(), e.mid(), PRATA, 0.06, 0.2)
	if n("escama_alva"):
		e.hit_by(p.seat)
		e.burn += 14.0 * n("escama_alva") * p.power
		tell("chama", e.mid())


func slain(f: Foe) -> void:
	stares.erase(f)
	if n("jura") and not p.remote:
		souls += 1
		if souls >= 30:
			souls = 0
			var far := p.gear.near(p.global_position, 45.0)
			var dir := ((far.mid() - p.global_position) if far else Basis(Vector3.UP, p.yaw) * Vector3.FORWARD) * Vector3(1, 0, 1)
			tell("jura", p.global_position, atan2(dir.x, dir.z))


func hop() -> void:
	## Pulo no ar.
	if n("mola"):
		springs += 1
		Fx.sparks(p.global_position, OURO, 6, 4, 0.05, 0.4, Vector3.DOWN, 50)


# ------------------------------------------------------------------ Espadas que caem

static func sword(long: float) -> MeshInstance3D:
	## Ponta para baixo, cabo para cima, ponta na origem.
	var m := MeshInstance3D.new()
	if Pecas.ready_("espada_caida"):
		m.mesh = Pecas.mesh("espada_caida")
		m.material_override = Lib.fine(false, 0.45, 5.0, 3.0)
		m.scale = Vector3.ONE * long
		return m
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var lame := Color(0.78, 0.84, 0.92, 1)
	var q := func(z: float, w: float, t: float) -> Array: return [Vector3(-w, 0, z), Vector3(0, -t, z), Vector3(w, 0, z), Vector3(0, t, z)]
	Pecas.prism(st, [q.call(0.0, 0.002, 0.002), q.call(0.10, 0.045, 0.012), q.call(0.74, 0.06, 0.016)], lame)
	Pecas.prism(st, [q.call(0.74, 0.17, 0.03), q.call(0.775, 0.17, 0.03)], Color(0.85, 0.66, 0.30, 1))
	Pecas.prism(st, [q.call(0.775, 0.022, 0.022), q.call(0.96, 0.022, 0.022)], Color(0.25, 0.16, 0.12, 1))
	Pecas.prism(st, [q.call(0.96, 0.04, 0.04), q.call(1.0, 0.03, 0.03)], Color(0.85, 0.66, 0.30, 1))
	st.generate_normals()
	m.mesh = st.commit()
	m.material_override = Lib.toon(2.0, 0.8)
	m.scale = Vector3.ONE * long
	return m


func blade(at: Vector3, long: float, wait: float) -> void:
	## Cai uma espada do ceu e fica fincada um instante.
	var m := sword(long)
	add_child(m)
	m.global_transform = Transform3D(Basis(Vector3.RIGHT, -PI / 2).scaled(Vector3.ONE * long), at + Vector3.UP * 42)
	blades.append({m = m, at = at, t = -wait, fell = false, dmg = 130.0 * n("caidos"), r = 3.2})
	Fx.zone(at, 2.6, wait + 0.1, PRATA)


func cut_line(at: Vector3, turn: float) -> void:
	## A espada do reino desce e corta em linha.
	var dir := Vector3(sin(turn), 0, cos(turn))
	for i in 7:
		var q := at + dir * (4.0 + i * 5.0)
		var m := sword(11.0 if i < 6 else 17.0)
		add_child(m)
		m.global_transform = Transform3D((Basis(dir.cross(Vector3.UP), 0.16) * Basis(Vector3.RIGHT, -PI / 2)).scaled(Vector3.ONE * (11.0 if i < 6 else 17.0)), q + Vector3.UP * 60)
		blades.append({m = m, at = World.me.on(q.x, q.z), t = -0.25 - i * 0.07, fell = false, dmg = 210.0 * maxf(n("jura"), 1), r = 4.6})
	Sfx.at("charge", at, 2, 0.6)


func fall(d: float) -> void:
	for i in range(blades.size() - 1, -1, -1):
		var b := blades[i]
		b.t += d
		if not is_instance_valid(b.m):
			blades.remove_at(i)
			continue
		var x := clampf(1.0 + b.t / 0.25, 0.0, 1.0)
		b.m.global_position = (b.at as Vector3) + Vector3.UP * (lerpf(60.0, -0.6, x * x) if b.t < 0 else -0.6)
		if b.t >= 0 and not b.fell:
			b.fell = true
			Sfx.at("martelo", b.at, 0, 1.2)
			Fx.jolt(0.45, b.at)
			Fx.ring((b.at as Vector3) + Vector3.UP * 0.3, PRATA, b.r, 0.4)
			Vfx.burst(World.me.biome.soil, b.at, 1.4, 12, 7)
			if not p.remote:
				p.gear.blast((b.at as Vector3) + Vector3.UP * 0.6, b.r, b.dmg, 8, 0.0)
		if b.t > 1.3:
			b.m.global_position += Vector3.DOWN * (b.t - 1.3) * 12
			if b.t > 2.1:
				b.m.queue_free()
				blades.remove_at(i)


# ------------------------------------------------------------------ A cada quadro

func _process(d: float) -> void:
	if blades:
		fall(d)


func fresh() -> void:
	## Mundo novo.
	stares.clear()
	bound = {}
	fight = 0
	reveal()


func reveal() -> void:
	hidden = false
	if is_instance_valid(ghost_):
		ghost_.let_go()
		ghost_.queue_free()
	ghost_ = null


func tick(d: float) -> void:
	## Chamado por Player.timers, so no dono.
	fight -= d
	fight_t += d
	calm_t += d
	pao_cd -= d
	ward -= d
	if p.is_on_floor():
		springs = 0
	# Luva de Esgrima
	var dash := p.dash_t > 0
	if was_dash and not dash:
		fence = true
		fence_t = 3.0
	was_dash = dash
	fence_t -= d
	if fence_t <= 0:
		fence = false
	# Grimorio: o especial e o impulso
	if n("grimorio") and p.cool.star > star_was + 1.5 and spare_cast():
		p.cool.star = 0.0
	star_was = p.cool.star
	if p.game and p.game.calm() or p.frozen or not World.me:
		return
	# Incenso
	still_t = still_t + d if Vector2(p.velocity.x, p.velocity.z).length() < 0.5 and p.is_on_floor() else 0.0
	if n("incenso") and still_t > 1.5 and p.hp < p.max_hp:
		p.mend(p.max_hp * minf(0.02 * n("incenso"), 0.06) * d)
		if randf() < d * 9:
			Vfx.puff(p.global_position + Vector3(randf_range(-0.6, 0.6), 0.2, randf_range(-0.6, 0.6)), Vector3.UP * 1.1, 0.12, 0.6, 1.5, Color(0.72, 0.74, 0.80))
	if n("aurora") and not day():
		p.mend(p.max_hp * 0.01 * n("aurora") * d)
	# Kit de Socorro, sozinho
	if n("socorro") and p.hp < p.max_hp * 0.2 and aided != World.me.get_instance_id() and p.mates_up().is_empty():
		aided = World.me.get_instance_id()
		p.mend(p.max_hp * 0.2 * n("socorro"))
		tell("socorro", p.chest())
	# Lamina dos Caidos
	if n("caidos") and fight > 0:
		rain -= d
		if rain <= 0:
			var best: Foe = null
			for f: Foe in get_tree().get_nodes_in_group("foe"):
				if f.dead or f.friend >= 0 or f.spared() or f.mid().distance_to(p.global_position) > 34:
					continue
				if not best or f.hp > best.hp:
					best = f
			rain = 10.0 if best else 0.5
			if best:
				var at := World.me.on(best.global_position.x, best.global_position.z)
				at.y = maxf(at.y, best.global_position.y if not best.flies() else at.y)
				tell("caidos", at)
	# Ampulheta Parada
	if n("ampulheta"):
		if fight > 0:
			stop_cd -= d * (1.0 + 0.25 * (n("ampulheta") - 1))
		if stop_cd <= 0:
			stop_cd = 30.0
			tell("ampulheta", p.global_position + Vector3.UP)
			p.gear.mais.slow_around(p.global_position, 10.0, 2.0, 0.05)
	# Pomba de Papel
	if n("pomba"):
		if calm_t > 4.0 and not hidden and p.alive:
			hidden = true
			tell("pomba", p.chest())
			ghost_ = Vulto.new(p.global_position)
			p.get_parent().add_child(ghost_)
		if hidden and is_instance_valid(ghost_):
			ghost_.draw_in(p)
	elif hidden:
		reveal()
	look_t -= d
	if look_t <= 0:
		look_around(0.25)
		look_t = 0.25


func look_around(d: float) -> void:
	## O que nao precisa ser visto em todo quadro.
	if n("vela"):
		under = p.ray(p.chest(), p.chest() + Vector3.UP * 40, 1).size() > 0
	if n("laco"):
		pals = Pets.all(p).size()
		for q: Player in Player.squad + Player.allies:
			if q != p and is_instance_valid(q) and q.alive and q.global_position.distance_to(p.global_position) < 25:
				pals += 1
		pals = mini(pals, 6)
	if n("palpebra"):
		for e in stares.keys():
			if not is_instance_valid(e) or e.dead:
				stares.erase(e)
		for e: Foe in get_tree().get_nodes_in_group("foe"):
			if e.dead or e.friend >= 0 or e.spared():
				continue
			if e.target == p and e.mid().distance_to(p.global_position) < 40:
				var was: float = stares.get(e, 0.0)
				stares[e] = was + d
				if was < 3.0 and was + d >= 3.0:
					Fx.ring(e.head_at(), Color(1, 0.8, 0.3), 1.2, 0.4)
	if n("mapa"):
		bound = {}
		var far := 1e9
		for m in get_tree().get_nodes_in_group("gigante"):
			var at: Vector3 = m.global_position
			var x := Vector2(at.x - p.global_position.x, at.z - p.global_position.z).length()
			if x > 30 and x < far:
				far = x
				bound = {p = at, x = x}


func gauge() -> Array:
	var out := []
	if n("jura"):
		out.append(["Juramento  %d/30" % souls, souls / 30.0, PRATA])
	if n("agulha") and fight > 0:
		out.append(["Agulha +%d%%" % roundi(quick() * 100), quick() / (0.12 + 0.06 * (n("agulha") - 1)), OURO])
	if hidden:
		out.append(["Fora de vista", 1.0, Color(0.85, 0.9, 1.0)])
	return out


# ------------------------------------------------------------------ Segunda Helice

func twist() -> void:
	## Abre um quarto espaco com um mutagenico sorteado entre os liberados.
	if p.remote or extra:
		return
	var w := Elenco.who(p)
	var pool := []
	for q: Array in Equipa.LISTA[w]:
		# Trocas de arma brigam com a que ja esta na mao; so entram se nao houver nenhuma.
		if q[1] > Equipa.nivel() or q[0] in p.gear.on:
			continue
		if q[2] == "pratica" and Equipa.posto(w).get("pratica", ""):
			continue
		if q[0] == Equipa.forma(w) and p.gear.on.size() > 0 and Equipa.forma(w) in p.gear.on:
			continue
		pool.append(q)
	if pool.is_empty():
		return
	var got: Array = pool.pick_random()
	extra = got[0]
	p.outfit(Equipa.pacote(w))     # Player.outfit junta o quarto espaco
	if p.hud:
		p.hud.title("Segunda Hélice", got[3])


static func bite(p_: Player, pet: String, e: Foe) -> float:
	## Dente de Leite: o primeiro golpe de cada pet em um inimigo.
	if not is_instance_valid(p_) or not p_.n("dente_leite"):
		return 1.0
	var k := "dente_%d_%s" % [p_.seat, pet]
	if e.has_meta(k):
		return 1.0
	e.set_meta(k, true)
	Fx.sparks(e.mid(), Color(1, 0.98, 0.9), 14, 6, 0.06, 0.4)
	return 4.0 + (p_.n("dente_leite") - 1)

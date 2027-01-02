class_name Proezas
extends Node
## Desafios das conquistas da 41 que precisam de conta propria. Um por partida; olha so os jogadores deste PC.

static var me: Proezas

var g: Game
var here := 0                     # mundo em que as contas abaixo valem
var small := 0                    # monstros comuns derrubados neste mundo
var over := false                 # o templo ja despertou
var bag := {}                     # itens de cada jogador na entrada do mundo
var hands := {}                   # mundos seguidos sem pegar nada
var air := {}
var been := {}                    # construcoes visitadas
var dusk := false                 # viu o sol se por aqui, e segue de pe
var hour := 0.0
var gaze := {}
var step_ := 0.0
# Orgao de pedra
var pipes: Array[Vector3] = []
var tune: Array[int] = []
var heard := 0                    # notas ja tocadas pelo orgao
var played := 0                   # notas repetidas
var organ_t := 2.0
var organ_done := false
var tap_t := 0.0
# Ovo da dragoneira
var egg: Node3D
var egg_home := Vector3.INF
var keeper: Player
const NOTAS := [0.75, 1.0, 1.25, 1.5]
const CORES := [Color(1, 0.45, 0.2), Color(1, 0.8, 0.3), Color(0.5, 0.9, 1.0), Color(0.8, 0.6, 1.0)]


func _init(game: Game) -> void:
	g = game


func _ready() -> void:
	me = self
	if Equipa.nivel() >= 60:
		Feats.win("seringa")


func _exit_tree() -> void:
	if me == self:
		me = null


func on() -> bool:
	return g and not g.calm() and is_instance_valid(World.me) and not World.me is Estacao and not World.me is Dominio


func mine() -> Array:
	return g.squad.filter(func(p: Player) -> bool: return is_instance_valid(p) and p.real())


static func sum(p: Player) -> int:
	var x := 0
	for id in p.items:
		x += int(p.items[id])
	return x


func fresh() -> void:
	## Chegou a um mundo.
	here = World.me.get_instance_id()
	small = 0
	over = false
	been.clear()
	air.clear()
	gaze.clear()
	dusk = false
	hour = World.hour
	for p: Player in mine():
		bag[p.seat] = sum(p)
	pipes.clear()
	tune.clear()
	heard = 0
	played = 0
	organ_done = "tubo" in Feats.have
	egg = null
	egg_home = Vector3.INF
	keeper = null


func set_up() -> void:
	## As construcoes nascem um pouco depois do mundo.
	for m in get_tree().get_nodes_in_group("gigante"):
		var t: Transform3D = m.global_transform
		match m.get_meta("tita", ""):
			"orgao":
				if pipes.is_empty() and not organ_done:
					for q: Vector3 in [Vector3(-8.5, 1, 3.5), Vector3(0, 1, 7), Vector3(8.5, 1, 3.5), Vector3(0, 1, 17)]:
						pipes.append(t * q)
					for i in 5:
						tune.append(randi() % 4)
			"dragoneira":
				if egg_home == Vector3.INF and "casca" not in Feats.have:
					var a := t * Vector3(2, 24, 40)
					var h := (g.player as Player).ray(a, a + Vector3.DOWN * 60, 1)
					egg_home = h.position if h else World.me.on(a.x, a.z)
					lay()


# ------------------------------------------------------------------ Chamados de fora

func slain(f: Foe) -> void:
	## Uma vez por jogador local; conta so no primeiro.
	if f.has_meta("conta41"):
		return
	f.set_meta("conta41", true)
	if over or not on():
		return
	if not f.boss:
		small += 1
		if f.get_meta("fogo_amigo", 0) + 250 > Time.get_ticks_msec():
			Feats.add("torto")
	elif not f.from_pit and f.has_meta("t41") and Time.get_ticks_msec() - int(f.get_meta("t41")) <= 30000:
		Feats.win("cronometro")


func cliff(f: Foe) -> void:
	if on() and not over and f.hitters != 0:
		Feats.add("bigorna")


func gained(p: Player) -> void:
	if p.real() and g and not g.calm():
		Feats.best("mochila", p.items.keys().filter(func(q: String) -> bool: return p.items[q] > 0).size())


func hurt(p: Player) -> void:
	if keeper == p:
		crack()


func cleared() -> void:
	## Chamado antes de o templo varrer o que sobrou.
	if not on() or over:
		return
	over = true
	if small == 0:
		Feats.win("pomba")
	for p: Player in mine():
		var x := sum(p)
		if x != int(bag.get(p.seat, x)):
			hands[p.seat] = 0
		elif x == int(hands.get("t%d" % p.seat, x)):
			hands[p.seat] = int(hands.get(p.seat, 0)) + 1
		else:
			hands[p.seat] = 1
		hands["t%d" % p.seat] = x
		if hands[p.seat] >= 2:
			Feats.win("trevo")
	var who := {}
	for p: Player in Player.squad + Player.allies:
		if is_instance_valid(p):
			who[Elenco.who(p)] = true
	if who.size() >= 4:
		Feats.win("laco")


# ------------------------------------------------------------------ A cada quadro

func _process(d: float) -> void:
	if not on() or g.phase in ["intro", "dead", "leave", "fim"]:
		return
	if here != World.me.get_instance_id():
		fresh()
	var was := hour
	hour = World.hour
	var half := World.DAY + (1 - World.DAY) / 2
	var midnight := was < half and hour >= half and hour - was < 0.1
	if was < World.DAY and hour >= World.DAY and hour - was < 0.1:
		dusk = mine().any(func(p: Player) -> bool: return p.alive)
	if dusk and mine().any(func(p: Player) -> bool: return not p.alive):
		dusk = false
	if dusk and hour < 0.1 and was > 0.9:
		dusk = false
		Feats.win("aurora")
	for p: Player in mine():
		if not p.alive or p.frozen:
			air[p] = 0.0
			continue
		air[p] = 0.0 if p.is_on_floor() or p.aboard or p.carried else float(air.get(p, 0.0)) + d
		if air[p] >= 45.0:
			Feats.win("mola")
	step_ -= d
	if step_ <= 0:
		step_ = 0.2
		set_up()
		for p: Player in mine():
			if p.alive:
				wander(p, 0.2, midnight)
	elif midnight:
		for p: Player in mine():
			wander(p, 0.0, true)
	music(d)
	carry(d)


func wander(p: Player, d: float, midnight: bool) -> void:
	var all := get_tree().get_nodes_in_group("gigante")
	var looking := false
	for m: Node3D in all:
		var flat := Vector2(m.global_position.x - p.global_position.x, m.global_position.z - p.global_position.z).length()
		if flat < 48:
			been[m] = true
		var id: String = m.get_meta("tita", "")
		if id in ["relogio", "torre_relogio"] and flat < 42:
			if midnight:
				Feats.win("ampulheta")
			elif "ampulheta" not in Feats.have and hour > 0.79 and hour < 0.81 and not m.has_meta("aviso"):
				m.set_meta("aviso", true)
				p.hud.say("O relógio está quase na meia-noite")
		if id == "olho" and "palpebra" not in Feats.have and flat < 165:
			for c in m.get_children():
				if c is Titas and (c as Titas).globo:
					var v := ((c as Titas).globo.global_position - p.cam.global_position).normalized()
					looking = looking or v.dot(-p.cam.global_basis.z) > 0.988
	var t: float = gaze.get(p, 0.0)
	if looking:
		if t < 4 and t + d >= 4:
			p.hud.say("O olho encara você. Não desvie")
		t += d
		if t >= 30:
			Feats.win("palpebra")
	else:
		if t >= 4:
			p.hud.say("Você piscou primeiro")
		t = 0
	gaze[p] = t
	if all.size() >= 2 and been.size() >= all.size():
		Feats.win("mapa")


# ------------------------------------------------------------------ Orgao

func note(i: int, loud := 0.0) -> void:
	var at := pipes[i]
	Sfx.at("temple", at, 2 + loud, NOTAS[i])
	Fx.beam(at, at + Vector3.UP * 26, CORES[i], 1.2, 0.5)
	Fx.lamp(at + Vector3.UP * 3, CORES[i], 22, 8, 0.5)
	Fx.ring(at, CORES[i], 5, 0.5)


func music(d: float) -> void:
	tap_t -= d
	if pipes.is_empty() or organ_done:
		return
	var close := mine().any(func(p: Player) -> bool: return p.alive and p.global_position.distance_to(pipes[1]) < 60)
	if not close:
		heard = 0
		played = 0
		organ_t = 2.0
		return
	organ_t -= d
	if organ_t > 0:
		return
	if heard < tune.size():
		if heard == 0:
			for p: Player in mine():
				p.hud.say("O órgão está tocando. Escute")
		note(tune[heard])
		heard += 1
		organ_t = 0.85
		if heard == tune.size():
			organ_t = 14.0
			for p: Player in mine():
				p.hud.say("Repita: bata nos tubos que acenderam")
	else:
		# Demorou demais: toca de novo.
		heard = 0
		played = 0
		organ_t = 1.0


func tap(at: Vector3) -> void:
	## Um golpe de jogador acertou o cenario aqui.
	if pipes.is_empty() or organ_done or heard < tune.size() or tap_t > 0 or not on():
		return
	var best := -1
	var far := 7.5
	for i in 4:
		var x := Vector2(at.x - pipes[i].x, at.z - pipes[i].z).length()
		if x < far:
			far = x
			best = i
	if best < 0:
		return
	tap_t = 0.45
	note(best, 2.0)
	organ_t = 8.0
	if best == tune[played]:
		played += 1
		if played == tune.size():
			organ_done = true
			Feats.win("tubo")
			for i in 4:
				note(i, 3.0)
	else:
		played = 0
		heard = 0
		organ_t = 1.6
		Sfx.ui("deny", -6)


# ------------------------------------------------------------------ Ovo

func lay() -> void:
	egg = Node3D.new()
	g.add_child(egg)
	var m := Lib.item(egg, "ovo", 0.3, 2.0)
	m.scale = Vector3.ONE * 2.6
	egg.global_position = egg_home + Vector3.UP * 0.5


func carry(d: float) -> void:
	if egg_home == Vector3.INF or "casca" in Feats.have:
		return
	if not is_instance_valid(egg):
		egg = null
		return
	if not keeper:
		if randf() < d * 4:
			Fx.sparks(egg.global_position, Fx.EMBER, 2, 1.5, 0.05, 0.9, Vector3.UP, 40, 0.3)
		for p: Player in mine():
			if p.alive and p.global_position.distance_to(egg.global_position) < 2.2:
				keeper = p
				Sfx.ui("item", -4, 0)
				p.hud.title("Ovo quente", "Leve até o templo sem levar dano")
		return
	if not keeper.alive:
		crack()
		return
	egg.global_position = keeper.global_position + Vector3.UP * (keeper.tall + 0.35)
	egg.rotation.y += d
	if is_instance_valid(g.temple) and keeper.global_position.distance_to(g.temple.global_position) < 13:
		Feats.win("casca")
		Fx.sparks(egg.global_position, Fx.GOLD, 40, 7, 0.08, 1.0)
		egg.queue_free()
		egg = null
		keeper = null


func crack() -> void:
	keeper.hud.say("O ovo quebrou. Há outro na dragoneira")
	keeper = null
	if is_instance_valid(egg):
		Sfx.at("impacto", egg.global_position, -4, 1.7)
		Fx.sparks(egg.global_position, Fx.EMBER, 24, 6, 0.07, 0.6)
		egg.queue_free()
	egg = null
	lay.call_deferred()


# ------------------------------------------------------------------ Reino do Juramento
var missa := 0                    # padres derrubados sem que nenhum curasse alguem


func reino(f: Foe) -> void:
	## Um monstro do Reino caiu.
	if not g or g.calm():
		return
	match f.kind:
		"vazio": Feats.add("elmo_vazio")
		"espadachim": Feats.add("caidos")
		"padre":
			missa += 1
			Feats.best("incenso", missa)


func mass(_sim: bool) -> void:
	## Um padre conseguiu curar: a conta volta ao zero.
	missa = 0

class_name Game
extends Node3D
## Uma expedicao: fases, diretor de inimigos, economia e evento do templo.

signal over
const PLANETS := 4
const SLOW := 1.6           # quanto cada fase do tempo demora a mais desde a v25
const DIFF := [{n = "Brisa", d = "Inimigos com metade da vida e do dano.\n50% de XP na conta. Só o Final 1.", m = 0.6, c = Color(0.45, 0.85, 0.6), xp = 0.5, tough = 0.5, hit = 0.5}, {n = "Tempestade", d = "Como o jogo foi pensado.\n100% de XP na conta.", m = 1.0, c = Color(1, 0.7, 0.3)}, {n = "Cataclismo", d = "Inimigos com 30% mais vida e dano.\n150% de XP na conta.", m = 1.55, c = Color(1, 0.3, 0.2), xp = 1.5, tough = 1.3, hit = 1.3}, {n = "Explorador", d = "Sem inimigos nem dano. Casulos grátis\ne portal sempre aberto.", m = 0.0, c = Color(0.45, 0.8, 1), free = true},
	{n = "Pesadelo", d = "Só elites, com muita vida e o dobro do dano, e dois\nchefes no templo. 200% de XP na conta.", m = 1.7, c = Color(0.78, 0.35, 1), hard = true, xp = 2.0, tough = 6.0, boss = 2.0, hit = 2.0}]
const ORDER := [0, 1, 2, 4, 3]      # ordem nos menus
const MOOD := ["Calmo", "Inquieto", "Hostil", "Feroz", "Brutal", "Cruel", "Sem saída", "Tormento", "Carnificina", "Ruína", "Extinção", "Abismo", "Inferno vivo", "Apocalipse", "Fim dos tempos", "Além do fim", "Ninguém volta"]

var diff := 1
var stage := 0
var time := 0.0
var kills := 0
var player: Player
var world: World
var hud: Hud
var squad: Array[Player] = []
var pal_ok := false            # o Protetor consertado segue o grupo ate o fim
var huds: Array[Hud] = []
var views: CanvasLayer          # tela dividida
var ports: Array[SubViewport] = []
var temple: Interact
var bosses: Array[Boss] = []
var credits := 12.0
var wait := 4.0
var phase := "intro"
var near: Interact
var main: Node
var best_hit := 0.0
var first := 0
var trip := 6                  # quantos mundos ate o ultimo: sete quando a Terra esta aberta
var lua_ok := false        # alguem do grupo ja liberou a Crianca da Lua
var warp_ok := false       # alguem do grupo ja liberou o teleporte
var recall := false        # voltou para a estacao no cargueiro, no meio da missao
var plot := false          # a nave veio sozinha, depois do Deserto de Sangue: a escolha e entre encerrar e a Terra
var left_ := 0             # mundo de onde a nave saiu
var left_terra := false
var left_reino := false
var routed := false        # ja escolheu para onde ir, no monitor da estacao
var reino := false         # o destino escolhido la foi o Reino do Juramento
var carros := [randi_range(1, 2), randi_range(3, 4)]     # em que fases vem uma Carruagem Perdida
var terra := false         # o destino escolhido la foi a Terra
var ending := 3         # qual final a tela de vitoria mostra
var boss_id := ""
const EGG := 0.12
var pit_: Cratera               # cratera deste mundo, quando ha uma
var hush := 0.0               # segundos sem monstros novos (cena da cratera)
var dared := false             # Totem do Desafio aceso: o chefe vem em dobro
var dropped := false           # acabou de sair da estacao
var passed := false            # chegou por um portal
var farol: Node3D
static var direct := false     # testes: comeca ja no Mar de Sangue
static var fallen_ := false    # testes: deserto sem protetor
var hoard := false             # juntando para um monstro caro
static var rare := false       # testes: forca o mapa raro
var rush := 0           # costelas de templo derrubadas: cada uma adianta a fase do tempo em 1
var since := 0.0        # hora em que a fase comecou


func coef() -> float:
	return (1 + time / 60 * 0.17 / SLOW * DIFF[diff].m) * pow(1.22, stage) * pow(1.3, rush) * ease_


var loops := 0          # quantas vezes ja recomecou com os mesmos itens
var ease_ := 1.0        # desconto do relogio depois de um loop
const BACK := 5         # degraus da dificuldade que o loop devolve
const SOFT := 0.5       # vida e dano dos monstros depois do primeiro loop


func again() -> void:
	## Loop: volta para a estacao com os mesmos itens. O relogio recua cinco degraus e os monstros ficam 50% mais fracos.
	var was := coef()
	loops += 1
	stage = 0
	ease_ = 1.0
	ease_ = maxf(was / pow(1.3, BACK), 1.0) / coef()
	step_ = int(mood())
	phase = "intro"
	ending = 3
	king = ""
	came = false
	court_t = 0.0
	hush = 0.0
	wait = 4.0
	credits = 12.0
	passed = false
	dropped = false
	direct = false
	recall = false
	routed = false
	terra = false
	reino = false
	Feats.begin()
	if views:
		views.visible = true
	for p in squad:
		# Um corpo novo: nada da pose da cena final fica para tras.
		p.alive = false
		p.frozen = false
		p.sinking = false
		p.stroll = 0.0
		p.foley.force = ""
		p.cool = {lance = 0.0, star = 0.0, dash = 0.0}
	await enter_station()
	for p in squad:
		p.hp = p.max_hp
		p.shield = p.max_shield()
		if not p.remote:
			p.cam.make_current()


func hasten() -> void:
	## Uma costela de templo caiu: o tempo pula uma fase inteira.
	if calm():
		shout("A costela do templo caiu")
		return
	rush += 1
	shout("A costela do templo caiu: a fase do tempo avançou 1")


func mood() -> float:
	# Dezessete degraus, cada um 1,3 vez o anterior: sempre ha um proximo aviso pela frente.
	return clampf(log(maxf(coef(), 1.0)) / log(1.3), 0, MOOD.size() - 0.01)


func rules() -> Dictionary:
	if not loops:
		return DIFF[diff]
	var q: Dictionary = DIFF[diff].duplicate()
	q.tough = q.get("tough", 1.0) * SOFT
	q.hit = q.get("hit", 1.0) * SOFT
	if q.has("boss"):
		q.boss *= SOFT
	return q


func hard() -> bool:
	return DIFF[diff].has("hard")


func kin() -> Array:
	## Criaturas que podem nascer aqui, da mais fraca para a mais forte. No Pesadelo as basicas nao vem.
	var own: Array = Beast.BY_SOIL.get(world.biome.name, ["rasgador"])
	if world.fallen:
		# Os queimados nao lutam mais: estao todos em volta dos raios.
		own = own.filter(func(q): return q != "queimado")
	if hard():
		var big := own.filter(func(q): return Foe.KINDS[q].cost >= 20)
		if big:
			return big
	return own


func doom() -> bool:
	## Ultima fase do tempo no Pesadelo: so chefes andam pelo mapa.
	return hard() and int(mood()) >= MOOD.size() - 1 and not world is Topo


func easy() -> bool:
	## Brisa: so o Final 1. Nem o cargueiro (Finais 2 e 4) nem a pedra vermelha (Final 3) aparecem.
	return diff == 0


func calm() -> bool:
	## Modo Explorador: sem inimigos, sem dano, tudo gratis e portal aberto.
	return DIFF[diff].has("free")


func crowd() -> float:
	return Rede.crowd(squad.size()) if Rede.playing else (2.0 if Cfg.duo else 1.0)


func safe() -> bool:
	## Explorador com a imortalidade ligada.
	return calm() and Painel.god


func price(base: float) -> int:
	if calm():
		return 0
	# Cada viagem encarece as capsulas, senao as moedas sobram.
	# A dificuldade escolhida e a fase pesam mais que o relogio.
	return int(base * pow(coef(), 1.25) * pow(1.34, mini(stage, 4)) * pow(1.18, maxi(stage - 4, 0)) * [0.9, 1.0, 1.25, 1.0, 1.25][diff])


func start() -> void:
	Feats.begin()
	Conta.begin()
	Painel.reset()
	Player.squad = squad
	Cfg.pair()
	if Cfg.duo:
		split()
	if Rede.playing:
		team()
	for i in 0 if Rede.playing else (2 if Cfg.duo else 1):
		var p := Elenco.born(Cfg.v["who2" if i else "who"])
		p.slot = i
		p.seat = i
		p.game = self
		if Cfg.duo:
			p.tag = "P%d" % (i + 1)
		squad.append(p)
		var h := Hud.new()
		h.player = p
		h.game = self
		h.slot = i
		p.hud = h
		huds.append(h)
		p.got.connect(h.show_item)
		p.died.connect(fallen.bind(p))
	player = squad[0]
	hud = huds[0]
	add_child(Proezas.new(self))
	if direct:
		direct = false
		await enter_court()
	elif main.station:
		await enter_station()
	else:
		await enter()


func team() -> void:
	## Rede: o meu boneco primeiro, depois os dos outros PCs.
	var order := Rede.folk.keys()
	order.sort_custom(func(a, b): return Rede.folk[a].seat < Rede.folk[b].seat)
	order.erase(Rede.me())
	order.push_front(Rede.me())
	for id in order:
		var q: Dictionary = Rede.folk[id]
		var p := Elenco.born(q.who)
		p.slot = squad.size()
		p.seat = q.seat
		p.game = self
		p.tag = "P%d" % (q.seat + 1)
		if q.nick:
			p.label = q.nick
		q.p = p
		squad.append(p)
		p.died.connect(fallen.bind(p))
		if id != Rede.me():
			p.remote = true
			p.bot = true
			p.power = 0.0
			continue
		var h := Hud.new()
		h.player = p
		h.game = self
		p.hud = h
		huds.append(h)
		p.got.connect(h.show_item)


func parted(p: Variant, nick: String) -> void:
	## Alguem saiu da sala no meio da partida.
	tell("%s saiu" % (nick if nick else "Um jogador"), "A partida continua")
	if not is_instance_valid(p):
		return
	squad.erase(p)
	p.alive = false
	p.visible = false
	p.sat.visible = false
	p.process_mode = PROCESS_MODE_DISABLED
	p.collision_layer = 0
	if is_instance_valid(p.pet):
		p.pet.queue_free()
	if is_instance_valid(p.ceu):
		p.ceu.queue_free()
	if is_instance_valid(p.r34):
		p.r34.queue_free()
	for f: Foe in get_tree().get_nodes_in_group("foe"):
		if f.target == p:
			f.target = player
	if up().is_empty() and phase not in ["dead", "fim"]:
		fallen(player)


func adopt(f: Foe) -> void:
	## Convidado: criatura que nasceu no PC que comanda.
	if f.stray:
		f.killed.connect(stray_down)
		add_child(f)
		return
	if f is Boss:
		var b := f as Boss
		bosses.append(b)
		b.enraged.connect(func(): tell("FÚRIA", b.title + " perdeu a casca"))
		if b.kind == "rei":
			lord = b
			b.killed.connect(crowned)
		else:
			b.killed.connect(boss_down)
			if not b.spared():
				tema(b.kind)
		if b is Draco:
			(b as Draco).gone_home.connect(mourned)
			(b as Draco).gone_home.connect(func():
				if b.from_pit and is_instance_valid(pit_):
					pit_.fell(pit_.global_position))
		add_child(b)
		if b.spared():
			return
		tell(b.title, b.sub)
		Fx.boom(b.global_position, b.k.glow, 9)
		if b is Alvorn and b.state == "desce" and temple is Juramento:
			(temple as Juramento).desceu(b as Alvorn)
		return
	f.killed.connect(func(x: Foe):
		kills += 1
		if player.alive:
			player.kill_reward(x)
		else:
			player.pay(x))
	add_child(f)


func echo(what: String, a: Array) -> void:
	## Convidado: algo que e de todos aconteceu no PC que comanda.
	match what:
		"kindle":
			if temple:
				phase = "boss"
				king = a[0]
				temple.kindle()
				tema(king)
		"clear":
			if temple and temple.phase != "done":
				temple.charge = 1
				temple.finish()
		"leave":
			if phase != "leave":
				leave()
		"lanca":
			if world is Estacao and phase == "lobby":
				for p in squad:
					for q in a:
						if q[0] == p.seat:
							p.boarded = q[1]
				(world as Estacao).launch()
		"desafio", "ganancia", "ganancia_fim":
			for o in get_tree().get_nodes_in_group("use"):
				if o is Totem and String(what).begins_with(o.type):
					o.told(what)
		"antena", "antena_vida", "antena_morta", "antena_fim" when Antena.me:
			Antena.me.told(what, a)
		"paz_corpo" when is_instance_valid(Paz.pal) and a.size() == 11:
			Paz.pal.heed_(a)
		"paz_diz" when is_instance_valid(Paz.pal) and a.size() == 2 and a[0] is String:
			Paz.pal.mirror(a[0], a[1])
		"sino":
			for o: Interact in get_tree().get_nodes_in_group("use"):
				if o is Sino and (o as Sino).n == a[0]:
					(o as Sino).toca()
		"lasca":
			for o: Interact in get_tree().get_nodes_in_group("use"):
				if o is Carruagem:
					(o as Carruagem).abre()
		"alvorn": fase_alvorn(a[0])
		"carrasco_visto": ve_carrasco()
		"carrasco_acorda":
			tell("Carrasco de Alvorada", "Corte as quatro cordas da carruagem")
			tema("carrasco")
		"jura_voto" when temple is Juramento:
			(temple as Juramento).anuncia(a[0], a[1])
		"jura_fim" when temple is Juramento:
			(temple as Juramento).encerra(a[0])
		"cargueiro": cargo_in(a[0], a[1], a[2] if a.size() > 2 else true)
		"embarque": embark()
		"destino" when World.me is Estacao and is_instance_valid((World.me as Estacao).desk):
			(World.me as Estacao).desk.order(a[0])
		"resgate":
			if temple is Reator:
				(temple as Reator).farewell()
		"dobra" when World.me is Estacao:
			(World.me as Estacao).tele.warp(a[0])
		"cratera" when is_instance_valid(pit_):
			pit_.told(a[0])
		"omen": omen()
		"smash":
			if is_instance_valid(stone_) and not stone_.used:
				stone_.used = true
				stone_.smash()
			sink()
		"sink": sink()
		"saida": exit_at(a[0], a[1])
		"cume":
			for o: Interact in get_tree().get_nodes_in_group("use"):
				if o.type == "pedra" and not o.used:
					o.summit()
					return
		"fim":
			for o: Interact in get_tree().get_nodes_in_group("use"):
				if o.type == "saida" and not o.used:
					o.finale()
					return


func ve_carrasco() -> void:
	## Primeiro encontro com o gigante da estrada.
	var c: Carrasco = null
	for f: Foe in get_tree().get_nodes_in_group("foe"):
		if f is Carrasco:
			c = f
	if not c or c.dead:
		return
	c.visto = true
	Cena.passa(self, 4.0, func(f: Filme, p: Player, t: float):
		if is_instance_valid(c):
			var v := c.rumo()
			var o := c.global_position + v * (30 - t * 2.5) + v.cross(Vector3.UP) * 9
			f.look(p, world.on(o.x, o.z) + Vector3.UP * 1.6, c.global_position + Vector3.UP * (7 + t * 2.4), 58),
		func(): tell("Carrasco de Alvorada", "Ele só levanta a mão para quem atrapalha"))


func split() -> void:
	## Duas telas, uma em cima da outra, olhando o mesmo mundo.
	views = CanvasLayer.new()
	views.layer = 0
	add_child(views)
	for i in 2:
		var v := SubViewport.new()
		v.render_target_update_mode = SubViewport.UPDATE_ALWAYS
		v.audio_listener_enable_3d = true
		v.positional_shadow_atlas_size = 2048
		v.use_occlusion_culling = true
		v.handle_input_locally = false
		views.add_child(v)
		ports.append(v)
		var r := TextureRect.new()
		r.texture = v.get_texture()
		r.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		r.stretch_mode = TextureRect.STRETCH_SCALE
		r.mouse_filter = Control.MOUSE_FILTER_IGNORE
		r.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		r.anchor_top = 0.5 * i
		r.anchor_bottom = 0.5 + 0.5 * i
		views.add_child(r)
	var line := ColorRect.new()
	line.color = Color(0.02, 0.03, 0.045)
	line.mouse_filter = Control.MOUSE_FILTER_IGNORE
	line.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	line.anchor_top = 0.5
	line.anchor_bottom = 0.5
	line.offset_top = -2
	line.offset_bottom = 2
	views.add_child(line)
	fit()
	get_window().size_changed.connect(fit)
	Cfg.changed.connect(fit)
	get_viewport().disable_3d = true


func fit() -> void:
	for v in ports:
		v.size = Vector2i(get_window().size.x, maxi(get_window().size.y / 2, 2))
		Cfg.fit(v)


func _exit_tree() -> void:
	Conta.save()
	Painel.reset()
	if views:
		get_viewport().disable_3d = false


func _unhandled_input(e: InputEvent) -> void:
	# Dentro da tela dividida o mouse nao chega sozinho ao jogador 1.
	if views and player.is_inside_tree():
		player._unhandled_input(e)


func up() -> Array:
	return squad.filter(func(p: Player): return p.alive)


func tell(a: String, b: String) -> void:
	for h in huds:
		h.title(a, b)


func shout(s: String) -> void:
	for h in huds:
		h.say(s)


func fallen(p: Player) -> void:
	if p.gear.rising() and squad.size() == 1:
		tell("Você caiu", "As chamas verdes vão levantar você")
		return
	if p.ally:
		tell("O Protetor da Paz caiu", "Fique perto para reanimar")
		if not up().is_empty():
			return
	elif up().is_empty() and helped():
		tell("Você caiu" if squad.size() == 1 else "Todos caíram", "O Protetor da Paz está vindo reanimar")
		return
	if not up().is_empty() or squad.any(func(o: Player): return o.gear.rising()):
		if p == player and Rede.playing:
			tell("Você caiu", "Um parceiro pode reanimar você")
		else:
			tell("%s caiu" % p.label, "Fique perto para reanimar")
		return
	phase = "dead"
	Conta.save()
	Sfx.music("")
	get_tree().create_timer(2.6).timeout.connect(over.emit)


func enter_station() -> void:
	## Antes da primeira missao: a estacao em orbita do mundo escolhido.
	await wipe()
	Vfx.clear()
	Vfx.target = player
	var s := Estacao.new(first if not recall else left_)
	s.game = self
	world = s
	add_child(world)
	await world.build()
	bosses.clear()
	near = null
	temple = null
	seat()
	if recall:
		s.back()
	else:
		s.hall()
	for i in 6:
		Fx.warm()
		await get_tree().process_frame
	Fx.clear()
	Vfx.clear()
	for p in squad:
		p.process_mode = PROCESS_MODE_INHERIT
	phase = "intro"


func at_top() -> bool:
	## O ultimo mundo: depois dos seis planetas, ou escolhido no Explorador.
	return not terra and not reino and (first == 6 or stage >= trip)


func land() -> int:
	## Que mundo e este, em BIOMES. A Terra e a ultima parada antes do topo, ou a primeira se foi a escolhida.
	# Fora do Explorador, a Terra so abre pelo monitor da estacao, depois do Deserto de Sangue.
	if terra:
		return 6
	if reino:
		return 7
	if first == 8:
		return 7 if stage == 0 else (stage - 1) % 6
	if first == 7:
		return 6 if stage == 0 else (stage - 1) % 6
	return (first + stage) % 6


func enter() -> void:
	if not Rede.client():
		trip = 7 if first in [7, 8] else 6
	if at_top():
		await enter_top()
		return
	await wipe()
	Vfx.clear()
	Vfx.target = player
	var deck := {}
	if Rede.client():
		deck = await Rede.map()
		if not is_inside_tree():
			return
	else:
		deck = {n = land(), terra = terra, reino = reino, carro = Carruagem.cabe(self), trip = trip, seed = randi(), hour = randf(), pity = Conta.done(), fell = "rei" in Conta.finals or fallen_}
	trip = deck.get("trip", 6)
	terra = deck.get("terra", false)
	reino = deck.get("reino", false)
	world = World.novo(deck.n, deck.seed)
	World.hour = deck.hour
	world.fallen = deck.get("fell", false) and world.biome.name == "Deserto de Sangue"
	var odds: float = {"Mar de Areia": 0.1, "Deserto de Sangue": 0.25, "Mar das Mil Ilhas": 0.5}.get(world.biome.name, 0.0)
	if world.fallen:
		odds = 0.0      # a ilha no ceu nao existe mais
	var special := odds > 0 and (rare or randf() < odds)
	world.wall = special and world.biome.name == "Mar das Mil Ilhas"
	world.rare = special and not world.wall
	rare = false
	# Montanhas em teia: metade das Matas e quatro em cada dez Mil Ilhas.
	if Teia.fits(world.biome.name) and not special:
		world.web = randf() < (0.5 if world.biome.name == "Mata do Sussurro" else 0.7)
	if web_ >= 0:
		world.web = web_ == 1 and Teia.fits(world.biome.name)
		world.wall = world.wall and not world.web
	# O Protetor quebrado aparece em qualquer mundo, menos no ultimo.
	var scrap := not calm() and not world.rare and not pal_ok and land() < 6 and (randf() < Sucata.CHANCE or "paz" in force_)
	world.probe = scrap or not calm() and not world.rare and not world is Reino and (randf() < Antena.ODDS or "antena" in force_)
	if Rede.client():
		world.probe = deck.get("probe", false)
		scrap = deck.get("scrap", false)
		world.web = deck.get("web", false)
		world.wall = deck.wall
		world.rare = deck.rare
		king = deck.king
	else:
		pick_boss()
		deck.wall = world.wall
		deck.web = world.web
		deck.probe = world.probe
		deck.scrap = scrap
		deck.rare = world.rare
		deck.king = king
		Rede.deal(deck)
	add_child(world)
	await world.build()
	bosses.clear()
	near = null
	if world.fort and not calm():
		temple = Reator.born(self, world)
	elif world is Reino and not calm():
		temple = Juramento.born(self, world as Reino)
	else:
		temple = Interact.new()
		temple.type = "temple"
		temple.game = self
		temple.position = world.temple_at
		if world.fort:
			# No Explorador o portal fica no patio: a base e so para visitar.
			var yard := world.fort.at(Vector3(0, 0, 24))
			temple.position = world.on(yard.x, yard.z)
		if world is Reino:
			# No Explorador o portal fica perto da chegada, e a arena livre para passear.
			temple.position = world.on(world.start.x + 34, world.start.y - 6)
		temple.rotation.y = randf() * TAU
	add_child(temple)
	if calm():
		temple.phase = "done"
	var plan := []
	for i in int(34 * (1.35 if Cfg.duo else 1.0)):
		plan.append(["pod", 25])
	for i in 8:
		plan.append(["bigpod", 60])
		plan.append(["obelisk", 20])
	for q in plan:
		if world.spots.is_empty():
			break
		var o := Interact.new()
		o.type = q[0]
		o.game = self
		o.cost = price(q[1])
		var p: Vector3 = world.spots.pop_front()
		o.position = p
		o.basis = Basis(Quaternion(Vector3.UP, world.up(p.x, p.z))) * Basis(Vector3.UP, randf() * TAU)
		add_child(o)
	totems(deck.seed)
	if deck.get("carro", false):
		var car := Carruagem.place(self, deck.seed)
		if car:
			add_child(car)
	if world.probe and world.dish.z > 0:
		var o: Antena = Sucata.new() if scrap else Antena.new()
		o.game = self
		o.position = world.on(world.dish.x, world.dish.y)
		o.rotation.y = fmod(absf(world.dish.x), TAU)
		add_child(o)
	pit_ = null
	hush = 0
	if not calm() and not world is Reino:
		pit_ = Cratera.place(self, deck.seed, deck.get("pity", false))
		if pit_:
			add_child(pit_)
	var tale := Estela.place(self, deck.seed)
	if tale:
		add_child(tale)
	for c in world.stash:
		# Construcoes gigantes com interior sempre escondem um bau.
		var o := Interact.new()
		o.type = "bigpod"
		o.game = self
		o.cost = price(45)
		var p: Vector3 = c.p
		var space := world.get_world_3d().direct_space_state
		await get_tree().physics_frame
		var h := space.intersect_ray(PhysicsRayQueryParameters3D.create(p + Vector3.UP * 2.6, p - Vector3.UP * 6, 1))
		p.y = maxf(h.position.y if h else p.y, world.h(p.x, p.z))
		o.position = p
		o.set_meta("in", c.id)
		o.rotation.y = atan2(c.door.x - p.x, c.door.z - p.z)
		add_child(o)
	for c in world.caves:
		# Toda caverna guarda um bau com a cara do bioma: o mais caro da regiao, e o melhor.
		var o := Interact.new()
		o.type = "bigpod"
		o.game = self
		if c.has("home"):
			o.rich = true          # nas casas da Terra e uma capsula, com o mesmo preco e os mesmos itens
		else:
			o.look = World.worn(world.biome.name)
		o.cost = price(110)
		o.position = world.on(c.chest.x, c.chest.z)
		o.rotation.y = atan2(c.hall.x - c.chest.x, c.hall.z - c.chest.z)
		add_child(o)
	for q in world.fort.loot if world.fort else []:
		# As salas da base guardam capsulas.
		var o := Interact.new()
		o.type = "bigpod" if q[2] else "pod"
		o.game = self
		o.cost = price(60 if q[2] else 25)
		o.position = world.fort.at(q[0])
		o.basis = world.fort.b * Basis(Vector3.UP, deg_to_rad(q[1]))
		add_child(o)
	for c in world.vaults:
		# O templo escondido guarda um bau melhor, com vigias.
		var o := Interact.new()
		o.type = "bigpod"
		o.game = self
		o.cost = 0
		o.position = c.p
		var v: Vector3 = c.door - c.p
		o.rotation.y = atan2(v.x, v.z)
		o.scale = Vector3.ONE * 1.15
		add_child(o)
	seat()
	var pets := Critters.new()
	pets.who = player
	if land() == 6:
		pets.few = 0.0          # mundo destruido: nenhum bicho manso
	add_child(pets)
	if views:
		var more := Critters.new()
		more.who = squad[1]
		more.few = 0.0 if land() == 6 else 0.5
		add_child(more)
		pets.twin = more
		Critters.me = pets
	# Compila os materiais dos inimigos ainda na tela de carregamento.
	var dolls := []
	for id in kin():
		var f := Foe.born(id)
		f.setup(id, 1, player)
		f.position = player.global_position + Vector3(randf_range(-3, 3), 0, -9)
		f.net_id = -1
		add_child(f)
		f.set_physics_process(false)
		dolls.append(f)
	if king == "soberana":
		var fl := Flor.new()
		add_child(fl)
		fl.build()
		fl.position = player.global_position + Vector3(0, 8, -40)
		dolls.append(fl)
	for id in [king] if king not in ["soberana", "alvorn"] else []:
		for part in Lib.parts("alien/" + id):
			var m := Lib.piece(self, "alien/" + id, part, Lib.toon(3.5, 0.45, 1.9, 8.0) if id == "soberana" else Lib.toon(4.5, 0.4))
			m.position = player.global_position + Vector3(0, 8, -40)
			dolls.append(m)
	if king == "verme":
		var lv := ShaderMaterial.new()
		lv.shader = load("res://shaders/lava.gdshader")
		var lm := Lib.piece(self, "alien/verme", "seg", lv)
		lm.position = player.global_position + Vector3(0, 6, -20)
		dolls.append(lm)
	var ahead := player.global_position - Vector3(0, 0, 8)
	Vfx.fire(ahead, 1, 0.6, 0)
	Vfx.flames(ahead, 1, 3)
	Vfx.burst("pedra", ahead, 1)
	Vfx.impact("madeira", ahead, Vector3.UP)
	for i in 8:
		Fx.warm()
		await get_tree().process_frame
	for f in dolls:
		f.queue_free()
	Fx.clear()
	Vfx.clear()
	for p in squad:
		p.process_mode = PROCESS_MODE_INHERIT
	phase = "intro"
	since = time
	wait = 5.0
	credits = 14.0 * coef() * fewer()


func wipe() -> void:
	## Tira tudo da fase anterior e guarda so os jogadores.
	for p in squad:
		p.process_mode = PROCESS_MODE_DISABLED
	if world:
		for c in get_children():
			if not (c is Player and c in squad) and c != views:
				c.queue_free()
		for p in squad:
			p.pet = null
			p.r34 = null
			p.ceu = null
			p.ark = null
		for v in ports:
			for c in v.get_children():
				if not (c is Player and c in squad):
					c.queue_free()
		Fx.clear()
		await get_tree().process_frame


func bring_pal() -> void:
	## O robo aliado chega junto a cada mundo.
	if not pal_ok or world is Estacao or not is_inside_tree():
		return
	var o := player.land
	var at := world.on(o.x - 3.5, o.z + 2.5)
	Paz.join(self, at + Vector3.UP * 0.2)


func seat() -> void:
	bring_pal.call_deferred()
	for i in squad.size():
		var p := squad[i]
		if not p.is_inside_tree():
			(ports[i] if views else self).add_child(p)
		p.hatch.call_deferred()
		p.call_r34.call_deferred()
		p.call_ceu.call_deferred()
		p.keys = p.n("chave")
		p.dons.fresh()
		p.loot.fresh()
		if not p.alive:
			p.revive(0.5)
		if world is not Estacao and p.first_hp <= 0:
			p.first_hp = p.max_hp
		p.land = world.on(world.start.x + p.seat * 7.0 - (3.5 if squad.size() > 1 else 0.0), world.start.y)
		p.global_position = p.land + Vector3.UP * 0.1
		p.velocity = Vector3.ZERO
		p.peril = 0
		p.outside = 0
		p.falling = 0
		p.last_safe = p.land
		p.carried = null
		p.aboard = null
		p.walk_to = Vector3.INF
		p.facing = p.yaw + PI
		p.pivot.global_position = p.global_position
		if p.hero.cape:
			p.hero.cape.fresh = true
		p.reset_physics_interpolation()


func arrive() -> void:
	## Chegada: a 2B desce na capsula, o Rex cai do ceu sozinho.
	if world is Trono:
		Sfx.music("")
		get_tree().create_timer(3.0, false).timeout.connect(mechs)
		return
	if world is Estacao:
		Sfx.music("menu")
		(world as Estacao).intro()
		return
	Sfx.music("explore")
	if dropped or passed:
		var fell_ := dropped
		dropped = false
		passed = false
		if fell_:
			farol = Descida.Farol.new()
			add_child(farol)
			add_child(Descida.new(self))
		else:
			for p in squad:
				Travessia.out_of(self, p)
		if not fell_:
			# Na queda, quem avisa que chegou e a propria descida.
			get_tree().create_timer(2.9, false).timeout.connect(begin_hunt)
		return
	var longest := 1.6
	for p in squad:
		if p is Rex:
			meteor(p)
		elif p is Crianca:
			moonrise(p as Crianca)
		else:
			var n := Berco.of(p)
			add_child(n)
			n.bring(p, p.land, p.yaw)
			longest = maxf(longest, 6.6 if p is Paz else 4.5)
	get_tree().create_timer(longest, false).timeout.connect(begin_hunt)


func begin_hunt() -> void:
	if phase == "intro" and is_inside_tree():
		phase = "hunt"
		tell("Fase %d" % (stage + 1), "%s  ·  %s" % [Registro.title(world.biome.name), world.biome.name])
		mechs()


func mechs() -> void:
	## Arsenal K-9: a capsula do mecha cai ao lado do dono em todo mundo.
	for p in squad:
		if p is Paz and not p.remote and p.alive and p.has("arsenal"):
			(p as Paz).gift()


func moonrise(p: Crianca) -> void:
	## A Crianca da Lua desce de ponta, dentro do proprio fogo, e crava a espada no chao.
	var land := p.land
	p.frozen = true
	p.velocity = Vector3.ZERO
	p.pitch = -0.3
	p.go_act("mergulho")
	p.act_t = 0.32
	Sfx.ui("drop", -8, 0)
	var t := create_tween()
	t.tween_method(func(x: float):
		p.act_t = 0.32
		p.g.blaze = 1.0
		p.global_position = land + Vector3.UP * 80 * (1 - x), 0.0, 1.0, 1.35).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD)
	t.tween_callback(func():
		p.frozen = false
		p.g.blaze = 0.0
		p.g.smoke_.spit(30, p.g.head_xf(), Vector3.ZERO, 7.0)
		p.global_position = land
		p.fall_v = -26
		p.land_blade()
		p.pitch = -0.1)


func meteor(p: Player) -> void:
	var land := p.land
	p.frozen = true
	p.velocity = Vector3.ZERO
	p.pitch = -0.35
	Sfx.ui("drop", -2, 0)
	var t := create_tween()
	t.tween_method(func(x: float):
		p.global_position = land + Vector3.UP * 95 * (1 - x)
		if p is Rex:
			(p as Rex).g.dive("giro", "arma", smoothstep(0.45, 0.8, x))
		Vfx.puff(p.global_position + Vector3.UP * 1.5 + Vfx.around(Vector3.UP, 1.5) * 0.7, Vector3.UP * 12, 0.3, 1.1, 0.5, Color.WHITE, true)
		Fx.beam(p.global_position + Vector3.UP * 2, p.global_position + Vector3.UP * 14, Fx.EMBER, 0.45, 0.3), 0.0, 1.0, 1.5).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD)
	t.tween_callback(func():
		p.pitch = -0.1
		p.global_position = land
		Queda.hit(self, p, land))


var king := ""


func pick_boss() -> String:
	## Alguns planetas tem mais de um chefe possivel.
	king = boss_id if boss_id else (world.biome.get("bosses", [world.biome.boss]) as Array).pick_random()
	return king


func boss_alive() -> bool:
	for b in bosses:
		if is_instance_valid(b) and not b.dead and not (b is Draco and b.state == "adeus" and not b.rig.visible) and not b.spared():
			return true
	return false


var waking := false            # o chefe ja foi chamado e ainda nao chegou


func wake() -> void:
	phase = "boss"
	waking = true
	if not king:
		pick_boss()
	Rede.news("kindle", [king])
	var ids := [king if king else pick_boss(), Boss.stock().pick_random()]
	tema(ids[0])
	credits = minf(credits, 25 * coef())
	await get_tree().create_timer(1.8, false).timeout
	# Dois chefes: so no Pesadelo, no fim do Cataclismo ou depois de um loop.
	var count := 1 + int(loops > 0 or diff == 2 and stage >= 4)
	if hard():
		# Pesadelo: sempre dois chefes diferentes, e uma reliquia so pela dupla.
		ids[1] = Boss.stock().filter(func(q): return q != ids[0]).pick_random()
		count = 2
	if king == "apex":
		# Na Terra so existe ele. E ele ja vira dois sozinho.
		ids[1] = "apex"
		count = 1
	if king == "alvorn":
		ids[1] = "alvorn"
		count = 1
	if dared and king != "alvorn":
		# O mesmo chefe, duas vezes.
		ids.append(ids[1])
		ids[1] = ids[0]
		ids = [ids[0], ids[2], ids[1]] if hard() else ids
		count += 1
	for i in count:
		var b := Boss.born(ids[i])
		b.rise(ids[i], pow(coef(), 1.1) * crowd(), up().pick_random() if not up().is_empty() else player, temple.global_position, coef())
		var a := randf() * TAU
		var p := temple.global_position + Vector3(cos(a), 0, sin(a)) * 24
		b.position = world.on(p.x, p.z)
		b.twin = hard() and i < 2 and count > 1
		b.killed.connect(boss_down)
		b.call_help.connect(func(n: int):
			if not doom():
				for j in thin(n if not hard() else mini(n, 2)):
					spawn(kin()[0]))
		if b is Draco:
			(b as Draco).gone_home.connect(mourned)
		b.enraged.connect(func(): tell("FÚRIA", b.title + " perdeu a casca"))
		add_child(b)
		bosses.append(b)
		tell(b.title, b.sub)
		Fx.boom(b.global_position, b.k.glow, 9)
		if b is Alvorn and temple is Juramento:
			(temple as Juramento).desceu(b as Alvorn)
	waking = false


func tema(id: String) -> void:
	## Musica da luta.
	Sfx.music("b_" + id)


func povoa() -> void:
	## O Reino ja tem quem o guarde antes do diretor mandar monstros.
	if Rede.client() or calm() or not world is Reino:
		return
	var w := world as Reino
	var c := Boss.born("carrasco") as Carrasco
	c.rise("carrasco", pow(coef(), 1.1) * crowd(), player, Vector3.ZERO, coef())
	c.position = w.estrada[(w.estrada.size() * 3) / 8]
	c.killed.connect(boss_down)
	add_child(c)
	bosses.append(c)
	var hora := [["gargula", "catedral", 4], ["gargula", "castelo", 4], ["gargula", "torre", 2], ["gargula", "vila", 2], ["gargula", "cemiterio", 2], ["mimico", "castelo", 1], ["mimico", "vila", 1], ["mimico", "torre", 1]]
	for q: Array in hora:
		for i: int in q[2]:
			var o := w.lugar(q[1])
			var p := vago_(w, o, 12.0 if q[1] == "vila" else 32.0, 26.0 if q[1] == "vila" else 54.0, 1.5 if q[0] == "mimico" else 2.3)
			posta(q[0], p, player)
	for x: float in [-9.0, 9.0]:
		var o := w.lugar("ponte")
		var f := Foe.born("ogro") as Jurado
		f.posto = true
		f.setup("ogro", coef(), player, coef())
		f.position = w.on(o.x + x, o.y - 84) + Vector3.UP * 0.3
		arma_(f)


func posta(id: String, p: Vector3, quem: Player) -> Jurado:
	## Poe um soldado do Reino num lugar. Gargula nasce estatua e Mimico nasce bau.
	var f := Foe.born(id) as Jurado
	f.dormindo = id in ["gargula", "mimico"]
	f.posto = f.dormindo
	f.setup(id, coef(), quem, coef())
	f.position = p
	f.yaw = randf() * TAU
	arma_(f)
	return f


func vago_(w: Reino, o: Vector2, de: float, ate: float, folga: float) -> Vector3:
	## Lugar em volta de uma construcao onde o corpo cabe inteiro, sem parede no meio e com chao quase plano.
	var bola := SphereShape3D.new()
	bola.radius = folga
	var q := PhysicsShapeQueryParameters3D.new()
	q.shape = bola
	q.collision_mask = 1
	var p := Vector3.ZERO
	for i in 40:
		var a := randf() * TAU
		var r := lerpf(de, ate, sqrt(randf())) + i * 0.4
		p = w.on(o.x + cos(a) * r, o.y + sin(a) * r)
		q.transform = Transform3D(Basis.IDENTITY, p + Vector3.UP * (folga + 0.7))
		if w.up(p.x, p.z).y < 0.93 or not w.get_world_3d().direct_space_state.intersect_shape(q, 1).is_empty():
			continue
		# Dentro de uma casa fechada tambem nao: por cima tem de estar aberto.
		var raio := PhysicsRayQueryParameters3D.create(p + Vector3.UP * 60, p + Vector3.UP * 1.0, 1)
		if w.get_world_3d().direct_space_state.intersect_ray(raio).is_empty():
			return p
	return p


func arma_(f: Foe) -> void:
	f.killed.connect(func(x: Foe):
		kills += 1
		for q: Player in squad:
			if q.alive:
				q.kill_reward(x)
			elif not q.remote:
				q.pay(x))
	add_child(f)


func fase_alvorn(n: int) -> void:
	## Virada de fase: uma cena curta, igual em todos os PCs.
	var b: Alvorn = (temple as Juramento).dragao() if temple is Juramento else null
	for q in bosses if not b else []:
		if is_instance_valid(q) and q is Alvorn:
			b = q
	if not b:
		return
	tell("Ele sobe" if n == 2 else "A espada fala por ele", "Derrube Alvorn com o próprio raio" if n == 2 else "As veias da Jura acenderam")
	Sfx.music("b_alvorn%d" % n)
	if n == 3:
		b.sangra()
	var giro := [0.35]             # lista: a cena guarda copia de numero solto, e a escolha se perderia
	Cena.passa(self, 2.6, func(f: Filme, p: Player, t: float):
		if is_instance_valid(b):
			if t < 0.05 or tapada_(b, giro[0]):
				giro[0] = livre_(b)
			var v := b.rumo().rotated(Vector3.UP, giro[0])
			f.look(p, b.head_at() + v * (20 - t * 2) + Vector3.UP * 1.5, b.head_at(), 50))


func livre_(b: Alvorn) -> float:
	## De que lado olhar para a cabeca dele sem a espada na frente.
	for a: float in [0.35, -0.35, 0.8, -0.8, 1.25, -1.25, 1.8, -1.8, 2.5, -2.5]:
		if not tapada_(b, a):
			return a
	return 0.35


func tapada_(b: Alvorn, a: float) -> bool:
	var w := world as Reino
	var v := b.rumo().rotated(Vector3.UP, a)
	for i in 9:
		var q := b.head_at() + v * 20.0 * i / 8.0
		if q.distance_to(w.na_lamina(q.y - w.jura().y)) < 9.5:
			return true
	return false


func twin_of(a: Apex, b: Apex) -> void:
	## O Apex se parte em dois: o gemeo nasce do lado, com a mesma meia vida.
	b.fase = 3
	b.twin = true
	b.from_pit = a.from_pit
	b.stray = a.stray
	b.rise("apex", 1.0, a.target, a.home, 1.0)
	b.full = a.full
	b.hp = a.full
	b.dmg = a.dmg
	b.gold = a.gold
	b.k = a.k
	b.yaw = a.yaw
	b.position = a.global_position - a.slip * 1.5
	for c in a.killed.get_connections():
		b.killed.connect(c.callable)
	add_child(b)
	if not a.from_pit and not a.stray:
		bosses.append(b)
	tell("Ele se dividiu", "Derrube os dois")


static var web_ := -1            # testes: 0 nunca, 1 sempre


func totems(seed_: int) -> void:
	## Nao aparecem sempre. O sorteio sai da semente do mapa: todo PC ve os mesmos.
	dared = false
	if calm():
		return
	var r := RandomNumberGenerator.new()
	r.seed = seed_ * 31 + 77
	for q in [["desafio", 0.35], ["ganancia", 0.30]]:
		var yes: bool = r.randf() < q[1]
		if not (yes or q[0] in force_) or world.spots.is_empty():
			continue
		var o := Totem.new()
		o.type = q[0]
		o.game = self
		# O lugar mais plano e aberto entre os que sobraram.
		var best := 0
		for i in mini(world.spots.size(), 14):
			if world.up(world.spots[i].x, world.spots[i].z).y > world.up(world.spots[best].x, world.spots[best].z).y:
				best = i
		o.position = world.spots.pop_at(best)
		o.rotation.y = r.randf() * TAU
		add_child(o)


static var force_ := []         # testes


func mourned() -> void:
	## O Dragao de Sangue viu o filhote e foi embora: sem luta, sem premio, mas o templo segue.
	tell("Ele foi embora", "O Dragão reconheceu o filhote")
	Sfx.music("explore")
	if temple.charge < 1:
		shout("Fique na cúpula até o templo despertar" if temple is not Reator else "Espere a extração terminar")


func boss_down(f: Foe) -> void:
	if f is Alvorn or f is Carrasco:
		reino_down(f)
		return
	for p: Player in squad:
		if p.alive:
			p.kill_reward(f)
		elif not p.remote:
			p.pay(f)
	kills += 1
	var ready_: bool = Feats.open(f.k.r)
	if not calm():
		Feats.win(f.k.r)
	if f.from_pit:
		# Chefe da cratera: lendario no lugar da reliquia.
		if is_instance_valid(pit_):
			pit_.fell(World.me.on(f.mid().x, f.mid().z) + Vector3.UP * 2)
		if not boss_alive() and Sfx.song.begins_with("b_"):
			Sfx.music("explore")
		return
	# A dupla do Pesadelo divide uma reliquia: quem cair por ultimo e que solta.
	if f.twin and bosses.any(func(b): return is_instance_valid(b) and b != f and b.twin and not b.dead):
		tell("Falta um", "A relíquia cai com o segundo chefe")
		return
	# Todo chefe solta uma reliquia pra cada jogador. So o dono consegue pegar a sua.
	var egg := false
	var at := World.me.on(f.mid().x, f.mid().z) + Vector3.UP * 2
	for p: Player in squad:
		if p.remote:
			continue
		var gift: String = f.k.r if not ready_ or randf() < 0.6 else Items.relic(f.k.r)
		egg = egg or gift == "ovo"
		drop(gift, at, p.seat if squad.size() > 1 else -1)
		if f.mech and p is Paz:
			# O K-9 derrubou: a segunda reliquia e dele.
			drop(Items.relic(f.k.r), at + Vector3(1.6, 0, 0), p.seat if squad.size() > 1 else -1)
		if squad.size() > 1:
			Rede.tell("premio", [gift, at])
	# Qualquer chefe pode guardar um ovo; o Dragao, quando vencido pela primeira vez, sempre guarda.
	if not egg and randf() < EGG:
		drop("ovo", World.me.on(f.mid().x, f.mid().z) + Vector3.UP * 2)
	if not boss_alive() and Sfx.song.begins_with("b_"):
		Sfx.music("explore")
	if not Rede.client() and f is Draco and squad.any(func(p: Player): return p.pet_bare and is_instance_valid(p.pet) and p.pet.bare):
		get_tree().create_timer(3.0, false).timeout.connect(omen)
	if not boss_alive() and temple.charge < 1:
		shout("Fique na cúpula até o templo despertar" if temple is not Reator else "Espere a extração terminar")


func reino_down(f: Foe) -> void:
	## Os dois grandes do Reino: um solta o terceiro sino, o outro se rende.
	kills += 1
	for p: Player in squad:
		if p.alive:
			p.kill_reward(f)
		elif not p.remote:
			p.pay(f)
	if f is Carrasco:
		if (f as Carrasco).cortadas >= 4 and not calm():
			Feats.win("guizo")
		if not boss_alive() and Sfx.song.begins_with("b_"):
			Sfx.music("explore")
		for q: Foe in get_tree().get_nodes_in_group("foe"):
			if q is Ponto and q.kind == "corda":
				(q as Ponto).some()
		var v := (f as Carrasco).rumo()
		var at := world.on(f.global_position.x - v.x * 9, f.global_position.z - v.z * 9)
		add_child(Sino.novo(self, 2, at))
		tell("O Carrasco caiu", "O terceiro sino estava na carruagem")
		for p: Player in squad:
			if not p.remote:
				drop(Items.roll(true, false, true, p), at + Vector3(3, 2, 3))
		return
	Sfx.music("explore")
	get_tree().create_timer(4.5, false).timeout.connect(func():
		if is_inside_tree() and temple is Juramento:
			(temple as Juramento).finish())


# ------------------------------------------------------------------ Boss secreto
var court_t := 0.0
var lord: Boss
var came := false                      # o Rei ja saiu do portal: so vem um por visita
var stone_: Interact


func omen() -> void:
	## O Dragao caiu diante de um filhote de osso: a pedra vermelha brota ao lado do templo.
	if not is_inside_tree() or easy() or is_instance_valid(stone_) or world is Trono or not temple or held("galinha"):
		return
	stone_ = Interact.new()
	stone_.type = "monolito"
	stone_.game = self
	var best := Vector3.INF
	for i in 24:
		var a := i * TAU / 24
		var q := world.on(temple.position.x + cos(a) * 12.5, temple.position.z + sin(a) * 12.5)
		if best == Vector3.INF or absf(q.y - temple.position.y) < absf(best.y - temple.position.y):
			best = q
	stone_.position = best
	var v := temple.position - best
	stone_.rotation.y = atan2(v.x, v.z) + PI / 2
	add_child(stone_)
	Rede.news("omen")
	tell("Algo acordou", "Uma pedra vermelha brotou ao lado do templo")


func sink() -> void:
	## Portal aberto embaixo de todo mundo: o chao vira porta para o Mar de Sangue.
	if phase == "leave":
		return
	phase = "leave"
	Sfx.music("")
	var folk := up()
	for p: Player in folk:
		p.frozen = true
		p.velocity = Vector3.ZERO
		p.sinking = true
		p.aim_t = 0
		var gate := Final.circle(self, 9.0)
		gate.rotation.x = -PI / 2
		gate.global_position = p.global_position + Vector3.UP * 0.12
		var gm: ShaderMaterial = gate.material_override
		var t := create_tween().set_process_mode(Tween.TWEEN_PROCESS_PHYSICS)
		t.tween_method(func(x: float): gm.set_shader_parameter("open", x), 0.0, 1.0, 1.1).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_BACK)
		t.tween_interval(0.35)
		t.tween_method(func(y: float): p.global_position.y = y, p.global_position.y, p.global_position.y - 4.4, 1.1).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD)
		Sfx.at("portal", p.global_position, 6, 0.7)
	Fx.jolt(0.8)
	await get_tree().create_timer(2.6, false).timeout
	if is_inside_tree():
		main.travel(true)


func enter_top() -> void:
	await wipe()
	Vfx.clear()
	Vfx.target = player
	var q := {}
	if Rede.client():
		q = await Rede.map()
		if not is_inside_tree():
			return
	else:
		q = {seed = randi(), n = 6}
		Rede.deal(q)
	world = Topo.new(q.seed)
	add_child(world)
	await world.build()
	bosses.clear()
	near = null
	temple = null
	king = ""
	var o := Interact.new()
	o.type = "pedra"
	o.game = self
	o.position = world.temple_at + Vector3.UP * 0.12
	add_child(o)
	seat()
	# Aquece os lobos ainda na tela de carregamento.
	var f := Foe.born("lobo")
	f.setup("lobo", 1, player)
	f.position = player.global_position + Vector3(0, 0, -9)
	f.net_id = -1
	add_child(f)
	f.set_physics_process(false)
	for i in 8:
		Fx.warm()
		await get_tree().process_frame
	f.queue_free()
	Fx.clear()
	Vfx.clear()
	for p in squad:
		p.process_mode = PROCESS_MODE_INHERIT
	phase = "intro"
	since = time
	wait = 6.0
	credits = 14.0 * coef() * fewer()


func packs() -> void:
	## Alcateias que esperam nas clareiras da subida.
	for c in (world as Topo).packs:
		if c.out or not up().any(func(p: Player): return p.global_position.distance_to(c.at) < 40):
			continue
		c.out = true
		for i in thin(2 + mini(int(mood() / 3), 3)):
			var a := randf() * TAU
			place("lobo", c.at + Vector3(cos(a), 0, sin(a)) * randf_range(2, 7))


func enter_court() -> void:
	await wipe()
	Vfx.clear()
	Vfx.target = player
	var q := {}
	if Rede.client():
		q = await Rede.map()
		if not is_inside_tree():
			return
	else:
		q = {seed = randi()}
		Rede.deal(q)
	world = Trono.new(q.seed)
	add_child(world)
	await world.build()
	bosses.clear()
	near = null
	temple = null
	lord = null
	came = false
	court_t = 0
	seat()
	for i in squad.size():
		var p := squad[i]
		p.land = world.on(p.seat * 4.0 - (2.0 if squad.size() > 1 else 0.0), 30)
		p.global_position = p.land
		p.last_safe = p.land
		p.yaw = 0
		p.pitch = 0.06
		p.facing = PI
		p.pivot.global_position = p.global_position
		p.reset_physics_interpolation()
	# Aquece os materiais do Rei ainda na tela de carregamento.
	var dolls: Array[Node] = []
	for part in Lib.parts("alien/rei"):
		var m := Lib.piece(self, "alien/rei", part, Lib.reign())
		m.position = player.global_position + Vector3(0, 3, -20)
		dolls.append(m)
	for i in 8:
		Fx.warm()
		await get_tree().process_frame
	for f in dolls:
		f.queue_free()
	Fx.clear()
	for p in squad:
		p.process_mode = PROCESS_MODE_INHERIT
		p.frozen = false
		p.sinking = false
		p.velocity = Vector3.ZERO
	phase = "court"
	since = time


func summon() -> void:
	came = true
	var b := Boss.born("rei")
	lord = b
	var who: Player = up().pick_random()
	b.rise("rei", pow(coef(), 1.1) * crowd(), who, world.temple_at, coef())
	# Sai do lado do mar que esta mais longe de quem chegou.
	var v := Vector3(who.global_position.x, 0, who.global_position.z)
	var dir := -v.normalized() if v.length() > 8 else Vector3.FORWARD
	b.position = dir * 50
	b.killed.connect(crowned)
	add_child(b)
	bosses.append(b)
	tell(b.title, b.sub)


func crowned(f: Foe) -> void:
	## O Rei derreteu. Cinco segundos de silencio e a saida aparece.
	kills += 1
	for p: Player in up():
		p.kill_reward(f)
	if not calm() and not Elenco.open("lua"):
		Conta.seen("lua")
		shout("Criança da Lua liberada")
	if Rede.client():
		return
	await get_tree().create_timer(5.0, false).timeout
	if not is_inside_tree() or up().is_empty():
		return
	var who: Player = up()[0]
	var dir := Vector3(-who.global_position.x, 0, -who.global_position.z)
	dir = dir.normalized() if dir.length() > 12 else -Basis(Vector3.UP, who.yaw).z
	var at: Vector3 = who.global_position + dir * 24
	for i in 12:
		var a := dir.rotated(Vector3.UP, (i + 1) / 2 * 0.35 * (1 if i % 2 else -1))
		at = who.global_position + a * 24
		if Vector2(at.x, at.z).length() < Trono.EDGE - 8 and (world as Trono).stones.all(func(s): return s.parts.is_empty() or Vector2(s.p.x - at.x, s.p.z - at.z).length() > 11):
			break
	var back := who.global_position - at
	exit_at(Vector3(at.x, 0, at.z), atan2(back.x, back.z))
	Rede.news("saida", [Vector3(at.x, 0, at.z), atan2(back.x, back.z)])


func exit_at(at: Vector3, turn_: float) -> void:
	phase = "crown"
	var o := Interact.new()
	o.type = "saida"
	o.game = self
	o.position = at
	o.rotation.y = turn_
	add_child(o)
	tell("O portal voltou", "Entre quando estiver pronto")


func count_pods() -> void:
	## Todos os baus deste mundo abertos.
	if calm():
		return
	for o: Interact in get_tree().get_nodes_in_group("use"):
		if o.type in ["pod", "bigpod"] and not o.used and not o is Disfarce:
			return
	Feats.win("scanner")


func cleared() -> void:
	if Proezas.me:
		Proezas.me.cleared()
	if not calm() and time - since <= 360:
		Feats.win("relogio")
	if not calm() and time - since <= 180:
		Feats.win("bolso")
	phase = "clear"
	Sfx.music("explore")
	for p in squad:
		if p.remote:
			continue
		drop(Items.roll(true, false, false, p), temple.gift())
	if temple is Reator:
		tell("Extração concluída", "Use o monitor para encerrar a missão")
	else:
		tell("Templo desperto", "O portal está aberto")
	if temple is not Reator and squad.any(func(p: Player): return p.n("scanner") > 0):
		get_tree().create_timer(2.5, false).timeout.connect(func():
			if is_inside_tree() and phase == "clear":
				Escaner.call_down(self))
	for f: Foe in get_tree().get_nodes_in_group("foe"):
		if not f.ghost:
			f.hurt(99999, f.mid(), 0)
	cargo_call()


var cargo: Cargueiro            # a nave que veio buscar


func cargo_call() -> void:
	## Deserto de Sangue vencido e o Protetor da Paz ja liberado: a Atlas quer conversar.
	if Rede.client() or calm() or easy() or terra or reino or not (Conta.paz or Conta.reino) or world.biome.name != "Deserto de Sangue":
		return
	get_tree().create_timer(5.0, false).timeout.connect(func():
		if is_inside_tree() and phase == "clear" and not cargo:
			Cargueiro.call_down(self))


func can_hail() -> bool:
	## Da para pedir a nave? Com o portal desperto, ou a qualquer hora no Explorador. No topo do mundo ela nao chega.
	if Rede.client() or is_instance_valid(cargo) or not world or not world.visible or is_instance_valid(Dominio.now_):
		return false
	if world is Estacao or world is Trono or world is Topo or at_top():
		return false
	return phase == "clear" or calm() and phase in ["hunt", "boss"]


func hail() -> void:
	if can_hail():
		Cargueiro.call_down(self, false)


func cargo_in(at: Vector3, turn_: float, story := true) -> void:
	cargo = Cargueiro.new()
	cargo.game = self
	cargo.story = story
	cargo.position = at
	cargo.rotation.y = turn_
	add_child(cargo)


func embark() -> void:
	## Todos a bordo: decola, e a partida continua na estacao, com o relogio parado.
	if phase == "leave" or not is_instance_valid(cargo):
		return
	phase = "leave"
	if is_instance_valid(Dominio.now_):
		Dominio.now_.finish()
	Rede.news("embarque")
	Conta.save()
	if Registro.open(world.biome.name, squad.map(func(p: Player): return Elenco.who(p))):
		shout("Novo registro no LOG")
	plot = cargo.story
	left_ = World.slot(world.biome.name)
	left_terra = terra
	left_reino = reino
	routed = false
	stage += 1
	recall = true
	terra = false
	reino = false
	thieves = 0
	thief_t = randf_range(35.0, 70.0)
	for h in huds:
		h.visible = false
	for p in squad:
		p.frozen = true
		p.velocity = Vector3.ZERO
		p.aim_t = 0
		p.hero.visible = false
		if p.alive:
			p.mend(p.max_hp * 0.5)
	var ship := cargo
	var c := ship.ground
	var f := Filme.new(self)
	add_child(f)
	ship.away()
	var side := ship.global_basis.x
	var back := ship.global_basis.z
	var w := create_tween()
	w.tween_method(func(t: float):
		f.fade(maxf(1 - t / 0.4, smoothstep(6.0, 6.8, t)))
		for p in f.cams:
			f.look(p, world.on(c.x, c.z) + side * (15 + t * 0.5) + back * (17 - t * 0.6) + Vector3.UP * (2.2 + t * 0.25), ship.global_position + Vector3.UP * 3, lerpf(56, 40, smoothstep(3.0, 6.5, t))), 0.0, 6.8, 6.8)
	await w.finished
	if is_inside_tree():
		main.back_home()


func guard_vaults() -> void:
	## Quem chega perto do templo escondido acorda os vigias.
	for c in world.vaults:
		if c.kept or not up().any(func(p: Player): return p.global_position.distance_to(c.door) < 34):
			continue
		c.kept = true
		var own := kin()
		for i in 5:
			var side_: Vector3 = (c.door - c.p).normalized().cross(Vector3.UP) * (i - 2) * 2.6
			place(own[mini(1 + i % 2, own.size() - 1)], c.door + side_)


func leave() -> void:
	## Partida: o portal desmancha cada um em luz e leva para o proximo mundo.
	if phase == "leave":
		return
	phase = "leave"
	if is_instance_valid(Dominio.now_):
		Dominio.now_.finish()
	Rede.news("leave")
	Conta.save()
	if not calm():
		var who := []
		for p in squad:
			who.append(Elenco.who(p))
		var fresh: bool = Registro.open(world.biome.name, who)
		if world.giant:
			fresh = Registro.open(Registro.SECRET, who) or fresh
		if fresh:
			shout("Novo registro no LOG")
	Sfx.ui("portal", 0)
	stage += 1
	thieves = 0
	thief_t = randf_range(35.0, 70.0)
	var longest := 2.7
	passed = true
	for p in squad:
		if not p.alive:
			continue
		p.mend(p.max_hp * 0.5)
		Travessia.into(self, p)
	await get_tree().create_timer(longest, false).timeout
	if is_inside_tree():
		main.travel()


func drop(id: String, from: Vector3, whose := -1) -> void:
	var o := Interact.new()
	o.type = "drop"
	o.item = id
	o.whose = whose
	o.game = self
	add_child(o)
	var a := randf() * TAU if whose < 0 else whose * TAU / maxi(squad.size(), 1) + randf_range(-0.4, 0.4)
	var to := landing(from, a)
	if temple and Vector2(to.x - temple.position.x, to.z - temple.position.z).length() < 7.4:
		to.y = maxf(to.y, temple.position.y + 1.0)
	o.global_position = from
	# Debaixo de teto baixo o pulo e menor: o item nao some dentro da pedra.
	var roof := get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(from, from + Vector3.UP * 4, 1))
	var arc := 2.6 if not roof else clampf((roof.position.y - from.y - 0.9) * 0.8, 0.2, 2.6)
	var t := o.create_tween()
	t.tween_method(func(x: float): o.global_position = from.lerp(to, x) + Vector3.UP * sin(x * PI) * arc, 0.0, 1.0, 0.75)


func landing(from: Vector3, a: float) -> Vector3:
	## Onde o item cai: chao firme, a vista de onde saiu, sem parede, cristal ou construcao em cima.
	var start := from
	if not loose_at(start):
		# O proprio bau esta encostado em alguma coisa: o item sai de perto de quem abriu.
		start = closest(from).global_position + Vector3.UP * 1.3
	for r: float in [2.4, 1.7, 1.1, 3.2, 0.5]:
		for k in 12:
			var b := a + (k + 1) / 2 * (1 if k % 2 else -1) * TAU / 12
			var q := rests(start, Vector3(start.x + cos(b) * r, start.y, start.z + sin(b) * r))
			if q != Vector3.INF:
				return q
	# Nada livre em volta: cai aos pes do jogador, que com certeza esta num lugar livre.
	return closest(from).global_position


func closest(p: Vector3) -> Player:
	var best := player
	for q in up():
		if not best.alive or q.global_position.distance_to(p) < best.global_position.distance_to(p):
			best = q
	return best


func loose_at(p: Vector3, r := 0.5) -> bool:
	## Cabe um item aqui?
	var q := PhysicsShapeQueryParameters3D.new()
	q.shape = SphereShape3D.new()
	q.shape.radius = r
	q.transform.origin = p
	q.collision_mask = 1
	q.exclude = squad.map(func(s: Player): return s.get_rid())
	return get_world_3d().direct_space_state.intersect_shape(q, 1).is_empty()


func rests(start: Vector3, over: Vector3) -> Vector3:
	var space := get_world_3d().direct_space_state
	var skip := squad.map(func(s: Player): return s.get_rid())
	if space.intersect_ray(PhysicsRayQueryParameters3D.create(start, over, 1, skip)):
		return Vector3.INF
	var h := space.intersect_ray(PhysicsRayQueryParameters3D.create(over, over + Vector3.DOWN * 60, 1, skip))
	if not h or h.normal.y < 0.72 or not loose_at(h.position + Vector3.UP * 0.8):
		return Vector3.INF
	# Um degrau ou cristal entre os dois esconderia o item.
	if space.intersect_ray(PhysicsRayQueryParameters3D.create(start, h.position + Vector3.UP * 0.8, 1, skip)):
		return Vector3.INF
	return h.position


func reach(p: Player) -> void:
	## O que este jogador pode usar agora.
	if p.remote:
		return
	p.near = null
	if not p.alive or p.frozen:
		return
	var bd := 99.0
	for o: Interact in get_tree().get_nodes_in_group("use"):
		var x := o.spot().distance_to(p.global_position)
		if World.me is Dominio and (o.type != "drop" or not o.visible):
			continue
		if o.whose >= 0 and o.whose != p.seat:
			continue
		if o.type == "espada" and not (o.get_meta("lar") as Relicario).ready_for(p):
			continue        # so a dona da espada ve o botao
		if o is Cratera and not (o as Cratera).suits(p):
			continue
		if x < o.reach and x < bd and o.open_now():
			bd = x
			p.near = o
	# Itens que cobram um preco so entram na bolsa se a pessoa quiser.
	if p.near and (p.cmd.use or p.near.type == "drop" and bd < 1.2 and p.near.item not in ["calice", "galinha"]):
		p.near.use(p)


func helped() -> bool:
	return Player.allies.any(func(p: Player): return is_instance_valid(p) and p.alive)


func rescue(d: float) -> void:
	for p: Player in squad + Player.allies:
		if p.alive:
			continue
		var by := (up() + Player.allies.filter(func(o: Player): return o.alive)).any(func(o: Player): return o.global_position.distance_to(p.global_position) < 3.6)
		var kit := by and up().any(func(o: Player): return o.n("socorro") > 0 and o.global_position.distance_to(p.global_position) < 3.6)
		p.rescue = clampf(p.rescue + d * (0.5 if kit else 0.25 if by else -0.15), 0, 1)
		if by and randf() < d * 12:
			Fx.sparks(p.global_position + Vector3(randf_range(-1, 1), 0.2, randf_range(-1, 1)), Fx.GOLD, 2, 2, 0.06, 0.8, Vector3.UP, 20, 0.5)
		if p.rescue >= 1 and not p.remote:
			p.revive()
			if kit:
				p.mend(p.max_hp * 0.2)
				p.loot.tell("socorro", p.chest())
		if p.rescue >= 1:
			for o: Player in up():
				if o != p and not o.remote and o.global_position.distance_to(p.global_position) < 3.6:
					if o.n("socorro"):
						o.mend(o.max_hp * 0.2 * o.n("socorro"))
					if o.real() and p.get_meta("salvo", 0) != Time.get_ticks_msec() / 4000:
						p.set_meta("salvo", Time.get_ticks_msec() / 4000)
						Feats.add("socorro")


func _physics_process(d: float) -> void:
	if phase in ["intro", "dead", "leave", "fim"]:
		return
	if up().is_empty():
		if helped():
			rescue(d)
		return
	if not is_instance_valid(world):
		return
	if world is Estacao:
		# Na estacao a missao ainda nao comecou: nem relogio, nem dificuldade, nem monstros.
		for p in squad:
			reach(p)
		near = player.near
		return
	time += d
	if is_instance_valid(stone_) and not stone_.used and held("galinha"):
		stone_.queue_free()
		stone_ = null
	for p in squad:
		reach(p)
		if phase == "leave":
			return
	near = player.near
	if squad.size() > 1 or Player.allies:
		rescue(d)
	if int(mood()) > step_:
		worse(int(mood()))
	if Rede.client():
		return
	if phase == "court" and not came:
		if not player.frozen and not main.busy:
			court_t += d
		if court_t > 10:
			summon()
	if World.me is Dominio or phase in ["clear", "court", "crown"] or calm() and not Painel.mobs:
		return
	if world is Topo:
		packs()
		if not up().any((world as Topo).open_season):
			return
	if hush > 0:
		hush -= d
		return
	guard_vaults()
	thief(d)
	d *= swarm()
	credits += (1.0 + 0.80 * coef()) * d * calm_boss() * (0.7 + 0.3 * DIFF[diff].m) * (1 + 0.5 * (squad.size() - 1))
	wait -= d
	if wait > 0:
		return
	wait = randf_range(2.8, 6.0) * lerpf(1.0, 0.5, mood() / MOOD.size())
	var room := most_foes() - get_tree().get_nodes_in_group("foe").size()
	# So criaturas deste planeta; as maiores chegam mais tarde.
	if doom():
		var out := get_tree().get_nodes_in_group("foe").filter(func(f): return f.stray).size()
		if out < 2 + squad.size():
			roam()
		wait = randf_range(9.0, 14.0)
		return
	var own := kin()
	var pool := []
	for i in own.size():
		if winged(own[i]):
			continue
		if hard() or stage > 0 or time > [0, 25, 50, 95, 110, 120][i]:
			for j in [4, 3, 2, 2, 1, 1][i]:
				pool.append(own[i])
	if pool.is_empty():
		# Comeco de mundo cujo primeiro bicho voa: entra o primeiro que anda.
		pool = own.filter(func(q): return not winged(q)).slice(0, 1)
	var id: String = pool.pick_random()
	if hard() and Foe.KINDS[id].cost > credits:
		# Sem criatura basica para tapar buraco: espera juntar.
		wait = 1.0
		return
	if world.fallen and Foe.KINDS[id].cost > credits:
		# So restam vespas e Sorrisos: guarda parte do tempo para o Sorriso poder vir.
		hoard = hoard or randf() < 0.35
		if hoard:
			wait = 1.0
			return
	hoard = false
	if Foe.KINDS[id].cost > credits:
		id = own[0]
	var birds: Array = own.filter(winged)
	var most := (5 if Foe.KINDS[id].cost < 30 else 2) + int(mood() / 2)
	var n := 0
	while credits >= Foe.KINDS[id].cost and room > 0 and n < most:
		var one := id
		# Um em cada quatro voa, contando quem ja esta no mapa.
		if birds and sky_share(1) <= 0.25:
			var b: String = birds.pick_random()
			if credits >= Foe.KINDS[b].cost and (stage > 0 or time > 25):
				one = b
		credits -= Foe.KINDS[one].cost
		room -= 1
		n += 1
		spawn(one)
		await get_tree().create_timer(0.12, false).timeout
		if not is_inside_tree() or phase in ["dead", "leave", "clear"]:
			return


var thief_t := randf_range(35.0, 70.0)
var thieves := 0


func thief(d: float) -> void:
	## O goblin da neve aparece poucas vezes, um de cada vez, e nunca durante o chefe.
	if world.biome.name != "Ermo Branco" or world is Topo or phase == "boss" or thieves >= 4:
		return
	thief_t -= d
	if thief_t > 0:
		return
	thief_t = 6.0
	if get_tree().get_nodes_in_group("foe").any(func(f: Foe): return f is Goblin):
		return
	thief_t = randf_range(70.0, 120.0)
	thieves += 1
	spawn("goblin")


func hurry() -> float:
	## Chefe derrotado: o portal carrega 25% mais rapido.
	return 1.25 if not waking and not boss_alive() else 1.0


func calm_boss() -> float:
	## Com o chefe do portal acordado nascem 60% menos monstros.
	return 0.4 if phase == "boss" else 1.0


func held(id: String) -> bool:
	## Alguem do grupo carrega este item.
	return squad.any(func(p): return p.n(id) > 0)


func swarm() -> float:
	## Ritmo em que os monstros nascem: o Calice dobra, a Galinha tira 40%.
	return (2.0 if held("calice") else 1.0) * (0.6 if held("galinha") else 1.0) * fewer()


func fewer() -> float:
	## Obelisco da Penitencia: cada um no grupo tira 15% dos monstros.
	return Items.hush_of(squad.reduce(func(s: int, p: Player): return s + p.n("penitencia"), 0))


func thin(n: int) -> int:
	## Um grupo de tamanho fixo tambem encolhe, com a fracao decidida na sorte.
	return int(n * fewer() + randf() * float(fewer() < 1))


func most_foes() -> int:
	## Quantos podem estar vivos ao mesmo tempo. O Calice dos Reis dobra.
	return maxi(int(room_() * (2 if held("calice") else 1) * calm_boss() * fewer()), 3)


func room_() -> int:
	## Cresce com a fase e com a dificuldade.
	if world is Topo:
		return mini(9 + int(mood()) + 3 * (squad.size() - 1), 22)
	if hard():
		return mini(11 + int(mood()) + int(stage / 2.0) + 3 * (squad.size() - 1), 26)
	return mini(26 + int(1.5 * mood()) + stage + 4 * (squad.size() - 1), 50)


var step_ := 0                  # degrau da dificuldade ja anunciado


func worse(to: int) -> void:
	## A barra subiu: aviso grande, baus fechados mais caros e uma horda na hora.
	var ups := to - step_
	step_ = to
	if calm():
		return
	for o in get_tree().get_nodes_in_group("use"):
		if o is Interact and o.cost > 0 and not o.used:
			o.cost = int(o.cost * pow(1.06, ups))
	tell(MOOD[to].to_upper(), "Agora só chefes andam por aqui" if doom() else "Monstros mais fortes, cápsulas mais caras")
	Sfx.ui("growl", 2, maxf(0.75 - 0.025 * to, 0.35))
	Fx.jolt(0.5)
	if not Rede.client() and phase in ["hunt", "boss"]:
		credits += (40.0 + 22.0 * to) * calm_boss() * fewer()
		wait = 1.2


static func winged(id: String) -> bool:
	return id == "planador" or Foe.KINDS[id].has("fly")


func sky_share(plus := 0) -> float:
	## Parte dos monstros vivos que voa, com "plus" a mais.
	var all := get_tree().get_nodes_in_group("foe").filter(func(f): return not f.boss)
	return float(all.filter(func(f): return f.flies()).size() + plus) / (all.size() + plus) if all.size() >= 3 else float(randf() > 0.25)


func spawn(id: String) -> void:
	if world is Estacao:
		return
	var who: Player = up().pick_random() if not up().is_empty() else player
	if world.fort:
		var q := world.fort.den(who)
		if q != Vector3.INF:
			if not winged(id):
				place(id, q, who)
			return
	if world is Topo:
		var q := (world as Topo).perch(who)
		if q != Vector3.INF:
			place(id, q, who)
		return
	for i in 10:
		var a := randf() * TAU
		var p := who.global_position + Vector3(cos(a), 0, sin(a)) * randf_range(18, 46)
		if Vector2(p.x, p.z).length() > World.PLAY or world.up(p.x, p.z).y < 0.75 or world.rock_at(p.x, p.z):
			continue
		place(id, p, who)
		return


func roam() -> void:
	## Fim do Pesadelo: um chefe como inimigo comum, com menos vida que o do templo.
	var who: Player = up().pick_random()
	var at := Vector3.INF
	for i in 24:
		var a := randf() * TAU
		var q := who.global_position + Vector3(cos(a), 0, sin(a)) * randf_range(26, 46)
		if Vector2(q.x, q.z).length() < World.PLAY and world.up(q.x, q.z).y > 0.8 and not world.rock_at(q.x, q.z):
			at = world.on(q.x, q.z)
			break
	if at == Vector3.INF:
		return
	var id: String = Boss.stock().pick_random()
	var b := Boss.born(id)
	b.stray = true
	b.rise(id, pow(coef(), 1.1) * crowd(), who, at, coef())
	b.full *= 0.4
	b.hp = b.full
	b.gold *= 0.4
	b.position = at
	b.killed.connect(stray_down)
	add_child(b)


func stray_down(f: Foe) -> void:
	## Chefe solto: item comum ou raro, nunca reliquia.
	kills += 1
	for p: Player in squad:
		if p.alive:
			p.kill_reward(f)
		elif not p.remote:
			p.pay(f)
	var at := World.me.on(f.mid().x, f.mid().z) + Vector3.UP * 2
	for p: Player in squad:
		if p.remote:
			continue
		var gift := Items.plain(p)
		drop(gift, at, p.seat if squad.size() > 1 else -1)
		if squad.size() > 1:
			Rede.tell("premio", [gift, at])


func place(id: String, p: Vector3, who: Player = null) -> Foe:
	var f := Foe.born(id)
	f.setup(id, coef() * (1 + 0.35 * (squad.size() - 1) if Rede.playing else 1.0), who if who else (up().pick_random() as Player), coef())
	f.position = world.on(p.x, p.z) + Vector3.UP * 0.3
	f.killed.connect(func(x: Foe):
		kills += 1
		for q: Player in squad:
			if q.alive:
				q.kill_reward(x)
			elif not q.remote:
				q.pay(x))
	add_child(f)
	return f

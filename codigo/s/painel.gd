class_name Painel
## Painel de testes do Modo Explorador: o que esta ligado e o que cada botao faz.

static var god := true        # nada machuca
static var zero := false      # habilidades sem espera
static var jumps := true      # pulos infinitos
static var mobs := false      # monstros aparecem sozinhos
static var still := false     # o sol para no ceu
static var speed := 1.0
static var skies := false     # a chuva foi mexida por aqui


static func reset() -> void:
	god = true
	zero = false
	jumps = true
	mobs = false
	still = false
	if skies:
		Clima.force = -1.0
	skies = false
	pace(1.0)


static func pace(k: float) -> void:
	speed = k
	Engine.time_scale = k


static func summon(g: Game, id: String) -> void:
	## Chefe na frente do jogador, sem mexer no templo.
	if id == "rei":
		if g.world is Trono:
			if not is_instance_valid(g.lord) or g.lord.dead:
				g.summon()
		else:
			g.sink()
		return
	var p := g.player
	if id in ["alvorn", "carrasco"]:
		for c in g.bosses:
			if is_instance_valid(c) and c.kind == id and not c.dead and not (c is Alvorn and (c as Alvorn).rendido):
				g.shout("Ele já está neste mundo")
				return
	if id == "alvorn" and g.temple is Juramento:
		# No Reino ele desce da espada, com o monte, as flores e o fim de verdade.
		(g.temple as Juramento).chama()
		return
	var b := Boss.born(id)
	var fw := -Basis(Vector3.UP, p.yaw).z
	b.rise(id, 1.0, p, p.global_position, g.coef())
	var q := p.global_position + fw * 26
	b.position = g.world.on(q.x, q.z)
	b.killed.connect(g.boss_down)
	b.call_help.connect(func(n: int):
		for j in n:
			g.spawn(g.kin()[0]))
	if b is Draco:
		(b as Draco).gone_home.connect(g.mourned)
	b.enraged.connect(func(): g.tell("FÚRIA", b.title + " perdeu a casca"))
	g.add_child(b)
	g.bosses.append(b)
	g.tell(b.title, b.sub)
	Sfx.music("b_" + id)
	Fx.boom(b.global_position, b.k.glow, 9)


const SCENES := {
	"Finais": [["f1", "Final 1: topo do mundo"], ["f2", "Final 2: corte de gastos"], ["f3", "Final 3: o rei retornou"], ["f4", "Final 4: sem resgate"], ["f5", "Final 5: juramento quebrado"], ["f6", "Final 6: o novo guardião"]],
	"Estação": [["acordar", "Acordar na estação"], ["decolar", "Decolagem e queda"], ["dobra", "Teleporte da Atlas"], ["mutar", "Mutagênicos"], ["volta", "Embarcar na nave"]],
	"Mundo": [["pouso", "Queda e pouso"], ["portal", "Atravessar o portal"], ["arma", "Melhoria da arma na cratera"], ["chao", "O chão abre para o Mar de Sangue"], ["rei", "A chegada do Rei"], ["nave", "Chegada da nave da Atlas"], ["entrada", "Entrada do personagem"], ["renascer", "Cair e renascer"], ["scanner", "Atlas Scanner"], ["lascas", "As três Lascas da Jura"]],
	"Brincadeiras com companheiros": [["b_ovo", "Mini dragão"], ["b_satelite", "Satélite"], ["b_r34", "R34"], ["b_ceu", "Criatura do Céu"], ["b_dele", "Companheiro só deste personagem"]]}
static var acting := false     # uma cena esta encenando a queda: nao e derrota
static var last := ""          # a cena pedida por ultimo, para ver de novo


static func settled(g: Game) -> bool:
	## Espera o mundo novo terminar de chegar. Falso se a partida acabou no meio.
	while is_instance_valid(g) and g.is_inside_tree() and (g.main.busy or g.phase in ["intro", "leave"]):
		await Engine.get_main_loop().process_frame
	return is_instance_valid(g) and g.is_inside_tree()


static func to_station(g: Game) -> bool:
	if g.world is Estacao:
		return await settled(g)
	g.plot = true
	g.left_ = 5
	g.recall = true
	g.terra = false
	g.reino = false
	for h in g.huds:
		h.visible = false
	await g.main.back_home()
	return await settled(g)


static func to_planet(g: Game) -> bool:
	## Cenas do chao precisam de um planeta com monstros desligados e portal.
	if g.world is Estacao or g.world is Trono or g.world is Topo:
		g.terra = false
		g.reino = false
		g.recall = false
		if g.at_top():
			g.stage = 0
		await g.main.travel()
	return await settled(g)


static func scene(g: Game, id: String) -> void:
	## Abre uma cena do jogo na hora, com o personagem de agora. So no Explorador.
	if not g.calm() or Rede.playing:
		return
	last = id
	if g.phase == "fim":
		# Outra cena final ainda esta na tela: a partida volta para a estacao antes.
		await g.main.loop()
		if not await settled(g):
			return
	var p := g.player
	if not p.alive:
		p.revive(1.0)
	match id:
		"f1":
			if not g.world is Topo:
				g.terra = false
				g.reino = false
				g.stage = maxi(g.stage, g.trip)
				await g.main.travel()
			if await settled(g):
				for o: Interact in g.get_tree().get_nodes_in_group("use"):
					if o.type == "pedra":
						o.summit()
						return
		"f2":
			if await to_station(g):
				g.phase = "fim"
				g.main.add_child(Descarte.new(g))
		"f3":
			if not g.world is Trono:
				await g.main.travel(true)
			if await settled(g):
				var fw := -Basis(Vector3.UP, p.yaw).z
				var at := p.global_position + fw * 20
				g.exit_at(Vector3(at.x, 0, at.z), atan2(-fw.x, -fw.z))
				await g.get_tree().create_timer(0.4, false).timeout
				for o: Interact in g.get_tree().get_nodes_in_group("use"):
					if o.type == "saida":
						o.finale()
						return
		"f4":
			if not g.temple is Reator:
				g.terra = true
				g.reino = false
				g.recall = false
				await g.main.travel()
			if await settled(g):
				var r: Reator = g.temple
				p.aboard = null
				p.global_position = r.spot()
				p.reset_physics_interpolation()
				r.phase = "done"
				r.farewell()
		"f5", "f6":
			if not g.world is Reino:
				g.terra = false
				g.reino = true
				g.recall = false
				await g.main.travel()
			if await settled(g) and g.world is Reino:
				var j := Juramento.born(g, g.world as Reino)
				j.comecou = true
				g.add_child(j)
				j.phase = "done"
				j.encerra("jura_leva" if id == "f5" else "jura_poupa")
		"lascas":
			if await to_station(g):
				g.add_child(Porta.new(g, g.world as Estacao))
		"acordar":
			g.recall = false
			g.terra = false
			g.reino = false
			g.stage = 0
			for h in g.huds:
				h.visible = false
			await g.main.back_home()
		"decolar":
			if await to_station(g):
				g.routed = true
				g.recall = false
				p.boarded = 0
				(g.world as Estacao).launch()
		"dobra":
			if await to_station(g):
				(g.world as Estacao).tele.warp(randi() % 6)
		"mutar":
			if await to_station(g):
				for m in g.world.find_children("*", "", true, false):
					if m is Mutagenicos:
						# Comeca ja no pe da rampa.
						m.take(p)
						if m.trail.size() > 1:
							p.global_position = m.trail[-2] + (m.trail[-2] - m.trail[-1]).normalized() * 1.5
							p.reset_physics_interpolation()
							m.trail = [m.trail[-2], m.trail[-1]]
							p.walk_to = m.trail[0]
						return
		"volta":
			if await to_planet(g):
				if not is_instance_valid(g.cargo):
					Cargueiro.call_down(g, false)
				while is_instance_valid(g.cargo) and g.cargo.act != "espera":
					await g.get_tree().process_frame
				if is_instance_valid(g.cargo):
					g.embark()
		"pouso":
			if await to_planet(g):
				g.dropped = true
				await g.main.travel()
		"portal":
			if await to_planet(g):
				g.leave()
		"arma":
			if await to_planet(g):
				crater(g)
		"chao":
			if await to_planet(g):
				g.sink()
		"rei":
			if not g.world is Trono:
				await g.main.travel(true)
			if await settled(g) and (not is_instance_valid(g.lord) or g.lord.dead):
				g.summon()
		"nave":
			if await to_planet(g):
				if is_instance_valid(g.cargo):
					g.cargo.queue_free()
				Cargueiro.call_down(g, false)
		"entrada":
			if await to_planet(g):
				p.land = p.global_position
				if p is Rex:
					g.meteor(p)
				elif p is Crianca:
					g.moonrise(p as Crianca)
				else:
					var n := Berco.of(p)
					g.add_child(n)
					n.bring(p, p.land, p.yaw)
		"renascer":
			if await to_planet(g):
				acting = true
				var was := g.phase
				p.drop_dead()
				await g.get_tree().create_timer(3.4, false).timeout
				acting = false
				if is_instance_valid(p) and not p.alive:
					g.phase = was
					Sfx.music("explore")
					p.revive(1.0)
		"scanner":
			if await to_planet(g):
				Escaner.call_down(g)
		"b_ovo", "b_satelite", "b_r34", "b_ceu", "b_dele":
			if g.world is Estacao or g.world is Trono or g.world is Topo:
				if not await to_planet(g):
					return
			await play(p, id.trim_prefix("b_"))


static var turn := 0


static func play(p: Player, who: String) -> void:
	## Chama a brincadeira com um companheiro; se ele nao esta com o jogador, aparece antes.
	if who == "dele":
		var own: Array = Brinca.PETS[p.skit.kind()].filter(func(q: String) -> bool: return q not in ["ovo", "satelite", "r34", "ceu"])
		turn += 1
		who = own[turn % own.size()]
		if not p.has(who):
			var a := {pts = p.gear.pts, eq = {}}
			for q: String in p.gear.on:
				var f := Equipa.ficha(Elenco.who(p), q)
				if f and f[2] != "extra":
					a.eq[f[2]] = q
			a.eq.extra = who
			p.gear.wear(a)
	elif p.n(who) < 1:
		p.add_item(who)
	# O companheiro novo precisa chegar perto antes.
	var t := 0.0
	while is_instance_valid(p) and t < 6 and (t < 0.8 or not p.skit.free_(who) or not p.is_on_floor() or p.skit.busy()):
		t += p.get_process_delta_time()
		await Engine.get_main_loop().process_frame
	if is_instance_valid(p):
		p.skit.finish()
		p.skit.begin(who)
		if not p.skit.on() and p.hud:
			p.hud.say("Sem espaço para a pedra aqui: ande um pouco e tente de novo" if who == "satelite" and p is Rex else "Ele está ocupado agora")


static func crater(g: Game) -> void:
	## Cratera ja aberta na frente do jogador, e o ritual comeca sozinho.
	var p := g.player
	var w := g.world
	var fw := -Basis(Vector3.UP, p.yaw).z
	var best := p.global_position + fw * 9
	var low := INF
	for i in 48:
		var q := p.global_position + fw.rotated(Vector3.UP, i * 2.39996) * (8.0 + i * 0.8)
		if w.rock_at(q.x, q.z) or w.wet_at(w.on(q.x, q.z)):
			continue
		var bad := i * 0.02
		for k in 8:
			var o := Vector2.from_angle(k * TAU / 8) * 4.0
			bad += absf(w.h(q.x + o.x, q.z + o.y) - w.h(q.x, q.z))
		if not w.open_at(q.x, q.z, 5.0):
			bad += 30
		if bad < low:
			low = bad
			best = q
	var c := Cratera.new()
	c.game = g
	c.position = w.on(best.x, best.z)
	c.noise.seed = randi()
	g.add_child(c)
	await g.get_tree().process_frame
	c.wide = Cratera.BIG
	c.shape()
	c.settle()
	c.phase = "aberta"
	c.goal = 1.1
	p.violet = false
	var v := (p.global_position - c.position) * Vector3(1, 0, 1)
	var near_ := c.position + v.normalized() * 4.6
	p.global_position = w.on(near_.x, near_.z) + Vector3.UP * 0.2
	p.reset_physics_interpolation()
	await g.get_tree().create_timer(0.8, false).timeout
	if is_instance_valid(c):
		c.begin(p)


static func pack(g: Game, n: int) -> void:
	var own := g.kin()
	for i in n:
		g.spawn(own.pick_random())


static func soldado(g: Game, id: String) -> void:
	## Um soldado do Reino na frente do jogador. Gargula e bau chegam dormindo, como no mapa.
	var fw := -Basis(Vector3.UP, g.player.yaw).z
	var q := g.player.global_position + fw * (24.0 if id == "gargula" else 9.0)
	g.posta(id, g.world.on(q.x, q.z), g.player)


static func purge(g: Game) -> void:
	for f in g.get_tree().get_nodes_in_group("foe"):
		if not f.dead and not f is Rei:
			f.hurt(9e9, f.mid(), 0)


static func rain(on: bool) -> void:
	skies = true
	Clima.force = 1.0 if on else 0.0
	if not on and Clima.me:
		Clima.me.wait = 240


static func storm(id: String) -> void:
	if not Tormenta.me:
		return
	if id == "":
		Tormenta.me.stop()
	else:
		Tormenta.me.start(id)


static func pet(g: Game, bone: bool) -> void:
	var p := g.player
	if is_instance_valid(p.pet):
		p.pet.queue_free()
	p.pet = null
	p.pet_bare = bone
	if p.n("ovo"):
		p.hatch()
	else:
		p.add_item("ovo")

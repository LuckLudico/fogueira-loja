extends Node
## Troca entre titulo e partida, carregamento e pausa.

const SIDE := 1.0   # desloca o enquadramento para deixar a heroina a direita
var game: Game
var menu := Menu.new()
var ui := CanvasLayer.new()
var stage: Node3D
var cam: Camera3D
var diff := 1
var planet := 0
var pick_any := not OS.get_cmdline_user_args().is_empty()   # testes escolhem o planeta em qualquer dificuldade
var busy := false
var station := OS.get_cmdline_user_args().is_empty()     # testes comecam direto no planeta
var t := 0.0
var stand_at := Transform3D()


func _ready() -> void:
	process_mode = PROCESS_MODE_ALWAYS
	menu.main = self
	Rede.main = self
	Input.joy_connection_changed.connect(func(id: int, on: bool):
		if not Cfg.duo:
			return
		if on and Cfg.dev2 not in Input.get_connected_joypads():
			Cfg.dev2 = id
		elif not on and id == Cfg.dev2 and can_pause():
			pause())
	if not Saude.check():
		OS.alert("Alguns arquivos do jogo não foram preparados neste PC, e por isso os personagens e itens não apareceriam.\n\nAbra o Atlas de novo pelo JOGAR.bat ou pela Fogueira e espere a preparação terminar sem fechar a janela.", "Brasa")
		get_tree().quit()
		return
	add_child(ui)
	add_child(menu)
	for id in ["hero/helmet", "alien/rasgador", "alien/cuspidor", "alien/bruto", "alien/planador", "world/bau", "world/cavernas", "world/vida", "alien/crocodilo", "alien/hipopotamo", "alien/javali", "alien/escorpiao", "alien/gaviao", "alien/larva", "alien/leviata", "alien/ermitao", "alien/tubarinho", "alien/tamarutaca", "alien/lobo", "alien/goblin", "alien/verme_neve", "alien/carneiro", "alien/medusa", "alien/caranguejo", "alien/louva", "alien/arraia", "alien/colosso", "alien/soberana", "alien/yeti", "alien/verme", "alien/draco", "alien/queimado", "alien/vespa", "alien/sorriso", "alien/rei", "world/trono", "world/topo", "world/longe19", "world/crags19", "world/maravilhas", "world/rochas9", "world/colonia", "world/corpos", "hero/itens", "world/lascas", "world/natureza", "world/log", "world/props", "world/rocks", "world/arch", "world/obelisco", "world/tree_d", "world/giga_a", "world/giga_b", "world/giga_c"]:
		Lib.parts(id)
	home()


func clean() -> void:
	get_tree().paused = false
	Engine.time_scale = 1
	menu.close()
	for c in get_children():
		if c is Final or c is Cume or c.is_in_group("cena_final"):
			c.queue_free()
	for x in [game, stage]:
		if x:
			x.queue_free()
	if game:
		for h in game.huds:
			h.queue_free()
	game = null
	stage = null
	Fx.clear()
	Vfx.clear()
	Vfx.target = null
	Player.squad = []
	await get_tree().process_frame


func home() -> void:
	if busy:
		return
	if Rede.on:
		Rede.close()
	busy = true
	await menu.cover(true, 0.3)
	await clean()
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	stage = Node3D.new()
	add_child(stage)
	var w := World.novo(World.index(planet), 77)
	stage.add_child(w)
	await w.build()
	# Vitrine: heroina diante do templo.
	var tp := Interact.new()
	tp.type = "temple"
	tp.set_process(false)
	tp.position = w.temple_at
	stage.add_child(tp)
	var out := -Vector3(w.temple_at.x, 0, w.temple_at.z).normalized()
	var side := out.cross(Vector3.UP)
	var p := w.temple_at + out * 12.5
	if w.fort:
		# Na Terra, a vitrine e o patio da base.
		tp.queue_free()
		p = w.fort.at(Vector3(0, 0, 25))
	stand_at = Transform3D(Basis(out, Vector3.UP, side), w.on(p.x, p.z))
	stand()
	var at := stand_at.origin
	cam = Camera3D.new()
	cam.cull_mask &= ~Mutante.HEAT
	cam.fov = 48
	cam.far = 2600
	stage.add_child(cam)
	cam.global_position = at + out * 4.6 - side * 0.4 + Vector3.UP * 1.15
	var floor_ := w.h(cam.global_position.x, cam.global_position.z)
	cam.global_position.y = maxf(cam.global_position.y, floor_ + 0.7)
	cam.look_at(at + Vector3.UP * 1.75 + side * SIDE)
	cam.set_meta("rest", cam.global_transform)
	cam.make_current()
	for i in 4:
		await get_tree().process_frame
	Sfx.music("menu")
	menu.open("title", false)
	menu.cover(false, 1.0)
	busy = false


func stand() -> void:
	## Coloca na vitrine o personagem escolhido.
	if not stage or not cam and stage is Gallery:
		return
	for c in stage.get_children():
		if c is Hero:
			c.queue_free()
	Cfg.pair()
	for i in 2 if Cfg.duo else 1:
		var id: String = Cfg.v["who2" if i else "who"]
		var rex := id == "rex"
		var h := Elenco.doll(id)
		var out := stand_at.basis.x
		var p := stand_at.origin - out * (2.6 if rex else 0.0) + stand_at.basis.z * (0.9 if rex else 0.0)
		if Cfg.duo:
			p = stand_at.origin - out * (3.4 if rex else 2.3) + stand_at.basis.z * (-0.6 if i == 0 else 1.7)
		h.position = World.me.on(p.x, p.z)
		h.rotation.y = atan2(out.x, out.z) - 0.3
		stage.add_child(h)
		if Cfg.duo:
			var l := Label3D.new()
			l.text = "P%d" % (i + 1)
			l.font = load("res://assets/ui/Bold.ttf")
			l.font_size = 120
			l.pixel_size = 0.0035
			l.modulate = Cfg.MARK[i]
			l.outline_modulate = Color(0.02, 0.03, 0.05)
			l.outline_size = 34
			l.billboard = BaseMaterial3D.BILLBOARD_ENABLED
			l.position.y = 3.5 if rex else 2.35
			h.add_child(l)


func gallery() -> void:
	if busy:
		return
	busy = true
	await menu.cover(true, 0.3)
	await clean()
	cam = null
	var g := Gallery.new()
	stage = g
	add_child(g)
	menu.open("gallery", false)
	await get_tree().process_frame
	menu.cover(false, 0.5)
	busy = false


func start_at() -> int:
	## So o Explorador escolhe onde comeca; as outras partem da Mata, ou de onde o teleporte deixou a estacao.
	# Conta antiga pode ter parado na Terra: agora la so se chega pelo monitor.
	return planet if pick_any or Game.DIFF[diff].has("free") else Conta.orbit % 7 if Conta.ends >= Teleporte.NEED else 0


func play() -> void:
	if Rede.on:
		# Na rede so quem criou a sala comeca, e comeca para todos.
		Rede.start(diff, start_at())
		return
	play_now()


func lost(why: String) -> void:
	## A sala fechou no meio da partida.
	while busy:
		await get_tree().process_frame
	await home()
	menu.open("sala", false)
	Rede.note = why
	menu.open("sala", false)


func play_now() -> void:
	while busy and Rede.playing:
		await get_tree().process_frame
	if busy:
		return
	busy = true
	Sfx.music("")
	await menu.cover(true)
	await clean()
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	game = Game.new()
	game.process_mode = PROCESS_MODE_PAUSABLE
	game.main = self
	if diff == 0 and planet == 8:       # na Brisa o Reino nao abre
		planet = 0
	game.diff = diff
	game.first = start_at()
	add_child(game)
	await game.start()
	for h in game.huds:
		ui.add_child(h)
	game.over.connect(func():
		if game and game.up().is_empty() and not Painel.acting:
			Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
			menu.open("dead", false))
	await Rede.gather()
	menu.cover(false, 0.8)
	game.arrive()
	busy = false


func travel(court := false) -> void:
	busy = true
	await menu.cover(true, 0.7)
	if court:
		await game.enter_court()
		await get_tree().process_frame
		await Rede.gather()
		Sfx.music("")
		menu.cover(false, 2.2)
		game.tell("Mar de Sangue", "Algo espera além da névoa")
		busy = false
		return
	await game.enter()
	await Rede.gather()
	menu.cover(false, 0.8)
	game.arrive()
	busy = false


func back_home() -> void:
	## No meio da missao, o cargueiro traz todo mundo de volta para a estacao.
	busy = true
	Sfx.music("")
	await menu.cover(true, 0.5)
	await game.enter_station()
	await Rede.gather()
	for p in game.squad:
		if not p.remote:
			p.cam.make_current()
	menu.cover(false, 0.8)
	game.arrive()
	busy = false


func loop() -> void:
	## Fim de jogo, de novo: mesma partida, mesmos itens, de volta a estacao.
	if busy or not game:
		return
	busy = true
	Sfx.music("")
	await menu.cover(true, 0.7)
	menu.close()
	for c in get_children():
		if c is Final or c is Cume or c.is_in_group("cena_final"):
			c.queue_free()
	await get_tree().process_frame
	Engine.time_scale = 1
	await game.again()
	for h in game.huds:
		h.visible = true
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	menu.cover(false, 0.8)
	game.arrive()
	busy = false


func pause() -> void:
	get_tree().paused = not Rede.playing
	for h in game.huds:
		h.visible = false
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	menu.open("pause", false)


func resume() -> void:
	# Na cena final a tela continua limpa depois da pausa.
	for h in game.huds:
		h.visible = game.phase != "fim"
	menu.close()
	get_tree().paused = false
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED


func _process(d: float) -> void:
	t += d
	if stage and cam and is_instance_valid(cam):
		var r: Transform3D = cam.get_meta("rest", cam.global_transform)
		cam.global_transform = r.translated_local(Vector3(sin(t * 0.21) * 0.16, sin(t * 0.33) * 0.06, 0))


func can_pause() -> bool:
	return game and not busy and not menu.here and game.player and not game.up().is_empty()


func _unhandled_input(e: InputEvent) -> void:
	if e is InputEventKey and e.pressed and not e.echo and e.physical_keycode == KEY_F1 and can_pause() and game.calm():
		pause()
		menu.open("dev")
		get_viewport().set_input_as_handled()
		return
	var start := e.is_action_pressed("pause")
	if (e.is_action_pressed("ui_cancel") and not (e is InputEventJoypadButton or e is InputEventJoypadMotion) or start) and can_pause():
		pause()
		get_viewport().set_input_as_handled()


func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT and OS.get_cmdline_user_args().is_empty() and can_pause():
		pause()

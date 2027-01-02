class_name Juramento
extends Interact
## O objetivo do Reino, no lugar do templo: tres sinos soltam a Jura, e tocar nela chama Alvorn.
## Vencido, ele se rende, e o grupo escolhe: levar a espada ou deixar o guardiao no posto.

var w: Reino
var sinos := 0
var boneco: Corpo                 # Alvorn enrolado no punho, antes da luta
var avisou := 0.0
var abriu := 0.0
var comecou := false
var voto_ := ""                   # escolha em andamento
var voto_t := 0.0
var opcoes: Array[Interact] = []
var conta := 0.0
var soprou := false


static func born(g: Game, mundo: Reino) -> Juramento:
	var r := Juramento.new()
	r.type = "temple"
	r.game = g
	r.w = mundo
	r.position = mundo.jura()
	return r


func _ready() -> void:
	add_to_group("use")
	reach = 5.5
	boneco = Corpo.novo("alvorn")
	add_child(boneco)
	boneco.position = Vector3.UP * w.punho
	if w.espada:
		boneco.global_transform = w.ninho      # dorme na inclinacao da espada
	boneco.play("enrolado", 0.0)
	lamp = OmniLight3D.new()
	lamp.light_color = Jurado.NEVOA
	lamp.omni_range = 46
	lamp.light_energy = 3.0
	lamp.position = Vector3(0, 9, 12)
	add_child(lamp)
	for i in w.sinos.size():
		if i < 2:
			game.add_child(Sino.novo(game, i, w.sinos[i]))
	Marco.todos(game, w)


func spot() -> Vector3:
	return global_position + Vector3(0, 1.2, 11)


func holds(p: Player) -> bool:
	return p.global_position.distance_to(global_position) < Reino.MURO


func gift() -> Vector3:
	return w.on(global_position.x, global_position.z + 20) + Vector3.UP * 2


func prompt(_p: Player = null) -> String:
	return "Tocar a Jura" if phase == "idle" and sinos >= 3 else ""


func open_now() -> bool:
	return not used and phase == "idle" and sinos >= 3


func meta() -> String:
	match phase:
		"idle": return "Toque os sinos  (%d/3)" % sinos if sinos < 3 else "Toque na Jura"
		"charge": return "Derrote Alvorn"
	return "Escolha o fim do juramento"


func use(_p: Player) -> void:
	if Rede.client():
		Rede.ask(type)
		return
	if open_now():
		kindle()
		game.wake()


func badalada(n: int) -> void:
	sinos += 1
	var k := sinos
	game.tell(["Primeira badalada", "Segunda badalada", "Terceira badalada"][mini(k, 3) - 1], "Uma corrente da Jura arrebentou" if k < 3 else "A névoa se abriu. Toque na Jura")
	if k >= 3 and not game.calm():
		Feats.win("sino")
	get_tree().create_timer(0.9, false).timeout.connect(func():
		if is_inside_tree():
			w.rompe(k - 1))
	if k >= 3:
		get_tree().create_timer(1.6, false).timeout.connect(func(): abriu = 0.01)
	if is_instance_valid(boneco):
		Sfx.far("r41_rugido", boneco.global_position, 4 + 3 * k, 0.95 - 0.05 * k)
	var o := global_position
	Cena.passa(game, 3.4, func(f: Filme, _p: Player, t: float):
		var a := 0.9 + n * 1.3 + t * 0.06
		f.look(_p, w.na_lamina(w.punho * 0.9) + Vector3(cos(a) * 84, 6, sin(a) * 84), w.na_lamina(w.punho * (1.08 - 0.02 * t)), 46 - t * 1.5))


func chama() -> void:
	## Painel de testes: pula os sinos, leva o grupo ate o monte e Alvorn desce.
	if phase != "idle":
		game.shout("A luta deste mundo já aconteceu")
		return
	for i in 3:
		w.rompe(i)
	sinos = 3
	for p: Player in game.up():
		if not p.remote:
			p.global_position = w.on(spot().x + p.seat * 2.0, spot().z + 6.0) + Vector3.UP * 0.5
			p.velocity = Vector3.ZERO
			p.reset_physics_interpolation()
	kindle()
	game.king = "alvorn"
	game.wake()


func kindle() -> void:
	if phase != "idle":
		return
	phase = "charge"
	charge = 1                      # aqui nao ha o que carregar: so a luta
	abriu = maxf(abriu, 0.01)
	w.rompe(3)
	Sfx.at("portal_liga", global_position, 8, 0.5)
	Fx.jolt(1.0)
	Fx.flash(global_position + Vector3.UP * 6, Jurado.NEVOA, 14, 0.6)


func desceu(b: Alvorn) -> void:
	## O dragao de verdade nasceu: o enfeite some e a camera acompanha a descida.
	if is_instance_valid(boneco):
		boneco.queue_free()
	var o := global_position
	Cena.passa(game, 6.2, func(f: Filme, p: Player, t: float):
		if not is_instance_valid(b):
			return
		var c := b.mid()
		if t < 3.5:
			f.look(p, w.na_lamina(w.punho) + Vector3(44, 12 - t * 4, 62), c, 48)
		else:
			f.look(p, w.on(o.x + 9, o.z + 74) + Vector3.UP * 3.2, c, 62),
		func():
			if is_instance_valid(b) and b.poupado:
				game.tell("Ele se lembra de você", "Mesmo assim, cumpre o juramento"))


func finish() -> void:
	## Ele se rendeu.
	if phase == "done":
		return
	phase = "done"
	charge = 1
	game.cleared()
	game.tell("Alvorn se rendeu", "Leve a Jura ou deixe o guardião no posto")
	var b := dragao()
	var em := b.global_position + Vector3(sin(b.yaw), 0, cos(b.yaw)) * 17 if b else global_position + Vector3(0, 0, 30)
	opcoes = [Escolha.nova(self, "jura_leva", spot()), Escolha.nova(self, "jura_poupa", w.on(em.x, em.z))]
	for q in opcoes:
		game.add_child(q)


func dragao() -> Alvorn:
	for c in game.get_children():
		if c is Alvorn:
			return c
	return null


func vota(qual: String, p: Player) -> void:
	## So o PC que comanda chega aqui. Em grupo, da cinco segundos para alguem cancelar.
	if used:
		return
	if voto_:
		Rede.news("jura_voto", ["", 0])
		anuncia("", 0)
		return
	if game.squad.size() < 2:
		decide(qual)
		return
	Rede.news("jura_voto", [qual, p.seat])
	anuncia(qual, p.seat)


func anuncia(qual: String, seat: int) -> void:
	voto_ = qual
	voto_t = 5.0
	if qual == "":
		game.tell("Escolha cancelada", "Conversem e escolham de novo")
		return
	var quem := "P%d" % (seat + 1)
	game.tell("%s quer %s" % [quem, "levar a Jura" if qual == "jura_leva" else "poupar Alvorn"], "Interaja de novo em 5 segundos para cancelar")


func decide(qual: String) -> void:
	Rede.news("jura_fim", [qual])
	encerra(qual)


func encerra(qual: String) -> void:
	if used:
		return
	used = true
	voto_ = ""
	for q in opcoes:
		if is_instance_valid(q):
			q.used = true
	game.phase = "fim"
	game.main.add_child(Voto.new(game, self, qual))


func chegada() -> void:
	## Primeira vista do Reino: do portao ate o dragao enrolado no punho da espada.
	var o := global_position
	var s := w.on(w.start.x, w.start.y)
	Sfx.music("explore")
	Cena.passa(game, 7.5, func(f: Filme, p: Player, t: float):
		var u := smoothstep(0, 7.5, t)
		if t < 4.2:
			var from := s + Vector3(34 - 30 * u, 7 + 26 * u, 26 - 60 * u)
			f.look(p, from, w.na_lamina(w.punho * lerpf(0.25, 0.6, u)), 55)
		else:
			var a := 0.7 + (t - 4.2) * 0.09
			f.look(p, w.na_lamina(w.punho) + Vector3(sin(a) * 74, 24, cos(a) * 74), w.na_lamina(w.punho + 12), 44),
		func(): game.tell("Reino do Juramento", "Três sinos prendem a espada"))


func _process(d: float) -> void:
	clock += d
	if is_instance_valid(boneco):
		boneco.animate(d, Vector3.ZERO)
		if boneco.olhos:
			boneco.olhos.alvo = game.player
	lamp.light_energy = 2.4 + sin(clock * 1.7) * 0.7
	if abriu > 0 and abriu < 1:
		if not soprou and Campo.me:
			# A nevoa se abre de dentro para fora e leva as petalas junto.
			soprou = true
			Campo.me.onda(w.jura(), 120, 2.4)
		abriu = minf(abriu + d * 0.35, 1)
		w.muro.set_shader_parameter("abre", abriu)
		if abriu >= 1:
			w.muro_no.visible = false
	if not comecou and game.phase == "hunt" and not game.player.frozen:
		comecou = true
		chegada()
		game.povoa()
	if voto_:
		voto_t -= d
		if voto_t <= 0 and not Rede.client():
			decide(voto_)
	# A torre do mago.
	if fmod(clock, 0.5) < d and game.phase in ["hunt", "boss", "clear"]:
		for p: Player in game.squad:
			if not p.remote and p.alive and not game.calm() and p.global_position.y > w.mago.y - 3 and Vector2(p.global_position.x - w.mago.x, p.global_position.z - w.mago.z).length() < 16:
				Feats.win("grimorio")
		if game.player and game.player.global_position.distance_to(global_position) < 190:
			for i in 2:
				var a := randf() * TAU
				var r := randf_range(20, 110)
				Vfx.nevoa(w.on(global_position.x + cos(a) * r, global_position.z + sin(a) * r) + Vector3.UP * 0.3, Vector3(0.5, 0.15, 0.2), 1.5, 5.5, 4.5, Color(0.42, 0.06, 0.05, 0.9), 0.3, 0.05)


func _physics_process(d: float) -> void:
	# A nevoa nao deixa entrar na arena antes do terceiro sino.
	avisou = maxf(avisou - d, 0)
	if sinos >= 3 or phase != "idle":
		return
	for p: Player in game.squad:
		if p.remote or not p.alive or not p.is_inside_tree():
			continue
		var v := (p.global_position - global_position) * Vector3(1, 0, 1)
		if v.length() < Reino.MURO + 1 and v.length() > 0.1:
			var n := v.normalized()
			p.global_position += n * (Reino.MURO + 1 - v.length())
			p.velocity += n * maxf(4 - p.velocity.dot(n), 0)
			if avisou <= 0:
				avisou = 4.0
				p.hud.say("A névoa não abre. Toque os três sinos")
				Sfx.at("deny" if "deny" in Sfx.bank else "ui_move", p.global_position, -8)

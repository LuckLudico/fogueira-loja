class_name Destino
extends Node3D
## Monitor ao lado das escotilhas, na volta a estacao: encerrar a missao ou levar tudo para a Terra.

const ICE := Color(0.55, 0.92, 1.0)
var home: Estacao
var game: Game
var who: Player
var pick := 1
var hold := 0.0
var passo := 0.5
var sure := false
var head: Label3D
var rows: Array[Label3D] = []
var notes: Array[Label3D] = []
var bar: MeshInstance3D
var use_ := Interact.new()
var tip_: Label3D


func _init(h: Estacao) -> void:
	home = h
	game = h.game


func _ready() -> void:
	position = Vector3(0, 0, -21.3)
	Lib.crafted(self, "world/portal", "painel", 0.5, 1.8, 2.6)
	home.solid_(position + Vector3.UP * 0.7, Vector3(1.7, 1.4, 0.7))
	home.glow_(Vector3(0, 2.6, 0.9), ICE, 5.0, 1.1, self)
	var t := home.tele
	var glass := Node3D.new()
	add_child(glass)
	glass.position = Vector3(0, 2.95, -0.18)
	glass.scale = Vector3.ONE * 1.45
	glass.rotation_degrees.x = 3
	glass.add_child(t.plate(Vector2(3.10, 1.50), Vector3(0, 0, 0), Color(0.012, 0.045, 0.075)))
	for s in [-1.0, 1.0]:
		glass.add_child(t.plate(Vector2(3.10, 0.016), Vector3(0, 0.75 * s, 0.004), Color(0.35, 0.80, 1.0)))
	bar = t.plate(Vector2(2.94, 0.46), Vector3(0, 0, 0.006), Color(0.06, 0.24, 0.38))
	glass.add_child(bar)
	head = line(glass, "MISSÃO CONCLUÍDA: DESERTO DE SANGUE" if game.plot else "NAVE DE VOLTA: " + Registro.title(World.deal(game.left_).name).to_upper(), 34, Vector3(0, 0.58, 0.012), Color(1, 0.76, 0.40))
	passo = 0.50 if choices().size() < 3 else 0.35
	bar.scale.y = passo / 0.50
	for i in choices().size():
		var y := 0.24 - i * passo
		rows.append(line(glass, choices()[i][0], 60 if passo > 0.4 else 46, Vector3(0, y + 0.06, 0.012), Color.WHITE))
		notes.append(line(glass, choices()[i][1], 33 if passo > 0.4 else 27, Vector3(0, y - 0.12 * passo / 0.50, 0.012), ICE))
	tip_ = line(glass, "", 30, Vector3(0, -0.62, 0.012), Color(0.85, 0.95, 1.0))
	use_.type = "destino"
	use_.game = game
	use_.reach = 2.4
	use_.set_meta("lar", self)
	add_child(use_)
	use_.position = Vector3(0, 0.3, 1.5)
	show_()


func choices() -> Array:
	if game.plot:
		var l := [["Encerrar a missão", "O planeta já está além da capacidade de exploração", "fim"]]
		if Conta.paz:
			l.append(["Viajar para a Terra", "Mundo de origem. Trinta mil anos sem contato", "terra"])
		if Conta.reino:
			l.append(["Seguir as Lascas", "Reino do Juramento. Um sinal dentro de uma espada", "reino"])
		return l
	var next := "Topo do mundo" if game.at_top() else Registro.title(World.deal(game.land()).name)
	return [["Voltar para " + Registro.title(World.deal(game.left_).name), "Pousar de novo no mesmo mundo", "volta"], ["Seguir para " + next, "Próxima parada da viagem", "segue"]]


func line(on: Node3D, t: String, size: int, p: Vector3, c: Color) -> Label3D:
	var l := home.tele.text_(size, 0.0031, c)
	l.billboard = BaseMaterial3D.BILLBOARD_DISABLED
	l.text = t
	l.position = p
	on.add_child(l)
	return l


func note() -> String:
	return "Escolher o destino" if home.act == "" and not who and not game.terra and not game.reino and game.phase == "lobby" and not game.routed else ""


func show_() -> void:
	bar.position.y = 0.24 - pick * passo - 0.02
	for i in rows.size():
		var on := i == pick
		rows[i].modulate = Color.WHITE if on else Color(0.55, 0.75, 0.85)
		notes[i].modulate = ICE if on else Color(ICE, 0.45)
	if not game.routed:
		rows[0].text = choices()[0][0] if not sure else "Confirmar: encerrar a missão"
	rows[0].modulate = Color(1.0, 0.62, 0.42) if sure else rows[0].modulate
	for r in rows:
		r.font_size = mini(60 if passo > 0.4 else 46, int((60 if passo > 0.4 else 46) * 23.0 / maxf(r.text.length(), 1)))
	tip_.text = "Cima e baixo: trocar     %s: escolher     %s: sair" % [Cfg.key("use", who.slot), Cfg.key("jump", who.slot)] if who else ""
	if game.terra or game.reino:
		head.text = "DESTINO: TERRA" if game.terra else "DESTINO: REINO DO JURAMENTO"
		for i in rows.size():
			rows[i].text = "" if i != 1 else "Terra" if game.terra else "Reino do Juramento"
			notes[i].text = "" if i != 1 else "Estação em órbita. Escotilhas liberadas."


func use(p: Player) -> void:
	if note() == "" or p.remote:
		return
	if Rede.client():
		p.hud.say("Quem criou a sala escolhe o destino")
		return
	who = p
	hold = 0.25
	sure = false
	p.frozen = true
	p.velocity = Vector3.ZERO
	Sfx.ui("ui_click", -4)
	show_()


func leave() -> void:
	if is_instance_valid(who):
		who.frozen = false
	who = null
	sure = false
	show_()


func _process(d: float) -> void:
	if not who:
		return
	if not is_instance_valid(who) or home.act != "":
		who = null
		return
	who.listen(d)
	who.yaw = lerp_angle(who.yaw, 0.0, 1 - exp(-5 * d))
	who.facing = lerp_angle(who.facing, PI, 1 - exp(-8 * d))
	hold = maxf(hold - d, 0)
	var c: Dictionary = who.cmd
	if hold <= 0 and absf(c.move.y) > 0.5:
		hold = 0.28
		pick = posmod(pick + (1 if c.move.y > 0 else -1), rows.size())
		sure = false
		Sfx.ui("ui_move", -6)
		show_()
	elif hold < 0.1 and c.use:
		c.use = false
		hold = 0.3
		if pick == 0 and not sure and game.plot:
			sure = true
			Sfx.ui("ui_move", -4)
			show_()
			return
		Sfx.ui("ui_click", -2)
		var go: String = choices()[pick][2]
		leave()
		Rede.news("destino", [go])
		order(go)
	elif c.jump and hold < 0.1:
		c.jump = false
		leave()


func order(n: String) -> void:
	## Vale para todos os PCs da sala.
	if not game.plot:
		game.routed = true
		if n == "volta":
			game.stage -= 1
			game.terra = game.left_terra
			game.reino = game.left_reino
		head.text = "DESTINO ESCOLHIDO"
		for i in 2:
			rows[i].text = "" if i == 0 else ("Topo do mundo" if game.at_top() else Registro.title(World.deal(game.land()).name))
			notes[i].text = "" if i == 0 else "Escotilhas liberadas."
		pick = 1
		if n == "segue":
			home.tele.warp(6 if game.at_top() else game.land(), true)
		else:
			Sfx.ui("portal", -8)
			for p in game.squad:
				if not p.remote:
					p.hud.say("Escotilhas liberadas")
		return
	if n in ["terra", "reino"]:
		game.terra = n == "terra"
		game.reino = n == "reino"
		home.tele.warp(7 if game.terra else 8, true)
		show_()
		return
	game.phase = "fim"
	game.main.add_child(Descarte.new(game))

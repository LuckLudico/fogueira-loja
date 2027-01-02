class_name Menu
extends CanvasLayer
## Telas: titulo, preparacao, opcoes, creditos, pausa e fim.

var main: Node
var page: Control
var stack: Array[String] = []
var here := ""
var bold: Font = load("res://assets/ui/Bold.ttf")
var med: Font = load("res://assets/ui/Medium.ttf")
var veil := ColorRect.new()
var load_box := Control.new()
var load_t := 0.0
var meter := Label.new()
var slot := 0            # de quem e a escolha de personagem
var first_pad := -1      # aparelho do jogador 1 ao chamar o segundo
var plea: Label
const VERSION := "42"
const PAPER := Color(0.95, 0.95, 0.91)


func _ready() -> void:
	layer = 10
	process_mode = PROCESS_MODE_ALWAYS
	var th := Theme.new()
	th.default_font = med
	th.default_font_size = 22
	var flat := func(c: Color, line := Color.TRANSPARENT) -> StyleBoxFlat:
		var s := StyleBoxFlat.new()
		s.bg_color = c
		s.border_color = line
		s.border_width_left = 5
		s.content_margin_left = 24
		s.content_margin_right = 24
		s.content_margin_top = 10
		s.content_margin_bottom = 10
		s.corner_radius_bottom_right = 12
		s.corner_detail = 1
		return s
	th.set_stylebox("normal", "Button", flat.call(Color(0.03, 0.045, 0.06, 0.72)))
	th.set_stylebox("hover", "Button", flat.call(Color(0.12, 0.09, 0.07, 0.92), Fx.EMBER))
	th.set_stylebox("focus", "Button", flat.call(Color(0.12, 0.09, 0.07, 0.6), Fx.EMBER))
	th.set_stylebox("pressed", "Button", flat.call(Color(0.5, 0.17, 0.04, 0.95), Fx.GOLD))
	th.set_stylebox("hover_pressed", "Button", flat.call(Color(0.5, 0.17, 0.04, 0.95), Fx.GOLD))
	th.set_color("font_color", "Button", PAPER)
	th.set_color("font_hover_color", "Button", Color(1, 0.85, 0.6))
	th.set_font("font", "Button", bold)
	th.set_font_size("font_size", "Button", 25)
	veil.color = Color(0.02, 0.03, 0.045)
	veil.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	veil.mouse_filter = Control.MOUSE_FILTER_IGNORE
	page = Control.new()
	page.theme = th
	page.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	page.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(page)
	add_child(veil)
	load_box.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	load_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(load_box)
	meter.theme = th
	meter.position = Vector2(14, 8)
	meter.add_theme_color_override("font_outline_color", Color.BLACK)
	meter.add_theme_constant_override("outline_size", 6)
	add_child(meter)
	load_box.draw.connect(func():
		var c := load_box.size / 2
		for i in 8:
			var a := i * TAU / 8 + load_t
			var r := 34 if i % 2 == 0 else 20
			load_box.draw_circle(c + Vector2.from_angle(a) * r, 4, Color(Fx.EMBER, 0.35 + 0.65 * absf(sin(load_t * 2 + i))))
		load_box.draw_string(bold, Vector2(0, c.y + 90), "Descendo ao planeta", HORIZONTAL_ALIGNMENT_CENTER, load_box.size.x, 24, PAPER))


var scroll: ScrollContainer


func _process(d: float) -> void:
	load_t += minf(d, 0.05)
	meter.visible = Cfg.v.meter
	if meter.visible and int(load_t * 2) != int((load_t - d) * 2):
		meter.text = "%d FPS" % Engine.get_frames_per_second()
	if here == "title" and not main.busy:
		strange()
	if here and here not in ["dead", "pad"] and Cfg.last >= 0 and not get_viewport().gui_get_focus_owner():
		first()
	if here in ["log", "feats"] and is_instance_valid(scroll):
		scroll.scroll_vertical += int(pow(Cfg.amount(maxi(Cfg.last, 0), "ry", true), 3) * 900 * d)
	if here == "join" and int(load_t * 2) != int((load_t - d) * 2):
		ask()
	if load_box.visible:
		load_box.queue_redraw()


func cover(on: bool, time := 0.5) -> void:
	if on:
		veil.visible = true
		var t := create_tween()
		t.tween_property(veil, "modulate:a", 1.0, time)
		await t.finished
		load_box.visible = true
	else:
		load_box.visible = false
		var t := create_tween()
		t.tween_property(veil, "modulate:a", 0.0, time)
		t.tween_callback(veil.hide)


func fade_left(w: float) -> void:
	var g := GradientTexture2D.new()
	g.gradient = Gradient.new()
	g.gradient.colors = PackedColorArray([Color(0.02, 0.03, 0.045, 0.82), Color(0.02, 0.03, 0.045, 0)])
	g.fill_to = Vector2(1, 0)
	var r := TextureRect.new()
	r.texture = g
	r.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	r.anchor_right = w
	r.offset_right = 0
	page.add_child(r)


func wipe() -> void:
	for c in page.get_children():
		page.remove_child(c)
		c.queue_free()


func close() -> void:
	wipe()
	here = ""
	stack.clear()


func open(id: String, push := true) -> void:
	if push and here:
		stack.append(here)
	here = id
	wipe()
	call("p_" + id)
	hint()
	# Quem morre apertando pular nao pode recomecar sem querer.
	await get_tree().create_timer(0.8 if id == "dead" else 0.0).timeout
	if here == id:
		first()


var asked := {}


func strange() -> void:
	## Controle desconhecido na tela inicial: ja abre o mapeamento, sem precisar de mouse.
	for i: int in Cfg.linked():
		if i not in asked and Cfg.alien(i):
			asked[i] = true
			open("pad")
			for c in page.get_children():
				if c is Pad:
					c.dev = i
					c.begin()
					c.note = "O jogo não conhece este controle. Vamos ensinar, botão por botão."
			return


func hint() -> void:
	## Lembra os botoes para quem esta no controle.
	if Cfg.last < 0 or here in ["join", "pad"]:
		return
	var l := label(page, "%s  confirmar        %s  voltar" % [Cfg.title("a", Cfg.last), Cfg.title("b", Cfg.last)], 18, Color(PAPER, 0.7))
	l.position = Vector2(page.size.x - 380, 14)


func first() -> void:
	for b in page.find_children("*", "Button", true, false):
		if b.has_meta("first"):
			b.grab_focus()
			return
	for b in page.find_children("*", "Button", true, false):
		if not b.disabled:
			b.grab_focus()
			break


func back() -> void:
	Sfx.ui("ui_click", -10)
	if stack.is_empty():
		if here == "pause":
			main.resume()
		elif here == "gallery":
			main.home()
		return
	here = ""
	open(stack.pop_back(), false)


func label(p: Node, s: String, px: int, c := PAPER, f: Font = med) -> Label:
	var l := Label.new()
	l.text = s
	l.add_theme_font_override("font", f)
	l.add_theme_font_size_override("font_size", px)
	l.add_theme_color_override("font_color", c)
	l.add_theme_color_override("font_outline_color", Color(0.02, 0.02, 0.04, 0.6))
	l.add_theme_constant_override("outline_size", 6)
	p.add_child(l)
	return l


func button(p: Node, s: String, f: Callable, w := 340.0) -> Button:
	var b := Button.new()
	b.text = s
	b.alignment = HORIZONTAL_ALIGNMENT_LEFT
	b.custom_minimum_size = Vector2(w, 54)
	b.pressed.connect(func():
		Sfx.ui("ui_click", -6)
		f.call())
	b.focus_entered.connect(func(): Sfx.ui("ui_move", -14))
	b.mouse_entered.connect(func(): Sfx.ui("ui_move", -14))
	p.add_child(b)
	return b


func column(x: float, y: float, w := 340.0, gap := 10) -> VBoxContainer:
	var v := VBoxContainer.new()
	v.position = Vector2(x, y)
	v.custom_minimum_size.x = w
	v.add_theme_constant_override("separation", gap)
	page.add_child(v)
	return v


func shade(a: float) -> void:
	var r := ColorRect.new()
	r.color = Color(0.02, 0.03, 0.045, a)
	r.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	page.add_child(r)


func logo(v: Node) -> void:
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 22)
	v.add_child(h)
	var t := TextureRect.new()
	t.texture = load("res://assets/ui/simbolo.png")
	t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	t.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	t.custom_minimum_size = Vector2(118, 118)
	t.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	h.add_child(t)
	label(h, "ATLAS", 124, Color(1, 0.5, 0.16), bold)
	label(v, "Expedição ao planeta que respira", 23, Color(PAPER, 0.85))


func p_title() -> void:
	fade_left(0.6)
	var v := column(110, 70)
	logo(v)
	var gap := Control.new()
	gap.custom_minimum_size.y = 20
	v.add_child(gap)
	button(v, "Jogar", open.bind("prep"))
	button(v, "Multijogador", open.bind("sala"))
	button(v, "Conquistas", open.bind("feats"))
	button(v, "LOG", open.bind("log"))
	button(v, "Galeria", main.gallery)
	button(v, "Opções", open.bind("options"))
	button(v, "Créditos", open.bind("credits"))
	button(v, "Sair do jogo", get_tree().quit)
	account(page.size.x - 400, 60, Conta.xp, 0)
	var ver := label(page, "Atlas  versão " + VERSION, 20, Color(PAPER, 0.8))
	ver.position = Vector2(page.size.x - 400, page.size.y - 58)
	ver.size.x = 340
	ver.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT


func p_feats() -> void:
	shade(0.78)
	var W := page.size.x
	var v := column(110, 44, W - 220, 6)
	label(v, "Conquistas", 46, PAPER, bold)
	label(v, "%d de %d. Cada uma libera um item, que começa a aparecer na próxima partida." % [Feats.have.size(), Feats.LIST.size()], 20, Color(PAPER, 0.75))
	var g := GridContainer.new()
	g.columns = 3
	g.add_theme_constant_override("h_separation", 16)
	g.add_theme_constant_override("v_separation", 16)
	var sc := ScrollContainer.new()
	sc.position = Vector2(110, 150)
	sc.size = Vector2(W - 204, page.size.y - 150 - 116)
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	sc.focus_mode = Control.FOCUS_ALL
	page.add_child(sc)
	scroll = sc
	sc.add_child(g)
	var w := (W - 220 - 32) / 3
	var loop := get_tree()
	for id: String in Feats.LIST:
		var q: Dictionary = Feats.LIST[id]
		var it: Dictionary = Items.ALL[id]
		var on: bool = id in Feats.have
		var c: Color = Items.TIER[it.t]
		var box := Control.new()
		box.mouse_filter = Control.MOUSE_FILTER_PASS
		box.custom_minimum_size = Vector2(w, 184)
		g.add_child(box)
		var tick := func(): box.queue_redraw()
		loop.process_frame.connect(tick)
		box.tree_exited.connect(func(): loop.process_frame.disconnect(tick))
		box.draw.connect(func():
			box.draw_rect(Rect2(0, 0, w, 184), Color(0.03, 0.045, 0.06, 0.86))
			box.draw_rect(Rect2(0, 0, 5, 184), c if on else Color(1, 1, 1, 0.16))
			Shelf.draw(box, Rect2(12, 22, 132, 132), id, 1.0 if on else 0.75, Color.WHITE if on else Color(0.07, 0.08, 0.1))
			box.draw_string(bold, Vector2(158, 38), q.n, HORIZONTAL_ALIGNMENT_LEFT, w - 166, 25, PAPER if on else Color(PAPER, 0.72))
			box.draw_multiline_string(med, Vector2(158, 66), q.d, HORIZONTAL_ALIGNMENT_LEFT, w - 170, 18, 3, Color(PAPER, 0.85 if on else 0.65))
			box.draw_string(bold, Vector2(158, 146), it.n, HORIZONTAL_ALIGNMENT_LEFT, w - 170, 19, c if on else Color(c, 0.6))
			var foot := "Liberado" if on else "Bloqueado"
			if not on and "max" in q:
				var n: int = Feats.count.get(id, 0)
				foot = ("Melhor sequência %d de %d" if id == "lente" else "%d de %d") % [n, q.max]
				box.draw_rect(Rect2(0, 180, w, 4), Color(1, 1, 1, 0.1))
				box.draw_rect(Rect2(0, 180, w * n / q.max, 4), c)
			box.draw_string(med, Vector2(158, 168), foot, HORIZONTAL_ALIGNMENT_LEFT, -1, 16, Fx.GOLD if on else Color(PAPER, 0.5)))
	button(column(110, page.size.y - 96), "Voltar", back, 300)


var log_id := ""


func p_log() -> void:
	## Registros da Atlas e as notas de quem sobreviveu.
	Registro.fetch()
	shade(0.8)
	var W := page.size.x
	var H := page.size.y
	var ids: Array = Registro.LIST.keys()
	ids.append_array(Registro.EXTRA.filter(func(i): return i in Registro.have))
	var v := column(110, 44, 400, 8)
	label(v, "LOG", 46, PAPER, bold)
	label(v, "%d de %d registros" % [ids.filter(func(i): return i in Registro.LIST and i in Registro.have).size(), Registro.LIST.size()], 20, Color(PAPER, 0.75))
	# Lista rola sozinha: agora ha mais registros do que cabem na tela.
	var roll := ScrollContainer.new()
	roll.custom_minimum_size = Vector2(416, H - 96 - 176)
	roll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	roll.follow_focus = true
	v.add_child(roll)
	v = VBoxContainer.new()
	v.add_theme_constant_override("separation", 8)
	roll.add_child(v)
	var bg := ButtonGroup.new()
	if log_id not in Registro.have:
		log_id = Registro.fresh if Registro.fresh in Registro.have else ""
		if log_id == "" and not Registro.have.is_empty():
			log_id = ids.filter(func(i): return i in Registro.have)[0]
	for id: String in ids:
		var on: bool = id in Registro.have
		var b := button(v, id if on else "??????", func():
			log_id = id
			here = ""
			open("log", false), 400)
		b.disabled = not on
		if on:
			b.toggle_mode = true
			b.button_group = bg
			b.button_pressed = id == log_id
			if id == log_id:
				(func():
					if is_instance_valid(roll) and is_instance_valid(b):
						# O menu da o foco ao primeiro item e a lista volta ao topo: vem depois dele.
						for i in 3:
							await get_tree().process_frame
						if is_instance_valid(roll) and is_instance_valid(b):
							b.grab_focus()
							roll.ensure_control_visible(b)).call_deferred()
	button(column(110, H - 96), "Voltar", back, 300)
	var x := 570.0
	var box := ColorRect.new()
	box.color = Color(0.03, 0.045, 0.06, 0.88)
	box.position = Vector2(x, 60)
	box.size = Vector2(W - x - 80, H - 120)
	page.add_child(box)
	if log_id == "":
		var l := label(box, "Derrote o chefe de um planeta e atravesse o portal para liberar o registro dele.", 24, Color(PAPER, 0.8))
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		l.position = Vector2(40, 40)
		l.size.x = box.size.x - 80
		return
	var sc := ScrollContainer.new()
	sc.position = Vector2(36, 28)
	sc.size = box.size - Vector2(56, 56)
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	sc.focus_mode = Control.FOCUS_ALL
	box.add_child(sc)
	scroll = sc
	var t := VBoxContainer.new()
	t.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	t.add_theme_constant_override("separation", 14)
	sc.add_child(t)
	var e := Registro.entry(log_id)
	label(t, Registro.title(log_id), 40, PAPER, bold)
	if log_id in Registro.LIST:
		label(t, log_id, 24, Color(PAPER, 0.8))
	label(t, e.kind, 18, Fx.GOLD)
	var body_ := label(t, e.log, 22, Color(PAPER, 0.92))
	body_.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	for who: String in Registro.have[log_id]:
		var line_ := ColorRect.new()
		line_.color = Color(Fx.EMBER, 0.7)
		line_.custom_minimum_size.y = 2
		t.add_child(line_)
		label(t, "NOTA DO SOBREVIVENTE  ·  " + Elenco.NAMES[who], 18, Fx.EMBER)
		var n_ := label(t, e.notes[who], 22, Color(1, 0.93, 0.84))
		n_.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	for w: String in Elenco.free_():
		if w in Registro.have[log_id]:
			continue
		var other: String = Elenco.NAMES[w]
		label(t, ("Examine a pedra com %s para ler a outra nota." if log_id == Registro.PENANCE else "Viaje pelo teleporte com %s para ler a outra nota." if log_id == Registro.GATE else "Conserte um satélite com %s para ler a outra nota." if log_id == Registro.DISH else "Liberte o Protetor da Paz com %s para ler a outra nota." if log_id in [Registro.WORLD0, Registro.PEACE] else "Chegue a este final com %s para ler a outra nota." if log_id in [Registro.LETTER, Registro.NOTICE] else "Termine este planeta com %s para ler a outra nota.") % other, 17, Color(PAPER, 0.5))


const WHO := {
	"2b": {n = "2B", s = "Sucateira do vazio  ·  130 de vida  ·  luta de longe", k = [["spark", "Faísca", "Tiro rápido. Cada 5º disparo explode."], ["lance", "Arpão de Luz", "Raio pesado que atravessa todos na linha."], ["dash", "Impulso", "Arrancada invencível. Carrega 3 tiros explosivos."], ["star", "Estrela Cadente", "Bomba que puxa os inimigos e explode. 30 s."]]},
	"rex": {n = "Rex", s = "Titã de magma  ·  250 de vida  ·  luta de perto", k = [["fist", "Punhos de Magma", "Combo de 4 socos que põe fogo nos inimigos."], ["stone", "Pedrada", "Pedra rápida de longe. Recarrega em 1,5 s."], ["leap", "Salto do Titã", "Segure para carregar e solte para saltar até a mira."], ["nova", "Super Nova", "Junta um sol por 3 s e explode tudo em volta. 30 s."]]},
	"lua": {n = "Criança da Lua", s = "Herdeira da espada do Rei  ·  170 de vida  ·  corre sem parar", k = [["blade", "Espada do Rei", "Combo de 4 golpes. No ar, ela mergulha de ponta."], ["blood", "Raio de Sangue", "Segure: até 6 s de raio. Solte para parar antes."], ["rush", "Disparada", "Segure para correr sem fim. Soltou, espera 1 s."], ["realm", "Domínio de Sangue", "30 s em que ninguém foge e o dano dobra. 45 s."]]},
	"paz": {n = "Protetor da Paz", s = "Robô da Atlas  ·  180 de vida  ·  vê o calor dos invisíveis", k = [["cannon", "Canhão Pacificador", "1 tiro por segundo, muito forte, que estoura."], ["fist", "Soco-foguete", "Punho com foguete: dano em área na sua frente."], ["jet", "Voo", "Segure para voar até 10 s. Enche em 4 s."], ["mecha", "Defensor K-9", "Cápsula que vira um mecha gigante por 1 min. 5 min."]]},
}


func p_prep() -> void:
	fade_left(0.65)
	var H := page.size.y
	var W := page.size.x
	var v := column(110, 70, 560, 8)
	label(v, "Preparar expedição", 46, PAPER, bold)
	var team := HBoxContainer.new()
	team.add_theme_constant_override("separation", 10)
	v.add_child(team)
	if not Cfg.duo:
		slot = 0
	var gt := ButtonGroup.new()
	for i in 2:
		var two := i == 1 and not Cfg.duo
		var b := button(team, "+ Segundo jogador" if two else "Jogador %d" % (i + 1), func():
			if two:
				first_pad = Cfg.last
				open("join")
				return
			slot = i
			here = ""
			open("prep", false), 275)
		b.add_theme_font_size_override("font_size", 20)
		b.custom_minimum_size.y = 46
		if not two:
			b.toggle_mode = true
			b.button_group = gt
			b.button_pressed = slot == i
			if Cfg.duo:
				b.draw.connect(func(): Hud.badge(b, Vector2(b.size.x - 34, b.size.y / 2), i, bold, 0.9))
	var own: String = "who2" if slot else "who"
	var pick := HBoxContainer.new()
	pick.add_theme_constant_override("separation", 10)
	v.add_child(pick)
	var g0 := ButtonGroup.new()
	for id: String in WHO:
		if not Elenco.open(id):
			var shut := button(pick, "?", func(): pass, 74)
			shut.disabled = true
			shut.tooltip_text = "Conserte o Protetor da Paz quebrado: 10% de chance em cada mundo, precisa do pet Satélite ou do R34" if id == "paz" else "Derrote o Rei de Sangue uma vez"
			continue
		var b := button(pick, WHO[id].n, func():
			if Cfg.v[own] == id:
				return
			var was: String = Cfg.v[own]
			Cfg.put(own, id)
			if Cfg.duo:
				# Ninguem repete: quem estava com ele fica com o outro.
				if Cfg.v["who" if slot else "who2"] == id:
					Cfg.put("who" if slot else "who2", was)
			main.stand()
			here = ""
			open("prep", false), {"2b": 84, "rex": 84, "lua": 226, "paz": 236}[id] if Elenco.open("paz") else {"2b": 120, "rex": 120, "lua": 270}[id] if Elenco.open("lua") else 150)
		b.toggle_mode = true
		b.button_group = g0
		b.button_pressed = Cfg.v[own] == id
		if Cfg.duo and id in [Cfg.v.who, Cfg.v.who2]:
			var i := 0 if Cfg.v.who == id else 1
			b.draw.connect(func(): Hud.badge(b, Vector2(b.size.x - 34, b.size.y / 2), i, bold))
	label(v, WHO[Cfg.v[own]].s, 20, Fx.GOLD)
	if not Elenco.open("lua"):
		label(v, "Derrote o Rei de Sangue uma vez para liberar alguém novo.", 17, Color(PAPER, 0.7))
	if not Elenco.open("paz"):
		label(v, "Há um robô quebrado em algum mundo: leve um pet robô.", 17, Color(PAPER, 0.7))
	if Cfg.duo:
		label(v, "Cada um com o seu: escolher o do parceiro troca os dois.", 17, Color(PAPER, 0.7))
	if Cfg.v[own] == "rex":
		label(v, "Água tira vida dele, lava cura. 10 s em um lago e o lago some.", 17, Color(PAPER, 0.7))
	for q in WHO[Cfg.v[own]].k:
		var row := Control.new()
		row.custom_minimum_size = Vector2(560, 78)
		v.add_child(row)
		row.draw.connect(func():
			row.draw_rect(Rect2(0, 0, 560, 76), Color(0.03, 0.045, 0.06, 0.76))
			row.draw_rect(Rect2(0, 0, 4, 76), Fx.EMBER)
			Hud.icon(row, Vector2(46, 38), q[0], PAPER)
			row.draw_string(bold, Vector2(94, 32), q[1], HORIZONTAL_ALIGNMENT_LEFT, -1, 22, PAPER)
			row.draw_string(med, Vector2(94, 58), q[2], HORIZONTAL_ALIGNMENT_LEFT, -1, 17, Color(PAPER, 0.75)))
	if slot == 1:
		var off := button(v, "Tirar o segundo jogador", func():
			Cfg.duo = false
			Cfg.dev2 = -1
			slot = 0
			main.stand()
			here = ""
			open("prep", false), 560)
		off.custom_minimum_size.y = 46
		off.add_theme_font_size_override("font_size", 20)
	var g := ButtonGroup.new()
	var r := column(W - 480, 8, 370, 2)
	label(r, "Dificuldade", 30, PAPER, bold)
	var info := Label.new()
	var where_ := VBoxContainer.new()      # so o Explorador escolhe o planeta
	where_.add_theme_constant_override("separation", 1)
	where_.visible = Game.DIFF[main.diff].has("free")
	for i: int in Game.ORDER:
		var b := button(r, Game.DIFF[i].n, func():
			main.diff = i
			info.text = Game.DIFF[i].d
			where_.visible = Game.DIFF[i].has("free"), 370)
		b.toggle_mode = true
		b.button_group = g
		b.button_pressed = i == main.diff
		b.custom_minimum_size.y = 40
		b.add_theme_font_size_override("font_size", 22)
		b.add_theme_color_override("font_pressed_color", Game.DIFF[i].c)
	info.text = Game.DIFF[main.diff].d
	info.add_theme_font_size_override("font_size", 18)
	r.add_child(info)
	r.add_child(where_)
	label(where_, "Primeiro planeta", 30, PAPER, bold)
	var g2 := ButtonGroup.new()
	for i: int in Conta.mundos(Game.DIFF.find_custom(func(q: Dictionary) -> bool: return q.has("free"))):
		var b := button(where_, World.named(i), func(): main.planet = i, 370)
		b.custom_minimum_size.y = 40
		b.add_theme_font_size_override("font_size", 21)
		var tag := Label.new()
		tag.text = Planeta.title(i)
		tag.add_theme_font_size_override("font_size", 14)
		tag.modulate = Color(1, 1, 1, 0.6)
		tag.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		tag.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		tag.mouse_filter = Control.MOUSE_FILTER_IGNORE
		tag.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		tag.offset_right = -14
		b.add_child(tag)
		b.toggle_mode = true
		b.button_group = g2
		b.button_pressed = i == main.planet
	var f := column(W - 480, H - 132, 370, 8)
	button(f, "Embarcar", main.play, 370)
	button(f, "Voltar", back, 370)


func field(v: Node, s: String, hold: String, most: int, w := 340.0) -> LineEdit:
	var e := LineEdit.new()
	e.text = s
	e.placeholder_text = hold
	e.max_length = most
	e.custom_minimum_size = Vector2(w, 54)
	e.add_theme_font_override("font", bold)
	e.add_theme_font_size_override("font_size", 25)
	var b := StyleBoxFlat.new()
	b.bg_color = Color(0.03, 0.045, 0.06, 0.9)
	b.border_color = Color(1, 0.5, 0.16, 0.55)
	b.border_width_bottom = 3
	b.content_margin_left = 16
	b.content_margin_right = 16
	e.add_theme_stylebox_override("normal", b)
	var f: StyleBoxFlat = b.duplicate()
	f.border_color = Color(1, 0.62, 0.25)
	e.add_theme_stylebox_override("focus", f)
	v.add_child(e)
	return e


var typed := ""        # codigo sendo digitado


func p_sala() -> void:
	## Multijogador na rede local: criar ou entrar, e depois a sala de espera.
	fade_left(0.72)
	var redo_ := func():
		if here == "sala":
			open("sala", false)
	if not Rede.changed.is_connected(redo_):
		page.set_meta("redo", redo_)
		Rede.changed.connect(redo_, CONNECT_ONE_SHOT)
		page.tree_exited.connect(func():
			if Rede.changed.is_connected(redo_):
				Rede.changed.disconnect(redo_))
	if Rede.on:
		lobby()
		return
	var v := column(110, 60, 620, 10)
	label(v, "Multijogador", 46, PAPER, bold)
	label(v, "Até 4 PCs na mesma rede. Cada um joga na própria tela\ne ganha XP na própria conta.", 20, Color(PAPER, 0.8))
	label(v, "Seu nome", 22, Color(1, 0.62, 0.3), bold)
	var n := field(v, Cfg.v.nick, "2B, Rex...", 14, 420)
	n.text_changed.connect(func(s: String): Cfg.put("nick", s))
	label(v, "Criar", 22, Color(1, 0.62, 0.3), bold)
	button(v, "Criar sala", func():
		Cfg.duo = false
		Rede.open_room(Cfg.v.nick), 420)
	label(v, "Entrar", 22, Color(1, 0.62, 0.3), bold)
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 10)
	v.add_child(h)
	var c := field(h, typed, "CÓDIGO", 5, 200)
	var go := func(_s := ""):
		Cfg.duo = false
		Rede.find_room(c.text, Cfg.v.nick)
	c.text_changed.connect(func(s: String):
		var at := c.caret_column
		typed = s.to_upper()
		c.text = typed
		c.caret_column = at)
	c.text_submitted.connect(go)
	button(h, "Entrar", go, 210)
	label(v, Rede.note, 21, Color(1, 0.75, 0.5))
	button(v, "Voltar", func():
		Rede.close()
		back(), 420)


var guest := {}        # convite que chegou pela Fogueira no meio da partida


func p_convite() -> void:
	shade(0.8)
	var q := guest
	var v := column(110, 250, 1100, 16)
	label(v, "Convite de %s" % q.get("de", "um amigo") if not q.get("abrir", false) else "Abrir uma sala", 52, PAPER, bold)
	label(v, "Para entrar na sala %s você sai desta partida." % q.get("sala", "") if not q.get("abrir", false) else "Para abrir a sala %s você sai desta partida." % q.get("sala", ""), 25, Color(PAPER, 0.85))
	button(v, "Sair e jogar junto", func():
		guest = {}
		await main.home()
		if main.menu:
			Elo.enter(main, q), 420)
	button(v, "Continuar esta partida", func():
		guest = {}
		main.resume(), 420)


func lobby() -> void:
	var v := column(110, 60, 620, 10)
	label(v, "Sala", 30, Color(PAPER, 0.75), bold)
	label(v, Rede.code, 104, Color(1, 0.62, 0.25), bold)
	label(v, "Passe este código para quem vai jogar com você." if Rede.host else "Esperando quem criou a sala começar.", 21, Color(PAPER, 0.85))
	label(v, "Os baús dão os itens que o dono da sala já liberou nas conquistas.", 18, Color(PAPER, 0.6))
	var ids := Rede.folk.keys()
	ids.sort_custom(func(a, b): return Rede.folk[a].seat < Rede.folk[b].seat)
	for i in Rede.MOST:
		var q: Dictionary = Rede.folk[ids[i]] if i < ids.size() else {}
		var hero_: String = Elenco.NAMES.get(q.get("who", ""), "")
		var s := "vaga livre"
		if q:
			s = "%s%s%s" % [q.nick if q.nick else hero_, "   ·   " + hero_ if q.nick else "", "   (você)" if ids[i] == Rede.me() else ""]
		label(v, "P%d    %s" % [(q.seat if q else i) + 1, s], 25, Cfg.MARK[q.seat] if q else Color(PAPER, 0.35), bold)
	button(v, "Jogar com %s" % Elenco.THE[Elenco.after(Cfg.v.who)], func():
		Cfg.put("who", Elenco.after(Cfg.v.who))
		main.stand()
		Rede.pick(Cfg.v.who), 420)
	if Rede.host:
		choice(v, "Dificuldade", Game.ORDER.map(func(q): return Game.DIFF[q].n), Game.ORDER.find(main.diff), func(i: int):
			main.diff = Game.ORDER[i]
			open("sala", false))
		if Game.DIFF[main.diff].has("free"):
			choice(v, "Primeiro planeta", Conta.mundos(main.diff).map(World.named), maxi(Conta.mundos(main.diff).find(main.planet), 0), func(i: int):
				main.planet = Conta.mundos(main.diff)[i]
				open("sala", false))
		button(v, "Começar", main.play, 420)
	button(v, "Sair da sala", func():
		Rede.close()
		open("sala", false), 420)


func p_join() -> void:
	## Espera o segundo jogador apertar algo no controle dele.
	shade(0.8)
	var v := column(110, 250, 1100, 16)
	label(v, "Segundo jogador", 56, PAPER, bold)
	plea = label(v, "", 27, Fx.GOLD)
	label(v, "O teclado e o mouse ficam com o jogador 1." if first_pad < 0 else "O jogador 1 já usa um controle, então conecte outro.", 21, Color(PAPER, 0.75))
	button(v, "Voltar", back, 300)
	ask()


func ask() -> void:
	if not is_instance_valid(plea) or here != "join":
		return
	var free := Cfg.linked().filter(func(i): return i != first_pad)
	plea.text = "Aperte qualquer botão no controle do jogador 2" if not free.is_empty() else "Conecte um controle e aperte qualquer botão nele"


func _input(e: InputEvent) -> void:
	if grab:
		catch_(e)
		return
	if here == "options" and e is InputEventJoypadButton and (e.is_action_pressed("tab_l") or e.is_action_pressed("tab_r")):
		# Os botoes de cima do controle trocam de aba.
		var ids := TABS.map(func(q): return q[0])
		turn(ids[posmod(ids.find(tab) + (1 if e.is_action("tab_r") else -1), ids.size())])
		get_viewport().set_input_as_handled()
		return
	if here != "join" or not e is InputEventJoypadButton or not e.pressed:
		return
	if e.device == first_pad:
		if not e.is_action("ui_accept") and not e.is_action("ui_cancel"):
			plea.text = "Esse controle já é do jogador 1. Use outro."
		return
	get_viewport().set_input_as_handled()
	Cfg.dev2 = e.device
	Cfg.duo = true
	Cfg.last = first_pad
	slot = 1
	Cfg.pair()
	Input.start_joy_vibration(e.device, 0.4, 0.8, 0.35)
	Sfx.ui("item", -3, 0)
	main.stand()
	back()


const TABS := [["video", "Gráficos"], ["placa", "Placa de vídeo"], ["som", "Som"], ["controle", "Controles"], ["jogo", "Jogo"]]
var tab := "video"


func p_options() -> void:
	shade(0.72)
	var v := column(110, 40, 860, 4)
	label(v, "Opções", 46, PAPER, bold)
	var top := HBoxContainer.new()
	top.add_theme_constant_override("separation", 8)
	v.add_child(top)
	var g := ButtonGroup.new()
	for q in TABS:
		var b := button(top, q[1], turn.bind(q[0]), 200)
		b.toggle_mode = true
		b.button_group = g
		b.button_pressed = q[0] == tab
		if q[0] == tab:
			b.set_meta("first", true)
	var gap := Control.new()
	gap.custom_minimum_size.y = 8
	v.add_child(gap)
	# A lista rola quando nao cabe, e acompanha o cursor do controle.
	var roll := ScrollContainer.new()
	roll.custom_minimum_size = Vector2(1180, page.size.y - 286)
	roll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	roll.follow_focus = true
	v.add_child(roll)
	v = VBoxContainer.new()
	v.add_theme_constant_override("separation", 4)
	v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	roll.add_child(v)
	match tab:
		"video":
			var all := ["Mínima", "Baixa", "Média", "Alta"]
			var now := Cfg.level()
			choice(v, "Qualidade geral", all, now, func(i: int):
				Cfg.pack(i)
				turn("video", "Qualidade geral"), "Personalizada")
			var one := func(s: String, k: String, names: Array) -> void:
				choice(v, s, names, Cfg.v[k], func(i: int):
					Cfg.put(k, i)
					turn("video", s))
			one.call("Sombras", "shade", ["Sem sombras", "Baixas", "Médias", "Altas"])
			one.call("Plantas e detalhes  (próxima fase)", "plants", ["Mínimo", "Poucos", "Médios", "Muitos"])
			one.call("Luz e névoa", "haze", ["Simples", "Média", "Completa"])
			one.call("Nuvens volumétricas", "cloud3", ["Não", "Médias", "Altas"])
			one.call("Chuva", "rain", ["Nunca chove", "Leve", "Completa"])
			toggle(v, "Gotas no visor da 2B", "visor")
			one.call("Reflexos na água e nas poças", "mirror", ["Não", "Médios", "Altos"])
			one.call("Luz indireta  (pesado)", "gi", ["Não", "Leve", "Completa"])
			one.call("Brilho (bloom)", "bloom", ["Não", "Normal", "Forte"])
			toggle(v, "Bafo do Rex no frio", "breath")
			one.call("Suavizar bordas", "aa", ["Não", "Normal", "Forte"])
			toggle(v, "Tela cheia", "full")
			toggle(v, "Mostrar FPS", "meter")
		"placa":
			var pick := func(s: String, k: String, names: Array) -> void:
				choice(v, s, names, Cfg.v[k], func(i: int):
					Cfg.put(k, i)
					turn("placa", s))
			pick.call("Reescala da imagem", "up", ["FSR 1", "FSR 2.2", "FSR 3.1"])
			var ways := [1.0, 0.67, 0.59, 0.5]
			var at := -1
			for i in ways.size():
				if absf(Cfg.v.scale - ways[i]) < 0.006:
					at = i
			choice(v, "Qualidade da reescala", ["Nativa  (FSR Native AA)" if Cfg.v.up else "Nativa", "Qualidade  67%", "Equilibrada  59%", "Desempenho  50%"], at, func(i: int):
				Cfg.put("scale", ways[i])
				turn("placa", "Qualidade da reescala"), "%d%%" % roundi(Cfg.v.scale * 100))
			slider(v, "Resolução do 3D", "scale", 0.4, 1, 0.01)
			toggle(v, "Menos resolução ao girar  (tipo Radeon Boost)", "boost")
			toggle(v, "Economizar com o jogo parado  (tipo Radeon Chill)", "chill")
			toggle(v, "Baixa latência", "lag")
			toggle(v, "G-SYNC / FreeSync", "vrr")
			pick.call("Limite de FPS", "fps", ["Sem limite", "30", "60", "120"])
			toggle(v, "Sincronização vertical", "vsync")
			for s in ["FSR 1, 2.2 e 3.1 funcionam em qualquer placa (NVIDIA, AMD e Intel).", "G-SYNC / FreeSync: precisa de um monitor compatível e da opção ligada no painel da placa.", "NIS e geração de quadros por driver (Smooth Motion, AFMF) e RSR se ligam no painel da NVIDIA ou da AMD."]:
				label(v, s, 18, Color(PAPER, 0.7))
		"som":
			slider(v, "Volume geral", "master", 0, 1, 0.05)
			slider(v, "Música", "music", 0, 1, 0.05)
			slider(v, "Efeitos e ambiente", "sfx", 0, 1, 0.05)
		"controle":
			slider(v, "Sensibilidade do mouse", "sens", 0.2, 3, 0.05)
			slider(v, "Sensibilidade do controle", "sens2", 0.2, 3, 0.05)
			toggle(v, "Inverter eixo vertical", "invert")
			var looks := ["auto", "xbox", "ps"]
			choice(v, "Nomes dos botões", ["Automático", "Xbox", "PlayStation"], looks.find(Cfg.v.look), func(i: int):
				Cfg.put("look", looks[i])
				turn("controle", "Nomes dos botões"))
			button(v, "Testar e configurar controle", open.bind("pad"), 460)
			button(v, "Mudar teclas e botões", open.bind("keys"), 460)
		"jogo":
			slider(v, "Tamanho do HUD", "hud", 0.5, 1.2, 0.05)
			slider(v, "Tamanho do HUD em tela dividida", "hud2", 0.5, 1.2, 0.05)
			slider(v, "Campo de visão", "fov", 60, 100, 1)
			slider(v, "Tremor da câmera", "shake", 0, 1, 0.1)
	button(column(110, page.size.y - 86), "Voltar", back, 300)


func turn(id: String, keep := "") -> void:
	## Troca de aba, ou redesenha mantendo o cursor na mesma linha.
	tab = id
	here = ""
	await open("options", false)
	for b in page.find_children("*", "Button", true, false):
		if keep and b.get_meta("row", "") == keep:
			b.grab_focus()


func choice(v: Node, s: String, names: Array, at: int, f: Callable, other := "") -> void:
	## Escolha que anda para os lados na setinha e avanca no botao de confirmar.
	var h := line(v, s)
	var b := button(h, "‹   %s   ›" % (names[at] if at >= 0 else other), func(): f.call((at + 1) % names.size()), 300)
	b.alignment = HORIZONTAL_ALIGNMENT_CENTER
	b.custom_minimum_size.y = 40
	b.set_meta("row", s)
	b.gui_input.connect(func(e: InputEvent):
		var go := int(e.is_action_pressed("ui_right")) - int(e.is_action_pressed("ui_left"))
		if go:
			b.accept_event()
			f.call(clampi(at + go, 0, names.size() - 1) if at >= 0 else names.size() - 1))


func p_pad() -> void:
	## Testa o controle ao vivo e aprende os botoes dele.
	shade(0.8)
	var v := column(110, 90, 380, 12)
	label(v, "Seu controle", 46, PAPER, bold)
	var x := Pad.new()
	x.menu = self
	x.position = Vector2(580, 130)
	page.add_child(x)
	button(v, "Ensinar botões", x.begin, 380)
	button(v, "Pular este", x.skip, 380)
	button(v, "Voltar ao padrão", func():
		if x.device() >= 0:
			Cfg.forget(x.device())
			x.note = "Botões padrão de volta.", 380)
	button(v, "Copiar relatório", func():
		DisplayServer.clipboard_set(x.report())
		var f := FileAccess.open("res://controle.txt", FileAccess.WRITE)
		if f:
			f.store_string(x.report())
		x.note = "Copiado. É só colar na conversa.", 380)
	button(v, "Voltar", back, 380)


const ACTS := [["forward", "Andar para a frente"], ["back", "Andar para trás"], ["left", "Andar para a esquerda"], ["right", "Andar para a direita"], ["fire", "Atirar  /  Socos"], ["lance", "Arpão  /  Pedrada"], ["dash", "Impulso  /  Salto do Titã"], ["star", "Estrela Cadente  /  Super Nova"], ["jump", "Pular"], ["use", "Usar"], ["bag", "Itens"]]
var grab := []           # [acao, controle?] enquanto espera o botao novo


func p_keys() -> void:
	## Troca cada tecla e cada botao do controle, um por um.
	grab = []
	shade(0.8)
	var v := column(110, 40, 1000, 5)
	label(v, "Teclas e botões", 46, PAPER, bold)
	var g := GridContainer.new()
	g.columns = 3
	g.add_theme_constant_override("h_separation", 14)
	g.add_theme_constant_override("v_separation", 5)
	v.add_child(g)
	var pads := Cfg.linked()
	var pad: int = Cfg.last if Cfg.last >= 0 else (pads[0] if pads else -1)
	for s in ["", "Teclado e mouse", "Controle"]:
		label(g, s, 21, Fx.GOLD, bold)
	for q in ACTS:
		label(g, q[1], 21).custom_minimum_size.x = 390
		for two in [false, true]:
			if two and q[0] in ["forward", "back", "left", "right"]:
				label(g, "Analógico esquerdo", 19, Color(PAPER, 0.55))
				continue
			var now := Cfg.title(Cfg.pad_for(q[0]), pad) if two else Cfg.key_name(q[0])
			var b := button(g, now, func(): pass, 270)
			b.alignment = HORIZONTAL_ALIGNMENT_CENTER
			b.custom_minimum_size.y = 46
			b.set_meta("row", q[0] + str(two))
			b.pressed.connect(func():
				b.text = "Aperte o botão..." if two else "Aperte a tecla..."
				grab = [q[0], two])
	label(v, "Escolha um e aperte o novo. Se ele já for de outra ação, as duas trocam. Esc cancela. Nomes na ordem: 2B, Rex, Criança da Lua.", 18, Color(PAPER, 0.7))
	var end := HBoxContainer.new()
	end.add_theme_constant_override("separation", 12)
	end.position = Vector2(110, page.size.y - 74)
	page.add_child(end)
	button(end, "Voltar", back, 270)
	button(end, "Voltar tudo ao padrão", func():
		Cfg.plain()
		redo(""), 360)


func redo(row: String) -> void:
	grab = []
	here = ""
	await open("keys", false)
	for b in page.find_children("*", "Button", true, false):
		if row and b.get_meta("row", "") == row:
			b.grab_focus()


func catch_(e: InputEvent) -> void:
	## Espera o botao novo da acao escolhida.
	if e is InputEventMouseMotion:
		return
	get_viewport().set_input_as_handled()
	var row: String = grab[0] + str(grab[1])
	if e is InputEventKey and e.pressed and e.physical_keycode == KEY_ESCAPE:
		redo(row)
	elif grab[1]:
		if e is InputEventJoypadButton and e.pressed or e is InputEventJoypadMotion:
			for k in ["a", "b", "x", "y", "l1", "r1", "l2", "r2", "back", "up", "down", "left", "right"]:
				if Cfg.amount(e.device, k) > 0.6:
					Cfg.swap(grab[0], k, true)
					redo(row)
					return
	elif e is InputEventKey and e.pressed and not e.echo and e.physical_keycode:
		Cfg.swap(grab[0], ["k", e.physical_keycode], false)
		redo(row)
	elif e is InputEventMouseButton and e.pressed and e.button_index not in [4, 5, 6, 7]:
		Cfg.swap(grab[0], ["m", e.button_index], false)
		redo(row)


func line(v: Node, s: String) -> HBoxContainer:
	var h := HBoxContainer.new()
	h.custom_minimum_size.y = 40
	var l := label(h, s, 21)
	l.custom_minimum_size.x = 520
	v.add_child(h)
	return h


func slider(v: Node, s: String, k: String, a: float, b: float, st: float) -> void:
	var h := line(v, s)
	var x := HSlider.new()
	x.min_value = a
	x.max_value = b
	x.step = st
	x.value = Cfg.v[k]
	x.custom_minimum_size.x = 260
	x.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	h.add_child(x)
	var show_ := func(q: float) -> String: return str(int(q)) if b > 10 else "%d%%" % roundi(q * 100)
	var l := label(h, "  " + show_.call(x.value), 20)
	x.value_changed.connect(func(q: float):
		Cfg.put(k, q)
		l.text = "  " + show_.call(q))


func toggle(v: Node, s: String, k: String) -> void:
	choice(v, s, ["Não", "Sim"], int(Cfg.v[k]), func(i: int):
		Cfg.put(k, i == 1)
		turn(tab, s))


func p_credits() -> void:
	shade(0.6)
	var v := column(110, 110, 900, 14)
	label(v, "Créditos", 46, PAPER, bold)
	for s in ["Ideia e direção: o autor do jogo. Programação, modelos, mundos e\ninterface: feitos com o Claude, da Anthropic.", "Sons e música dos chefes: gerados com ElevenLabs para Brasa.", "Violino do final: composto para Brasa, tocado com os\ntimbres FluidR3 GM (Frank Wen, licença MIT).", "Corpo humano de base: MakeHuman (CC0). Continentes da Terra: Natural Earth.", "Animações de mira e salto da 2B: Juan Linietsky e\nFernando Miguel Calabró, do Godot TPS Demo (CC BY 3.0), adaptadas.", "Modelos de 2B, Rex e Criança da Lua: criados com Meshy AI pelo autor do jogo.", "Fonte Chakra Petch: Cadson Demak (SIL Open Font License).", "FSR 3.1: AMD FidelityFX (MIT), adaptado para Godot por Miles Fan e colaboradores (MIT).", "Feito com Godot Engine e Blender."]:
		label(v, s, 22, Color(PAPER, 0.88))
	button(v, "Voltar", back, 300)


func p_pause() -> void:
	shade(0.62)
	var v := column(110, 150)
	label(v, "Pausado", 60, PAPER, bold)
	button(v, "Continuar", main.resume)
	if main.game.calm():
		button(v, "Painel de testes  (F1)", open.bind("dev"))
	if main.game.can_hail():
		button(v, "Chamar a nave da Atlas", func():
			main.resume()
			main.game.hail())
	button(v, "Opções", open.bind("options"))
	if not Rede.playing or Rede.host:
		button(v, "Recomeçar", main.play)
	button(v, "Menu principal" if not Rede.playing else ("Fechar a sala" if Rede.host else "Sair da sala"), main.home)
	button(v, "Sair do jogo", get_tree().quit)
	if Rede.playing:
		label(v, "Sala %s\nNa rede o jogo não para enquanto este menu está aberto." % Rede.code, 20, Color(1, 0.75, 0.5))
	if Cfg.duo and Cfg.dev2 not in Cfg.linked():
		label(v, "O controle do jogador 2 desconectou.\nConecte de novo e continue.", 21, Color(1, 0.6, 0.35))
	var sq: Array = main.game.squad.filter(func(p: Player): return not p.remote)
	for i in sq.size():
		bag(sq[i], 540, 150 + i * 370)


func p_dev() -> void:
	## Modo Explorador: liga, desliga e chama o que quiser.
	shade(0.72)
	var g: Game = main.game
	var top := column(60, 24)
	label(top, "Painel de testes", 40, PAPER, bold)
	var sc := ScrollContainer.new()
	sc.position = Vector2(60, 92)
	sc.size = Vector2(page.size.x - 100, page.size.y - 180)
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	sc.follow_focus = true
	page.add_child(sc)
	var all := VBoxContainer.new()
	all.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	all.add_theme_constant_override("separation", 8)
	sc.add_child(all)
	var group := func(s: String) -> HFlowContainer:
		label(all, s, 22, Color(1, 0.62, 0.3), bold)
		var f := HFlowContainer.new()
		f.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		f.add_theme_constant_override("h_separation", 8)
		f.add_theme_constant_override("v_separation", 8)
		all.add_child(f)
		return f
	var small := func(p: Node, s: String, f: Callable) -> Button:
		var b := button(p, s, f, 0)
		b.custom_minimum_size.y = 42
		b.add_theme_font_size_override("font_size", 19)
		return b
	var flip := func(p: Node, s: String, read: Callable, put: Callable) -> void:
		var b := Button.new()
		var name_ := func() -> String: return "%s:  %s" % [s, "ligado" if read.call() else "desligado"]
		b = small.call(p, name_.call(), func(): pass)
		b.pressed.connect(func():
			put.call(not read.call())
			b.text = name_.call())
	var go := func(f: Callable) -> Callable:
		# Fecha o painel e faz.
		return func():
			main.resume()
			f.call()
	var f: Node = group.call("Jogador")
	flip.call(f, "Imortal", func(): return Painel.god, func(x): Painel.god = x)
	flip.call(f, "Habilidades sem espera", func(): return Painel.zero, func(x): Painel.zero = x)
	flip.call(f, "Pulos infinitos", func(): return Painel.jumps, func(x): Painel.jumps = x)
	flip.call(f, "Mostrar FPS", func(): return Cfg.v.meter, func(x): Cfg.put("meter", x))
	small.call(f, "Vida cheia", func():
		for p: Player in g.up():
			p.hp = p.max_hp)
	small.call(f, "Ir à arena" if g.world is Topo else "Ir ao templo", go.call(func():
		if g.world is Topo:
			for p: Player in g.up():
				p.global_position = g.world.temple_at + Vector3(p.seat * 2.0, 2, 14)
				p.velocity = Vector3.ZERO
				p.reset_physics_interpolation()
		elif g.temple:
			for p: Player in g.up():
				p.global_position = g.world.on(g.temple.position.x + 13, g.temple.position.z) + Vector3.UP
				p.velocity = Vector3.ZERO
				p.reset_physics_interpolation()))
	small.call(f, "Mini dragão", go.call(func(): Painel.pet(g, false)))
	small.call(f, "Mini dragão esqueleto", go.call(func(): Painel.pet(g, true)))
	if Rede.client():
		label(all, "Chefes, monstros, clima e hora ficam com quem criou a sala.", 20, Color(1, 0.75, 0.5))
		dev_items(group, small, go, g)
		return
	if not Rede.playing:
		for s: String in Painel.SCENES:
			f = group.call("Cenas: " + s.to_lower())
			for q in Painel.SCENES[s]:
				small.call(f, q[1], go.call(func(): Painel.scene(g, q[0])))
		f = group.call("Velocidade do jogo")
		for q in [["10%", 0.1], ["25%", 0.25], ["50%", 0.5], ["100%", 1.0], ["200%", 2.0]]:
			small.call(f, q[0], go.call(func(): Painel.pace(q[1])))
	if g.world is Estacao:
		label(all, "Chefes, monstros, clima e hora aparecem aqui depois do pouso.", 20, Color(1, 0.75, 0.5))
		dev_items(group, small, go, g)
		return
	f = group.call("Chefes")
	for id: String in Boss.INFO:
		small.call(f, Boss.INFO[id].t if id != "rei" else ("Rei de Sangue" if g.world is Trono else "Mar de Sangue"), go.call(func(): Painel.summon(g, id)))
	f = group.call("Monstros")
	flip.call(f, "Aparecem sozinhos", func(): return Painel.mobs, func(x): Painel.mobs = x)
	small.call(f, "Chamar 5", go.call(func(): Painel.pack(g, 5)))
	small.call(f, "Chamar 15", go.call(func(): Painel.pack(g, 15)))
	if g.world is Reino:
		for id: String in Reino.POVO:
			small.call(f, Foe.KINDS[id].nome, go.call(func(): Painel.soldado(g, id)))
	small.call(f, "Eliminar todos", go.call(func(): Painel.purge(g)))
	if not g.world is Trono and not g.world is Topo:
		f = group.call("Clima")
		small.call(f, "Chover", go.call(func(): Painel.rain(true)))
		small.call(f, "Parar a chuva", go.call(func(): Painel.rain(false)))
		for q in [["estrelas", "Meteoros ao longe"], ["meteoro", "Meteoros caindo"], ["areia", "Tempestade de areia"], ["olhos", "Olhos no céu"], ["", "Céu limpo"]]:
			small.call(f, q[1], go.call(func(): Painel.storm(q[0])))
		f = group.call("Hora do dia")
		for q in [["Manhã", 0.08], ["Meio-dia", 0.28], ["Pôr do sol", 0.55], ["Noite", 0.78]]:
			small.call(f, q[0], go.call(func(): World.hour = q[1]))
		flip.call(f, "Parar o tempo", func(): return Painel.still, func(x): Painel.still = x)
	dev_items(group, small, go, g)


func dev_items(group: Callable, small: Callable, go: Callable, g: Game) -> void:
	var tie := fiche(g.player)
	var f: Node = group.call("Itens")
	small.call(f, "Um de cada", go.call(func():
		for id in Items.ALL:
			g.player.add_item(id)))
	for id: String in Items.ALL:
		tie.call(small.call(f, Items.ALL[id].n, func(): g.player.add_item(id)), id)
	var low := column(60, page.size.y - 74)
	button(low, "Continuar", main.resume)


func bag(p: Player, x: float, y: float) -> void:
	## Itens da partida; o mouse em cima abre a ficha.
	var ids := p.items.keys().filter(func(id): return p.items[id] > 0)
	ids.sort_custom(func(a, b): return Items.ALL[a].t > Items.ALL[b].t)
	var n := 0
	for id in ids:
		n += p.items[id]
	var v := column(x, y, 0, 14)
	label(v, ("Itens" if not Cfg.duo else "Itens de %s (jogador %d)" % [p.label, p.slot + 1]) if n == 0 else ("Itens  (%d)" % n if not Cfg.duo else "%s, jogador %d  (%d)" % [p.label, p.slot + 1, n]), 34 if not Cfg.duo else 26, PAPER, bold)
	if ids.is_empty():
		label(v, "Abra cápsulas para encontrar itens.", 20, Color(PAPER, 0.7))
		return
	var g := GridContainer.new()
	g.columns = clampi(int((page.size.x - x - 60) / 112), 3, 8)
	g.add_theme_constant_override("h_separation", 12)
	g.add_theme_constant_override("v_separation", 12)
	# Muitos itens: a grade rola com a roda do mouse, com o direcional e arrastando a barra.
	var rows := ceili(float(ids.size()) / g.columns)
	var room := maxf(page.size.y - y - (62 if not Cfg.duo else 50) - (46 if not Cfg.duo else page.size.y * 0.5), 112)
	if Cfg.duo:
		room = maxf(minf(room, 236), 112)
	var roll := ScrollContainer.new()
	roll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	roll.follow_focus = true
	roll.custom_minimum_size = Vector2(g.columns * 112 + 6, minf(rows * 112, room))
	roll.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	v.add_child(roll)
	roll.add_child(g)
	if rows * 112 > room:
		label(v, "Role para ver todos", 16, Color(PAPER, 0.55))
	var loop := get_tree()
	var tie := fiche(p)
	for id: String in ids:
		var t := Control.new()
		t.custom_minimum_size = Vector2(100, 100)
		t.mouse_filter = Control.MOUSE_FILTER_PASS     # a roda do mouse passa para a rolagem
		t.focus_mode = Control.FOCUS_ALL
		g.add_child(t)
		var hot := [false]
		t.draw.connect(func(): Shelf.tile(t, Rect2(0, 0, 100, 100), id, p.items[id], hot[0]))
		var tick := func(): t.queue_redraw()
		loop.process_frame.connect(tick)
		t.tree_exited.connect(func(): loop.process_frame.disconnect(tick))
		tie.call(t, id)
		t.mouse_entered.connect(func(): hot[0] = true)
		t.focus_entered.connect(func(): hot[0] = true)
		t.mouse_exited.connect(func(): hot[0] = false)
		t.focus_exited.connect(func(): hot[0] = false)


func fiche(p: Player) -> Callable:
	## Ficha de item que segue o mouse: modelo 3D girando, raridade, descricao e quanto a pessoa ja tem.
	## Devolve a funcao que liga um quadro ou botao a um item.
	var loop := get_tree()
	var card := Control.new()
	card.mouse_filter = Control.MOUSE_FILTER_IGNORE
	card.z_index = 5
	card.size = Vector2(500, 190)
	card.visible = false
	page.add_child(card)
	var on := [null]           # quadro ou botao que a ficha esta mostrando
	var tick := func():
		card.queue_redraw()
		if not card.visible or not is_instance_valid(on[0]):
			return
		# Acompanha o botao mesmo quando a lista rola.
		var t: Control = on[0]
		var o := t.global_position + Vector2(0, t.size.y + 12)
		if o.y + card.size.y > page.size.y - 20:
			o.y = t.global_position.y - card.size.y - 12
		card.position = Vector2(clampf(o.x, 20, page.size.x - card.size.x - 30), maxf(o.y, 10))
	loop.process_frame.connect(tick)
	card.tree_exited.connect(func(): loop.process_frame.disconnect(tick))
	card.draw.connect(func():
		var id: String = card.get_meta("id", "")
		if not id:
			return
		var it: Dictionary = Items.ALL[id]
		var c: Color = Items.TIER[it.t]
		var w := card.size.x
		var n: int = p.items.get(id, 0)
		card.draw_rect(Rect2(Vector2.ZERO, card.size), Color(0.025, 0.035, 0.05, 0.97))
		card.draw_rect(Rect2(0, 0, 5, card.size.y), c)
		Shelf.draw(card, Rect2(14, 22, 146, 146), id)
		card.draw_string(bold, Vector2(174, 42), it.n, HORIZONTAL_ALIGNMENT_LEFT, w - 190, 27, c)
		var tag: String = Items.TIER_NAME[it.t]
		var tw := bold.get_string_size(tag, HORIZONTAL_ALIGNMENT_LEFT, -1, 16).x + 20
		card.draw_rect(Rect2(174, 54, tw, 25), Color(c, 0.22))
		card.draw_string(bold, Vector2(184, 72), tag, HORIZONTAL_ALIGNMENT_LEFT, -1, 16, c)
		card.draw_string(med, Vector2(174 + tw + 14, 72), "Você tem %d" % n if n > 0 else "Você ainda não tem", HORIZONTAL_ALIGNMENT_LEFT, -1, 17, Color(PAPER, 0.75))
		card.draw_multiline_string(med, Vector2(174, 108), card.get_meta("says"), HORIZONTAL_ALIGNMENT_LEFT, w - 190, 18, -1, PAPER)
		if n > 0:
			card.draw_multiline_string(med, Vector2(174, card.get_meta("low")), "Agora: " + Items.total(id, n), HORIZONTAL_ALIGNMENT_LEFT, w - 190, 18, -1, Fx.GOLD))
	return func(t: Control, id: String) -> void:
		var show_ := func():
			Sfx.ui("ui_move", -14)
			card.set_meta("id", id)
			# O cartao cresce com o texto: nenhuma descricao fica cortada.
			var says: String = Items.ALL[id].d + (" por cópia" if Items.ALL[id].d.begins_with("+") else "") + "."
			var h1 := med.get_multiline_string_size(says, HORIZONTAL_ALIGNMENT_LEFT, card.size.x - 190, 18).y
			var h2 := med.get_multiline_string_size("Agora: " + Items.total(id, maxi(p.items.get(id, 0), 1)), HORIZONTAL_ALIGNMENT_LEFT, card.size.x - 190, 18).y
			card.set_meta("says", says)
			card.set_meta("low", 118.0 + h1)
			card.size.y = maxf(190, 118 + h1 + h2)
			on[0] = t
			card.visible = true
		var hide_ := func():
			if card.get_meta("id", "") == id:
				card.visible = false
		t.mouse_entered.connect(show_)
		t.focus_entered.connect(show_)
		t.mouse_exited.connect(hide_)
		t.focus_exited.connect(hide_)


func p_gallery() -> void:
	(main.stage as Gallery).panel(self)


func account(x: float, y: float, total: float, won: float) -> void:
	## Nivel da conta: numero, barra e, no fim da partida, o XP ganho enchendo a barra.
	var v := column(x, y, 340, 6)
	var top := label(v, "", 26, PAPER, bold)
	var bar := Control.new()
	bar.custom_minimum_size = Vector2(340, 14)
	v.add_child(bar)
	var low := label(v, "", 17, Color(PAPER, 0.7))
	var s := {x = total - won}
	var paint := func():
		var r: Array = Conta.rank(s.x)
		top.text = "Conta  ·  nível %d" % r[0]
		low.text = "%d / %d XP" % [r[1], r[2]] + ("      +%d nesta partida" % won if won > 0 else "")
		bar.set_meta("k", r[1] / r[2])
		bar.queue_redraw()
	bar.draw.connect(func():
		bar.draw_rect(Rect2(0, 0, 340, 12), Color(1, 1, 1, 0.14))
		bar.draw_rect(Rect2(0, 0, 340 * float(bar.get_meta("k", 0.0)), 12), Color(1, 0.5, 0.16)))
	paint.call()
	if won > 0:
		var t := bar.create_tween()
		t.tween_interval(0.8)
		t.tween_method(func(q: float):
			s.x = q
			paint.call(), total - won, total, 2.6).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)


func p_win() -> void:
	## Vitoria: a cena continua por tras, subindo devagar.
	var g: Game = main.game
	page.modulate.a = 0
	create_tween().tween_property(page, "modulate:a", 1.0, 3.5)
	var long := g.ending in [2, 4, 5, 6]     # cenas longas: o painel fica de lado e a cena aparece inteira
	if long:
		veil_left()
	else:
		shade(0.42)
	var w := page.size.x
	var l := label(page, {1: "você chegou ao topo", 2: "corte de gastos", 4: "sem resgate", 5: "juramento quebrado", 6: "o novo guardião"}.get(g.ending, "o rei retornou"), 104, Color(0.96, 0.90, 0.88), bold)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.position = Vector2(0, 96)
	l.size.x = w
	var l2 := label(page, {1: "Você alcançou o Final 1  ·  o topo do mundo", 2: "Final 2  ·  a estação", 4: "Final 4  ·  a Terra", 5: "Final 5  ·  a espada", 6: "Final 6  ·  o dragão"}.get(g.ending, "Final 3  ·  o portal"), 22 if g.ending != 1 else 28, Color(1, 0.72, 0.66) if g.ending == 3 else Color(0.72, 0.90, 1.0))
	l2.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l2.position = Vector2(0, 226)
	l2.size.x = w
	var n := 0
	for i in g.player.items:
		n += g.player.items[i]
	var v := column(w / 2 - 260, 292, 520, 8)
	for q in [["XP total", "%d" % Conta.run], ["Monstros derrotados", "%d" % g.kills], ["Tempo", "%02d:%02d" % [int(g.time) / 60, int(g.time) % 60]], ["Fases", "%d" % (g.stage + 1) + ("  ·  loop %d" % g.loops if g.loops else "")], ["Nível", "%d" % g.player.level], ["Itens", "%d" % n], ["Dificuldade", Game.DIFF[g.diff].n]]:
		var h := HBoxContainer.new()
		v.add_child(h)
		var a := label(h, q[0], 25, Color(PAPER, 0.75))
		a.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		label(h, q[1], 25, PAPER, bold)
	account(w / 2 - 170, 590, Conta.xp, Conta.run)
	if Rede.playing:
		button(column(w / 2 - 170, 690), "Menu principal", main.home)
	else:
		if g.calm() and Painel.last in ["f1", "f2", "f3", "f4", "f5", "f6"]:
			button(column(w / 2 - 170, 620), "Ver de novo", func():
				var id := Painel.last
				await main.loop()
				Painel.scene(main.game, id))
		button(column(w / 2 - 360, 690), "Dar um loop", main.loop)
		button(column(w / 2 + 20, 690), "Menu principal", main.home)
		var l4 := label(page, "O loop volta para a estação com todos os seus itens.%sMonstros 50%% mais fáceis e o relógio recua 5 degraus." % ("\n" if long else " "), 19, Color(PAPER, 0.75))
		l4.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		l4.position = Vector2(0, 762)
		l4.size.x = w
	if Conta.first and not g.calm():
		var l3 := label(page, "Penitência reparou em você", 24, Color(0.80, 0.52, 1.0))
		l3.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		l3.position = Vector2(0, 796 if not long else 824)
		l3.size.x = w
	if long:
		for c in page.get_children():
			if c is Control and not c is TextureRect:
				c.position.x -= w * 0.245


func veil_left() -> void:
	## Sombra so do lado do texto.
	var g := Gradient.new()
	g.set_color(0, Color(0.02, 0.03, 0.045, 0.72))
	g.set_color(1, Color(0.02, 0.03, 0.045, 0.0))
	g.add_point(0.45, Color(0.02, 0.03, 0.045, 0.50))
	var t := GradientTexture2D.new()
	t.gradient = g
	t.width = 256
	t.height = 4
	var r := TextureRect.new()
	r.texture = t
	r.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	r.stretch_mode = TextureRect.STRETCH_SCALE
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	r.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	r.anchor_right = 0.62
	page.add_child(r)


func p_dead() -> void:
	shade(0.72)
	var g: Game = main.game
	var v := column(110, 120, 560, 10)
	label(v, "%s apagou" % g.player.label if g.squad.size() < 2 else "Vocês apagaram", 64, Color(1, 0.45, 0.16), bold)
	label(v, "Chegou à fase %d, em %02d:%02d" % [g.stage + 1, int(g.time) / 60, int(g.time) % 60], 24)
	var n := 0
	for i in g.player.items:
		n += g.player.items[i]
	label(v, "%d abates   ·   nível %d   ·   %d itens" % [g.kills, g.player.level, n], 24, Color(PAPER, 0.8))
	if Conta.run > 0:
		account(110, page.size.y - 130, Conta.xp, Conta.run)
	if not Rede.playing or Rede.host:
		button(v, "Tentar de novo", main.play)
	else:
		label(v, "Esperando quem criou a sala recomeçar", 22, Color(1, 0.75, 0.5))
	button(v, "Menu principal", main.home)
	button(v, "Sair do jogo", get_tree().quit)
	for i in 1 if Rede.playing else g.squad.size():
		bag(g.squad[i], 760, 130 + i * 370)


func _unhandled_input(e: InputEvent) -> void:
	if (e.is_action_pressed("ui_cancel") or here == "pause" and e.is_action_pressed("pause")) and here and here not in ["dead", "win"]:
		back()
		get_viewport().set_input_as_handled()

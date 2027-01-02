class_name Bancada
extends Control
## Tela da Estacao de Mutagenicos: aba da estrutura molecular e aba dos equipamentos.
## Funciona com mouse, teclado e controle, e dentro da tela dividida.

const INK := Color(0.03, 0.045, 0.06, 0.90)
const PAPER := Color(0.95, 0.96, 0.94)
const HOT := Color(1.0, 0.50, 0.12)
const CY := Color(0.36, 0.94, 1.0)
const BASE := Vector2(1920, 1080)
var home: Mutagenicos
var p: Player
var who := ""
var tab := 0
var slot_ := "aditiva"
var spots := []                # o que da para clicar: {r, f, id}
var at := ""                   # id em foco
var spin := 0.0
var drag := false
var hold := 0.0
var fade_ := 0.0
var top_ := {}                 # primeira linha visivel da lista de cada tipo
var bring := false             # traz para a janela o que esta em foco
const JANELA := 5
var k := 1.0
var off := Vector2.ZERO
var said := ""
var said_t := 0.0
var bold: Font = load("res://assets/ui/Bold.ttf")
var med: Font = load("res://assets/ui/Medium.ttf")
var slant := FontVariation.new()


func _init(h: Mutagenicos = null, who_: Player = null) -> void:
	home = h
	p = who_
	if p:
		who = Elenco.who(p)
	mouse_filter = MOUSE_FILTER_IGNORE


func _ready() -> void:
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	slant.base_font = bold
	slant.variation_transform = Transform2D(Vector2(1, 0), Vector2(0.20, 1), Vector2.ZERO)
	at = "+vida"
	hold = 0.3
	Sfx.ui("ui_click", -4)


func mouse_() -> bool:
	return not Cfg.duo


func _process(d: float) -> void:
	if not is_instance_valid(home) or not home.is_inside_tree():
		# A estacao foi embora com a tela aberta.
		queue_free()
		return
	fade_ = move_toward(fade_, 1.0, d * 2.5)
	said_t -= d
	k = minf(size.x / BASE.x, size.y / BASE.y)
	off = Vector2(0, (size.y - BASE.y * k) / 2)
	if mouse_() and Input.mouse_mode != Input.MOUSE_MODE_VISIBLE and not (home.game.main.menu.here):
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	drive(d)
	queue_redraw()


func drive(d: float) -> void:
	## Direcional escolhe, usar confirma, pular volta.
	hold = maxf(hold - d, 0)
	if home.game.main.menu.here:
		return
	p.listen(d)
	var c: Dictionary = p.cmd
	if Cfg.on_pad(p.slot):
		spin += Input.get_axis("look_left", "look_right") * d * 3.0 if not Cfg.duo else Cfg.stick(p.slot, "look_left", "look_right", "look_up", "look_down").x * d * 3.0
	if c.jump and hold < 0.1:
		c.jump = false
		home.leave()
		return
	if c.use and hold <= 0:
		c.use = false
		press(at)
		hold = 0.12
	if c.move.length() > 0.55:
		if hold <= 0:
			hold = 0.18
			step(c.move)
	c.move = Vector2.ZERO


func step(v: Vector2) -> void:
	## Vai para o botao mais perto naquela direcao.
	var from: Rect2
	for q in spots:
		if q.id == at:
			from = q.r
	if at.begins_with("e_") and absf(v.y) >= absf(v.x):
		# Lista comprida: anda linha por linha, rolando a janela.
		var ids := Equipa.do_tipo(who, slot_).map(func(q: Array) -> String: return "e_" + str(q[0]))
		var i := ids.find(at) + int(signf(v.y))
		if i >= 0 and i < ids.size():
			at = ids[i]
			bring = true
			Sfx.ui("ui_move", -8)
			return
	if not from:
		at = spots[0].id if spots else ""
		return
	var best := ""
	var cost := INF
	var dir := Vector2(signf(v.x), 0) if absf(v.x) > absf(v.y) else Vector2(0, signf(v.y))
	for q in spots:
		if q.id == at:
			continue
		var to: Vector2 = q.r.get_center() - from.get_center()
		var ahead := to.dot(dir)
		if ahead < 8:
			continue
		var x := ahead + absf(to.dot(Vector2(dir.y, dir.x))) * 2.4
		if x < cost:
			cost = x
			best = q.id
	if best:
		at = best
		bring = true
		Sfx.ui("ui_move", -8)


func _input(e: InputEvent) -> void:
	if home.game.main.menu.here:
		return
	if e.is_action_pressed("ui_cancel") and not (e is InputEventJoypadButton):
		get_viewport().set_input_as_handled()
		home.leave()
		return
	if not mouse_():
		return
	if e is InputEventMouse:
		var m := (get_global_transform_with_canvas().affine_inverse() * (e as InputEventMouse).position - off) / k
		var on := ""
		for q in spots:
			if q.r.has_point(m):
				on = q.id
		if e is InputEventMouseMotion:
			if drag:
				spin += e.relative.x * 0.008
			elif on and on != at:
				at = on
				Sfx.ui("ui_move", -10)
		elif e is InputEventMouseButton and e.pressed and tab == 1 and e.button_index in [MOUSE_BUTTON_WHEEL_UP, MOUSE_BUTTON_WHEEL_DOWN]:
			roll(1 if e.button_index == MOUSE_BUTTON_WHEEL_DOWN else -1)
		elif e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT:
			drag = e.pressed and on == ""
			if e.pressed and on:
				at = on
				press(on)
		get_viewport().set_input_as_handled()


func roll(n: int) -> void:
	var many := Equipa.do_tipo(who, slot_).size()
	var was: int = top_.get(slot_, 0)
	top_[slot_] = clampi(was + n, 0, maxi(many - JANELA, 0))
	if top_[slot_] != was:
		Sfx.ui("ui_move", -12)


func press(id: String) -> void:
	for q in spots:
		if q.id == id:
			(q.f as Callable).call()
			return


func warn(s: String) -> void:
	said = s
	said_t = 2.6
	Sfx.ui("deny", -6)


func point(a: String, n: int) -> void:
	if Equipa.gastar(who, a, n):
		Sfx.ui("ui_click", -2)
		home.changed()
	elif n < 0:
		warn("Nenhum ponto aqui para tirar")
	elif int(Equipa.pontos(who).get(a, 0)) >= Equipa.teto(who, a):
		warn("Esse atributo já está no máximo")
	else:
		warn("Sem pontos livres. Suba o nível da conta para ganhar mais")


func pick(f: Array) -> void:
	if f[1] > Equipa.nivel():
		warn("Libera no nível %d da conta" % f[1])
		return
	Equipa.por(who, f[2], f[0])
	Sfx.ui("ui_click", -2)
	home.changed()


# ------------------------------------------------------------------ Desenho

func say(v: Vector2, s: String, px: int, c := PAPER, w := -1.0, side := HORIZONTAL_ALIGNMENT_LEFT, f: Font = med) -> void:
	c.a *= fade_
	draw_string_outline(f, v, s, side, w, px, 5, Color(0.01, 0.02, 0.03, 0.5 * c.a))
	draw_string(f, v, s, side, w, px, c)


func box(r: Rect2, c: Color, cut := 12.0) -> void:
	c.a *= fade_
	draw_colored_polygon(PackedVector2Array([r.position + Vector2(cut, 0), Vector2(r.end.x, r.position.y), Vector2(r.end.x, r.end.y - cut), r.end - Vector2(cut, 0), Vector2(r.position.x, r.end.y), r.position + Vector2(0, cut)]), c)


func edge(r: Rect2, c: Color, w := 2.0, cut := 12.0) -> void:
	c.a *= fade_
	draw_polyline(PackedVector2Array([r.position + Vector2(cut, 0), Vector2(r.end.x, r.position.y), Vector2(r.end.x, r.end.y - cut), r.end - Vector2(cut, 0), Vector2(r.position.x, r.end.y), r.position + Vector2(0, cut), r.position + Vector2(cut, 0)]), c, w, true)


func spot(id: String, r: Rect2, f: Callable) -> bool:
	spots.append({id = id, r = r, f = f})
	return at == id


func hexa(c: Vector2, r: float, fill: Color, line: Color) -> void:
	var a := PackedVector2Array()
	for i in 6:
		a.append(c + Vector2.from_angle(i * TAU / 6 + PI / 6) * r)
	fill.a *= fade_
	line.a *= fade_
	draw_colored_polygon(a, fill)
	a.append(a[0])
	draw_polyline(a, line, 2.5, true)


func mark(c: Vector2, tipo: String, s: float, col: Color) -> void:
	## Aditiva soma, pratica troca, extra acrescenta algo novo.
	col.a *= fade_
	match tipo:
		"aditiva":
			draw_line(c - Vector2(s, 0), c + Vector2(s, 0), col, s * 0.34)
			draw_line(c - Vector2(0, s), c + Vector2(0, s), col, s * 0.34)
		"pratica":
			for i in [-1.0, 1.0]:
				var o := c + Vector2(0, s * 0.42 * i)
				draw_line(o - Vector2(s, 0), o + Vector2(s, 0), col, s * 0.24)
				draw_colored_polygon(PackedVector2Array([o + Vector2(s * 1.35 * i, 0), o + Vector2(s * 0.7 * i, -s * 0.42), o + Vector2(s * 0.7 * i, s * 0.42)]), col)
		_:
			var a := PackedVector2Array()
			for i in 10:
				a.append(c + Vector2.from_angle(i * TAU / 10 - PI / 2) * (s * 1.25 if i % 2 == 0 else s * 0.55))
			draw_colored_polygon(a, col)


func lines_(s: String, px: int, w: float, f: Font = med) -> PackedStringArray:
	var out := PackedStringArray()
	var row := ""
	for x in s.split(" "):
		var y := (row + " " + x).strip_edges()
		if f.get_string_size(y, HORIZONTAL_ALIGNMENT_LEFT, -1, px).x > w and row:
			out.append(row)
			row = x
		else:
			row = y
	out.append(row)
	return out


func _draw() -> void:
	if not p or not home:
		return
	spots = []
	draw_set_transform(off, 0, Vector2.ONE * k)
	var end := size.x / k
	# Sombra suave na esquerda para o texto ler bem.
	var dark := Color(0.01, 0.02, 0.03, 0.90 * fade_)
	draw_polygon(PackedVector2Array([Vector2(-10, -200), Vector2(1000, -200), Vector2(1000, 1300), Vector2(-10, 1300)]), PackedColorArray([dark, Color(dark, 0), Color(dark, 0), dark]))
	draw_polygon(PackedVector2Array([Vector2(-10, 860), Vector2(end + 10, 860), Vector2(end + 10, 1300), Vector2(-10, 1300)]), PackedColorArray([Color(dark, 0), Color(dark, 0), Color(dark, 0.95), Color(dark, 0.95)]))
	tabs(end)
	var lv := Equipa.nivel()
	say(Vector2(70, 176), Elenco.NAMES[who].to_upper(), 74, PAPER, -1, HORIZONTAL_ALIGNMENT_LEFT, slant)
	say(Vector2(74, 214), "NÍVEL %d DA CONTA" % lv, 24, CY, -1, HORIZONTAL_ALIGNMENT_LEFT, bold)
	if tab == 0:
		molecule(end)
	else:
		gears(end)
	# Rodape: teclas, aviso e botao de sair.
	var pad := Cfg.on_pad(p.slot) or Cfg.duo
	var r := Rect2(end - 330, 992, 260, 58)
	var on := spot("sair", r, home.leave)
	box(r, HOT if on else INK)
	say(r.position + Vector2(0, 39), "SAIR  (%s)" % (Cfg.key("jump", p.slot) if pad else "Esc"), 25, Color(0.05, 0.05, 0.06) if on else PAPER, r.size.x, HORIZONTAL_ALIGNMENT_CENTER, bold)
	say(Vector2(74, 1030), "%s: escolher     %s: sair     Analógico direito: girar" % [Cfg.key("use", p.slot), Cfg.key("jump", p.slot)] if pad else "Clique para escolher     Arraste no personagem para girar", 19, Color(PAPER, 0.6))
	if said_t > 0:
		var c := Color(1, 0.62, 0.34, clampf(said_t * 2, 0, 1))
		say(Vector2(end * 0.42, 960), said, 26, c, end * 0.56, HORIZONTAL_ALIGNMENT_CENTER, bold)


func tabs(end: float) -> void:
	box(Rect2(-20, 0, end + 40, 82), Color(0.02, 0.03, 0.045, 0.86), 0)
	var x := 70.0
	for i in 2:
		var s: String = ["ESTRUTURA MOLECULAR", "EQUIPAMENTOS"][i]
		var w := bold.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, 27).x + 70
		var r := Rect2(x, 0, w, 82)
		var on := spot("aba%d" % i, r, func(): turn(i))
		if tab == i:
			box(r, HOT, 0)
		elif on:
			box(r, Color(1, 1, 1, 0.10), 0)
		say(Vector2(x, 52), s, 27, Color(0.05, 0.05, 0.06) if tab == i else PAPER, w, HORIZONTAL_ALIGNMENT_CENTER, bold)
		if on:
			draw_rect(Rect2(x, 77, w, 5), Color(CY, fade_))
		x += w + 6
	say(Vector2(end - 640, 52), "ESTAÇÃO DE MUTAGÊNICOS", 24, Color(PAPER, 0.55), 570, HORIZONTAL_ALIGNMENT_RIGHT, bold)


func turn(i: int) -> void:
	if tab != i:
		tab = i
		at = "aba%d" % i
		Sfx.ui("ui_click", -4)


func num(x: float, a: String) -> String:
	var c: int = Equipa.ATRIB[a][2]
	return (("%." + str(c) + "f") % x).replace(".", ",") + Equipa.ATRIB[a][1]


func molecule(end: float) -> void:
	var left := Equipa.livres(who)
	box(Rect2(70, 244, 690, 62), INK)
	hexa(Vector2(108, 275), 21, Color(HOT if left else Color(0.2, 0.24, 0.28), 0.95), PAPER)
	say(Vector2(88, 284), str(left), 24, Color(0.05, 0.05, 0.06) if left else PAPER, 40, HORIZONTAL_ALIGNMENT_CENTER, bold)
	say(Vector2(146, 284), "pontos livres" if left != 1 else "ponto livre", 25, PAPER)
	var r := Rect2(580, 252, 168, 46)
	var on := spot("zerar", r, func():
		Equipa.zerar(who)
		Sfx.ui("ui_click", -4)
		home.changed())
	box(r, Color(1, 1, 1, 0.22 if on else 0.08), 8)
	say(r.position + Vector2(0, 31), "Zerar", 22, PAPER, r.size.x, HORIZONTAL_ALIGNMENT_CENTER)
	var pts := Equipa.pontos(who)
	var base := Equipa.base(who)
	var y := 322.0
	for a: String in Equipa.ATRIB:
		var n := int(pts.get(a, 0))
		var top := Equipa.teto(who, a)
		var x := Equipa.soma(who, a)
		var hot := at in ["+" + a, "-" + a]
		var row := Rect2(70, y, 690, 64)
		box(row, Color(0.10, 0.15, 0.18, 0.88) if hot else INK)
		if hot:
			draw_rect(Rect2(70, y + 12, 4, 40), Color(CY, fade_))
		say(Vector2(92, y + 28), Equipa.ATRIB[a][0], 23, PAPER)
		for i in top:
			draw_rect(Rect2(92 + i * 25, y + 40, 21, 9), Color(HOT if i < n else Color(1, 1, 1, 0.16), (1.0 if i < n else 0.16) * fade_))
		var real: float = base[a] + n * x
		if a == "vida":
			real *= p.life_k
		say(Vector2(370, y + 41), num(real, a), 27, CY if n else PAPER, 230, HORIZONTAL_ALIGNMENT_RIGHT, bold)
		for s in [-1, 1]:
			var q := Rect2(626 if s < 0 else 692, y + 8, 56, 48)
			var id := ("+" if s > 0 else "-") + a
			var f := spot(id, q, point.bind(a, s))
			var can := n < top and left > 0 if s > 0 else n > 0
			box(q, HOT if f and can else Color(1, 1, 1, 0.14 if can else 0.05), 8)
			var c := q.get_center()
			var ink := Color(Color(0.05, 0.05, 0.06) if f and can else PAPER, (1.0 if can else 0.3) * fade_)
			draw_line(c - Vector2(11, 0), c + Vector2(11, 0), ink, 4)
			if s > 0:
				draw_line(c - Vector2(0, 11), c + Vector2(0, 11), ink, 4)
		y += 70
	# O que cada ponto faz, em numero direto.
	var a := at.substr(1)
	if a in Equipa.ATRIB:
		var x := Equipa.soma(who, a)
		var s := "Cada ponto: %s%s em %s   ·   %d de %d" % ["+" if x > 0 else "−", num(absf(x), a), (Equipa.ATRIB[a][0] as String).to_lower(), int(pts.get(a, 0)), Equipa.teto(who, a)]
		say(Vector2(74, 984), s, 22, CY)
	else:
		say(Vector2(74, 984), "Você ganha 1 ponto por nível da conta. Pode zerar e trocar quando quiser.", 22, Color(PAPER, 0.75))


func gears(end: float) -> void:
	var lv := Equipa.nivel()
	var worn := Equipa.posto(who)
	# Tres quadrados: um de cada tipo.
	for i in 3:
		var tipo: String = Equipa.TIPOS[i]
		var r := Rect2(70, 250 + i * 206, 190, 190)
		var on := spot("q_" + tipo, r, func():
			slot_ = tipo
			Sfx.ui("ui_click", -4))
		var here := slot_ == tipo
		box(r, Color(0.10, 0.15, 0.18, 0.92) if here or on else INK, 16)
		edge(r, HOT if here else CY if on else Color(1, 1, 1, 0.22), 3 if here or on else 2, 16)
		var f := Equipa.ficha(who, worn.get(tipo, ""))
		mark(r.position + Vector2(95, 74), tipo, 26, HOT if f else Color(PAPER, 0.32))
		var rows := lines_(f[3] if f else "Vazio", 19, 168, bold)
		for j in rows.size():
			say(r.position + Vector2(10, 136 + j * 22), rows[j], 19, PAPER if f else Color(PAPER, 0.5), 170, HORIZONTAL_ALIGNMENT_CENTER, bold if f else med)
	# Mudancas que existem para o quadrado escolhido.
	say(Vector2(290, 274), (Equipa.TIPO_NOME[slot_] as String).to_upper(), 27, PAPER, -1, HORIZONTAL_ALIGNMENT_LEFT, bold)
	say(Vector2(290, 302), Equipa.TIPO_DIZ[slot_], 20, Color(PAPER, 0.65))
	var y := 322.0
	var seen: Array = []
	var all := Equipa.do_tipo(who, slot_)
	if slot_ not in top_:
		# Abre ja mostrando o que esta vestido, ou o que foi liberado por ultimo.
		var i := 0
		for j in all.size():
			if worn.get(slot_, "") == all[j][0] or not worn.get(slot_, "") and all[j][1] <= lv:
				i = j
		top_[slot_] = clampi(i - 2, 0, maxi(all.size() - JANELA, 0))
	if bring and at.begins_with("e_"):
		for j in all.size():
			if at == "e_" + str(all[j][0]):
				top_[slot_] = clampi(top_[slot_], maxi(j - JANELA + 1, 0), j)
	bring = false
	var first: int = top_[slot_]
	if all.size() > JANELA:
		# Barra de rolagem.
		var full := JANELA * 78.0 - 6
		draw_rect(Rect2(768, y, 5, full), Color(1, 1, 1, 0.12 * fade_))
		draw_rect(Rect2(768, y + full * first / all.size(), 5, full * JANELA / all.size()), Color(CY, fade_))
		say(Vector2(560, 274), "%d de %d" % [mini(first + JANELA, all.size()), all.size()], 18, Color(PAPER, 0.55), 200, HORIZONTAL_ALIGNMENT_RIGHT)
	for f: Array in all.slice(first, first + JANELA):
		var free: bool = f[1] <= lv
		var use_: bool = worn.get(slot_, "") == f[0]
		var r := Rect2(290, y, 470, 70)
		var on := spot("e_" + f[0], r, pick.bind(f))
		box(r, Color(0.10, 0.15, 0.18, 0.92) if on else INK)
		if use_:
			box(r, Color(HOT, 0.22))
		edge(r, HOT if use_ else CY if on else Color(1, 1, 1, 0.14), 2)
		hexa(r.position + Vector2(44, 37), 25, Color(HOT if use_ else Color(0.16, 0.30, 0.34) if free else Color(0.10, 0.11, 0.13), 0.95), PAPER if free else Color(PAPER, 0.35))
		say(r.position + Vector2(20, 45), str(f[1]), 21, Color(0.05, 0.05, 0.06) if use_ else Color(PAPER, 1.0 if free else 0.5), 48, HORIZONTAL_ALIGNMENT_CENTER, bold)
		say(r.position + Vector2(84, 33), f[3], 23, Color(PAPER, 1.0 if free else 0.45), -1, HORIZONTAL_ALIGNMENT_LEFT, bold)
		say(r.position + Vector2(84, 60), "EQUIPADO" if use_ else "Equipar" if free else "Libera no nível %d" % f[1], 18, HOT if use_ else CY if free else Color(PAPER, 0.4))
		if on:
			seen = f
		y += 78
	if not seen:
		seen = Equipa.ficha(who, worn.get(slot_, ""))
	if seen:
		var rows := lines_(seen[4], 20, 450)
		var h := 16.0 + rows.size() * 25
		box(Rect2(290, y + 4, 470, h), Color(0.02, 0.035, 0.05, 0.88))
		for j in rows.size():
			say(Vector2(304, y + 30 + j * 25), rows[j], 20, PAPER)
	track(end, lv)


func track(end: float, lv: int) -> void:
	## Trilha de niveis: cada hexagono e um equipamento.
	var x0 := 330.0
	var x1 := end - 420
	var y := 918.0
	var all: Array = Equipa.LISTA[who]
	box(Rect2(x0 - 45, y - 42, x1 - x0 + 90, 84), Color(0.02, 0.03, 0.045, 0.74))
	var u := func(n: float) -> float: return lerpf(x0, x1, clampf((n - 5) / 95.0, 0, 1))
	draw_line(Vector2(x0, y), Vector2(x1, y), Color(1, 1, 1, 0.18 * fade_), 6)
	if lv >= 5:
		draw_line(Vector2(x0, y), Vector2(u.call(lv), y), Color(HOT, fade_), 6)
	var worn := Equipa.posto(who).values()
	for f: Array in all:
		var c := Vector2(u.call(f[1]), y)
		var free: bool = f[1] <= lv
		var on: bool = at == "e_" + str(f[0])
		hexa(c, 29 if on else 25, HOT if f[0] in worn else Color(0.12, 0.26, 0.30) if free else Color(0.08, 0.09, 0.11), CY if on else PAPER if free else Color(PAPER, 0.3))
		say(c + Vector2(-25, 7), str(f[1]), 19, Color(0.05, 0.05, 0.06) if f[0] in worn else Color(PAPER, 1.0 if free else 0.45), 50, HORIZONTAL_ALIGNMENT_CENTER, bold)
		spots.append({id = "t_" + f[0], r = Rect2(c - Vector2(26, 26), Vector2(52, 52)), f = func():
			slot_ = f[2]
			at = "e_" + f[0]
			bring = true
			Sfx.ui("ui_click", -4)})

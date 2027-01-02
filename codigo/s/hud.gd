class_name Hud
extends Control
## Interface da partida, toda desenhada por codigo.

var player: Player
var visor := Visor.new()
var game: Game
var slot := 0
var bold: Font = load("res://assets/ui/Bold.ttf")
var med: Font = load("res://assets/ui/Medium.ttf")
var pop := {lance = 0.0, star = 0.0, dash = 0.0}
var was := {lance = true, star = true, dash = true}
var big := ""
var small := ""
var big_t := 0.0
var note := ""
var note_t := 0.0
var got: Array = []
var gold := 0.0
var boss_hp := 1.0
var tip := 14.0

const INK := Color(0.035, 0.045, 0.06, 0.78)
const PAPER := Color(0.95, 0.95, 0.91)
const DIM := Color(0.95, 0.95, 0.91, 0.6)


var blink := 0.0            # clarao ao ser devolvido pelo gigante


func _ready() -> void:
	mouse_filter = MOUSE_FILTER_IGNORE
	clip_contents = Cfg.duo
	visor.who = player
	add_child(visor)
	fit()
	Cfg.changed.connect(fit)
	get_viewport().size_changed.connect(fit)


func fit() -> void:
	## Tamanho escolhido nas opcoes: encolhe para os cantos, sem sair do lugar.
	var all := get_viewport_rect().size
	if Cfg.duo:
		all.y *= 0.5
	var k: float = Cfg.v.hud2 if Cfg.duo else Cfg.v.hud
	scale = Vector2.ONE * k
	position = Vector2(0, all.y * slot)
	size = all / k
	queue_redraw()


func on_view(p: Vector3) -> Vector2:
	return player.cam.unproject_position(p) * size / player.get_viewport().get_visible_rect().size


func title(a: String, b: String) -> void:
	big = a
	small = b
	big_t = 4.0


func say(s: String) -> void:
	note = s
	note_t = 2.2


func show_item(id: String) -> void:
	got.append({id = id, t = 5.0})
	if got.size() > 4:
		got.pop_front()


func _process(d: float) -> void:
	big_t -= d
	blink = maxf(blink - d * 1.2, 0)
	note_t -= d
	tip -= d
	gold = lerpf(gold, player.gold, 1 - exp(-10 * d))
	for g in got:
		g.t -= d
	got = got.filter(func(g): return g.t > 0)
	for id in was:
		var ok: bool = player.charges > 0 if id == "dash" else (player.lance_ready() if id == "lance" else player.cool[id] <= 0)
		if ok and not was[id]:
			pop[id] = 1.0
		was[id] = ok
		pop[id] = maxf(pop[id] - d * 3, 0)
	queue_redraw()


func text(p: Vector2, s: String, px: int, c := PAPER, align := HORIZONTAL_ALIGNMENT_LEFT, w := -1.0, f: Font = med) -> void:
	draw_string_outline(f, p, s, align, w, px, 6, Color(0.02, 0.02, 0.04, 0.55 * c.a))
	draw_string(f, p, s, align, w, px, c)


func slab(r: Rect2, c: Color, cut := 9.0) -> void:
	# Painel com cantos chanfrados.
	draw_colored_polygon(PackedVector2Array([r.position + Vector2(cut, 0), Vector2(r.end.x, r.position.y), Vector2(r.end.x, r.end.y - cut), r.end - Vector2(cut, 0), Vector2(r.position.x, r.end.y), r.position + Vector2(0, cut)]), c)


func bar(r: Rect2, v: float, c: Color) -> void:
	if v > 0.004:
		draw_rect(Rect2(r.position, Vector2(r.size.x * clampf(v, 0, 1), r.size.y)), c)


func _draw() -> void:
	if game.phase == "intro":
		return
	var c := size / 2
	if game.phase == "lobby":
		words(c)
		return
	if player.hurt > 0 or player.hp < player.max_hp * 0.25:
		var a := maxf(player.hurt * 0.4, 0.16 if player.hp < player.max_hp * 0.25 else 0.0)
		for i in 16:
			draw_rect(Rect2(Vector2.ONE * i * 8, size - Vector2.ONE * i * 16), Color(0.85, 0.08, 0.05, a * (1 - i / 16.0)), false, 8)
	if player.alive:
		danger()
		guide()
		cross(c)
	foes()
	health()
	skills()
	mech()
	status()
	bosses()
	bag()
	for p: Player in (game.squad if game.squad.size() > 1 else []) + Player.allies:
		if p != player and p != player.watched:
			mate(p)
	if player.watched:
		watching(c)
	words(c)
	for i in got.size():
		loot(i)
	if tip > 0:
		text(Vector2(0, size.y - 34), tip_pad() if Cfg.on_pad(slot) else "%s %s %s %s mover    %s pular (2x)    %s usar    %s itens    Esc pausa" % ["forward", "left", "back", "right", "jump", "use", "bag"].map(Cfg.key_name), 18, Color(PAPER, clampf(tip, 0, 1) * 0.8), HORIZONTAL_ALIGNMENT_CENTER, size.x)


func guide() -> void:
	## Mapa Rabiscado: seta para a construcao gigante mais perto.
	if not player.loot or player.loot.bound.is_empty():
		return
	var v: Vector3 = player.loot.bound.p - player.global_position
	var a := wrapf(atan2(-v.x, -v.z) - player.yaw, -PI, PI)
	var o := Vector2(size.x / 2 - sin(a) * 260, 118)
	var f := Vector2(-sin(a), -cos(a))
	var s := Vector2(-f.y, f.x)
	draw_colored_polygon(PackedVector2Array([o + f * 13, o - f * 9 + s * 9, o - f * 4, o - f * 9 - s * 9]), Color(Fx.GOLD, 0.9))
	text(o + Vector2(-60, 30), "%d m" % roundi(player.loot.bound.x), 15, Color(PAPER, 0.85), HORIZONTAL_ALIGNMENT_CENTER, 120)


func watching(c: Vector2) -> void:
	## Caido: quem a camera esta acompanhando e como trocar.
	var p := player.watched
	if not is_instance_valid(p):
		return
	var n := player.mates_up().size()
	slab(Rect2(c.x - 210, size.y - 128, 420, 62), INK)
	text(Vector2(c.x - 210, size.y - 102), "Assistindo %s" % p.label, 24, Cfg.MARK[p.seat] if not p.ally else Color(1.0, 0.60, 0.28), HORIZONTAL_ALIGNMENT_CENTER, 420, bold)
	text(Vector2(c.x - 210, size.y - 78), ("%s troca de jogador" % Cfg.key("jump", slot)) if n > 1 else "Um parceiro pode reanimar você", 16, Color(PAPER, 0.8), HORIZONTAL_ALIGNMENT_CENTER, 420)
	if player.rescue > 0:
		draw_arc(c, 34, -PI / 2, -PI / 2 + TAU, 40, Color(0, 0, 0, 0.5), 9, true)
		draw_arc(c, 34, -PI / 2, -PI / 2 + TAU * player.rescue, 40, Fx.GOLD, 7, true)
		text(Vector2(c.x - 150, c.y + 66), "Reanimando você", 18, Fx.GOLD, HORIZONTAL_ALIGNMENT_CENTER, 300, bold)


func words(c: Vector2) -> void:
	## Convite para usar, recado e titulo grande.
	if player.near and player.alive:
		var s := Cfg.key("use", slot) + "    " + player.near.prompt(player)
		var w := bold.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, 22).x + 40
		slab(Rect2(c.x - w / 2, size.y * 0.66, w, 44), INK)
		text(Vector2(c.x - w / 2, size.y * 0.66 + 30), s, 22, Fx.GOLD, HORIZONTAL_ALIGNMENT_CENTER, w, bold)
	if note_t > 0:
		text(Vector2(0, size.y * 0.61), note, 22, Color(1, 0.75, 0.5, clampf(note_t * 2, 0, 1)), HORIZONTAL_ALIGNMENT_CENTER, size.x)
	if big_t > 0:
		var a := clampf(big_t, 0, 1) * clampf((4 - big_t) * 3, 0, 1)
		text(Vector2(0, size.y * 0.27), big, 60, Color(PAPER, a), HORIZONTAL_ALIGNMENT_CENTER, size.x, bold)
		text(Vector2(0, size.y * 0.27 + 38), small, 23, Color(Fx.GOLD, a), HORIZONTAL_ALIGNMENT_CENTER, size.x)

func loot(i: int) -> void:
	var g: Dictionary = got[i]
	var it: Dictionary = Items.ALL[g.id]
	var a := clampf(g.t, 0, 1)
	var o := Vector2(36, size.y * 0.42 + i * 84 - (1 - a) * 20)
	if Cfg.duo:
		if i < got.size() - 2:
			return
		o = Vector2(size.x - 430 + (1 - a) * 20, 164 + (got.size() - 1 - i) * 78)
	# A caixa cresce com a descricao.
	var long := maxf(400, med.get_string_size(it.d, HORIZONTAL_ALIGNMENT_LEFT, -1, 16).x + 96)
	if Cfg.duo:
		o.x = minf(o.x, size.x - long - 30 + (1 - a) * 20)
	slab(Rect2(o, Vector2(long, 72)), Color(INK, 0.8 * a))
	if a > 0.4:
		Shelf.draw(self, Rect2(o + Vector2(4, 2), Vector2(68, 68)), g.id, a)
	text(o + Vector2(78, 30), it.n, 22, Color(Items.TIER[it.t], a), HORIZONTAL_ALIGNMENT_LEFT, -1, bold)
	text(o + Vector2(78, 54), it.d, 16, Color(PAPER, a * 0.85))


func tip_pad() -> String:
	var i := Cfg.dev2 if slot == 1 else Cfg.last
	return "Analógico esquerdo mover    %s pular (2x)    %s usar    %s itens    %s pausa" % [Cfg.key("jump", slot), Cfg.key("use", slot), Cfg.key("bag", slot), Cfg.title("start", i)]


func danger() -> void:
	## Aviso de clima extremo e escuridao da queda.
	if player.falling > 0 or blink > 0:
		draw_rect(Rect2(Vector2.ZERO, size), Color(0.02, 0.015, 0.01, clampf(maxf((player.falling - 2.6) / 1.2, blink), 0, 1)))
	if player.outside > 0.25 and player.peril <= 0:
		# Pesadelo: o portal abrindo queima tudo fora da redoma.
		var cc := Color(0.78, 0.35, 1)
		var hot := player.outside > 3.0
		var pulse := 0.5 + 0.5 * sin(player.outside * (11.0 if hot else 5.0))
		for i in 20:
			draw_rect(Rect2(Vector2.ONE * i * 7, size - Vector2.ONE * i * 14), Color(cc, (clampf(player.outside / 3, 0, 1) * 0.24 + (0.14 * pulse if hot else 0.0)) * (1 - i / 20.0)), false, 7)
		var yy := size.y * (0.2 if Cfg.duo else 0.17)
		slab(Rect2(size.x / 2 - 250, yy - 44, 500, 96), Color(INK, 0.86))
		draw_rect(Rect2(size.x / 2 - 250, yy - 44, 500, 4), Color(cc, 0.6 + 0.4 * pulse))
		text(Vector2(0, yy - 6), "FORA DA REDOMA", 32, cc, HORIZONTAL_ALIGNMENT_CENTER, size.x, bold)
		text(Vector2(0, yy + 26), "Volte agora: você está perdendo vida" if hot else "Volte para dentro em %d s" % ceili(3 - player.outside), 21, PAPER, HORIZONTAL_ALIGNMENT_CENTER, size.x)
		bar(Rect2(size.x / 2 - 250, yy + 48, 500, 4), player.hp / player.max_hp if hot else 1 - player.outside / 3, cc)
	var force: float = player.core_ if player is Rex else 0.0
	if player.peril <= 0 and force <= 0:
		return
	var kind: String = World.me.biome.peril
	var c: Color = {veneno = Color(0.6, 0.95, 0.3), frio = Color(0.6, 0.88, 1), calor = Color(1, 0.45, 0.15)}[kind]
	var name_: String = {veneno = "AR VENENOSO", frio = "FRIO EXTREMO", calor = "CALOR EXTREMO"}[kind]
	if player is Paz and kind == "veneno":
		name_ = "INSETOS NO SISTEMA"
	var late := player.peril > 10
	var beat := 0.5 + 0.5 * sin(player.peril * (11.0 if late else 5.0))
	var a := clampf(player.peril / 10, 0, 1) * 0.24 + (0.14 * beat if late else 0.0)
	for i in 20:
		draw_rect(Rect2(Vector2.ONE * i * 7, size - Vector2.ONE * i * 14), Color(c, a * (1 - i / 20.0)), false, 7)
	var y := size.y * (0.2 if Cfg.duo else 0.17)
	if player.peril > 0:
		slab(Rect2(size.x / 2 - 250, y - 44, 500, 96), Color(INK, 0.86))
		draw_rect(Rect2(size.x / 2 - 250, y - 44, 500, 4), Color(c, 0.6 + 0.4 * beat))
		text(Vector2(0, y - 6), name_, 32, c, HORIZONTAL_ALIGNMENT_CENTER, size.x, bold)
		var s := "Volte para o mapa em %d s" % ceili(10 - player.peril) if not late else ("Volte agora: você está perdendo vida" if force <= 0 else "Super Nova fora de controle: %d%%" % int(force * 100))
		text(Vector2(0, y + 26), s, 21, PAPER, HORIZONTAL_ALIGNMENT_CENTER, size.x)
		bar(Rect2(size.x / 2 - 250, y + 48, 500, 4), 1 - player.peril / 10 if not late else (force if force > 0 else player.hp / player.max_hp), c)
	# Seta para o centro do mapa.
	if player.peril > 0:
		var to := -Vector3(player.global_position.x, 0, player.global_position.z).rotated(Vector3.UP, -player.yaw)
		var v := Vector2(to.x, to.z).normalized()
		var o := Vector2(size.x / 2, size.y * 0.66) + v * 70
		var n := v.orthogonal()
		draw_colored_polygon(PackedVector2Array([o + v * 26, o + n * 15, o + v * 6, o - n * 15]), Color(c, 0.65 + 0.35 * beat))


static func badge(ci: CanvasItem, at: Vector2, i: int, f: Font, k := 1.0) -> void:
	## Selo do jogador: losango azul para o 1, circulo rosa para o 2. Forma e cor, para nunca confundir.
	var c: Color = Cfg.MARK[i]
	if i == 0:
		ci.draw_colored_polygon(PackedVector2Array([at + Vector2(0, -23) * k, at + Vector2(23, 0) * k, at + Vector2(0, 23) * k, at + Vector2(-23, 0) * k]), Color(0.02, 0.03, 0.05))
		ci.draw_colored_polygon(PackedVector2Array([at + Vector2(0, -20) * k, at + Vector2(20, 0) * k, at + Vector2(0, 20) * k, at + Vector2(-20, 0) * k]), c)
	else:
		ci.draw_circle(at, 20 * k, Color(0.02, 0.03, 0.05))
		ci.draw_circle(at, 17.5 * k, c)
	ci.draw_string(f, at + Vector2(-15, 6.5) * k, "P%d" % (i + 1), HORIZONTAL_ALIGNMENT_CENTER, 30 * k, int(18 * k), Color(0.02, 0.03, 0.05))


func mate(p: Player) -> void:
	## Onde esta o parceiro, e quanto falta para ele levantar.
	var at := p.global_position + Vector3.UP * (2.6 if p.alive else 1.2)
	var far := p.global_position.distance_to(player.global_position)
	var c: Color = Color(1.0, 0.60, 0.28) if p.ally and p.alive else Cfg.MARK[p.seat] if p.alive else Color(1, 0.3, 0.2)
	var tag := p.tag + "  " + "%s  %d m" % [p.label if p.alive else p.label + " caiu", int(far)]
	if player.cam.is_position_behind(at):
		var v := player.cam.global_transform.affine_inverse() * at
		text(Vector2(40 if v.x < 0 else size.x - 240, size.y / 2), ("<  " + tag) if v.x < 0 else (tag + "  >"), 18, c, HORIZONTAL_ALIGNMENT_LEFT if v.x < 0 else HORIZONTAL_ALIGNMENT_RIGHT, 200, bold)
		return
	var s := on_view(at).clamp(Vector2(90, 40), size - Vector2(90, 40))
	if s.y < 175 and s.x > size.x - 400:
		s.y = 175.0
	text(s - Vector2(100, 0), tag.substr(4), 17, c, HORIZONTAL_ALIGNMENT_CENTER, 200, bold)
	if not p.ally:
		badge(self, s + Vector2(0, -34), p.seat, bold, 0.8)
	if p.alive:
		draw_rect(Rect2(s + Vector2(-34, 7), Vector2(68, 5)), INK)
		bar(Rect2(s + Vector2(-34, 7), Vector2(68, 5)), p.hp / p.max_hp, c)
		bar(Rect2(s + Vector2(-34, 3), Vector2(68, 3)), p.shield / p.max_shield(), Color(0.25, 0.62, 1.0))
	else:
		draw_arc(s + Vector2(0, 30), 17, -PI / 2, -PI / 2 + TAU, 32, Color(0, 0, 0, 0.5), 7, true)
		draw_arc(s + Vector2(0, 30), 17, -PI / 2, -PI / 2 + TAU * p.rescue, 32, Fx.GOLD, 5, true)


func cross(c: Vector2) -> void:
	var g := 6.0 + player.hero.pose.recoil * 5 + player.velocity.length() * 0.22
	for d in [Vector2.UP, Vector2.DOWN, Vector2.LEFT, Vector2.RIGHT]:
		draw_line(c + d * g, c + d * (g + 8), Color(0, 0, 0, 0.5), 5)
		draw_line(c + d * g, c + d * (g + 8), PAPER, 2.2)
	draw_circle(c, 1.8, PAPER)
	for i in 4:
		var on: bool = i < player.shots % 5 or player.primed > 0
		if player is Crianca:
			on = i < (player as Crianca).combo or (player as Crianca).combo == 0 and (player as Crianca).act in ["queda", "lua"]
		if player is Rex:
			on = i < (player as Rex).combo
		draw_rect(Rect2(c + Vector2(-23 + i * 12, 32), Vector2(9, 3.5)), Fx.EMBER if on else Color(1, 1, 1, 0.25))
	if player is Crianca and (player as Crianca).ray_t >= 0:
		# Quanto do raio ainda resta.
		var left: float = 1 - clampf(((player as Crianca).ray_t - Crianca.RAY_UP) / Crianca.RAY_LAST, 0, 1)
		draw_arc(c, 27, -PI / 2, -PI / 2 + TAU, 40, Color(0, 0, 0, 0.4), 6, true)
		draw_arc(c, 27, -PI / 2, -PI / 2 + TAU * left, 40, Color(0.95, 0.10, 0.08), 5, true)
	if player is Rex and (player as Rex).load_t >= 0:
		# Carga do salto em volta da mira.
		var k: float = (player as Rex).load_t / Rex.LOAD
		draw_arc(c, 27, -PI / 2, -PI / 2 + TAU, 40, Color(0, 0, 0, 0.4), 6, true)
		draw_arc(c, 27, -PI / 2, -PI / 2 + TAU * k, 40, Fx.EMBER.lerp(Fx.GOLD, k), 5, true)
	if Feats.streak > 1 and Feats.streak_t > 0:
		text(c + Vector2(-100, 66), "Cabeça x%d" % Feats.streak, 19, Color(Fx.GOLD, clampf(Feats.streak_t * 2, 0, 1)), HORIZONTAL_ALIGNMENT_CENTER, 200, bold)
	if player.hitmark > 0:
		var col := Color(1, 0.4, 0.15, player.hitmark) if player.critmark > 0 else Color(1, 1, 1, player.hitmark)
		for d in [Vector2(1, 1), Vector2(-1, 1), Vector2(1, -1), Vector2(-1, -1)]:
			draw_line(c + d * 8, c + d * (15 + player.critmark * 5), col, 2.6)


func foes() -> void:
	for f: Foe in get_tree().get_nodes_in_group("foe"):
		if f is Jurado and (f as Jurado).dormindo or f.boss and not f.stray or f.seen <= 0 or f is Mutante and (f as Mutante).unseen_by(player):
			continue
		f.seen -= get_process_delta_time()
		var p := f.mid() + Vector3.UP * 1.1 * f.size
		if player.cam.is_position_behind(p):
			continue
		var s := on_view(p)
		var w := 62.0 if not f.elite else 88.0
		if f.stray:
			w = 180.0
			text(s + Vector2(-150, -9), f.title, 17, PAPER, HORIZONTAL_ALIGNMENT_CENTER, 300, bold)
		draw_rect(Rect2(s - Vector2(w / 2 + 2, 2), Vector2(w + 4, 9)), Color(INK, 0.7 * minf(f.seen, 1)))
		bar(Rect2(s - Vector2(w / 2, 0), Vector2(w, 5)), f.hp / f.full, Color(1, 0.55, 0.15) if f.elite else Color(0.93, 0.25, 0.17))


func health() -> void:
	var o := Vector2(36, size.y - 92)
	var w := 350.0
	slab(Rect2(o - Vector2(10, 52), Vector2(w + 20, 108)), INK)
	text(o + Vector2(0, -27), "NÍVEL %d" % player.level, 18, PAPER, HORIZONTAL_ALIGNMENT_LEFT, -1, bold)
	guard(o + Vector2(0, -17), w * 0.72)
	draw_rect(Rect2(o, Vector2(w, 26)), Color(1, 1, 1, 0.09))
	bar(Rect2(o, Vector2(w, 26)), player.shown / player.max_hp, Color(1, 0.9, 0.7, 0.7))
	bar(Rect2(o, Vector2(w, 26)), player.hp / player.max_hp, Color(0.86, 0.2, 0.13) if player.hp < player.max_hp * 0.3 else Color(0.9, 0.42, 0.12))
	text(o + Vector2(0, 20), "%d / %d" % [ceili(player.hp), int(player.max_hp)], 17, PAPER, HORIZONTAL_ALIGNMENT_CENTER, w, bold)
	if World.me is Dominio and is_instance_valid(Dominio.now_):
		var k: float = Dominio.now_.left() / Dominio.now_.LAST
		text(o + Vector2(0, -72), "DOMÍNIO DE SANGUE  %d s" % ceili(Dominio.now_.left()), 18, Color(1, 0.35, 0.3), HORIZONTAL_ALIGNMENT_LEFT, -1, bold)
		draw_rect(Rect2(o + Vector2(0, -64), Vector2(w, 5)), Color(0, 0, 0, 0.5))
		bar(Rect2(o + Vector2(0, -64), Vector2(w, 5)), k, Color(0.85, 0.06, 0.06))
	var up_ := 74.0 if World.me is Dominio or player is Rex and (player as Rex).wet else 52.0
	for q: Array in player.gear.mais.gauge() + (player.loot.gauge() if player.loot else []):
		up_ += 24
		draw_rect(Rect2(o + Vector2(-10, -up_ - 1), Vector2(w * 0.72 + 20, 22)), Color(INK, 0.55))
		text(o + Vector2(0, -up_ + 14), q[0], 15, PAPER, HORIZONTAL_ALIGNMENT_LEFT, -1, bold)
		bar(Rect2(o + Vector2(0, -up_ + 17), Vector2(w * 0.72, 3)), clampf(q[1], 0, 1), q[2])
	if player is Rex and (player as Rex).wet:
		text(o + Vector2(0, -68), "A água apaga você", 18, Color(0.6, 0.88, 1), HORIZONTAL_ALIGNMENT_LEFT, -1, bold)
	draw_rect(Rect2(o + Vector2(0, 34), Vector2(w, 5)), Color(1, 1, 1, 0.09))
	bar(Rect2(o + Vector2(0, 34), Vector2(w, 5)), player.xp / player.need(), Fx.LIGHT)


func mech() -> void:
	## Vida e tempo do Defensor K-9.
	var z := player as Paz
	if not z or not z.giant() or not z.k9.ready_:
		return
	var w := 420.0
	var o := Vector2(size.x / 2 - w / 2, size.y - 92)
	text(o + Vector2(0, -12), "DEFENSOR K-9" if z.k9.endless else "DEFENSOR K-9   ·   %d s" % ceili(maxf(z.k9.left, 0)), 23, PAPER if z.k9.left > 8 else Color(1, 0.5, 0.3), HORIZONTAL_ALIGNMENT_CENTER, w, bold)
	slab(Rect2(o - Vector2(5, 5), Vector2(w + 10, 34)), INK, 5)
	bar(Rect2(o, Vector2(w, 14)), z.k9.seen_hp, Color(1, 0.9, 0.7, 0.7))
	bar(Rect2(o, Vector2(w, 14)), z.k9.hp / z.k9.full, Color(1.0, 0.38, 0.16))
	bar(Rect2(o + Vector2(0, 18), Vector2(w, 6)), 1.0 if z.k9.endless else z.k9.left / z.k9.last_(), Fx.GOLD)


func guard(o: Vector2, w: float) -> void:
	## Escudo: barra azul menor, logo acima da vida.
	var full := player.max_shield()
	var k := clampf(player.shield / full, 0, 1)
	var r := Rect2(o, Vector2(w, 11))
	draw_rect(r, Color(1, 1, 1, 0.09))
	bar(r, player.shield_seen / full, Color(0.8, 0.95, 1, 0.7))
	bar(r, k, Color(0.16, 0.56, 1.0))
	if k > 0.004:
		draw_rect(Rect2(o, Vector2(w * k, 3)), Color(0.62, 0.88, 1.0, 0.75))
	for i in range(1, 10):
		draw_rect(Rect2(o + Vector2(w * i / 10 - 1, 0), Vector2(2, 11)), Color(0.02, 0.03, 0.05, 0.55))
	if player.shield <= 0:
		draw_rect(r.grow(1), Color(1, 0.35, 0.25, 0.35 + 0.35 * sin(Time.get_ticks_msec() * 0.008)), false, 1.5)
	text(o + Vector2(w + 10, 11), str(ceili(player.shield)) if player.shield > 0 else "QUEBRADO", 15, Color(0.6, 0.85, 1.0), HORIZONTAL_ALIGNMENT_LEFT, -1, bold)


func skills() -> void:
	var x := size.x - 4 * 98 - 22
	var y := size.y - 142
	var rex := player is Rex
	var moon := player as Crianca
	var i := 0
	for q in [["fire", "blade", 0.0, "", "Espada"],
			["lance", "lance", player.cool.lance / player.waits.lance, "blood", "Raio"],
			["dash", "dash", player.cool.dash / player.waits.dash if player.charges < 1 else 0.0, "rush", "Disparar"],
			["star", "star", player.cool.star / player.waits.star, "realm", "Domínio"]] if moon else peace() if player is Paz else [["fire", "fist" if rex else "spark", 0.0, "", "Punhos" if rex else "Faísca"],
			["lance", "lance", player.cool.lance / player.waits.lance, "stone" if rex else "", "Pedrada" if rex else "Arpão"],
			["dash", "dash", player.cool.dash / player.waits.dash if player.charges < player.max_charges() else 0.0, "leap" if rex else "", "Salto" if rex else "Impulso"],
			["star", "star", player.cool.star / player.waits.star, "nova" if rex else "", "Super Nova" if rex else "Estrela"]]:
		var o := swap(q[0], q[3], q[4])
		skill(Vector2(x + i * 98, y), q[1], Cfg.key(q[0], slot), q[2], o[0], o[1])
		i += 1


func peace() -> Array:
	## Botoes do Protetor da Paz; dentro do Defensor K-9 eles mudam.
	var z := player as Paz
	if z.giant():
		return [["fire", "cannon", 0.0, "", "Canhão K-9"], ["lance", "lance", z.k9.snipe_t / z.k9.wait_(), "sniper", "Sniper"], ["dash", "dash", 0.0 if z.fuel >= 1 else 1 - z.fuel, "jet", "Jato"] if z.k9.turbo else ["dash", "dash", 1.0, "lock", "Trancado"], ["star", "star", 0.0, "mecha", "Sair" if z.k9.endless else "Defensor"]]
	return [["fire", "cannon", 0.0, "", "Canhão"], ["lance", "lance", z.cool.lance / z.waits.lance, "fist", "Soco-foguete"],
		["dash", "dash", 0.0 if z.fuel >= 1 else 1 - z.fuel, "jet", "Voo"], ["star", "star", z.cool.star / z.waits.star, "mecha", "Defensor K-9"]]


const SWAP := {
	perfura = ["fire", "lance", "Perfurante"], rajada = ["fire", "missile", "Rajada"], punho = ["lance", "fist", "Sísmico"], magneto = ["lance", "fist", "Magnético"], tanque = ["dash", "jet", "Tanque Duplo"],
	plasma = ["fire", "plasma", "Plasma"], chamas = ["fire", "flame", "Chamas"], misseis = ["fire", "missile", "Mísseis"],
	botas = ["dash", "jump", "Super salto"], omega = ["dash", "omega", "Ômega"], corrente = ["lance", "", "Cadeia"], gemea = ["star", "", "Gêmea"],
	katana = ["fire", "blade", "Katana"], satelite2 = ["fire", "sniper", "Orbital"], lanca = ["lance", "lance", "Lança"], carga2 = ["fire", "fist", "Soco Carregado"], foice = ["fire", "blade", "Foice"],
	rotativo = ["fire", "missile", "Rotativo"], plasma2 = ["lance", "blade", "Plasma"], tres_raios = ["lance", "", "Raio Trino"], vortice = ["lance", "fist", "Vórtice"],
	tapa = ["lance", "slap", "Tapa Estelar"], meteoro = ["dash", "leap", "Meteoro"], sismo = ["fire", "", "Sísmico"], novas = ["star", "nova", "Nova Gêmea"],
	crescente = ["fire", "", "Crescente"], eterno = ["star", "realm", "Eterno"]}


func swap(key: String, pic: String, name_: String) -> Array:
	## O equipamento da Estacao de Mutagenicos muda o icone e o nome da habilidade.
	if player.gear.has("azul") and key in ["fire", "lance"]:
		return ["flame", "Chama Azul"] if key == "fire" else ["lock", "Trancado"]
	if player.gear.has("cao") and key == "lance":
		return ["paw", "Cão de Fogo"]
	for id in SWAP:
		if SWAP[id][0] == key and player.gear.has(id):
			return [SWAP[id][1] if SWAP[id][1] else pic, SWAP[id][2]]
	return [pic, name_]


func skill(p: Vector2, id: String, key: String, left: float, pic := "", name_ := "") -> void:
	var r := Rect2(p, Vector2(72, 72)).grow(pop.get(id, 0.0) * 7)
	var live := left <= 0 or (id == "dash" and player.charges > 0) or (id == "lance" and player.lance_ready())
	slab(r, INK)
	icon(self, p + Vector2(36, 36), pic if pic else id, PAPER if live else Color(PAPER, 0.3))
	if left > 0:
		draw_rect(Rect2(p, Vector2(72, 72 * clampf(left, 0, 1))), Color(0, 0, 0, 0.45))
		if not live:
			var secs: float = player.cool[id] / player.cool_rate()
			if player is Paz and (player as Paz).giant():
				secs = (player as Paz).k9.snipe_t if id == "lance" else 0.0
			text(p + Vector2(0, 47), str(ceili(secs)) if secs > 0 else "", 30, PAPER, HORIZONTAL_ALIGNMENT_CENTER, 72, bold)
	draw_rect(Rect2(r.position + Vector2(0, r.size.y - 4), Vector2(r.size.x - 9, 4)), Fx.EMBER if live else Color(1, 1, 1, 0.15))
	if player is Paz and (player as Paz).giant():
		live = id in ["fire", "star"] or id == "lance" and left <= 0 or id == "dash" and (player as Paz).k9.turbo
	if player is Paz and id == "dash":
		if not (player as Paz).giant() or (player as Paz).k9.turbo:
			text(p + Vector2(0, 20), "%d%%" % int((player as Paz).fuel * 100), 17, Fx.EMBER, HORIZONTAL_ALIGNMENT_RIGHT, 66, bold)
	elif id == "dash" and not player is Crianca:
		text(p + Vector2(0, 20), str(player.charges), 17, Fx.EMBER, HORIZONTAL_ALIGNMENT_RIGHT, 64, bold)
	if id == "lance" and player.max_spare() > 1:
		text(p + Vector2(0, 20), str(player.spare), 17, Fx.EMBER, HORIZONTAL_ALIGNMENT_RIGHT, 64, bold)
	# Embaixo do icone: o botao numa plaquinha e o nome da habilidade.
	var px := 16
	while px > 11 and bold.get_string_size(key, HORIZONTAL_ALIGNMENT_LEFT, -1, px).x > 80:
		px -= 1
	var w := maxf(bold.get_string_size(key, HORIZONTAL_ALIGNMENT_LEFT, -1, px).x + 14, 28)
	draw_rect(Rect2(p + Vector2(36 - w / 2, 78), Vector2(w, 23)), Color(PAPER, 0.92))
	text(p + Vector2(-13, 95), key, px, Color(0.05, 0.06, 0.08), HORIZONTAL_ALIGNMENT_CENTER, 98, bold)
	text(p + Vector2(-13, 120), name_, 15, Color(PAPER, 0.85), HORIZONTAL_ALIGNMENT_CENTER, 98)


static func icon(ci: CanvasItem, c: Vector2, id: String, col: Color) -> void:
	match id:
		"cannon":
			ci.draw_line(c + Vector2(-22, 12), c + Vector2(4, -3), col, 13, true)
			ci.draw_line(c + Vector2(2, -2), c + Vector2(15, -10), col, 7, true)
			ci.draw_circle(c + Vector2(22, -14), 4, col)
		"sniper":
			ci.draw_line(c + Vector2(-24, 12), c + Vector2(24, -12), col, 4, true)
			ci.draw_line(c + Vector2(-20, 13), c + Vector2(-4, 5), col, 11, true)
			ci.draw_line(c + Vector2(-9, -3), c + Vector2(4, -10), col, 5, true)
		"jet":
			for x: float in [-10.0, 10.0]:
				ci.draw_rect(Rect2(c + Vector2(x - 6, -20), Vector2(12, 20)), col)
				ci.draw_colored_polygon(PackedVector2Array([c + Vector2(x - 6, 4), c + Vector2(x + 6, 4), c + Vector2(x, 23)]), col)
		"mecha":
			ci.draw_colored_polygon(PackedVector2Array([c + Vector2(-11, -8), c + Vector2(-7, -18), c + Vector2(7, -18), c + Vector2(11, -8), c + Vector2(6, 4), c + Vector2(-6, 4)]), col)
			for x: float in [-1.0, 1.0]:
				ci.draw_rect(Rect2(c + Vector2(x * 18 - 5.5, -21), Vector2(11, 17)), col)
				ci.draw_line(c + Vector2(x * 18, -4), c + Vector2(x * 18, 11), col, 5, true)
				ci.draw_line(c + Vector2(x * 5, 5), c + Vector2(x * 9, 21), col, 7, true)
		"spark":
			for i in 3:
				ci.draw_line(c + Vector2(-22 + i * 10, 14 - i * 9), c + Vector2(-8 + i * 10, 5 - i * 9), col, 5 - i, true)
			ci.draw_circle(c + Vector2(18, -15), 5, col)
		"lance":
			ci.draw_line(c + Vector2(-23, 15), c + Vector2(14, -9), col, 6, true)
			ci.draw_colored_polygon(PackedVector2Array([c + Vector2(25, -16), c + Vector2(17, 1), c + Vector2(7, -14)]), col)
		"dash":
			for i in 3:
				ci.draw_polyline(PackedVector2Array([c + Vector2(-20 + i * 13, -14), c + Vector2(-8 + i * 13, 0), c + Vector2(-20 + i * 13, 14)]), Color(col, col.a * (0.4 + i * 0.3)), 5, true)
		"fist":
			for i in 4:
				ci.draw_rect(Rect2(c + Vector2(-19 + i * 9.5, -15), Vector2(8, 15)), col)
			ci.draw_rect(Rect2(c + Vector2(-19, 2), Vector2(36.5, 8)), col)
			ci.draw_rect(Rect2(c + Vector2(-13, 12), Vector2(25, 8)), col)
		"leap":
			ci.draw_arc(c + Vector2(-2, 16), 20, PI * 1.02, TAU * 0.98, 20, col, 5, true)
			ci.draw_colored_polygon(PackedVector2Array([c + Vector2(18, 24), c + Vector2(8, 10), c + Vector2(28, 10)]), col)
			ci.draw_line(c + Vector2(-26, 20), c + Vector2(-16, 20), col, 4)
		"stone":
			ci.draw_colored_polygon(PackedVector2Array([c + Vector2(2, -14), c + Vector2(16, -17), c + Vector2(25, -5), c + Vector2(21, 10), c + Vector2(7, 14), c + Vector2(-3, 3)]), col)
			for i in 3:
				ci.draw_line(c + Vector2(-26 + i * 4, -8 + i * 9), c + Vector2(-8 + i * 2, -8 + i * 9), col, 4, true)
		"blade":
			ci.draw_colored_polygon(PackedVector2Array([c + Vector2(22, -24), c + Vector2(20, -13), c + Vector2(-6, 13), c + Vector2(-13, 6), c + Vector2(13, -20)]), col)
			ci.draw_line(c + Vector2(-17, 3), c + Vector2(-3, 17), col, 4.5, true)
			ci.draw_line(c + Vector2(-11, 11), c + Vector2(-22, 22), col, 5, true)
		"blood":
			ci.draw_circle(c + Vector2(-17, 9), 7.5, col)
			ci.draw_colored_polygon(PackedVector2Array([c + Vector2(-15, 1), c + Vector2(25, -19), c + Vector2(27, -11), c + Vector2(-9, 14)]), col)
		"rush":
			for i in 3:
				var o := c + Vector2(-17 + i * 13, 0)
				ci.draw_polyline(PackedVector2Array([o + Vector2(-5, -15), o + Vector2(8, 0), o + Vector2(-5, 15)]), col, 5, true)
		"realm":
			ci.draw_arc(c + Vector2(0, 13), 23, PI, TAU, 24, col, 4.5, true)
			ci.draw_line(c + Vector2(-26, 14), c + Vector2(26, 14), col, 4.5, true)
			ci.draw_colored_polygon(PackedVector2Array([c + Vector2(0, -7), c + Vector2(5, 3), c + Vector2(0, 8), c + Vector2(-5, 3)]), col)
		"plasma":
			ci.draw_circle(c + Vector2(-14, 8), 8, col)
			ci.draw_polyline(PackedVector2Array([c + Vector2(-8, 4), c + Vector2(2, -12), c + Vector2(8, 2), c + Vector2(20, -14)]), col, 4, true)
			ci.draw_circle(c + Vector2(20, -14), 5, col)
		"flame":
			ci.draw_colored_polygon(PackedVector2Array([c + Vector2(0, -26), c + Vector2(13, -8), c + Vector2(17, 8), c + Vector2(9, 22), c + Vector2(-9, 22), c + Vector2(-17, 8), c + Vector2(-9, -4), c + Vector2(-5, 2)]), col)
			ci.draw_colored_polygon(PackedVector2Array([c + Vector2(1, 2), c + Vector2(7, 13), c + Vector2(3, 20), c + Vector2(-4, 20), c + Vector2(-7, 13)]), INK)
		"missile":
			ci.draw_line(c + Vector2(-12, 12), c + Vector2(10, -10), col, 12, true)
			ci.draw_colored_polygon(PackedVector2Array([c + Vector2(22, -22), c + Vector2(17, -4), c + Vector2(4, -17)]), col)
			for v: Vector2 in [Vector2(-24, 10), Vector2(-22, 22), Vector2(-10, 24)]:
				ci.draw_line(c + Vector2(-13, 13), c + v, col, 4, true)
		"jump":
			for i in 2:
				ci.draw_polyline(PackedVector2Array([c + Vector2(-15, 2 - i * 13), c + Vector2(0, -12 - i * 13), c + Vector2(15, 2 - i * 13)]), col, 5, true)
			for x: float in [-9.0, 9.0]:
				ci.draw_line(c + Vector2(x, 10), c + Vector2(x, 24), col, 5, true)
		"omega":
			ci.draw_arc(c + Vector2(0, -3), 17, PI * 0.72, PI * 2.28, 26, col, 5, true)
			for x: float in [-1.0, 1.0]:
				ci.draw_line(c + Vector2(8 * x, 13), c + Vector2(21 * x, 16), col, 5, true)
		"slap":
			ci.draw_rect(Rect2(c + Vector2(-13, -2), Vector2(24, 20)), col)
			for i in 4:
				ci.draw_line(c + Vector2(-10.5 + i * 6.2, 0), c + Vector2(-12 + i * 7.2, -20 + absf(i - 1.5) * 3), col, 5, true)
			ci.draw_line(c + Vector2(9, 12), c + Vector2(21, 1), col, 6, true)
		"lock":
			ci.draw_rect(Rect2(c + Vector2(-15, -3), Vector2(30, 23)), col)
			ci.draw_arc(c + Vector2(0, -4), 10, PI, TAU, 16, col, 5, true)
		"paw":
			ci.draw_circle(c + Vector2(0, 9), 11, col)
			for v: Vector2 in [Vector2(-17, -2), Vector2(-7, -14), Vector2(7, -14), Vector2(17, -2)]:
				ci.draw_circle(c + v, 5.5, col)
		"nova":
			ci.draw_circle(c, 10, col)
			for i in 8:
				var v := Vector2.from_angle(i * TAU / 8)
				ci.draw_line(c + v * 15, c + v * (24 if i % 2 == 0 else 20), col, 5, true)
		"star":
			var a := PackedVector2Array()
			for i in 8:
				a.append(c + Vector2.from_angle(i * TAU / 8 - PI / 2) * (22 if i % 2 == 0 else 8))
			ci.draw_colored_polygon(a, col)


func status() -> void:
	var w := 270.0
	var o := Vector2(size.x - w - 30, 26)
	slab(Rect2(o, Vector2(w, 128)), INK)
	var s := int(game.time)
	text(o + Vector2(18, 40), "%02d:%02d" % [s / 60, s % 60], 34, PAPER, HORIZONTAL_ALIGNMENT_LEFT, -1, bold)
	text(o + Vector2(0, 38), "Fase %d" % (game.stage + 1), 18, DIM, HORIZONTAL_ALIGNMENT_RIGHT, w - 18)
	var m := game.mood()
	var n := Game.MOOD.size()
	for i in n:
		var r := Rect2(o + Vector2(18 + i * (w - 36) / n, 54), Vector2((w - 36) / n - 3, 7))
		draw_rect(r, Color(1, 1, 1, 0.12))
		bar(r, m - i, Color(0.45, 0.85, 0.6).lerp(Color(1, 0.2, 0.12), i / float(n - 1)))
	text(o + Vector2(18, 82), Game.MOOD[int(m)] if not game.calm() else "Explorador", 17, PAPER)
	if not game.calm():
		text(o + Vector2(0, 82), "%d/%d" % [int(m) + 1, n], 15, DIM, HORIZONTAL_ALIGNMENT_RIGHT, w - 18)
	var goal := ""
	match game.phase:
		"hunt": goal = (World.me as Topo).goal(player) if World.me is Topo else base_goal() if World.me.fort and not game.calm() else "Encontre o templo" if not game.calm() else "Explore à vontade"
		"boss": goal = ("Templo %d%%" if game.temple is not Reator else "Extração %d%%") % int(game.temple.charge * 100)
		"clear": goal = "Atravesse o portal" if game.temple is not Reator else "Use o monitor do reator"
		"court": goal = "O Rei de Sangue" if is_instance_valid(game.lord) and game.lord.fase > 0 else "Espere"
		"crown": goal = "Entre no portal"
	if is_instance_valid(game.temple) and game.temple is Juramento and not game.calm():
		goal = (game.temple as Juramento).meta()
	text(o + Vector2(18, 112), goal, 19, Fx.GOLD, HORIZONTAL_ALIGNMENT_LEFT, -1, bold)
	if game.phase == "boss" and player.alive and game.up().all(func(p: Player): return not game.temple.holds(p)) and game.temple.charge < 1:
		text(Vector2(0, 176 if big_t <= 0 else 330), "Volte para a cúpula" if game.temple is not Reator else "Volte para a sala do reator", 24, Color(1, 0.4, 0.25), HORIZONTAL_ALIGNMENT_CENTER, size.x, bold)
	slab(Rect2(30, 26, 170, 50), INK)
	draw_colored_polygon(PackedVector2Array([Vector2(56, 36), Vector2(66, 51), Vector2(56, 66), Vector2(46, 51)]), Fx.GOLD)
	text(Vector2(80, 60), str(int(gold + 0.5)), 26, PAPER, HORIZONTAL_ALIGNMENT_LEFT, -1, bold)


func base_goal() -> String:
	return "Encontre a base militar" if not World.me.fort.inside(player.global_position) else "Use o monitor do reator" if World.me.fort.in_hall(player.global_position) else "Chegue à sala do reator"


func bosses() -> void:
	var i := 0
	for b in game.bosses:
		if not is_instance_valid(b) or b.dead or b.spared():
			continue
		var w := 620.0
		var o := Vector2(size.x / 2 - w / 2, 64 + i * 66)
		boss_hp = lerpf(boss_hp, b.hp / b.full, 0.08)
		text(o + Vector2(0, -12), b.title + ("   ·   FÚRIA" if b.raged else ""), 25, PAPER if not b.raged else Color(1, 0.5, 0.3), HORIZONTAL_ALIGNMENT_CENTER, w, bold)
		slab(Rect2(o - Vector2(5, 5), Vector2(w + 10, 24)), INK, 5)
		bar(Rect2(o, Vector2(w, 14)), boss_hp, Color(1, 0.9, 0.7, 0.7))
		bar(Rect2(o, Vector2(w, 14)), b.hp / b.full, b.k.glow)
		i += 1
	var s := Antena.me
	if s and s.phase == "conserto":
		# Vida do satelite e quanto falta do conserto.
		var w := 620.0
		var o := Vector2(size.x / 2 - w / 2, 64 + i * 66)
		var left := maxf(s.long - s.t, 0)
		text(o + Vector2(0, -12), "%s   ·   %d:%02d" % [s.title_, int(left) / 60, int(left) % 60], 25, PAPER, HORIZONTAL_ALIGNMENT_CENTER, w, bold)
		slab(Rect2(o - Vector2(5, 5), Vector2(w + 10, 34)), INK, 5)
		bar(Rect2(o, Vector2(w, 14)), s.seen_hp, Color(1, 0.9, 0.7, 0.7))
		bar(Rect2(o, Vector2(w, 14)), s.hp / s.full, Color(1.0, 0.55, 0.25) if s.hp < s.full * 0.35 else Color(0.35, 0.85, 1.0))
		bar(Rect2(o + Vector2(0, 18), Vector2(w, 6)), s.t / s.long, Fx.GOLD)


func bag() -> void:
	var x := 0
	var row := 9 if Cfg.duo else 6
	var open: bool = player.held("bag")
	var keys := player.items.keys().filter(func(id): return player.items[id] > 0)
	for id in keys:
		if open:
			var o := Vector2(size.x / 2 - 440 + (x % 2) * 450, (150 if not Cfg.duo else 60) + int(x / 2.0) * 62)
			slab(Rect2(o, Vector2(430, 54)), INK)
			Shelf.draw(self, Rect2(o + Vector2(4, 0), Vector2(54, 54)), id)
			text(o + Vector2(64, 23), "%s  x%d" % [Items.ALL[id].n, player.items[id]], 18, Items.TIER[Items.ALL[id].t], HORIZONTAL_ALIGNMENT_LEFT, -1, bold)
			text(o + Vector2(64, 43), Items.ALL[id].d, 14, DIM)
		else:
			Shelf.tile(self, Rect2(30 + (x % row) * 60, 88 + int(x / float(row)) * 60, 55, 55), id, player.items[id])
		x += 1

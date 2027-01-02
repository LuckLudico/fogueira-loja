class_name Voto
extends Node3D
## Finais 5 e 6. Levar a Jura solta o que ela prendia; poupar Alvorn devolve o guardiao ao posto.

const FALA := {
	jura_leva = [[0.8, "Ele não lutava por ela."], [5.2, "Lutava contra."], [11.5, "A névoa não vinha do dragão.\nVinha da espada."], [17.0, "E agora ela tem dono."]],
	jura_poupa = [[0.8, "Ninguém nunca tinha parado."], [5.4, "Mil anos de guarda,\ne a primeira mão estendida."], [11.5, "A Jura continua no chão."], [16.5, "O juramento também."]],
}
const DURA := 22.0
var game: Game
var j: Juramento
var qual := ""
var cam := Camera3D.new()
var layer := CanvasLayer.new()
var veil := ColorRect.new()
var fala := Label.new()
var dica := Label.new()
var b: Alvorn
var t := 0.0
var feito := {}
var acabou := false
var o := Vector3.ZERO
var frente := Vector3.BACK


func _init(g: Game, quem: Juramento, escolha: String) -> void:
	game = g
	j = quem
	qual = escolha


func _ready() -> void:
	add_to_group("cena_final")
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	if is_instance_valid(Cena.agora):
		Cena.agora.acaba()
	b = j.dragao()
	for h in game.huds:
		h.visible = false
	if game.views:
		game.views.visible = false
		get_viewport().disable_3d = false
	for f: Node in get_tree().get_nodes_in_group("foe"):
		f.visible = false
		f.process_mode = PROCESS_MODE_DISABLED
	if not b:
		b = Boss.born("alvorn") as Alvorn
		b.demo = "rende"
		b.rise("alvorn", 1.0, game.player, j.global_position, 1.0)
		b.position = j.w.on(j.global_position.x, j.global_position.z + 34)
		game.add_child(b)
		b.demo = ""
		b.dead = true
		b.rendido = true
		b.corpo.play("rende", 0.0, 1.0, 3.0, true)
	if qual == "jura_leva":
		# Enquanto a tela esta preta ele sai da frente da espada: as duas cenas precisam ver os dois.
		var s := j.global_position
		var v := (b.global_position - s) * Vector3(1, 0, 1)
		if v.length() < 40 or v.z > 0 and absf(v.x) < 24:
			b.global_position = j.w.on(s.x - 42, s.z + 6)
			b.yaw = 0.5
			b.rig.rotation.y = b.yaw
			b.reset_physics_interpolation()
	o = b.global_position
	frente = Vector3(sin(b.yaw), 0, cos(b.yaw))
	var i := 0
	for p in game.squad:
		p.frozen = true
		p.velocity = Vector3.ZERO
		p.aim_t = 0
		p.star_off()
		var l := frente.cross(Vector3.UP)
		var q: Vector3 = o + frente * (19 + 1.5 * (i / 2)) + l * ([0.0, 2.2, -2.2, 4.0][i % 4])
		if qual == "jura_leva":
			q = j.spot() + Vector3([0.0, 2.2, -2.2, 4.0][i % 4], 0, 1.5 * (i / 2))
		p.global_position = j.w.on(q.x, q.z)
		var v := (o if qual == "jura_poupa" else j.global_position) - p.global_position
		p.facing = atan2(v.x, v.z)
		p.yaw = p.facing + PI
		p.reset_physics_interpolation()
		i += 1
	add_child(cam)
	cam.far = 4000
	cam.near = 0.1
	cam.cull_mask &= ~Mutante.HEAT
	cam.make_current()
	add_child(layer)
	layer.layer = 5
	veil.color = Color(0, 0, 0, 1)
	veil.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	veil.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer.add_child(veil)
	texto(fala, 40, Control.PRESET_BOTTOM_WIDE)
	fala.offset_top = -190
	fala.offset_bottom = -70
	fala.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	texto(dica, 22, Control.PRESET_BOTTOM_RIGHT)
	dica.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	dica.grow_vertical = Control.GROW_DIRECTION_BEGIN
	dica.offset_right = -48
	dica.offset_bottom = -36
	dica.text = "%s: pular" % Cfg.key("jump", 0)
	Sfx.music("")
	if not game.calm():
		var quem := game.squad.filter(func(p: Player) -> bool: return not p.remote).map(func(p: Player) -> String: return Elenco.who(p))
		Registro.open(Reino.NOME, quem)


func texto(l: Label, tam: int, lugar: int) -> void:
	l.add_theme_font_override("font", Items.bold())
	l.add_theme_font_size_override("font_size", tam)
	l.add_theme_color_override("font_color", Color(0.96, 0.95, 0.92))
	l.add_theme_color_override("font_outline_color", Color(0.02, 0.02, 0.04, 0.85))
	l.add_theme_constant_override("outline_size", 10)
	l.set_anchors_and_offsets_preset(lugar)
	l.modulate.a = 0
	layer.add_child(l)


func _unhandled_input(e: InputEvent) -> void:
	if t > 1.0 and not acabou and e.is_action_pressed("jump") and not get_tree().paused:
		t = maxf(t, DURA - 0.1)


func uma(id: String) -> bool:
	if id in feito:
		return false
	feito[id] = true
	return true


func _process(d: float) -> void:
	t += d
	veil.color.a = maxf(1 - t / 1.4, 0)
	var a := 0.0
	for q: Array in FALA[qual]:
		if t > q[0] and t < q[0] + 4.3:
			fala.text = q[1]
			a = smoothstep(q[0], q[0] + 0.5, t) * (1 - smoothstep(q[0] + 3.7, q[0] + 4.3, t))
	fala.modulate.a = a if not acabou else 0.0
	dica.modulate.a = smoothstep(2, 3, t) * (1 - smoothstep(6, 7, t))
	if qual == "jura_leva":
		leva(d)
	else:
		poupa(d)
	if t >= DURA and not acabou:
		acabou = true
		acaba()


func leva(d: float) -> void:
	var s := j.global_position
	var c := b.corpo
	if t < 5.5:
		# Mao na espada: a nevoa sobe por ela.
		var k := smoothstep(0, 5.5, t)
		cam.fov = 48
		cam.look_at_from_position(j.w.on(s.x + 7 - 3 * k, s.z + 20 - 2 * k) + Vector3.UP * (2.2 + 1.2 * k), s + Vector3(0, 3 + 7 * k, 8))
		if randf() < d * 30:
			Fx.beam(s + Vector3(randf_range(-4, 4), 0, 7), s + Vector3(randf_range(-3, 3), randf_range(20, 60), 4), Jurado.NEVOA, 0.35, 0.4)
	elif t < 11.0:
		if uma("morre"):
			c.play("morre", 0.5, 1.0, 0.0, true)
			Sfx.at("r41_rugido", b.mid(), 8, 0.62)
		var k := smoothstep(5.5, 11, t)
		cam.fov = 44
		cam.look_at_from_position(o + frente * (30 - 5 * k) + frente.cross(Vector3.UP) * (12 - 8 * k) + Vector3.UP * (4 + k), c.osso("cabeca") + Vector3.UP, Vector3.UP)
	else:
		if uma("racha"):
			Fx.jolt(1.0)
			Sfx.far("boom", s, 10, 0.5)
			Sfx.far("r41_rompe", s, 10, 0.7)
			j.w.env.fog_light_color = Color(0.45, 0.05, 0.04)
			create_tween().tween_property(j.w.env, "fog_density", 0.0042, 9.0)
			j.w.muro_no.visible = true
			j.w.muro.set_shader_parameter("abre", 0.0)
			create_tween().tween_property(j.w.muro_no, "scale", Vector3(5, 2.6, 5), 11.0)
		if randf() < d * 9:
			var p := s + Vector3(randf_range(-6, 6), 0, randf_range(-6, 6))
			Fx.beam(p, p + Vector3.UP * randf_range(60, 190), Jurado.NEVOA, 1.2, 0.5)
		var k := 1 - exp(-(t - 11) / 16.0)
		var g := 0.5 + t * 0.01
		cam.fov = 54
		cam.look_at_from_position(s + Vector3(sin(g) * (60 + 210 * k), 12 + 150 * k, cos(g) * (60 + 210 * k)), s + Vector3.UP * (30 + 50 * k))


func poupa(d: float) -> void:
	var c := b.corpo
	var lado := frente.cross(Vector3.UP)
	if t < 5.4:
		var k := smoothstep(0, 5.4, t)
		cam.fov = 46
		cam.look_at_from_position(o + frente * (27 - 4 * k) + lado * (9 - 3 * k) + Vector3.UP * 2.4, c.osso("cabeca").lerp(o + frente * 18 + Vector3.UP * 1.6, 0.4))
	elif t < 11.0:
		if uma("levanta"):
			c.play("levanta", 0.5, 1.0, 0.0, true)
			Sfx.at("r41_rugido", b.mid(), 6, 1.0)
		if t > 8.2 and uma("sobe"):
			c.play("decola", 0.4, 1.0, 0.0, true)
			Sfx.at("r41_asa", b.mid(), 9, 0.9)
		var k := smoothstep(5.4, 11, t)
		cam.fov = 58
		cam.look_at_from_position(j.w.on((o + frente * 46).x, (o + frente * 46).z) + lado * 10 + Vector3.UP * (3 + 2 * k), c.osso("peito") + Vector3.UP * (2 + 6 * k))
	else:
		if uma("voa"):
			b.set_physics_process(false)
			b.global_position = o + Vector3.UP * 14
			c.play("voa", 0.0)
			create_tween().tween_property(j.w.env, "fog_density", 0.0004, 8.0)
			create_tween().tween_property(j.w.sun, "light_color", Color(1.0, 0.86, 0.62), 8.0)
		var s := j.global_position
		var u := clampf((t - 11) / 7.5, 0, 1)
		var g := u * 4.4
		var eixo: Vector3 = j.w.na_lamina(j.w.punho) - s
		var topo: Vector3 = s + eixo
		if u < 1:
			var p := s + Vector3(eixo.x, 0, eixo.z) * u + Vector3(sin(g) * lerpf(46, 2, u), lerpf(16, j.w.punho, u), cos(g) * lerpf(46, 2, u))
			var v := p - b.global_position
			if v.length() > 0.01 and uma("x%d" % int(t * 60)):
				b.yaw = lerp_angle(b.yaw, atan2(v.x, v.z), 1 - exp(-5 * d))
			b.global_position = p
		elif uma("pousou"):
			b.global_position = topo
			c.play("enrolado", 0.6)
			if j.w.espada:
				c.global_transform = j.w.ninho
		var k := 1 - exp(-(t - 11) / 12.0)
		cam.fov = 52
		cam.look_at_from_position(s + Vector3(70 + 70 * k, 8 + 90 * k, 120 + 90 * k), j.w.na_lamina(lerpf(30, j.w.punho * 0.72, u)))


func acaba() -> void:
	game.ending = 5 if qual == "jura_leva" else 6
	Conta.meet("alvorn")            # venceu: entra na Galeria, no Explorador tambem
	if not game.calm():
		Conta.seen("jura" if game.ending == 5 else "guardiao")
		Feats.win("jura" if game.ending == 5 else "escama_alva")
		for p: Player in game.squad:
			if not p.remote:
				Feats.win({"2b": "pod", "rex": "obsidiana", "lua": "lua_partida", "paz": "reator"}.get(Elenco.who(p), "pod"))
		Feats.ended(game.diff, game.time)
	game.main.menu.open("win", false)

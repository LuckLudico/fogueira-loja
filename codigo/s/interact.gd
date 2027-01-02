class_name Interact
extends Node3D
## Objetos que a jogadora usa com E: casulos, obeliscos, itens e o templo.

var type := "pod"
var cost := 0
var whose := -1             # item de chefe no multijogador: lugar na sala do dono
var used := false
var found := false         # marcado pelo Atlas Scanner ate sair do mundo
var game: Node
var item := ""
var lid: Node3D
var spin: Node3D
var ring: Node3D
var uses := 3
var charge := 0.0
var phase := "idle"
var reach := 2.8
var dome: MeshInstance3D
var clock := 0.0
var whirl := 0.35      # velocidade do giro do templo
var lamp: OmniLight3D
var beat := 0
var hum: AudioStreamPlayer3D
var body_: MeshInstance3D
const DOME := 24.0
const TIME := 75.0


func _ready() -> void:
	add_to_group("use")
	match type:
		"pod", "bigpod":
			if real():
				arca()
				return
			if not themed():
				capsule()
				return
			var big := type == "bigpod"
			Lib.piece(self, "world/bau", type + skin_(), Lib.toon(1.8, 0.5)).create_convex_collision()
			lid = Node3D.new()
			lid.position = Vector3(0, 0.61, -0.46) * (1.32 if big else 1.0)
			add_child(lid)
			Lib.piece(lid, "world/bau", ("biglid" if big else "podlid") + skin_(), Lib.toon(1.8, 0.5))
		"obelisk":
			body_ = Lib.crafted(self, "world/obras", "obelisk", 0.25, 2.0, 2.4, 0.5)
			body_.create_convex_collision()
			body_.get_child(0).set_meta("mat", "pedra")
		"drop":
			reach = 1.7
			spin = Node3D.new()
			spin.position.y = 1.0
			add_child(spin)
			var m := Lib.item(spin, item)
			m.scale = Vector3.ONE * 2.6
			var c: Color = Items.TIER[Items.ALL[item].t]
			Fx.ring(global_position + Vector3.UP * 0.5, c, 1.6, 0.6)
			var l := OmniLight3D.new()
			l.light_color = c
			l.omni_range = 5
			l.light_energy = 1.5
			l.position.y = 1
			add_child(l)
			if whose >= 0:
				name_tag(c)
		"monolito":
			reach = 4.6
			body_ = Lib.piece(self, "world/trono", "monolito", World.me.ruin())
			body_.material_override.set_shader_parameter("moss_k", 0.0)
			body_.create_convex_collision()
			body_.get_child(0).set_meta("mat", "pedra")
			lamp = OmniLight3D.new()
			lamp.light_color = Color(1, 0.08, 0.05)
			lamp.omni_range = 13
			lamp.light_energy = 3
			lamp.position.y = 3
			add_child(lamp)
			# Brota do chao, tremendo.
			body_.position.y = -6.5
			var t := create_tween()
			t.tween_property(body_, "position:y", 0.0, 2.6).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)
			for i in 9:
				get_tree().create_timer(i * 0.27, false).timeout.connect(func():
					if is_inside_tree():
						Fx.jolt(0.35, global_position)
						Vfx.burst(World.me.biome.soil, global_position + Vector3(randf_range(-1.5, 1.5), 0.1, randf_range(-1.5, 1.5)), 1.2, 5, 5)
						Fx.sparks(global_position + Vector3.UP, Color(1, 0.08, 0.05), 8, 6, 0.09, 0.8))
			Sfx.at("rock", global_position, 6, 0.5)
		"pedra":
			reach = 3.4
			var mat := World.me.ruin()
			mat.set_shader_parameter("seam_k", 0.0)
			mat.set_shader_parameter("wide", 0.5)
			mat.set_shader_parameter("moss_k", 0.7)
			var b := Lib.piece(self, "world/topo", "altar", mat)
			b.create_trimesh_collision()
			b.get_child(0).set_meta("mat", "pedra")
			body_ = Cume.rock(self)
			body_.position.y = 1.17
			lamp = OmniLight3D.new()
			lamp.light_color = Color(0.4, 0.8, 1.0)
			lamp.omni_range = 7
			lamp.light_energy = 1.6
			lamp.position.y = 1.9
			add_child(lamp)
		"saida":
			reach = 7.0
			dome = Final.circle(self, 24.0)
			dome.position.y = 1.2
			var t := create_tween()
			t.tween_method(func(x: float): (dome.material_override as ShaderMaterial).set_shader_parameter("open", x), 0.0, 1.0, 2.2).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)
			Sfx.at("portal", global_position, 8, 0.6)
		"temple":
			reach = 5.5
			var gate := "world/templo_" + skin_()
			var mat: ShaderMaterial = World.me.hewn(1.6) if World.me else Lib.toon(1.6, 0.25)
			if gate not in ribs:
				ribs[gate] = (Lib.parts(gate)["rib"] as Mesh).create_trimesh_shape()
			Lib.piece(self, gate, "base", mat).create_trimesh_collision()
			for i in 5:
				var a := i * TAU / 5
				var r := Lib.piece(self, gate, "rib", mat)
				r.position = Vector3(cos(a) * 5.7, 0, sin(a) * 5.7)
				r.rotation.y = -a
				r.scale = Vector3.ONE * 1.15
				# A casca convexa enchia o vao da curva; a malha de verdade nao.
				var b := StaticBody3D.new()
				var cs := CollisionShape3D.new()
				cs.shape = ribs[gate]
				b.add_child(cs)
				r.add_child(b)
			ring = Node3D.new()
			ring.position.y = 5.2
			add_child(ring)
			Lib.piece(ring, gate, "ring", mat)
			spin = Node3D.new()
			spin.position.y = 5.2
			add_child(spin)
			Lib.piece(spin, gate, "prism", Lib.toon(3.0))
			var l := OmniLight3D.new()
			l.light_color = [Color(0.5, 1, 0.75), Color(0.6, 0.9, 1), Fx.GOLD, Color(1, 0.5, 0.15), Color(0.5, 0.95, 1), Color(1, 0.25, 0.22)][int(skin_())]
			l.omni_range = 16
			l.light_energy = 3
			l.position.y = 5
			add_child(l)
			hum = AudioStreamPlayer3D.new()
			hum.stream = Sfx.bank["beam"][0]
			hum.bus = "Efeitos"
			hum.unit_size = 16
			hum.max_distance = 90
			hum.position.y = 5
			add_child(hum)
			lamp = l
			dome = MeshInstance3D.new()
			var s := SphereMesh.new()
			s.radius = 1
			s.height = 2
			s.radial_segments = 64
			s.rings = 32
			dome.mesh = s
			var dm := ShaderMaterial.new()
			dm.shader = load("res://shaders/dome.gdshader")
			dm.set_shader_parameter("blot", load("res://assets/world/noise.png"))
			dome.material_override = dm
			dome.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			dome.scale = Vector3.ONE * 0.01
			dome.visible = false
			add_child(dome)


static var ribs := {}
var rich := false  # capsula das casas da Terra: por fora capsula, por dentro o mesmo do bau
var look := -1     # bioma do bau; -1 = o do planeta atual


func themed() -> bool:
	## So os baus das cavernas tem a cara do bioma; os de fora sao capsulas iguais em todo mundo.
	return look >= 0


func real() -> bool:
	## No Reino todo bau e uma arca de madeira e ferro, igual a que o Mimico finge ser.
	return look == 7 or World.me is Reino


func arca() -> void:
	var q := 1.32 if type == "bigpod" else 1.0
	var c := (load("res://assets/world/reino41/arca.glb") as PackedScene).instantiate() as Node3D
	c.scale = Vector3.ONE * q
	add_child(c)
	lid = c.find_child("podlid", true, false) as Node3D
	var m := c.find_child("pod", true, false) as MeshInstance3D
	m.create_convex_collision()
	m.get_child(0).set_meta("mat", "madeira")


func capsule() -> void:
	## Capsula de suprimentos da Atlas: clara, ou preta e dourada para a melhor.
	var big := type == "bigpod"
	var id := "world/capsula_ouro" if big else "world/capsula"
	var q := 1.28 if big else 1.0
	var holder := Node3D.new()
	holder.scale = Vector3.ONE * q
	add_child(holder)
	var soil: Color = World.me.biome.dirt if World.me else Color(0.42, 0.33, 0.24)
	var fit := func(on: Node3D, part: String) -> MeshInstance3D: return Lib.aged(Lib.crafted(on, id, part, 0.30, 2.0, 2.6, 0.55), soil, 0.62 if big else 0.72)
	body_ = fit.call(holder, "corpo")
	lid = Node3D.new()
	lid.position = Vector3(0, 1.12, -0.53)
	holder.add_child(lid)
	fit.call(lid, "tampa")
	for s in [-1.0, 1.0]:
		var n := Node3D.new()
		n.position = Vector3(s * 0.473, 0, 0.344)
		holder.add_child(n)
		fit.call(n, "porta_e" if s < 0 else "porta_d")
		doors.append(n)
	var b := StaticBody3D.new()
	b.set_meta("mat", "metal")
	var c := CollisionShape3D.new()
	c.shape = CylinderShape3D.new()
	c.shape.radius = 0.68 * q
	c.shape.height = 1.6 * q
	c.position.y = 0.8 * q
	c.set_meta("mat", "metal")
	b.add_child(c)
	add_child(b)
	lamp = OmniLight3D.new()
	lamp.light_color = Color(1, 0.72, 0.28) if big else Color(0.4, 0.95, 1)
	lamp.omni_range = 3.4 * q
	lamp.light_energy = 0.7
	lamp.position.y = 1.9 * q
	lamp.distance_fade_enabled = true
	lamp.distance_fade_begin = 32
	lamp.distance_fade_length = 10
	add_child(lamp)


func unseal(got: String) -> void:
	## Trava solta, a cupula sobe para tras, as folhas abrem e o frio escorre ate o chao.
	var q := 1.28 if type == "bigpod" else 1.0
	var c := lamp.light_color
	Sfx.at("crio", global_position, 0, 1.25)
	Sfx.at("chest", global_position, -3, 0.9)
	var t := create_tween()
	t.tween_property(lid, "position:y", 1.17, 0.14).set_ease(Tween.EASE_OUT)
	t.parallel().tween_property(lamp, "light_energy", 3.2, 0.3)
	t.tween_callback(func(): Fx.sparks(global_transform * Vector3(0, 1.1 * q, 0.5 * q), c, 12, 4, 0.05, 0.5))
	t.tween_property(lid, "rotation:x", -1.75, 0.6).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_BACK)
	for i in 2:
		t.parallel().tween_property(doors[i], "rotation:y", 1.95 if i else -1.95, 0.55).set_delay(0.12).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_BACK)
	t.tween_property(lamp, "light_energy", 1.0, 1.6)
	var leak := create_tween()
	for i in 26:
		leak.tween_callback(fog.bind(1.0 - i / 30.0))
		leak.tween_interval(0.10)
	if got == "":
		return
	var m := Lib.item(self, got)
	m.scale = Vector3.ONE * 0.4
	m.position = Vector3(0, 0.6 * q, 0)
	var up := create_tween()
	up.tween_interval(0.45)
	up.tween_property(m, "position", Vector3(0, 0.95 * q, 0.75 * q), 0.4).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)
	up.parallel().tween_property(m, "scale", Vector3.ONE * 2.6, 0.4).set_ease(Tween.EASE_OUT)
	up.parallel().tween_property(m, "rotation:y", 3.0, 0.5)
	up.tween_property(m, "position", Vector3(0, 1.0, 1.5), 0.25)
	up.tween_callback(m.queue_free)


func fog(k: float) -> void:
	## Nevoa fria: nasce nas frestas dos cantos, cai e se espalha rente ao chao.
	var q := 1.28 if type == "bigpod" else 1.0
	var white := Color(0.88, 0.95, 1.0)
	for i in 3:
		var a: float = [0.95, -0.95, 2.6, -2.6, 0.35, -0.35].pick_random() + randf_range(-0.12, 0.12)
		var o := Vector3(sin(a), 0, cos(a))
		var at := global_transform * ((o * 0.62 + Vector3.UP * randf_range(0.35, 1.15)) * q)
		Vfx.puff(at, global_basis * (o * randf_range(0.5, 1.0) + Vector3.DOWN * 0.3), 0.06, randf_range(0.26, 0.42) * (0.6 + 0.4 * k) * q, randf_range(0.7, 1.0), white, false, 1.4, -2.2)
	for i in 2:
		var a := randf() * TAU
		var o := Vector3(sin(a), 0, cos(a))
		Vfx.puff(global_transform * ((o * 0.7 + Vector3.UP * 0.12) * q), global_basis * (o * randf_range(0.8, 1.7) * (0.4 + k)), 0.16, randf_range(0.45, 0.75) * q, randf_range(1.3, 2.1), white, false, 1.3, 0.02)


var doors: Array[Node3D] = []


func skin_() -> String:
	return str(look if look >= 0 else World.worn(World.me.biome.get("name", "")) if World.me else 0)


func free_for(p: Player) -> bool:
	return p.keys > 0 and cost > 0 and type in ["pod", "bigpod"]


func name_() -> String:
	if real():
		return "Abrir arca real" if type == "bigpod" else "Abrir arca"
	return "Abrir baú ancestral" if themed() else "Abrir cápsula dourada" if type == "bigpod" else "Abrir cápsula"


func prompt(p: Player = null) -> String:
	if type == "espada":
		return (get_meta("lar") as Relicario).note(p)
	if type == "dobra":
		return (get_meta("lar") as Teleporte).note()
	if type == "mutar":
		return (get_meta("lar") as Mutagenicos).note()
	if type == "destino":
		return (get_meta("lar") as Destino).note()
	if type == "cargueiro":
		return "Voltar para a estação"
	if type == "capsula":
		return (World.me as Estacao).note(p) if World.me is Estacao else ""
	if p and free_for(p):
		return name_() + "  (Chave Mestra)"
	if cost == 0 and type in ["pod", "bigpod", "obelisk"]:
		return "Fazer oferenda" if type == "obelisk" else name_()
	match type:
		"pod", "bigpod": return name_() + "  (%d)" % cost
		"obelisk": return "Fazer oferenda  (%d)" % cost
		"drop": return "Pegar " + Items.ALL[item].n
		"monolito": return "Quebrar a pedra"
		"saida": return "Entrar"
		"pedra": return "Pegar a pedra"
		"temple":
			if phase == "idle":
				return "Despertar o templo"
			if phase == "done":
				return "Atravessar o portal"
	return ""


func name_tag(c: Color) -> void:
	var who: Player = null
	for p in Player.squad:
		if p.seat == whose:
			who = p
	var l := Label3D.new()
	l.text = "Item de %s" % (who.tag if who and who.tag else "P%d" % (whose + 1))
	if Rede.playing and who and not who.remote:
		l.text = "Seu item"
	l.font = load("res://assets/ui/Bold.ttf")
	l.font_size = 48
	l.pixel_size = 0.005
	l.outline_size = 10
	l.modulate = c.lerp(Color.WHITE, 0.5)
	l.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	l.position.y = 2.1
	add_child(l)


func open_now() -> bool:
	if type == "espada":
		return not (get_meta("lar") as Relicario).gone
	if type == "capsula":
		return true
	if type == "dobra":
		return (get_meta("lar") as Teleporte).note() != ""
	if type == "mutar":
		return (get_meta("lar") as Mutagenicos).note() != ""
	if type == "destino":
		return (get_meta("lar") as Destino).note() != ""
	return not used and (type != "temple" or phase in ["idle", "done"])


func spot() -> Vector3:
	## De onde se usa: quase sempre o proprio meio.
	return global_position


func holds(p: Player) -> bool:
	## Este jogador esta onde a carga avanca?
	return p.global_position.distance_to(global_position) < DOME


func gift() -> Vector3:
	return global_position + Vector3(0, 3, 3)


func use(p: Player) -> void:
	if type == "espada":
		var r := get_meta("lar") as Relicario
		if r.ready_for(p):
			Rede.tell("espada")
			r.take(p)
		return
	if type == "dobra":
		(get_meta("lar") as Teleporte).use(p)
		return
	if type == "mutar":
		(get_meta("lar") as Mutagenicos).use(p)
		return
	if type == "destino":
		(get_meta("lar") as Destino).use(p)
		return
	if type == "capsula" and game.recall and not game.terra and not game.reino and not game.routed:
		p.hud.say("Escolha o destino no monitor")
		Sfx.ui("deny", -6)
		return
	if type == "capsula":
		if p is Crianca and not (p as Crianca).armed:
			p.hud.say("Pegue sua espada primeiro")
			Sfx.ui("deny", -6)
			return
		var i: int = get_meta("i")
		var o := World.me as Estacao
		if o.holder(i) and o.holder(i) != p:
			p.hud.say("Esta escotilha já tem dono")
			return
		Rede.tell("escotilha", i)
		o.board(p, i)
		return
	if Rede.client() and type in ["temple", "monolito", "saida", "pedra", "cargueiro"]:
		Rede.ask(type)
		return
	if type in ["pod", "bigpod", "obelisk"]:
		if free_for(p):
			p.keys -= 1
			Sfx.ui("ui_move", -4, 0)
			Fx.sparks(global_position + Vector3.UP * 0.7, Items.TIER[2], 26, 5, 0.06, 0.8)
		elif p.gold < cost:
			Sfx.ui("deny", -6)
			p.hud.say("Fragmentos insuficientes")
			return
		else:
			p.gold -= cost
	match type:
		"pod", "bigpod":
			var got := Items.roll(type == "bigpod", false, themed() or rich, p)
			open_lid(got)
			game.count_pods()
			var at := global_position + Vector3.UP * 0.9 + global_basis.z * 1.5
			get_tree().create_timer(1.15, false).timeout.connect(func(): game.drop(got, at))
		"obelisk":
			uses -= 1
			cost = int(cost * 1.4)
			Sfx.at("temple", global_position, -8, 1.6)
			Fx.ring(global_position + Vector3.UP, Color(1, 0.3, 0.75), 3, 0.6)
			if randf() < 0.5:
				game.drop(Items.roll(randf() < 0.3, false, false, p), global_position + Vector3.UP * 2)
			else:
				p.hud.say("O obelisco ficou em silêncio")
			if uses <= 0:
				shatter()
		"drop":
			used = true
			p.add_item(item)
			if Items.ALL[item].t == 0 and randf() < 0.10 * p.n("trevo"):
				p.add_item(item)
				p.hud.say("Trevo de Bolso: veio em dobro")
			queue_free()
		"monolito":
			used = true
			smash()
			Rede.news("smash")
			game.sink()
		"pedra":
			Rede.news("cume")
			summit()
		"saida":
			Rede.news("fim")
			finale()
		"cargueiro":
			game.embark()
		"temple":
			if phase == "idle":
				kindle()
				game.wake()
			elif phase == "done":
				used = true
				game.leave()


func summit() -> void:
	## A pedra do topo: fim da subida.
	used = true
	game.phase = "fim"
	var p: Player = game.player
	if not p.alive:
		p.revive(0.5)
	game.main.add_child(Cume.new(game, p, self))


func finale() -> void:
	used = true
	game.phase = "fim"
	var p: Player = game.player
	if not p.alive:
		p.revive(0.5)
	game.main.add_child(Final.new(game, p, self))


func kindle() -> void:
	phase = "charge"
	dome.visible = true
	create_tween().tween_property(dome, "scale", Vector3.ONE * DOME, 1.4).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUART)
	Sfx.at("temple", global_position, 8)
	Fx.jolt(0.9)
	Fx.boom(spin.global_position, Fx.GOLD, 8)


func finish() -> void:
	phase = "done"
	for p: Player in game.squad:
		p.outside = 0.0
	Sfx.ui("done", 0, 0)
	Fx.boom(spin.global_position, Fx.GOLD, 12)
	create_tween().tween_property(dome, "scale", Vector3.ONE * 60, 1.2).set_ease(Tween.EASE_OUT)
	get_tree().create_timer(1.1, false).timeout.connect(func(): dome.visible = false)
	game.cleared()


func open_lid(got := "") -> void:
	## Destrava, solta vapor pelos lados, abre na dobradica e o item sobe de dentro.
	used = true
	Marca.off(self)
	get_tree().create_timer(1.8, false).timeout.connect(dim)
	if not themed() and not real():
		unseal(got)
		return
	var q := 1.32 if type == "bigpod" else 1.0
	var c: Color = [Color(0.4, 1, 0.7), Color(0.45, 0.95, 1), Color(0.3, 0.95, 0.9), Color(1, 0.5, 0.15), Color(0.3, 1, 0.85), Color(1, 0.2, 0.15)][mini(int(skin_()), 5)] if type == "pod" and not real() else Color(1, 0.75, 0.3)
	Sfx.at("chest", global_position, 2)
	var t := create_tween()
	t.tween_property(lid, "position:y", lid.position.y - 0.025, 0.08)
	t.tween_callback(func():
		steam(1.0)
		Fx.sparks(global_transform * Vector3(0, 0.6 * q, 0.5 * q), c, 14, 5, 0.06, 0.5))
	t.tween_property(lid, "position:y", lid.position.y, 0.1)
	t.tween_property(lid, "rotation:x", -1.95, 0.55).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_BACK)
	# A nevoa continua vazando pelos respiros e pela borda.
	var leak := create_tween()
	for i in 9:
		leak.tween_interval(0.13)
		leak.tween_callback(steam.bind(0.75 - i * 0.07))
	var l := OmniLight3D.new()
	l.light_color = c
	l.omni_range = 4.5 * q
	l.light_energy = 0
	l.position = Vector3(0, 0.7 * q, 0)
	add_child(l)
	var glow := create_tween()
	glow.tween_interval(0.25)
	glow.tween_property(l, "light_energy", 3.0, 0.3)
	glow.tween_property(l, "light_energy", 0.9, 1.6)
	if got == "":
		return
	var m := Lib.item(self, got)
	m.scale = Vector3.ONE * 0.4
	m.position = Vector3(0, 0.45 * q, 0)
	var up := create_tween().set_parallel()
	up.tween_property(m, "position", Vector3(0, 1.45 * q, 0.1), 0.6).set_delay(0.25).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_BACK)
	up.tween_property(m, "scale", Vector3.ONE * 2.6, 0.6).set_delay(0.25).set_ease(Tween.EASE_OUT)
	up.tween_property(m, "rotation:y", 5.0, 0.9).set_delay(0.25)
	up.chain().tween_property(m, "position", Vector3(0, 1.0, 1.5), 0.25).set_ease(Tween.EASE_IN)
	up.chain().tween_callback(m.queue_free)


func dim() -> void:
	## Vazio: a luz em volta e os filetes acesos se apagam de vez.
	if not is_inside_tree():
		return
	var t := create_tween().set_parallel()
	var on := find_children("*", "OmniLight3D", true, false)
	for l: OmniLight3D in on:
		t.tween_property(l, "light_energy", 0.0, 1.0)
	for m: MeshInstance3D in find_children("*", "MeshInstance3D", true, false):
		if m.material_override is ShaderMaterial:
			m.material_override = fade(t, m.material_override)
		else:
			for i in m.get_surface_override_material_count():
				if m.get_surface_override_material(i) is ShaderMaterial:
					m.set_surface_override_material(i, fade(t, m.get_surface_override_material(i)))
	t.chain().tween_callback(func():
		for l: OmniLight3D in on:
			l.visible = false)


func fade(t: Tween, old: ShaderMaterial) -> ShaderMaterial:
	var c := old.duplicate() as ShaderMaterial
	var from: Variant = c.get_shader_parameter("glow")
	if from != null:
		t.tween_method(func(x: float): c.set_shader_parameter("glow", x), float(from), 0.0, 1.0)
	return c


func steam(k: float) -> void:
	## Vapor saindo pelos respiros dos dois lados e pela fresta da tampa.
	if k <= 0:
		return
	var q := 1.32 if type == "bigpod" else 1.0
	for s in [-1.0, 1.0]:
		for i in 2:
			var at := global_transform * (Vector3(s * 0.79, randf_range(0.25, 0.42), randf_range(-0.17, 0.17)) * q)
			var out: Vector3 = global_basis.x * s
			Vfx.puff(at, out * randf_range(1.6, 3.2) * k + Vector3(randf_range(-0.2, 0.2), randf_range(0.1, 0.5), randf_range(-0.2, 0.2)), 0.07, randf_range(0.3, 0.5) * (0.6 + 0.4 * k), randf_range(0.8, 1.5), Color(0.86, 0.9, 0.94), false, 2.6, 0.6)
	if k > 0.45:
		var x := randf_range(-0.6, 0.6)
		Vfx.puff(global_transform * (Vector3(x, 0.62, 0.45) * q), global_basis.z * 0.9 + Vector3.UP * 0.6, 0.06, 0.32, 1.0, Color(0.86, 0.9, 0.94), false, 2.0, 0.45)


func smash() -> void:
	## A pedra vermelha estoura e sangra.
	var at := global_position + Vector3.UP * 2.5
	Fx.boom(at, Color(1, 0.08, 0.05), 6)
	Fx.jolt(1.0)
	Fx.sparks(at, Color(1, 0.12, 0.07), 90, 16, 0.12, 1.2)
	Sfx.at("crack", at, 8, 0.7)
	Sfx.at("splash", at, 6, 0.6)
	for i in 7:
		Vfx.burst("pedra", at + Vector3(randf_range(-1.6, 1.6), randf_range(-2, 2), randf_range(-1.6, 1.6)), 1.5, 14, 4)
		Vfx.puff(at + Vfx.around(Vector3.UP, 1.5), Vfx.around(Vector3.UP, 1.2) * 7, 0.5, 2.2, 1.0, Color(0.45, 0.012, 0.02), false, 1.0, -7.0)
	for i in 6:
		var m := MeshInstance3D.new()
		m.mesh = (Lib.parts("world/trono")["pilar%d_%d" % [i % 3, 3]] as Mesh)
		m.material_override = body_.material_override
		m.scale = Vector3.ONE * randf_range(0.10, 0.22)
		add_child(m)
		m.global_position = at + Vector3(randf_range(-1, 1), randf_range(-1.5, 1.5) - 3.0, randf_range(-1, 1))
		Shard.tear(m, Vector3(randf_range(-6, 6), randf_range(4, 9), randf_range(-6, 6)), World.me)
	body_.queue_free()
	create_tween().tween_property(lamp, "light_energy", 0.0, 0.8)


func shatter() -> void:
	## Esgotado: a metade de cima quebra, tomba e fica no chao.
	used = true
	var pink := Color(1, 0.3, 0.75)
	body_.queue_free()
	body_ = Lib.crafted(self, "world/obras", "base", 0.25, 2.0, 2.4, 0.5)
	body_.create_convex_collision()
	body_.get_child(0).set_meta("mat", "pedra")
	var at := global_position + global_basis.y * 1.6
	Fx.boom(at, pink, 3)
	Fx.jolt(0.5, at)
	Vfx.burst("pedra", at, 1.4, 34, 8)
	Sfx.at("crack", at, 5)
	Sfx.at("rock", at, 4, 0.8)
	var a := randf() * TAU
	var dir := Vector3(cos(a), 0, sin(a))
	var top := Node3D.new()
	top.top_level = true
	top.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	add_child(top)
	var c := Vector3(0, 2.0, 0)
	Lib.crafted(top, "world/obras", "topo", 0.25, 2.0, 2.4, 0.5).position = -c
	var from := global_transform * c
	var spot := from + dir * 1.75
	spot.y = World.me.h(spot.x, spot.z) + 0.26
	var axis := Vector3.UP.cross(dir)
	var b := global_basis.orthonormalized()
	top.global_transform = Transform3D(b, from)
	var t := create_tween()
	t.tween_method(func(x: float):
		var y := lerpf(from.y, spot.y, x * x) + sin(x * PI) * 0.5
		top.global_transform = Transform3D(Basis(axis, x * 1.62) * b, Vector3(lerpf(from.x, spot.x, x), y, lerpf(from.z, spot.z, x))), 0.0, 1.0, 0.75)
	t.tween_callback(func():
		Vfx.burst(World.me.biome.soil, spot, 1.1, 8, 6)
		Sfx.at("rock", spot, 2, 0.7)
		Fx.jolt(0.25, spot))


func turn(d: float) -> void:
	## O giro comeca lento e dispara perto dos 100%.
	var goal := 0.35
	if phase == "charge":
		goal = lerpf(0.7, 30.0, pow(charge, 2.3))
	elif phase == "done":
		goal = 7.0
	whirl = lerpf(whirl, goal, 1 - exp(-1.4 * d))
	spin.rotation.y += d * whirl
	spin.position.y = 5.2 + sin(clock * (1.3 + whirl * 0.15)) * 0.25
	ring.rotation += Vector3(0.4, 0.7, 0.25) * d * whirl * (0.75 if whirl > 2 else 1.0)
	var hot := charge * charge if phase == "charge" else 0.0
	spin.scale = Vector3.ONE * (1 + hot * (0.18 + 0.1 * sin(clock * whirl)))
	lamp.light_energy = 3 + hot * 9 * (0.85 + 0.15 * sin(clock * 31))
	if phase != "charge":
		hum.stop()
		return
	if not hum.playing:
		hum.play()
	hum.pitch_scale = 0.45 + 1.35 * charge * charge
	hum.volume_db = lerpf(-20, -4, charge)
	if randf() < d * (2 + hot * 38):
		# Energia puxada do chao para o prisma.
		var a := randf() * TAU
		var p := global_position + Vector3(cos(a) * 6, randf_range(0, 2), sin(a) * 6)
		Fx.beam(p, spin.global_position, Fx.GOLD, 0.03 + hot * 0.09, 0.22)
	if int(charge * 10) > beat:
		beat = int(charge * 10)
		Fx.ring(spin.global_position, Fx.GOLD, 5 + beat * 0.8, 0.7)
		Fx.sparks(spin.global_position, Fx.GOLD, 10 + beat * 4, 6 + beat, 0.1, 0.8)
		Sfx.at("temple", spin.global_position, -10 + beat, 0.7 + beat * 0.09)


func scorch(d: float) -> void:
	## Pesadelo: enquanto o portal abre, o lado de fora da redoma queima. Ha tres segundos de aviso.
	if not game.hard():
		return
	for p: Player in game.squad:
		if p.remote:
			continue
		if not p.alive or p.frozen or p.global_position.distance_to(global_position) < DOME + 0.5:
			p.outside = maxf(p.outside - d * 3, 0)
			continue
		var was: float = p.outside
		p.outside += d
		if p.outside > 3.0 and int(p.outside * 2) != int(was * 2):
			p.scorched(0.045)


func _process(d: float) -> void:
	clock += d
	if type == "drop":
		spin.rotation.y += d * 2.5
		spin.position.y = 1.0 + sin(clock * 2.4) * 0.12
	if type != "temple":
		return
	turn(d)
	if not game:
		return
	if fmod(clock, 0.35) < d:
		var a := randf() * TAU
		var far := randf_range(6, 34)
		Fx.sparks(World.me.on(global_position.x + cos(a) * far, global_position.z + sin(a) * far) + Vector3.UP, Fx.GOLD, 3, 1.4, 0.08, 2.2, Vector3.UP, 30, 0.8)
	# Ajuda: depois de 2,5 min na fase, um facho denuncia o templo.
	if phase == "idle" and clock > 150 and fmod(clock, 0.4) < d:
		Fx.beam(spin.global_position, spin.global_position + Vector3.UP * 120, Fx.GOLD, 0.35, 0.9)
	if phase == "charge":
		var inside: bool = game.up().any(func(p: Player): return p.global_position.distance_to(global_position) < DOME)
		(dome.material_override as ShaderMaterial).set_shader_parameter("ink", Color(1, 0.62, 0.22) if inside else Color(1, 0.18, 0.1))
		scorch(d)
		if Rede.client():
			charge = move_toward(charge, Rede.sky.charge, d * 0.2)
			return
		if inside:
			charge = minf(charge + d / TIME * game.hurry() * (1 + 0.2 * game.squad.reduce(func(s: int, p: Player): return s + p.n("bolso"), 0)), 1)
		if charge >= 1 and not game.boss_alive():
			finish()
			Rede.news("clear")
	elif phase == "done" and fmod(clock, 0.12) < d:
		Fx.beam(spin.global_position, spin.global_position + Vector3.UP * 90, Fx.GOLD, 0.5, 0.3)

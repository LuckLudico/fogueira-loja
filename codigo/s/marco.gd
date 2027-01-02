class_name Marco
extends Interact
## Detalhes do Reino que respondem a quem chega perto: a fonte da Arvore Branca, as 13 velas e os 7 cranios.

static var velas_t := -1.0
static var velas_n := 0
static var cranios_n := 0
var bebeu := {}
var fogo: OmniLight3D


static func todos(g: Game, w: Reino) -> void:
	velas_t = -1.0
	velas_n = 0
	cranios_n = 0
	um(g, "fonte", w.fonte, 4.0)
	for p in w.velas:
		um(g, "vela", p, 2.2)
	for p in w.cranios:
		um(g, "cranio", p, 3.4)


static func um(g: Game, tipo: String, p: Vector3, longe: float) -> void:
	var m := Marco.new()
	m.game = g
	m.type = tipo
	m.reach = longe
	m.position = p
	g.add_child(m)


func forma(mesh: Mesh, c: Color, y: float, brilho := 0.0) -> MeshInstance3D:
	var m := MeshInstance3D.new()
	m.mesh = mesh
	var s := StandardMaterial3D.new()
	s.albedo_color = c
	s.roughness = 0.7
	if brilho > 0:
		s.emission_enabled = true
		s.emission = c
		s.emission_energy_multiplier = brilho
	m.material_override = s
	m.position.y = y
	add_child(m)
	return m


func _ready() -> void:
	add_to_group("use")
	match type:
		"fonte":
			var c := CylinderMesh.new()
			c.top_radius = 2.3
			c.bottom_radius = 2.0
			c.height = 0.9
			forma(c, Color(0.72, 0.70, 0.66), 0.45).create_convex_collision()
			var a := CylinderMesh.new()
			a.top_radius = 1.9
			a.bottom_radius = 1.9
			a.height = 0.05
			forma(a, Color(0.75, 0.95, 1.0), 0.92, 1.2)
		"vela":
			var c := CylinderMesh.new()
			c.top_radius = 0.10
			c.bottom_radius = 0.13
			c.height = 0.9
			forma(c, Color(0.16, 0.13, 0.12), 0.45)
			fogo = OmniLight3D.new()
			fogo.light_color = Color(1, 0.55, 0.25)
			fogo.omni_range = 4
			fogo.light_energy = 1.2
			fogo.position.y = 1.15
			add_child(fogo)
		"cranio":
			if not Titas.tem("cemiterio"):
				var s := SphereMesh.new()
				s.radius = 1.1
				s.height = 1.9
				var m := forma(s, Color(0.80, 0.76, 0.66), 0.7)
				m.scale = Vector3(0.85, 0.8, 1.35)
				m.create_convex_collision()


func prompt(p: Player = null) -> String:
	if used:
		return ""
	match type:
		"fonte": return "Beber da fonte" if p and p.seat not in bebeu and p.hp < p.max_hp else ""
		"vela": return "Apagar a vela"
		"cranio": return "Tocar o crânio"
	return ""


func open_now() -> bool:
	return not used


func use(p: Player) -> void:
	if p.remote:
		return
	match type:
		"fonte":
			if p.seat in bebeu:
				return
			bebeu[p.seat] = true
			if p.hp < p.max_hp * 0.15 and not game.calm():
				Feats.win("pao")
			p.hp = minf(p.hp + p.max_hp * 0.6, p.max_hp)
			Sfx.at("splash" if "splash" in Sfx.bank else "pickup", global_position, 0)
			Fx.ring(p.global_position + Vector3.UP, Color(0.7, 0.95, 1.0), 4, 0.7)
			p.hud.say("A água branca fechou as feridas")
		"vela":
			used = true
			fogo.visible = false
			Vfx.puff(global_position + Vector3.UP * 1.1, Vector3.UP * 1.2, 0.08, 0.5, 1.6, Color(0.4, 0.4, 0.42))
			Sfx.at("dash", global_position, -14, 2.0)
			if velas_n == 0:
				velas_t = game.time
			velas_n += 1
			p.hud.say("%d de 13 velas" % velas_n)
			if velas_n >= 13 and game.time - velas_t <= 60 and not game.calm():
				Feats.win("vela")
		"cranio":
			used = true
			cranios_n += 1
			Sfx.at("rugido", global_position, -10, 1.5)
			Fx.sparks(global_position + Vector3.UP, Color(0.8, 0.9, 1.0), 16, 3, 0.07, 1.4, Vector3.UP, 40, 0.5)
			p.hud.say("%d de 7 crânios" % cranios_n)
			if cranios_n >= 7 and not game.calm():
				Feats.win("dente_leite")


func _process(d: float) -> void:
	clock += d
	if fogo and not used and fmod(clock, 0.12) < d:
		fogo.light_energy = randf_range(0.9, 1.4)
		if game and game.player and game.player.global_position.distance_to(global_position) < 40:
			Vfx.puff(global_position + Vector3.UP * 1.0, Vector3.UP * 0.5, 0.05, 0.14, 0.3, Color(1, 0.6, 0.25), true)
	if type == "vela" and velas_n > 0 and velas_n < 13 and used and game.time - velas_t > 60:
		# Passou do tempo: todas acendem de novo.
		velas_n = 0
		for m in get_tree().get_nodes_in_group("use"):
			if m is Marco and m.type == "vela":
				m.used = false
				m.fogo.visible = true

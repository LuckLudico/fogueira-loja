class_name Carruagem
extends Interact
## A Carruagem Perdida: aparece nos outros mundos para quem ja viu um final. Guarda uma Lasca da Jura.

var guarda: Array[Foe] = []
var chamou := false
var badalo := 3.0


static func cabe(g: Game) -> bool:
	## Sorteada no comeco da viagem: uma no segundo ou terceiro mundo, outra no quarto ou quinto.
	return not g.calm() and not g.easy() and not g.terra and not g.reino and Conta.done() and Conta.lascas < 3 and g.stage in g.carros


static func place(g: Game, seed_: int) -> Carruagem:
	var w: World = g.world
	var r := RandomNumberGenerator.new()
	r.seed = seed_ * 53 + 4141
	for i in 1400:
		var a := r.randf() * TAU
		var d := r.randf_range(110, 340)
		var q := w.on(cos(a) * d, sin(a) * d)
		if w.up(q.x, q.z).y < 0.93 or not w.open_at(q.x, q.z, 5.5 if i < 900 else 3.5) or w.level(q) > -INF or w.rock_at(q.x, q.z):
			continue
		if Vector2(q.x - w.temple_at.x, q.z - w.temple_at.z).length() < 50 or not w.way_out(q):
			continue
		w.claim(q.x, q.z, 5.5)
		var c := Carruagem.new()
		c.game = g
		c.type = "carruagem"
		c.reach = 4.6
		c.position = q
		c.rotation.y = r.randf() * TAU
		return c
	return null


static func caixa(em: Node3D, tam: Vector3, p: Vector3, c: Color) -> MeshInstance3D:
	var m := MeshInstance3D.new()
	m.mesh = BoxMesh.new()
	m.mesh.size = tam
	var s := StandardMaterial3D.new()
	s.albedo_color = c
	s.roughness = 0.6
	m.material_override = s
	m.position = p
	em.add_child(m)
	return m


static func monta(em: Node3D, solida: bool) -> void:
	## A mesma carruagem serve para a perdida e, maior, para a que o Carrasco arrasta.
	if Comboio.tem():
		var q := (load(Comboio.PASTA + "carruagem_jaula.glb") as PackedScene).instantiate() as Node3D
		q.name = "jaula"
		q.scale = Vector3.ONE * (0.44 if solida else 1.0 / 2.6)
		em.add_child(q)
		if solida:
			var b := StaticBody3D.new()
			b.set_meta("mat", "madeira")
			var cs := CollisionShape3D.new()
			cs.shape = BoxShape3D.new()
			cs.shape.size = Vector3(2.6, 2.7, 3.9)
			cs.position.y = 1.75
			b.add_child(cs)
			em.add_child(b)
		return
	if Titas.tem("carruagem"):
		var m := Lib.piece(em, Titas.arquivo("carruagem"), "carruagem", World.me.ruin())
		if solida:
			m.create_convex_collision()
		return
	var pau := Color(0.13, 0.09, 0.08)
	var corpo := caixa(em, Vector3(2.4, 2.3, 4.2), Vector3(0, 2.0, 0), pau)
	if solida:
		corpo.create_convex_collision()
	caixa(em, Vector3(2.8, 0.25, 4.7), Vector3(0, 3.25, 0), pau.darkened(0.3))
	for x: float in [-1.22, 1.22]:
		caixa(em, Vector3(0.06, 0.8, 1.5), Vector3(x, 2.35, 0.3), Color(0.55, 0.06, 0.05))
		for z: float in [-1.4, 1.5]:
			var t := TorusMesh.new()
			t.inner_radius = 0.72
			t.outer_radius = 0.92
			var m := caixa(em, Vector3.ONE, Vector3(x * 1.15, 0.85, z), pau)
			m.mesh = t
			m.rotation.z = PI / 2


func _ready() -> void:
	add_to_group("use")
	monta(self, true)
	rotation.z = 0.05
	lamp = OmniLight3D.new()
	lamp.light_color = Jurado.NEVOA
	lamp.omni_range = 13
	lamp.light_energy = 2.5
	lamp.position = Vector3(0, 3.8, 0)
	add_child(lamp)


func prompt(_p: Player = null) -> String:
	return "" if used else "Abrir a carruagem" if livre() else "Derrote a escolta"


func livre() -> bool:
	if not chamou:
		return false
	if Rede.client():
		return not get_tree().get_nodes_in_group("foe").any(func(f: Foe) -> bool: return f is Jurado and not f.dead and f.global_position.distance_to(global_position) < 60)
	return guarda.all(func(f: Variant) -> bool: return not is_instance_valid(f) or f.dead)


func open_now() -> bool:
	return not used and livre()


func use(_p: Player) -> void:
	if Rede.client():
		Rede.ask(type)
		return
	if not open_now():
		return
	Rede.news("lasca")
	abre()
	game.drop(Items.roll(true, false, false, game.player), global_position + global_basis.z * 4 + Vector3.UP)


func abre() -> void:
	## Vale na hora, e para todos os PCs da sala.
	if used:
		return
	used = true
	var porta := find_child("porta", true, false) as Node3D
	if porta:
		create_tween().tween_property(porta, "rotation:y", porta.rotation.y + 1.9, 1.1).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	lamp.light_energy = 0.5
	Sfx.at("crack", global_position, 4, 0.8)
	Sfx.at("r41_sino", global_position, 0, 2.1)
	Vfx.burst("madeira", global_position + Vector3.UP * 2, 1.6, 14, 7)
	Fx.flash(global_position + Vector3.UP * 2.4, Jurado.NEVOA, 5, 0.4)
	Conta.lascas = mini(Conta.lascas + 1, 3)
	Conta.save()
	Feats.win("ferradura")
	var n := Conta.lascas
	game.tell("Lasca da Jura  (%d/3)" % n, "Um pedaço de uma espada maior que uma montanha" if n < 3 else "As três lascas chamam. Volte à estação")


func _process(d: float) -> void:
	clock += d
	if used or not game:
		return
	badalo -= d
	if badalo <= 0:
		badalo = randf_range(11, 15)
		Sfx.far("r41_sino", global_position, 4, 1.5)
	if fmod(clock, 0.3) < d:
		var a := randf() * TAU
		var r := randf_range(2, 20)
		Vfx.nevoa(World.me.on(global_position.x + cos(a) * r, global_position.z + sin(a) * r) + Vector3.UP * 0.25, Vector3(cos(a), 0.1, sin(a)) * 0.4, 1.0, 3.4, 3.5, Color(0.45, 0.05, 0.04, 0.9), 0.4, 0.05)
	if chamou or game.phase not in ["hunt", "boss"]:
		return
	for p: Player in game.up():
		if p.global_position.distance_to(global_position) < 42:
			chamou = true
			if p == game.player:
				game.tell("Carruagem Perdida", "A escolta não abandonou o posto")
			if not Rede.client():
				var n := 0
				for id: String in ["padre", "padre", "vazio", "vazio"]:
					var a := rotation.y + n * TAU / 4 + 0.6
					guarda.append(game.place(id, global_position + Vector3(cos(a), 0, sin(a)) * 7, p))
					n += 1
			break

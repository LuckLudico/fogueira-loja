class_name Hero
extends Node3D
## Corpo da Brasa: malha, capacete, capa e arvore de animacao.

var skel: Skeleton3D
var tree := AnimationTree.new()
var pose := PoseLayer.new()
var muzzle := Node3D.new()
var cape := Cape.new()
var skins: Array[MeshInstance3D] = []
var jets: Array[CPUParticles3D] = []
var lib := {}
var big := Cannon.new()     # canhao da Estrela Cadente
var queue: Array[Callable] = []   # efeitos que esperam a pose do quadro
var heat := 0.0             # fumaca apos os tiros
var red := 0.0              # ponta em brasa apos a Estrela
var tip: ShaderMaterial
var smoke_t := 0.0
var grab := 0.0             # garras nos pes, de 0 a 1
var stuck_at := []
var drift := Vector3.ZERO   # velocidade da personagem
var parts := {}


func _ready() -> void:
	var body: Node3D = load("res://assets/hero/body.glb").instantiate()
	body.scale = Vector3.ONE * 1.08
	add_child(body)
	skel = body.find_child("Skeleton3D", true, false)
	for m: MeshInstance3D in body.find_children("*", "MeshInstance3D", true, false):
		m.material_override = Lib.toon(3.5, 0.5) if m.name == "canhao" else Lib.heroic()
		m.extra_cull_margin = 2
		skins.append(m)
		parts[String(m.name)] = m
	skel.add_child(pose)
	add_child(muzzle)
	muzzle.top_level = true
	muzzle.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	ember()
	add_child(cape)
	cape.setup(skel)
	add_child(big)
	big.visible = false
	# Depois da mira e da inclinacao, com a pose que aparece na tela.
	pose.modification_processed.connect(func():
		muzzle.global_transform = pose.mouth(skel)
		if pose.brace > 0.001:
			big.global_transform = pose.gun
		if grab > 0:
			anchor()
		for f: Callable in queue:
			f.call()
		queue.clear()
		if since > 0 and cape:
			cape.step(since)
			since = 0.0)
	for x in [-0.1, 0.1]:
		var j := CPUParticles3D.new()
		var c := BoneAttachment3D.new()
		skel.add_child(c)
		c.bone_name = "chest"
		c.add_child(j)
		j.position = Vector3(x * 0.62, -0.02, -0.17)
		var bm := SphereMesh.new()
		bm.radius = 0.09
		bm.height = 0.18
		bm.radial_segments = 8
		bm.rings = 4
		j.mesh = bm
		j.material_override = Fx.bank[0].mesh.material
		j.color = Color(1, 0.4, 0.1)
		j.amount = 22
		j.lifetime = 0.2
		j.spread = 12
		j.gravity = Vector3.ZERO
		j.direction = Vector3.DOWN
		j.local_coords = false
		j.initial_velocity_min = 3
		j.initial_velocity_max = 6
		var cv := Curve.new()
		cv.add_point(Vector2(0, 1))
		cv.add_point(Vector2(1, 0))
		j.scale_amount_curve = cv
		j.emitting = false
		j.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		jets.append(j)
	build(body.find_child("AnimationPlayer", true, false))


func find(ap: AnimationPlayer, id: String) -> String:
	for n in ap.get_animation_list():
		if n == id or n == id + "-cycle":
			return n
	push_error("Animacao ausente: " + id)
	return ap.get_animation_list()[0]


func build(ap: AnimationPlayer) -> void:
	for a in ["Idle", "Idlecombat", "Running", "Walking", "strafe_front", "strafe_back", "strafe_left", "strafe_right", "jump_2_upwards", "jump_4_falling"]:
		ap.get_animation(find(ap, a)).loop_mode = Animation.LOOP_LINEAR
	var bt := AnimationNodeBlendTree.new()
	var clip := func(id: String, a: String) -> void:
		var n := AnimationNodeAnimation.new()
		n.animation = find(ap, a)
		bt.add_node(id, n)
	var st := AnimationNodeBlendSpace2D.new()
	st.sync = true
	for q in [["Idlecombat", 0, 0], ["strafe_front", 0, 1], ["strafe_back", 0, -1], ["strafe_left", -1, 0], ["strafe_right", 1, 0]]:
		var n := AnimationNodeAnimation.new()
		n.animation = find(ap, q[0])
		st.add_blend_point(n, Vector2(q[1], q[2]), -1, q[0])
	bt.add_node("strafe", st)
	var run := AnimationNodeBlendSpace1D.new()
	run.sync = true
	run.min_space = 0
	for q in [["Idle", 0], ["Walking", 0.32], ["Running", 1]]:
		var n := AnimationNodeAnimation.new()
		n.animation = find(ap, q[0])
		run.add_blend_point(n, q[1], -1, q[0])
	bt.add_node("run", run)
	bt.add_node("mode", AnimationNodeBlend2.new())
	bt.connect_node("mode", 0, "run")
	bt.connect_node("mode", 1, "strafe")
	bt.add_node("pace", AnimationNodeTimeScale.new())
	bt.connect_node("pace", 0, "mode")
	clip.call("up", "jump_2_upwards")
	clip.call("down", "jump_4_falling")
	bt.add_node("fall", AnimationNodeBlend2.new())
	bt.connect_node("fall", 0, "up")
	bt.connect_node("fall", 1, "down")
	bt.add_node("air", AnimationNodeBlend2.new())
	bt.connect_node("air", 0, "pace")
	bt.connect_node("air", 1, "fall")
	clip.call("land_c", "jump_5_hardlanding")
	var one := AnimationNodeOneShot.new()
	one.fadein_time = 0.04
	one.fadeout_time = 0.22
	bt.add_node("land", one)
	bt.connect_node("land", 0, "air")
	bt.connect_node("land", 1, "land_c")
	bt.connect_node("output", 0, "land")
	tree.tree_root = bt
	add_child(tree)
	tree.anim_player = tree.get_path_to(ap)
	tree.root_motion_track = NodePath("Robot_Skeleton/Skeleton3D:root")
	tree.active = true


## Itens visiveis: osso, posicao na pose de repouso, rotacao e escala.
const WEAR := {
	# v41
	ferradura = [["hips", Vector3(0.214, 0.870, 0.144), Vector3(4.0, 66.0, 8.0), 0.50]],
	guizo = [["hips", Vector3(-0.194, 0.829, 0.007), Vector3(0.0, -92.9, -4.0), 0.58]],
	sino = [["hips", Vector3(0.214, 0.858, -0.029), Vector3(0.0, 92.0, 6.0), 0.46]],
	ampulheta = [["hips", Vector3(0.235, 0.885, -0.105), Vector3(0.0, 150.0, 4.0), 0.46]],
	grimorio = [["hips", Vector3(-0.235, 0.850, -0.095), Vector3(4.0, 215.0, 6.0), 0.56]],
	aurora = [["hips", Vector3(0.175, 0.900, 0.145), Vector3(0.0, 26.0, 0.0), 0.46]],
	elmo_vazio = [["hips", Vector3(-0.200, 0.880, -0.135), Vector3(0.0, 200.0, 8.0), 0.58]],
	escama_alva = [["upper_arm.L", Vector3(0.298, 1.501, 0.047), Vector3(0.0, 78.0, 14.0), 0.60]],
	laco = [["upper_arm.L", Vector3(0.271, 1.319, 0.026), Vector3(0.0, 76.0, 14.0), 0.38]],
	trevo = [["chest", Vector3(0.145, 1.440, 0.140), Vector3(0.0, 18.0, 0.0), 0.28]],
	cronometro = [["hips", Vector3(-0.105, 0.950, 0.135), Vector3(0.0, -18.0, 0.0), 0.40]],
	seringa = [["upper_arm.R", Vector3(-0.261, 1.339, 0.026), Vector3(0.0, -80.0, 10.0), 0.40]],
	pomba = [["chest", Vector3(-0.180, 1.655, -0.020), Vector3(0.0, 40.0, 0.0), 0.50]],
	pod = [["chest", Vector3(0.360, 1.800, -0.120), Vector3(0.0, 0.0, 0.0), 0.95]],
	reator = [["chest", Vector3(0.000, 1.425, 0.174), Vector3(-6.0, 0.0, 0.0), 0.55]],
	jura = [["chest", Vector3(0.020, 1.340, -0.275), Vector3(0.0, 180.0, -146.0), 2.50]],
	mochila = [["spine2", Vector3(-0.003, 1.250, -0.277), Vector3(0.0, 180.0, 0.0), 1.25]],
	socorro = [["hips", Vector3(0.010, 0.910, -0.225), Vector3(0.0, 180.0, 0.0), 0.72]],
	# fim v41
	# v17
	sangue = [["forearm.L", Vector3(0.341, 1.110, 0.035), Vector3(0.0, 87.1, 14.0), 1.9]],
	furia = [["neck.001", Vector3(-0.083, 1.765, -0.016), Vector3(0.0, -98.5, -8.0), 0.62]],
	colar = [["chest", Vector3(0.000, 1.475, 0.154), Vector3(-8.0, 0.0, 0.0), 1]],
	fivela = [["hips", Vector3(0.000, 1.030, 0.191), Vector3(0.0, 0.0, 0.0), 0.8]],
	golpe = [["hips", Vector3(-0.015, 1.076, -0.071), Vector3(0.0, 180.0, 112.0), 0.95]],
	mira = [["thigh.R", Vector3(0.071, 0.751, 0.003), Vector3(0.0, -95.7, -174.0), 0.75]],
	municao = [["thigh.L", Vector3(0.181, 0.686, 0.156), Vector3(0.0, 24.2, -3.0), 0.62]],
	cometa = [["hips", Vector3(0.139, 0.976, -0.066), Vector3(0.0, 149.0, 6.0), 0.62]],
	pavio = [["hips", Vector3(-0.136, 0.973, -0.061), Vector3(0.0, -149.0, -6.0), 0.6]],
	ions = [["spine2", Vector3(0.113, 1.213, -0.031), Vector3(0.0, 174.3, 0.0), 0.72]],
	carga = [["spine2", Vector3(-0.040, 1.224, -0.076), Vector3(0.0, 180.0, 0.0), 0.85]],
	mutagenico_x = [["upper_arm.R", Vector3(-0.251, 1.389, 0.026), Vector3(0.0, -73.3, -18.0), 0.55]],
	ampola = [["upper_arm.L", Vector3(0.251, 1.389, 0.026), Vector3(0.0, 73.3, 18.0), 0.62]],
	parasita = [["hips", Vector3(0.184, 0.928, -0.019), Vector3(0.0, 92.9, 4.0), 0.6]],
	chave = [["hips", Vector3(-0.174, 0.919, -0.013), Vector3(0.0, -92.9, -4.0), 0.6]],
	flauta = [["spine2", Vector3(-0.003, 1.350, -0.177), Vector3(0.0, 180.0, -10.0), 1]],
	# fim v17
	fenda = [["thigh.R", Vector3(-0.262, 0.80, 0.03), Vector3(0, -90, 34), 0.85]],
	manual = [["spine2", Vector3(-0.135, 1.215, -0.07), Vector3(0, 200, -6), 0.55]],
	racao = [["hips", Vector3(0.205, 0.945, -0.105), Vector3(-4, 150, -4), 0.58]],
	machado = [["thigh.R", Vector3(-0.275, 0.80, -0.07), Vector3(0, -90, 12), 1.05]],
	ceu = [["chest", Vector3(-0.155, 1.43, 0.13), Vector3(0, -20, 0), 0.40]],
	noite = [["chest", Vector3(0.02, 1.36, -0.245), Vector3(0, 180, 148), 2.3]],
	calice = [["hips", Vector3(-0.17, 0.97, -0.085), Vector3(0, 215, 0), 0.62]],
	galinha = [["chest", Vector3(0.19, 1.655, -0.02), Vector3(0, -75, 0), 0.72]],
	cubo = [["chest", Vector3(-0.26, 1.74, -0.14), Vector3(0, 0, 0), 0.62]],
	lente = [["neck.001", Vector3(-0.070, 1.810, 0.098), Vector3(0, -10, 0), 0.95]],
	bateria = [["forearm.R", Vector3(-0.227, 1.138, 0.074), Vector3(74, -20, -157), 0.76]],
	solado = [["foot.L", Vector3(0.201, 0.076, 0.024), Vector3(0, 0, 0), 0.95], ["foot.R", Vector3(-0.211, 0.076, 0.020), Vector3(0, 0, 0), 0.95]],
	placa = [["chest", Vector3(-0.003, 1.432, 0.189), Vector3(-2, -10, 0), 1.09]],
	musgo = [["neck.001", Vector3(0.037, 1.875, 0.029), Vector3(-8, -10, -10), 0.78], ["upper_arm.L", Vector3(0.231, 1.575, 0.040), Vector3(-8, 21, -58), 0.66], ["chest", Vector3(-0.029, 1.566, -0.167), Vector3(-59, -11, 12), 0.66]],
	espinho = [["upper_arm.L", Vector3(0.268, 1.521, 0.097), Vector3(-23, -17, -37), 0.95]],
	atlas = [["hips", Vector3(0.02, 1.0, -0.175), Vector3(0, 180, 12), 0.8]],
	bolsa = [["hips", Vector3(-0.205, 0.93, -0.105), Vector3(6, 205, 6), 0.62]],
	ima = [["hips", Vector3(0.234, 0.980, 0.114), Vector3(5, 74, 25), 0.95]],
	bobina = [["chest", Vector3(0.157, 1.472, -0.109), Vector3(-14, -10, -15), 0.81]],
	asa = [["chest", Vector3(0.141, 1.462, -0.122), Vector3(1, 13, 11), 1.19], ["chest", Vector3(-0.031, 1.460, -0.155), Vector3(1, -35, -11), -1.19]],
	capsula = [["thigh.L", Vector3(0.219, 0.831, -0.001), Vector3(26, -18, -5), 1.04], ["thigh.R", Vector3(-0.191, 0.682, 0.084), Vector3(3, -9, 1), 1.04]],
	sifao = [["spine2", Vector3(0.043, 1.170, 0.192), Vector3(-4, -12, -12), 0.85]],
	nucleo = [["chest", Vector3(0.064, 1.375, -0.159), Vector3(2, -10, 0), 0.85]],
	relogio = [["forearm.L", Vector3(0.348, 1.022, 0.076), Vector3(0, 61, 4), 0.81]],
	fenix = [["neck.001", Vector3(0.054, 1.847, -0.061), Vector3(-24, -10, 0), 0.95]],
	coroa = [["neck.001", Vector3(0.027, 1.866, 0.032), Vector3(-5, -10, 0), 0.84]],
	veu = [["chest", Vector3(0.028, 1.629, 0.023), Vector3(-12, -10, 3), 1.04]],
	presa = [["chest", Vector3(-0.000, 1.496, 0.176), Vector3(-10, -9, 0), 0.85]],
	dente = [["hips", Vector3(-0.232, 0.985, 0.075), Vector3(4, -72, -14), 0.95]],
	brasa = [["hips", Vector3(0.105, 1.05, 0.125), Vector3(0, 28, 0), 0.62]],
	escama = [["upper_arm.R", Vector3(-0.256, 1.532, -0.034), Vector3(-13, -27, 85), 1.04]],
	gota = [["chest", Vector3(0.02, 1.36, 0.185), Vector3(-10, -9, 0), 0.6]],
}
var worn := {}


func slots() -> Dictionary:
	return WEAR


func space() -> Transform3D:
	## Do espaco do corpo para o espaco do esqueleto.
	return Transform3D()


func wear(id: String, n: int) -> void:
	var spots: Array = slots()[id] if id in slots() else Equipa.veste(id)
	if spots.is_empty():
		return
	if n <= 0:
		for m in worn.get(id, []):
			m.queue_free()
		worn.erase(id)
		return
	if id not in worn:
		worn[id] = []
	# Cogumelos nascem em mais lugares conforme acumulam.
	var many := mini(n, spots.size()) if id == "musgo" else spots.size()
	while worn[id].size() < many:
		var q: Array = spots[worn[id].size()]
		var bone := skel.find_bone(q[0])
		if bone < 0:
			push_error("Osso ausente: " + q[0])
			return
		var ba := BoneAttachment3D.new()
		skel.add_child(ba)
		ba.bone_name = q[0]
		var rest := skel.get_bone_global_rest(bone)
		var at: Vector3 = q[1]
		var e: Vector3 = q[2]
		var b := Basis.from_euler(Vector3(deg_to_rad(e.x), deg_to_rad(e.y), deg_to_rad(e.z)))
		# Alguns itens tem uma forma propria para vestir.
		var m := Lib.item(ba, id + "_corpo" if Lib.parts("hero/itens").has(id + "_corpo") else id)
		var fit := space() * Transform3D(b, at)
		m.transform = rest.affine_inverse() * fit
		m.scale = Vector3(q[3], absf(q[3]), absf(q[3]))
		m.set_meta("s", m.scale)
		worn[id].append(m)
		skins.append(m)
	for m: MeshInstance3D in worn[id]:
		var s: Vector3 = m.get_meta("s")
		var t := m.create_tween()
		m.scale = s * 0.05
		t.tween_property(m, "scale", s * minf(1 + 0.07 * (n - 1), 1.45), 0.5).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_ELASTIC)


func foot_at(side: String) -> Vector3:
	return skel.global_transform * skel.get_bone_global_pose(skel.find_bone("foot." + side)).origin


func ember() -> void:
	## Brilho de metal em brasa na ponta do canhao de mao.
	var m := MeshInstance3D.new()
	var c := CylinderMesh.new()
	c.top_radius = 0.057
	c.bottom_radius = 0.06
	c.height = 0.17
	c.cap_top = false
	c.cap_bottom = false
	m.mesh = c
	tip = ShaderMaterial.new()
	tip.shader = load("res://shaders/brasa.gdshader")
	m.material_override = tip
	m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	muzzle.add_child(m)
	m.rotation.x = PI / 2
	m.position.z = -0.065


func anchor() -> void:
	## As sapatas ficam onde o pe pisou, cravadas no chao.
	if stuck_at.is_empty():
		for n: String in ["foot.L", "foot.R"]:
			var a := skel.global_transform * skel.get_bone_global_pose(skel.find_bone(n)).origin
			var z := (skel.global_transform * skel.get_bone_global_pose(skel.find_bone(n.replace("foot", "toe"))).origin - a) * Vector3(1, 0, 1)
			z = z.normalized() if z.length() > 0.01 else global_basis.z.normalized()
			var y := get_parent_node_3d().global_position.y
			stuck_at.append(Transform3D(Basis(Vector3.UP.cross(z), Vector3.UP, z), Vector3(a.x, y, a.z) + z * 0.05))
	for i in 2:
		big.plant(i, stuck_at[i], grab)


func smoke(d: float) -> void:
	## Fio de fumaca saindo da boca do canhao, levado para longe do movimento.
	heat = maxf(heat - d * 0.75, 0)
	red = maxf(red - d * 0.17, 0)
	var k := maxf(heat, minf(red * 1.6, 1.0))
	tip.set_shader_parameter("heat", maxf(smoothstep(0, 0.6, red), heat * 0.28))
	(muzzle.get_child(0) as Node3D).visible = maxf(red, heat) > 0.02
	smoke_t -= d
	if k < 0.05 or smoke_t > 0:
		return
	smoke_t = lerpf(0.13, 0.06, k)
	var m := muzzle.global_position
	var wind := -drift * 0.22
	wind.y *= 0.4
	Vfx.puff(m + muzzle.global_basis.z * 0.02, wind + Vector3(randf_range(-0.18, 0.18), 0.55 + 0.35 * k, randf_range(-0.18, 0.18)) + muzzle.global_basis.z * 0.25, 0.022, lerpf(0.09, 0.17, k) * randf_range(0.8, 1.25), randf_range(0.7, 1.2) * (0.7 + 0.5 * k), Color(0.72, 0.73, 0.76).darkened(randf() * 0.25 + red * 0.2), false, 1.1, 0.5)


func shot(power: float) -> void:
	## Sopro no instante do disparo.
	heat = minf(heat + 0.22 * power, 1.0)
	var z := muzzle.global_basis.z
	for i in int(2 + power * 2):
		Vfx.puff(muzzle.global_position + z * 0.05, z * randf_range(1.0, 3.2) * power - drift * 0.2 + Vector3(randf_range(-0.5, 0.5), randf_range(0.1, 0.7), randf_range(-0.5, 0.5)), 0.03, randf_range(0.09, 0.17) * (0.7 + power * 0.5), randf_range(0.35, 0.7), Color(0.78, 0.78, 0.8), false, 3.5, 0.6)


func shed(vel: Vector3, world: Node) -> void:
	## Pecas da armadura que se soltam na queda.
	for q in [["canhao", "forearm.R", 1.0]]:
		if randf() > q[2]:
			continue
		var m: MeshInstance3D = parts.get(q[0])
		if not m:
			continue
		var i := skel.find_bone(q[1])
		var c := MeshInstance3D.new()
		c.mesh = m.mesh
		c.material_override = m.material_override
		world.add_child(c)
		if parts.has("joia"):
			c.add_child(Violeta.trim())
			(parts.joia as MeshInstance3D).visible = false
		c.global_transform = skel.global_transform * skel.get_bone_global_pose(i) * skel.get_bone_global_rest(i).affine_inverse()
		m.visible = false
		var at := c.global_transform * m.mesh.get_aabb().get_center()
		var out := (at - global_position - Vector3.UP * 0.9).normalized()
		Shard.tear(c, vel * 0.5 + out * randf_range(2.5, 5) + Vector3.UP * randf_range(3, 6), world)
		Fx.sparks(at, Color(1, 0.75, 0.35), 12, 6, 0.05, 0.5)
		Vfx.puff(at, out + Vector3.UP, 0.08, 0.4, 0.8, Color(0.3, 0.3, 0.33))


func ease_to(id: String, to: float, speed: float, d: float) -> void:
	var p := "parameters/%s/blend_amount" % id
	tree.set(p, lerpf(tree.get(p), to, 1 - exp(-speed * d)))


func flash(v: float) -> void:
	for m in skins:
		if not is_instance_valid(m):
			continue
		m.set_instance_shader_parameter("flash", v)


func muzzle_at() -> Vector3:
	return muzzle.global_position


var since := 0.0
var planted := [false, false]
var low := [9.0, 9.0]


func is_on() -> bool:
	return get_parent() is CharacterBody3D and (get_parent() as CharacterBody3D).is_on_floor()



func _process(d: float) -> void:
	since += d
	smoke(d)
	if not World.me or not is_inside_tree():
		return
	# Cada pe marca o chao no instante em que encosta.
	for i in 2:
		var p := foot_at("LR"[i])
		var high := p.y - World.me.sole(p)
		# Ponto mais baixo da passada: desceu, encostou e vai subir.
		var fell: bool = high < low[i] - 0.004
		var landed: bool = planted[i] and not fell and high < 0.42
		planted[i] = fell or (planted[i] and not landed)
		low[i] = high
		if landed and is_on():
			World.me.step(p, global_rotation.y, 0.25, 0.48)

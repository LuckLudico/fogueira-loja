class_name Lua
extends Hero
## Corpo da Crianca da Lua. O passo vem das animacoes do modelo; bracos, tronco e golpes sao resolvidos osso a osso.

signal stepped(p: Vector3, hard: float)

const BONES := ["Hips", "Spine", "Spine1", "Spine2", "Neck", "Head", "LeftShoulder", "LeftArm", "LeftForeArm", "LeftHand", "RightShoulder", "RightArm", "RightForeArm", "RightHand", "LeftUpLeg", "LeftLeg", "LeftFoot", "RightUpLeg", "RightLeg", "RightFoot"]
enum {HIP, S0, S1, S2, NECK, HEAD, LSH, LUP, LFO, LHA, RSH, RUP, RFO, RHA, LTH, LSN, LFT, RTH, RSN, RFT}
const DAD := [-1, 0, 1, 2, 3, 4, 3, 6, 7, 8, 3, 10, 11, 12, 0, 14, 15, 0, 17, 18]
const FINGERS := ["Index", "Middle", "Ring", "Pinky"]
const BLADE := 2.5
const REACH := 0.887         # o braco dela perto do braco do Rei
# Passo natural de cada animacao: metros por ciclo, e onde o pe esquerdo toca o chao.
const GAIT := {anda = [1.95, 0.19], corre = [3.9, 0.38], dispara = [5.1, 0.02]}
# Espada nas costas, presa no peito: punho sobre o ombro direito, ponta para baixo a esquerda.
const BACK_AT := Vector3(-0.50, 1.90, -0.215)
const BACK_DIR := Vector3(0.735, -0.675, 0.03)

static var halo_: ArrayMesh
static var clips := {}       # nome -> quadros -> giro de cada osso
static var lows := {}        # altura em que cada animacao poe a sola no chao
var core := Node3D.new()     # gira nos golpes giratorios e sobe no salto
var A := Transform3D()       # esqueleto dentro do corpo
var id_ := PackedInt32Array()
var J: Array[Vector3] = []
var R: Array[Basis] = []
var D: Array[Quaternion] = []
var P: Array[Vector3] = []
var digits: Array[Dictionary] = []
var L := {}                  # comprimentos
var skin: MeshInstance3D
var mat: ShaderMaterial
var sword: MeshInstance3D
var sword_mat: ShaderMaterial
var trail_mat: ShaderMaterial
var scene := {}              # pose escrita por uma cena
var scene_k := 0.0
var slump := 0.0            # ombros que cedem ao peso
var ghost: MeshInstance3D    # a lamina de sangue do tamanho da do Rei
var ghost_k := 0.0
var smoke_: Fumaca
var helm: MeshInstance3D
var mane: Juba
var aura: MeshInstance3D
var gore := 0.0             # espada sangrenta
var charged := 0.0          # forca do vazio na lamina

# Comandos da dona, lidos a cada quadro.
var vel := Vector3.ZERO      # no espaco do corpo
var ground := true
var fast := 0.0              # 0 corre, 1 dispara
var held := false            # espada na mao
var aim_at := Vector3.INF    # para onde a mao e a cabeca apontam
var up_look := 0.0
var floor_at := Callable()
var cry := 0.0               # olhos abertos chorando
var pent := false            # dentro da capsula o fogo baixa e nao escapa pelas paredes
var blaze := 0.0             # chegada: o corpo inteiro em chamas
var fade := 0.0              # morte: vira fumaca
var act := ""
var act_t := 0.0
var act_n := 0

var woven := {}
var q := Danca.SOLTA.duplicate()
var own := {n = -1, sway = 0.0, z = Vector3.FORWARD, bd = Vector3.FORWARD, grip = Vector3.ZERO, look = Vector2.ZERO}
var phase := 0.0
var clock := randf() * 9
var w := {move = 0.0, air = 0.0, up = 0.0, hold = 0.0, arm = 1.0, land = 0.0, way = 0.0, back = 0.0, lean = 0.0}
var feet: Array[Dictionary] = []
var on := [true, true]
var scar: Array = []
var scar_m := ImmediateMesh.new()
var blade_a := Vector3.INF
var blade_b := Vector3.INF
var was_a := Vector3.INF
var was_b := Vector3.INF
var gest := ""
var gest_t := 0.0
var gest_k := 0.0
var lean_v := Vector2.ZERO
var tear_t := 0.0


func _ready() -> void:
	core.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	add_child(core)
	var body: Node3D = load("res://assets/lua/lua.glb").instantiate()
	core.add_child(body)
	skel = body.find_child("Skeleton3D", true, false)
	skin = body.find_children("*", "MeshInstance3D", true, false)[0]
	mat = coat()
	skin.material_override = mat
	skin.extra_cull_margin = 3
	skins.append(skin)
	var n: Node3D = skel
	A = Transform3D()
	while n != core:
		A = n.transform * A
		n = n.get_parent_node_3d()
	for b: String in BONES:
		var i := skel.find_bone(b)
		id_.append(i)
		var g := A * skel.get_bone_global_rest(i)
		J.append(g.origin)
		R.append(g.basis.orthonormalized())
		D.append(Quaternion.IDENTITY)
		P.append(g.origin)
	for s: String in ["Left", "Right"]:
		var f0 := (rest_at(s + "HandMiddle1") - rest_at(s + "Hand")).normalized()
		var t0 := rest_at(s + "HandThumb1") - rest_at(s + "Hand")
		t0 = (t0 - f0 * t0.dot(f0)).normalized()
		var pal := f0.cross(t0) * (1.0 if s == "Left" else -1.0)
		var list := []
		for f: String in FINGERS + ["Thumb"]:
			for k in 3:
				var i := skel.find_bone("%sHand%s%d" % [s, f, k + 1])
				if i >= 0:
					list.append([i, (A * skel.get_bone_global_rest(i)).basis.orthonormalized(), k, f == "Thumb"])
		digits.append({f = f0, t = t0, p = pal, ax = f0.cross(pal).normalized(), list = list, hand = LHA if s == "Left" else RHA, curl = 0.3})
	L = {ua = J[LUP].distance_to(J[LFO]), fa = J[LFO].distance_to(J[LHA]), th = J[LTH].distance_to(J[LSN]), sn = J[LSN].distance_to(J[LFT]), ank = J[LFT].y, hip = J[LTH].y}
	load_clips()
	for x in [1.0, -1.0]:
		feet.append({x = x, p = Vector3.INF, a = Vector3.ZERO, b = Vector3.ZERO, t = 1.0, dur = 0.3})
	sword_mat = blade_coat()
	sword = Lib.piece(core, "alien/rei", "espada", sword_mat)
	skins.append(sword)
	aura = MeshInstance3D.new()
	aura.mesh = halo()
	aura.material_override = halo_coat()
	aura.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	aura.visible = false
	sword.add_child(aura)
	ghost = Lib.piece(core, "alien/rei", "espada", blood_coat())
	ghost.visible = false
	ghost.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var tm := MeshInstance3D.new()
	tm.mesh = scar_m
	tm.top_level = true
	tm.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	tm.custom_aabb = AABB(Vector3.ONE * -3000, Vector3.ONE * 6000)
	tm.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var m := ShaderMaterial.new()
	m.shader = load("res://shaders/rastro.gdshader")
	m.set_shader_parameter("blot", load("res://assets/world/noise.png"))
	tm.material_override = m
	trail_mat = m
	add_child(tm)
	helm = Lib.piece(core, "lua/elmo", "elmo", helm_coat())
	helm.extra_cull_margin = 1
	skins.append(helm)
	mane = Juba.new()
	add_child(mane)
	smoke_ = Fumaca.new()
	add_child(smoke_)
	add_child(muzzle)
	solve(0.016)


func _notification(what: int) -> void:
	if what == NOTIFICATION_PREDELETE:
		for x: Node in [tree, pose, cape, big]:
			if is_instance_valid(x) and not x.is_inside_tree():
				x.free()


func gx() -> Transform3D:
	## Onde o corpo e desenhado agora, entre um passo de fisica e outro.
	if not is_inside_tree():
		return core.transform
	return get_global_transform_interpolated() * core.transform


func rest_at(b: String) -> Vector3:
	return (A * skel.get_bone_global_rest(skel.find_bone(b))).origin


static func coat() -> ShaderMaterial:
	if "lua" not in Lib.mats:
		var m := ShaderMaterial.new()
		m.shader = load("res://shaders/lua.gdshader")
		m.set_shader_parameter("cor", load("res://assets/lua/cor.jpg"))
		m.set_shader_parameter("rel", load("res://assets/lua/normal.jpg"))
		m.set_shader_parameter("mapa", load("res://assets/lua/mapa.jpg"))
		Lib.mats.lua = m
	return Lib.mats.lua


static func halo() -> ArrayMesh:
	## Duas folhas cruzadas ao longo da lamina.
	if not halo_:
		var st := SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		for x: Vector3 in [Vector3(0.20, 0, 0), Vector3(0, 0.20, 0)]:
			for q in [[-1, 0], [1, 0], [1, 1], [-1, 0], [1, 1], [-1, 1]]:
				st.set_uv(Vector2(q[0] * 0.5 + 0.5, q[1]))
				st.add_vertex(x * q[0] + Vector3(0, 0, lerpf(0.16, BLADE + 0.12, q[1])))
		halo_ = st.commit()
	return halo_


static func halo_coat() -> ShaderMaterial:
	if "lua_a" not in Lib.mats:
		var m := ShaderMaterial.new()
		m.shader = load("res://shaders/aura_roxa.gdshader")
		m.set_shader_parameter("blot", load("res://assets/world/noise.png"))
		Lib.mats.lua_a = m
	return Lib.mats.lua_a


static func helm_coat() -> ShaderMaterial:
	if "lua_h" not in Lib.mats:
		var m := ShaderMaterial.new()
		m.shader = load("res://shaders/elmo.gdshader")
		m.set_shader_parameter("blot", load("res://assets/world/noise.png"))
		Lib.mats.lua_h = m
	return Lib.mats.lua_h


static func blade_coat() -> ShaderMaterial:
	## O mesmo ferro do Rei, com material proprio: o dele muda de brilho na luta.
	if "lua_e" not in Lib.mats:
		Lib.mats.lua_e = Lib.reign().duplicate()
		Lib.mats.lua_e.set_shader_parameter("heat", 0.0)
		Lib.mats.lua_e.set_shader_parameter("gloss", 0.8)
	return Lib.mats.lua_e


static func blood_coat() -> ShaderMaterial:
	if "lua_s" not in Lib.mats:
		var m := ShaderMaterial.new()
		m.shader = load("res://shaders/sangria.gdshader")
		m.set_shader_parameter("blot", load("res://assets/world/noise.png"))
		Lib.mats.lua_s = m
	return Lib.mats.lua_s


func load_clips() -> void:
	if clips:
		return
	var j: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://assets/lua/passos.json"))
	var ix := []
	for b in BONES:
		ix.append((j.bones as Array).find(b))
	for id: String in j.clips:
		var out := []
		for f: Dictionary in j.clips[id]:
			var a: Array[Quaternion] = []
			for i: int in ix:
				a.append(Quaternion(f.q[i * 4], f.q[i * 4 + 1], f.q[i * 4 + 2], f.q[i * 4 + 3]).normalized())
			out.append({q = a, h = Vector3(f.h[0], f.h[1], f.h[2])})
		clips[id] = out
		# A animacao flutua um pouco: mede a sola mais baixa do ciclo.
		var low := 9.0
		for f: Dictionary in out:
			for s in [[LTH, LSN, LFT], [RTH, RSN, RFT]]:
				var p: Vector3 = J[HIP] + f.h + f.q[HIP] * (J[s[0]] - J[HIP])
				p += f.q[s[0]] * (J[s[1]] - J[s[0]]) + f.q[s[1]] * (J[s[2]] - J[s[1]])
				low = minf(low, sole(p, f.q[s[2]]))
		lows[id] = low


func sole(ankle: Vector3, turn: Quaternion) -> float:
	## Ponto mais baixo da bota: salto ou bico.
	return minf((ankle + turn * Vector3(0, -L.ank, -0.03)).y, (ankle + turn * Vector3(0, -L.ank, 0.17)).y)


func space() -> Transform3D:
	return A.affine_inverse()


func slots() -> Dictionary:
	return WEAR_LUA


## Itens no corpo dela: osso, posicao na pose de repouso, rotacao e escala.
const WEAR_LUA := {
	# v41
	ferradura = [["Hips", Vector3(0.159, 1.013, 0.074), Vector3(4.0, 66.0, 8.0), 0.39]],
	guizo = [["Hips", Vector3(-0.232, 0.964, 0.011), Vector3(0.0, -92.9, -4.0), 0.48]],
	sino = [["Hips", Vector3(0.257, 0.980, -0.019), Vector3(0.0, 92.0, 6.0), 0.38]],
	ampulheta = [["Hips", Vector3(0.152, 1.017, 0.090), Vector3(0.0, 150.0, 4.0), 0.33]],
	grimorio = [["Hips", Vector3(-0.189, 0.935, -0.092), Vector3(4.0, 215.0, 6.0), 0.45]],
	aurora = [["Hips", Vector3(0.146, 1.009, 0.116), Vector3(0.0, 26.0, 0.0), 0.37]],
	elmo_vazio = [["Hips", Vector3(-0.174, 0.987, -0.090), Vector3(0.0, 200.0, 8.0), 0.47]],
	escama_alva = [["LeftArm", Vector3(0.287, 1.503, -0.012), Vector3(0.0, 78.0, 14.0), 0.51]],
	laco = [["LeftArm", Vector3(0.265, 1.389, 0.008), Vector3(0.0, 76.0, 14.0), 0.31]],
	trevo = [["Spine2", Vector3(0.145, 1.508, 0.123), Vector3(0.0, 18.0, 0.0), 0.24]],
	cronometro = [["Hips", Vector3(-0.079, 1.049, 0.108), Vector3(0.0, -18.0, 0.0), 0.32]],
	seringa = [["RightArm", Vector3(-0.257, 1.404, 0.008), Vector3(0.0, -80.0, 10.0), 0.33]],
	pomba = [["Spine2", Vector3(-0.133, 1.720, -0.020), Vector3(0.0, 40.0, 0.0), 0.38]],
	lua_partida = [["Spine2", Vector3(0.000, 1.540, 0.135), Vector3(-8.0, 0.0, 0.0), 0.48]],
	jura = [["Spine2", Vector3(0.020, 1.383, -0.175), Vector3(0.0, 180.0, -146.0), 2.07]],
	mochila = [["Spine2", Vector3(-0.003, 1.367, -0.212), Vector3(0.0, 180.0, 0.0), 1.06]],
	socorro = [["Hips", Vector3(-0.008, 1.050, -0.169), Vector3(0.0, 180.0, 0.0), 0.56]],
	# fim v41
	# v17
	sangue = [["LeftForeArm", Vector3(0.360, 1.256, 0.007), Vector3(14.0, 90.0, 26.0), 1.55]],
	furia = [["Head", Vector3(-0.045, 1.778, 0.010), Vector3(0.0, -98.5, -8.0), 0.56]],
	colar = [["Spine2", Vector3(0.000, 1.575, 0.126), Vector3(-8.0, 0.0, 0.0), 0.88]],
	fivela = [["Hips", Vector3(0.000, 1.140, 0.104), Vector3(0.0, 0.0, 0.0), 0.68]],
	golpe = [["Hips", Vector3(-0.013, 1.185, -0.111), Vector3(0.0, 180.0, 112.0), 0.85]],
	mira = [["RightUpLeg", Vector3(-0.177, 0.834, -0.003), Vector3(0.0, -95.7, -174.0), 0.66]],
	municao = [["LeftUpLeg", Vector3(0.137, 0.787, 0.063), Vector3(0.0, 24.2, -3.0), 0.55]],
	cometa = [["Hips", Vector3(0.147, 1.086, -0.095), Vector3(0.0, 149.0, 6.0), 0.52]],
	pavio = [["Hips", Vector3(-0.148, 1.084, -0.098), Vector3(0.0, -149.0, -6.0), 0.5]],
	ions = [["Spine1", Vector3(0.070, 1.354, -0.032), Vector3(0.0, 180.0, 0.0), 0.6]],
	carga = [["Spine1", Vector3(-0.040, 1.317, -0.055), Vector3(0.0, 180.0, 0.0), 0.7]],
	mutagenico_x = [["RightArm", Vector3(-0.249, 1.445, 0.008), Vector3(10.8, -73.3, -24.0), 0.45]],
	ampola = [["LeftArm", Vector3(0.249, 1.445, 0.008), Vector3(10.8, 73.3, 24.0), 0.5]],
	parasita = [["Hips", Vector3(0.232, 1.038, -0.011), Vector3(0.0, 92.9, 4.0), 0.5]],
	chave = [["Hips", Vector3(-0.215, 1.039, -0.006), Vector3(0.0, -92.9, -4.0), 0.5]],
	flauta = [["Spine2", Vector3(-0.003, 1.452, -0.127), Vector3(0.0, 180.0, -10.0), 0.85]],
	# fim v17
	fenda = [["RightUpLeg", Vector3(-0.215, 0.92, 0.04), Vector3(0, -90, 34), 0.60]],
	manual = [["Spine1", Vector3(-0.015, 1.30, -0.115), Vector3(0, 182, -6), 0.45]],
	racao = [["Hips", Vector3(0.13, 1.06, 0.09), Vector3(0, 35, 0), 0.42]],
	machado = [["Spine2", Vector3(0.05, 1.33, -0.145), Vector3(0, 180, 32), 1.1]],
	ceu = [["Spine2", Vector3(-0.11, 1.50, 0.115), Vector3(0, -15, 0), 0.34]],
	noite = [["Spine2", Vector3(0.02, 1.4, -0.15), Vector3(0, 180, 148), 1.9]],
	calice = [["Hips", Vector3(-0.15, 1.06, -0.05), Vector3(0, 215, 0), 0.5]],
	galinha = [["Spine2", Vector3(0.15, 1.72, -0.02), Vector3(0, -75, 0), 0.55]],
	cubo = [["Spine2", Vector3(-0.22, 1.74, -0.12), Vector3(0, 0, 0), 0.5]],
	lente = [["Head", Vector3(-0.035, 1.80, 0.085), Vector3(0, 0, 0), 0.62]],
	bateria = [["RightForeArm", Vector3(-0.375, 1.235, 0.03), Vector3(0, 40, 152), 0.6]],
	solado = [["LeftFoot", Vector3(0.20, 0.07, 0.03), Vector3(0, 8, 0), 0.8], ["RightFoot", Vector3(-0.20, 0.07, 0.03), Vector3(0, -8, 0), 0.8]],
	placa = [["Spine2", Vector3(0, 1.50, 0.125), Vector3(-4, 0, 0), 0.8]],
	musgo = [["LeftArm", Vector3(0.235, 1.60, -0.02), Vector3(-8, 21, -40), 0.6], ["RightArm", Vector3(-0.235, 1.60, -0.02), Vector3(-8, -21, 40), 0.55], ["Spine2", Vector3(0.05, 1.58, -0.12), Vector3(-59, -11, 12), 0.6]],
	espinho = [["LeftArm", Vector3(0.262, 1.52, 0.03), Vector3(-23, -17, -37), 0.8]],
	atlas = [["Hips", Vector3(0.0, 1.12, -0.13), Vector3(0, 180, 0), 0.62]],
	bolsa = [["Hips", Vector3(-0.165, 1.00, -0.10), Vector3(6, 205, 6), 0.50]],
	ima = [["Hips", Vector3(0.175, 1.10, 0.05), Vector3(5, 74, 25), 0.75]],
	bobina = [["Spine2", Vector3(0.10, 1.52, -0.12), Vector3(-14, -10, -15), 0.62]],
	asa = [["Spine2", Vector3(0.10, 1.50, -0.11), Vector3(1, 13, 11), 0.9], ["Spine2", Vector3(-0.10, 1.50, -0.11), Vector3(1, -13, -11), -0.9]],
	capsula = [["LeftUpLeg", Vector3(0.19, 0.90, 0.02), Vector3(10, 0, 5), 0.8], ["RightUpLeg", Vector3(-0.19, 0.90, 0.02), Vector3(10, 0, -5), 0.8]],
	sifao = [["Spine1", Vector3(0.0, 1.33, 0.115), Vector3(-4, 0, 0), 0.62]],
	nucleo = [["Spine2", Vector3(0, 1.42, -0.12), Vector3(2, 0, 0), 0.7]],
	relogio = [["LeftForeArm", Vector3(0.375, 1.20, 0.03), Vector3(0, 61, 24), 0.6]],
	fenix = [["Spine2", Vector3(0.0, 1.66, -0.09), Vector3(-24, 0, 0), 0.75]],
	coroa = [["Head", Vector3(0.0, 1.875, 0.0), Vector3(-5, 0, 0), 0.72]],
	veu = [["Spine2", Vector3(0, 1.64, 0.0), Vector3(-6, 0, 0), 0.82]],
	presa = [["Spine2", Vector3(0, 1.57, 0.10), Vector3(-10, 0, 0), 0.68]],
	dente = [["Hips", Vector3(-0.175, 1.10, 0.05), Vector3(4, -72, -14), 0.75]],
	brasa = [["Hips", Vector3(0.09, 1.13, 0.10), Vector3(0, 28, 0), 0.5]],
	escama = [["RightArm", Vector3(-0.262, 1.52, 0.0), Vector3(-13, -27, 60), 0.8]],
	gota = [["Spine2", Vector3(0.0, 1.44, 0.13), Vector3(-6, 0, 0), 0.5]],
}


# ------------------------------------------------------------------ Golpes

func play(id: String) -> void:
	act = id
	act_t = 0.0
	act_n += 1
	was_a = Vector3.INF


func calm_pose() -> Dictionary:
	## A pose para onde o corpo volta: solta, em guarda ou carregando a espada.
	var g: Dictionary
	if held:
		g = blend_(Danca.GUARDA, Danca.CARGA, w.move)
	else:
		g = Danca.SOLTA.duplicate()
		g.az = q.az
		g.el = q.el
		g.r.y += sin(clock * 1.5) * 0.004
	var b := sin(clock * 1.7)
	g.h += b * 0.004
	g.c.x += b * 0.012
	g.x += sin(clock * 0.55) * 0.010 * (1 - w.move)
	if held:
		g.el += b * 1.4
	return g


static func blend_(a: Dictionary, b: Dictionary, k: float) -> Dictionary:
	var o := a.duplicate()
	if k > 0.001:
		for n: String in o:
			o[n] = lerp(a[n], b[n], k)
	return o


func sample(d: float) -> void:
	if act:
		if own.n != act_n:
			own.n = act_n
			q.s = 0.0
			if w.hold < 0.5 and act != "raio":
				# Tirando das costas: a lamina ja sai por cima do ombro.
				q.az = -60.0
				q.el = 120.0
			woven = Danca.weave(act, q, Danca.GUARDA if act != "guarda" else calm_pose())
		q = Golpes.at(woven, act_t)
		return
	q.s = wrapf(q.s, -PI, PI)
	q.j = 0.0
	q = blend_(q, calm_pose(), 1 - exp(-9.0 * d))


# ------------------------------------------------------------------ Pose

func step_w(k: String, to: float, rate: float, d: float) -> void:
	w[k] = lerpf(w[k], to, 1 - exp(-rate * d))


func solve(d: float) -> void:
	clock += d
	var sp := Vector2(vel.x, vel.z).length()
	step_w("move", smoothstep(0.35, 1.8, sp) if ground and act in ["", "guarda", "raio"] else 0.0, 26 if act else 12, d)
	step_w("air", 0.0 if ground else 1.0, 14, d)
	step_w("up", 1.0 if vel.y > 0 else 0.0, 7, d)
	step_w("hold", 1.0 if held or act not in ["", "guarda", "raio"] else 0.0, 24 if act else 13, d)
	w.land = maxf(w.land - d * 3.2, 0)
	sample(d)
	var arms := maxf(maxf(w.hold, 1 - w.move), w.air)
	if act:
		arms = 1.0
	step_w("arm", arms, 16, d)
	var g := q
	if gest_k > 0.005 and not act and not held:
		g = blend_(q, idle(q), gest_k * (1 - w.move) * (1 - w.air))
	if pose.brake > 0.004:
		# Freada: pe da frente cravado, quadril baixo, bracos abertos.
		var b_: Dictionary = g.duplicate()
		b_.merge({h = 0.84, f = -0.10, p = Vector3(-0.06, 0.20 * pose.brake_s, 0), c = Vector3(-0.16, 0.14 * pose.brake_s, 0), n = Vector3(0.14, -0.20 * pose.brake_s, 0), fl = 0.42 if pose.brake_s > 0 else -0.30, fr = -0.30 if pose.brake_s > 0 else 0.42}, true)
		if not held:
			b_.merge({r = Vector3(-0.34, -0.30, 0.24), l = Vector3(0.36, -0.28, 0.20), e = Vector3(-0.8, -0.3, -0.5), m = Vector3(0.8, -0.3, -0.5)}, true)
		g = blend_(g, b_, pose.brake)
	if scene_k > 0.002 and scene:
		g = blend_(g, scene, scene_k)
	core.rotation.y = g.s
	core.position.y = g.j
	step_gait(d, sp)
	var clip := gait_pose(d, sp)
	form(d, g, clip)
	write()
	place_sword(d)
	place_helm(d)
	smoke_.visible = not pent
	if not pent:
		smoke_.step(d, head_xf(), get_parent_velocity(), maxf(fade, blaze), mane)
	eyes(d)
	streak(d)
	was_a = blade_a
	was_b = blade_b
	var gb := gx() * hand_xf(RHA)
	blade_a = gb.origin
	blade_b = gb.origin + (gx().basis * (own.bd as Vector3)).normalized() * BLADE


func get_parent_velocity() -> Vector3:
	return drift


func idle(a: Dictionary) -> Dictionary:
	## Gestos de quem esta parada.
	var g := a.duplicate()
	var t := gest_t
	match gest:
		"lua":
			# Olha para o ceu e estende a mao, como quem quer pegar a lua.
			g.n = Vector3(-0.50, 0.12, 0)
			g.c = Vector3(-0.12, 0.10, 0)
			g.l = Vector3(0.10, 0.30, 0.42) + Vector3(0, sin(t * 1.8) * 0.015, 0)
			g.m = Vector3(0.7, -0.7, 0.0)
		"punho":
			g.r = Vector3(-0.02, -0.18, 0.40)
			g.e = Vector3(-0.7, -0.7, -0.1)
			g.n = Vector3(0.34, -0.12, 0)
			g.c = Vector3(0.06, 0.12, 0)
		"ombros":
			var s := sin(t * 2.6)
			g.c = Vector3(-0.06, s * 0.16, s * 0.07)
			g.n = Vector3(-0.08, -s * 0.30, s * 0.16)
			g.r = Vector3(-0.20, -0.52, -0.06)
			g.l = Vector3(0.20, -0.52, -0.06)
		"peso":
			g.x = -0.045
			g.p = Vector3(0.0, -0.16, -0.05)
			g.c = Vector3(0.02, 0.14, 0.05)
			g.n = Vector3(0.10, 0.5 * sin(t * 1.1), 0)
			g.l = Vector3(0.05, -0.38, 0.05)
			g.m = Vector3(1.0, 0.1, -0.4)
	return g


func step_gait(d: float, sp: float) -> void:
	# Ciclo do passo e para que lado as pernas apontam.
	var run := smoothstep(2.4, 4.6, sp)
	var long: float = lerpf(GAIT.anda[0], lerpf(GAIT.corre[0], GAIT.dispara[0], fast), run)
	var way := atan2(vel.x, vel.z) if sp > 0.5 else 0.0
	var rear := absf(way) > 1.92
	if rear:
		way = wrapf(way + PI, -PI, PI)
	w.way = lerp_angle(w.way, way, 1 - exp(-12 * d))
	w.back = move_toward(w.back, 1.0 if rear else 0.0, d * 7)
	if ground:
		phase = fposmod(phase + sp * d / long * (-1.0 if w.back > 0.5 else 1.0), 1.0)


func frame(id: String, u: float, i: int) -> Quaternion:
	var c: Array = clips[id]
	var x := fposmod(u, 1.0) * c.size()
	var a := int(x) % c.size()
	return (c[a].q[i] as Quaternion).slerp(c[(a + 1) % c.size()].q[i], x - int(x))


func hip_of(id: String, u: float) -> Vector3:
	var c: Array = clips[id]
	var x := fposmod(u, 1.0) * c.size()
	var a := int(x) % c.size()
	return (c[a].h as Vector3).lerp(c[(a + 1) % c.size()].h, x - int(x)) - Vector3.UP * lows[id]


func gait_pose(_d: float, sp: float) -> Dictionary:
	## Mistura das tres animacoes, todas no mesmo instante do passo.
	var run := smoothstep(2.4, 4.6, sp)
	var parts := []
	if run < 0.999:
		parts.append(["anda", 1 - run])
	if run > 0.001 and fast < 0.999:
		parts.append(["corre", run * (1 - fast)])
	if run > 0.001 and fast > 0.001:
		parts.append(["dispara", run * fast])
	var out: Array[Quaternion] = []
	var hip := Vector3.ZERO
	var sum := 0.0
	for p in parts:
		var u: float = phase + GAIT[p[0]][1]
		var k: float = p[1]
		sum += k
		hip = hip.lerp(hip_of(p[0], u), k / sum)
		for i in BONES.size():
			var f := frame(p[0], u, i)
			if out.size() <= i:
				out.append(f)
			else:
				out[i] = out[i].slerp(f, k / sum)
	# Passos: o pe tocou quando a sola desce ate o chao.
	if ground and w.move > 0.5:
		for s in 2:
			var u := fposmod(phase + 0.5 * s, 1.0)
			var down := u < 0.45
			if down and not on[s]:
				var f := gx() * Vector3(0.09 if s == 0 else -0.09, 0, 0.2)
				stepped.emit(f, sp)
			on[s] = down
	return {q = out, h = hip}


func form(d: float, g: Dictionary, clip: Dictionary) -> void:
	var c: Array[Quaternion] = clip.q
	var m: float = w.move
	var arm: float = w.arm
	var turn := Quaternion(Vector3.UP, clampf(w.way, -1.2, 1.2))
	var sp := Vector2(vel.x, vel.z).length()
	# Tronco proprio, em cima do passo.
	var pel := Quaternion.from_euler(g.p)
	var chest := pel * Quaternion.from_euler(g.c as Vector3 + Vector3(lean_v.y - up_look * (0.22 if act else 0.0) - pose.flinch * 0.22, 0, -lean_v.x))
	var fall_x: float = 0.10 * w.air
	if absf(pose.swivel) > 0.004:
		chest = Quaternion(Vector3.UP, pose.swivel * 0.42) * chest
	pel = pel * Quaternion.from_euler(Vector3(fall_x + 0.35 * w.land, 0, 0))
	chest = chest * Quaternion.from_euler(Vector3(0.10 * w.air + 0.30 * w.land, 0, 0))
	var twist := (c[S2] * c[HIP].inverse())
	var cp := turn * c[HIP]
	var cc := Quaternion(Vector3.UP, pose.swivel * 0.40) * (turn.slerp(Quaternion.IDENTITY, 0.75)) * twist * Quaternion.from_euler(Vector3(lean_v.y * 0.6 + 0.07 * fast, 0, -lean_v.x)) * c[HIP]
	var soft := Quaternion.IDENTITY.slerp(twist, 0.45)
	var pelvis := pel.slerp(cp, m)
	var chest_f := (soft.slerp(Quaternion.IDENTITY, 1 - m) * chest).slerp(cc, m * (1 - arm))
	# Quadril.
	var hh: float = L.ank + (g.h - 0.075) * (L.th + L.sn) / 0.93
	var center := Vector3(g.x, hh - 0.34 * w.land * (1 - m) + pose.dip * -0.5, g.f)
	var from := J[LTH].lerp(J[RTH], 0.5)
	var move_c: Vector3 = J[HIP] + clip.h + cp * (from - J[HIP])
	move_c.y -= 0.10 * w.land
	if held or act:
		move_c.y -= 0.03
	var tilt := get_fl_fr(d, g)
	# O quadril desce se algum pe estiver longe demais.
	if m < 0.98 and w.air < 0.5:
		for f: Vector3 in tilt:
			var flat := Vector2(f.x - center.x, f.z - center.z).length() - 0.07
			center.y = minf(center.y, f.y + L.ank + sqrt(maxf(pow((L.th + L.sn) * 0.99, 2) - flat * flat, 0.05)) + 0.02)
	center = center.lerp(move_c, m)
	D[HIP] = pelvis
	P[HIP] = center + pelvis * (J[HIP] - from)
	D[S0] = pelvis.slerp(chest_f, 0.35)
	D[S1] = pelvis.slerp(chest_f, 0.72)
	D[S2] = chest_f
	for i in [S0, S1, S2]:
		P[i] = at_(i)
	# Cabeca: segue a mira, sem quebrar o pescoco.
	var head := chest_f * Quaternion.from_euler(g.n)
	head = head.slerp(turn * c[HEAD] if absf(w.way) < 0.4 else head, m * (1 - arm) * 0.6)
	head = Quaternion(Vector3.UP, pose.swivel * 0.45) * head
	P[NECK] = at_(NECK)
	var want := Vector2.ZERO
	if aim_at != Vector3.INF:
		var to := gx().affine_inverse() * aim_at - (P[S2] + Vector3.UP * 0.4)
		to = head.inverse() * to
		want = Vector2(clampf(-atan2(to.y, Vector2(to.x, to.z).length()), -0.55, 0.6), clampf(atan2(to.x, to.z), -1.0, 1.0))
	own.look = (own.look as Vector2).lerp(want, 1 - exp(-10 * d))
	head = head * Quaternion.from_euler(Vector3(own.look.x - pose.gaze * 0.9, own.look.y, 0))
	D[NECK] = chest_f.slerp(head, 0.45)
	D[HEAD] = head
	P[HEAD] = at_(HEAD)
	arms_(d, g, c, arm, chest_f, twist, turn)
	legs_(g, c, m, turn, tilt)
	for i in 2:
		digits[i].curl = lerpf(digits[i].curl, [1.0 if g.two > 0.5 and w.hold > 0.5 else (0.0 if g.ray > 0.3 else lerpf(0.30, pose.fist, pose.touch)), 1.0 if w.hold > 0.3 else (0.9 if gest == "punho" and gest_k > 0.5 and sin(gest_t * 3) > -0.2 else 0.30)][i], 1 - exp(-20 * d))
	own.sp = sp


func at_(i: int) -> Vector3:
	var p: int = DAD[i]
	return P[p] + D[p] * (J[i] - J[p])


static func frame_(dir: Vector3, pole: Vector3) -> Basis:
	var z := pole - dir * pole.dot(dir)
	if z.length_squared() < 0.0001:
		z = dir.cross(Vector3.RIGHT) if absf(dir.x) < 0.9 else dir.cross(Vector3.UP)
	z = z.normalized()
	return Basis(dir.cross(z), dir, z)


func bend(a: int, b: int, c: int, from: Vector3, to: Vector3, pole: Vector3, rest_pole: Vector3) -> Array:
	## Dois ossos de "from" ate "to": devolve os dois giros e onde a ponta chegou.
	var l1 := J[a].distance_to(J[b])
	var l2 := J[b].distance_to(J[c])
	var v := to - from
	var n := clampf(v.length(), 0.10, (l1 + l2) * 0.998)
	var dir := v.normalized() if v.length() > 0.001 else Vector3.DOWN
	var f := frame_(dir, pole)
	var k := clampf((l1 * l1 + n * n - l2 * l2) / (2 * l1 * n), -1, 1)
	var e := from + dir * l1 * k + f.z * l1 * sqrt(maxf(1 - k * k, 0))
	var end := from + dir * n
	var qa := frame_((e - from).normalized(), f.z) * frame_((J[b] - J[a]).normalized(), rest_pole).inverse()
	var qb := frame_((end - e).normalized(), f.z) * frame_((J[c] - J[b]).normalized(), rest_pole).inverse()
	return [qa.get_rotation_quaternion(), qb.get_rotation_quaternion(), end]


func palm_turn(side: int, thumb: Vector3, fingers: Vector3) -> Quaternion:
	## Giro da mao para o polegar e os dedos apontarem assim.
	var h := digits[side]
	thumb = thumb.normalized()
	fingers = (fingers - thumb * fingers.dot(thumb)).normalized()
	var to := Basis(thumb, fingers, thumb.cross(fingers))
	var was := Basis(h.t, h.f, (h.t as Vector3).cross(h.f))
	return (to * was.inverse()).get_rotation_quaternion()


const PALM := Vector2(0.088, 0.030)      # do pulso ao meio do cabo: pelos dedos e pela palma


func grip_from(side: int, turn: Quaternion) -> Vector3:
	return turn * (digits[side].f as Vector3) * PALM.x + turn * (digits[side].p as Vector3) * PALM.y


func arms_(_d: float, g: Dictionary, c: Array[Quaternion], arm: float, chest: Quaternion, twist: Quaternion, turn: Quaternion) -> void:
	for s in [[LSH, LUP, g.l], [RSH, RUP, g.r]]:
		# O ombro sobe um pouco quando o braco sobe.
		var up_ := clampf((s[2] as Vector3).y + 0.15, 0, 0.6) * 0.55
		var fw := clampf((s[2] as Vector3).z - 0.25, 0, 0.35) * 0.5
		var side := 1.0 if s[0] == LSH else -1.0
		P[s[0]] = at_(s[0])
		D[s[0]] = (chest * Quaternion.from_euler(Vector3(0, -(fw + 0.10 * slump) * side, (up_ - 0.30 * slump) * side))).slerp(chest, 1 - arm)
		P[s[1]] = at_(s[1])
	var sl := P[LUP]
	var sr := P[RUP]
	var hr: Vector3 = sr + (g.r as Vector3) * REACH
	var hl: Vector3 = sl + (g.l as Vector3) * REACH
	var bd := Golpes.ray(g.az, g.el)
	if act and act not in ["guarda", "abre", "raio", "mergulho", "crava", "adeus"] and up_look != 0.0:
		# O golpe acompanha a mira para cima e para baixo.
		var tl := Quaternion(Vector3.RIGHT, -up_look * 0.55 * smoothstep(-0.2, 0.7, bd.z))
		bd = tl * bd
		hr = sr + tl * (hr - sr)
	var two: float = g.two * w.hold
	# Mao direita.
	var res := []
	for i in 8:
		res = right_hand(sr, hr, bd, g)
		if two < 0.01:
			break
		var need: Vector3 = left_goal(sl, own.grip - own.bd * 0.15, own.bd)
		var over: float = need.distance_to(sl) - (L.ua + L.fa) * 0.985
		if over <= 0.004:
			break
		hr += (sl - need).normalized() * over * 0.8
	set_arm(RSH, RUP, RFO, RHA, res, c, arm, twist, turn)
	# Mao esquerda: solta, no cabo ou espalmada para o alvo.
	var pole: Vector3 = g.m
	var lt: Quaternion
	if two > 0.01:
		hl = hl.lerp(left_goal(sl, own.grip - own.bd * 0.15, own.bd), two)
	var tl2 := Vector3.FORWARD
	if g.ray > 0.01 and aim_at != Vector3.INF:
		tl2 = (gx().affine_inverse() * aim_at - sl).normalized()
		hl = hl.lerp(sl + (tl2 + Vector3(0, 0.10, 0)).normalized() * (L.ua + L.fa) * 0.97, g.ray)
		pole = pole.lerp(Vector3(0.6, -0.8, 0), g.ray)
	var there: Vector3 = Vector3.FORWARD
	if pose.touch > 0.01:
		# Cena final: a ponta dos dedos chega devagar no portal.
		var home := gx().affine_inverse()
		there = (home.basis * pose.touch_dir).normalized()
		hl = hl.lerp(home * pose.touch_at - there * 0.19, pose.touch)
		pole = pole.lerp(Vector3(0.75, -0.9, -0.1), pose.touch)
	var r2 := bend(LUP, LFO, LHA, sl, hl, pole, Vector3.BACK * -1)
	lt = r2[1]
	if two > 0.01:
		var z: Vector3 = own.grip - own.bd * 0.15 - (r2[2] as Vector3)
		lt = lt.slerp(palm_turn(0, own.bd, z), two)
	if g.ray > 0.01:
		var up2 := (Vector3.UP - tl2 * tl2.y).normalized()
		lt = lt.slerp(palm_turn(0, tl2.cross(up2), (up2 + tl2 * 0.25).normalized()), g.ray)
	if pose.touch > 0.01:
		lt = lt.slerp(palm_turn(0, Vector3(lerpf(-1, 1, pose.cup), 0.35 + 0.6 * sin(pose.cup * PI), 0), there + Vector3.UP * 0.15), pose.touch)
	r2.append(lt)
	set_arm(LSH, LUP, LFO, LHA, r2, c, arm, twist, turn)


func right_hand(sr: Vector3, hr: Vector3, bd: Vector3, g: Dictionary) -> Array:
	## Braco direito e rumo final da lamina: a ponta nunca entra fundo no chao, a nao ser quando ela crava.
	var r := bend(RUP, RFO, RHA, sr, hr, g.e, Vector3.FORWARD)
	var wr: Vector3 = r[2]
	if g.el > -50 and act not in ["mergulho", "crava", "abre", "adeus"]:
		var least := clampf(-(wr.y + g.j - 0.05) / BLADE, -0.97, 0.3)
		var flat := Vector3(bd.x, 0, bd.z)
		if flat.length() > 0.02:
			var y := maxf(lerpf(bd.y, least, clampf(g.low, 0, 1)), least)
			bd = flat.normalized() * sqrt(1 - y * y) + Vector3.UP * y
	var fz := ((r[1] as Quaternion) * (J[RHA] - J[RFO])).normalized()
	var z := fz - bd * fz.dot(bd)
	var keep: Vector3 = (own.z as Vector3) - bd * (own.z as Vector3).dot(bd)
	z = (z + keep.normalized() * 0.22 if keep.length() > 0.01 else z).normalized()
	own.z = z
	own.bd = bd
	var turn := (r[1] as Quaternion)
	if w.hold > 0.01:
		turn = turn.slerp(palm_turn(1, bd, z), w.hold)
	own.grip = wr + grip_from(1, palm_turn(1, bd, z))
	r.append(turn)
	return r


func left_goal(sl: Vector3, at: Vector3, bd: Vector3) -> Vector3:
	## Onde fica o pulso esquerdo para a palma fechar no cabo em "at".
	var z := at - sl + Vector3(0.10, 0.12, 0)
	return at - grip_from(0, palm_turn(0, bd, z))


func set_arm(sh: int, up_: int, fo: int, ha: int, r: Array, c: Array[Quaternion], arm: float, twist: Quaternion, turn: Quaternion) -> void:
	var k := 1 - arm
	# O braco da corrida e refeito sobre o tronco de agora.
	var fix := (D[S2] * (twist * c[HIP]).inverse()) if k > 0.001 else Quaternion.IDENTITY
	D[sh] = D[sh].slerp(fix * c[sh], k)
	P[up_] = at_(up_)
	D[up_] = (r[0] as Quaternion).slerp(fix * c[up_], k)
	P[fo] = at_(fo)
	D[fo] = (r[1] as Quaternion).slerp(fix * c[fo], k)
	P[ha] = at_(ha)
	D[ha] = (r[3] as Quaternion).slerp(fix * c[ha], k)


# ------------------------------------------------------------------ Pernas

func floor_y(p: Vector3) -> float:
	return floor_at.call(p) if floor_at.is_valid() else (World.me.h(p.x, p.z) if World.me else 0.0)


func want_foot(x: float, g: Dictionary) -> Vector3:
	## Onde o pe quer ficar, no mundo.
	var fwd: float = g.fl if x > 0 else g.fr
	var side: float = x * g.wide
	if g.both > 0:
		fwd = lerpf(fwd, -0.40, g.both)
	var p := gx() * Vector3(side, 0, fwd)
	p.y = floor_y(p)
	return p


func get_fl_fr(d: float, g: Dictionary) -> Array:
	## Pes plantados no mundo: so saem do lugar com um passo. Devolve os dois no espaco do corpo.
	var out := []
	var inv := gx().affine_inverse() if is_inside_tree() else Transform3D()
	var base := get_global_transform_interpolated().origin if is_inside_tree() else Vector3.ZERO
	var go := get_global_transform_interpolated().basis.orthonormalized() * Vector3(vel.x, 0, vel.z) if is_inside_tree() else Vector3.ZERO
	var slide := go.length()
	for i in 2:
		var f := feet[i]
		var o := feet[1 - i]
		var want := want_foot(f.x, g) if is_inside_tree() else Vector3(f.x * g.wide, 0, 0)
		if f.p == Vector3.INF or w.move > 0.6 or act and slide > 13 or w.air > 0.3 or (f.p as Vector3).distance_to(want) > 1.6 or g.j > 0.05:
			f.p = want + Vector3.UP * g.j
			f.t = 1.0
		elif f.t < 1:
			f.t = minf(f.t + d / f.dur, 1)
			f.b = (f.b as Vector3).lerp(want + go * 0.05, 0.4)
			f.p = (f.a as Vector3).lerp(f.b, smoothstep(0, 1, f.t)) + Vector3.UP * sin(f.t * PI) * clampf((f.a as Vector3).distance_to(f.b) * 0.3, 0.02, 0.12)
			if f.t >= 1 and act == "" and (f.a as Vector3).distance_to(f.b) > 0.14:
				stepped.emit(f.p, 1.0)
		else:
			f.p.y = lerpf(f.p.y, want.y, 1 - exp(-16 * d))      # o pe plantado nunca fica no ar
			var off := Vector2(f.p.x - want.x, f.p.z - want.z).length()
			if off > (0.10 if act else 0.15) and (o.t >= 1 or off > (0.34 if act else 0.6)):
				f.a = f.p
				f.b = want
				f.t = 0.0
				f.dur = 0.11 if act else 0.24
		var p: Vector3 = inv * (f.p as Vector3)
		p.y = clampf(p.y, -0.35, 0.45 + g.j) if absf(base.y) < 1e6 else 0.0
		out.append(p)
	return out


func legs_(g: Dictionary, c: Array[Quaternion], m: float, turn: Quaternion, f: Array) -> void:
	for s in [[LTH, LSN, LFT, 1.0, 0], [RTH, RSN, RFT, -1.0, 1]]:
		var x: float = s[3]
		P[s[0]] = at_(s[0])
		var foot: Vector3 = f[s[4]]
		var goal := foot + Vector3(0, L.ank, 0)
		var ft := Quaternion(Vector3.UP, x * 0.16 + (0.12 if x > 0 else -0.35) * (1.0 if held or act else 0.0) * (0.6 if x > 0 else 1.0))
		var pole := Vector3(x * 0.16, 0.1, 1)
		var fst: Dictionary = feet[s[4]]
		if fst.t < 1:
			ft = ft * Quaternion(Vector3.RIGHT, sin(fst.t * PI) * 0.35)
		if g.both > 0:
			goal = goal.lerp(foot + Vector3(0, 0.12, -0.06), g.both)
			pole = pole.lerp(Vector3(x * 0.15, -1.0, 0.75), g.both)
			ft = ft.slerp(Quaternion(Vector3.RIGHT, 1.35), g.both)
		if w.air > 0.01:
			# No ar: uma perna recolhe, a outra pende; caindo, as duas procuram o chao.
			var hang: Vector3 = (Vector3(x * 0.09, -0.60, 0.26) if x > 0 else Vector3(x * 0.10, -0.78, -0.22)).lerp(Vector3(x * 0.12, -0.84, 0.16) if x > 0 else Vector3(x * 0.12, -0.70, -0.18), 1 - w.up)
			if act == "mergulho":
				hang = Vector3(x * 0.11, -0.62, -0.10 if x > 0 else -0.34)
			goal = goal.lerp(P[HIP] + D[HIP] * Vector3(0, -0.12, 0) + hang, w.air)
			ft = ft.slerp(Quaternion(Vector3.RIGHT, 0.55), w.air)
		var r := bend(s[0], s[1], s[2], P[s[0]], goal, pole, Vector3.BACK)
		D[s[0]] = (r[0] as Quaternion).slerp(turn * c[s[0]], m)
		P[s[1]] = at_(s[1])
		D[s[1]] = (r[1] as Quaternion).slerp(turn * c[s[1]], m)
		P[s[2]] = at_(s[2])
		D[s[2]] = ft.slerp(turn * c[s[2]], m)


# ------------------------------------------------------------------ Escreve no esqueleto

func write() -> void:
	var inv := A.affine_inverse()
	var wb: Array[Basis] = []
	for i in BONES.size():
		wb.append(Basis(D[i]) * R[i])
	for i in BONES.size():
		if i == HIP:
			var up_ := skel.get_bone_parent(id_[0])
			var par := skel.get_bone_global_rest(up_) if up_ >= 0 else Transform3D()
			var t := par.affine_inverse() * inv * Transform3D(wb[0], P[0])
			skel.set_bone_pose_position(id_[0], t.origin)
			skel.set_bone_pose_rotation(id_[0], t.basis.get_rotation_quaternion())
		else:
			skel.set_bone_pose_rotation(id_[i], (wb[DAD[i]].inverse() * wb[i]).get_rotation_quaternion())
	for side in 2:
		var h := digits[side]
		var last := wb[h.hand]
		for f: Array in h.list:
			if f[2] == 0:
				last = wb[h.hand]
			var a: float = [1.15, 2.35, 3.0][f[2]] * h.curl
			var ax: Vector3 = h.ax
			if f[3]:
				ax = (h.f as Vector3) * (1.0 if side == 0 else -1.0) + ax * 0.5
				a = [0.35, 0.8, 1.25][f[2]] * h.curl
			var now: Basis = Basis(D[h.hand]) * Basis(ax.normalized(), a) * (f[1] as Basis)
			skel.set_bone_pose_rotation(f[0], (last.inverse() * now).get_rotation_quaternion())
			last = now


func hand_xf(i: int) -> Transform3D:
	return Transform3D(Basis(D[i]), P[i])


func head_xf() -> Transform3D:
	## Centro da cabeca, no mundo.
	return gx() * Transform3D(Basis(D[HEAD]), P[HEAD] + D[HEAD] * (Vector3(0, 1.805, 0.005) - J[HEAD]))


func place_helm(d: float) -> void:
	## Capacete preso no osso da cabeca; a crina de fogo sai do bocal dele.
	var x := Transform3D(Basis(D[HEAD]), P[HEAD] - D[HEAD] * J[HEAD])
	helm.transform = x
	helm.set_instance_shader_parameter("melt", fade)
	helm.set_instance_shader_parameter("cry", cry)
	mane.visible = fade < 0.98 and is_inside_tree()
	mane.set_instance_shader_parameter("fade", fade)
	if mane.visible and d > 0:
		var g := gx()
		mane.short_ = move_toward(mane.short_, 0.34 if pent else 1.0, d * 1.6)
		mane.step(d, g * x, g.basis.z.normalized(), g * P[HIP], get_parent_velocity())


func palm_at() -> Vector3:
	## Palma esquerda, no mundo: de onde sai o raio.
	return gx() * (P[LHA] + D[LHA] * ((digits[0].f as Vector3) * 0.09 + (digits[0].p as Vector3) * 0.10))


func cradle() -> Vector3:
	## Onde uma pedra pequena descansa na palma esquerda.
	return gx() * (P[LHA] + D[LHA] * ((digits[0].f as Vector3) * 0.095 + (digits[0].p as Vector3) * 0.055))


func tip_at() -> Vector3:
	## Ponta do indicador esquerdo, para a cena final.
	return gx() * (P[LHA] + D[LHA] * ((digits[0].f as Vector3) * 0.19))


func foot_at(side: String) -> Vector3:
	return gx() * P[LFT if side == "L" else RFT]


# ------------------------------------------------------------------ Espada

func back_xf() -> Transform3D:
	var y := Basis(D[S2])
	var bd := BACK_DIR.normalized()
	var x := Vector3.FORWARD
	x = (x - bd * x.dot(bd)).normalized()
	return Transform3D(y * Basis(x, bd.cross(x), bd), P[S2] + D[S2] * (BACK_AT - J[S2]))


func hand_sword() -> Transform3D:
	var bd: Vector3 = own.bd
	var hz: Vector3 = own.z
	return Transform3D(Basis(hz.cross(bd), hz, bd), own.grip)


func place_sword(d: float) -> void:
	var k: float = w.hold
	if act == "guarda":
		k = 1 - smoothstep(0.46, 0.74, act_t)
	elif act and act not in ["adeus", "raio"]:
		k = maxf(k, smoothstep(0.0, 0.16, act_t))
	var a := back_xf()
	var b := hand_sword()
	var e := smoothstep(0, 1, k)
	sword.transform = Transform3D(Basis(a.basis.get_rotation_quaternion().slerp(b.basis.get_rotation_quaternion(), e)), a.origin.lerp(b.origin, e) + Vector3(-0.15, 0.35, 0) * sin(e * PI))
	# A lamina de sangue: a mesma espada, no tamanho que ela tinha na mao do Rei.
	ghost_k = clampf(ghost_k, 0, 1)
	ghost.visible = ghost_k > 0.01
	if ghost.visible:
		var g := b
		var s := lerpf(1.0, Rei.S, smoothstep(0, 1, ghost_k))
		g.basis = g.basis.scaled_local(Vector3(s * 0.9, s * 0.9, s))
		ghost.transform = g
		ghost.set_instance_shader_parameter("force", ghost_k)
	sword.set_instance_shader_parameter("melt", fade)
	sword.set_instance_shader_parameter("gore", gore)
	aura.visible = charged > 0.01 and fade < 0.05
	aura.set_instance_shader_parameter("power", charged * lerpf(0.55, 1.35, k))
	if charged > 0.5 and k > 0.5 and is_inside_tree() and randf() < d * 22:
		Fx.sparks(gx() * sword.transform * Vector3(0, 0, randf_range(0.4, BLADE)), Violeta.ROXO, 1, 0.8, 0.035, 0.7, Vector3.UP, 60, 3)
	if d < 0:
		return


func streak(d: float) -> void:
	var win: Array = Danca.CUT.get(act, [9, 0])
	if act_t > win[0] - 0.05 and act_t < win[1] and act != "crava" and is_inside_tree():
		var g := gx() * sword.transform
		var far := BLADE * lerpf(1.0, Rei.S, smoothstep(0, 1, ghost_k))
		scar.push_front([g * Vector3(0, 0, far * lerpf(0.30, 0.16, charged)), g * Vector3(0, 0, far * (1 + 0.10 * charged)), 0.0])
	for x in scar:
		x[2] += d
	while scar.size() and scar[-1][2] > (0.17 + 0.10 * charged):
		scar.pop_back()
	scar_m.clear_surfaces()
	if scar.size() < 2:
		return
	scar_m.surface_begin(Mesh.PRIMITIVE_TRIANGLE_STRIP)
	for i in scar.size():
		# Quatro pontos por quadro: o arco fica redondo mesmo com a lamina muito rapida.
		var here: Array = scar[i]
		var next: Array = scar[mini(i + 1, scar.size() - 1)]
		var a0: Array = scar[maxi(i - 1, 0)]
		var a3: Array = scar[mini(i + 2, scar.size() - 1)]
		for k in 4:
			var u := k / 4.0
			var x := lerpf(here[2], next[2], u) / (0.17 + 0.10 * charged)
			scar_m.surface_set_uv(Vector2(x, 0))
			scar_m.surface_add_vertex((here[0] as Vector3).cubic_interpolate(next[0], a0[0], a3[0], u))
			scar_m.surface_set_uv(Vector2(x, 1))
			scar_m.surface_add_vertex((here[1] as Vector3).cubic_interpolate(next[1], a0[1], a3[1], u))
	scar_m.surface_end()


# ------------------------------------------------------------------ Rosto

func eyes(d: float) -> void:
	## No dominio os olhos se abrem e choram sangue, como os do Rei.
	skin.set_instance_shader_parameter("cry", cry)
	skin.set_instance_shader_parameter("melt", fade)
	tear_t -= d
	if cry < 0.6 or tear_t > 0 or not is_inside_tree() or fade > 0:
		return
	tear_t = 0.05
	var h := head_xf()
	for x in [-1.0, 1.0]:
		var p := h * Vector3(x * 0.034, -0.010, 0.098)
		Fx.sparks(p, Color(0.85, 0.02, 0.03), 1, 0.25, 0.018, 0.7, Vector3.DOWN, 20, -8)


func flash(v: float) -> void:
	for m in skins:
		if is_instance_valid(m):
			m.set_instance_shader_parameter("flash", v)


func shed(_vel: Vector3, _world: Node) -> void:
	pass


func _process(_d: float) -> void:
	pass

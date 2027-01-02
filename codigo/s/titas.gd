class_name Titas
extends Node3D
## A parte viva das construcoes gigantes: metal de verdade, lava que corre e queima, chamas, janelas acesas,
## o olho que segue quem passa e o relogio que anda com o dia.

const PASTA := "world/titas40/"
static var info := {}
static var todas: Array[Titas] = []      # as do mundo de agora, para saber onde queima
var id := ""
var dados := {}
var quente: Array = []                   # capsulas que queimam, ja no mundo: [a, b, raio]
var longe := 0.0                         # raio da construcao
var t := 0.0
var horas: Array[Node3D] = []
var minutos: Array[Node3D] = []
var pendulo: Node3D
var globo: Node3D
var cima: Node3D
var baixo: Node3D
var pisca := 3.0
var fecha := 0.0                         # 0 aberto, 1 fechado
var mira := Vector3.ZERO
var fogos: Array[OmniLight3D] = []


static func tem(quem: String) -> bool:
	if info.is_empty():
		info = JSON.parse_string(FileAccess.get_file_as_string("res://assets/world/titas40.json"))
		# As construcoes do Reino moram em outra pasta.
		if FileAccess.file_exists("res://assets/world/reino41/reino41.json"):
			var j: Variant = JSON.parse_string(FileAccess.get_file_as_string("res://assets/world/reino41/reino41.json"))
			if j is Dictionary:
				for q: String in j:
					if ResourceLoader.exists("res://assets/world/reino41/%s.glb" % q):
						info[q] = j[q]
						info[q].pasta = "world/reino41/"
	return quem in info


static func nome(peca: String) -> String:
	## Nome da galeria ("colonia/predio0") para o nome da construcao nova ("col_predio").
	var n := peca.get_slice("/", 1)
	return "col_" + n.trim_suffix("0") if peca.begins_with("colonia/") else n


static func arquivo(quem: String) -> String:
	return (info[quem].get("pasta", PASTA) if tem(quem) else PASTA) + quem


static func planta(quem: String) -> Array:
	return info[quem].planta


static func dentro(quem: String) -> Array:
	return info[quem].pontos.get("dentro", []) if tem(quem) else []


static func arvores(quem: String) -> Array:
	return info[quem].pontos.get("arvores", []) if tem(quem) else []


static func malha(quem: String) -> Mesh:
	return Lib.parts(arquivo(quem))[quem]


static func vivo(em: Node3D, quem: String, w: World, mostra := false) -> Titas:
	## Poe as pecas que nao sao pedra. 'em' ja esta no lugar e na escala da construcao.
	if not tem(quem):
		return null
	var n := Titas.new()
	n.id = quem
	n.dados = info[quem]
	em.add_child(n)
	n.monta(w, mostra)
	return n


func _exit_tree() -> void:
	todas.erase(self)


func monta(w: World, mostra: bool) -> void:
	var f := arquivo(id)
	var escala := global_basis.get_scale().x if is_inside_tree() else 1.0
	for k: String in Lib.parts(f):
		if not k.begins_with(id + "__"):
			continue
		var tipo := k.get_slice("__", 1)
		if tipo == "f":
			var m := Lib.crafted(self, f, k, 0.35, 0.42, 3.0, 0.8)
			m.lod_bias = 4.0
			if id.begins_with("col_"):
				Lib.aged(m, w.biome.dirt, 0.5)   # trinta anos de tempestade de areia
		elif tipo.begins_with("lava"):
			var m := Lib.piece(self, f, k, lava(tipo))
			m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		elif tipo in ["hora", "minuto"]:
			for q: Array in dados.pontos.get("relogio", []):
				var m := Lib.crafted(self, f, k, 0.35, 0.8, 3.0, 0.5)
				m.transform = Transform3D(Basis.looking_at(-Vector3(q[3], 0, q[4]), Vector3.UP), Vector3(q[0], q[1], q[2]))
				(horas if tipo == "hora" else minutos).append(m)
		elif tipo == "vidro":
			var m := Lib.piece(self, f, k, vidro())
			m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		elif tipo == "pendulo":
			var q: Array = dados.pontos.pendulo
			pendulo = Lib.crafted(self, f, k, 0.35, 0.8, 3.0, 0.5)
			pendulo.position = Vector3(q[0], q[1], q[2])
		elif tipo in ["globo", "cima", "baixo"]:
			var q: Array = dados.pontos.olho
			var n := Node3D.new()
			n.position = Vector3(q[0], q[1], q[2])
			add_child(n)
			if tipo == "globo":
				Lib.piece(n, f, k, iris())
				globo = n
			else:
				Lib.piece(n, f, k, w.ruin())
				set(tipo, n)
	for q: Array in dados.get("luz", []):
		var l := OmniLight3D.new()
		l.position = Vector3(q[0], q[1], q[2])
		l.light_color = Color(q[3], q[4], q[5])
		l.omni_range = q[6] * escala
		l.light_energy = q[7]
		l.omni_attenuation = 1.3
		l.distance_fade_enabled = true
		l.distance_fade_begin = clampf(q[6] * 5.0, 42.0, 150.0)
		l.distance_fade_length = 20
		add_child(l)
	for q: Array in dados.get("fogo", []):
		chama(Vector3(q[0], q[1], q[2]), q[3], q[4])
	if mostra:
		# Na galeria nao ha mundo em volta: planta aqui as arvores que o planeta plantaria.
		for q: Array in arvores(id):
			for l in w.looks("tree_i" if int(q[0]) % 2 else "tree_n"):
				var m := MeshInstance3D.new()
				m.mesh = l[0]
				m.material_override = l[1]
				m.position = Vector3(q[0], q[1], q[2])
				m.scale = Vector3.ONE * q[3]
				m.rotation.y = q[0]
				add_child(m)
	if mostra or not is_inside_tree():
		return
	for q: Array in dados.get("quente", []):
		var a := to_global(Vector3(q[0], q[1], q[2]))
		var b := to_global(Vector3(q[3], q[4], q[5]))
		quente.append([a, b, q[6] * escala])
		longe = maxf(longe, maxf(a.distance_to(global_position), b.distance_to(global_position)) + q[6] * escala + 3)
	if quente:
		todas.append(self)


static var lava_: ShaderMaterial


static func lava(_tipo := "lava") -> ShaderMaterial:
	if not lava_:
		lava_ = ShaderMaterial.new()
		lava_.shader = load("res://shaders/lava_rio.gdshader")
		lava_.set_shader_parameter("blot", load("res://assets/world/noise.png"))
	return lava_


static var vidro_: StandardMaterial3D


static func vidro() -> StandardMaterial3D:
	if not vidro_:
		vidro_ = StandardMaterial3D.new()
		vidro_.albedo_color = Color(0.55, 0.74, 0.78, 0.24)
		vidro_.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		vidro_.roughness = 0.08
		vidro_.metallic = 0.25
		vidro_.metallic_specular = 0.8
		vidro_.cull_mode = BaseMaterial3D.CULL_DISABLED
	return vidro_


static func iris() -> ShaderMaterial:
	var m := ShaderMaterial.new()
	m.shader = load("res://shaders/olho_vivo.gdshader")
	m.set_shader_parameter("blot", load("res://assets/world/noise.png"))
	return m


func chama(p: Vector3, r: float, alto: float) -> void:
	## Fogo em volume, com a luz tremendo junto.
	var b := BoxMesh.new()
	b.size = Vector3(1.8, 1.75, 1.8)
	var arr := b.get_mesh_arrays()
	var v: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
	for i in v.size():
		v[i].y += 0.875
	arr[Mesh.ARRAY_VERTEX] = v
	var am := ArrayMesh.new()
	am.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
	var f := MeshInstance3D.new()
	f.mesh = am
	if not fogo_:
		fogo_ = ShaderMaterial.new()
		fogo_.shader = load("res://shaders/fogo.gdshader")
		fogo_.set_shader_parameter("blot", load("res://assets/world/noise.png"))
	f.material_override = fogo_
	f.position = p
	f.scale = Vector3(r / 0.62, alto / 1.75, r / 0.62)
	f.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	f.visibility_range_end = 260
	f.set_meta("s", f.scale)
	f.set_meta("fase", randf() * 20)
	f.add_to_group("fogo_titas")
	add_child(f)
	linguas.append(f)


static var fogo_: ShaderMaterial
var linguas: Array[MeshInstance3D] = []


static func queima(p: Vector3) -> bool:
	## Este ponto (pe de alguem) esta encostado em lava ou chama?
	for n in todas:
		if not is_instance_valid(n) or n.global_position.distance_to(p) > n.longe:
			continue
		for q in n.quente:
			var c := Geometry3D.get_closest_point_to_segment(p + Vector3.UP * 0.5, q[0], q[1])
			if c.distance_to(p + Vector3.UP * 0.5) < q[2]:
				return true
	return false


func _process(d: float) -> void:
	t += d
	for f in linguas:
		# A chama respira: sobe, encolhe e balanca, cada uma no seu tempo.
		var k: float = f.get_meta("fase") + t
		var s: Vector3 = f.get_meta("s")
		var h := 1.0 + 0.16 * sin(k * 1.9) + 0.09 * sin(k * 4.3 + 1.0)
		f.scale = Vector3(s.x * (1.06 - 0.06 * h), s.y * h, s.z * (1.06 - 0.06 * h))
	if horas:
		relogio()
	if pendulo:
		pendulo.rotation.z = sin(t * 1.35) * 0.30
	if globo:
		olho(d)


func relogio() -> void:
	## Seis da manha quando o sol nasce, seis da tarde quando ele se poe.
	var h := World.hour
	var x := 6.0 + 12.0 * h / World.DAY if h < World.DAY else 18.0 + 12.0 * (h - World.DAY) / (1.0 - World.DAY)
	for i in horas.size():
		horas[i].rotation.z = 0
		horas[i].basis = base_(i) * Basis(Vector3.BACK, -fmod(x, 12.0) / 12.0 * TAU)
		# O ponteiro dos minutos anda aos pulinhos, como em relogio de torre.
		var m := fmod(x, 1.0) * 60.0
		var q := floorf(m) + smoothstep(0.72, 1.0, fmod(m, 1.0))
		minutos[i].basis = base_(i) * Basis(Vector3.BACK, -q / 60.0 * TAU)


func base_(i: int) -> Basis:
	var q: Array = dados.pontos.relogio[i]
	return Basis(Vector3.UP, atan2(q[3], q[4]))


func olho(d: float) -> void:
	## Acompanha a pessoa mais perto; pisca de vez em quando e fecha devagar quando nao ha ninguem.
	var alvo := Vector3.INF
	var perto := 170.0
	for p: Player in Player.squad:
		if is_instance_valid(p) and p.is_inside_tree() and p.alive:
			var x := p.global_position.distance_to(globo.global_position)
			if x < perto:
				perto = x
				alvo = p.global_position + Vector3.UP * 1.4
	if alvo == Vector3.INF and get_viewport().get_camera_3d() and Player.squad.is_empty():
		alvo = get_viewport().get_camera_3d().global_position
	var v := Vector3(sin(t * 0.3) * 0.25, sin(t * 0.21) * 0.1 - 0.1, 1)
	if alvo != Vector3.INF:
		v = globo.get_parent_node_3d().global_basis.orthonormalized().inverse() * (alvo - globo.global_position)
		v = v.normalized()
		if v.z < 0.25:
			v = Vector3(v.x, v.y, 0.25)
	var ax := clampf(atan2(v.x, v.z), -0.75, 0.75)
	var ay := clampf(atan2(v.y, Vector2(v.x, v.z).length()), -0.55, 0.45)
	# O olhar pula de ponto em ponto, como olho de verdade.
	if Vector2(ax - mira.x, ay - mira.y).length() > 0.05 or mira.z > 0:
		mira.z = 0.0 if Vector2(ax - mira.x, ay - mira.y).length() < 0.012 else 1.0
		mira.x = lerpf(mira.x, ax, 1 - exp(-7.0 * d))
		mira.y = lerpf(mira.y, ay, 1 - exp(-7.0 * d))
	globo.basis = Basis(Vector3.UP, mira.x) * Basis(Vector3.RIGHT, -mira.y)
	pisca -= d
	var meta := 0.0 if perto < 165.0 or Player.squad.is_empty() else 0.72
	if pisca < 0.34:
		meta = 1.0
		if pisca < 0:
			pisca = randf_range(2.6, 7.5) if randf() > 0.2 else 0.42
	fecha = move_toward(fecha, meta, d * (7.0 if pisca < 0.34 or fecha > 0.8 else 1.6))
	# A palpebra de cima acompanha o olhar.
	cima.rotation.x = lerpf(-0.30 - mira.y * 0.55, 0.62, smoothstep(0, 1, fecha))
	baixo.rotation.x = lerpf(0.16 - mira.y * 0.25, -0.20, smoothstep(0, 1, fecha))

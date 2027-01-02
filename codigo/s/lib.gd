class_name Lib
## Modelos e materiais guardados na memoria durante todo o jogo.

static var cache := {}
static var mats := {}


static func parts(id: String) -> Dictionary:
	if id not in cache:
		var n: Node = load("res://assets/%s.glb" % id).instantiate()
		var d := {}
		for m: MeshInstance3D in n.find_children("*", "MeshInstance3D", true, false):
			d[String(m.name)] = m.mesh
		n.free()
		if id == "hero/itens":
			d.merge(parts("hero/itens17"))
			if ResourceLoader.exists("res://assets/hero/itens_fino.glb"):
				d.merge(parts("hero/itens_fino"), true)
			d.merge(parts("hero/equipa"))
			d.merge(parts("hero/itens351"))
			d.merge(parts("hero/itens37"), true)
			d.merge(parts("hero/itens37b"))
			d.merge(parts("hero/itens39"))
			for x in ["itens41", "itens41b", "itens41p"]:
				d.merge(parts("hero/" + x), true)
		cache[id] = d
	return cache[id]


static func toon(glow := 3.0, gloss := 0.35, wing := 0.0, span := 1.0) -> ShaderMaterial:
	var k := "t%s,%s,%s,%s" % [glow, gloss, wing, span]
	if k not in mats:
		var m := ShaderMaterial.new()
		m.shader = load("res://shaders/toon.gdshader")
		m.set_shader_parameter("glow", glow)
		m.set_shader_parameter("gloss", gloss)
		m.set_shader_parameter("wing", wing)
		m.set_shader_parameter("span", span)
		mats[k] = m
	return mats[k]


static func fine(glass := false, studio := 0.3, dens := 5.0, glow := 3.0, wear := 1.0) -> ShaderMaterial:
	## Materiais de verdade: metal, couro, osso, vidro... escolhidos por peca no proprio modelo.
	var k := "f%s,%s,%s,%s,%s" % [glass, studio, dens, glow, wear]
	if k not in mats:
		var m := ShaderMaterial.new()
		m.shader = load("res://shaders/fino_vidro.gdshader" if glass else "res://shaders/fino.gdshader")
		m.set_shader_parameter("detail", load("res://assets/world/detalhe.png"))
		m.set_shader_parameter("det_a", load("res://assets/world/detalhe_a.png"))
		m.set_shader_parameter("det_b", load("res://assets/world/detalhe_b.png"))
		m.set_shader_parameter("studio", studio)
		m.set_shader_parameter("dens", dens)
		m.set_shader_parameter("glow", glow)
		m.set_shader_parameter("wear", wear)
		mats[k] = m
	return mats[k]


# Itens da 41 cujo modelo ainda nao chegou usam um parecido. Com o modelo no lugar, isto nao conta mais.
const SUBST := {ferradura = "ima", vela = "pavio", pao = "planta", sino = "bobina", incenso = "fumaca", esgrima = "fivela", elmo_vazio = "furia", caidos = "noite", seringa = "mutagenico_x", dente_leite = "dente", grimorio = "manual", helice = "mutagenico_x", pod = "satelite", obsidiana = "mira", lua_partida = "anel", reator = "nucleo", jura = "noite", escama_alva = "escama", guizo = "machado", mapa = "diario", agulha = "fenda", palpebra = "olho", casca = "ovo", trevo = "musgo", bigorna = "fivela", mola = "solado", socorro = "elixir", ampulheta = "bolso", tubo = "flauta", pomba = "pluma", torto = "lente", cronometro = "relogio", mochila = "bolsa", aurora = "prisma", laco = "colar"}


static func crafted(parent: Node, id: String, part: String, studio := 0.3, dens := 5.0, glow := 3.0, wear := 1.0) -> MeshInstance3D:
	## Peca feita com materiais de verdade; as de vidro ficam transparentes.
	var m := MeshInstance3D.new()
	m.mesh = parts(id)[part] if part in parts(id) else parts(id).get(SUBST.get(part, ""), parts(id).values()[0])
	if m.mesh.surface_get_format(0) & Mesh.ARRAY_FORMAT_TEX_UV2:
		for i in m.mesh.get_surface_count():
			var s := m.mesh.surface_get_material(i)
			m.set_surface_override_material(i, fine(s != null and s.resource_name == "vidro", studio, dens, glow, wear))
	else:
		m.material_override = toon(glow, 0.6)
	parent.add_child(m)
	return m


static func aged(m: MeshInstance3D, soil: Color, k := 1.0) -> MeshInstance3D:
	## Envelhece uma peca de metal: ferrugem, escorridos e poeira da cor do chao.
	for i in m.mesh.get_surface_count():
		var o := m.get_surface_override_material(i) as ShaderMaterial
		if o == null or o.shader.resource_path.ends_with("vidro.gdshader"):
			continue
		var key := "velho%s,%s,%s" % [o.get_instance_id(), soil.to_html(), k]
		if key not in mats:
			var c := o.duplicate() as ShaderMaterial
			c.set_shader_parameter("old", k)
			c.set_shader_parameter("dust_", soil)
			mats[key] = c
		m.set_surface_override_material(i, mats[key])
	return m


static func item(parent: Node, id: String, studio := 0.3, glow := 3.0) -> MeshInstance3D:
	var m := crafted(parent, "hero/itens", id, studio, 5.0, glow)
	BrilhoItem.veste(m, id)
	return m


static func reign() -> ShaderMaterial:
	if "rei" not in mats:
		var m := ShaderMaterial.new()
		m.shader = load("res://shaders/rei.gdshader")
		mats.rei = m
	return mats.rei


static func heroic() -> ShaderMaterial:
	if "heroi" not in mats:
		var m := ShaderMaterial.new()
		m.shader = load("res://shaders/heroi.gdshader")
		m.set_shader_parameter("cor", load("res://assets/hero/cor.png"))
		m.set_shader_parameter("rel", load("res://assets/hero/normal.png"))
		m.set_shader_parameter("asp", load("res://assets/hero/aspero.png"))
		mats.heroi = m
	return mats.heroi


static func piece(parent: Node, id: String, part: String, mat: Material = null) -> MeshInstance3D:
	var m := MeshInstance3D.new()
	m.mesh = parts(id)[part]
	m.material_override = mat if mat else toon()
	parent.add_child(m)
	return m


static func ink(cam: Camera3D, slot := 0) -> void:
	## Contorno a nanquim na frente da camera.
	var m := MeshInstance3D.new()
	var q := QuadMesh.new()
	q.size = Vector2(2, 2)
	m.mesh = q
	var im := ShaderMaterial.new()
	im.shader = load("res://shaders/ink.gdshader")
	im.render_priority = -120
	m.material_override = im
	m.extra_cull_margin = 16000
	m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	m.position.z = -1
	# Cada tela dividida so enxerga o proprio contorno.
	m.layers = 1 << (10 + slot)
	cam.cull_mask = 0xFFFFF & ~(1 << (11 - slot)) & ~Mutante.HEAT
	cam.add_child(m)


static func wedge(parent: Node3D, tall: float, back: float, front: float, foot: float, wide: float) -> StaticBody3D:
	## Piso firme na altura "tall", de -back ate front, descendo em rampa ate o chao em foot.
	var b := StaticBody3D.new()
	b.collision_layer = 1
	b.set_meta("mat", "metal")
	var c := CollisionShape3D.new()
	var s := ConvexPolygonShape3D.new()
	var v := PackedVector3Array()
	for x in [-wide / 2, wide / 2]:
		for q in [[tall, -back], [tall, front], [-0.03, foot], [-0.03, -back]]:
			v.append(Vector3(x, q[0], q[1]))
	s.points = v
	c.shape = s
	c.set_meta("mat", "metal")
	b.add_child(c)
	parent.add_child(b)
	return b


class Prancha extends Node3D:
	## Rampa que sai de dentro da base e se deita ate o chao. Dobradica em (0, tall, z).
	var long_ := 1.0
	var tall := 0.4
	var hinge := 1.0
	var plate: MeshInstance3D

	func _init(part: String, tall_: float, hinge_: float, long: float) -> void:
		tall = tall_
		hinge = hinge_
		long_ = long
		plate = Lib.crafted(self, "world/rampas", part, 0.45, 1.6, 2.6, 0.10)
		put(0)

	func put(e: float) -> void:
		visible = e > 0.01
		var a := smoothstep(0.0, 0.62, e)
		var b := smoothstep(0.55, 1.0, e)
		position = Vector3(0, tall - 0.09 * (1 - b), hinge - long_ * 0.97 * (1 - a))
		rotation.x = asin(clampf(tall / long_, 0, 0.9)) * b

	func go(on: bool, time := 0.6) -> void:
		var t := create_tween()
		t.tween_method(put, 0.0 if on else 1.0, 1.0 if on else 0.0, time)
		Sfx.at("mech", global_position, -4, 1.1 if on else 0.9)

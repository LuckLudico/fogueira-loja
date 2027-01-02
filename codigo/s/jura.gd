class_name Jura
extends Node3D
## A espada gigante no Campo das Espadas. Origem: centro da arena, no chao. Inclinada 17 graus para +X.
## quebra(1..4): a corrente cai. racha (0 a 1): quanto as rachaduras acendem. ninho(): onde o Alvorn se enrola.

const ALTO_LAMINA := 105.0
var espada: Node3D
var mats: Array[ShaderMaterial] = []
var luz: OmniLight3D
var racha := 0.25: set = _racha

func _ready() -> void:
	var cena := (load("res://assets/world/reino41/jura.glb") as PackedScene).instantiate() as Node3D; add_child(cena); espada = cena.find_child("espada", true, false) as Node3D
	var sh := load("res://shaders/jura.gdshader") as Shader
	for m: Node in cena.find_children("*", "MeshInstance3D", true, false):
		var mi := m as MeshInstance3D; var mt := ShaderMaterial.new(); mt.shader = sh; mt.set_shader_parameter("orn", load("res://assets/world/reino41/jura_orn.png")); mt.set_shader_parameter("orn_n", load("res://assets/world/reino41/jura_normal.png")); mt.set_shader_parameter("trinca", load("res://assets/world/reino41/jura_trinca.png"))
		mt.set_shader_parameter("enfeite", 1.0 if mi.name in ["lamina", "guarda"] else 0.0); mt.set_shader_parameter("gema", 1.0 if mi.name == "gema" else 0.0); mi.material_override = mt; mats.append(mt); mi.visibility_range_end = 0.0
	var st := StaticBody3D.new(); st.name = "corpo"; st.collision_layer = 1; espada.add_child(st)
	for q: Array in [[Vector3(20.4, 118, 3.9), Vector3(0, 46, 0)], [Vector3(64, 5.2, 5.2), Vector3(0, 109, 0)], [Vector3(25, 12, 7), Vector3(0, 107, 0)], [Vector3(14, 14, 5.6), Vector3(0, 165, 0)]]: var c := CollisionShape3D.new(); var b := BoxShape3D.new(); b.size = q[0]; c.shape = b; c.position = q[1]; st.add_child(c)
	var k := CollisionShape3D.new(); var cy := CylinderShape3D.new(); cy.radius = 2.7; cy.height = 46; k.shape = cy; k.position = Vector3(0, 136, 0); st.add_child(k)
	luz = OmniLight3D.new(); luz.light_color = Color(1, 0.16, 0.10); luz.omni_range = 70; luz.light_energy = 3.0; luz.position = Vector3(0, 14, 14); luz.shadow_enabled = false; add_child(luz); _racha(racha)

func _racha(v: float) -> void:
	racha = clampf(v, 0.0, 1.0)
	for m: ShaderMaterial in mats: m.set_shader_parameter("racha", racha)
	if luz: luz.light_energy = 1.0 + 8.0 * racha
## Lugar e giro para o Alvorn nas animacoes "enrolado" e "desce".
func ninho() -> Transform3D: return (espada.find_child("ninho", true, false) as Node3D).global_transform
## A corrente n (1 a 4) solta da lamina, chicoteia e some no chao.
func quebra(n: int) -> void:
	var c := find_child("corrente_%d" % n, true, false) as MeshInstance3D
	if not c or not c.visible: return
	var t := create_tween(); t.tween_property(c, "position", Vector3(0, -9, 0), 0.55).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN); t.parallel().tween_property(c, "scale", Vector3(1, 0.16, 1), 0.55).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN); t.tween_property(c, "position", Vector3(0, -24, 0), 2.5).set_delay(6.0); t.tween_callback(func() -> void: c.visible = false)
	racha = minf(racha + 0.12, 1.0)

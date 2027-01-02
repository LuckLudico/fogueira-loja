class_name Escolha
extends Interact
## Os dois pontos do fim: a espada e o guardiao.

var mesa: Juramento


static func nova(j: Juramento, qual: String, em: Vector3) -> Escolha:
	var e := Escolha.new()
	e.mesa = j
	e.game = j.game
	e.type = qual
	e.reach = 7.0
	e.position = em
	return e


func _ready() -> void:
	add_to_group("use")
	lamp = OmniLight3D.new()
	lamp.light_color = Jurado.NEVOA if type == "jura_leva" else Color(0.9, 0.95, 1.0)
	lamp.omni_range = 12
	lamp.light_energy = 3
	lamp.position.y = 2
	add_child(lamp)


func prompt(_p: Player = null) -> String:
	if used:
		return ""
	if mesa.voto_:
		return "Cancelar a escolha"
	return "Levar a Jura  (Final 5)" if type == "jura_leva" else "Poupar Alvorn  (Final 6)"


func open_now() -> bool:
	return not used


func use(p: Player) -> void:
	if Rede.client():
		Rede.ask(type)
		return
	mesa.vota(type, p)


func _process(d: float) -> void:
	clock += d
	if not used and fmod(clock, 0.25) < d:
		Fx.beam(global_position, global_position + Vector3.UP * 60, lamp.light_color, 0.25, 0.35)

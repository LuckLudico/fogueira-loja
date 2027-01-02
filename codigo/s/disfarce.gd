class_name Disfarce
extends Interact
## O bau que e um Mimico: mostra o mesmo aviso e o mesmo preco dos outros, e so acorda quando alguem tenta abrir.

var dono: Jurado


static func novo(j: Jurado) -> Disfarce:
	var e := Disfarce.new()
	e.dono = j
	e.type = "pod"
	e.look = 7
	e.game = j.target.game if j.target else null
	e.cost = e.game.price(25) if e.game else 25
	return e


func _ready() -> void:
	add_to_group("use")


func open_now() -> bool:
	return not used and is_instance_valid(dono) and dono.dormindo


func prompt(p: Player = null) -> String:
	return super(p) if open_now() else ""


func use(p: Player) -> void:
	if not open_now():
		return
	if Rede.client():
		Rede.ask("mimico")
		return
	morde(p)


func morde(p: Player) -> void:
	used = true
	dono.target = p
	dono.wake_up()

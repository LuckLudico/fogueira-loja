class_name Vulto
extends Isca
## Pomba de Papel: os monstros seguem olhando para onde a pessoa estava. Nao aparece, e nada o machuca.

var lured := []


func _init(at := Vector3.ZERO) -> void:
	super()
	position = at


func _ready() -> void:
	super()
	hp = 1e9
	max_hp = 1e9


func draw_in(who: Player) -> void:
	for e: Foe in get_tree().get_nodes_in_group("foe"):
		if e.dead or e.boss or e.ghost or e.friend >= 0 or e.target != who or e.state in ["wind", "hit"]:
			continue
		lured.append(e)
		e.target = self


func let_go() -> void:
	for e in lured:
		if is_instance_valid(e) and e.target == self:
			e.target = e.nearest()
	lured.clear()


func _exit_tree() -> void:
	let_go()


func _notification(what: int) -> void:
	if what == NOTIFICATION_PREDELETE:
		for x: Node in [gear, arm, cam, pivot]:
			if is_instance_valid(x) and not x.is_inside_tree() and not x.get_parent():
				x.free()


func hit(_dmg: float, _from: Vector3, _shove := 4.0, _fire := false) -> void:
	pass

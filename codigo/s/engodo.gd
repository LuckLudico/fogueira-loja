class_name Engodo
extends Isca
## Miragem da 2B: uma copia de luz parada. Os inimigos por perto atacam ela por 3 s, e no fim ela explode.

const LAST := 3.0
var own: Mutagen
var t := 0.0
var turn_ := 0.0
var body_: Hero
var lured := []


func _init(m: Mutagen = null, at := Vector3.ZERO, face := 0.0) -> void:
	super()
	own = m
	position = at
	turn_ = face
	if m:
		game = m.p.game
		power = m.p.power


func _ready() -> void:
	super()
	hp = 1e9
	max_hp = 1e9
	body_ = Hero.new()
	add_child(body_)
	body_.rotation.y = turn_
	var c := ShaderMaterial.new()
	c.shader = load("res://shaders/miragem.gdshader")
	for m: MeshInstance3D in body_.find_children("*", "MeshInstance3D", true, false):
		m.material_override = c
		m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	Fx.ring(global_position + Vector3.UP * 0.2, Mutagen.LUZ, 3, 0.4)
	Sfx.at("crio", global_position, -12, 1.6)


func _physics_process(d: float) -> void:
	t += d
	if t > LAST or not is_instance_valid(own):
		burst()
		return
	for e: Foe in get_tree().get_nodes_in_group("foe"):
		if e.dead or e.boss or e.ghost or e.friend >= 0 or e.target == self or e.target is Alvo or e.mid().distance_to(global_position) > 18:
			continue
		if e.state in ["wind", "hit"]:
			continue
		lured.append(e)
		e.target = self


func burst() -> void:
	if is_queued_for_deletion():
		return
	free_all()
	if is_instance_valid(own) and is_inside_tree():
		var at := global_position + Vector3.UP
		Fx.boom(at, Mutagen.LUZ, 5)
		Fx.sparks(at, Mutagen.LUZ, 30, 10, 0.06, 0.5)
		Sfx.at("boom", at, -5, 1.5)
		own.g.blast(at, 5.0, 105 * own.k(), 12, 0.3)
	queue_free()


func free_all() -> void:
	for e in lured:
		if is_instance_valid(e) and e.target == self:
			e.target = e.nearest()
	lured.clear()


func _exit_tree() -> void:
	free_all()


func _notification(what: int) -> void:
	if what == NOTIFICATION_PREDELETE:
		# Pecas do jogador de verdade que aqui nunca entraram na cena.
		for x: Node in [gear, arm, cam, pivot]:
			if is_instance_valid(x) and not x.is_inside_tree() and not x.get_parent():
				x.free()


func hit(_dmg: float, _from: Vector3, _shove := 4.0, _fire := false) -> void:
	pass

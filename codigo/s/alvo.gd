class_name Alvo
extends Player
## Boneco invisivel que uma criatura encantada persegue no lugar do jogador: anda em cima do inimigo mais proximo dela.

var beast: Foe
var boss_: Player
var prey: Foe
var look_t := 0.0


func _init(f: Foe = null, p: Player = null) -> void:
	beast = f
	boss_ = p
	remote = true


func body() -> Hero:
	return null


func _ready() -> void:
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	hp = 1
	collision_layer = 0
	collision_mask = 0
	fireproof = true


func _unhandled_input(_e: InputEvent) -> void:
	pass


func _process(_d: float) -> void:
	pass


func _physics_process(d: float) -> void:
	if not is_instance_valid(beast) or beast.dead or not is_instance_valid(boss_):
		queue_free()
		return
	power = boss_.power
	game = boss_.game
	look_t -= d
	if look_t <= 0 or not is_instance_valid(prey) or prey.dead:
		look_t = 0.6
		prey = null
		var bd := 45.0
		for f: Foe in get_tree().get_nodes_in_group("foe"):
			if f.dead or f.spared() or f.friend >= 0 or f.boss and f.kind == "verme" and (f as Boss).buried(f.mid()):
				continue
			var x := f.global_position.distance_to(beast.global_position)
			if x < bd:
				bd = x
				prey = f
	if prey:
		var p := prey.closest(beast.mid())
		velocity = prey.velocity
		global_position = Vector3(p.x, World.me.h(p.x, p.z) if not prey.flies() else p.y - 1.0, p.z)
	else:
		# Sem ninguem por perto: segue quem a encantou.
		beast.rest = maxf(beast.rest, 0.4)
		velocity = Vector3.ZERO
		global_position = boss_.global_position + Basis(Vector3.UP, boss_.yaw) * Vector3(2.5, 0, 3.5)


func hit(dmg: float, from: Vector3, shove := 4.0, _fire := false) -> void:
	if beast.ghost or not is_instance_valid(prey) or prey.dead or prey.friend >= 0:
		return
	var v := ((prey.global_position - from) * Vector3(1, 0, 1)).normalized()
	prey.hit_by(beast.friend)
	prey.set_meta("fogo_amigo", Time.get_ticks_msec())
	prey.take(dmg * 2.2 * maxf(power, 1), v * shove * 0.6, prey.mid())

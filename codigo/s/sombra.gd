class_name Sombra
extends Node3D
## Sombra Gemea da Crianca da Lua: segue ao lado e repete a danca da espada com um instante de atraso.

const LATE := 0.16
var own: Crianca
var g: Lua
var log_: Array[Dictionary] = []      # o que a dona fez ha pouco
var was := ""


func _init(c: Crianca) -> void:
	own = c
	top_level = true
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF


func _ready() -> void:
	g = Lua.new()
	add_child(g)
	g.floor_at = func(p: Vector3) -> float: return World.me.h(p.x, p.z)
	var c := ShaderMaterial.new()
	c.shader = load("res://shaders/sombra.gdshader")
	for m: MeshInstance3D in g.find_children("*", "MeshInstance3D", true, false):
		if m.mesh is ArrayMesh or m in g.skins:
			m.material_override = c if m in g.skins else m.material_override
		m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF


func _process(d: float) -> void:
	if not is_instance_valid(own) or not own.is_inside_tree():
		return
	d = clampf(d, 0.0005, 0.033)
	var on: bool = own.alive and not own.frozen and own.aboard == null and own.cast_t < 0
	visible = on
	if not on:
		log_.clear()
		return
	var o := own.g
	log_.append({t = 0.0, at = own.get_global_transform_interpolated().origin, turn = own.facing, act = o.act, n = o.act_n, act_t = o.act_t, vel = o.vel, ground = o.ground, fast = o.fast, held = o.held, up = o.up_look})
	for q in log_:
		q.t += d
	while log_.size() > 1 and log_[1].t >= LATE:
		log_.pop_front()
	var q := log_[0]
	var b := Basis(Vector3.UP, q.turn)
	var goal: Vector3 = q.at + b * Vector3(-1.15, 0, -0.55)
	var low := World.me.h(goal.x, goal.z)
	if q.ground and absf(low - goal.y) < 1.2 and not World.me is Estacao:
		goal.y = maxf(goal.y, low)
	global_position = global_position.lerp(goal, 1 - exp(-16 * d)) if global_position.distance_to(goal) < 7 else goal
	g.rotation.y = q.turn
	var key := "%s%s" % [q.act, q.n]
	if key != was:
		was = key
		if q.act:
			g.play(q.act)
	g.act = q.act
	if q.act:
		g.act_t = q.act_t
	g.vel = q.vel
	g.ground = q.ground
	g.fast = q.fast
	g.held = q.held
	g.up_look = q.up
	g.solve(d)
	if randf() < d * 14:
		Vfx.puff(global_position + Vector3(randf_range(-0.3, 0.3), randf_range(0.1, 1.6), randf_range(-0.3, 0.3)), Vector3.UP * 0.5, 0.1, 0.35, 0.6, Color(0.10, 0.04, 0.16), false, 1.0, 0.3)

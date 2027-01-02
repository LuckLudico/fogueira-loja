class_name Orb
extends Node3D
## Projeteis inimigos: em arco (com aviso no chao) ou retos.

static var ball: SphereMesh
var vel := Vector3.ZERO
var grav := 0.0
var dmg := 1.0
var area := 0.0
var color := Color.WHITE
var target: Player
var life := 0.0
var start := Vector3.ZERO
var r := 0.24
var fire := 0.0        # deixa fogo no chao por estes segundos
var brew := 0.0        # deixa uma poca de veneno por estes segundos
var rock := ""         # pedra ou gelo solido
var lump: Node3D
var mine: Player           # devolvido pelo Punho Vortice: agora fere as criaturas


func arc(from: Vector3, to: Vector3, time: float, damage: float, radius: float, c: Color, p: Player) -> void:
	to.y = World.me.h(to.x, to.z)
	start = from
	grav = 22
	time *= clampf(from.distance_to(to) / 18, 0.7, 1.8)
	vel = (to - from) / time + Vector3.UP * grav * time / 2
	dmg = damage
	area = radius
	color = c
	target = p
	r = 0.32
	Fx.zone(to, radius, time, c)


func straight(from: Vector3, v: Vector3, damage: float, c: Color, p: Player) -> void:
	start = from
	vel = v
	dmg = damage
	color = c
	target = p


func turned(p: Player, x: float) -> void:
	## Apanhado no ar e mandado de volta com o dobro do dano.
	mine = p
	var f := p.gear.near(p.global_position, 60.0)
	vel = ((f.mid() if f else p.aim_point()) - global_position).normalized() * 48
	grav = 0
	life = 0
	dmg = maxf(dmg, 12.0) * 2.0 * x
	color = Mutagen.LUZ


func back(d: float) -> void:
	var next := global_position + vel * d
	var h := get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(global_position, next, 1))
	Fx.beam(global_position, next, color, r * 0.9, 0.16)
	var got: Foe = null
	for e: Foe in get_tree().get_nodes_in_group("foe"):
		if not e.dead and e.friend < 0 and e.closest(next).distance_to(next) < 0.8 + e.size * 0.4:
			got = e
	global_position = next
	if h or got or life > 4:
		Fx.boom(next, color, 2.6)
		Sfx.at("boom", next, -8, 1.6)
		if is_instance_valid(mine):
			mine.gear.blast(next, 2.8, dmg * 2.0, 8, 0.4)
		queue_free()


func _ready() -> void:
	add_to_group("orb")
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	if not ball:
		ball = SphereMesh.new()
		ball.radial_segments = 14
		ball.rings = 7
	global_position = start
	if rock:
		lump = Lib.piece(self, "world/rocks", "r1", Lib.toon(1.0, 0.8))
		lump.scale = Vector3.ONE * r
		(lump as MeshInstance3D).set_instance_shader_parameter("tint", Vector3(1.5, 2.2, 3.0) if rock == "gelo" else Vector3.ONE)
		return
	for q in [[r * 2, color], [r, Color(1, 1, 0.9)]]:
		var m := MeshInstance3D.new()
		m.mesh = ball
		m.scale = Vector3.ONE * q[0]
		m.material_override = Fx.soft
		m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(m)
		m.set_instance_shader_parameter("ink", q[1])


func _physics_process(d: float) -> void:
	life += d
	if mine:
		back(d)
		return
	vel.y -= grav * d
	var next := global_position + vel * d
	var h := get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(global_position, next, 1))
	if rock:
		lump.rotate_x(d * 7)
		if randf() < 0.4:
			Vfx.puff(global_position, Vector3.ZERO, 0.2, r * 0.7, 0.5, Vfx.MAT[rock].dust)
	else:
		Fx.beam(global_position, next, color, r * 0.7, 0.16)
	if fire > 0:
		Vfx.puff(global_position, vel * 0.1, r * 0.7, r * 1.5, 0.45, Color.WHITE, true)
	global_position = next
	var folk: Array = (Player.squad + [target] as Array) if target is Isca else Player.squad if Player.squad.size() > 1 and target in Player.squad else [target]
	var touch: Player = null
	for p: Player in folk:
		if p.alive and next.distance_to(p.global_position + Vector3.UP) < 0.75 + r:
			touch = p
	if not (h or touch or life > 5):
		return
	if area > 0:
		World.me.wreck(next, area * 0.8, dmg * 2.5)
		if rock:
			Vfx.burst(rock, next, area * 0.8, 20, 10)
			Fx.jolt(0.6, next)
			Sfx.at("crack", next, 0)
		else:
			Fx.boom(next, color, area * 0.8)
			Vfx.impact(World.me.biome.soil, next, Vector3.UP, 1.6)
		if fire > 0 and not target is Alvo:
			Vfx.flames(next, area * 0.7, 6)
			Vfx.fire(next, area * 0.62, fire, dmg * 0.35)
		if brew > 0:
			Veneno.pool(get_parent(), next, area * 0.95, brew, dmg * 0.25, target)
		Sfx.at("splash", next, -3)
		for p: Player in folk:
			if (p.global_position + Vector3.UP).distance_to(next) < area + 0.6:
				p.hit(dmg, next, 4.0, Player.hot(color))
	else:
		if is_instance_valid(Critters.me):
			Critters.me.harm(next, 0.5)
		Fx.flash(next, color, 0.8, 0.18)
		Fx.sparks(next, color, 6, 5)
		if h:
			Vfx.impact(Vfx.kind_of(h.collider), h.position, h.normal, 0.6)
		if touch:
			touch.hit(dmg, next - vel, 4.0, Player.hot(color))
	queue_free()

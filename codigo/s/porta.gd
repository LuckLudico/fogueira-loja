class_name Porta
extends Node3D
## Com as tres Lascas, a sala da espada da estacao acende e mostra o Reino pela primeira vez.

var g: Game
var casa: Estacao
var lascas: Array[MeshInstance3D] = []
var bola: Planeta
var t := 0.0


static func precisa(s: Estacao) -> bool:
	return Conta.lascas >= 3 and not Conta.reino and is_instance_valid(s.relic)


func _init(game: Game, s: Estacao) -> void:
	g = game
	casa = s


func _ready() -> void:
	var c := casa.relic.global_position
	global_position = c
	for i in 3:
		var m := MeshInstance3D.new()
		var p := PrismMesh.new()
		p.size = Vector3(0.22, 0.75, 0.10)
		m.mesh = p
		var s := StandardMaterial3D.new()
		s.albedo_color = Color(0.5, 0.5, 0.55)
		s.metallic = 0.8
		s.emission_enabled = true
		s.emission = Jurado.NEVOA
		s.emission_energy_multiplier = 2.0
		m.material_override = s
		add_child(m)
		lascas.append(m)
	var l := OmniLight3D.new()
	l.light_color = Color(1, 0.95, 0.9)
	l.omni_range = 11
	l.light_energy = 0
	l.position.y = 4
	add_child(l)
	create_tween().tween_property(l, "light_energy", 5.0, 5.0)
	bola = Planeta.new(8, Estacao.SUN)
	bola.scale = Vector3.ONE * 0.01
	bola.position.y = 2.6
	add_child(bola)
	Sfx.ui("temple", 0, 0)
	Cena.passa(g, 9.0, func(f: Filme, p: Player, _t: float):
		var a := 0.5 + t * 0.10
		f.look(p, c + Vector3(sin(a) * (4.6 - t * 0.12), 2.3 + t * 0.06, cos(a) * (4.6 - t * 0.12)), c + Vector3.UP * 2.5, 50),
		func():
			Conta.reino = true
			Conta.save()
			g.tell("Rota liberada: Reino do Juramento", "Escolha o destino depois do Deserto de Sangue")
			casa.relic.blade.visible = not casa.relic.gone
			queue_free())


func _process(d: float) -> void:
	t += d
	for i in 3:
		var a := i * TAU / 3 + t * 1.5
		var k := smoothstep(3.0, 5.2, t)
		var r := lerpf(2.6, 0.0, k)
		lascas[i].position = Vector3(cos(a) * r, 1.4 + 1.2 * smoothstep(0, 3, t) + sin(t * 2 + i) * 0.1, sin(a) * r)
		lascas[i].rotation = Vector3(t, t * 1.3 + i, 0)
		lascas[i].visible = k < 1
	if t > 5.2 and bola.scale.x < 0.02:
		Fx.flash(global_position + Vector3.UP * 2.6, Color.WHITE, 4, 0.5)
		Sfx.ui("portal_liga", 0, 0)
	bola.scale = Vector3.ONE * lerpf(0.01, 0.95, smoothstep(5.2, 6.6, t))
	casa.relic.blade.visible = t < 5.2 and not casa.relic.gone

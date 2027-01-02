class_name Cena
extends Node
## Cena curta no meio do jogo: trava quem joga neste PC, filma e devolve o controle. Sempre da para pular.

static var agora: Cena
var g: Game
var f: Filme
var dura := 3.0
var t := 0.0
var quadro: Callable
var fim: Callable
var soltos := []


static func passa(game: Game, dura_: float, quadro_: Callable, fim_ := Callable()) -> Cena:
	## quadro(filme, jogador, segundos) roda a cada quadro para cada jogador deste PC.
	if is_instance_valid(agora):
		agora.acaba()
	var c := Cena.new()
	c.g = game
	c.dura = dura_
	c.quadro = quadro_
	c.fim = fim_
	agora = c
	game.add_child(c)
	return c


func _ready() -> void:
	f = Filme.new(g)
	g.add_child(f)
	f.can_skip = true
	f.skipped = func(): t = dura
	for h in g.huds:
		h.visible = false
	for p: Player in g.squad:
		if not p.remote and not p.frozen:
			p.frozen = true
			p.velocity = Vector3.ZERO
			soltos.append(p)


func _process(d: float) -> void:
	t += d
	if t >= dura:
		acaba()
		return
	f.fade(maxf(1 - t / 0.35, smoothstep(dura - 0.35, dura, t)))
	for p: Player in f.cams:
		if is_instance_valid(p):
			quadro.call(f, p, t)


func acaba() -> void:
	if agora != self:
		return
	agora = null
	for p: Player in soltos:
		if is_instance_valid(p):
			p.frozen = false
	if is_instance_valid(f):
		f.finish()
	for h in g.huds:
		if is_instance_valid(h):
			h.visible = true
	if fim.is_valid():
		fim.call()
	queue_free()


func _exit_tree() -> void:
	if agora == self:
		agora = null

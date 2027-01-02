class_name Foe
extends CharacterBody3D
## Base de todos os alienigenas e os quatro tipos comuns.

signal killed(f: Foe)

const KINDS := {
	rasgador = {nome = "Rasgador", hp = 46.0, speed = 7.6, dmg = 9.0, size = 1.0, reach = 2.6, cost = 8.0, xp = 10.0, gold = 7.0, glow = Color(0.2, 1, 0.9)},
	cuspidor = {nome = "Cuspidor", hp = 58.0, speed = 4.4, dmg = 12.0, size = 0.88, reach = 26.0, cost = 15.0, xp = 16.0, gold = 11.0, glow = Color(0.65, 1, 0.15)},
	planador = {nome = "Planador", hp = 34.0, speed = 9.5, dmg = 8.0, size = 1.0, reach = 24.0, cost = 13.0, xp = 13.0, gold = 9.0, glow = Color(0.2, 1, 0.9)},
	bruto = {nome = "Bruto", hp = 330.0, speed = 4.6, dmg = 24.0, size = 1.5, reach = 5.0, cost = 48.0, xp = 55.0, gold = 34.0, glow = Color(1, 0.3, 0.1)},
	crocodilo = {nome = "Crocodilo de Musgo", hp = 150.0, speed = 5.4, dmg = 17.0, size = 1.35, reach = 4.6, cost = 24.0, xp = 26.0, gold = 17.0, glow = Color(0.25, 0.95, 0.75), rad = 0.62, tall = 0.6, moves = [["bite", 0.0, 5.2, "Bote"], ["tail", 0.0, 3.8, "Rabada"]]},
	hipopotamo = {nome = "Hipotrovão", hp = 360.0, speed = 5.2, dmg = 23.0, size = 1.89, reach = 8.4, cost = 48.0, xp = 55.0, gold = 34.0, glow = Color(1, 0.55, 0.85), rad = 0.85, tall = 1.0, moves = [["chomp", 0.0, 7.0, "Abocanhar"], ["flop", 0.0, 14.0, "Barrigada"], ["spit", 7.0, 24.0, "Cuspir esporos (elite)", true]]},
	javali = {nome = "Javali Cristalino", hp = 88.0, speed = 6.8, dmg = 15.0, size = 1.15, reach = 16.0, cost = 17.0, xp = 18.0, gold = 12.0, glow = Color(0.45, 1, 0.85), rad = 0.6, tall = 0.8, moves = [["rush", 0.0, 17.0, "Investida"]]},
	escorpiao = {nome = "Escorpião Abissal", hp = 125.0, speed = 5.8, dmg = 16.0, size = 1.35, reach = 20.0, cost = 24.0, xp = 26.0, gold = 17.0, glow = Color(0.75, 1, 0.2), rad = 0.55, tall = 0.6, moves = [["sting", 0.0, 5.0, "Ferroada"], ["venom", 7.0, 21.0, "Lançar veneno"]]},
	gaviao = {nome = "Gavião Solar", hp = 40.0, speed = 11.0, dmg = 12.0, size = 1.69, reach = 26.0, cost = 13.0, xp = 14.0, gold = 9.0, glow = Color(1, 0.75, 0.15), rad = 0.75, fly = 9.5, wing = [0.4, 1.05], moves = [["dive", 0.0, 26.0, "Mergulho"]]},
	larva = {nome = "Larva das Dunas", hp = 430.0, speed = 9.0, dmg = 25.0, size = 1.15, reach = 40.0, cost = 55.0, xp = 65.0, gold = 40.0, glow = Color(1, 0.8, 0.45), rad = 1.0, tall = 1.0, moves = [["leap", 0.0, 60.0, "Salto da areia"], ["spew", 8.0, 30.0, "Cuspir pedras"]]},
	lobo = {nome = "Lobo de Geada", hp = 56.0, speed = 8.4, dmg = 10.0, size = 1.05, reach = 8.0, cost = 10.0, xp = 12.0, gold = 8.0, glow = Color(0.35, 0.9, 1), rad = 0.65, tall = 0.95, moves = [["leap", 0.0, 8.5, "Bote"]]},
	carneiro = {nome = "Carneiro Glacial", hp = 250.0, speed = 5.0, dmg = 21.0, size = 1.25, reach = 20.0, cost = 38.0, xp = 42.0, gold = 27.0, glow = Color(0.4, 0.88, 1), rad = 0.8, tall = 1.0, moves = [["spikes", 0.0, 9.0, "Estacas de gelo"], ["rush", 5.0, 20.0, "Marrada"]]},
	medusa = {nome = "Medusa Boreal", hp = 50.0, speed = 5.0, dmg = 9.0, size = 1.2, reach = 24.0, cost = 15.0, xp = 16.0, gold = 11.0, glow = Color(0.45, 0.95, 1), rad = 0.75, fly = 4.6, moves = [["pulse", 0.0, 6.5, "Pulso gelado"], ["shards", 0.0, 24.0, "Leque de gelo"]]},
	caranguejo = {nome = "Caranguejo Vulcão", hp = 270.0, speed = 4.8, dmg = 19.0, size = 1.4, reach = 24.0, cost = 42.0, xp = 46.0, gold = 29.0, glow = Color(1, 0.45, 0.1), rad = 0.75, tall = 0.65, moves = [["pinch", 0.0, 4.4, "Pinçada"], ["lob", 6.0, 25.0, "Erupção"]]},
	louva = {nome = "Louva-Lâmina", hp = 92.0, speed = 6.6, dmg = 13.0, size = 1.25, reach = 13.0, cost = 20.0, xp = 22.0, gold = 14.0, glow = Color(1, 0.85, 0.3), rad = 0.6, tall = 1.3, moves = [["slash", 0.0, 4.8, "Corte duplo"], ["flit", 6.0, 13.0, "Avanço cortante"]]},
	leviata = {nome = "Leviatã Fornalha", hp = 420.0, speed = 14.0, dmg = 21.0, size = 2.5, reach = 40.0, cost = 52.0, xp = 58.0, gold = 36.0, glow = Color(1, 0.45, 0.1), rad = 1.05, fly = 11.0, moves = [["bombs", 0.0, 40.0, "Chuva de lava"], ["dive", 0.0, 40.0, "Bocada"], ["spray", 0.0, 40.0, "Rajada de brasas"]]},
	ermitao = {nome = "Ermitão-Canhão", hp = 240.0, speed = 4.4, dmg = 20.0, size = 1.35, reach = 30.0, cost = 38.0, xp = 42.0, gold = 27.0, glow = Color(0.35, 0.9, 1), rad = 0.75, tall = 0.75, moves = [["pinch", 0.0, 4.4, "Pinçada"], ["shot", 6.0, 32.0, "Tiro de maré"]]},
	tubarinho = {nome = "Martelo Andarilho", hp = 84.0, speed = 7.2, dmg = 14.0, size = 1.5, reach = 16.0, cost = 16.0, xp = 17.0, gold = 12.0, glow = Color(1, 0.55, 0.2), rad = 0.6, tall = 0.7, moves = [["bite", 0.0, 5.2, "Mordida"], ["rush", 5.0, 17.0, "Martelada"]]},
	tamarutaca = {nome = "Soca-Trovão", hp = 84.0, speed = 7.2, dmg = 30.0, size = 1.7, reach = 12.0, cost = 14.0, xp = 15.0, gold = 11.0, glow = Color(0.45, 1, 0.9), rad = 0.5, tall = 0.6, moves = [["punch", 0.0, 4.4, "Um-dois"], ["burst", 5.0, 12.0, "Arranque"]]},
	queimado = {nome = "Queimado", hp = 62.0, speed = 5.4, dmg = 10.0, size = 1.2, reach = 9.0, cost = 9.0, xp = 12.0, gold = 8.0, glow = Color(1, 0.42, 0.1), rad = 0.42, tall = 0.95, moves = [["slash", 0.0, 3.4, "Arranhar"], ["cough", 0.0, 6.2, "Cuspir fumaça"]]},
	vespa = {nome = "Vespa-Caveira", hp = 76.0, speed = 10.5, dmg = 14.0, size = 1.35, reach = 28.0, cost = 17.0, xp = 19.0, gold = 13.0, glow = Color(1, 0.55, 0.12), rad = 0.5, fly = 5.0, moves = [["stab", 0.0, 28.0, "Ferroada"]]},
	sorriso = {nome = "O Sorriso", hp = 680.0, speed = 7.4, dmg = 25.0, size = 1.6, reach = 60.0, cost = 70.0, xp = 85.0, gold = 50.0, glow = Color(1, 0.12, 0.1), rad = 1.15, tall = 3.3, moves = [["jab", 0.0, 6.0, "Estocada"], ["sweep", 0.0, 6.0, "Varrida"], ["impale", 0.0, 6.0, "Empalar"]]},
	goblin = {nome = "Goblin da Neve", hp = 200.0, speed = 10.4, dmg = 6.0, size = 1.05, reach = 4.0, cost = 26.0, xp = 34.0, gold = 26.0, glow = Color(0.5, 0.9, 1), rad = 0.5, tall = 0.75, moves = [["roubo", 0.0, 2.6, "Bater a carteira"]]},
	verme_neve = {nome = "Verme da Neve", hp = 520.0, speed = 13.0, dmg = 22.0, size = 1.0, reach = 40.0, cost = 62.0, xp = 78.0, gold = 48.0, glow = Color(0.55, 0.9, 1), rad = 0.9, tall = 1.0, moves = [["leap", 0.0, 60.0, "Salto"], ["bite", 0.0, 9.0, "Mordidas em série"]]},
	arraia = {nome = "Arraia de Brasa", hp = 58.0, speed = 10.0, dmg = 12.0, size = 1.25, reach = 28.0, cost = 16.0, xp = 17.0, gold = 12.0, glow = Color(1, 0.45, 0.1), rad = 0.85, fly = 7.0, wing = [0.34, 1.75], moves = [["bombs", 0.0, 28.0, "Bombardeio"]]},
	carniceiro = {nome = "Carniceiro", hp = 84.0, speed = 6.9, dmg = 12.0, size = 1.15, reach = 6.5, cost = 11.0, xp = 14.0, gold = 9.0, glow = Color(0.75, 0.06, 0.04), rad = 0.42, tall = 0.95, moves = [["garras", 0.0, 3.4, "Garras"], ["bote", 2.6, 6.6, "Bote"]]},
	farejador = {nome = "Farejador", hp = 170.0, speed = 11.5, dmg = 17.0, size = 1.5, reach = 11.0, cost = 24.0, xp = 27.0, gold = 18.0, glow = Color(0.7, 0.12, 0.10), rad = 0.55, tall = 0.7, moves = [["mordida", 0.0, 4.2, "Mordidas"], ["bote", 3.5, 11.0, "Bote"], ["rabada", 0.0, 3.8, "Rabada"]]},
	beta = {nome = "Mutante Beta", hp = 300.0, speed = 6.2, dmg = 27.0, size = 1.45, reach = 5.0, cost = 46.0, xp = 60.0, gold = 38.0, glow = Color(0.6, 0.10, 0.08), rad = 0.42, tall = 1.0, moves = [["talho", 0.0, 3.6, "Talho duplo"], ["esmaga", 0.0, 4.2, "Esmagar"]]},
	vazio = {nome = "Cavaleiro Vazio", hp = 120.0, speed = 5.6, dmg = 15.0, size = 1.1, reach = 3.2, cost = 13.0, xp = 17.0, gold = 11.0, glow = Color(1, 0.2, 0.12), rad = 0.5, tall = 2.1, moves = [["golpe_corte", 0.0, 3.4, "Corte"], ["golpe_estocada", 2.4, 6.0, "Estocada"], ["golpe_trombada", 4.0, 9.5, "Trombada"]]},
	padre = {nome = "Padre do Turíbulo", hp = 165.0, speed = 3.9, dmg = 15.0, size = 1.2, reach = 16.0, cost = 24.0, xp = 28.0, gold = 19.0, glow = Color(1, 0.3, 0.15), rad = 0.55, tall = 3.0, moves = [["golpe_gira", 0.0, 4.6, "Girar o turíbulo"], ["golpe_fumaca", 0.0, 30.0, "Fumaça que cura"]]},
	gargula = {nome = "Gárgula", hp = 130.0, speed = 10.5, dmg = 17.0, size = 1.15, reach = 22.0, cost = 22.0, xp = 24.0, gold = 16.0, glow = Color(1, 0.35, 0.15), rad = 0.6, tall = 2.2, fly = 6.5, moves = [["golpe_garra", 0.0, 3.6, "Garras"], ["golpe_mergulho", 3.0, 26.0, "Cair como pedra"]]},
	mimico = {nome = "Baú Mímico", hp = 460.0, speed = 7.8, dmg = 21.0, size = 1.15, reach = 4.0, cost = 30.0, xp = 36.0, gold = 40.0, glow = Color(1, 0.3, 0.15), rad = 0.65, tall = 1.3, moves = [["golpe_morde", 0.0, 3.0, "Mordida"], ["golpe_lingua", 2.4, 6.5, "Língua que puxa"], ["golpe_salto", 3.0, 9.0, "Bote"]]},
	ginete = {nome = "Cavaleiro sem Cabeça", hp = 260.0, speed = 9.5, dmg = 21.0, size = 1.45, reach = 9.0, cost = 38.0, xp = 44.0, gold = 28.0, glow = Color(0.95, 0.2, 0.12), rad = 0.85, tall = 2.9, moves = [["golpe_lanca", 0.0, 5.5, "Lança"], ["golpe_coice", 0.0, 4.2, "Coice"], ["golpe_investida", 9.0, 36.0, "Investida"]]},
	ogro = {nome = "Ogro do Pedágio", hp = 620.0, speed = 4.4, dmg = 29.0, size = 2.2, reach = 7.0, cost = 62.0, xp = 78.0, gold = 48.0, glow = Color(1, 0.35, 0.12), rad = 1.25, tall = 4.4, moves = [["golpe_varre", 0.0, 7.0, "Varrida"], ["golpe_pilar", 3.0, 8.5, "Pilar no chão"], ["golpe_crava", 0.0, 4.0, "Cravar a porta"], ["golpe_porta", 5.0, 13.0, "Empurrão com a porta"]]},
	corda = {nome = "Corda da carruagem", hp = 100.0, speed = 0.0, dmg = 0.0, size = 1.0, reach = 1.0, cost = 9999.0, xp = 0.0, gold = 0.0, glow = Color(1, 0.6, 0.3), rad = 0.9, tall = 2.6, moves = []},
	para_raio = {nome = "Espada acesa", hp = 40.0, speed = 0.0, dmg = 0.0, size = 1.0, reach = 1.0, cost = 9999.0, xp = 0.0, gold = 0.0, glow = Color(0.7, 0.85, 1), rad = 1.1, tall = 4.2, moves = []},
	espadachim = {nome = "Cavaleiro das Mil Espadas", hp = 760.0, speed = 5.8, dmg = 27.0, size = 1.7, reach = 6.0, cost = 74.0, xp = 95.0, gold = 58.0, glow = Color(1, 0.22, 0.12), rad = 0.85, tall = 3.2, moves = [["golpe_garra", 0.0, 4.4, "Garra de lâminas"], ["golpe_arranca", 1.5, 5.5, "Espada das costas"], ["golpe_soco", 0.0, 4.0, "Soco de ferro"], ["golpe_arremessa", 6.0, 38.0, "Arremessar espada"], ["golpe_chuva", 0.0, 60.0, "Chamar as espadas"]]},
}

static func born(id: String) -> Foe:
	## Cria o tipo certo de inimigo.
	return load("res://s/%s.gd" % ("jurado" if id in Reino.POVO else "ponto" if id in ["corda", "para_raio"] else id if id in ["larva", "goblin", "verme_neve"] else "mutante" if id in ["carniceiro", "farejador", "beta"] else "sangue" if id in ["queimado", "vespa", "sorriso"] else ("bicho" if "moves" in KINDS[id] else "foe"))).new()


func spared() -> bool:
	## Ninguem mira sozinho nele: filhote e satelite esperam o jogador comecar.
	return false


func flies() -> bool:
	return kind == "planador" or "fly" in k


var kind := "rasgador"
var k: Dictionary
var hp := 1.0
var full := 1.0
var dmg := 1.0
var size := 1.0
var gold := 1.0
var target: Player
var rig: Rig
var state := "spawn"
var clock := 0.0
var rest := 1.0
var struck := false
var push := Vector3.ZERO
var pull := Vector3.ZERO
var flash := 0.0
var side := 1.0
var yaw := 0.0
var elite := false
var bleed := 0.0
var bleed_t := 0.0
var friend := -1:     # encantado pela flauta: lugar na sala de quem o encantou
	set(v):
		if v >= 0 and v != friend:
			friend = v
			side_with.call_deferred()
		friend = v
var hitters := 0       # quem ja feriu: um bit por lugar na sala. As moedas sao divididas entre eles.
var mech := false      # o ultimo golpe foi do Defensor K-9
var last_by := ""      # habilidade do ultimo golpe que levou
var burn := 0.0         # fogo do Rex
var burn_t := 0.0
var roxo := 0.0         # fogo roxo: cada mordida, para sempre
var roxo_t := 0.0
var pyre: Lingua         # chamas roxas no corpo
var negro := 0.0        # Chama Negra: segundos que ainda queima
var negro_t := 0.0
var negro_by := 0       # lugar na sala de quem acendeu
var lag := 0.0          # segundos em camera lenta
var lag_k := 1.0        # 0 = parado no lugar
var from_pit := false    # chefe que saiu de uma cratera
var seen := 0.0
var charge_dir := Vector3.ZERO
var dead := false
var boss := false
var stray := false        # chefe solto pelo mapa no fim do Pesadelo
var twin := false         # um dos dois chefes do Pesadelo: a reliquia e uma so pela dupla
var phase := randf() * 9
var stuck := 0.0
var sac: Node3D
var move_id := ""
var beat_n := 0
var cold := 0.0
var demo := ""         # galeria: qual animacao repetir


# ------------------------------------------------------------------ Rede
var ghost := false         # copia de uma criatura que vive em outro PC
var net_id := 0
var net_p := Vector3.ZERO
var net_v := Vector3.ZERO
var net_t := 0.0
var net_yaw := 0.0
var net_off := 0
var net_seen := 0
var queued := false


func _enter_tree() -> void:
	if Rede.lead() and not demo and net_id == 0:
		Rede.born.call_deferred(self)


func caged() -> bool:
	## Segurando o jogador deste PC: termina o golpe antes de obedecer.
	return false


func follow(q: Dictionary) -> void:
	for n in q:
		set(n, q[n])


func hit_by(seat: int) -> void:
	if seat == Paz.SEAT:
		# O que o robo aliado derruba e de todo o grupo.
		for p in Player.squad:
			hitters |= 1 << p.seat
		return
	hitters |= 1 << seat


func share(seat: int) -> float:
	## A parte das moedas que cabe a este jogador.
	if hitters == 0:
		# Morreu de queda, raio ou tronco: fica com quem estava mais perto.
		var near: Player = null
		for p in Player.squad:
			if is_instance_valid(p) and (not near or p.global_position.distance_to(global_position) < near.global_position.distance_to(global_position)):
				near = p
		return 1.0 if near and near.seat == seat else 0.0
	if not hitters & (1 << seat):
		return 0.0
	var many := 0
	for i in 8:
		many += (hitters >> i) & 1
	return 1.0 / many


func wounded(amount: float, at: Vector3, style: int) -> void:
	## Dano que veio de outro PC.
	take(amount, Vector3.ZERO, at, style == 1)


func setup(id: String, boost: float, p: Player, rich := 1.0) -> void:
	kind = id
	target = p
	k = KINDS[id]
	var rule: Dictionary = p.game.rules() if p and p.game else {}
	elite = rule.has("hard") or p and p.game and randf() < odds(p.game.mood())
	size = k.size * (1.25 if elite else 1.0)
	full = k.hp * boost * rule.get("tough", 1.0)
	hp = full
	dmg = k.dmg * (1 + (boost - 1) * 0.55) * (1.4 if elite else 1.0) * rule.get("hit", 1.0)
	gold = k.gold * rich * (2.5 if elite else 1.0)
	if not boss and World.me and World.me.fallen:
		# Deserto sem protetor: 40% mais vida e 40% mais dano, para sempre.
		full *= 1.4
		hp = full
		dmg *= 1.4
	if not boss and World.me and World.me.biome.name == "Ermo Branco":
		# No gelo todo bicho e mais resistente.
		full *= 1.3
		hp = full


static func odds(mood: float) -> float:
	## Chance de nascer elite: quase nada no comeco, forte do meio para o fim.
	return 0.01 + 0.44 * smoothstep(3.0, 12.0, mood)


func mid() -> Vector3:
	return global_position + (Vector3.UP * 1.05 * size if not flies() else Vector3.ZERO)


func soft(_at: Vector3) -> float:
	## Quanto um ponto fraco multiplica o dano.
	return 2.0


func weak(_at: Vector3) -> bool:
	return false


func barge(at: Vector3, r: float, x: float) -> void:
	## Golpe de bicho grande tambem pega os pequenos que estao no caminho: x e a parte da vida deles.
	if ghost or demo or friend >= 0:
		return
	for e: Foe in get_tree().get_nodes_in_group("foe"):
		if e == self or e.dead or e.boss or e.ghost or e.friend >= 0 or e.size > size or e.mid().distance_to(at) > r + e.size:
			continue
		var v := (e.global_position - at) * Vector3(1, 0, 1)
		e.set_meta("fogo_amigo", Time.get_ticks_msec())
		e.take(e.full * x, v.normalized() * 10 + Vector3.UP * 6 if v.length() > 0.1 else Vector3.UP * 6, e.mid())


func closest(_p: Vector3) -> Vector3:
	## Ponto do corpo mais perto de p, usado por explosoes.
	return mid()


func head_at() -> Vector3:
	if flies() and rig.head.position == Vector3.ZERO:
		return mid() + (Vector3(sin(yaw), 0, cos(yaw)) * 0.4 * size if kind != "medusa" else Vector3.ZERO)
	return rig.head.global_position + rig.head.global_basis.z * 0.12


func head_r() -> float:
	return 0.42 * size


func smolder(d: float) -> void:
	## Queimadura: tira vida aos poucos e solta chamas do corpo.
	if is_instance_valid(pyre):
		pyre.global_position = mid()
		pyre.drag(velocity, d, 0.1)
	if roxo > 0:
		roxo_t -= d
		if roxo_t <= 0:
			roxo_t = 0.3
			hurt(roxo, closest(target.global_position + Vector3.UP * 1.5), 0)
			if dead:
				return
	if negro > 0:
		negro -= d
		negro_t -= d
		if negro_t <= 0:
			negro_t = 0.5
			var q := closest(target.global_position + Vector3.UP * 1.5)
			for i in 4:
				Vfx.puff(q + Vfx.around(Vector3.UP, 1.2) * 0.5 * minf(size, 2), Vector3(0, 2.0, 0), 0.14, randf_range(0.35, 0.6) * minf(size, 2), 0.7, Color(0.045, 0.015, 0.07), false, 1.0, 1.6)
			Fx.sparks(q, Mutagen.NEGRO, 4, 3, 0.05, 0.5, Vector3.UP, 60, 2)
			hit_by(negro_by)
			hurt(full * (0.0015 if boss else 0.01), q, 0)
			if dead:
				return
	if burn <= 0:
		return
	burn_t -= d
	if burn_t > 0:
		return
	burn_t = 0.3
	var b := minf(burn, maxf(burn * 0.2, 3 * target.power))
	burn -= b
	var p := closest(target.global_position + Vector3.UP * 1.5)
	for i in 3:
		Vfx.puff(p + Vfx.around(Vector3.UP, 1.2) * 0.45 * minf(size, 2), Vector3(0, 2.4, 0), 0.1, randf_range(0.3, 0.55) * minf(size, 2), 0.55, Color.WHITE, true, 1.0, 2.0)
	hurt(b, p, 0)


func brand() -> void:
	## Fogo roxo: pega no corpo e nao larga mais.
	if is_instance_valid(pyre) or not rig:
		return
	var a := []
	var r := 0.42 * minf(size, 2.2)
	for i in 9:
		var o := Vector2.from_angle(i * TAU / 6 + randf()) * r * (0.0 if i > 6 else randf_range(0.5, 1.0))
		a.append([Vector3(o.x, randf_range(-0.2, 0.25) * size, o.y), Vector3(o.x * 0.5, 1, o.y * 0.5), randf_range(0.55, 1.05) * minf(size, 2.4), 0.13 * minf(size, 2.4)])
	pyre = Lingua.make(a)
	pyre.set_instance_shader_parameter("violet", 1.0)
	add_child(pyre)
	pyre.top_level = true
	pyre.global_position = mid()
	fires.append(pyre)


func blacken(by_: int, t: float) -> void:
	## Chama Negra: morde uma parte da vida maxima, sem somar.
	negro = maxf(negro, t)
	negro_by = by_


func slow(t: float, x: float) -> void:
	## Camera lenta. Chefe so sente um pouco.
	lag = maxf(lag, t * (0.5 if boss else 1.0))
	lag_k = maxf(x, 0.6) if boss else x


var ice := 0.0             # dano de gelo por mordida, enquanto congelado
var ice_t := 0.0


func chill(p: Player, t: float) -> void:
	## Congela e machuca: o gelo morde a cada 0,4 s. Chefe nao congela, mas sente o frio.
	var x := 6.0 * p.power * p.might_now() * p.ice_k()
	hit_by(p.seat)
	if boss:
		hurt(x * t / 0.4 * 0.5, mid(), 0)
		Vfx.impact("gelo", mid(), Vector3.UP, 1.5)
		return
	ice = x
	ice_t = 0.4
	freeze(t)


func frost(d: float) -> void:
	ice_t -= d
	if ice > 0 and ice_t <= 0 and not ghost:
		ice_t = 0.4
		Vfx.impact("gelo", mid(), Vector3.UP, 0.5)
		hurt(ice, mid(), 0)


func freeze(t: float) -> void:
	Rede.chill(self, t)
	if boss:
		return
	cold = t
	Vfx.impact("gelo", mid(), Vector3.UP, 1.5)
	for m in rig.meshes:
		m.set_instance_shader_parameter("tint", Vector3(0.7, 1.2, 1.9))


func _ready() -> void:
	add_to_group("foe")
	collision_layer = 4
	collision_mask = 1
	max_slides = 3
	floor_max_angle = deg_to_rad(60)
	side = [-1.0, 1.0].pick_random()
	yaw = randf() * TAU
	build()
	if elite and not boss:
		add_child(Caveira.new(self))


func build() -> void:
	var cs := CollisionShape3D.new()
	var sp := SphereShape3D.new()
	sp.radius = {rasgador = 0.7, cuspidor = 0.85, planador = 0.9, bruto = 1.15}.get(kind, k.get("rad", 0.7)) * size
	cs.shape = sp
	cs.position.y = sp.radius if not flies() else 0.0
	add_child(cs)
	if kind == "bruto" or kind == "cuspidor":
		var c2 := CollisionShape3D.new()
		c2.shape = sp
		c2.position.y = sp.radius * 1.7
		add_child(c2)
	rig = Rig.new()
	add_child(rig)
	rig.scale = Vector3.ONE * size
	shape()
	paint()
	rig.worn = true
	rig.fit.call_deferred()
	if not flies() and not k.has("legs"):
		fit_body(cs, sp.radius)
	if hot() and not flies():
		rig.stepped.connect(func(p: Vector3): World.me.thaw(p, 0.75 * size))
	if flies():
		global_position.y += 7
	else:
		rig.plant()
	Vfx.burst(World.me.biome.soil, World.me.on(global_position.x, global_position.z), 1.1 * size, 8, 7)
	Fx.ring(global_position + Vector3.UP * 0.3, k.glow, 2.2 * size, 0.7)
	Fx.sparks(global_position + Vector3.UP * 0.4, k.glow, 16, 7, 0.1, 0.7)
	Sfx.at("alien", global_position, -6, tone())


func fit_body(cs: CollisionShape3D, r: float) -> void:
	## O corpo que leva tiro acompanha a altura de verdade do modelo, dos pes a cabeca.
	var top := 0.0
	var inv := rig.body.global_transform.affine_inverse()
	for m in rig.meshes:
		if rig.body.is_ancestor_of(m):
			var b := (inv * m.global_transform) * m.mesh.get_aabb()
			top = maxf(top, b.end.y)
	top = (rig.tall + top) * size * 0.97
	if top < r * 2.2:
		return
	var c := CapsuleShape3D.new()
	c.radius = r
	c.height = top
	cs.shape = c
	cs.position.y = top / 2


func tone() -> float:
	return 0.75 if kind == "bruto" else 1.15


func shape() -> void:
	## Monta o corpo e as pernas de cada tipo.
	match kind:
		"rasgador":
			hound()
		"cuspidor":
			rig.start("cuspidor", 0.92)
			for x in [-1, 1]:
				rig.limb(Vector3(x * 0.5, -0.15, -0.3), Vector3(x * 0.78, 0, -0.3), 0.5, 0.5, ["thigh", "shin", "foot"], Vector3(x, 0.6, 0.35), int(x > 0), 0.12)
			for x in [-1, 1]:
				rig.limb(Vector3(x * 0.45, -0.2, 0.42), Vector3(x * 0.62, 0, 0.78), 0.42, 0.42, ["arm", "fore", "foot"], Vector3(x, 0.4, -0.3), int(x < 0), 0.12)
			rig.head.position = Vector3(0, 0.34, 0.44)
			rig.jaw_n = Node3D.new()
			rig.jaw_n.position = Vector3(0, -0.09, 0.0)
			rig.head.add_child(rig.jaw_n)
			rig.add(rig.jaw_n, "jaw")
			sac = rig.add(rig.body, "sac", Vector3(0, -0.24, 0.62))
			rig.beat = 0.18
			rig.stride = 0.5
			rig.gait = 0.6
			rig.lift = 0.22
		"bruto":
			rig.start("bruto", 1.5)
			for x in [-1, 1]:
				rig.limb(Vector3(x * 0.86, 0.36, 0.5), Vector3(x * 1.02, 0, 0.98), 0.95, 1.0, ["arm", "fore", "claw"], Vector3(x * 1.0, 0.1, -0.7), int(x > 0), 0.24).arm = true
			for x in [-1, 1]:
				rig.limb(Vector3(x * 0.34, -0.3, -0.6), Vector3(x * 0.5, 0, -0.68), 0.62, 0.62, ["thigh", "shin", "foot"], Vector3(x * 0.5, 0.2, 1), int(x < 0), 0.16)
			rig.head.position = Vector3(0, 0.55, 1.02)
			rig.jaw_n = Node3D.new()
			rig.jaw_n.position = Vector3(0, -0.13, 0.1)
			rig.head.add_child(rig.jaw_n)
			rig.add(rig.jaw_n, "jaw")
			rig.beat = 0.2
			rig.stride = 0.85
			rig.gait = 0.58
			rig.foot_w = 0.3
			rig.stepped.connect(func(p: Vector3): Sfx.at("land", p, -12, 0.6))
		"planador":
			rig.add_child(rig.body)
			rig.meshes.append(Lib.piece(rig.body, "alien/planador", "body", Pele.coat("planador", false, 0.42, 1.5)))


var rump: Node3D
var fires: Array[Lingua] = []
var ember := 0.0


func hound() -> void:
	## Cao de fogo: quatro patas em galope, juba e cauda em chamas.
	rig.start("rasgador", 1.0)
	rump = Node3D.new()
	rump.position = Vector3(0, 0, -0.12)
	rig.body.add_child(rump)
	rig.add(rump, "rump")
	for x in [-1, 1]:
		var g := rig.limb(Vector3(x * 0.15, 0.02, -0.24), Vector3(x * 0.19, 0, -0.42), 0.52, 0.5, ["thigh", "shin", "foot"], Vector3(x * 0.12, 0.25, 1), int(x > 0), 0.32)
		g.on = rump
		g.off = 0.0 if x < 0 else 0.1
	for x in [-1, 1]:
		var g := rig.limb(Vector3(x * 0.17, -0.04, 0.44), Vector3(x * 0.19, 0, 0.5), 0.46, 0.46, ["arm", "fore", "paw"], Vector3(x * 0.15, 0.05, -1), int(x < 0), 0.15)
		g.off = 0.52 if x < 0 else 0.64
	rig.head.position = Vector3(0, 0.4, 0.92)
	rig.jaw_n = Node3D.new()
	rig.jaw_n.position = Vector3(0, -0.035, 0.07)
	rig.head.add_child(rig.jaw_n)
	rig.add(rig.jaw_n, "jaw")
	rig.beat = 0.13
	rig.stride = 0.34
	rig.lift = 0.3
	rig.foot_w = 0.12
	rig.gait = 0.34
	rig.gallop = 1.0
	var up := func(z: float, s: float) -> Vector3: return Vector3(randf_range(-0.25, 0.25) * s, 1.0, -0.7)
	var a := []
	for i in 9:
		var z := 0.82 - i * 0.115
		a.append([Vector3(randf_range(-0.04, 0.04), lerpf(0.4, 0.17, i / 8.0), z), up.call(z, 1.0), lerpf(0.5, 0.26, i / 8.0) * randf_range(0.85, 1.15), lerpf(0.085, 0.055, i / 8.0)])
		if i < 5:
			for x in [-1, 1]:
				a.append([Vector3(x * 0.1, lerpf(0.33, 0.16, i / 5.0), z - 0.05), Vector3(x * 0.7, 0.8, -0.8), randf_range(0.26, 0.4), 0.06])
	fires.append(Lingua.make(a))
	rig.body.add_child(fires[0])
	a = []
	for i in 6:
		a.append([Vector3(0, 0.18, -0.02 - i * 0.09), Vector3(0, 0.8, -0.8), 0.22, 0.05])
	var way := [Vector3(0, 0.15, -0.6), Vector3(0, 0.22, -0.76), Vector3(0, 0.31, -0.9), Vector3(0, 0.38, -1.0)]
	for i in 4:
		a.append([way[i], Vector3(0, 0.75, -0.7), 0.3 + i * 0.12, 0.07 + i * 0.018])
	fires.append(Lingua.make(a))
	rump.add_child(fires[1])
	a = []
	for x in [-1, 1]:
		a.append([Vector3(x * 0.1, 0.13, -0.1), Vector3(x * 0.25, 0.75, -0.9), 0.3, 0.055])
	a.append([Vector3(0, 0.15, -0.08), Vector3(0, 0.8, -0.9), 0.36, 0.07])
	fires.append(Lingua.make(a))
	rig.head.add_child(fires[2])
	rig.stepped.connect(func(p: Vector3):
		if velocity.length() > 4 and randf() < 0.4:
			Vfx.puff(p + Vector3.UP * 0.06, Vector3.UP * 0.8, 0.05, 0.2, 0.35, Color.WHITE, true))


func hound_step(d: float, wind: bool, blow: bool) -> void:
	var w := rig.cycle * TAU
	var k := rig.going
	# A coluna dobra e estica a cada salto; parado, respira e abana a cauda.
	rump.rotation.x = -sin(w + 0.2) * 0.3 * k + sin(rig.time * 3.4) * 0.025 * (1 - k)
	rump.rotation.y = sin(rig.time * 2.2) * 0.1 * (1 - k)
	rig.crouch = lerpf(rig.crouch, 0.62 if wind else (-0.25 if blow and clock < 0.25 else 0.0), 1 - exp(-16 * d))
	rig.rear = lerpf(rig.rear, 0.62 if blow and clock < 0.2 else 0.0, 1 - exp(-18 * d))
	rig.head.position = Vector3(0, 0.4 - (0.14 if wind else 0.0) - sin(w + 1.4) * 0.05 * k, 0.92)
	if blow and clock < 0.25:
		for g in rig.legs.slice(2):
			g.t = minf(g.t, 0.5)
	var fury := 1.0 if wind or blow else 0.0
	for f in fires:
		f.drag(velocity, d, 0.085)
		f.set_instance_shader_parameter("fury", lerpf(float(f.get_instance_shader_parameter("fury") if f.get_instance_shader_parameter("fury") != null else 0.0), fury, 1 - exp(-10 * d)))
	ember -= d
	if ember <= 0:
		ember = randf_range(0.12, 0.3)
		var at := rig.body.global_transform * Vector3(randf_range(-0.1, 0.1), 0.45, randf_range(-0.9, 0.8))
		Fx.sparks(at, Color(1, 0.6, 0.2), 2, 1.6, 0.04, 0.8, Vector3.UP, 40, 1.5)
	if blow and clock < 0.12:
		Vfx.puff(rig.head.global_transform * Vector3(0, -0.02, 0.45), rig.global_basis.z * 5, 0.06, 0.4, 0.3, Color.WHITE, true, 2.0)


func hot() -> bool:
	## Criaturas de fogo derretem a neve por onde passam.
	return k.glow.r > 0.9 and k.glow.b < 0.35


func lost(d: float, gap: float) -> void:
	## Presa atras de uma parede ha muito tempo: cava e reaparece mais perto.
	if ghost:
		return
	away = away + d if gap > 16 and velocity.length() < k.speed * 0.45 and state == "chase" and not demo else 0.0
	if away < 5 or not target.alive:
		return
	away = 0
	var den := World.me.fort.den(target) if World.me.fort and target is Player else Vector3.INF
	for i in 8:
		var a := randf() * TAU
		var p := World.me.on(target.global_position.x + cos(a) * 15, target.global_position.z + sin(a) * 15) if den == Vector3.INF else den
		if den == Vector3.INF and World.me.rock_at(p.x, p.z) or World.me.up(p.x, p.z).y < 0.75:
			continue
		Vfx.burst(World.me.biome.soil, World.me.on(global_position.x, global_position.z), 1.1 * size, 10, 7)
		Vfx.burst(World.me.biome.soil, p, 1.1 * size, 12, 8)
		global_position = p + Vector3.UP * (k.get("fly", 7.0) if flies() else 0.2)
		reset_physics_interpolation()
		if not flies():
			rig.plant()
		return


var away := 0.0


func paint() -> void:
	# Cada planeta tinge a pele; os de elite sao avermelhados e maiores.
	var c := Vector3(1.5, 0.75, 0.55) if elite else Vector3.ONE
	if not elite and World.me:
		c = {neve = Vector3(1.25, 1.45, 1.7), areia = Vector3(1.35, 1.05, 0.75), sangue = Vector3(1.1, 1.0, 1.0)}.get(World.me.biome.soil, Vector3.ONE)
	for m in rig.meshes:
		m.set_instance_shader_parameter("tint", c)


var hunt_t := 0.0


func tame() -> bool:
	return true


func side_with() -> void:
	## Muda de lado: os outros viram o alvo e os tiros do jogador passam por ele.
	if dead or not is_inside_tree() or target is Alvo:
		return
	var p := Rede.by_seat(friend) if Rede.playing else (Player.squad[0] if Player.squad else target)
	for q in Player.squad:
		if q.seat == friend:
			p = q
	var a := Alvo.new(self, p)
	get_parent().add_child(a)
	a.global_position = p.global_position
	target = a
	remove_from_group("foe")
	add_to_group("friend")
	collision_layer = 0
	cold = 0
	bleed = 0
	burn = 0
	roxo = 0
	if is_instance_valid(pyre):
		pyre.queue_free()
	full *= 2
	hp = full
	go("chase")
	Marca.off(rig)
	Marca.put(rig, Marca.CALM, 0.3)
	Fx.ring(global_position + Vector3.UP * 0.3, Marca.CALM, 3.5, 0.8)
	Fx.sparks(mid(), Marca.CALM, 30, 6, 0.08, 1.1)
	Sfx.at("flauta", mid(), 4)
	if p.hud:
		p.hud.say("Uma criatura agora luta por você")


func hunt(d: float) -> void:
	if friend >= 0:
		return
	if ghost:
		rest = 9.0       # quem escolhe os golpes e o PC que comanda
		return
	## Com dois jogadores, vai atras do mais perto que esta de pe.
	if demo or state in ["wind", "hit"]:
		return
	if not boss and Antena.me and Antena.me.working():
		# Barulho do conserto: larga tudo e vai no satelite, ou em quem estiver mais perto.
		hunt_t -= d
		if hunt_t <= 0:
			hunt_t = randf_range(0.5, 0.9)
			var q := Antena.me.calls(self)
			if q:
				target = q
		if target is Isca:
			return
	if Player.squad.size() + Player.allies.size() < 2:
		return
	hunt_t -= d
	if hunt_t > 0 and target.alive:
		return
	hunt_t = randf_range(0.8, 1.4)
	for p in Player.squad + Player.allies:
		if p == target or not p.alive:
			continue
		if not target.alive or p.global_position.distance_to(global_position) < target.global_position.distance_to(global_position) * 0.75:
			target = p


func nearest() -> Player:
	var best: Player = null
	for p in Player.squad + Player.allies:
		if p.alive and (not best or p.global_position.distance_squared_to(global_position) < best.global_position.distance_squared_to(global_position)):
			best = p
	return best if best else Player.squad[0]


func prey() -> Array:
	## Todos que um golpe em area pode pegar.
	if target is Isca:
		return Player.squad + [target] as Array
	return Player.squad + Player.allies if Player.squad.size() + Player.allies.size() > 1 and not demo and friend < 0 else [target]


func sees() -> bool:
	var q := PhysicsRayQueryParameters3D.create(mid() + Vector3.UP * 0.5, target.global_position + Vector3.UP * 1.2, 1)
	return get_world_3d().direct_space_state.intersect_ray(q).is_empty()


func _physics_process(d: float) -> void:
	if dead:
		return
	if cold > 0:
		cold -= d
		frost(d)
		if dead:
			return
		velocity = Vector3(0, velocity.y - 26 * d, 0) if not flies() else Vector3.ZERO
		move_and_slide()
		if cold <= 0:
			ice = 0
			paint()
		return
	var late := 1.0
	if lag > 0:
		lag -= d
		late = lag_k
		d *= late
	clock += d
	rest -= d
	hunt(d)
	leave_alone(d)
	smolder(d)
	if dead:
		return
	if bleed > 0:
		bleed_t -= d
		if bleed_t <= 0:
			bleed_t = 0.35
			var b := minf(bleed, maxf(bleed * 0.25, 4 * maxf(target.power, 1)))
			bleed -= b
			hurt(b, mid(), 0)
			if dead:
				return
	push = push.lerp(Vector3.ZERO, 1 - exp(-5 * d))
	var to := target.global_position - global_position
	var gap := Vector2(to.x, to.z).length()
	var dir := Vector3(to.x, 0, to.z).normalized()
	if World.me.fort and not boss:
		# Dentro da base o caminho e pelos corredores, nao pela parede.
		var q := World.me.fort.way(global_position, target.global_position)
		if q != Vector3.INF:
			dir = ((q - global_position) * Vector3(1, 0, 1)).normalized()
			gap = maxf(gap, 21)
	var move: Vector3 = fly(d, to, gap, dir) if flies() else walk(d, to, gap, dir)
	if not flies() and state != "hit":
		move = World.me.skirt(global_position, move, size)
	move *= late
	var grip := 1 - exp(-9 * d)
	velocity.x = lerpf(velocity.x, move.x + push.x + pull.x, grip)
	velocity.z = lerpf(velocity.z, move.z + push.z + pull.z, grip)
	if flies():
		velocity.y = lerpf(velocity.y, move.y + push.y + pull.y, grip)
	else:
		velocity.y -= 26 * d
		# Escala rochas e troncos quando algo bloqueia o caminho.
		if is_on_wall() and move.length() > 1 and not World.me.pit_at(global_position.x, global_position.z) and not (World.me.teia and global_position.y > World.me.h(global_position.x, global_position.z) + 9):
			velocity.y = maxf(velocity.y, 6.5)
			stuck += d
		else:
			stuck = 0
	pull = Vector3.ZERO
	go_on(d, gap)
	if not boss:
		lost(d, gap)
	var low := World.me.h(global_position.x, global_position.z)
	if World.me.pit_at(global_position.x, global_position.z):
		if global_position.y < low - 10:
			lost_below()
	elif World.me.rare and Vector2(global_position.x, global_position.z).length() > World.RIM - 3:
		if global_position.y < -70:
			lost_below()
	elif global_position.y < low - 3:
		global_position.y = low + 1


const FAR := 200.0          # alem disso, a criatura desiste e some
static var spit_at := 0      # quadro em que o proximo cuspidor pode atirar


static func turn_to_spit() -> bool:
	## Varios cuspidores juntos se revezam, em vez de cobrir a area de uma vez.
	var now := Engine.get_physics_frames()
	if now < spit_at and spit_at - now < 120:
		return false
	spit_at = now + 54
	return true


static var near_n := 0      # quantas criaturas pensam neste quadro
var turn := randi() % 8     # reparte as contas pesadas entre os quadros
var alone := 0.0
var ground_y := 0.0


func go_on(d: float, gap: float) -> void:
	## Colisao completa custa caro: so em alguns quadros. Nos outros, anda leve colado no chao.
	turn += 1
	var each := 1 if boss or demo or state == "hit" and gap < 12 else (1 if gap < 14 else (2 if gap < 50 else 4))
	if turn % each == 0 or each == 1:
		move_and_slide()
		ground_y = World.me.h(global_position.x, global_position.z)
		return
	var p := global_position + velocity * d
	if not flies() and is_on_floor():
		velocity.y = 0
		var y := World.me.h(p.x, p.z)
		p.y = global_position.y + y - ground_y
		ground_y = y
	global_position = p


func leave_alone(d: float) -> void:
	## Longe de todos: some, e a forca gasta volta para o diretor.
	if boss or demo or ghost or target is Isca:
		return
	for q in Player.squad:
		if q.global_position.distance_squared_to(global_position) < FAR * FAR:
			alone = 0
			return
	alone += d
	if alone > 1.0 and not dead:
		dead = true
		remove_from_group("foe")
		collision_layer = 0
		if target and target.game:
			target.game.credits += k.cost * 0.6
		queue_free()


func lost_below() -> void:
	## Caiu em um buraco sem fundo ou para fora do mapa raro.
	if ghost:
		return
	if boss:
		# Chefe nao morre de graca: escala de volta, machucado.
		var o := World.me.on(target.global_position.x, target.global_position.z) if is_instance_valid(target) else World.me.on(0, 0)
		var q := Vector3(global_position.x, 0, global_position.z)
		for p in World.me.pits:
			if Vector2(q.x - p.x, q.z - p.y).length() < p.z + 6:
				var v := (Vector2(o.x, o.z) - Vector2(p.x, p.y)).normalized() * (p.z + 12)
				o = World.me.on(p.x + v.x, p.y + v.y)
		global_position = o + Vector3.UP * 0.5
		velocity = Vector3.ZERO
		reset_physics_interpolation()
		hurt(full * 0.05, mid(), 0)
		return
	Sfx.at("die", global_position, 0, tone() * 0.8)
	if Proezas.me:
		Proezas.me.cliff(self)
	hurt(99999, mid(), 0)


func holds(_p: Player) -> bool:
	return false


func pins() -> bool:
	return false


func hold_at(_p: Player) -> Vector3:
	return global_position


func walk(d: float, to: Vector3, gap: float, dir: Vector3) -> Vector3:
	var move := Vector3.ZERO
	if demo and state == "chase":
		return puppet(d)
	match state:
		"spawn", "stagger":
			if clock > ((0.7 if kind != "bruto" else 1.3) if state == "spawn" else 0.4):
				go("chase")
		"chase":
			var want := dir
			if not target.alive:
				want = -dir
			elif kind == "cuspidor":
				if gap < 9:
					want = -dir
				elif gap < 20:
					want = dir.cross(Vector3.UP) * side
			else:
				want = (dir + dir.cross(Vector3.UP) * side * clampf((gap - 5) * 0.05, 0, 0.5)).normalized()
			if gap > k.reach * 0.6 or kind == "cuspidor":
				move = want * k.speed
			face(dir, d, 8)
			var ok: bool = gap < k.reach * (1.0 if kind != "bruto" else 3.2) and absf(to.y) < (3.5 if kind != "cuspidor" else 14.0)
			if ok and rest <= 0 and target.alive and (kind != "cuspidor" or sees() and turn_to_spit()):
				go("wind")
				Sfx.at("alien", global_position, -5, {rasgador = 1.35, cuspidor = 1.0, bruto = 0.6}[kind])
				if kind == "bruto":
					move_id = "slam" if gap < 5.5 else "charge"
					Sfx.at("growl", global_position, 0, 0.8)
					charge_dir = dir
					Fx.sparks(global_position + Vector3.UP * 0.3, Color(1, 0.4, 0.1), 14, 6, 0.12, 0.6)
		"wind":
			var t: float = {rasgador = 0.34, cuspidor = 0.6, bruto = 0.75}[kind]
			face(dir, d, 9 if kind != "bruto" else 4)
			if kind == "bruto":
				charge_dir = Vector3(sin(yaw), 0, cos(yaw))
			elif kind == "rasgador":
				move = dir * k.speed * 0.35
			if clock > t:
				go("hit")
		"hit":
			match kind:
				"rasgador":
					if clock < 0.16:
						move = dir * k.speed * 1.9
					if not struck and clock > 0.1:
						struck = true
						# De cima (teto da capsula, pedra) a garra ainda alcanca: nao existe canto seguro.
						if gap < k.reach + 0.6 and to.y > -3.3 and to.y < 2.2:
							target.hit(dmg, global_position, 4.0, Player.hot(k.glow))
					if clock > 0.4:
						wait(0.45, 1.1)
				"cuspidor":
					if not struck:
						struck = true
						var b := Orb.new()
						b.arc(global_position + Vector3.UP * 1.9 * size + dir, target.global_position + target.velocity * 0.45, 1.0, dmg, 2.8, k.glow, target)
						get_parent().add_child(b)
						Sfx.at("spit", global_position, -2)
					if clock > 0.5:
						wait(3.4, 5.4)
				"bruto" when move_id == "slam":
					if not struck and clock > 0.1:
						struck = true
						var p := global_position + charge_dir * 1.9 * size
						Vfx.burst(World.me.biome.soil, World.me.on(p.x, p.z), 2.6 * size, 16, 10)
						Fx.ring(World.me.on(p.x, p.z) + Vector3.UP * 0.2, k.glow, 4 * size, 0.45)
						Fx.jolt(0.6, p)
						World.me.wreck(p, 2.4 * size, 110)
						barge(p, 2.8 * size, 0.5)
						Sfx.at("stomp", p, 0)
						for t: Player in prey():
							if Vector2(t.global_position.x - p.x, t.global_position.z - p.z).length() < 3.6 * size and t.global_position.y - p.y < 1.5:
								t.hit(dmg * 1.1, p, 13, Player.hot(k.glow))
					if clock > 0.75:
						wait(0.8, 1.6)
				"bruto":
					move = charge_dir * 17
					if not struck and gap < 2.4 * size and absf(to.y) < 2.5:
						struck = true
						target.hit(dmg, global_position, 14, Player.hot(k.glow))
						Fx.jolt(0.5)
					if fmod(clock, 0.1) < d:
						Vfx.impact(World.me.biome.soil, World.me.on(global_position.x, global_position.z), Vector3.UP, 1.0)
						barge(global_position + charge_dir * 1.4, 1.4 * size, 0.25)
					if clock > 1.0 or (is_on_wall() and clock > 0.25):
						World.me.wreck(global_position + charge_dir * 1.6, 1.8, 170)
						Sfx.at("stomp", global_position, -6)
						wait(1.0, 1.9)
	return move


func fly(d: float, to: Vector3, gap: float, dir: Vector3) -> Vector3:
	var goal := target.global_position + Vector3(cos(phase), 0, sin(phase)) * 13 + Vector3.UP * 7.5
	phase += d * 0.55 * side
	var move: Vector3 = (goal - global_position).limit_length(1) * k.speed
	if demo and state == "chase":
		return puppet(d)
	match state:
		"spawn":
			if clock > 0.8:
				go("chase")
		"stagger":
			move = Vector3.DOWN * 2
			if clock > 0.4:
				go("chase")
		"chase":
			if rest <= 0 and gap < k.reach and target.alive and sees():
				go("wind")
		"wind":
			move *= 0.3
			face(dir, d, 9)
			if clock > 0.45:
				go("hit")
		"hit":
			move *= 0.3
			face(dir, d, 9)
			if clock > struck_n * 0.16 and struck_n < 3:
				struck_n += 1
				var b := Orb.new()
				var from := global_position + dir
				var aimed := target.global_position + Vector3.UP * 1.1 + target.velocity * gap / 24 * 0.6
				b.straight(from, (aimed - from).normalized() * 24, dmg * 0.7, k.glow, target)
				get_parent().add_child(b)
				Sfx.at("spit", global_position, -8, 1.7)
			if struck_n >= 3 and clock > 0.6:
				struck_n = 0
				wait(1.6, 3.0)
	if state in ["chase", "spawn"]:
		var v := Vector3(velocity.x, 0, velocity.z)
		if v.length() > 1:
			face(v.normalized(), d, 5)
	return move


var struck_n := 0


func puppet(d: float) -> Vector3:
	## Manequim da galeria: parado, andando em circulo ou repetindo um golpe.
	if demo == "run":
		var c := Vector3(-global_position.z, 0, global_position.x).normalized() - global_position * Vector3(1, 0, 1) * 0.02
		if global_position.length() < 4:
			c = Vector3(sin(yaw), 0, cos(yaw))
		face(c.normalized(), d, 5)
		return c.normalized() * k.speed
	var hover := (Vector3.UP * (3.0 + sin(clock * 2) * 0.3 - global_position.y) * 2) if flies() else Vector3.ZERO
	if demo == "idle" or clock < 0.9:
		return hover
	match demo:
		"spawn": go("spawn")
		"stagger":
			flash = 1
			push = -Vector3(sin(yaw), 0, cos(yaw)) * 5
			go("stagger")
		"freeze":
			clock = -2.5
			freeze(1.8)
		_:
			go("wind")
			move_id = demo
			charge_dir = Vector3(sin(yaw), 0, cos(yaw))
	return hover


func go(s: String) -> void:
	state = s
	clock = 0
	struck = false
	Rede.mark(self)


func wait(a: float, b: float) -> void:
	go("chase")
	rest = randf_range(a, b)


func face(dir: Vector3, d: float, speed: float) -> void:
	yaw = lerp_angle(yaw, atan2(dir.x, dir.z), 1 - exp(-speed * d))


var idle_d := 0.0
var beat_ := randi() % 6
var lit := -1.0
var shades := true


func thrift(d: float) -> float:
	## Quem esta longe ou fora da tela se anima menos vezes. Devolve o tempo a animar, ou 0 para pular.
	idle_d += d
	beat_ += 1
	var best := 1e9
	var seen_ := false
	for q in Player.squad:
		var g := q.global_position.distance_squared_to(global_position)
		best = minf(best, g)
		if g < 100 or not q.remote and is_instance_valid(q.cam) and q.cam.is_position_in_frustum(global_position + Vector3.UP * size):
			seen_ = true
	var each := 1 if boss or demo or state == "spawn" else (4 if not seen_ else (1 if best < 900 else (2 if best < 3600 else 3)))
	if beat_ % 20 == 0 and not demo and not boss:
		var on := best < Cfg.much([225.0, 625.0, 1600.0, 3600.0])
		if on != shades:
			shades = on
			for m in rig.meshes:
				m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if on else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	if beat_ % each:
		return 0.0
	var t := minf(idle_d, 0.12)
	idle_d = 0
	return t


func _process(d: float) -> void:
	if dead:
		return
	d = thrift(d)
	if lag > 0:
		d *= lag_k
	if d <= 0:
		return
	flash = maxf(flash - d * 8, 0)
	if flash != lit:
		lit = flash
		rig.show_flash(flash)
	var old := rig.rotation.y
	rig.rotation.y = yaw
	if flies():
		var turn_ := wrapf(yaw - old, -PI, PI) / maxf(d, 0.001)
		rig.rotation.z = lerpf(rig.rotation.z, clampf(turn_ * 0.35, -0.9, 0.9), 1 - exp(-5 * d))
		rig.rotation.x = lerpf(rig.rotation.x, clampf(-velocity.y * 0.05, -0.5, 0.5), 1 - exp(-5 * d))
		phase_w += d * (7.0 + velocity.length() * 0.35)
		for m in rig.meshes:
			m.set_instance_shader_parameter("phase", phase_w)
		arms(d)
		return
	var sw := 0.0
	if state == "wind":
		sw = -smoothstep(0, 0.3, clock)
	elif state == "hit":
		sw = 1.0 if clock < 0.22 or kind == "bruto" and move_id != "slam" else 0.0
	rig.swing = lerpf(rig.swing, sw, 1 - exp(-(28 if state == "hit" else 12) * d))
	rig.jaw = lerpf(rig.jaw, 1.0 if state in ["wind", "hit"] else 0.0, 1 - exp(-14 * d))
	rig.look = target.global_position + Vector3.UP * 1.2
	arms(d)
	rig.animate(d, velocity)


func arms(d: float) -> void:
	var wind := state == "wind"
	var blow := state == "hit"
	match kind:
		"rasgador":
			hound_step(d, wind, blow)
		"cuspidor":
			var puffed := 1.0 + (0.75 * smoothstep(0, 0.6, clock) if wind else 0.0) + sin(rig.time * 2.6) * 0.06
			if blow:
				puffed = 0.7
			sac.scale = sac.scale.lerp(Vector3.ONE * puffed, 1 - exp(-18 * d))
		"bruto":
			# Bate no peito quando surge, ergue os punhos antes de golpear.
			var up := wind and move_id == "slam"
			var chest := state == "spawn" or state == "chase" and beat_n > 0
			rig.rear = lerpf(rig.rear, 1.0 if up or chest else 0.0, 1 - exp(-9 * d))
			for i in 2:
				var g := rig.legs[i]
				var x := -1.0 if i == 0 else 1.0
				rig.grip(g, up or chest)
				g.rate = 16.0
				if up:
					g.goal = Vector3(x * 0.45, 1.9, 0.9)
				elif chest:
					g.goal = Vector3(x * (0.35 if sin(rig.time * 22 + i * PI) > 0 else 0.9), 0.15, 1.35)


var phase_w := randf() * 6


func take(amount: float, impulse: Vector3, at: Vector3, crit := false) -> void:
	if dead or amount <= 0:
		return
	push += impulse / size / size
	if not flies() and not boss:
		velocity.y += maxf(impulse.y, 0) / size
	if rig.legs.size():
		rig.bob_v -= 1.6 / size
	if amount > full * 0.28 and state not in ["spawn", "hit", "down"] and not boss and not ghost:
		go("stagger")
	hurt(amount, at, 1 if crit else 0)


func hurt(amount: float, at: Vector3, style: int) -> void:
	flash = 1
	seen = 4
	Fx.number(at + Vector3.UP * 0.5, amount, style)
	if ghost:
		hp = maxf(hp - amount, 1)
		Rede.harm(self, amount, at, style)
		return
	hp -= amount
	if hp <= 0 and not dead:
		dead = true
		Rede.slain(self)
		die()


func die() -> void:
	remove_from_group("foe")
	collision_layer = 0
	if Proezas.me and not demo:
		Proezas.me.slain(self)
	killed.emit(self)
	if negro > 0:
		# O fogo preto procura o proximo.
		for e: Foe in get_tree().get_nodes_in_group("foe"):
			if not e.dead and e.friend < 0 and not e.spared() and e.mid().distance_to(mid()) < 7:
				Fx.beam(mid(), e.mid(), Mutagen.NEGRO, 0.12, 0.3)
				e.blacken(negro_by, 5.0)
	for f in fires:
		f.create_tween().tween_method(func(x: float): f.set_instance_shader_parameter("melt", x), 0.0, 1.0, 0.5)
	rig.show_flash(0)
	Sfx.at("die", global_position, -3, 0.7 if kind == "bruto" else 1.0)
	Fx.sparks(mid(), k.glow, 20, 9 * size, 0.13, 0.8)
	for i in 5:
		Vfx.puff(mid(), Vfx.around(Vector3.UP, 1.0) * 3, 0.15, 0.55 * size, 0.7, (k.glow as Color).darkened(0.35))
	Fx.flash(mid(), k.glow, 1.2 * size, 0.2)
	var t := create_tween().set_parallel()
	var drop := World.me.h(global_position.x, global_position.z)
	if flies():
		t.tween_property(self, "global_position:y", drop + 0.4, 0.7).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD)
		t.tween_property(rig, "rotation:z", rig.rotation.z + 5.0, 0.7)
	else:
		var v := push * 0.5 + velocity * 0.25
		t.tween_method(func(x: float):
			rig.curl = x
			global_position += Vector3(v.x, 0, v.z) * get_process_delta_time() * (1 - x)
			rig.animate(get_process_delta_time(), Vector3.ZERO), 0.0, 1.0, 0.5).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_BACK)
	t.chain().tween_interval(0.6)
	t.chain().tween_method(rig.melt, 0.0, 1.0, 0.8)
	t.chain().tween_callback(queue_free)

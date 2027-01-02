extends Node
## Conta do jogador: XP e nivel que ficam guardados entre as partidas.

signal changed
const FILE := "user://conta.cfg"
var xp := 0.0
var kills := 0
var runs := 0
var finals := {}          # finais ja vistos
var ends := 0               # quantas vezes ja viu um final: cinco liberam o teleporte da Atlas
var orbit := 0              # planeta em volta do qual a estacao ficou
var paz := false            # Protetor da Paz consertado: libera ele e a Terra
var lascas := 0             # Lascas da Jura: tres liberam o Reino do Juramento
var reino := false          # a rota do Reino ja foi aberta
var debt := 0               # nanites devidos a Atlas
var told_ := false          # ja avisou que o teleporte abriu
var met := {}             # chefes secretos ja enfrentados: so entao entram na galeria
var first := false        # este final foi o primeiro de todos
var mol := {}               # estrutura molecular: personagem -> atributo -> pontos
var eqp := {}               # equipamentos: personagem -> quadrado -> peca
var run := 0.0            # XP ganho na partida atual
var before := 0.0         # XP da conta quando a partida comecou


func _ready() -> void:
	var f := ConfigFile.new()
	if f.load(FILE) == OK:
		xp = f.get_value("conta", "xp", 0.0)
		kills = f.get_value("conta", "abates", 0)
		runs = f.get_value("conta", "partidas", 0)
		finals = f.get_value("conta", "finais", {})
		met = f.get_value("conta", "enfrentados", {})
		# Conta de antes da Atlas 40: quem ja zerou ja enfrentou os chefes do caminho.
		if finals and not f.has_section_key("conta", "chefes"):
			for k in ["colosso", "soberana", "yeti", "verme", "urso", "tubarao", "draco", "draco2"]:
				met[k] = true
			if "terra" in finals:
				met["apex"] = true
		# Conta antiga: cada final ja visto vale um.
		ends = f.get_value("conta", "vezes", finals.keys().filter(func(i): return i in ["topo", "rei"]).size())
		orbit = f.get_value("conta", "orbita", 0)
		debt = f.get_value("conta", "debito", 0)
		paz = f.get_value("conta", "paz", false)
		lascas = clampi(f.get_value("conta", "lascas", 0), 0, 3)
		reino = f.get_value("conta", "reino", false)
		told_ = f.get_value("conta", "avisado", false)
		mol = f.get_value("conta", "molecula", {})
		eqp = f.get_value("conta", "equipamentos", {})


func save() -> void:
	var f := ConfigFile.new()
	f.set_value("conta", "xp", xp)
	f.set_value("conta", "abates", kills)
	f.set_value("conta", "partidas", runs)
	f.set_value("conta", "finais", finals)
	f.set_value("conta", "enfrentados", met)
	f.set_value("conta", "chefes", true)
	f.set_value("conta", "vezes", ends)
	f.set_value("conta", "orbita", orbit)
	f.set_value("conta", "debito", debt)
	f.set_value("conta", "paz", paz)
	f.set_value("conta", "lascas", lascas)
	f.set_value("conta", "reino", reino)
	f.set_value("conta", "avisado", told_)
	f.set_value("conta", "molecula", mol)
	f.set_value("conta", "equipamentos", eqp)
	f.save(FILE)


func begin() -> void:
	run = 0
	before = xp
	runs += 1


func earn(x: float) -> void:
	run += x
	xp += x
	kills += 1
	changed.emit()


func mundos(diff := 1) -> Array:
	## Os mundos que da para escolher no comeco, pelo numero do seletor. Na Brisa o Reino nao abre; no Explorador ele esta sempre aberto.
	return range(7) + ([7] if paz else []) + ([8] if diff != 0 and (reino or Game.DIFF[diff].has("free")) else [])


func done() -> bool:
	## Ja zerou alguma vez, em qualquer dificuldade.
	return not finals.is_empty() or ["galinha", "cubo", "calice", "noite"].any(func(i): return i in Feats.have)


func seen(id: String) -> void:
	first = not done()
	finals[id] = true
	if id in ["topo", "rei", "abandono", "terra", "jura", "guardiao"]:
		ends += 1
	save()


func meet(id: String) -> void:
	## A luta comecou. Vale mesmo para quem perder, e nao conta como ter zerado.
	if id not in met:
		met[id] = true
		save()


func knows(id: String) -> bool:
	return id in met or id in finals or id == "rei" and "lua" in finals


static func need(n: int) -> float:
	## XP para passar do nivel n ao seguinte.
	## Para de crescer no 55: dali ate o 100 cada nivel pede o mesmo.
	return 500.0 + 260.0 * (mini(n, 55) - 1)


static func rank(total: float) -> Array:
	## [nivel, xp dentro dele, xp que ele pede]
	var n := 1
	while total >= need(n):
		total -= need(n)
		n += 1
	return [n, total, need(n)]

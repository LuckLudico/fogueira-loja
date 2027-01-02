class_name World
extends Node3D
## Fase gerada: relevo com platos, floresta alienigena, ruinas, ceu e luz.

const SIZE := 1080.0
const N := 721
var org_z := -SIZE / 2           # onde a malha comeca em z; o Topo do Mundo cresce para tras
var rows_z := N
const STEP := 1.5
const PLAY := 440.0
const MORE := 4.6               # quanto a area cresceu em relacao aos primeiros mapas
const FAR := 1800.0            # ate onde vai o chao distante
const WIDE := 20.0             # malha do chao distante
const FN := 181
const RIM := 462.0             # beirada do mapa raro, no ombro do gigante
const DROP := 2070.0            # altura do ombro
const BARE := 2160              # mapa de terra exposta: 2 pontos por metro
const BIOMES := [
	{name = "Mata do Sussurro", boss = "colosso", bosses = ["colosso", "soberana"], peril = "veneno", soil = "terra", step = "step", deep = 0.35, under = Color(0.45, 0.42, 0.4), relief = "platos", lake = "agua", cap = 0.0, weather = {n = 420, fall = Vector3(0.25, 0.12, 0.2), color = Color(1, 0.9, 0.5), glow = 1.8, size = 0.035, wave = 1.2}, zenith = Color(0.13, 0.3, 0.47), mid = Color(0.38, 0.62, 0.68), horizon = Color(0.86, 0.83, 0.66), cloud = Color(0.98, 0.93, 0.84), sun = Color(1, 0.89, 0.7), sun_rot = Vector3(-38, 150, 0), ambient = Color(0.42, 0.55, 0.66), fog = Color(0.55, 0.69, 0.68), grass_a = Color(0.2, 0.32, 0.22), grass_b = Color(0.42, 0.5, 0.24), dirt = Color(0.4, 0.31, 0.24), rock_a = Color(0.33, 0.37, 0.41), rock_b = Color(0.52, 0.52, 0.5), leaf_a = Color(0.16, 0.42, 0.34), leaf_b = Color(0.5, 0.58, 0.24), air = [Color(0.3, 0.52, 0.22), Color(0.86, 0.66, 0.24), 240], trees = ["tree_a", "tree_b", "tree_a", "tree_f", "tree_f", "tree_d", "tree_b", "tree_e"], forest = 640, cover = {grass = 1.5, tall = 0.2, fern = 0.075, bush = 0.028, taioba = 0.03, sino = 0.012, trevo = 0.05, flower = 0.028, shroom = 0.009, twigs = 0.04, pebbles = 0.03}, logs = 90, stumps = 40},
	{name = "Ermo Branco", boss = "yeti", peril = "frio", soil = "neve", step = "snow", deep = 1.0, under = Color(0.5, 0.62, 0.85), relief = "neve", lake = "gelo", cap = 0.95, weather = {n = 2600, fall = Vector3(2.6, -2.4, 0.9), color = Color(1, 1, 1), glow = 1.0, size = 0.05, wave = 0.5}, zenith = Color(0.2, 0.32, 0.52), mid = Color(0.52, 0.66, 0.8), horizon = Color(0.86, 0.88, 0.92), cloud = Color(0.95, 0.96, 1.0), sun = Color(1, 0.92, 0.82), sun_rot = Vector3(-27, 140, 0), ambient = Color(0.5, 0.62, 0.86), fog = Color(0.72, 0.8, 0.9), grass_a = Color(0.76, 0.83, 0.93), grass_b = Color(0.93, 0.95, 0.98), dirt = Color(0.66, 0.75, 0.88), rock_a = Color(0.25, 0.29, 0.38), rock_b = Color(0.44, 0.49, 0.58), leaf_a = Color(0.1, 0.27, 0.3), leaf_b = Color(0.2, 0.38, 0.36), air = [Color(0.16, 0.34, 0.32), Color(0.4, 0.3, 0.2), 40], trees = ["tree_c", "tree_c", "tree_c", "tree_g", "tree_g", "tree_h", "tree_e"], forest = 520, cover = {snowlump = 0.003, geada = 0.045, baga = 0.012, cristais = 0.011, drygrass = 0.05, pebbles = 0.012, twigs = 0.012, drybush = 0.01}, logs = 45, stumps = 26},
	{name = "Mar de Areia", boss = "verme", peril = "calor", soil = "areia", step = "dirt", deep = 0.75, under = Color(0.68, 0.56, 0.46), relief = "dunas", lake = "", cap = 0.5, weather = {n = 1100, fall = Vector3(11, -0.7, 4), color = Color(0.95, 0.8, 0.55), glow = 0.9, size = 0.02, wave = 0.3, streak = 14.0}, zenith = Color(0.16, 0.32, 0.5), mid = Color(0.55, 0.66, 0.68), horizon = Color(0.97, 0.83, 0.6), cloud = Color(1.0, 0.93, 0.82), sun = Color(1, 0.88, 0.66), sun_rot = Vector3(-42, 110, 0), ambient = Color(0.62, 0.6, 0.66), fog = Color(0.9, 0.76, 0.58), grass_a = Color(0.78, 0.58, 0.35), grass_b = Color(0.9, 0.73, 0.47), dirt = Color(0.8, 0.6, 0.38), rock_a = Color(0.5, 0.29, 0.22), rock_b = Color(0.74, 0.5, 0.34), leaf_a = Color(0.55, 0.5, 0.2), leaf_b = Color(0.75, 0.6, 0.28), trees = ["cacto", "cacto", "tree_i", "tree_i", "tree_j", "tree_k", "tree_k", "tree_e"], forest = 260, cover = {aloe = 0.016, pera = 0.009, rolante = 0.0006, drygrass = 0.16, drybush = 0.02, pebbles = 0.035, twigs = 0.006}, logs = 12, stumps = 8},
	{name = "Planalto Rubro", boss = "urso", soil = "terra", step = "step", deep = 0.4, under = Color(0.5, 0.42, 0.42), relief = "canion", lake = "magma", cap = 0.0, weather = {n = 700, fall = Vector3(0.9, 0.7, 0.4), color = Color(1, 0.45, 0.12), glow = 3.0, size = 0.03, wave = 0.9}, zenith = Color(0.2, 0.17, 0.36), mid = Color(0.62, 0.38, 0.44), horizon = Color(0.98, 0.68, 0.45), cloud = Color(1.0, 0.8, 0.68), sun = Color(1, 0.82, 0.62), sun_rot = Vector3(-36, 115, 0), ambient = Color(0.62, 0.6, 0.82), fog = Color(0.74, 0.6, 0.62), peril = "calor", grass_a = Color(0.40, 0.04, 0.06), grass_b = Color(0.62, 0.09, 0.10), dirt = Color(0.42, 0.2, 0.18), rock_a = Color(0.36, 0.33, 0.42), rock_b = Color(0.66, 0.52, 0.46), leaf_a = Color(0.62, 0.2, 0.16), leaf_b = Color(0.85, 0.52, 0.2), trees = ["giga_a", "giga_b", "giga_c", "giga_a"], low = ["tree_s", "tree_s", "tree_s", "tree_p", "tree_l", "tree_s", "tree_q", "tree_m", "tree_p", "tree_r", "tree_s", "tree_d"], forest = 260, air = [Color(0.8, 0.26, 0.14), Color(0.98, 0.62, 0.22), 300], cover = {grass = 1.3, tall = 0.16, fern = 0.045, bush = 0.018, espiral = 0.016, urna = 0.012, coral = 0.011, brasinha = 0.03, flower = 0.012, twigs = 0.04, pebbles = 0.04, drybush = 0.008}, logs = 70, stumps = 34},
	{name = "Mar das Mil Ilhas", boss = "tubarao", peril = "veneno", soil = "areia", step = "dirt", deep = 0.55, under = Color(0.7, 0.62, 0.52), relief = "ilhas", lake = "agua", sea = 0.4, cap = 0.25, weather = {n = 500, fall = Vector3(1.6, 0.05, 0.6), color = Color(0.85, 1, 1), glow = 1.1, size = 0.028, wave = 0.9}, zenith = Color(0.05, 0.28, 0.56), mid = Color(0.26, 0.64, 0.8), horizon = Color(0.78, 0.93, 0.92), cloud = Color(1.0, 0.99, 0.96), sun = Color(1, 0.94, 0.8), sun_rot = Vector3(-46, 60, 0), ambient = Color(0.5, 0.66, 0.76), fog = Color(0.62, 0.83, 0.88), grass_a = Color(0.3, 0.44, 0.22), grass_b = Color(0.56, 0.62, 0.3), dirt = Color(0.88, 0.78, 0.56), rock_a = Color(0.3, 0.36, 0.4), rock_b = Color(0.6, 0.6, 0.54), leaf_a = Color(0.14, 0.46, 0.3), leaf_b = Color(0.5, 0.66, 0.26), air = [Color(0.42, 0.62, 0.26), Color(0.95, 0.6, 0.62), 90], trees = ["tree_i", "tree_i", "tree_n", "tree_n", "tree_o", "tree_o", "tree_i"], forest = 300, cover = {grass = 0.8, tall = 0.07, fern = 0.03, taioba = 0.016, flower = 0.018, pebbles = 0.03, coral = 0.02, anemona = 0.02, alga = 0.09, estrela = 0.006}, logs = 22, stumps = 6},
	{name = "Deserto de Sangue", boss = "draco", peril = "calor", soil = "sangue", step = "dirt", deep = 0.6, under = Color(0.5, 0.36, 0.36), relief = "rubro", lake = "", cap = 0.35, weather = {n = 900, fall = Vector3(5.5, -0.5, 2.4), color = Color(1, 0.28, 0.2), glow = 1.4, size = 0.024, wave = 0.6, streak = 5.0}, zenith = Color(0.17, 0.09, 0.14), mid = Color(0.46, 0.24, 0.25), horizon = Color(0.88, 0.52, 0.4), cloud = Color(0.74, 0.46, 0.43), sun = Color(1, 0.74, 0.62), sun_rot = Vector3(-34, 200, 0), ambient = Color(0.52, 0.46, 0.56), fog = Color(0.58, 0.36, 0.33), grass_a = Color(0.23, 0.07, 0.075), grass_b = Color(0.40, 0.125, 0.115), dirt = Color(0.44, 0.2, 0.16), rock_a = Color(0.2, 0.13, 0.16), rock_b = Color(0.42, 0.24, 0.25), leaf_a = Color(0.5, 0.06, 0.08), leaf_b = Color(0.8, 0.16, 0.12), trees = [], forest = 0, cover = {grass = 1.15, tall = 0.3, pebbles = 0.05}, logs = 0, stumps = 0},
	{name = "Terra", boss = "apex", soil = "terra", peril = "calor", step = "step", deep = 0.4, under = Color(0.46, 0.42, 0.42), relief = "ruina", lake = "magma", cap = 0.3, weather = {n = 1100, fall = Vector3(1.6, 0.5, 0.8), color = Color(1, 0.42, 0.14), glow = 2.6, size = 0.026, wave = 1.0}, zenith = Color(0.22, 0.03, 0.03), mid = Color(0.5, 0.07, 0.04), horizon = Color(0.95, 0.30, 0.10), cloud = Color(0.62, 0.12, 0.08), sun = Color(1, 0.62, 0.46), sun_rot = Vector3(-34, 160, 0), ambient = Color(0.56, 0.44, 0.46), fog = Color(0.36, 0.09, 0.06), grass_a = Color(0.135, 0.105, 0.085), grass_b = Color(0.30, 0.225, 0.14), dirt = Color(0.25, 0.185, 0.15), rock_a = Color(0.17, 0.15, 0.16), rock_b = Color(0.36, 0.30, 0.28), leaf_a = Color(0.2, 0.15, 0.1), leaf_b = Color(0.34, 0.24, 0.14), trees = ["tree_t", "tree_t", "tree_u", "tree_v"], forest = 520, cover = {grass = 0.55, drygrass = 0.34, tall = 0.12, twigs = 0.05, pebbles = 0.06}, logs = 14, stumps = 10},
	{name = "Reino do Juramento", boss = "alvorn", peril = "frio", relief = "platos", cap = 0.0, soil = "terra", step = "step", deep = 0.35, under = Color(0.50, 0.50, 0.54), lake = "agua", weather = {n = 420, fall = Vector3(0.9, 0.55, 0.4), color = Color(0.96, 0.95, 0.93), glow = 0.25, size = 0.05, wave = 1.0}, air = [Color(0.95, 0.94, 0.92), Color(0.80, 0.80, 0.84), 260], zenith = Color(0.30, 0.38, 0.52), mid = Color(0.62, 0.66, 0.74), horizon = Color(0.96, 0.80, 0.66), cloud = Color(0.90, 0.88, 0.88), sun = Color(1, 0.86, 0.70), sun_rot = Vector3(-24, 205, 0), ambient = Color(0.56, 0.60, 0.70), fog = Color(0.64, 0.64, 0.68), grass_a = Color(0.30, 0.34, 0.30), grass_b = Color(0.66, 0.68, 0.60), dirt = Color(0.37, 0.35, 0.31), copa = {tree_b = [Color(0.26, 0.34, 0.34), Color(0.54, 0.60, 0.55)], tree_c = [Color(0.12, 0.19, 0.22), Color(0.24, 0.32, 0.34)], fern = [Color(0.30, 0.38, 0.34), Color(0.55, 0.60, 0.50)], bush = [Color(0.26, 0.34, 0.33), Color(0.58, 0.60, 0.52)]}, rock_a = Color(0.34, 0.34, 0.37), rock_b = Color(0.62, 0.61, 0.60), leaf_a = Color(0.72, 0.72, 0.70), leaf_b = Color(0.95, 0.94, 0.90), trees = ["tree_a", "tree_b", "tree_b", "tree_e", "tree_c"], forest = 430, cover = {grass = 1.3, tall = 0.42, fern = 0.02, bush = 0.014, flower = 0.02, twigs = 0.04, pebbles = 0.05}, logs = 26, stumps = 24},
]

## Porte de cada arvore: espaco entre elas, folga, ocupacao, raio do tronco, altura e resistencia.
const TREE := {
	padrao = {gap = 5.5, room = 1.5, claim = 1.1, rad = 0.5, tall = 9.0, hp = 230.0, flat = 0.84, lo = 0.8, hi = 1.35},
	cacto = {gap = 5.5, room = 1.5, claim = 1.1, rad = 0.5, tall = 3.6, hp = 150.0, flat = 0.84, lo = 0.8, hi = 1.6},
	tree_a = {gap = 6.4, room = 1.8, claim = 1.4, rad = 0.52, tall = 10.0, hp = 240.0, flat = 0.84, lo = 0.8, hi = 1.4},
	tree_b = {gap = 7.6, room = 2.0, claim = 1.7, rad = 0.62, tall = 14.5, hp = 300.0, flat = 0.86, lo = 0.8, hi = 1.4},
	tree_c = {gap = 5.4, room = 1.6, claim = 1.2, rad = 0.45, tall = 15.0, hp = 230.0, flat = 0.84, lo = 0.85, hi = 1.4},
	tree_f = {gap = 8.0, room = 1.9, claim = 1.5, rad = 0.55, tall = 9.0, hp = 250.0, flat = 0.88, lo = 0.8, hi = 1.3},
	tree_g = {gap = 5.6, room = 1.4, claim = 1.0, rad = 0.45, tall = 10.5, hp = 170.0, flat = 0.84, lo = 0.8, hi = 1.3},
	tree_h = {gap = 7.0, room = 1.7, claim = 1.3, rad = 0.5, tall = 8.0, hp = 260.0, flat = 0.84, lo = 0.85, hi = 1.3},
	tree_i = {gap = 5.0, room = 1.2, claim = 0.9, rad = 0.36, tall = 9.0, hp = 170.0, flat = 0.86, lo = 0.7, hi = 1.3},
	tree_j = {gap = 9.0, room = 2.8, claim = 2.2, rad = 1.3, tall = 8.0, hp = 420.0, flat = 0.9, lo = 0.8, hi = 1.6},
	tree_k = {gap = 7.0, room = 1.5, claim = 1.1, rad = 0.4, tall = 6.5, hp = 190.0, flat = 0.86, lo = 0.8, hi = 1.4},
	tree_l = {gap = 6.5, room = 1.5, claim = 1.1, rad = 0.42, tall = 8.5, hp = 200.0, flat = 0.86, lo = 0.8, hi = 1.4},
	tree_m = {gap = 4.6, room = 1.4, claim = 1.1, rad = 0.7, tall = 9.0, hp = 150.0, flat = 0.84, lo = 0.8, hi = 1.3},
	tree_t = {gap = 9.0, room = 1.8, claim = 1.4, rad = 0.46, tall = 11.0, hp = 170.0, flat = 0.84, lo = 0.75, hi = 1.25},
	tree_u = {gap = 8.0, room = 1.7, claim = 1.3, rad = 0.40, tall = 9.0, hp = 150.0, flat = 0.84, lo = 0.75, hi = 1.3},
	tree_v = {gap = 10.0, room = 1.8, claim = 1.4, rad = 0.42, tall = 13.0, hp = 170.0, flat = 0.84, lo = 0.75, hi = 1.15},
	tree_d = {gap = 12.0, room = 2.6, claim = 1.6, rad = 0.62, tall = 7.4, hp = 380.0, flat = 0.9, lo = 0.85, hi = 1.35},
	tree_n = {gap = 8.0, room = 2.0, claim = 1.6, rad = 0.5, tall = 9.0, hp = 260.0, flat = 0.84, lo = 0.8, hi = 1.4, wet = true},
	tree_o = {gap = 7.0, room = 1.7, claim = 1.2, rad = 0.45, tall = 7.0, hp = 200.0, flat = 0.84, lo = 0.8, hi = 1.7, wet = true},
	tree_p = {gap = 7.0, room = 1.8, claim = 1.4, rad = 0.62, tall = 8.0, hp = 160.0, flat = 0.84, lo = 0.8, hi = 1.5},
	tree_q = {gap = 8.5, room = 1.9, claim = 1.5, rad = 0.6, tall = 9.0, hp = 150.0, flat = 0.84, lo = 0.8, hi = 1.4},
	tree_r = {gap = 11.0, room = 2.8, claim = 2.4, rad = 0.85, tall = 9.0, hp = 260.0, flat = 0.9, lo = 0.85, hi = 1.4},
	tree_s = {gap = 3.4, room = 1.0, claim = 0.6, rad = 0.24, tall = 14.0, hp = 90.0, flat = 0.84, lo = 0.85, hi = 1.35},
	giga_a = {gap = 31.0, room = 6.5, claim = 5.6, rad = 2.1, tall = 36.0, hp = 1500.0, flat = 0.9, lo = 1.3, hi = 1.9},
	giga_b = {gap = 27.0, room = 5.5, claim = 4.6, rad = 1.9, tall = 44.0, hp = 1400.0, flat = 0.9, lo = 1.2, hi = 1.65},
	giga_c = {gap = 30.0, room = 6.0, claim = 5.0, rad = 1.8, tall = 29.0, hp = 1300.0, flat = 0.9, lo = 1.4, hi = 2.0},
}
static var me: World
static var hour := 0.16         # 0 a 1: nascer do sol em 0, por do sol em DAY
const DAY := 0.62
const CYCLE := 1440.0           # segundos de um dia inteiro: 24 minutos
var flood := -INF              # nivel do mar raso; -INF nos planetas sem mar
var cut_ := 0.0                # corte do ruido que separa mar e ilha
var streets: Array[PackedVector3Array] = []   # ruas da Terra, de metro e meio em metro e meio
var street_at := {}                           # celula de 16 m -> pontos de rua
var smokes: Array[Dictionary] = []            # carros que ainda soltam fumaca
var titan := []              # nome, escala e giro de cada colosso
var foot_ := {}               # onde cada um toca o chao
var marks: Array[Vector4] = [] # construcoes gigantes: x, z, raio, altura do chao
var roof: ShaderMaterial
var light := 1.0               # claridade do dia, 0 a 1
var lume := 0.95
var mist_ := 0.0013
var chat := 4.0
var woods: Array[Dictionary] = []   # arvores vivas: vida, malhas e colisores
var wood_at := {}                   # celula de 16 m -> indices
var shaking := {}
var rings := PackedVector4Array()
var ring_i := 0
var tide := 0.0
var sea: ShaderMaterial
var sulco: Sulco                 # agua empurrada por espada e corpo; nasce no primeiro risco
var breeze := 0.0
var stage_only := false
var rare := false              # mapa raro: o deserto carregado no ombro de um gigante
var hf := PackedFloat32Array() # alturas do chao distante
var pits: Array[Vector3] = []  # buracos sem fundo: x, z, raio
var pit_y: Array[float] = []   # altura do patio plano em volta de cada um
var bowls: Array[Vector3] = [] # crateras: x, z, raio
var flats: Array[Vector4] = [] # terrenos aplainados: x, z, raio, altura
var falls: Array[Vector3] = [] # pe das cachoeiras
var bodies: Array[Vector3] = []
var solid_seen := []           # cascas que escondem o que esta atras: [faces, lugar]
var stash: Array[Dictionary] = []   # baus dentro das construcoes gigantes
var vaults: Array[Dictionary] = []  # salas com bau: ponto e para onde ele olha
var giant: Gigante
var start := Vector2.ZERO       # onde se chega
var loose := Vector3.ZERO      # ilha solta no ceu: rumo do sol parado
var wall := false              # Mil Ilhas cercada pela muralha
var web := false               # montanhas em teia por cima do mapa
var teia: Teia
var fallen := false              # Deserto de Sangue sem protetor: o Rei ja caiu
var altars: Array[Vector4] = [] # pes dos raios de sangue: x, z, raio plano, altura
var probe := false             # satelite da Atlas neste mundo
var dish := Vector4.ZERO       # onde ele caiu: x, z, raio plano, altura
var titan_no := {}             # colossos que nao entram neste mapa
var storm := 9.0               # tempo ate o proximo raio
var bolt := 0.0
var torches: Array[Dictionary] = []  # o que pega fogo no mapa: ponto, tamanho, tipo
var flick := 0.0
var ready_ := false
var crew := -1
var biome: Dictionary
var rng := RandomNumberGenerator.new()
var hs := PackedFloat32Array()
var temple_at := Vector3.ZERO
var fort: Base                  # a base militar da Terra
var posts: Array[Vector3] = []  # colunas que os bichos contornam: x, z, raio
var keep: Array[Vector3] = []   # x, z, raio livre
var env := Environment.new()
var sun := DirectionalLight3D.new()
var spots: Array[Vector3] = []
var grid := {}                  # ocupacao: celula de 8 m -> circulos
var lakes: Array[Vector4] = []  # x, z, raio, nivel
var ponds: Array[MeshInstance3D] = []
var prints := Prints.new()
var pads: Array[Vector4] = []   # cavernas: x, z, raio plano, altura do chao
var caves: Array[Dictionary] = []
var soil_mat: ShaderMaterial
var bare := PackedByteArray()   # neve derretida e chao das cavernas
var bare_im: Image
var bare_tex: ImageTexture
var bare_new := false
var bare_t := 0.0
var lumps := {}                 # montinhos de neve por celula de 8 m
var under := 0.0                # 1 quando a camera esta dentro de uma caverna
var sky_bits: Array[Node3D] = []
var solids := {}
var jobs: Array[Dictionary] = []


static func index(planet: int) -> int:
	## Mundo do seletor -> lugar em BIOMES. O 6 do seletor e o Topo do Mundo; a Terra e o 7.
	return 7 if planet == 8 else 6 if planet == 7 else planet % 6


static func novo(n: int, seed_: int) -> World:
	## n e o lugar em BIOMES.
	return Reino.new(7, seed_) if n == 7 else World.new(n, seed_)


static func slot(title: String) -> int:
	## Nome do bioma -> lugar no seletor e nos planetas vistos do espaco.
	var i := BIOMES.map(func(q): return q.name).find(title)
	return 7 if i == 6 else 8 if i == 7 else maxi(i, 0)


static func named(planet: int) -> String:
	return Topo.NAME if planet == 6 else BIOMES[index(planet)].name


static func deal(planet: int) -> Dictionary:
	return Topo.card() if planet == 6 else (BIOMES[index(planet)] as Dictionary).duplicate(true)


static func worn(title: String) -> int:
	## De que mundo sao os baus e o templo: os da Terra sao os mesmos do Planalto.
	var i := BIOMES.map(func(q): return q.name).find(title)
	return 3 if i == 6 else 0 if i == 7 else maxi(i, 0)


func red() -> bool:
	## Ceu que nunca deixa de ser vermelho.
	return fallen or biome.name == "Terra"


func _init(stage := 0, seed_ := 1) -> void:
	biome = BIOMES[stage % BIOMES.size()]
	rng.seed = seed_


func _exit_tree() -> void:
	# Fechar durante o carregamento: espera quem ainda esta plantando.
	if crew >= 0:
		WorkerThreadPool.wait_for_group_task_completion(crew)
		crew = -1


func far_h(x: float, z: float) -> float:
	var u := clampf((x + FAR) / WIDE, 0, FN - 1.001)
	var w := clampf((z + FAR) / WIDE, 0, FN - 1.001)
	var i := int(u)
	var j := int(w)
	var a := u - i
	var b := w - j
	var p := j * FN + i
	if a + b < 1:
		return hf[p] + (hf[p + 1] - hf[p]) * a + (hf[p + FN] - hf[p]) * b
	return hf[p + FN + 1] + (hf[p + FN] - hf[p + FN + 1]) * (1 - a) + (hf[p + 1] - hf[p + FN + 1]) * (1 - b)


func pit_at(x: float, z: float) -> bool:
	## Verdadeiro sobre a boca de um buraco sem fundo.
	for q in pits:
		if (x - q.x) * (x - q.x) + (z - q.y) * (z - q.y) < q.z * q.z:
			return true
	return false


func skirt(p: Vector3, v: Vector3, size := 1.0) -> Vector3:
	## Desvia de buracos, dos pes das montanhas de teia e da beirada do mapa raro.
	for q: Vector3 in pits + posts + (teia.feet if teia else []):
		var o := Vector2(p.x - q.x, p.z - q.y)
		var r := o.length()
		if r > q.z + 4.5 + size or r < 0.1:
			continue
		o /= r
		var into := -(v.x * o.x + v.z * o.y)
		if into > 0:
			var k := smoothstep(q.z + 4.5 + size, q.z + 1.6 + size, r)
			var turn := Vector2(-o.y, o.x)
			if turn.x * v.x + turn.y * v.z < 0:
				turn = -turn
			v += Vector3(o.x + turn.x, 0, o.y + turn.y) * into * k * 1.15
	if rare:
		var r := Vector2(p.x, p.z).length()
		if r > RIM - 12:
			var o := Vector3(p.x, 0, p.z) / r
			v -= o * maxf(v.dot(o), 0) * smoothstep(RIM - 12, RIM - 6, r)
	return v


func out_of(p: Vector3) -> bool:
	## Fora da area segura do planeta.
	return p.x * p.x + p.z * p.z > (PLAY + 6) * (PLAY + 6)


func way_out(p: Vector3) -> bool:
	## Da para ir e voltar a pe deste ponto? Anda pelo relevo ate 34 m, sem degrau maior que um pulo.
	const S := 1.5
	var seen := {Vector2i.ZERO: true}
	var open := [[Vector2i.ZERO, p.y]]
	while open:
		# Sempre o mais longe primeiro: em terreno aberto sai em vinte e poucos passos.
		var e: Array = open.pop_back()
		for v: Vector2i in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
			var c: Vector2i = e[0] + v
			if c in seen:
				continue
			var y := h(p.x + c.x * S, p.z + c.y * S)
			if absf(y - e[1]) > 1.1:
				continue
			seen[c] = true
			if Vector2(c).length() * S > 34:
				return true
			open.append([c, y])
	return false


func h(x: float, z: float) -> float:
	if hf.size() and (absf(x) >= SIZE / 2 or absf(z) >= SIZE / 2 or rare and x * x + z * z > RIM * RIM):
		return far_h(x, z)
	var u := clampf((x + SIZE / 2) / STEP, 0, N - 1.001)
	var w := clampf((z - org_z) / STEP, 0, rows_z - 1.001)
	var i := int(u)
	var j := int(w)
	var a := u - i
	var b := w - j
	var p := j * N + i
	# Mesma divisao em triangulos da malha, para nada flutuar.
	if a + b < 1:
		return hs[p] + (hs[p + 1] - hs[p]) * a + (hs[p + N] - hs[p]) * b
	return hs[p + N + 1] + (hs[p + N] - hs[p + N + 1]) * (1 - a) + (hs[p + 1] - hs[p + N + 1]) * (1 - b)


func sole(p: Vector3) -> float:
	## Altura do que esta debaixo do pe. No Topo do Mundo pode ser a corrente.
	return h(p.x, p.z)


func up(x: float, z: float) -> Vector3:
	return Vector3(h(x - 1, z) - h(x + 1, z), 2, h(x, z - 1) - h(x, z + 1)).normalized()


func on(x: float, z: float) -> Vector3:
	return Vector3(x, h(x, z), z)


func build() -> void:
	me = self
	var a := rng.randf() * TAU
	temple_at = Vector3(cos(a), 0, sin(a)) * rng.randf_range(255, 340)
	keep = [Vector3(0, 0, 9), Vector3(temple_at.x, temple_at.z, 16)]
	if biome.name == "Terra":
		fort = Base.new(self)
	# Cavernas espalhadas; a primeira fica perto da chegada. Na Terra sao casas destruidas.
	var home_ := Ruinas.homes_here(self)
	for i in 160:
		if pads.size() >= (7 if "sea" not in biome else 4):
			break
		var q := Vector2.from_angle(rng.randf() * TAU) * (rng.randf_range(72, 100) if pads.is_empty() else rng.randf_range(110, 385))
		if free_at(q.x, q.y, 48 if not home_ else 30) and pads.all(func(o: Vector4): return Vector2(o.x - q.x, o.y - q.y).length() > 95):
			pads.append(Vector4(q.x, q.y, 33 if not home_ else 16, 0))
	if web:
		teia = Teia.new(self)
	# Colossos: um de cada, o simbolo do bioma perto da chegada.
	foot_ = JSON.parse_string(FileAccess.get_file_as_string("res://assets/world/titas.json"))
	foot_.merge(JSON.parse_string(FileAccess.get_file_as_string("res://assets/world/maos.json")))
	foot_.merge(JSON.parse_string(FileAccess.get_file_as_string("res://assets/world/terra.json")))
	for id: String in foot_:
		if Titas.tem(id):
			foot_[id] = Titas.planta(id)
	for id: String in TITANS[biome.name]:
		if id in titan_no:
			continue
		var s: float = GROW.get(id, 1.0) * rng.randf_range(0.95, 1.1)
		var wide := 0.0
		for o: Array in foot_[id]:
			wide = maxf(wide, Vector2(o[0], o[1]).length() * s)
		if id == "fetal":
			wide = 66.0
		for i in 260:
			var q := Vector2.from_angle(rng.randf() * TAU) * (rng.randf_range(wide + 34, wide + 62 + i * 0.4) if marks.is_empty() else rng.randf_range(wide + 60, PLAY - wide - 6))
			if free_at(q.x, q.y, wide + 8) and (not teia or teia.open(q.x, q.y, wide * 0.8, 62)) and pads.all(func(o: Vector4): return Vector2(o.x - q.x, o.y - q.y).length() > wide + 44) and marks.all(func(o: Vector4): return Vector2(o.x - q.x, o.y - q.y).length() > wide + o.z + 26):
				marks.append(Vector4(q.x, q.y, wide, 0))
				titan.append([id, s, rng.randf() * TAU])
				if id == "arcoes":
					# A cachoeira cai neste lago, e nao no nada.
					var c := Basis(Vector3.UP, titan[-1][2]) * Vector3(5, 0, 33) * s
					fed.append(lakes.size())
					lakes.append(Vector4(q.x + c.x, q.y + c.z, 25.0, 0))
					keep.append(Vector3(q.x + c.x, q.y + c.z, 25.0))
				break
	if biome.lake and "sea" not in biome:
		for i in 60:
			if lakes.size() - fed.size() >= 4:
				break
			var q := Vector2.from_angle(rng.randf() * TAU) * rng.randf_range(50, 390)
			var r := rng.randf_range(12, 30)
			if free_at(q.x, q.y, r + 12) and (not teia or teia.open(q.x, q.y, r + 6)) and pads.all(func(o: Vector4): return Vector2(o.x - q.x, o.y - q.y).length() > r + 50) and marks.all(func(o: Vector4): return Vector2(o.x - q.x, o.y - q.y).length() > r + o.z + 16):
				lakes.append(Vector4(q.x, q.y, r, 0))
				keep.append(Vector3(q.x, q.y, r))
	if fallen:
		Pilares.plan(self)
	if probe:
		for i in 400:
			var q := Vector2.from_angle(rng.randf() * TAU) * rng.randf_range(100, 330)
			if free_at(q.x, q.y, 24) and (not teia or teia.open(q.x, q.y, 16, 50)) and pads.all(func(o: Vector4): return Vector2(o.x - q.x, o.y - q.y).length() > o.z + 24) and marks.all(func(o: Vector4): return Vector2(o.x - q.x, o.y - q.y).length() > o.z * 0.9 + 24):
				dish = Vector4(q.x, q.y, 12, 0)
				keep.append(Vector3(q.x, q.y, 11))
				break
	add_child(prints)
	sky()
	await rest()
	await terrain()
	await rest()
	water()
	await cavern()
	if teia:
		teia.raise()
		await rest()
	titans()
	await rest()
	if fort:
		add_child(fort)
		await fort.raise()
	Maravilha.all(self)
	await rest()
	rocks()
	await rest()
	trees()
	if teia:
		teia.crown()
	await rest()
	trunks()
	await rest()
	for i in 2400:
		var q := spot(2.2)
		if q != Vector3.INF and level(q) == -INF and way_out(q):
			spots.append(q)
			claim(q.x, q.z, 1.7)
		if spots.size() > 150:
			break
	add_child(Oculto.new(self))
	await rest()
	skyline()
	await cover()
	if rare and biome.name == "Mar de Areia":
		giant = Gigante.new()
		add_child(giant)
	elif rare:
		add_child(Vagalhao.new())
	if wall:
		add_child(Muralha.new())
	if fallen:
		add_child(Pilares.new(self))
	weather()
	air()
	add_child(Clima.new(self))
	add_child(Teto.new(self))
	add_child(Tormenta.new(self))
	Andarilho.herd(self)
	tumble()
	show_bare()
	temple_at = on(temple_at.x, temple_at.z)
	ready_ = true


func studio() -> void:
	## Chao plano e luz neutra para a galeria.
	me = self
	stage_only = true
	hs.resize(N * N)
	hs.fill(0)
	sky()
	env.fog_enabled = false
	env.volumetric_fog_enabled = false
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(0.045, 0.06, 0.08)
	env.ambient_light_color = Color(0.5, 0.6, 0.75)
	env.ambient_light_energy = 0.8
	sun.rotation_degrees = Vector3(-42, 35, 0)
	sun.light_energy = 1.25
	sun.directional_shadow_max_distance = 80
	var back := DirectionalLight3D.new()
	back.rotation_degrees = Vector3(-15, 205, 0)
	back.light_color = Color(1, 0.55, 0.3)
	back.light_energy = 0.5
	add_child(back)
	var p := PlaneMesh.new()
	p.size = Vector2.ONE * 500
	var m := MeshInstance3D.new()
	m.mesh = p
	var sm := ShaderMaterial.new()
	sm.shader = load("res://shaders/studio.gdshader")
	sm.set_shader_parameter("back", env.background_color)
	m.material_override = sm
	sea = sm
	add_child(m)
	var cs := BoxShape3D.new()
	block(cs, Transform3D(Basis(), Vector3.DOWN * 0.5), "pedra", Vector3(500, 1, 500))


func claim(x: float, z: float, r: float) -> void:
	var c := Vector2i(floori(x / 8), floori(z / 8))
	if c not in grid:
		grid[c] = []
	grid[c].append(Vector3(x, z, r))


func open_at(x: float, z: float, r: float) -> bool:
	## Verdadeiro se um circulo de raio r cabe aqui sem tocar em nada solido.
	if not free_at(x, z, r):
		return false
	var n := ceili((r + 7.5) / 8)
	var c := Vector2i(floori(x / 8), floori(z / 8))
	for j in range(-n, n + 1):
		for i in range(-n, n + 1):
			for q: Vector3 in grid.get(c + Vector2i(i, j), []):
				if Vector2(x - q.x, z - q.y).length() < q.z + r:
					return false
	return true


func rest() -> void:
	await get_tree().process_frame


func sky() -> void:
	sun.rotation_degrees = biome.sun_rot
	sun.light_color = biome.sun
	sun.light_energy = 1.5
	tune()
	Cfg.changed.connect(tune)
	sun.shadow_blur = 0.8
	sun.shadow_normal_bias = 5.0
	sun.shadow_bias = 0.16
	add_child(sun)
	roof = ShaderMaterial.new()
	roof.shader = load("res://shaders/sky.gdshader")
	roof.set_shader_parameter("blot", load("res://assets/world/noise.png"))
	roof.set_shader_parameter("puffs", puffs())
	roof.set_shader_parameter("aurora", 1.0 if biome.soil == "neve" else 0.0)
	roof.set_shader_parameter("clouds", {neve = 0.8, areia = 0.1, sangue = 1.0 if fallen else 0.75}.get(biome.soil, 0.55 if biome.name != "Terra" else 0.9) if "sea" not in biome else 0.6)
	var look_: Array = {"Mata do Sussurro": [Color(1, 0.98, 0.9), Color(0.55, 0.72, 0.66), 0.0], "Ermo Branco": [Color(0.86, 0.94, 1.05), Color(0.42, 0.6, 0.85), 1.0], "Mar de Areia": [Color(1.05, 0.94, 0.8), Color(0.95, 0.6, 0.42), 1.0], "Planalto Rubro": [Color(1.05, 0.82, 0.76), Color(0.62, 0.42, 0.72), 0.0], "Mar das Mil Ilhas": [Color(0.9, 1, 1), Color(0.95, 0.72, 0.55), 1.0], "Deserto de Sangue": [Color(1.15, 0.42, 0.36), Color(0.5, 0.2, 0.22), 1.0], "Terra": [Color(1.1, 0.55, 0.42), Color(0.45, 0.2, 0.18), 0.0], "Reino do Juramento": [Color(1, 0.97, 0.94), Color(0.8, 0.45, 0.42), 1.0]}[biome.name]
	roof.set_shader_parameter("moon_tint", Vector3(look_[0].r, look_[0].g, look_[0].b))
	roof.set_shader_parameter("orb_tint", Vector3(look_[1].r, look_[1].g, look_[1].b))
	roof.set_shader_parameter("orb_ring", look_[2])
	if biome.soil == "sangue" or biome.name == "Terra":
		roof.set_shader_parameter("sun_tint", Vector3(1.0, 0.24, 0.12))
		roof.set_shader_parameter("sun_big", 2.3)
	env.background_mode = Environment.BG_SKY
	roof.set_shader_parameter("deep_clouds", [0, 14, 26][Cfg.v.cloud3])
	env.sky = Sky.new()
	env.sky.sky_material = roof
	env.sky.process_mode = Sky.PROCESS_MODE_QUALITY
	env.sky.radiance_size = Sky.RADIANCE_SIZE_64
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = biome.ambient
	env.ambient_light_energy = 0.95
	env.reflected_light_source = Environment.REFLECTION_SOURCE_DISABLED
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	env.tonemap_white = 1.6
	env.fog_enabled = true
	env.fog_light_color = biome.fog
	if wall:
		mist_ *= 0.30
	if rare:
		mist_ = 0.00004   # la de cima se ve longe
	if biome.name == "Terra":
		mist_ *= 0.62
	env.fog_density = mist_
	env.fog_sky_affect = 0.0
	env.fog_aerial_perspective = 0.35
	env.fog_height = -4.0
	env.fog_height_density = 0.03 if not rare else 0.0
	env.glow_enabled = true
	env.glow_intensity = 0.55
	env.glow_hdr_threshold = 1.15
	env.glow_hdr_luminance_cap = 5.0      # um ponto forte demais nao vira uma bola de luz
	env.adjustment_enabled = true
	env.adjustment_saturation = 1.12
	env.adjustment_contrast = 1.05
	env.ssao_radius = 1.4
	env.ssao_intensity = 2.2
	env.volumetric_fog_density = 0.006
	env.volumetric_fog_albedo = biome.fog
	env.volumetric_fog_length = 90
	env.volumetric_fog_anisotropy = 0.6
	var we := WorldEnvironment.new()
	we.environment = env
	we.name = "Ar"
	add_child(we)
	heaven(0)


static var puffs_: ImageTexture3D


static func puffs() -> ImageTexture3D:
	## Ruido 3D das nuvens: 64 fatias em grade de 8 por 8 num PNG.
	if not puffs_:
		var im := (load("res://assets/world/volume.png") as Texture2D).get_image()
		if im.is_compressed():
			im.decompress()
		im.clear_mipmaps()
		im.convert(Image.FORMAT_L8)
		var list: Array[Image] = []
		for i in 64:
			list.append(im.get_region(Rect2i(i % 8 * 64, i / 8 * 64, 64, 64)))
		puffs_ = ImageTexture3D.new()
		puffs_.create(Image.FORMAT_L8, 64, 64, 64, false, list)
	return puffs_


func tune() -> void:
	## Opcoes de graficos que valem na hora.
	sun.shadow_enabled = Cfg.v.shade > 0
	sun.directional_shadow_max_distance = [40, 50, 80, 120][Cfg.v.shade]
	env.ssao_enabled = Cfg.v.haze >= 1
	env.ssil_enabled = Cfg.v.gi == 1 and not stage_only
	env.ssil_radius = 5.0
	env.ssil_intensity = 0.8
	env.sdfgi_enabled = Cfg.v.gi >= 2 and not stage_only
	env.sdfgi_cascades = 4
	env.sdfgi_min_cell_size = 0.4
	env.sdfgi_energy = 0.7
	env.sdfgi_use_occlusion = false
	env.glow_enabled = Cfg.v.bloom > 0
	env.glow_intensity = [0.0, 0.55, 0.95][Cfg.v.bloom]
	env.glow_bloom = [0.0, 0.0, 0.06][Cfg.v.bloom]
	env.ssr_max_steps = [16, 24, 48][Cfg.v.mirror]
	env.ssr_fade_in = 0.1
	env.ssr_fade_out = 2.0
	RenderingServer.global_shader_parameter_set("mirror", float(Cfg.v.mirror))
	if roof:
		roof.set_shader_parameter("deep_clouds", [0, 14, 26][Cfg.v.cloud3])
	env.volumetric_fog_enabled = Cfg.v.haze >= 2 and not stage_only and not rare


func heaven(d: float) -> void:
	## Dia e noite: move sol e lua e tinge ceu, luz e nevoa.
	hour = fposmod(hour + (0.0 if Painel.still else d / CYCLE), 1.0) if loose == Vector3.ZERO else 0.14
	var a := hour / DAY * PI if hour < DAY else PI + (hour - DAY) / (1 - DAY) * PI
	var east := Vector3.FORWARD.rotated(Vector3.UP, deg_to_rad(biome.sun_rot.y) + PI / 2)
	var pole := Vector3.UP.cross(east).normalized() * 0.52 + Vector3.UP * 0.85
	var s := (east * cos(a) + pole * sin(a)).normalized()
	var axis := east.cross(pole).normalized()
	var m := (-east * cos(a) - (pole * Vector3(-1, 1, -1)).normalized() * sin(a)).normalized()
	light = smoothstep(-0.1, 0.2, s.y)
	var dusk := smoothstep(-0.22, -0.02, s.y) * smoothstep(0.42, 0.06, s.y)
	var by_sun := s.y > -0.03
	var from := s if by_sun else m
	from.y = maxf(from.y, 0.2)
	sun.basis = Basis.looking_at(-from.normalized(), Vector3.UP if absf(from.normalized().y) < 0.98 else Vector3.RIGHT)
	if by_sun:
		sun.light_color = (biome.sun as Color).lerp(Color(1, 0.5, 0.24), dusk * 0.8)
		sun.light_energy = 1.5 * smoothstep(-0.03, 0.12, s.y)
	else:
		sun.light_color = Color(0.56, 0.7, 1.0)
		sun.light_energy = 0.62 * smoothstep(-0.03, -0.2, s.y)
	var night := 1 - light
	var tones := {
		zenith = [biome.zenith, Color(0.16, 0.16, 0.36), Color(0.012, 0.022, 0.07)],
		mid = [biome.mid, Color(0.6, 0.36, 0.44), Color(0.03, 0.065, 0.15)],
		horizon = [biome.horizon, Color(1.0, 0.58, 0.32), Color(0.075, 0.13, 0.23)],
		cloud = [biome.cloud, Color(1.0, 0.68, 0.5), Color(0.2, 0.26, 0.4)],
		shade = [(biome.cloud as Color).lerp(biome.mid, 0.55) * 0.82, Color(0.42, 0.28, 0.4), Color(0.035, 0.05, 0.1)],
	}
	for id: String in tones:
		var t: Array = tones[id]
		roof.set_shader_parameter(id, (t[0] as Color).lerp(t[2], night).lerp(t[1], dusk * 0.72))
	if red():
		# Sem protetor o ceu nunca mais muda de cor: dia ou noite, so vermelho.
		var dim := lerpf(0.62, 1.0, light)
		for q in [["zenith", Color(0.20, 0.012, 0.010)], ["mid", Color(0.46, 0.035, 0.012)], ["horizon", Color(1.0, 0.21, 0.045)], ["cloud", Color(0.60, 0.085, 0.045)], ["shade", Color(0.085, 0.010, 0.010)], ["sun_tint", Color(1.0, 0.34, 0.16)]] if not fallen else [["zenith", Color(0.16, 0.004, 0.012)], ["mid", Color(0.36, 0.008, 0.015)], ["horizon", Color(0.74, 0.05, 0.04)], ["cloud", Color(0.78, 0.045, 0.05)], ["shade", Color(0.07, 0.003, 0.008)], ["sun_tint", Color(1.0, 0.24, 0.16)]]:
			var c: Color = q[1] * dim
			c.a = 1
			roof.set_shader_parameter(q[0], c)
	roof.set_shader_parameter("sun_dir", s)
	# A lua corre baixa: enorme, com um pedaco sempre atras do horizonte.
	var mt := (hour - DAY) / (1 - DAY) * PI if hour >= DAY else PI + hour / DAY * PI
	var side_ := pole * Vector3(-1, 0, -1)
	var low := Vector3(side_.x, 0, side_.z).normalized()
	roof.set_shader_parameter("moon_dir", (-east * cos(mt) * 0.8 + low * 1.0 + Vector3.UP * (0.3 * sin(mt) + 0.02)).normalized())
	roof.set_shader_parameter("pole", axis)
	roof.set_shader_parameter("turn", a)
	roof.set_shader_parameter("day", light)
	roof.set_shader_parameter("dusk", dusk)
	env.ambient_light_color = (biome.ambient as Color).lerp(Color(0.3, 0.4, 0.68), night * 0.85).lerp(Color(0.66, 0.5, 0.58), dusk * 0.4)
	lume = lerpf(0.72, 0.95, light)
	env.fog_light_color = (biome.fog as Color).lerp((biome.fog as Color) * 0.12 + Color(0.03, 0.06, 0.13), night).lerp(Color(0.85, 0.52, 0.4), dusk * 0.5)
	var rain_ := Clima.me.rain if is_instance_valid(Clima.me) and Clima.me.world == self else 0.0
	if rain_ > 0:
		sun.light_energy *= 1 - 0.5 * rain_
		env.fog_light_color = env.fog_light_color.lerp(Color(0.40, 0.46, 0.52) * (0.15 + 0.85 * light), rain_ * 0.6)
		env.ambient_light_color = env.ambient_light_color.lerp(Color(0.55, 0.62, 0.70) * (0.4 + 0.6 * light), rain_ * 0.45)
	if loose != Vector3.ZERO:
		# Fim de tarde parado: a luz vem do mesmo lado que acende as nuvens.
		sun.basis = Basis.looking_at(-loose, Vector3.UP)
		sun.light_color = Color(1.0, 0.80, 0.62)
		sun.light_energy = 1.55
		env.ambient_light_color = Color(0.62, 0.58, 0.64)
		env.fog_light_color = Color(0.86, 0.66, 0.55)
	if red() and not fallen:
		sun.light_color = Color(1.0, 0.76, 0.60)
		sun.light_energy = lerpf(0.75, 1.25, light)
		env.ambient_light_color = Color(0.56, 0.47, 0.48)
		env.fog_light_color = Color(0.34, 0.075, 0.04)
	elif fallen:
		sun.light_color = Color(1.0, 0.66, 0.56)
		sun.light_energy = lerpf(0.7, 1.15, light)
		env.ambient_light_color = Color(0.52, 0.40, 0.45)
		env.fog_light_color = Color(0.24, 0.016, 0.022)
	env.fog_density = mist_ * (1 + 0.9 * rain_)
	clima_proprio()
	if is_instance_valid(Tormenta.me) and Tormenta.me.world == self:
		Tormenta.me.tint(env, sun, mist_)
	env.ssr_enabled = Cfg.v.mirror > 0 and is_instance_valid(Clima.me) and Clima.me.wet > 0.1
	roof.set_shader_parameter("storm", rain_)
	env.volumetric_fog_albedo = env.fog_light_color
	RenderingServer.global_shader_parameter_set("airy", (((tones.mid[0] as Color).lerp(tones.mid[2], night).lerp(tones.mid[1], dusk * 0.72)).lerp((tones.horizon[0] as Color).lerp(tones.horizon[2], night).lerp(tones.horizon[1], dusk * 0.72), 0.4)).lerp(env.fog_light_color, rain_ * 0.5))


func terrain() -> void:
	var a := FastNoiseLite.new()
	a.seed = rng.randi() % 9999
	a.frequency = 0.0085
	a.fractal_octaves = 3
	var b := FastNoiseLite.new()
	b.seed = rng.randi() % 9999
	b.frequency = 0.035
	b.fractal_octaves = 3
	hs.resize(N * N)
	var warp := FastNoiseLite.new()
	warp.seed = rng.randi() % 9999
	warp.frequency = 0.006
	if "sea" in biome:
		# O nivel do mar sai do proprio relevo: exatamente a fracao pedida fica debaixo d'agua.
		var all := PackedFloat32Array()
		for z in range(-int(PLAY), int(PLAY), 9):
			for x in range(-int(PLAY), int(PLAY), 9):
				if x * x + z * z < PLAY * PLAY:
					all.append(isle(a, b, x, z))
		all.sort()
		cut_ = all[int(all.size() * (biome.sea + 0.035))]
		flood = 0.0
	for q in lakes.size():
		lakes[q].w = height_raw(a, b, warp, lakes[q].x, lakes[q].y) - 1.0
	for q in pads.size():
		pads[q].w = maxf(height_raw(a, b, warp, pads[q].x, pads[q].y), flood + 1.0)
	for q in marks.size():
		marks[q].w = height_raw(a, b, warp, marks[q].x, marks[q].y)
	for q in fed:
		lakes[q].w = marks[fed_by(q)].w - 0.75
	for q in marks.size():
		if titan[q][0] in ["raizes", "tridente"]:
			# Nascem de uma lagoa rasa.
			marks[q].w = -0.42
	for i in altars.size():
		altars[i].w = height_raw(a, b, warp, altars[i].x, altars[i].y)
	if dish.z > 0:
		dish.w = maxf(height_raw(a, b, warp, dish.x, dish.y), flood + 1.4)
	if fort:
		fort.settle(a, b, warp)
	dig(a, b, warp)
	hf.resize(FN * FN)
	for j in FN:
		for i in FN:
			hf[j * FN + i] = gentle(a, b, i * WIDE - FAR, j * WIDE - FAR)
	var bases := []
	for q in 2:
		bases.append(maxf(height_raw(a, b, warp, keep[q].x, keep[q].y), flood + 1.2))
	var rows := []
	rows.resize(N)
	crew = WorkerThreadPool.add_group_task(func(j: int): rows[j] = row(j, a, b, warp, bases), N)
	await joined()
	hs.clear()
	for q: PackedFloat32Array in rows:
		hs.append_array(q)
	await skin_ground()
	distant(soil_mat)


func skin_ground() -> void:
	## Material, malha e colisao do chao a partir das alturas prontas.
	var m := ShaderMaterial.new()
	m.shader = load("res://shaders/ground.gdshader")
	soil_mat = m
	m.set_shader_parameter("snow", 1.0 if biome.soil == "neve" else 0.0)
	m.set_shader_parameter("dunes", {areia = 1.0, sangue = 0.7}.get(biome.soil, 0.0))
	m.set_shader_parameter("under", biome.under)
	for k in ["grass_a", "grass_b", "dirt", "rock_a", "rock_b"]:
		m.set_shader_parameter(k, biome[k])
	m.set_shader_parameter("tex", load("res://assets/world/ground.png"))
	m.set_shader_parameter("blot", load("res://assets/world/noise.png"))
	alpine(m)
	bare.resize(BARE * BARE)
	bare_im = Image.create_from_data(BARE, BARE, false, Image.FORMAT_L8, bare)
	bare_tex = ImageTexture.create_from_image(bare_im)
	m.set_shader_parameter("bare", bare_tex)
	m.set_shader_parameter("bare_size", SIZE)
	m.set_shader_parameter("earth", {neve = Color(0.36, 0.26, 0.19), terra = Color(0.33, 0.27, 0.23), areia = Color(0.62, 0.46, 0.3), sangue = Color(0.34, 0.1, 0.09)}.get(biome.soil, Color(0.36, 0.27, 0.24)) if biome.lake != "magma" else Color(0.34, 0.2, 0.2))
	# Blocos de 90 m: a placa de video ignora os que estao fora da tela.
	const PART := 60
	var side := (N - 1) / PART
	var slabs := []
	slabs.resize(side * ((rows_z - 1) / PART))
	crew = WorkerThreadPool.add_group_task(func(i: int): slabs[i] = slab(i % side * PART, i / side * PART, PART), slabs.size())
	await joined()
	var body := StaticBody3D.new()
	body.set_meta("mat", biome.soil)
	add_child(body)
	for q: Array in slabs:
		if (q[0][Mesh.ARRAY_INDEX] as PackedInt32Array).is_empty():
			continue
		var am := ArrayMesh.new()
		am.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, q[0])
		var mi := MeshInstance3D.new()
		mi.mesh = am
		mi.material_override = m
		add_child(mi)
		var c := CollisionShape3D.new()
		c.shape = q[1]
		body.add_child(c)
	prints.setup(m, biome.deep)


func dig(a: FastNoiseLite, b: FastNoiseLite, warp: FastNoiseLite) -> void:
	## Escolhe onde ficam os buracos sem fundo e as crateras.
	if biome.relief == "rubro":
		for i in 90:
			if bowls.size() >= 9:
				break
			var q := Vector2.from_angle(rng.randf() * TAU) * rng.randf_range(60, 400)
			var r := rng.randf_range(11, 26)
			if clear_(q, r * 1.8):
				bowls.append(Vector3(q.x, q.y, r))
	# Clareiras planas para vilas e colonias.
	var room_: Array = {"Terra": [4, 38.0], "Mar de Areia": [3, 24.0], "Deserto de Sangue": [3, 40.0]}.get(biome.name, [0, 0.0])
	for i in 900:
		if flats.size() >= room_[0]:
			break
		if i % 220 == 219:
			room_[1] *= 0.82   # mapa cheio: aceita clareira menor
		var q := Vector2.from_angle(rng.randf() * TAU) * (rng.randf_range(room_[1] + 26, room_[1] + 80) if flats.is_empty() else rng.randf_range(90, PLAY - room_[1] - 30))
		if clear_(q, room_[1] + 14):
			flats.append(Vector4(q.x, q.y, room_[1], height_raw(a, b, warp, q.x, q.y)))
	if biome.name == "Terra":
		Ruinas.path(self, a, b, warp)
	for i in 260:
		if pits.size() >= 6:
			break
		var q := Vector2.from_angle(rng.randf() * TAU) * (rng.randf_range(38, 60) if pits.is_empty() else rng.randf_range(60, 415))
		var r := rng.randf_range(3.0, 4.6)
		var lo := INF
		var hi := -INF
		for k in 8:
			var o := q + Vector2.from_angle(k * TAU / 8) * r * 3.0
			var y := height_raw(a, b, warp, o.x, o.y)
			lo = minf(lo, y)
			hi = maxf(hi, y)
		if hi - lo < 3.4 and (flood == -INF or lo > 1.2) and clear_(q, r * 3.8) and street(q.x, q.y).x > 12:
			pits.append(Vector3(q.x, q.y, r))
			pit_y.append((lo + hi) / 2)


func clear_(q: Vector2, r: float) -> bool:
	if not free_at(q.x, q.y, r) or teia and not teia.open(q.x, q.y, r):
		return false
	for o in pads:
		if Vector2(o.x - q.x, o.y - q.y).length() < o.z + r + 8:
			return false
	for o in marks:
		if Vector2(o.x - q.x, o.y - q.y).length() < o.z * 0.9 + r:
			return false
	for o in flats:
		if Vector2(o.x - q.x, o.y - q.y).length() < o.z + r + 20:
			return false
	for o in bowls + pits:
		if Vector2(o.x - q.x, o.y - q.y).length() < o.z * 1.8 + r + 14:
			return false
	return true


func joined() -> void:
	while not WorkerThreadPool.is_group_task_completed(crew):
		await rest()
	WorkerThreadPool.wait_for_group_task_completion(crew)
	crew = -1


func row(j: int, a: FastNoiseLite, b: FastNoiseLite, warp: FastNoiseLite, bases: Array) -> PackedFloat32Array:
	var o := PackedFloat32Array()
	o.resize(N)
	var z := j * STEP - SIZE / 2
	# So o que cruza esta linha do mapa entra na conta.
	# Roda em paralelo: toda conta aqui precisa de tipo definido. Uma conta solta, na primeira vez, faz o Godot
	# gravar um atalho em duas etapas; outra tarefa que passe no meio pula para o vazio e o jogo fecha.
	var pads_: Array[Vector4] = []
	for q: Vector4 in pads:
		if absf(z - q.y) < q.z + 18:
			pads_.append(q)
	var lakes_: Array[Vector4] = []
	for q: Vector4 in lakes:
		if absf(z - q.y) < q.z * 1.6 + 16:
			lakes_.append(q)
	var marks_: Array[int] = []
	var fetal_: Array[float] = []
	for m: int in marks.size():
		if absf(z - marks[m].y) < marks[m].z + 22:
			marks_.append(m)
	fetal_.resize(marks.size())
	for m: int in marks_:
		var who: String = titan[m][0]
		fetal_[m] = float(titan[m][2]) if who == "fetal" else INF
	var ice: String = biome.get("lake", "")
	var deep := 0.45 if ice == "gelo" else 1.7
	for i in N:
		var x := i * STEP - SIZE / 2
		var r := Vector2(x, z).length()
		var y := height_raw(a, b, warp, x, z)
		for q in 2:
			var d := Vector2(x - keep[q].x, z - keep[q].y).length()
			if d < keep[q].z + 15:
				y = lerpf(bases[q], y, smoothstep(keep[q].z, keep[q].z + 15, d))
		for q: Vector4 in pads_:
			var d := Vector2(x - q.x, z - q.y).length()
			if d < q.z + 18:
				y = lerpf(q.w, y, smoothstep(q.z, q.z + 18, d))
		for q: Vector4 in altars:
			var d := Vector2(x - q.x, z - q.y).length()
			if d < q.z + 28:
				y = lerpf(q.w + s_(b, x, z) * 0.35, y, smoothstep(q.z, q.z + 28, d))
		if dish.z > 0:
			var d := Vector2(x - dish.x, z - dish.y).length()
			if d < dish.z + 26:
				y = lerpf(dish.w, y, smoothstep(dish.z, dish.z + 26, d))
		for q: Vector4 in flats:
			var d := Vector2(x - q.x, z - q.y).length()
			if d < q.z + 20:
				y = lerpf(q.w + s_(b, x, z) * 0.7, y, smoothstep(q.z, q.z + 20, d))
		if street_at:
			var way := street(x, z)
			if way.x < 13:
				y = lerpf(way.y, y, smoothstep(5.2, 13, way.x))
		for m: int in marks_:
			var q := marks[m]
			var d := Vector2(x - q.x, z - q.y).length()
			if d < q.z + 22:
				y = lerpf(q.w, y, smoothstep(q.z * 0.9, q.z + 22, d))
				if fetal_[m] < INF:
					# Ravina: paredes a pique dos lados e rampas nas pontas.
					var g: float = fetal_[m]
					var u := (x - q.x) * sin(g) + (z - q.y) * cos(g)
					var v := (x - q.x) * cos(g) - (z - q.y) * sin(g) + 2 * sin(u * 0.13)
					y -= 17 * (1 - smoothstep(21, 29, absf(v))) * (1 - smoothstep(40, 72, absf(u)))
		for q: Vector4 in lakes_:
			var d := lake_d(q, x, z)
			if d < q.z + 14:
				var bowl: float = q.w + 0.45 - deep * (1 - pow(d / q.z, 2)) if d < q.z else q.w + 0.45
				y = lerpf(bowl, y, smoothstep(q.z, q.z + 14, d))
		for q: Vector3 in bowls:
			# Crateras: borda erguida e fundo liso.
			var d := Vector2(x - q.x, z - q.y).length() / q.z
			if d < 1.7:
				y += 3.2 * exp(-pow((d - 1.0) * 4.2, 2)) - 5.0 * (1 - smoothstep(0.45, 0.98, d))
		for k in pits.size():
			# Em volta da boca o chao e plano, mesmo na ladeira.
			var q := pits[k]
			var d := Vector2(x - q.x, z - q.y).length()
			if d < q.z * 4.4:
				y = lerpf(pit_y[k], y, smoothstep(q.z * 2.5, q.z * 4.4, d))
		if fort:
			var d := fort.away(x, z)
			if d < 26:
				y = lerpf(fort.y, y, smoothstep(0, 26, d))
		if rare:
			y -= smoothstep(PLAY - 8, RIM, r) * 9 * (1 + s_(b, x, z))
		elif r > PLAY - 40:
			y = lerpf(y, gentle(a, b, x, z) if i > 0 and i < N - 1 and j > 0 and j < N - 1 else far_h(x, z), smoothstep(PLAY - 40, SIZE / 2 - 2, r))
		o[i] = y
	return o


func street(x: float, z: float) -> Vector2:
	## Distancia ate a rua mais perto e a altura dela ali; so vale a menos de 13 m.
	var best := Vector2(99, 0)
	for q: Vector3 in street_at.get(Vector2i(floori(x / 16), floori(z / 16)), []):
		var d := (q.x - x) * (q.x - x) + (q.z - z) * (q.z - z)
		if d < best.x * best.x:
			best = Vector2(sqrt(d), q.y)
	return best


func s_(b: FastNoiseLite, x: float, z: float) -> float:
	return b.get_noise_2d(x, z)


func gone(x: float, z: float) -> bool:
	## Onde a malha do chao tem furo.
	if rare and x * x + z * z > (RIM - 2) * (RIM - 2):
		return true
	for q: Vector3 in pits:
		if (x - q.x) * (x - q.x) + (z - q.y) * (z - q.y) < (q.z + 1.1) * (q.z + 1.1):
			return true
	return false


func distant(m: Material) -> void:
	## O chao que segue ate o horizonte, com colisao.
	var n := FN - 1
	var gap := int((FAR - SIZE / 2) / WIDE)
	var hold := Node3D.new()
	hold.name = "Longe"
	add_child(hold)
	var body := StaticBody3D.new()
	body.set_meta("mat", biome.soil)
	hold.add_child(body)
	const PART := 45
	for pj in range(0, n, PART):
		for pi_ in range(0, n, PART):
			var v := PackedVector3Array()
			var nr := PackedVector3Array()
			var ix := PackedInt32Array()
			var tri := PackedVector3Array()
			for j in range(pj, pj + PART + 1):
				for i in range(pi_, pi_ + PART + 1):
					v.append(Vector3(i * WIDE - FAR, hf[j * FN + i], j * WIDE - FAR))
					nr.append(Vector3(hf[j * FN + maxi(i - 1, 0)] - hf[j * FN + mini(i + 1, n)], 2 * WIDE, hf[maxi(j - 1, 0) * FN + i] - hf[mini(j + 1, n) * FN + i]).normalized())
			for j in PART:
				for i in PART:
					var gi := i + pi_
					var gj := j + pj
					if not rare and gi >= gap and gi < n - gap and gj >= gap and gj < n - gap:
						continue
					var p := j * (PART + 1) + i
					for q in [p, p + 1, p + PART + 1, p + 1, p + PART + 2, p + PART + 1]:
						ix.append(q)
						tri.append(v[q])
			if ix.is_empty():
				continue
			var arr := []
			arr.resize(Mesh.ARRAY_MAX)
			arr[Mesh.ARRAY_VERTEX] = v
			arr[Mesh.ARRAY_NORMAL] = nr
			arr[Mesh.ARRAY_INDEX] = ix
			var am := ArrayMesh.new()
			am.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
			var mi := MeshInstance3D.new()
			mi.mesh = am
			mi.material_override = m
			mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			hold.add_child(mi)
			if not rare:
				var c := CollisionShape3D.new()
				var sh := ConcavePolygonShape3D.new()
				sh.set_faces(tri)
				c.shape = sh
				body.add_child(c)


func slab(i0: int, j0: int, n: int) -> Array:
	## Malha e colisao de um bloco do relevo.
	var v := PackedVector3Array()
	var nr := PackedVector3Array()
	var ix := PackedInt32Array()
	var tri := PackedVector3Array()
	for j in range(j0, j0 + n + 1):
		for i in range(i0, i0 + n + 1):
			v.append(Vector3(i * STEP - SIZE / 2, hs[j * N + i], j * STEP + org_z))
			nr.append(Vector3(hs[j * N + maxi(i - 1, 0)] - hs[j * N + mini(i + 1, N - 1)], 2 * STEP, hs[maxi(j - 1, 0) * N + i] - hs[mini(j + 1, rows_z - 1) * N + i]).normalized())
	for j in n:
		for i in n:
			var p := j * (n + 1) + i
			var mx := (i0 + i + 0.5) * STEP - SIZE / 2
			var mz := (j0 + j + 0.5) * STEP + org_z
			if gone(mx, mz):
				continue
			for q in [p, p + 1, p + n + 1, p + 1, p + n + 2, p + n + 1]:
				ix.append(q)
				tri.append(v[q])
	var arr := []
	arr.resize(Mesh.ARRAY_MAX)
	arr[Mesh.ARRAY_VERTEX] = v
	arr[Mesh.ARRAY_NORMAL] = nr
	arr[Mesh.ARRAY_INDEX] = ix
	var c := ConcavePolygonShape3D.new()
	c.set_faces(tri)
	return [arr, c]


# ------------------------------------------------------------ terra exposta
func thaw(p: Vector3, r: float) -> void:
	## Calor derrete a neve aqui e deixa a terra a mostra.
	if biome.soil != "neve" or stage_only or absf(p.y - h(p.x, p.z)) > r + 0.8:
		return
	if expose(p.x, p.z, r) and randf() < 0.5:
		var o := Vector2.from_angle(randf() * TAU) * r * randf() * 0.8
		Vfx.puff(on(p.x + o.x, p.z + o.y) + Vector3.UP * 0.1, Vector3(0, 1.1, 0), 0.1 + r * 0.08, 0.3 + r * 0.22, 1.1, Color(0.93, 0.96, 1.0), false, 0.8, 0.9)
	var c := Vector2i(floori(p.x / 8), floori(p.z / 8))
	var n := ceili(r / 8)
	for j in range(-n, n + 1):
		for i in range(-n, n + 1):
			var l: Array = lumps.get(c + Vector2i(i, j), [])
			for k in range(l.size() - 1, -1, -1):
				if Vector2(l[k][2] - p.x, l[k][3] - p.z).length() < r + 0.3:
					(l[k][0] as MultiMesh).set_instance_transform(l[k][1], Transform3D(Basis.from_scale(Vector3.ONE * 0.0001), Vector3.DOWN * 40))
					l.remove_at(k)


func strip(p: Vector3, r: float) -> void:
	## Tira mato, flores e pedrinhas de um circulo do chao.
	var gone := Transform3D(Basis.from_scale(Vector3.ONE * 0.0001), Vector3.DOWN * 60)
	for n in get_children():
		var m := n as MultiMeshInstance3D
		if not m or m in sky_bits or absf(m.position.x - p.x) > 21 + r or absf(m.position.z - p.z) > 21 + r or m.position == Vector3.ZERO:
			continue
		var buf := m.multimesh.buffer
		if buf.is_empty():
			continue
		var step := buf.size() / maxi(m.multimesh.instance_count, 1)
		for i in m.multimesh.instance_count:
			var x := buf[i * step + 3] + m.position.x - p.x
			var z := buf[i * step + 11] + m.position.z - p.z
			if x * x + z * z < r * r:
				m.multimesh.set_instance_transform(i, gone)


func expose(x: float, z: float, r: float) -> bool:
	## Marca um circulo no mapa; falso se ja estava todo exposto, ou se o mapa ainda esta nascendo.
	if bare.size() < BARE * BARE:
		return false
	var k := BARE / SIZE
	var u := (x + SIZE / 2) * k
	var w := (z + SIZE / 2) * k
	var q := r * k + 0.6
	var fresh := false
	for j in range(maxi(int(w - q), 0), mini(int(w + q) + 2, BARE)):
		for i in range(maxi(int(u - q), 0), mini(int(u + q) + 2, BARE)):
			var l := sqrt((i + 0.5 - u) * (i + 0.5 - u) + (j + 0.5 - w) * (j + 0.5 - w)) / q
			if l < 1:
				var v := int(255 * minf((1 - l) * 2.2, 1))
				var at := j * BARE + i
				if bare[at] < v:
					bare[at] = v
					fresh = true
	bare_new = bare_new or fresh
	return fresh


func bare_at(x: float, z: float) -> bool:
	return bare.size() > 0 and bare[clampi(int((z + SIZE / 2) * BARE / SIZE), 0, BARE - 1) * BARE + clampi(int((x + SIZE / 2) * BARE / SIZE), 0, BARE - 1)] > 110


func clima_proprio() -> void:
	## Cada mundo pode tingir o ceu depois da conta do dia e da noite.
	pass


func show_bare() -> void:
	bare_new = false
	bare_im.set_data(BARE, BARE, false, Image.FORMAT_L8, bare)
	bare_tex.update(bare_im)


# ------------------------------------------------------------ cavernas
static var cave_data := []


func cavern() -> void:
	## Morros ocos com tuneis, salao, luzes proprias e um bau garantido.
	if Ruinas.homes_here(self):
		await Ruinas.homes(self)
		return
	if cave_data.is_empty():
		cave_data = JSON.parse_string(FileAccess.get_file_as_string("res://assets/world/cavernas.json"))
	var glow: Color = {agua = Color(0.35, 1.0, 0.75), gelo = Color(0.4, 0.8, 1.0), magma = Color(1.0, 0.45, 0.15)}.get(biome.lake, Color(1.0, 0.72, 0.3))
	var d := Lib.parts("world/natureza")
	var gems := []
	var caps := []
	var fangs := []
	var tufts := []
	var first := rng.randi()
	for i in pads.size():
		var q := pads[i]
		var info: Dictionary = cave_data[(first + i) % cave_data.size()]
		var t := Transform3D(Basis(Vector3.UP, rng.randf() * TAU), Vector3(q.x, q.w, q.y))
		var m := Lib.piece(self, "world/cavernas", "c%d" % ((first + i) % cave_data.size()), soil_mat)
		m.transform = t
		m.create_trimesh_collision()
		solid_seen.append([m.mesh.get_faces(), t])
		m.get_child(0).set_meta("mat", "pedra")
		(m.get_child(0).get_child(0).shape as ConcavePolygonShape3D).backface_collision = true
		var c := {t = t, back = t.affine_inverse(), mask = info.mask, chest = t * Vector3(info.chest[0], 0, info.chest[1]), hall = t * Vector3(info.hall[0], 0, info.hall[1])}
		caves.append(c)
		# Ocupa o lugar da rocha e do interior; o chao de dentro e terra nua.
		for z in range(0, 68, 3):
			for x in range(0, 68, 3):
				if info.mask[z * 68 + x] != "0":
					var o := t * Vector3(x - 33.5, 0, z - 33.5)
					claim(o.x, o.z, 2.6)
		for z in range(0, 68):
			for x in range(0, 68):
				if info.mask[z * 68 + x] == "2" and (x + z) % 2 == 0:
					var o := t * Vector3(x - 33.5, 0, z - 33.5)
					expose(o.x, o.z, 2.1)
		await rest()
		for w: Array in info.wall:
			var n := (t.basis * Vector3(w[2], 0, w[3])).normalized()
			var o := t * Vector3(w[0], 0, w[1]) + n * rng.randf_range(-0.5, 0.2)
			if rng.randf() < 0.5:
				for k in rng.randi_range(1, 3):
					var b := Basis(Vector3(n.z, 0, -n.x), rng.randf_range(0.15, 0.6)) * Basis(Vector3.UP, rng.randf() * TAU)
					gems.append(Transform3D(b.scaled_local(Vector3.ONE * rng.randf_range(0.25, 0.75)), o + Vector3(rng.randf_range(-0.6, 0.6), -0.1, rng.randf_range(-0.6, 0.6))))
			elif rng.randf() < 0.7:
				for k in rng.randi_range(2, 4):
					caps.append(Transform3D(Basis(Vector3.UP, rng.randf() * TAU).scaled(Vector3.ONE * rng.randf_range(0.7, 2.2)), o + Vector3(rng.randf_range(-0.8, 0.8), 0, rng.randf_range(-0.8, 0.8))))
		# Teto com estalactites, chao com estalagmites embaixo, e geodos gigantes acesos no salao.
		var hall_ := Vector3(info.hall[0], 0, info.hall[1])
		var shell: TriangleMesh = m.mesh.generate_triangle_mesh()
		for r_: Array in info.roof:
			for k in rng.randi_range(2, 5):
				var o := Vector3(r_[0] + rng.randf_range(-1.3, 1.3), 0, r_[2] + rng.randf_range(-1.3, 1.3))
				var s := rng.randf_range(0.5, 1.5) * (1.4 if k == 0 else 0.8)
				var up_ := ceiling(shell, o, s * 0.55)
				if up_ == Vector2.ZERO:
					continue
				# A raiz entra na rocha ate cobrir o ponto mais alto do teto em volta dela.
				var long := s * 1.25 + (up_.y - up_.x) / 2.1
				if up_.x - long * 2.1 < 2.7:
					continue
				o = t * Vector3(o.x, up_.y + 0.22, o.z)
				fangs.append(Transform3D(Basis(Vector3.RIGHT, PI) * Basis(Vector3.UP, rng.randf() * TAU).scaled(Vector3(s * 0.7, long, s * 0.7)), o))
				hangs.append([shell, t, fangs.size() - 1])
				if k == 0 and rng.randf() < 0.6:
					var g := Vector3(o.x, t.origin.y - 0.15, o.z)
					if Vector2(g.x - c.chest.x, g.z - c.chest.z).length() > 3.0 and Vector2(g.x - c.hall.x, g.z - c.hall.z).length() > 2.0:
						fangs.append(Transform3D(Basis(Vector3.UP, rng.randf() * TAU).scaled(Vector3(s * 0.6, s * 0.75, s * 0.6)), g))
		for k in 5:
			var a := k * TAU / 5 + rng.randf()
			var at := hall_
			for w: Array in info.wall:
				# A parede do salao mais proxima desta direcao.
				if Vector2(w[0] - hall_.x, w[1] - hall_.z).length() < float(info.hall[2]) + 3 and Vector2(cos(a), sin(a)).dot(Vector2(w[0] - hall_.x, w[1] - hall_.z).normalized()) > 0.9:
					at = Vector3(w[0], 0, w[1])
			if at == hall_:
				continue
			var inn := (t.basis * (hall_ - at)).normalized()
			var o := t * at
			# O bau fica livre: nenhum cristal cresce em cima dele nem na frente.
			if Vector2(o.x - c.chest.x, o.z - c.chest.z).length() < 4.2:
				continue
			for j in 7:
				var side_ := inn.rotated(Vector3.UP, (j - 3) * 0.42)
				var b := Basis(Vector3(side_.z, 0, -side_.x), rng.randf_range(0.25, 0.8)) * Basis(Vector3.UP, rng.randf() * TAU)
				gems.append(Transform3D(b.scaled_local(Vector3(1, 1.5, 1) * rng.randf_range(0.9, 1.9)), o + side_ * 0.3 - Vector3.UP * 0.25))
			var gl := OmniLight3D.new()
			gl.light_color = glow.lerp([Color(0.8, 0.4, 1.0), Color(1.0, 0.6, 0.85), glow][k % 3], 0.6)
			gl.light_energy = 3.0
			gl.omni_range = 9
			gl.distance_fade_enabled = true
			gl.distance_fade_begin = 55
			gl.distance_fade_length = 20
			gl.position = o + inn * 1.4 + Vector3.UP * 1.2
			add_child(gl)
		add_child(motes(c.hall + Vector3.UP * 3.0, Vector3(float(info.hall[2]), 2.6, float(info.hall[2])) * 0.8, glow))
		for l: Array in info.light:
			var lamp := OmniLight3D.new()
			lamp.light_color = glow
			lamp.light_energy = 2.4
			lamp.omni_range = 15
			lamp.omni_attenuation = 0.9
			lamp.distance_fade_enabled = true
			lamp.distance_fade_begin = 70
			lamp.distance_fade_length = 25
			lamp.position = t * Vector3(l[0], 3.4, l[1])
			add_child(lamp)
		# Vegetacao sobre o morro.
		var f := (Lib.parts("world/cavernas")["c%d" % ((first + i) % cave_data.size())] as Mesh).get_faces()
		for k in 1500:
			var j := rng.randi() % (f.size() / 3) * 3
			var up_ := (f[j + 2] - f[j]).cross(f[j + 1] - f[j]).normalized()
			var p := (f[j] + f[j + 1] + f[j + 2]) / 3
			if up_.y > 0.8 and p.y > 5:
				tufts.append(Transform3D(Basis(Quaternion(Vector3.UP, t.basis * up_)) * Basis(Vector3.UP, rng.randf() * TAU).scaled(Vector3.ONE * rng.randf_range(0.8, 1.4)), t * p))
	var gm: ShaderMaterial = Lib.toon(1.6, 0.9).duplicate()
	gm.set_shader_parameter("dye", glow)
	gm.set_shader_parameter("lit", 0.55)
	gems = gems.filter(func(g): return caves.all(func(c): return Vector2(g.origin.x - c.chest.x, g.origin.z - c.chest.z).length() > 4.8))
	scatter(d.gelo, gm, gems, 130)
	# Cada cristal tem casco proprio, do tamanho exato dele.
	var hull: ConvexPolygonShape3D = (d.gelo as Mesh).create_convex_shape(true, true)
	for g: Transform3D in gems:
		if g.basis.get_scale().y > 0.4:
			block(sized(hull, g.basis.get_scale()), Transform3D(g.basis.orthonormalized(), g.origin), "gelo")
	fang_list = fangs
	scatter(Lib.parts("world/estala")["m"], stony_cave(), fangs, 110)
	var cm: ShaderMaterial = Lib.toon(1.4, 0.4).duplicate()
	cm.set_shader_parameter("dye", glow.lerp(Color(1, 0.8, 0.9), 0.4))
	cm.set_shader_parameter("lit", 0.35)
	scatter(Lib.parts("world/shroom")["m"], cm, caps, 90, false)
	var id: String = "grass" if "grass" in biome.cover else ("drygrass" if "drygrass" in biome.cover else "")
	if id and biome.soil != "neve":
		scatter(Lib.parts("world/" + id)["m"], verdure(id, null), tufts, 90, false)


var hangs := []          # para os testes: casca, lugar e indice de cada estalactite
var fang_list := []


func ceiling(shell: TriangleMesh, o: Vector3, r: float) -> Vector2:
	## Teto da caverna em volta deste ponto: o mais baixo e o mais alto. Zero quando nao da para pendurar nada.
	var low := INF
	var high := -INF
	for i in 9:
		var a := i * TAU / 8
		var p := o + Vector3(cos(a), 0, sin(a)) * (r if i < 8 else 0.0) + Vector3.UP * 1.2
		var q := shell.intersect_ray(p, Vector3.UP)
		if q.is_empty() or q.position.y < 3.8 or q.position.y > 14:
			return Vector2.ZERO
		low = minf(low, q.position.y)
		high = maxf(high, q.position.y)
	return Vector2(low, high) if high - low < 1.3 else Vector2.ZERO


func stony_cave() -> ShaderMaterial:
	var m := ruin()
	m.set_shader_parameter("moss_k", 0.12)
	return m


func motes(p: Vector3, box: Vector3, c: Color) -> GPUParticles3D:
	## Poeira luminosa flutuando no salao.
	var n := GPUParticles3D.new()
	n.position = p
	n.amount = int(60 * Cfg.much([0.3, 0.5, 0.8, 1.0]))
	n.lifetime = 7.0
	n.preprocess = 6.0
	n.visibility_range_end = 60
	var m := ParticleProcessMaterial.new()
	m.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
	m.emission_box_extents = box
	m.gravity = Vector3(0, 0.05, 0)
	m.initial_velocity_min = 0.1
	m.initial_velocity_max = 0.35
	m.spread = 180
	m.turbulence_enabled = true
	m.turbulence_noise_strength = 0.4
	m.scale_min = 0.5
	m.scale_max = 1.3
	var g := Curve.new()
	for q in [Vector2(0, 0), Vector2(0.3, 1), Vector2(0.7, 0.8), Vector2(1, 0)]:
		g.add_point(q)
	var gt := CurveTexture.new()
	gt.curve = g
	m.scale_curve = gt
	n.process_material = m
	var s := SphereMesh.new()
	s.radius = 0.035
	s.height = 0.07
	s.radial_segments = 6
	s.rings = 3
	var sm := StandardMaterial3D.new()
	sm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	sm.albedo_color = c.lerp(Color.WHITE, 0.35) * 2.2
	s.material = sm
	n.draw_pass_1 = s
	return n


func cave_cell(c: Dictionary, x: float, z: float) -> String:
	var q: Vector3 = c.back * Vector3(x, 0, z)
	var i := floori(q.x + 34)
	var j := floori(q.z + 34)
	return c.mask[j * 68 + i] if i >= 0 and j >= 0 and i < 68 and j < 68 else "0"


func rock_at(x: float, z: float) -> bool:
	## Verdadeiro dentro da parede de uma caverna, ou na boca de um buraco.
	for q in pits:
		if (x - q.x) * (x - q.x) + (z - q.y) * (z - q.y) < (q.z + 2.5) * (q.z + 2.5):
			return true
	if fort and fort.under(x, z):
		return true
	return caves.any(func(c): return cave_cell(c, x, z) == "1")


func roofed(p: Vector3) -> bool:
	## Verdadeiro debaixo do teto de uma caverna.
	if fort and fort.inside(p):
		return true
	for c in caves:
		if cave_cell(c, p.x, p.z) == "2" and p.y < h(p.x, p.z) + 8:
			return true
	return false


func height_raw(a: FastNoiseLite, b: FastNoiseLite, w: FastNoiseLite, x: float, z: float) -> float:
	var s := b.get_noise_2d(x, z)
	var rich := smoothstep(-0.16, 0.2, w.get_noise_2d(x * 0.55 + 900, z * 0.55 - 400))
	var roll := a.get_noise_2d(x * 0.35, z * 0.35) * 9.0
	var lie: String = biome.get("relief", "")
	match lie:
		"ilhas":
			var e := isle(a, b, x, z) - cut_
			if e < 0:
				return -0.5 * smoothstep(0.0, -0.045, e) + s * 0.09 - 0.02
			var t := maxf(e - 0.09, 0) * 9.0
			return minf(e, 0.09) * 14.0 + (floorf(t) + smoothstep(0.5, 0.85, t - floorf(t))) * lerpf(2.4, 5.4, rich) + s * 0.7 * smoothstep(0.02, 0.1, e)
		"neve":
			var t := a.get_noise_2d(x * 0.8, z * 0.8) * 3.2 + 1.0
			var cliff := (floorf(t) + smoothstep(0.7, 0.95, t - floorf(t))) * 7.0
			return lerpf(7.0 + roll + s * 0.3, lerpf(cliff, t * 7.0, 0.35) + absf(b.get_noise_2d(x * 0.4, z * 0.4)) * 6.0 + s * 0.8, rich)
		"dunas":
			var o := w.get_noise_2d(x, z) * 34
			var u := (x * 0.8 + z * 0.35 + o) * 0.085
			var crest := pow(1 - absf(sin(u)), 1.7) * (3.4 + 2.6 * w.get_noise_2d(z * 1.4, x * 1.4)) * lerpf(0.22, 1.15, rich)
			var t := a.get_noise_2d(x, z) * 2.6
			var mesa := smoothstep(0.55, 0.68, t) * 9.0 + smoothstep(1.0, 1.1, t) * 7.0
			return crest * (1 - smoothstep(0.4, 0.55, t)) + mesa + a.get_noise_2d(x * 0.4, z * 0.4) * 9 + s * 0.4
		"canion":
			var t := a.get_noise_2d(x, z) * 3.9 + 1.0
			var cut := smoothstep(0.1, 0.02, absf(w.get_noise_2d(x * 1.5, z * 1.5))) * 7.0
			return lerpf(6.0 + roll * 1.1 + s * 0.5, (floorf(t) + smoothstep(0.66, 0.88, t - floorf(t))) * 6.5 + s * 1.7, rich) - cut * maxf(rich, 0.35)
		"ruina":
			# Cidade morta: quase plana, com lombadas de entulho e placas de chao que cederam.
			var t := a.get_noise_2d(x * 0.7, z * 0.7) * 3.0 + 0.6
			var slip := (floorf(t) + smoothstep(0.62, 0.92, t - floorf(t))) * 4.6
			return lerpf(3.0 + roll * 0.55 + s * 0.5, slip + s * 1.1, rich * 0.8) + s * 0.25
		"rubro":
			# Mar de areia vermelha: planicie ondulada, dunas baixas e mesas quebradas.
			var u := (x * 0.5 - z * 0.75 + w.get_noise_2d(x, z) * 40) * 0.07
			var crest := pow(1 - absf(sin(u)), 1.6) * 2.6 * (1 - rich)
			var t := a.get_noise_2d(x, z) * 3.2 + 0.4
			var mesa := (floorf(t) + smoothstep(0.7, 0.86, t - floorf(t))) * 6.0
			return lerpf(2.0 + roll + crest, mesa + s * 1.3, rich * smoothstep(0.0, 0.5, t)) + s * 0.3
	var t := a.get_noise_2d(x, z) * 4.2 + 1.0
	return lerpf(5.0 + s * 0.6, (floorf(t) + smoothstep(0.62, 0.9, t - floorf(t))) * 5.4 + s * 1.9, rich) + roll


func gentle(a: FastNoiseLite, b: FastNoiseLite, x: float, z: float) -> float:
	## O chao fora do mapa: mais plano, com elevacoes largas ate o horizonte.
	if rare:
		return -DROP + a.get_noise_2d(x * 0.22, z * 0.22) * 70 + pow(1 - absf(sin((x * 0.8 + z * 0.4) * 0.016 + a.get_noise_2d(z * 0.2, x * 0.2) * 5)), 1.6) * 26
	var r := Vector2(x, z).length()
	if flood > -INF:
		# Mar aberto com ilhotas ao longe.
		return -3.5 + maxf(b.get_noise_2d(x * 0.16, z * 0.16) - 0.2, 0) * 120
	var big := 1.0 + maxf(r - 620, 0) / 560
	var y := a.get_noise_2d(x * 0.3, z * 0.3) * 11.0 * big + 4.0
	y += smoothstep(0.1, 0.3, a.get_noise_2d(x * 0.55 + 300, z * 0.55)) * 11.0 * smoothstep(560, 760, r)
	var lie: String = biome.get("relief", "")
	if lie == "dunas":
		y += pow(1 - absf(sin((x * 0.8 + z * 0.35) * 0.028 + a.get_noise_2d(x * 0.4, z * 0.4) * 5)), 1.7) * 7
	return y


func isle(a: FastNoiseLite, b: FastNoiseLite, x: float, z: float) -> float:
	return a.get_noise_2d(x * 0.95, z * 0.95) + b.get_noise_2d(x * 0.5, z * 0.5) * 0.12


func lake_d(q: Vector4, x: float, z: float) -> float:
	## Distancia ao centro medida pelo contorno irregular do lago.
	var v := Vector2(x - q.x, z - q.y)
	var a := v.angle()
	return v.length() / (1.0 - 0.1 * (1 + sin(2 * a + q.x)) - 0.05 * (1 + sin(3 * a + q.y)) - 0.025 * (1 + sin(5 * a + q.x * 2)))


func water() -> void:
	if lakes.is_empty() and flood == -INF:
		return
	sea = ShaderMaterial.new()
	sea.shader = load("res://shaders/water.gdshader")
	sea.set_shader_parameter("blot", load("res://assets/world/noise.png"))
	var c: Array = {agua = [Color(0.03, 0.17, 0.23), Color(0.16, 0.44, 0.43)], gelo = [Color(0.25, 0.5, 0.7), Color(0.6, 0.82, 0.95)], magma = [Color(0.55, 0.08, 0.02), Color(1.0, 0.35, 0.05)]}[biome.lake]
	sea.set_shader_parameter("deep", c[0])
	sea.set_shader_parameter("shallow", c[1])
	sea.set_shader_parameter("ice", 1.0 if biome.lake == "gelo" else 0.0)
	sea.set_shader_parameter("glow", 1.0 if biome.lake == "magma" else 0.0)
	rings.resize(40)
	rings.fill(Vector4(0, 0, -99, 0))
	if flood > -INF:
		sea.set_shader_parameter("deep", Color(0.02, 0.24, 0.36))
		sea.set_shader_parameter("shallow", Color(0.14, 0.62, 0.62))
		sea.set_shader_parameter("swell", 1.0)
		for j in range(-6, 6):
			for i in range(-6, 6):
				var near := absi(2 * i + 1) < 10 and absi(2 * j + 1) < 10
				var pm := PlaneMesh.new()
				pm.size = Vector2.ONE * 100
				pm.subdivide_width = 49 if near else 7
				pm.subdivide_depth = pm.subdivide_width
				var mi := MeshInstance3D.new()
				mi.mesh = pm
				mi.material_override = sea
				mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
				mi.position = Vector3(i * 100 + 50, flood + 0.12, j * 100 + 50)
				add_child(mi)
		# Horizonte: quatro placas grandes em volta.
		for q in [[0, -2100, 6000, 3000], [0, 2100, 6000, 3000], [-1800, 0, 2400, 1200], [1800, 0, 2400, 1200]]:
			var pm := PlaneMesh.new()
			pm.size = Vector2(q[2], q[3])
			var mi := MeshInstance3D.new()
			mi.mesh = pm
			mi.material_override = sea
			mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			mi.position = Vector3(q[0], flood + 0.12, q[1])
			add_child(mi)
	for q in lakes:
		# A malha segue a margem e termina enterrada nela.
		var st := SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		for i in 97:
			var a := i * TAU / 96
			var dir := Vector2.from_angle(a)
			var edge := (q.z + 0.2) / lake_d(q, q.x + dir.x, q.y + dir.y)
			for j in 31:
				var p := dir * edge * j / 30.0
				st.set_color(Color(smoothstep(30, 26, j), 0, 0))
				st.set_normal(Vector3.UP)
				st.add_vertex(Vector3(p.x, 0.0 if j < 30 else -0.35, p.y))
		for i in 96:
			for j in 30:
				var p := i * 31 + j
				for k in [p, p + 1, p + 31, p + 1, p + 32, p + 31]:
					st.add_index(k)
		var m := MeshInstance3D.new()
		m.mesh = st.commit()
		m.material_override = sea
		m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		m.position = Vector3(q.x, q.w + 0.12, q.y)
		add_child(m)
		ponds.append(m)


var fed: Array[int] = []        # lagos que recebem cachoeira
var streams: Array[Transform3D] = []   # morros com nascente


func fed_by(i: int) -> int:
	var best := 0
	for m in marks.size():
		if titan[m][0] == "arcoes" and Vector2(marks[m].x - lakes[i].x, marks[m].y - lakes[i].y).length() < 60:
			best = m
	return best


func drench(p: Vector3) -> int:
	## Agua corrente: 2 embaixo da cachoeira, 1 no riacho do alto, 0 fora dela.
	for t in streams:
		var q := t.affine_inverse() * p
		if absf(q.x - 5) < 2.6 and q.y > 64.5 and q.y < 68.6 and q.z > -15 and q.z < 14:
			return 1
		var z := Maravilha.arc_z(q.y)
		if q.y < 67 and q.y > -3 and absf(q.x - 5) < Maravilha.arc_w(q.y) * 0.5 + 0.5 and absf(q.z - z) < 1.7:
			return 2
	return 0


func level(p: Vector3) -> float:
	## Altura da agua neste ponto, ou -INF fora dos lagos.
	if flood > -INF:
		return flood + 0.12 if h(p.x, p.z) < flood + 0.1 else -INF
	for q in lakes:
		if lake_d(q, p.x, p.z) < q.z and h(p.x, p.z) < q.w + 0.12:
			return q.w + 0.12
	return -INF


func lake_at(p: Vector3) -> int:
	## Em qual lago este ponto esta mergulhado, ou -1.
	for i in lakes.size():
		var q := lakes[i]
		if q.z > 0 and lake_d(q, p.x, p.z) < q.z and h(p.x, p.z) < q.w + 0.12 and p.y < q.w + 0.2:
			return i
	return -1


func dry(i: int, mine := true) -> void:
	## Seca o lago uma vez so e avisa os outros PCs.
	if lakes[i].z <= 0 or i in fed or biome.lake == "magma":
		return
	if mine and Rede.playing:
		Rede.tell("seca", i)
	evaporate(i)


func scald(p: Vector3, r: float) -> void:
	## Explosao de estrela: ferve a agua que tocar. Lago seca; mar e cachoeira so soltam vapor.
	if biome.lake == "magma":
		return
	var top := -INF
	for i in lakes.size():
		var q := lakes[i]
		if q.z > 0 and lake_d(q, p.x, p.z) < q.z + r * 0.4 and absf(p.y - q.w) < r:
			top = q.w
			if i not in fed:
				dry(i)
	if flood > -INF and p.y < flood + r * 0.8 and h(p.x, p.z) < flood:
		top = flood
	if top == -INF:
		return
	Sfx.at("vapor", Vector3(p.x, top, p.z), 6, 0.8)
	for i in 34:
		var o := Vector2.from_angle(randf() * TAU) * sqrt(randf()) * r
		if level(Vector3(p.x + o.x, top, p.z + o.y)) == -INF and i > 12:
			continue
		Vfx.puff(Vector3(p.x + o.x, top + 0.3, p.z + o.y), Vector3(o.x * 0.12, randf_range(4, 9), o.y * 0.12), 0.7, randf_range(2.4, 4.6), randf_range(1.8, 3.2), Color(0.93, 0.95, 0.97), false, 0.7, 1.2)


func evaporate(i: int) -> void:
	## O lago baixa, ferve e some; fica so o chao do fundo.
	var q := lakes[i]
	var pond := ponds[i]
	lakes[i].z = 0.0
	if is_instance_valid(Clima.me) and Clima.me.world == self and range(lakes.size()).all(func(k: int) -> bool: return k in fed or lakes[k].z <= 0):
		Clima.me.pour()   # sem lagos, o ceu devolve a agua
	Sfx.at("vapor", Vector3(q.x, q.w, q.y), 8, 0.7)
	Fx.jolt(0.5, Vector3(q.x, q.w, q.y))
	expose(q.x, q.y, q.z * 0.82)
	var t := pond.create_tween().set_parallel()
	t.tween_property(pond, "position:y", q.w - 1.9, 3.2).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD)
	for k in 26:
		t.tween_callback(func():
			for j in 5:
				var o := Vector2.from_angle(randf() * TAU) * sqrt(randf()) * q.z * 0.85
				Vfx.puff(on(q.x + o.x, q.y + o.y) + Vector3.UP * 0.6, Vector3(randf_range(-0.6, 0.6), randf_range(3, 6), randf_range(-0.6, 0.6)), 0.6, randf_range(2.0, 3.8), randf_range(1.6, 2.6), Color(0.93, 0.95, 0.97), false, 0.7, 1.2)).set_delay(k * 0.12)
	t.chain().tween_callback(func(): pond.visible = false)


func ripple(p: Vector3, power: float) -> void:
	if biome.lake == "gelo" or p.y > level(p) + 0.25:
		return
	ring_i = (ring_i + 1) % rings.size()
	rings[ring_i] = Vector4(p.x, p.z, tide, power)


func splash(p: Vector3, power: float) -> void:
	## Gotas e coroa de espuma; no magma, respingos em brasa.
	var y := level(p)
	if biome.lake == "gelo" or p.y > y + 0.25:
		return
	p.y = y + 0.05
	ripple(p, clampf(power, 0.3, 2.2))
	var hot: bool = biome.lake == "magma"
	Fx.sparks(p, Color(1, 0.5, 0.12) if hot else Color(0.78, 0.94, 0.95), int(4 + power * 9), 2.4 + power * 2.2, 0.05 + power * 0.02, 0.6, Vector3.UP, 42, -13)
	for i in int(power * 3):
		var o := Vector2.from_angle(randf() * TAU)
		Vfx.puff(p, Vector3(o.x, 1.4, o.y) * (0.7 + power * 0.6), 0.05, 0.16 + power * 0.12, 0.45, Color(0.85, 0.96, 0.97), hot)


func skin(p: Vector3) -> float:
	## Altura da pele da agua aqui, ou -INF no seco.
	return level(p) if biome.lake == "agua" else -INF


func groove() -> Sulco:
	if not sulco:
		sulco = Sulco.new()
		sulco.sea = sea
		sulco.red = self is Trono
		add_child(sulco)
	return sulco


func part(id: String, p: Vector3, k: float, hard := 0.0) -> void:
	## Algo corre pela agua: abre um rego em linha, sem aneis.
	if sea and skin(p) > -INF:
		groove().draw(id, p, k, hard)


func gash(a: Vector3, b: Vector3, k: float) -> void:
	if sea and skin(a.lerp(b, 0.5)) > -INF:
		groove().slash(a, b, k)


func roll(c: Dictionary) -> void:
	if sea and skin(c.p) > -INF:
		groove().rolls.append(c)


func burst(p: Vector3, r: float) -> void:
	if sea and skin(p) > -INF:
		groove().crown(p, r)


func at_sea(p: Vector3) -> bool:
	## Com os pes no mar raso.
	return flood > -INF and h(p.x, p.z) < flood - 0.05 and p.y < flood + 0.2


func wet_at(p: Vector3) -> bool:
	return p.y < level(p) + 0.08


func weather() -> void:
	var w: Dictionary = biome.weather
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_custom_data = true
	mm.mesh = QuadMesh.new()
	mm.instance_count = int(w.n * Cfg.much([0.2, 0.4, 0.7, 1.0]))
	for i in mm.instance_count:
		mm.set_instance_transform(i, Transform3D())
		mm.set_instance_custom_data(i, Color(randf(), randf(), randf(), randf()))
	var m := ShaderMaterial.new()
	m.shader = load("res://shaders/weather.gdshader")
	for k in ["fall", "color", "glow", "size", "wave", "streak"]:
		if k in w:
			m.set_shader_parameter(k, w[k])
	var n := MultiMeshInstance3D.new()
	n.multimesh = mm
	n.material_override = m
	n.custom_aabb = AABB(Vector3.ONE * -600, Vector3.ONE * 1200)
	n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(n)
	sky_bits.append(n)


func air() -> void:
	## Folhas arrancadas pelo vento.
	if "air" not in biome:
		return
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_custom_data = true
	mm.mesh = QuadMesh.new()
	(mm.mesh as QuadMesh).size = Vector2(2, 2)
	(mm.mesh as QuadMesh).subdivide_width = 1
	mm.instance_count = int(biome.air[2] * Cfg.much([0.2, 0.4, 0.7, 1.0]))
	for i in mm.instance_count:
		mm.set_instance_transform(i, Transform3D())
		mm.set_instance_custom_data(i, Color(randf(), randf(), randf(), randf()))
	var m := ShaderMaterial.new()
	m.shader = load("res://shaders/leaves.gdshader")
	m.set_shader_parameter("tint_a", biome.air[0])
	m.set_shader_parameter("tint_b", biome.air[1])
	m.set_shader_parameter("size", 0.1)
	var n := MultiMeshInstance3D.new()
	n.multimesh = mm
	n.material_override = m
	n.custom_aabb = AABB(Vector3.ONE * -600, Vector3.ONE * 1200)
	n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(n)
	sky_bits.append(n)


## Vozes de cada planeta: [som, peso, volume, altura, quando (0 sempre, 1 dia, 2 noite)].
const VOICE := [
	[["ave0", 3, -9, 9, 1], ["ave1", 3, -9, 9, 1], ["ave2", 2, -11, 8, 1], ["folhas", 3, -7, 5, 0], ["coruja", 3, -5, 9, 2], ["grilo0", 4, -13, 0, 2], ["grilo1", 4, -13, 0, 2], ["folhas", 1, -9, 8, 2]],
	[["uivo", 4, -4, 8, 0], ["uivo1", 4, -5, 8, 0], ["estalo", 2, -8, 0, 0], ["sincelo", 2, -14, 6, 0], ["lobo", 2.5, -3, 2, 2], ["gaviao", 1, -10, 26, 1]],
	[["areal", 4, -7, 2, 0], ["areal1", 4, -7, 2, 0], ["gaviao", 2.5, -7, 30, 1], ["chocalho", 2, -14, 0, 0], ["sino", 1.2, -9, 4, 0], ["grilo1", 3, -14, 0, 2], ["lobo", 1, -8, 2, 2]],
	[["sopro", 4, -3, 2, 0], ["borbulha", 3, -7, 0, 0], ["crepita", 3, -12, 0, 0], ["trovao", 1.4, -3, 40, 0], ["dragao", 1.2, -6, 24, 0]],
	[["mare0", 5, -7, 0, 0], ["mare1", 5, -8, 0, 0], ["gaivota0", 3, -10, 16, 1], ["gaivota1", 3, -10, 16, 1], ["vela", 2, -9, 5, 0], ["baleia", 1.6, -3, 0, 0], ["grilo0", 1, -16, 0, 2]],
	[["areal", 3, -7, 2, 0], ["areal1", 3, -7, 2, 0], ["sopro", 3, -5, 2, 0], ["lamento", 2, -9, 2, 0], ["dragao", 0.8, -8, 40, 0]],
	[["sopro", 4, -4, 2, 0], ["areal", 2, -8, 2, 0], ["crepita", 2, -12, 0, 0], ["lamento", 2, -10, 2, 0], ["rumble", 1.4, -12, 0, 0]],
	[["folhas", 3, -7, 5, 0], ["sopro", 3, -6, 2, 0], ["coruja", 2, -7, 9, 2], ["lamento", 1.6, -11, 2, 0], ["dragao", 0.9, -6, 60, 0], ["ave2", 1.5, -12, 8, 1], ["lobo", 1, -8, 2, 2]],
]


const BEDS := [["amb0d", "amb0n"], ["amb1d", "amb1n"], ["amb2d", "amb2n"], ["amb3d", "amb3d"], ["amb4d", "amb4n"], ["amb5d", "amb5d"], ["amb3d", "amb3d"], ["amb0d", "amb0n"]]


func beds() -> void:
	## Cama de som do planeta: dia e noite se misturam; caverna, cachoeira, lava e fogo entram perto.
	var c := Fx.eye()
	if not ready_ or not c or not c.is_inside_tree() or biome.is_empty():
		return
	Sfx.cave(under)
	var pair: Array = BEDS[BIOMES.find(biome)]
	var night := smoothstep(0.54, 0.66, hour) * (1 - smoothstep(0.93, 1.0, hour))
	var out := -3 - 20 * under - (6.0 if Sfx.song.begins_with("b_") else 0.0)
	if pair[0] == pair[1]:
		Sfx.bed(pair[0], out)
	else:
		if night < 0.97:
			Sfx.bed(pair[0], out + linear_to_db(1 - night))
		if night > 0.03:
			Sfx.bed(pair[1], out + linear_to_db(night))
	if under > 0.05:
		Sfx.bed("caverna", -4 + linear_to_db(under))
	var e := c.global_position
	var near := 1e9
	for q in falls:
		near = minf(near, e.distance_to(q))
	if near < 90:
		Sfx.bed("cachoeira", -2 - near * 0.42)
	if biome.lake == "magma":
		near = 1e9
		for q in lakes:
			near = minf(near, maxf(Vector2(e.x - q.x, e.z - q.y).length() - q.z, 0) + absf(e.y - q.w) * 0.5)
		if near < 45:
			Sfx.bed("lava", -10 - near * 0.7)
	near = 1e9
	for q in torches:
		if woods[q.wood].hp > 0:
			near = minf(near, e.distance_to(q.p))
	if near < 26:
		Sfx.bed("fogueira", -11 - near * 1.1)


func voices(d: float) -> void:
	chat -= d
	if chat > 0 or Player.squad.is_empty():
		return
	chat = randf_range(2.2, 6.5)
	var night := hour > 0.62
	var l: Array = VOICE[1 if self is Topo else BIOMES.find(biome)].filter(func(q: Array) -> bool: return q[4] == 0 or (q[4] == 2) == night)
	var sum := 0.0
	for q in l:
		sum += q[1]
	var x := randf() * sum
	for q in l:
		x -= q[1]
		if x <= 0:
			var who = Player.squad.pick_random()
			if is_instance_valid(who) and who.is_inside_tree():
				var a := randf() * TAU
				var r := randf_range(16, 48)
				var p := on(who.global_position.x + cos(a) * r, who.global_position.z + sin(a) * r) + Vector3.UP * (float(q[3]) + 1)
				Sfx.far(q[0], p, q[2], randf_range(0.88, 1.12))
			return


func _process(d: float) -> void:
	tide += d
	if stage_only:
		return
	heaven(d)
	voices(d)
	beds()
	if biome.soil == "sangue" or biome.name == "Terra":
		thunder(d)
	if torches:
		burn(d)
	if smokes:
		fume(d)
	for q in falls:
		var e := Fx.eye()
		if e and e.is_inside_tree() and e.global_position.distance_to(q) < 110 and randf() < d * 30:
			Vfx.puff(q + Vector3(randf_range(-4, 4), 0.3, randf_range(-2, 3)), Vector3(randf_range(-2, 2), randf_range(1.5, 4), randf_range(0, 3)), 0.8, randf_range(2.0, 3.8), randf_range(1.0, 1.8), Color(0.92, 0.98, 1), false, 1.2, -1.0)
	if sea:
		sea.set_shader_parameter("rings", rings)
		sea.set_shader_parameter("count", rings.size())
		sea.set_shader_parameter("now", tide)
		Cardume.mirror_to(sea)
	for i in shaking.keys():
		shaking[i] -= d
		var w := woods[i]
		var t: Transform3D = w.t
		var k: float = maxf(shaking[i], 0)
		if w.hp > 0:
			t.basis = Basis(Vector3(w.push.z, 0, -w.push.x).normalized(), sin(k * 38) * k * -0.05) * t.basis
			place(w, t)
		if k <= 0:
			shaking.erase(i)
	breeze -= d
	bare_t -= d
	if bare_new and bare_t <= 0:
		bare_t = 0.12
		show_bare()
	var c := Fx.eye()
	if ready_ and c and c.is_inside_tree():
		# Penumbra suave nas cavernas: escuro, mas nunca um breu.
		var goal := 1.0 if roofed(c.global_position) and (not Cfg.duo or Player.squad.all(func(p: Player): return not p.is_inside_tree() or roofed(p.cam.global_position))) else 0.0
		under = move_toward(under, goal, d * 1.4)
		env.ambient_light_energy = lerpf(lume, 0.62, under)
		env.fog_density = lerpf(env.fog_density, 0.0012, under)
		for n in sky_bits:
			n.visible = under < 0.5
	if not ready_ or breeze > 0 or not c or not c.is_inside_tree() or biome.is_empty():
		return
	breeze = randf_range(0.12, 0.3)
	if under > 0.5:
		return
	if Cfg.duo and not Player.squad.is_empty():
		c = (Player.squad.pick_random() as Player).cam
	scene_life(c.global_position)


func thunder(d: float) -> void:
	## Raios de vez em quando no Deserto de Sangue.
	storm -= d
	bolt = maxf(bolt - d * 3.2, 0)
	var k := bolt * (0.55 + 0.45 * sin(bolt * 41))
	sun.light_energy += k * 1.6
	roof.set_shader_parameter("flash", k)
	if storm > 0 or Player.squad.is_empty():
		return
	storm = randf_range(0.5, 2.6) if red() else randf_range(9, 26)
	var who: Player = Player.squad.pick_random()
	if not is_instance_valid(who) or not who.is_inside_tree():
		return
	var a := randf() * TAU
	var r := randf_range(90, 420)
	if red() and randf() < 0.45:
		# So o clarao dentro da nuvem.
		bolt = randf_range(0.35, 0.8)
		if randf() < 0.5:
			Sfx.far("trovao", who.global_position + Vector3(cos(a), 0.6, sin(a)) * 260, 2, randf_range(0.6, 0.85))
		return
	var p := on(who.global_position.x + cos(a) * r, who.global_position.z + sin(a) * r)
	if fallen and Pilares.near(p, 34):
		return
	bolt = 1.0
	var top := p + Vector3(randf_range(-40, 40), 190, randf_range(-40, 40))
	var at := top
	for i in 11:
		var next := top.lerp(p, (i + 1) / 11.0) + Vector3(randf_range(-9, 9), 0, randf_range(-9, 9)) * float(i < 10)
		Fx.beam(at, next, Color(1, 0.55, 0.5), 1.5, 0.42)
		Fx.beam(at, next, Color(1, 0.95, 0.92), 0.6, 0.3)
		if randf() < 0.45:
			Fx.beam(next, next + Vector3(randf_range(-26, 26), -randf_range(8, 30), randf_range(-26, 26)), Color(1, 0.5, 0.45), 0.7, 0.32)
		at = next
	Fx.boom(p, Color(1, 0.4, 0.3), 9)
	get_tree().create_timer(r / 340.0, false).timeout.connect(func(): Sfx.far("trovao", p, 8, randf_range(0.8, 1.1)))


var fume_t := 0.0


func fume(d: float) -> void:
	## Carcacas que ainda queimam: fumaca preta que sobe alto e, as vezes, uma lingua de fogo.
	fume_t -= d
	var c := Fx.eye()
	if fume_t > 0 or not c or not c.is_inside_tree():
		return
	fume_t = 0.11
	for q in smokes:
		var gap: float = c.global_position.distance_to(q.p)
		if gap > 110:
			continue
		if randf() < 0.55:
			Vfx.puff(q.p + Vector3(randf_range(-0.5, 0.5), 0.2, randf_range(-0.5, 0.5)), Vector3(0.9, 2.7, 0.3), 0.35, 2.3 * q.k, 3.2, Color(0.09, 0.08, 0.085), false, 0.5, 0.8)
		if q.hot:
			Vfx.puff(q.p + Vector3(randf_range(-0.6, 0.6), 0, randf_range(-0.4, 0.4)), Vector3.UP * 2.0, 0.3, 0.85 * q.k, 0.6, Color.WHITE, true)


func burn(d: float) -> void:
	## Arvores queimadas: brasa, labareda ou lava, so perto da camera.
	flick -= d
	if flick > 0:
		return
	flick = 0.07
	var c := Fx.eye()
	if not c or not c.is_inside_tree():
		return
	var e := c.global_position
	for q in torches:
		var gap: float = e.distance_to(q.p)
		if gap > 75 or woods[q.wood].hp <= 0:
			continue
		var s: float = q.s
		match q.kind:
			"tree_q":
				for i in 2:
					var y := randf()
					var a := randf() * TAU
					Vfx.puff(q.p + Vector3(cos(a) * lerpf(0.6, 0.25, y), lerpf(0.4, 7.0, y), sin(a) * lerpf(0.6, 0.25, y)) * s, Vector3(randf_range(-0.4, 0.4), 2.6, randf_range(-0.4, 0.4)), 0.35 * s, randf_range(0.8, 1.5) * s * lerpf(1.0, 0.6, y), randf_range(0.5, 0.9), Color.WHITE, true, 0.6, 2.0)
				if randf() < 0.25:
					Vfx.puff(q.p + Vector3.UP * 7.5 * s, Vector3(0.8, 3.2, 0.3), 0.6, 2.4, 2.4, Color(0.13, 0.11, 0.12), false, 0.7, 0.8)
				if randf() < 0.3:
					Fx.sparks(q.p + Vector3.UP * randf_range(2, 7) * s, Fx.EMBER, 2, 3, 0.05, 1.6, Vector3.UP, 50, 1.2)
				if gap < 30 and randf() < 0.02:
					Sfx.at("crepita", q.p, -6, randf_range(0.8, 1.1))
			"tree_r":
				if randf() < 0.3:
					Vfx.puff(q.p + Vector3(randf_range(-2, 2), 0.1, randf_range(-2, 2)) * s, Vector3.UP * 1.2, 0.1, 0.5, 0.8, Color.WHITE, true, 0.6, 0.8)
				if randf() < 0.08:
					Fx.sparks(q.p + Vector3.UP * randf_range(0.4, 4) * s, Color(1, 0.5, 0.12), 4, 4, 0.07, 1.0, Vector3.UP, 45, -8)
			"tree_p":
				if randf() < 0.06:
					Vfx.puff(q.p + Vector3.UP * randf_range(2, 7) * s, Vector3(0.5, 1.6, 0.2), 0.3, 1.5, 2.4, Color(0.2, 0.17, 0.18), false, 0.6, 0.6)
				if randf() < 0.05:
					Fx.sparks(q.p + Vector3.UP * randf_range(1, 6) * s, Fx.EMBER, 1, 1.5, 0.04, 1.8, Vector3.UP, 50, 0.8)


func scene_life(at: Vector3) -> void:
	## Pequenos acontecimentos em volta da camera, conforme o planeta.
	var a := randf() * TAU
	var r := randf_range(6, 26)
	var p := on(at.x + cos(a) * r, at.z + sin(a) * r)
	if flood > -INF and level(p) > -INF and randf() < 0.35:
		ripple(Vector3(p.x, flood, p.z), randf_range(0.3, 0.7))
		if randf() < 0.2:
			splash(Vector3(p.x, flood, p.z), 0.4)
	if level(p) > -INF:
		return
	for q in lakes:
		var o := Vector2(q.x - at.x, q.y - at.z)
		if o.length() > 45 or randf() > 0.5:
			continue
		var v := Vector2.from_angle(a) * sqrt(randf()) * q.z * 0.7
		var w := Vector3(q.x + v.x, q.w + 0.1, q.y + v.y)
		if level(w) < w.y - 1:
			continue
		if biome.lake == "magma":
			Vfx.puff(w, Vector3.UP * 0.6, 0.1, 0.45, 0.7, Color.WHITE, true)
			splash(w, 0.5)
		elif biome.lake == "agua":
			if randf() < 0.3:
				ripple(w, 0.5)
	if bare_at(p.x, p.z):
		return
	match biome.soil:
		"neve", "areia", "sangue":
			# Rajada que varre o chao.
			var m: Dictionary = Vfx.MAT[biome.soil]
			for i in 2:
				Vfx.puff(p + Vector3(randf_range(-1, 1), 0.15, randf_range(-1, 1)), Vector3(5.5, 0.2, 2.2) * randf_range(0.7, 1.2), 0.12, randf_range(0.5, 1.0), 1.5, m.dust, false, 0.5, 0.15)
		"terra":
			if randf() < 0.4 and "air" in biome:
				Vfx.leaves(p + Vector3.UP * 0.2, 0.8, 3, (biome.air[0] as Color).lerp(biome.air[1], randf()), 2.2)
	if biome.soil == "sangue" and randf() < 0.12:
		Vfx.puff(p, Vector3.UP * 1.6, 0.2, 1.2, 2.6, Color(0.3, 0.1, 0.1), false, 0.5, 0.7)
	if biome.name == "Terra" and randf() < 0.16:
		# Fumaca que sai do chao rachado.
		Vfx.puff(p, Vector3(0.5, 2.0, 0.2), 0.3, 1.5, 3.0, Color(0.16, 0.13, 0.13), false, 0.5, 0.7)
		if randf() < 0.5:
			Fx.sparks(p, Fx.EMBER, 5, 3.5, 0.05, 1.8, Vector3.UP, 20, 0.6)
	if biome.name == "Planalto Rubro" and randf() < 0.18:
		Vfx.puff(p, Vector3.UP * 2.6, 0.2, 1.1, 2.4, Color(0.45, 0.32, 0.34), false, 0.5, 0.9)
		Fx.sparks(p, Fx.EMBER, 5, 3.5, 0.05, 1.8, Vector3.UP, 20, 0.6)


func step(p: Vector3, yaw: float, w: float, l: float) -> void:
	## Marca de passo no chao, com neve ou areia levantada.
	if level(p) > p.y - 0.1:
		splash(p, w * 1.3)
		return
	if not stage_only:
		prints.add(p, yaw, w, l)
	if biome.deep > 0.6 and not bare_at(p.x, p.z) and p.y < h(p.x, p.z) + 0.5:
		var m: Dictionary = Vfx.MAT[biome.soil]
		Vfx.puff(p + Vector3.UP * 0.1, Vector3(randf_range(-1, 1), 1.0, randf_range(-1, 1)) * (0.5 + w), 0.05 + w * 0.15, 0.12 + w * 0.6, 0.5, m.dust)


func free_at(x: float, z: float, gap: float) -> bool:
	for q in keep:
		if Vector2(x - q.x, z - q.y).length() < q.z + gap:
			return false
	return true


func spot(gap: float, flat := 0.9) -> Vector3:
	## Ponto livre e plano dentro da area jogavel.
	for i in 12:
		var a := rng.randf() * TAU
		var r := sqrt(rng.randf()) * (PLAY - 8)
		var x := cos(a) * r
		var z := sin(a) * r
		if up(x, z).y > flat and open_at(x, z, gap):
			return on(x, z)
	return Vector3.INF


func scatter(mesh: Mesh, mat: Material, list: Array, far: float, shadow := true, owners := [], near := 0.0, rocky := false) -> void:
	# Divide em blocos para a placa de video ignorar o que esta fora da tela.
	var cells := {}
	for i in list.size():
		var t: Transform3D = list[i]
		var c := Vector2i(floori(t.origin.x / 40), floori(t.origin.z / 40))
		if c not in cells:
			cells[c] = []
		cells[c].append(i)
	for c in cells:
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.mesh = mesh
		mm.instance_count = cells[c].size()
		var mid := Vector3(c.x * 40 + 20, 0, c.y * 40 + 20)
		mid.y = h(mid.x, mid.z)
		for i in cells[c].size():
			var t: Transform3D = list[cells[c][i]]
			t.origin -= mid
			mm.set_instance_transform(i, t)
			if owners:
				(boulders if rocky else woods)[owners[cells[c][i]]].mm.append([mm, i, mid])
		var n := MultiMeshInstance3D.new()
		n.multimesh = mm
		n.material_override = mat
		n.position = mid
		n.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
		n.visibility_range_end = far + 28
		n.visibility_range_begin = near
		n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if shadow else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(n)


func leafy(a: Color, b: Color, sway: float, bend := 0.0, ground := 0.0) -> ShaderMaterial:
	var m := ShaderMaterial.new()
	m.shader = load("res://shaders/leaf.gdshader")
	m.set_shader_parameter("tint_a", a)
	m.set_shader_parameter("tint_b", b)
	m.set_shader_parameter("sway", sway)
	m.set_shader_parameter("bend", bend)
	m.set_shader_parameter("ground", ground)
	if biome.soil == "neve":
		m.set_shader_parameter("cap_k", 0.7 * (0.0 if ground > 0 else 1.0))
		m.set_shader_parameter("cap", Color(0.93, 0.96, 1.0))
	return m


func dusted() -> ShaderMaterial:
	## Madeira e ossos com neve ou areia acumulada em cima.
	var m: ShaderMaterial = Lib.toon(1.0, 0.0).duplicate()
	m.set_shader_parameter("rim", 0.25)
	m.set_shader_parameter("cap_k", biome.cap)
	m.set_shader_parameter("cap", Color(0.93, 0.96, 1.0) if biome.soil == "neve" else biome.grass_b)
	return m


func verdure(id: String, dust: Material) -> Material:
	## Material de cada planta rasteira neste planeta.
	match id:
		"grass", "tall", "drygrass": return leafy(biome.grass_a.lightened(0.05), biome.grass_b.lightened(0.08), 0.16, 0.8, 0.85) if id != "drygrass" or biome.soil == "areia" else leafy(Color(0.5, 0.45, 0.35), Color(0.62, 0.56, 0.42), 0.16, 0.8, 0.6)
		"fern", "bush", "geada", "baga":
			var c: Array = {fern = [Color(0.2, 0.46, 0.2), Color(0.42, 0.6, 0.24)], bush = [Color(0.18, 0.42, 0.22), Color(0.44, 0.56, 0.22)], geada = [Color(0.2, 0.36, 0.4), Color(0.42, 0.52, 0.5)], baga = [Color(0.12, 0.3, 0.24), Color(0.2, 0.4, 0.26)]}[id]
			c = biome.get("copa", {}).get(id, c)
			if biome.lake == "magma":
				c = [Color(0.62, 0.18, 0.18), Color(0.86, 0.46, 0.18)]
			return painted(c[0], c[1], 0.07, 0.35)
		"taioba", "sino", "trevo", "aloe", "pera", "espiral", "urna", "coral", "brasinha", "rolante", "anemona", "estrela":
			return painted(Color(0.56, 0.56, 0.56), Color(0.68, 0.66, 0.62), 0.05 if id not in ["pera", "coral", "aloe", "rolante", "estrela"] else 0.01, 0.3 if id not in ["pera", "coral"] else 0.0, 0.0)
		"cristais": return Lib.toon(1.4, 0.9)
		"snowlump": return drift()
		"alga": return painted(Color(0.5, 0.5, 0.5), Color(0.66, 0.7, 0.6), 0.22, 0.9, 0.0)
		"reeds": return leafy(biome.leaf_a.lightened(0.1), biome.leaf_b, 0.06, 0.3)
		"flower": return leafy(Color(0.75, 0.6, 0.7), Color(0.6, 0.68, 0.8), 0.1, 0.5)
		"shroom": return Lib.toon(1.0, 0.5)
		_: return dust
	return dust


func drift() -> ShaderMaterial:
	## Montinho de neve com a mesma textura do chao, sem pedra nas ladeiras.
	var m: ShaderMaterial = soil_mat.duplicate()
	m.set_shader_parameter("rock_a", biome.grass_a)
	m.set_shader_parameter("rock_b", biome.grass_b)
	m.set_shader_parameter("dirt", biome.grass_a)
	m.set_shader_parameter("print_deep", 0.0)
	m.set_shader_parameter("bare", null)
	return m


func cover() -> void:
	var dust := dusted()
	var mats := {}
	jobs.clear()
	var k: float = Cfg.much([0.18, 0.35, 0.65, 1.0]) * 0.8
	var far := {grass = 62.0, tall = 70.0, fern = 85.0, bush = 120.0, flower = 62.0, shroom = 75.0, twigs = 55.0, pebbles = 60.0, snowlump = 90.0, drygrass = 70.0, drybush = 90.0, reeds = 90.0, taioba = 85.0, sino = 85.0, trevo = 55.0, geada = 80.0, baga = 95.0, cristais = 110.0, aloe = 95.0, pera = 120.0, rolante = 95.0, espiral = 95.0, urna = 95.0, coral = 100.0, brasinha = 70.0, alga = 75.0, anemona = 70.0, estrela = 45.0}
	var n := int(ceil((PLAY + 66) / 40))
	var list: Dictionary = biome.cover.duplicate()
	if biome.lake == "agua":
		list.reeds = 0.5 if flood == -INF else 0.06
	for id: String in list:
		mats[id] = verdure(id, dust)
		var patch := FastNoiseLite.new()
		patch.seed = hash(id)
		patch.frequency = 0.045
		for cz in range(-n, n):
			for cx in range(-n, n):
				if Vector2(cx * 40 + 20, cz * 40 + 20).length() > PLAY + 90:
					continue
				var c: int = int(1600 * list[id] * (k if list[id] > 0.02 else 1.0))
				jobs.append({id = id, x = cx * 40.0, z = cz * 40.0, n = maxi(c, 1) if randf() < 1600 * list[id] else c, patch = patch, seed = rng.randi(), buf = PackedFloat32Array(), y = h(cx * 40 + 20, cz * 40 + 20)})
	# Mapa de folga: distancia ate o obstaculo mais proximo, a cada meio metro.
	room.resize(ROOM * ROOM)
	room.fill(255)
	for c in grid:
		for q: Vector3 in grid[c]:
			var u := (q.x + SIZE / 2) * 2
			var w := (q.y + SIZE / 2) * 2
			var reach := (q.z + 1.4) * 2
			for j in range(maxi(int(w - reach), 0), mini(int(w + reach) + 2, ROOM)):
				for i in range(maxi(int(u - reach), 0), mini(int(u + reach) + 2, ROOM)):
					var v := int(clampf((sqrt((i - u) * (i - u) + (j - w) * (j - w)) / 2 - q.z + 0.5) * 100, 0, 255))
					if v < room[j * ROOM + i]:
						room[j * ROOM + i] = v
	await rest()
	crew = WorkerThreadPool.add_group_task(grow, jobs.size())
	await joined()
	var done := 0
	for q in jobs:
		if q.buf.is_empty():
			continue
		if q.id in THICK:
			var cell := Vector2i(roundi(q.x / 40), roundi(q.z / 40))
			var tile: PackedByteArray = brushes.get(cell, PackedByteArray())
			tile.resize(1600)
			var kind: int = THICK[q.id]
			for i in 1600:
				if q.seen[i] and tile[i] < kind:
					tile[i] = kind
			brushes[cell] = tile
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.mesh = Lib.parts("world/" + q.id)["m"]
		mm.instance_count = q.buf.size() / 12
		mm.buffer = q.buf
		var m := MultiMeshInstance3D.new()
		m.multimesh = mm
		m.material_override = mats[q.id]
		m.position = Vector3(q.x + 20, q.y, q.z + 20)
		m.visibility_range_end = far[q.id] + 28
		m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if q.id in ["bush", "fern", "drybush", "snowlump", "taioba", "baga", "cristais", "aloe", "pera", "urna", "coral"] else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(m)
		if q.id == "snowlump":
			for i in mm.instance_count:
				var lx: float = q.x + 20 + q.buf[i * 12 + 3]
				var lz: float = q.z + 20 + q.buf[i * 12 + 11]
				var lc := Vector2i(floori(lx / 8), floori(lz / 8))
				if lc not in lumps:
					lumps[lc] = []
				lumps[lc].append([mm, i, lx, lz])
		if q.id == "baga":
			# As frutas acompanham cada arbusto.
			var f := m.duplicate() as MultiMeshInstance3D
			f.multimesh = mm.duplicate()
			f.multimesh.mesh = Lib.parts("world/bagas")["m"]
			var fm := (mats.baga as ShaderMaterial).duplicate() as ShaderMaterial
			fm.set_shader_parameter("cut", 0.0)
			fm.set_shader_parameter("fade", 2.0)
			fm.set_shader_parameter("tint_a", Color.WHITE * 0.8)
			fm.set_shader_parameter("tint_b", Color.WHITE * 0.8)
			fm.set_shader_parameter("cap_k", 0.0)
			f.material_override = fm
			f.visibility_range_end = 70
			f.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			add_child(f)
			fruit[mm] = f.multimesh
		if q.id in SOFT:
			for i in mm.instance_count:
				var at := m.position + Vector3(q.buf[i * 12 + 3], q.buf[i * 12 + 7], q.buf[i * 12 + 11])
				var sc := Vector2i(floori(at.x / 8), floori(at.z / 8))
				if sc not in shrubs:
					shrubs[sc] = []
				shrubs[sc].append([mm, i, at, q.id])
		done += 1
		if done % 90 == 0:
			await rest()
	jobs.clear()
	room.clear()


# Arbustos que se desfazem com dano, por celula de 8 m: malha, indice, lugar e especie.
const SOFT := {baga = 0.75, bush = 0.95, fern = 0.6, geada = 0.6, taioba = 0.7, drybush = 0.7, sino = 0.6, espiral = 0.6, aloe = 0.6, urna = 0.6, cristais = 0.6}
var shrubs := {}
var fruit := {}


func prune(p: Vector3, r: float) -> void:
	## Dano perto do chao arrebenta os arbustos: folhas para todo lado e as bagas saltam.
	var n := ceili((r + 1.0) / 8)
	var c := Vector2i(floori(p.x / 8), floori(p.z / 8))
	var shown := 0
	for j in range(-n, n + 1):
		for i in range(-n, n + 1):
			var l: Array = shrubs.get(c + Vector2i(i, j), [])
			for k in range(l.size() - 1, -1, -1):
				var at: Vector3 = l[k][2]
				var wide: float = SOFT[l[k][3]]
				if Vector2(at.x - p.x, at.z - p.z).length() > r + wide or p.y < at.y - r or p.y > at.y + 1.1 + r:
					continue
				var gone := Transform3D(Basis.from_scale(Vector3.ONE * 0.0001), Vector3.DOWN * 40)
				(l[k][0] as MultiMesh).set_instance_transform(l[k][1], gone)
				if l[k][0] in fruit:
					(fruit[l[k][0]] as MultiMesh).set_instance_transform(l[k][1], gone)
				var id: String = l[k][3]
				l.remove_at(k)
				shown += 1
				if shown > 6:
					continue
				at.y += 0.4
				if id == "cristais":
					Vfx.burst("gelo", at, 0.7, 8, 2)
					continue
				Vfx.leaves(at, 0.5, 9, leaf_tint(id), 1.6)
				if biome.soil == "neve":
					Vfx.puff(at, Vector3.UP * 0.8, 0.12, 0.6, 0.7, Color(0.93, 0.96, 1.0))
				if id == "baga":
					Fx.sparks(at, Color(0.85, 0.06, 0.08), 16, 5, 0.075, 1.0, Vector3.UP, 70)
				Sfx.at("plop", at, -10, 0.7)


func leaf_tint(id: String) -> Color:
	if biome.lake == "magma":
		return Color(0.75, 0.32, 0.18)
	if id in biome.get("copa", {}):
		return biome.copa[id][1]
	return {baga = Color(0.16, 0.36, 0.25), bush = Color(0.3, 0.5, 0.22), fern = Color(0.3, 0.52, 0.22), geada = Color(0.32, 0.45, 0.45), drybush = Color(0.5, 0.4, 0.26)}.get(id, biome.leaf_b)


# Mapa do mato, um byte por metro: 1 grama, 2 capim alto, 3 arbusto.
const THICK := {grass = 1, trevo = 1, brasinha = 1, tall = 2, drygrass = 2, reeds = 2, geada = 2, alga = 1, bush = 3, fern = 3, drybush = 3, taioba = 3, baga = 3, sino = 2, espiral = 3, aloe = 3}
var brushes := {}


func brush_at(p: Vector3) -> int:
	var c := Vector2i(floori(p.x / 40), floori(p.z / 40))
	if c not in brushes:
		return 0
	return brushes[c][clampi(int(p.z - c.y * 40), 0, 39) * 40 + clampi(int(p.x - c.x * 40), 0, 39)]


const ROOM := 2161
var room := PackedByteArray()


func grow(i: int) -> void:
	# Roda em paralelo: so le o relevo e a ocupacao, e toda conta tem tipo definido (ver row).
	var q: Dictionary = jobs[i]
	var qx: float = q.x
	var qy: float = q.y
	var qz: float = q.z
	var total: int = q.n
	var patch: FastNoiseLite = q.patch
	var r := RandomNumberGenerator.new()
	r.seed = q.seed
	var id: String = q.id
	var gap: float = {grass = -0.15, tall = 0.1, twigs = 0.5, pebbles = 0.2, bush = 0.9, fern = 0.6, snowlump = 0.8, drybush = 0.6, trevo = 0.1, baga = 0.7, cristais = 0.6, pera = 0.7, coral = 0.5}.get(id, 0.3)
	var thin := id in ["grass", "tall", "twigs", "pebbles", "drygrass", "snowlump"]
	var edge: float = {grass = -0.42, pebbles = -9.0, reeds = -9.0, drygrass = -0.15, snowlump = -0.3, bush = -0.1, fern = -0.15, geada = -0.15, aloe = -0.2, rolante = -0.4, cristais = -0.1, trevo = 0.05}.get(id, 0.0)
	var b := PackedFloat32Array()
	var seen := PackedByteArray()
	seen.resize(1600)
	var pond: Array[Vector4] = []
	for w: Vector4 in lakes:
		if Vector2(w.x - qx - 20, w.y - qz - 20).length() < w.z * 1.05 + 32:
			pond.append(w)
	var free: Array[Vector3] = []
	for w: Vector3 in keep:
		if Vector2(w.x - qx - 20, w.y - qz - 20).length() < w.z + 32:
			free.append(w)
	var least := int((gap + 0.5) * 100)
	for k: int in total:
		var x: float = qx + r.randf() * 40
		var z: float = qz + r.randf() * 40
		if x * x + z * z > (PLAY + 66) * (PLAY + 66) or rare and x * x + z * z > (RIM - 8) * (RIM - 8) or patch.get_noise_2d(x, z) < edge:
			continue
		var home := thin and x * x + z * z < 121.0
		if not home and id != "reeds" and room[int((z + SIZE / 2) * 2 + 0.5) * ROOM + int((x + SIZE / 2) * 2 + 0.5)] < least:
			continue
		var shore := false
		var wet := false
		for w: Vector4 in pond:
			var d := lake_d(w, x, z)
			var y := h(x, z)
			if d < w.z + 2 and y < w.w + 0.25:
				wet = true
				shore = y > w.w - 0.55
		if flood > -INF:
			var y := h(x, z)
			wet = y < flood + 0.25
			shore = y > flood - 0.2 and wet
			if id in ["alga", "anemona"]:
				if y > flood - 0.12:
					continue
				wet = false
			elif id in ["coral", "estrela", "pebbles"]:
				wet = false
		if id == "reeds" and not shore or id != "reeds" and wet:
			continue
		var u := up(x, z)
		if u.y < 0.8:
			continue
		if not home and id != "reeds":
			var shut := false
			for w: Vector3 in free:
				if Vector2(x - w.x, z - w.y).length() < w.z + gap:
					shut = true
					break
			if shut:
				continue
		var s := r.randf_range(0.75, 1.35)
		var t := Basis(Quaternion(Vector3.UP, u.slerp(Vector3.UP, 0.3))) * Basis(Vector3.UP, r.randf() * TAU)
		t = t.scaled_local(Vector3.ONE * s)
		seen[mini(int(z - qz), 39) * 40 + mini(int(x - qx), 39)] = 1
		b.append_array(PackedFloat32Array([t.x.x, t.y.x, t.z.x, x - qx - 20, t.x.y, t.y.y, t.z.y, h(x, z) - qy, t.x.z, t.y.z, t.z.z, z - qz - 20]))
	q.buf = b
	q.seen = seen


func trunks() -> void:
	## Troncos caidos deitados no relevo, tocos e ossadas, cada um com seu espaco.
	var dust := dusted()
	var list := []
	var bole := (Lib.parts("world/log")["m"] as Mesh).get_faces()
	for i in int(biome.logs * 12 * MORE):
		if list.size() >= biome.logs * MORE:
			break
		var p := Vector2.from_angle(rng.randf() * TAU) * sqrt(rng.randf()) * PLAY
		var dir := Vector2.from_angle(rng.randf() * TAU)
		var s := rng.randf_range(0.8, 1.5)
		var a := p - dir * 2.1 * s
		var c := p + dir * 2.1 * s
		var ya := h(a.x, a.y)
		var yc := h(c.x, c.y)
		if absf((ya + yc) / 2 - h(p.x, p.y)) > 0.22 or absf(ya - yc) > 1.5 * s:
			continue
		if not (open_at(p.x, p.y, 1.0 * s) and open_at(a.x, a.y, 0.9 * s) and open_at(c.x, c.y, 0.9 * s)):
			continue
		var x := Vector3(c.x - a.x, yc - ya, c.y - a.y).normalized()
		var z := x.cross(up(p.x, p.y)).normalized()
		var b := Basis(x, z.cross(x), z)
		var mid := Vector3(p.x, maxf((ya + yc) / 2, h(p.x, p.y)) + 0.04, p.y)
		list.append(Transform3D(b.scaled_local(Vector3.ONE * s), mid))
		var wrap := ConcavePolygonShape3D.new()
		var fc := bole.duplicate()
		for v in fc.size():
			fc[v] = b * (fc[v] * s)
		wrap.set_faces(fc)
		block(wrap, Transform3D(Basis(), mid), "madeira")
		var heart := block(CapsuleShape3D.new(), Transform3D(b * Basis(Vector3.BACK, PI / 2), mid + b.y * 0.32 * s), "madeira")
		heart.shape.radius = 0.24 * s
		heart.shape.height = 3.8 * s
		for q in [a, p, c]:
			claim(q.x, q.y, 1.0 * s)
	scatter(Lib.parts("world/log")["m"], dust, list, 140)
	var d := Lib.parts("world/natureza").duplicate()
	d["toco"] = Lib.parts("world/toco")["m"]
	var plan := [["toco", biome.stumps, 1.2, "madeira", Vector2(0.7, 1.3)]]
	if biome.soil == "neve":
		plan.append(["gelo", 70, 1.2, "gelo", Vector2(0.7, 2.6)])
	if biome.soil == "areia":
		plan.append(["costela", 14, 3.6, "pedra", Vector2(0.9, 2.2)])
		plan.append(["cranio", 7, 2.6, "pedra", Vector2(0.9, 2.4)])
	for q in plan:
		var l := []
		for i in int(q[1] * 8 * MORE):
			if l.size() >= q[1] * MORE:
				break
			var s := rng.randf_range(q[4].x, q[4].y)
			var p := spot(q[2] * s, 0.93)
			if p == Vector3.INF:
				continue
			var t := Transform3D(Basis(Quaternion(Vector3.UP, up(p.x, p.z))) * Basis(Vector3.UP, rng.randf() * TAU) * Basis.from_scale(Vector3.ONE * s), p)
			l.append(t)
			claim(p.x, p.z, q[2] * s)
			if q[0] == "costela":
				var tm := (d[q[0]] as Mesh).create_trimesh_shape()
				var f := tm.get_faces()
				for v in f.size():
					f[v] = t.basis * f[v]
				tm.set_faces(f)
				block(tm, Transform3D(Basis(), t.origin), q[3])
			else:
				var pts := PackedVector3Array()
				for v: Vector3 in (d[q[0]] as Mesh).surface_get_arrays(0)[Mesh.ARRAY_VERTEX]:
					pts.append(t.basis * v)
				var cx := ConvexPolygonShape3D.new()
				cx.points = pts
				block(cx, Transform3D(Basis(), t.origin), q[3])
		scatter(d[q[0]], Lib.toon(0.6, 0.9) if q[0] == "gelo" else dust, l, 200)


static var hulls := {}


static func rib_hull(g: int) -> ConvexPolygonShape3D:
	if g not in hulls:
		hulls[g] = (Lib.parts("world/obras")["caco%d" % g] as Mesh).create_convex_shape(true, true)
	return hulls[g]


func sized(hull: ConvexPolygonShape3D, k: Vector3) -> ConvexPolygonShape3D:
	## Casco convexo ja no tamanho: a fisica nao gosta de escala no no.
	var c := ConvexPolygonShape3D.new()
	var l := hull.points
	for i in l.size():
		l[i] *= k
	c.points = l
	return c


func block(shape: Shape3D, t: Transform3D, mat: String, size := Vector3.ZERO) -> CollisionShape3D:
	if mat not in solids:
		var sb := StaticBody3D.new()
		sb.set_meta("mat", mat)
		add_child(sb)
		solids[mat] = sb
	if shape is BoxShape3D:
		shape.size = size
	var c := CollisionShape3D.new()
	c.shape = shape
	c.transform = t
	solids[mat].add_child(c)
	return c


func trees() -> void:
	if biome.trees.is_empty():
		return
	var lists := {}
	var taken := 0
	var near_by := {}       # celula de 16 m -> arvores ja plantadas
	var baked := {}
	var grove := FastNoiseLite.new()
	grove.seed = rng.randi() % 999
	grove.frequency = 0.02
	for i in int(9000 * MORE):
		if taken > biome.forest * MORE * 0.6:
			break
		var a := rng.randf() * TAU
		var r := sqrt(rng.randf()) * ((PLAY + 90) if not rare else PLAY - 4)
		var p := Vector2(cos(a), sin(a)) * r
		var id: String = biome.trees[rng.randi() % biome.trees.size()]
		if "low" in biome and i >= int(5200 * MORE):
			# As gigantes escolhem lugar primeiro; as menores preenchem o resto.
			id = biome.low[rng.randi() % biome.low.size()]
			if id == "tree_d" and lists.get(id, []).size() >= 34 * MORE:
				continue
		var q: Dictionary = TREE.get(id, TREE.padrao)
		if grove.get_noise_2d(p.x, p.y) < -0.08 and r < PLAY and q.gap < 20 or up(p.x, p.y).y < q.flat or not open_at(p.x, p.y, q.room) or level(on(p.x, p.y)) > -INF and not q.get("wet", false):
			continue
		# Arvore gigante nao tapa construcao gigante.
		if q.gap > 20 and marks.any(func(k: Vector4) -> bool: return Vector2(k.x, k.y).distance_to(p) < k.z + 42):
			continue
		var ok := true
		var nc := Vector2i(floori(p.x / 16), floori(p.y / 16))
		for j in range(-2, 3):
			for k in range(-2, 3):
				for o: Vector3 in near_by.get(nc + Vector2i(k, j), []):
					var g: float = (o.z + q.gap) / 2 * (1.72 if q.gap < 20 else (1.75 if biome.lake == "magma" else 1.35))
					if Vector2(o.x, o.y).distance_squared_to(p) < g * g:
						ok = false
		if not ok:
			continue
		var giant: bool = q.gap > 20
		var s := rng.randf_range(q.lo, q.hi)
		s = snappedf(s, 0.15 if giant else 0.1)
		if giant:
			pass
		elif id == "tree_d" and biome.lake == "magma":
			s *= 1.6
		var at := on(p.x, p.y)
		if giant:
			# Raizes gigantes precisam de chao em toda a volta.
			var firm := true
			for k in 10:
				var o: Vector2 = p + Vector2.from_angle(k * TAU / 10) * q.rad * s * 3.0
				if h(o.x, o.y) < at.y - 1.15 * s:
					firm = false
			if not firm:
				continue
		taken += 1
		if nc not in near_by:
			near_by[nc] = []
		near_by[nc].append(Vector3(p.x, p.y, q.gap))
		root_(id, at, s, q, baked, lists)
		claim(p.x, p.y, q.claim * s)
	# Construcoes que pedem mato: as arvores sao as mesmas do planeta, nos lugares marcados no modelo.
	for i in marks.size():
		if not Titas.tem(titan[i][0]):
			continue
		var pe := Transform3D(Basis(Vector3.UP, titan[i][2]).scaled(Vector3.ONE * titan[i][1]), Vector3(marks[i].x, marks[i].w, marks[i].y))
		for e: Array in Titas.arvores(titan[i][0]):
			var id: String = (["tree_i", "tree_n", "tree_o", "tree_n"] if biome.relief == "ilhas" else ["tree_i", "tree_i", "tree_j"] if biome.soil == "areia" else ["tree_a", "tree_b", "tree_f"])[rng.randi() % 3]
			root_(id, pe * Vector3(e[0], e[1], e[2]), snappedf(e[3], 0.1), TREE.get(id, TREE.padrao), baked, lists)
	# No alto do morro em arcos nascem as mesmas arvores do planeta.
	for i in marks.size():
		if titan[i][0] != "arcoes":
			continue
		var t := Transform3D(Basis(Vector3.UP, titan[i][2]).scaled(Vector3.ONE * titan[i][1]), Vector3(marks[i].x, marks[i].w, marks[i].y))
		var hill: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://assets/world/morro.json"))
		for e: Array in hill.arvores:
			var id: String = ["tree_a", "tree_b", "tree_f", "tree_a", "tree_e"][rng.randi() % 5]
			var q: Dictionary = TREE.get(id, TREE.padrao)
			root_(id, t * Vector3(e[0], e[1], e[2]), snappedf(rng.randf_range(q.lo, q.hi) * 0.85, 0.1), q, baked, lists)
		var by := {grass = [], trevo = [], fern = [], flower = [], tall = []}
		var many := int(hill.chao.size() * Cfg.much([0.2, 0.4, 0.7, 1.0]))
		for j in many:
			var e: Array = hill.chao[j]
			var up_ := Vector3(e[3], e[4], e[5])
			var x := up_.cross(Vector3.FORWARD.rotated(Vector3.UP, rng.randf() * TAU)).normalized()
			var id: String = ["grass", "grass", "grass", "grass", "tall", "trevo", "trevo", "flower", "fern"][j % 9]
			by[id].append(Transform3D(Basis(t.basis.orthonormalized() * x, t.basis.orthonormalized() * up_, t.basis.orthonormalized() * x.cross(up_)).scaled(Vector3.ONE * rng.randf_range(0.8, 1.5)), t * Vector3(e[0], e[1] - 0.05, e[2])))
		for id: String in by:
			scatter(Lib.parts("world/" + id)["m"], verdure(id, dusted()), by[id], 110, false)
	for id: String in lists:
		var far := 420.0 if id.begins_with("giga") else 260.0
		var ts: Array = lists[id].map(func(n: int): return woods[n].t)
		var split := 95.0 if id.begins_with("giga") else 58.0
		var has := "wood_f" in Lib.parts("world/" + id) if id != "cacto" else false
		for q in looks(id):
			scatter(q[0], q[1], ts, far if not has else split - 28.0, true, lists[id])
		if has:
			for q in looks(id, "_f"):
				scatter(q[0], q[1], ts, far, true, lists[id], split)


func root_(id: String, at: Vector3, s: float, q: Dictionary, baked: Dictionary, lists: Dictionary) -> void:
	## Planta uma arvore com tronco solido e que pode ser derrubada.
	var giant: bool = q.gap > 20
	var yaw := Basis(Vector3.UP, rng.randf() * TAU)
	var w := {id = id, t = Transform3D(yaw.scaled(Vector3.ONE * s), at - Vector3.UP * 0.1), hp = q.hp * s, s = s, mm = [], shapes = [], push = Vector3.FORWARD}
	# Colisao pela propria forma do tronco e das raizes, com um miolo solido.
	var mat := "cogumelo" if id == "tree_d" else "madeira"
	var key := "%s%.2f" % [id, s]
	if key not in baked:
		baked[key] = foot(husk(id), s, 99.0 if id != "tree_e" else 5.0)
	w.shapes.append(block(baked[key], Transform3D(yaw, at - Vector3.UP * 0.1), mat))
	var c := CylinderShape3D.new()
	c.radius = maxf(q.rad * s * (0.55 if id != "tree_m" else 0.8), q.rad * 0.62)
	c.height = 5.0 * s if not giant else q.tall * s * 0.8
	w.shapes.append(block(c, Transform3D(Basis(), at + Vector3.UP * c.height * 0.5), mat))
	if id == "tree_d":
		w.shapes.append(block(dome("world/tree_d", yaw.scaled(Vector3.ONE * s)), Transform3D(Basis(), w.t.origin), "cogumelo"))
	if id in ["tree_q", "tree_r", "tree_p"]:
		torches.append({p = at, s = s, kind = id, wood = woods.size()})
	var n := woods.size()
	for x: CollisionShape3D in w.shapes:
		x.set_meta("tree", n)
		if id == "cacto":
			x.set_meta("cacto", true)
	woods.append(w)
	var cell := Vector2i(floori(at.x / 16), floori(at.z / 16))
	if cell not in wood_at:
		wood_at[cell] = []
	wood_at[cell].append(n)
	if id not in lists:
		lists[id] = []
	lists[id].append(n)


func looks(id: String, far := "") -> Array:
	## Malhas e materiais de cada arvore; "_f" e a versao distante.
	if id == "cacto":
		return [[Lib.parts("world/natureza").cacto, Lib.toon(1.2, 0.1)]]
	var d := Lib.parts("world/" + id)
	if not bark:
		bark = dusted()
	var skin: ShaderMaterial = {tree_d = Lib.toon(1.5, 0.15), tree_h = Lib.toon(1.2, 0.9), tree_p = Lib.toon(2.6, 0.1), tree_q = Lib.toon(2.6, 0.1), tree_r = Lib.toon(3.4, 0.1)}.get(id, bark)
	var l := [[frio(d["wood" + far]) if "copa" in biome else d["wood" + far], skin]]
	if "leaf" in d:
		l.append([d["leaf" + far], Lib.toon(1.5, 0.3) if id == "tree_d" else crown(id)])
	return l


var frios := {}


func frio(m: Mesh) -> Mesh:
	## Tronco do Reino: o musgo verde-vivo vira liquen cinza, como as copas.
	if m in frios:
		return frios[m]
	var r := ArrayMesh.new()
	for s in m.get_surface_count():
		var a: Array = m.surface_get_arrays(s)
		if a[Mesh.ARRAY_COLOR] != null:
			var c: PackedColorArray = a[Mesh.ARRAY_COLOR]
			for i in c.size():
				var q: Color = c[i]
				var verde := clampf((q.g - maxf(q.r, q.b * 1.1)) * 9.0, 0.0, 1.0)
				if verde > 0.0:
					var v := q.get_luminance()
					c[i] = q.lerp(Color(v * 0.98, v * 1.02, v * 0.94, q.a), verde * 0.9)
			a[Mesh.ARRAY_COLOR] = c
		r.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a)
	frios[m] = r
	return r


## Cores proprias de cada copa (as outras usam as do planeta).
const CROWN := {
	tree_b = [Color(0.12, 0.4, 0.2), Color(0.34, 0.55, 0.2)], tree_f = [Color(0.16, 0.5, 0.46), Color(0.42, 0.66, 0.5)],
	tree_c = [Color(0.09, 0.28, 0.27), Color(0.16, 0.38, 0.31)], tree_g = [Color(0.8, 0.52, 0.16), Color(0.92, 0.7, 0.26)],
	tree_i = [Color(0.3, 0.46, 0.16), Color(0.5, 0.6, 0.22)], tree_j = [Color(0.36, 0.48, 0.2), Color(0.6, 0.62, 0.24)], tree_k = [Color(0.4, 0.45, 0.16), Color(0.62, 0.56, 0.2)],
	giga_a = [Color(0.6, 0.14, 0.12), Color(0.84, 0.32, 0.14)], giga_b = [Color(0.42, 0.13, 0.2), Color(0.62, 0.24, 0.2)], giga_c = [Color(0.8, 0.4, 0.12), Color(0.92, 0.62, 0.2)],
	tree_s = [Color(0.78, 0.08, 0.1), Color(0.95, 0.2, 0.14)],
	tree_l = [Color(0.5, 0.1, 0.24), Color(0.74, 0.2, 0.24)], tree_m = [Color(0.86, 0.5, 0.16), Color(0.94, 0.72, 0.28)],
}
var crowns := {}


func crown(id: String) -> ShaderMaterial:
	if id not in crowns:
		var c: Array = biome.get("copa", {}).get(id, CROWN.get(id, [biome.leaf_a, biome.leaf_b]))
		crowns[id] = painted(c[0], c[1], 0.2 if id != "tree_b" else 0.26)
		if id in ["tree_c", "giga_b"]:
			# Conifera: galhos modelados, sem recorte de atlas.
			crowns[id] = painted(c[0], c[1], 0.16, 0.0, 0.0)
			if biome.soil == "neve":
				crowns[id].set_shader_parameter("cap_k", 0.6)
	return crowns[id]


func painted(a: Color, b: Color, sway: float, bend := 0.0, cut := 1.0) -> ShaderMaterial:
	## Folhagem recortada do atlas, ou planta de cor propria quando cut = 0.
	var m := ShaderMaterial.new()
	m.shader = load("res://shaders/folha.gdshader")
	m.set_shader_parameter("atlas", load("res://assets/world/folhas.png"))
	m.set_shader_parameter("tint_a", a)
	m.set_shader_parameter("tint_b", b)
	m.set_shader_parameter("sway", sway)
	m.set_shader_parameter("bend", bend)
	m.set_shader_parameter("cut", cut)
	if biome.soil == "neve":
		m.set_shader_parameter("cap_k", 0.8 if cut > 0.5 else 0.35)
		m.set_shader_parameter("cap", Color(0.93, 0.96, 1.0))
	return m


var bark: ShaderMaterial


func husk(id: String) -> Mesh:
	## Malha usada como colisor: o casco do tronco quando existe.
	if id == "cacto":
		return Lib.parts("world/natureza").cacto
	var d := Lib.parts("world/" + id)
	return d.col if "col" in d else d.wood


func foot(m: Mesh, s: float, top: float) -> ConcavePolygonShape3D:
	var f := m.get_faces()
	var o := PackedVector3Array()
	for i in range(0, f.size(), 3):
		if minf(f[i].y, minf(f[i + 1].y, f[i + 2].y)) < top:
			for k in 3:
				o.append(f[i + k] * s)
	var c := ConcavePolygonShape3D.new()
	c.backface_collision = true
	c.set_faces(o)
	return c


static var domes := {}


func dome(id: String, b: Basis) -> ConvexPolygonShape3D:
	## Chapeu do cogumelo: da para ficar em pe em cima.
	if id not in domes:
		var pts := PackedVector3Array()
		var v: PackedVector3Array = (Lib.parts(id)["leaf"] as Mesh).surface_get_arrays(0)[Mesh.ARRAY_VERTEX]
		for i in range(0, v.size(), maxi(v.size() / 90, 1)):
			pts.append(v[i])
		domes[id] = pts
	var c := ConvexPolygonShape3D.new()
	var o := PackedVector3Array()
	for v: Vector3 in domes[id]:
		o.append(b * v)
	c.points = o
	return c


func place(w: Dictionary, t: Transform3D) -> void:
	for q in w.mm:
		(q[0] as MultiMesh).set_instance_transform(q[1], Transform3D(t.basis, t.origin - q[2]))


func chip(p: Vector3, r: float, dmg: float) -> void:
	## Golpe em area de um jogador: racha as costelas de templo por perto.
	for b in bones:
		if is_instance_valid(b) and b.hp > 0 and b.global_position.distance_squared_to(p) < 400:
			if b.close_to(p) < r:
				b.hit(dmg, p)


var felled := 0          # arvores que os jogadores derrubaram neste mundo
var ours := false        # o golpe de agora e de um jogador ou do pet dele


func raze(p: Vector3, r: float, dmg: float) -> void:
	## O mesmo que wreck, vindo de um jogador: as arvores contam para a conquista.
	ours = true
	if Proezas.me:
		Proezas.me.tap(p)
	wreck(p, r, dmg)
	ours = false


func chop(h_: Dictionary, dmg: float, dir: Vector3) -> void:
	## Dano na arvore que um raio acertou.
	prune(h_.position, 0.35)
	if Proezas.me:
		Proezas.me.tap(h_.position)
	if h_.collider is Costela:
		h_.collider.hit(dmg, h_.position)
		return
	if h_.collider is Rolante:
		h_.collider.bust(dir)
		return
	if not h_.collider is StaticBody3D or not h_.collider in solids.values():
		return
	var b: StaticBody3D = h_.collider
	if b.get_meta("mat", "") == "madeira" and biome.lake == "magma" and randf() < 0.6:
		soot(h_.position, 0.35, 5)   # galho queimado solta po preto
	var c: Object = b.shape_owner_get_owner(b.shape_find_owner(h_.shape))
	if c and c.has_meta("tree"):
		ours = true
		hurt_tree(c.get_meta("tree"), dmg, dir)
		ours = false


func wreck(p: Vector3, r: float, dmg: float) -> void:
	## Explosao ou pisada: machuca as arvores em volta, que caem para longe dela.
	prune(p, r * 0.8)
	for q: Rolante in get_tree().get_nodes_in_group("rolante"):
		if q.global_position.distance_to(p) < r + 1.0:
			q.bust(q.global_position - p)
	var c := Vector2i(floori(p.x / 16), floori(p.z / 16))
	for j in range(-1, 2):
		for i in range(-1, 2):
			for n: int in wood_at.get(c + Vector2i(i, j), []):
				var w := woods[n]
				if w.hp <= 0:
					continue
				var q: Dictionary = TREE.get(w.id, TREE.padrao)
				var o := Vector3(w.t.origin.x - p.x, 0, w.t.origin.z - p.z)
				if o.length() < r + q.rad * w.s and p.y < w.t.origin.y + q.tall * w.s + r and p.y > w.t.origin.y - r:
					hurt_tree(n, dmg, o.normalized() if o.length() > 0.1 else Vector3.FORWARD)


func hurt_tree(n: int, dmg: float, dir: Vector3) -> void:
	var w := woods[n]
	if w.hp <= 0:
		return
	w.hp -= dmg
	dir.y = 0
	w.push = dir.normalized() if dir.length() > 0.05 else Vector3.FORWARD
	var q: Dictionary = TREE.get(w.id, TREE.padrao)
	var tint := tone(w.id)
	if w.id in BURNT:
		for k in (2 if w.hp > 0 else 5):
			soot(w.t.origin + Vector3.UP * q.tall * w.s * randf_range(0.15, 0.8), 0.6 * w.s, 8 if w.hp > 0 else 14)
	if w.hp > 0:
		shaking[n] = 0.45 if q.gap < 20 else 0.2
		if randf() < 0.5:
			Vfx.leaves(w.t.origin + Vector3.UP * q.tall * w.s * 0.8, 1.6 * w.s, 3, tint)
		return
	shaking.erase(n)
	if ours:
		felled += 1
		Feats.felled(felled)
	place(w, Transform3D(Basis().scaled(Vector3.ONE * 0.0001), w.t.origin - Vector3.UP * 50))
	for c: CollisionShape3D in w.shapes:
		c.queue_free()
	var f := Fall.new()
	f.who = w
	f.dir = w.push
	f.parts = looks(w.id)
	f.tall = q.tall * w.s * (1.3 if w.id == "cacto" else 1.0)
	f.rad = q.rad * w.s
	f.leaf = tint
	f.kind = "cogumelo" if w.id == "tree_d" else "madeira"
	add_child(f)
	if not q.gap > 8 and w.id not in ["cacto", "tree_h", "tree_m", "tree_i"]:
		# Sobra o toco.
		var m := Lib.piece(self, "world/toco", "m", bark)
		m.position = w.t.origin
		m.rotation.y = randf() * TAU
		m.scale = Vector3.ONE * w.s * 0.62


const BURNT := ["tree_p", "tree_q", "tree_r"]
const WIND := Vector3(3.4, 0.7, 1.6)


func soot(p: Vector3, r: float, n: int) -> void:
	## Po preto de madeira queimada: sai do ponto e o vento leva ate sumir.
	for i in int(ceil(n * Cfg.much([0.4, 0.6, 0.9, 1.0]))):
		var o := p + Vector3(randf_range(-r, r), randf_range(-r, r), randf_range(-r, r)) * 0.8
		Vfx.puff(o, Vfx.around(Vector3.UP, 1.6) * 1.2 + WIND * randf_range(0.5, 1.5), 0.06, randf_range(0.3, 0.9) * (0.7 + r * 0.5), randf_range(1.3, 2.6), Color(0.035, 0.03, 0.035, 0.75), false, 0.15, 0.5)


func tumble() -> void:
	## Mato rolante solto no deserto, sempre a favor do vento.
	if "rolante" not in biome.cover or rare:
		return
	for i in 16:
		var r := Rolante.new()
		var a := rng.randf() * TAU
		r.position = on(cos(a) * sqrt(rng.randf()) * PLAY, sin(a) * sqrt(rng.randf()) * PLAY) + Vector3.UP
		r.k = rng.randf_range(1.3, 2.3)
		add_child(r)


func tone(id: String) -> Color:
	if id == "tree_d":
		return Color(0.95, 0.5, 0.68)
	if id == "cacto":
		return Color(0.42, 0.6, 0.35)
	if id == "tree_h":
		return Color(0.7, 0.88, 1.0)
	if id in biome.get("copa", {}):
		return (biome.copa[id][0] as Color).lerp(biome.copa[id][1], randf())
	if id in CROWN:
		return (CROWN[id][0] as Color).lerp(CROWN[id][1], randf())
	return (biome.air[0] as Color).lerp(biome.air[1], randf()) if "air" in biome else Color(0.6, 0.5, 0.3)


var stony: ShaderMaterial


func alpine(m: ShaderMaterial) -> void:
	## Rocha fraturada, na cor de cada planeta: [o que cresce ou junta nas saliencias, quanto, camadas deitadas].
	var q: Array = {"Mata do Sussurro": [Color(0.17, 0.27, 0.10), -0.02, 0.1], "Ermo Branco": [biome.grass_a, 0.02, 0.0], "Mar de Areia": [Color(0.74, 0.55, 0.34), -0.10, 0.6], "Planalto Rubro": [Color(0.34, 0.07, 0.07), -0.14, 0.55], "Mar das Mil Ilhas": [Color(0.27, 0.36, 0.16), -0.05, 0.15], "Deserto de Sangue": [Color(0.30, 0.10, 0.10), -0.08, 0.35], "Terra": [Color(0.20, 0.15, 0.12), -0.10, 0.4]}.get(biome.name, [biome.grass_a, 0.0, 0.0])
	m.set_shader_parameter("alp", 1.0)
	m.set_shader_parameter("crack_", load("res://assets/world/rocha19.png"))
	m.set_shader_parameter("ledge_c", q[0])
	m.set_shader_parameter("hold", q[1])
	m.set_shader_parameter("strata", q[2])
	m.set_shader_parameter("rock_a", (biome.rock_a as Color).darkened(0.08 if biome.soil == "sangue" else 0.32))
	m.set_shader_parameter("rock_b", (biome.rock_b as Color).lightened(0.16 if biome.soil == "sangue" else 0.06))


func stone_mat() -> ShaderMaterial:
	if not stony:
		stony = ShaderMaterial.new()
		stony.shader = load("res://shaders/ground.gdshader")
		for k in ["grass_a", "grass_b", "dirt", "rock_a", "rock_b"]:
			stony.set_shader_parameter(k, biome[k])
		stony.set_shader_parameter("tex", load("res://assets/world/ground.png"))
		stony.set_shader_parameter("blot", load("res://assets/world/noise.png"))
		alpine(stony)
	return stony


var boulders: Array[Dictionary] = []


func shatter(p: Vector3, r: float) -> int:
	## Chefe pesado estilhaca as pedras que encosta. As que tem gente deitada ficam.
	var n := 0
	for w in boulders:
		if w.gone or absf(w.at.x - p.x) > r + 9 or absf(w.at.z - p.z) > r + 9:
			continue
		if Vector2(w.at.x - p.x, w.at.z - p.z).length() > r + w.r * 0.8 or bodies.any(func(b): return b.distance_to(w.at) < w.r + 1.5):
			continue
		w.gone = true
		n += 1
		place(w, Transform3D(Basis().scaled(Vector3.ONE * 0.0001), w.at - Vector3.UP * 50))
		w.shape.queue_free()
		if w.r > 0.9 and n < 6:
			Vfx.burst("pedra", w.at + Vector3.UP * w.r * 0.5, clampf(w.r, 1, 5), 16, 7)
			Sfx.at("crack", w.at, 2, randf_range(0.6, 0.85))
	return n


func rocks() -> void:
	var d := Lib.parts("world/rocks").duplicate()
	var fresh := Lib.parts("world/rochas9").duplicate()
	fresh.merge(Lib.parts("world/crags19"))
	d.merge(fresh)
	var mat := stone_mat()
	var lists := {}
	var who := {}
	for i in 4000:
		if lists.values().reduce(func(q, l): return q + l.size(), 0) > 760:
			break
		var big := i < 420
		var id: String = "cliff0" if big else "r%d" % (rng.randi() % 4)
		if big:
			id = (["cliff0", "cliff1", "spire"] + fresh.keys())[i % (3 + fresh.size())]
		var a := rng.randf() * TAU
		var r := sqrt(rng.randf_range(0.012, 1.0)) * (PLAY + 6)
		var x := cos(a) * r
		var z := sin(a) * r
		var s := (rng.randf_range(0.55, 1.35) if id not in fresh else rng.randf_range(0.32, 0.85) if id.begins_with("crag") else rng.randf_range(0.6, 1.9)) if big else rng.randf_range(0.5, 2.6)
		var box := (d[id] as Mesh).get_aabb().size * s
		var wide := maxf(box.x, box.z) * 0.5
		if not open_at(x, z, wide + (6.0 if big else 2.4)):
			continue
		claim(x, z, wide)
		var b := Basis.from_euler(Vector3(rng.randf_range(-0.2, 0.2), rng.randf() * TAU, rng.randf_range(-0.2, 0.2))).scaled(Vector3.ONE * s)
		var t := Transform3D(b, on(x, z) + Vector3.UP * ((1.2 if id not in fresh else -0.3) if big else 0.15) * s)
		if id not in lists:
			lists[id] = []
			who[id] = []
		lists[id].append(t)
		who[id].append(boulders.size())
		boulders.append({mm = [], at = t.origin, r = wide, gone = false, shape = null})
		if id in fresh:
			# Formas com vaos: colisao pela propria pedra.
			var sh := (d[id] as Mesh).create_trimesh_shape()
			var f := sh.get_faces()
			for v in f.size():
				f[v] = b * f[v]
			sh.set_faces(f)
			boulders[-1].shape = block(sh, Transform3D(Basis(), t.origin), "pedra")
			continue
		var pts := PackedVector3Array()
		for v: Vector3 in (d[id] as Mesh).surface_get_arrays(0)[Mesh.ARRAY_VERTEX]:
			pts.append(b * v)
		var cs := ConvexPolygonShape3D.new()
		cs.points = pts
		boulders[-1].shape = block(cs, Transform3D(Basis(), t.origin), "pedra")
	for id in lists:
		scatter(d[id], mat, lists[id], 300, true, who[id], 0.0, true)
	for i in 20:
		var p := spot(9, 0.93)
		if p == Vector3.INF:
			continue
		var n := Lib.piece(self, "world/arch", "arch", mat)
		n.position = p - Vector3.UP * 0.8
		n.rotation.y = rng.randf() * TAU
		n.scale = Vector3.ONE * rng.randf_range(0.8, 1.3)
		n.create_trimesh_collision()
		n.get_child(0).set_meta("mat", "pedra")
		claim(p.x, p.z, 7.8)
	# Costelas de pedra: restos de outros templos.
	for i in 60 if biome.name != "Deserto de Sangue" else 24:
		var p := spot(4, 0.9)
		if p == Vector3.INF:
			continue
		var n := Costela.new()
		n.position = p - Vector3.UP * rng.randf_range(1, 3) * 0.3
		n.rotation = Vector3(rng.randf_range(-0.3, 0.3), rng.randf() * TAU, rng.randf_range(-0.4, 0.4)) * Vector3(0.6, 1, 0.6)
		var s := rng.randf_range(0.5, 0.95)
		n.body_ = Lib.crafted(n, "world/obras", "costela", 0.25, 0.8, 2.4, 0.5)
		n.body_.scale = Vector3.ONE * s
		n.body_.visibility_range_end = 420
		# Cinco cascos convexos seguem a curva.
		for g in 5:
			var cs := CollisionShape3D.new()
			cs.shape = sized(rib_hull(g), Vector3.ONE * s)
			n.add_child(cs)
		n.k = bones.size()
		bones.append(n)
		add_child(n)
		claim(p.x, p.z, 3)


# ------------------------------------------------------------ construcoes gigantes
## Cada bioma tem os seus; nenhum aparece em dois lugares.
var bones: Array[Costela] = []


const TITANS := {
	"Mata do Sussurro": ["arcoes", "acorrentado", "aneis", "anfiteatro", "toco_mae"],
	"Ermo Branco": ["elmo", "rei", "fortaleza", "espada", "ossada"],
	"Mar de Areia": ["olho", "relogio", "rosto", "piramide", "fetal", "mao_rachada"],
	"Planalto Rubro": ["dragoneira", "orgao", "portal", "aqueduto", "forja"],
	"Mar das Mil Ilhas": ["raizes", "tridente", "ancora", "agulhas", "mao_vila"],
	"Deserto de Sangue": ["zigurate", "torreira", "ponte_rubra", "lascas", "redoma"],
	"Terra": ["eiffel", "liberdade", "quarteirao", "cristo", "viaduto", "torre_relogio", "tombado"],
	"Reino do Juramento": [],
}
const FARS := ["mata", "ermo", "areia", "planalto", "ilhas", "sangue", "terra", "ermo"]
const GROW := {toco_mae = 1.8, ossada = 2.0, espada = 2.0, rosto = 2.0, piramide = 1.6, portal = 2.0, aqueduto = 1.8, ancora = 2.0, elmo = 1.15, forja = 1.1, tridente = 1.1, redoma = 1.15, olho = 1.0, zigurate = 1.05}


func ruin() -> ShaderMaterial:
	var mat := ShaderMaterial.new()
	mat.shader = load("res://shaders/ruina.gdshader")
	mat.set_shader_parameter("tex", load("res://assets/world/ground.png"))
	mat.set_shader_parameter("blot", load("res://assets/world/noise.png"))
	mat.set_shader_parameter("det_b", load("res://assets/world/detalhe_b.png"))
	mat.set_shader_parameter("fine_", load("res://assets/world/detalhe.png"))
	mat.set_shader_parameter("moss", (biome.grass_a as Color).lerp(biome.grass_b, 0.5) if biome.soil != "neve" else Color(0.93, 0.96, 1.0))
	mat.set_shader_parameter("moss_k", {neve = 0.95, areia = 0.45, sangue = 0.4}.get(biome.soil, {"Planalto Rubro": 0.34, "Reino do Juramento": 0.42}.get(biome.name, 0.8)))
	# Cor, normal e altura: so concreto, tijolo e lataria da Terra. Pedra fica com a cara de sempre.
	if biome.name != "Terra":
		return mat
	mat.set_shader_parameter("velho", 1.0)
	var skin := {pele = "concreto", tij = "tijolo", lata = "lataria"}
	for k: String in skin:
		var f: String = skin[k]
		mat.set_shader_parameter(k + "_c", load("res://assets/world/%s_cor.png" % f))
		mat.set_shader_parameter(k + "_r", load("res://assets/world/%s_relevo.png" % f))
	mat.set_shader_parameter("pele_m", 4.0)
	mat.set_shader_parameter("tij_m", 2.4)
	return mat


func hewn(glow := 2.0) -> ShaderMaterial:
	## Pedra talhada das pecas menores: sem fiada de tijolo, com limo leve.
	if hewn_ == null:
		hewn_ = ruin()
		hewn_.set_shader_parameter("plain", 1.0)
		hewn_.set_shader_parameter("seam_k", 0.0)
		hewn_.set_shader_parameter("wide", 0.7)
		hewn_.set_shader_parameter("moss_k", 0.35)
		hewn_.set_shader_parameter("lamp", glow)
	return hewn_


var hewn_: ShaderMaterial


func tufts(f: PackedVector3Array, t: Transform3D, n: int) -> void:
	## Tufos de capim, trevo e samambaia saindo das juntas da pedra.
	var by := {grass = [], trevo = [], fern = []}
	var tries := 0
	var got := 0
	var sum := PackedFloat32Array()
	var all := 0.0
	for i in range(0, f.size(), 3):
		all += (f[i + 1] - f[i]).cross(f[i + 2] - f[i]).length()
		sum.append(all)
	while got < n and tries < n * 6:
		tries += 1
		var i := sum.bsearch(rng.randf() * all) * 3
		if i >= f.size():
			continue
		var u := rng.randf()
		var v := rng.randf() * (1 - u)
		var a := t * f[i]
		var b := t * f[i + 1]
		var c := t * f[i + 2]
		var nn := (c - a).cross(b - a).normalized()
		var p := a + (b - a) * u + (c - a) * v
		if nn.y < -0.05 or p.y < h(p.x, p.z) - 0.1 or p.y - h(p.x, p.z) > 42:
			continue
		var wall := nn.y < 0.7
		if wall:
			p.y = roundf(p.y / 0.62) * 0.62
		elif rng.randf() < 0.45:
			continue
		var id: String = ["grass", "grass", "grass", "trevo", "fern"][rng.randi() % 5]
		var y := (nn * 0.7 + Vector3.UP).normalized() if wall else nn
		var x := y.cross(Vector3.FORWARD.rotated(Vector3.UP, rng.randf() * TAU)).normalized()
		var s := rng.randf_range(0.45, 1.0) * (0.55 if id == "fern" else 1.0)
		by[id].append(Transform3D(Basis(x, y, x.cross(y)).scaled(Vector3.ONE * s), p - nn * 0.04))
		got += 1
	for id: String in by:
		scatter(Lib.parts("world/" + id)["m"], verdure(id, dusted()), by[id], 75, false)


func titans() -> void:
	## Monumentos do tamanho de predios no caminho e silhuetas ainda maiores no horizonte.
	var ids: Array = TITANS[biome.name]
	var d := Lib.parts("world/titas").duplicate()
	d.merge(Lib.parts("world/maos"))
	d.merge(Lib.parts("world/terra"))
	var mat := ruin()
	mat.set_shader_parameter("sea_y", flood)
	for id: String in ids:
		if Titas.tem(id):
			d.merge(Lib.parts(Titas.arquivo(id)), true)
	for i in marks.size():
		var q := marks[i]
		var id: String = titan[i][0]
		var s: float = titan[i][1]
		var b := Basis(Vector3.UP, titan[i][2])
		var own := mat
		var old: float = {arcoes = 0.0, toco_mae = 0.0}.get(id, 1.0) * {"Mata do Sussurro": 1.0, "Mar das Mil Ilhas": 0.7}.get(biome.name, 0.0)
		if id in ["raizes", "tridente", "ancora", "agulhas"]:
			old = 0.0
		if old > 0:
			own = mat.duplicate()
			own.set_shader_parameter("joint_k", old)
			own.set_shader_parameter("seam_k", 0.4)
		if id == "arcoes":
			# Mesmo chao do planeta: grama no plano, rocha clara na parede.
			own = stone_mat().duplicate()
			own.set_shader_parameter("rock_a", Color(0.40, 0.38, 0.36))
			own.set_shader_parameter("rock_b", Color(0.72, 0.67, 0.58))
		var m := Lib.piece(self, Titas.arquivo(id) if Titas.tem(id) else "world/terra" if biome.name == "Terra" else "world/titas" if not id.begins_with("mao_") else "world/maos", id, own)
		m.transform = Transform3D(b.scaled(Vector3.ONE * s), Vector3(q.x, h(q.x, q.y) if id == "fetal" else q.w, q.y))
		m.set_meta("tita", id)
		m.add_to_group("gigante")
		m.lod_bias = 4.0   # de longe a simplificacao comia elos de corrente e grades
		Titas.vivo(m, id, self)
		tucked(id, m.transform)
		var f := (d[id + "_c"] as Mesh).get_faces()
		if biome.name == "Terra":
			f.append_array(Ruinas.roofs((d[id] as Mesh).get_faces(), 2.2 / s, 0.12 / (s * s)))
		for v in f.size():
			f[v] = b * (f[v] * s)
		var cs := ConcavePolygonShape3D.new()
		cs.backface_collision = true
		cs.set_faces(f)
		solid_seen.append([f, Transform3D(Basis(), m.position)])
		block(cs, Transform3D(Basis(), m.position), "pedra")
		if id != "arcoes" and (biome.soil == "terra" and biome.lake == "agua" or old > 0):
			tufts((d[id] as Mesh).get_faces(), m.transform, 1300 if old >= 1 else 700)
		# Reserva so onde a pedra toca o chao, para dar para andar por baixo.
		for o: Array in foot_[id]:
			var c := b * Vector3(o[0], 0, o[1]) * s
			claim(q.x + c.x, q.y + c.z, 2.2 * s)


static var rooms := {}


func tucked(id: String, t: Transform3D) -> void:
	## Construcao com lugar coberto por dentro guarda um bau la.
	if rooms.is_empty():
		rooms = JSON.parse_string(FileAccess.get_file_as_string("res://assets/world/dentro.json"))
	if id not in rooms:
		return
	var q: Array = rooms[id]
	if Titas.dentro(id):
		q = Titas.dentro(id)
	var p := t * Vector3(q[0], q[1], q[2])
	var v := t.basis * Vector3(cos(q[3]), 0, sin(q[3]))
	stash.append({p = p, door = p + v * 4.0, id = id})


func skyline() -> void:
	## O que se ve fora do mapa: silhuetas proprias do bioma, rochas e arvores esparsas.
	var tag: String = FARS[BIOMES.find(biome)]
	var mat := ruin()
	mat.set_shader_parameter("sea_y", flood)
	mat.set_shader_parameter("wide", 5.0)
	if not rare:
		for i in 5:
			var a := i * TAU / 5 + rng.randf_range(-0.35, 0.35)
			var r := rng.randf_range(820, 1380)
			if biome.name == "Mata do Sussurro":
				r = rng.randf_range(1640, 1780)   # a trilha dos colossos fica livre
			elif biome.name == "Mar de Areia":
				r = rng.randf_range(1250, 1600)
			var s := rng.randf_range(1.7, 2.6) * r / 1000.0
			var m := Lib.piece(self, "world/horizonte" if tag != "terra" else "world/horizonte_terra", "hz_%s%d" % [tag, i], mat)
			m.transform = Transform3D(Basis(Vector3.UP, rng.randf() * TAU).scaled(Vector3.ONE * s), Vector3(cos(a) * r, 0, sin(a) * r))
			m.position.y = maxf(h(m.position.x, m.position.z), flood) - 5 * s
			m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var groups := {}
	var d := Lib.parts("world/rocks")
	var e := Lib.parts("world/rochas9").duplicate()
	e.merge(Lib.parts("world/crags19"))
	var ids := ["cliff0", "cliff1", "spire"] + e.keys()
	for i in 0 if rare else (150 if wall else 230):
		var r := rng.randf_range(PLAY + 40, 1030 if wall else 1000) if i < 150 else rng.randf_range(900, 1600)
		var a := rng.randf() * TAU
		var x := cos(a) * r
		var z := sin(a) * r
		var id: String = ids[rng.randi() % ids.size()]
		var mesh: Mesh = d[id] if id in d else e[id]
		var s := rng.randf_range(0.8, 2.4) * (1 + maxf(r - 700, 0) / 260) * (0.6 if id.begins_with("crag") else 1.0)
		if not open_at(x, z, 5 * s) or flood > -INF and rng.randf() < 0.6:
			continue
		var b := Basis.from_euler(Vector3(rng.randf_range(-0.12, 0.12), rng.randf() * TAU, rng.randf_range(-0.12, 0.12))).scaled(Vector3.ONE * s)
		var t := Transform3D(b, on(x, z) + Vector3.UP * (-0.4 if id in e else 1.0) * s)
		claim(x, z, 4 * s)
		if id not in groups:
			groups[id] = [mesh, []]
		groups[id][1].append(t)
		if r < 900:
			var sh := mesh.create_trimesh_shape()
			var f := sh.get_faces()
			for v in f.size():
				f[v] = b * f[v]
			sh.set_faces(f)
			block(sh, Transform3D(Basis(), t.origin), "pedra")
	for id in groups:
		wide(groups[id][0], stone_mat(), groups[id][1])
	if biome.trees and not rare:
		var ts := {}
		var few: int = {"Mar de Areia": 90, "Mar das Mil Ilhas": 60, "Ermo Branco": 420}.get(biome.name, 620)
		for i in few:
			var r := rng.randf_range(PLAY + 90, 1040 if wall else 1150)
			var a := rng.randf() * TAU
			var id: String = biome.trees[rng.randi() % biome.trees.size()]
			var x := cos(a) * r
			var z := sin(a) * r
			if id == "cacto" or level(on(x, z)) > -INF or up(x, z).y < 0.8 or not open_at(x, z, 3):
				continue
			var q: Dictionary = TREE.get(id, TREE.padrao)
			if q.gap > 20 and rng.randf() < 0.7:
				continue
			if id not in ts:
				ts[id] = []
			ts[id].append(Transform3D(Basis(Vector3.UP, rng.randf() * TAU).scaled(Vector3.ONE * rng.randf_range(q.lo, q.hi) * 1.15), on(x, z) - Vector3.UP * 0.4))
		for id: String in ts:
			for q in looks(id, "_f" if "wood_f" in Lib.parts("world/" + id) else ""):
				wide(q[0], q[1], ts[id])


func wide(mesh: Mesh, mat: Material, list: Array) -> void:
	## Muitas copias de uma vez, vistas de longe: um grupo por quadrante.
	for k in 8:
		var l := list.filter(func(t: Transform3D) -> bool: return int(fposmod(atan2(t.origin.z, t.origin.x), TAU) / TAU * 7.999) == k)
		if l.is_empty():
			continue
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.mesh = mesh
		mm.instance_count = l.size()
		for i in l.size():
			mm.set_instance_transform(i, l[i])
		var n := MultiMeshInstance3D.new()
		n.multimesh = mm
		n.material_override = mat
		n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(n)

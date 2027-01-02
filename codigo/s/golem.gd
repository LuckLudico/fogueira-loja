class_name Golem
extends Hero
## Corpo do Rex: anda como gorila, com quatro apoios calculados a cada quadro.

signal stepped(i: int, p: Vector3)   # 0 e 1 maos, 2 e 3 pes

const NAMES := ["root", "hips", "spine", "chest", "head", "uarm.L", "farm.L", "hand.L", "fing.L", "uarm.R", "farm.R", "hand.R", "fing.R", "thigh.L", "shin.L", "foot.L", "thigh.R", "shin.R", "foot.R"]
# Canais de uma pose.
const BEND := 48.0         # quanto o pulso dobra, em graus
enum {HIP, TOR, SPN, HED, HL, HR, EL, ER, FL, FR, GL, GR, FIST, COUNT}
const KEY := {hip = HIP, tor = TOR, spn = SPN, hed = HED, hl = HL, hr = HR, el = EL, er = ER, fl = FL, fr = FR, gl = GL, gr = GR, fist = FIST}
const REST := {hip = Vector3(0, 0.88, -0.25), tor = Vector3(30, 0, 0), spn = Vector3(22, 0, 0), hed = Vector3(-40, 0, 0), hl = Vector3(0.84, 0.5, 0.5), hr = Vector3(-0.84, 0.5, 0.5), el = Vector3.ZERO, er = Vector3.ZERO, fl = Vector3(0.44, 0.26, -0.22), fr = Vector3(-0.44, 0.26, -0.22), gl = Vector3(0, 14, 0), gr = Vector3(0, -14, 0), fist = Vector3(18, 18, 0)}
const STAND := {hip = Vector3(0, 1.06, -0.12), tor = Vector3(14, 0, 0), spn = Vector3(14, 0, 0), hed = Vector3(-20, 0, 0), hl = Vector3(0.8, 1.2, 0.72), hr = Vector3(-0.8, 1.2, 0.72), el = Vector3(-55, 0, 0), er = Vector3(-55, 0, 0), fl = Vector3(0.46, 0.26, 0.1), fr = Vector3(-0.46, 0.26, -0.3), gl = Vector3(0, 10, 0), gr = Vector3(0, -25, 0), fist = Vector3(50, 50, 0)}
const HOOK := [
	[0.1, {hip = Vector3(-0.05, 1.0, -0.2), tor = Vector3(16, -28, 0), spn = Vector3(10, -30, 0), hed = Vector3(-15, 35, 0), hr = Vector3(-1.2, 1.4, -0.4), er = Vector3(-55, 0, 0), hl = Vector3(0.6, 1.3, 0.8)}],
	[0.18, {hip = Vector3(0.05, 1.02, 0.1), tor = Vector3(18, 26, 0), spn = Vector3(12, 34, 0), hed = Vector3(-18, -35, 0), hr = Vector3(-0.2, 1.4, 1.5), er = Vector3(-90, -25, 0), hl = Vector3(1.0, 1.0, 0.1)}],
	[0.27, {hip = Vector3(0.05, 1.0, 0.1), tor = Vector3(20, 36, 0), spn = Vector3(14, 40, 0), hed = Vector3(-18, -45, 0), hr = Vector3(0.45, 1.25, 1.25), er = Vector3(-85, 35, 0), hl = Vector3(1.0, 1.0, 0.0)}],
	[0.46, {}]]
const UPPER := [
	[0.13, {hip = Vector3(0, 0.84, -0.15), tor = Vector3(34, -26, 0), spn = Vector3(22, -22, 0), hed = Vector3(-40, 25, 0), hr = Vector3(-0.85, 0.65, -0.1), er = Vector3(-20, 0, 0)}],
	[0.22, {hip = Vector3(0, 1.14, 0.1), tor = Vector3(0, 24, 0), spn = Vector3(-6, 26, 0), hed = Vector3(-10, -25, 0), hr = Vector3(-0.2, 1.95, 1.35), er = Vector3(-125, 0, 0), hl = Vector3(1.0, 0.95, 0.0)}],
	[0.34, {hip = Vector3(0, 1.17, 0.1), tor = Vector3(-8, 30, 0), spn = Vector3(-12, 28, 0), hed = Vector3(0, -25, 0), hr = Vector3(-0.1, 2.6, 0.75), er = Vector3(-165, 0, 0), hl = Vector3(1.0, 0.95, -0.1)}],
	[0.58, {}]]
const SMASH := [
	[0.24, {hip = Vector3(0, 1.17, -0.05), tor = Vector3(-10, 0, 0), spn = Vector3(-20, 0, 0), hed = Vector3(5, 0, 0), hl = Vector3(0.36, 2.85, -0.1), hr = Vector3(-0.36, 2.85, -0.1), el = Vector3(-190, 0, 0), er = Vector3(-190, 0, 0)}],
	[0.36, {hip = Vector3(0, 0.8, 0.0), tor = Vector3(42, 0, 0), spn = Vector3(38, 0, 0), hed = Vector3(-45, 0, 0), hl = Vector3(0.34, 0.6, 1.25), hr = Vector3(-0.34, 0.6, 1.25), el = Vector3(-30, 0, 0), er = Vector3(-30, 0, 0)}],
	[0.56, {hip = Vector3(0, 0.76, 0.0), tor = Vector3(44, 0, 0), spn = Vector3(40, 0, 0), hed = Vector3(-50, 0, 0), hl = Vector3(0.36, 0.56, 1.22), hr = Vector3(-0.36, 0.56, 1.22), el = Vector3(-28, 0, 0), er = Vector3(-28, 0, 0)}],
	[0.86, {}]]
# Tapa Estelar: arma o braco aberto atras e varre a frente de fora a fora.
const SLAP := [
	[0.20, {hip = Vector3(-0.06, 0.98, -0.2), tor = Vector3(14, -44, 0), spn = Vector3(6, -40, 0), hed = Vector3(-15, 55, 0), hr = Vector3(-1.5, 1.75, -0.45), er = Vector3(-70, 0, -40), hl = Vector3(0.7, 1.25, 0.85), fist = Vector3(50, -14, 0)}],
	[0.31, {hip = Vector3(0.06, 0.96, 0.12), tor = Vector3(22, 30, 0), spn = Vector3(14, 34, 0), hed = Vector3(-20, -38, 0), hr = Vector3(-0.15, 1.35, 1.6), er = Vector3(-90, -10, -70), hl = Vector3(1.05, 1.0, -0.1), fist = Vector3(50, -14, 0)}],
	[0.42, {hip = Vector3(0.08, 0.96, 0.12), tor = Vector3(22, 52, 0), spn = Vector3(14, 50, 0), hed = Vector3(-18, -62, 0), hr = Vector3(0.85, 1.2, 1.0), er = Vector3(-85, 50, -50), hl = Vector3(1.05, 1.0, -0.2), fist = Vector3(50, -14, 0)}],
	[0.60, {}]]
const POSES := {
	rise = {hip = Vector3(0, 1.1, 0), tor = Vector3(26, 0, 0), spn = Vector3(4, 0, 0), hed = Vector3(-25, 0, 0), hl = Vector3(1.15, 1.05, -0.5), hr = Vector3(-1.15, 1.05, -0.5), el = Vector3(35, 0, 0), er = Vector3(35, 0, 0), fl = Vector3(0.36, 0.32, -0.6), fr = Vector3(-0.36, 0.22, -0.75), gl = Vector3(45, 8, 0), gr = Vector3(50, -8, 0)},
	fall = {hip = Vector3(0, 1.1, 0), tor = Vector3(20, 0, 0), spn = Vector3(8, 0, 0), hed = Vector3(-10, 0, 0), hl = Vector3(1.45, 1.75, 0.35), hr = Vector3(-1.45, 1.75, 0.35), el = Vector3(-40, 0, 50), er = Vector3(-40, 0, -50), fl = Vector3(0.44, 0.45, 0.2), fr = Vector3(-0.44, 0.4, -0.1), gl = Vector3(5, 12, 0), gr = Vector3(15, -12, 0)},
	slam = {hip = Vector3(0, 1.15, 0), tor = Vector3(-2, 0, 0), spn = Vector3(-16, 0, 0), hed = Vector3(18, 0, 0), hl = Vector3(0.5, 2.8, 0.0), hr = Vector3(-0.5, 2.8, 0.0), el = Vector3(-185, 0, 0), er = Vector3(-185, 0, 0), fl = Vector3(0.46, 0.62, 0.3), fr = Vector3(-0.46, 0.6, 0.15), gl = Vector3(10, 12, 0), gr = Vector3(15, -12, 0), fist = Vector3(55, 55, 0)},
	load = {hip = Vector3(0, 0.66, -0.42), tor = Vector3(46, 0, 0), spn = Vector3(24, 0, 0), hed = Vector3(-55, 0, 0), hl = Vector3(0.8, 0.5, 0.45), hr = Vector3(-0.8, 0.5, 0.45), fl = Vector3(0.52, 0.26, -0.3), fr = Vector3(-0.52, 0.26, -0.3), gl = Vector3(0, 25, 0), gr = Vector3(0, -25, 0), fist = Vector3(45, 45, 0)},
	land = {hip = Vector3(0, 0.62, -0.1), tor = Vector3(44, 0, 0), spn = Vector3(34, 0, 0), hed = Vector3(-50, 0, 0), hl = Vector3(0.62, 0.52, 0.95), hr = Vector3(-0.62, 0.52, 0.95), el = Vector3(-20, 0, 0), er = Vector3(-20, 0, 0), fl = Vector3(0.55, 0.26, 0.0), fr = Vector3(-0.55, 0.26, -0.15), gl = Vector3(0, 25, 0), gr = Vector3(0, -25, 0), fist = Vector3(55, 55, 0)},
	curl = {hip = Vector3(0, 0.58, -0.12), tor = Vector3(34, 0, 0), spn = Vector3(46, 0, 0), hed = Vector3(28, 0, 0), hl = Vector3(0.3, 0.72, 0.62), hr = Vector3(-0.3, 0.72, 0.62), el = Vector3(-35, -25, 0), er = Vector3(-35, 25, 0), fl = Vector3(0.48, 0.26, -0.02), fr = Vector3(-0.48, 0.26, -0.02), gl = Vector3(0, 20, 0), gr = Vector3(0, -20, 0), fist = Vector3(60, 60, 0)},
	open = {hip = Vector3(0, 1.17, 0), tor = Vector3(-14, 0, 0), spn = Vector3(-24, 0, 0), hed = Vector3(-25, 0, 0), hl = Vector3(1.55, 2.1, -0.05), hr = Vector3(-1.55, 2.1, -0.05), el = Vector3(-30, 0, 115), er = Vector3(-30, 0, -115), fl = Vector3(0.52, 0.26, 0.02), fr = Vector3(-0.52, 0.26, -0.1), gl = Vector3(0, 25, 0), gr = Vector3(0, -25, 0), fist = Vector3(-10, -10, 0)},
	ram = {hip = Vector3(0, 0.92, 0.0), tor = Vector3(44, 26, 0), spn = Vector3(16, 26, 0), hed = Vector3(-35, -40, 0), hr = Vector3(-0.25, 1.05, 1.0), er = Vector3(-50, 40, 0), hl = Vector3(1.05, 0.9, -0.5), el = Vector3(30, 0, 0), fist = Vector3(55, 55, 0)},
	knee = {hip = Vector3(0, 0.62, -0.1), tor = Vector3(12, 0, 6), spn = Vector3(30, 0, 6), hed = Vector3(35, 0, 0), hl = Vector3(1.0, 0.75, 0.15), hr = Vector3(-0.95, 0.72, 0.2), fl = Vector3(0.46, 0.26, 0.2), fr = Vector3(-0.44, 0.2, -0.65), gl = Vector3(0, 10, 0), gr = Vector3(55, -8, 0), fist = Vector3(-5, -5, 0)},
	fallen = {hip = Vector3(0, 0.36, -0.45), tor = Vector3(80, 0, 4), spn = Vector3(6, 8, 0), hed = Vector3(-6, 25, 0), hl = Vector3(1.2, 0.24, 0.85), hr = Vector3(-1.05, 0.24, 0.35), el = Vector3(-85, 20, 0), er = Vector3(-80, -60, 0), fl = Vector3(0.42, 0.2, -1.25), fr = Vector3(-0.44, 0.2, -1.15), gl = Vector3(80, 15, 0), gr = Vector3(80, -15, 0), fist = Vector3(-15, -15, 0)}}

# Queda da estacao: mergulho de bracos para tras, giro encolhido, pes buscando o chao e a chegada de um punho so.
const DIVE := {
	solto = {hip = Vector3(0, 1.1, 0), tor = Vector3(6, 0, 0), spn = Vector3(-6, 0, 0), hed = Vector3(6, 0, 0), hl = Vector3(1.35, 1.75, 0.25), hr = Vector3(-1.35, 1.55, 0.35), el = Vector3(-40, 0, 50), er = Vector3(-40, 0, -50), fl = Vector3(0.42, 0.16, 0.18), fr = Vector3(-0.40, 0.30, -0.30), gl = Vector3(30, 0, 0), gr = Vector3(45, 0, 0), fist = Vector3(20, 20, 0)},
	mergulho = {hip = Vector3(0, 1.1, 0), tor = Vector3(-4, 0, 0), spn = Vector3(-16, 0, 0), hed = Vector3(-34, 0, 0), hl = Vector3(0.78, 0.72, -0.78), hr = Vector3(-0.78, 0.72, -0.78), el = Vector3(38, 0, 12), er = Vector3(38, 0, -12), fl = Vector3(0.20, 0.10, -0.28), fr = Vector3(-0.20, 0.14, -0.34), gl = Vector3(68, 0, 0), gr = Vector3(68, 0, 0), fist = Vector3(70, 70, 0)},
	giro = {hip = Vector3(0, 1.0, 0), tor = Vector3(38, 0, 0), spn = Vector3(44, 0, 0), hed = Vector3(24, 0, 0), hl = Vector3(0.46, 0.95, 0.66), hr = Vector3(-0.46, 0.95, 0.66), el = Vector3(-40, -25, 0), er = Vector3(-40, 25, 0), fl = Vector3(0.34, 0.66, 0.34), fr = Vector3(-0.34, 0.66, 0.34), gl = Vector3(20, 0, 0), gr = Vector3(20, 0, 0), fist = Vector3(70, 70, 0)},
	freio = {hip = Vector3(0, 1.1, 0), tor = Vector3(-16, 0, 0), spn = Vector3(-20, 0, 0), hed = Vector3(-4, 0, 0), hl = Vector3(1.46, 2.02, 0.42), hr = Vector3(-1.46, 2.02, 0.42), el = Vector3(-24, 0, 44), er = Vector3(-24, 0, -44), fl = Vector3(0.46, 0.20, -0.42), fr = Vector3(-0.46, 0.34, -0.52), gl = Vector3(52, 0, 0), gr = Vector3(64, 0, 0), fist = Vector3(6, 6, 0)},
	varre = {hip = Vector3(0, 1.06, -0.05), tor = Vector3(24, 6, 0), spn = Vector3(24, 6, 0), hed = Vector3(4, -6, 0), hl = Vector3(1.24, 1.42, 0.66), hr = Vector3(-1.30, 1.66, 0.34), el = Vector3(-46, 0, 30), er = Vector3(-46, 0, -34), fl = Vector3(0.42, 0.74, 0.70), fr = Vector3(-0.42, 0.52, 0.56), gl = Vector3(-14, 0, 0), gr = Vector3(-4, 0, 0), fist = Vector3(34, 40, 0)},
	arma = {hip = Vector3(0, 1.12, 0), tor = Vector3(8, -24, 0), spn = Vector3(-10, -24, 0), hed = Vector3(28, 34, 0), hl = Vector3(1.02, 1.12, 0.98), hr = Vector3(-0.82, 2.92, -0.30), el = Vector3(-54, 0, 26), er = Vector3(-178, 0, 0), fl = Vector3(0.48, 0.56, 0.40), fr = Vector3(-0.40, 0.08, -0.30), gl = Vector3(6, 0, 0), gr = Vector3(38, 0, 0), fist = Vector3(16, 74, 0)},
	chegada = {hip = Vector3(0, 0.66, -0.16), tor = Vector3(44, 16, 0), spn = Vector3(30, 18, 0), hed = Vector3(-34, -22, 0), hl = Vector3(1.38, 1.45, -0.62), hr = Vector3(-0.34, 0.34, 0.86), el = Vector3(25, 0, 40), er = Vector3(-10, 0, 0), fl = Vector3(0.56, 0.26, 0.36), fr = Vector3(-0.50, 0.28, -0.66), gl = Vector3(0, 0, 0), gr = Vector3(30, 0, 0), fist = Vector3(66, 70, 0)},
}

# Gestos do Rex parado: [tempo, pose sobre a de descanso].
const IDLE := {
	toque = [[2.6, {hl = Vector3(0.28, 1.62, 1.42), el = Vector3(-88, 0, 0), hed = Vector3(-12, 0, 0), fist = Vector3(4, 40, 0)}], [4.4, {hl = Vector3(0.28, 1.62, 1.46), el = Vector3(-88, 0, 0), hed = Vector3(-8, 0, 0), fist = Vector3(4, 40, 0)}],
		[5.9, {hl = Vector3(0.42, 1.5, 1.08), el = Vector3(-80, 0, 0), hed = Vector3(4, 8, 0), fist = Vector3(62, 45, 0)}], [7.2, {hl = Vector3(0.42, 1.5, 1.06), el = Vector3(-80, 0, 0), hed = Vector3(2, 8, 0), fist = Vector3(64, 45, 0)}]],
	peito = [[0.45, {hip = Vector3(0, 1.08, -0.1), tor = Vector3(2, 0, 0), spn = Vector3(-4, 0, 0), hed = Vector3(-8, 0, 0), hl = Vector3(0.95, 1.5, 0.75), hr = Vector3(-0.95, 1.5, 0.75), el = Vector3(-60, 0, 20), er = Vector3(-60, 0, -20)}],
		[0.62, {hip = Vector3(0, 1.08, -0.1), tor = Vector3(2, 6, 0), spn = Vector3(-4, 8, 0), hed = Vector3(-8, -8, 0), hl = Vector3(0.95, 1.5, 0.75), hr = Vector3(-0.32, 1.55, 0.78), el = Vector3(-60, 0, 20), er = Vector3(-80, 40, 0)}],
		[0.92, {hip = Vector3(0, 1.08, -0.1), tor = Vector3(2, -6, 0), spn = Vector3(-4, -8, 0), hed = Vector3(-8, 8, 0), hl = Vector3(0.32, 1.55, 0.78), hr = Vector3(-0.95, 1.5, 0.75), el = Vector3(-80, -40, 0), er = Vector3(-60, 0, -20)}],
		[1.22, {hip = Vector3(0, 1.08, -0.1), tor = Vector3(2, 6, 0), spn = Vector3(-4, 8, 0), hed = Vector3(-8, -8, 0), hl = Vector3(0.95, 1.5, 0.75), hr = Vector3(-0.32, 1.55, 0.78), el = Vector3(-60, 0, 20), er = Vector3(-80, 40, 0)}],
		[1.52, {hip = Vector3(0, 1.08, -0.1), tor = Vector3(2, -6, 0), spn = Vector3(-4, -8, 0), hed = Vector3(-8, 8, 0), hl = Vector3(0.32, 1.55, 0.78), hr = Vector3(-0.95, 1.5, 0.75), el = Vector3(-80, -40, 0), er = Vector3(-60, 0, -20)}],
		[1.85, {hip = Vector3(0, 1.14, -0.05), tor = Vector3(-8, 0, 0), spn = Vector3(-16, 0, 0), hed = Vector3(-18, 0, 0), hl = Vector3(1.3, 1.25, 0.3), hr = Vector3(-1.3, 1.25, 0.3), el = Vector3(-40, 0, 40), er = Vector3(-40, 0, -40)}],
		[2.35, {hip = Vector3(0, 1.14, -0.05), tor = Vector3(-8, 0, 0), spn = Vector3(-14, 0, 0), hed = Vector3(-14, 0, 0), hl = Vector3(1.3, 1.2, 0.3), hr = Vector3(-1.3, 1.2, 0.3), el = Vector3(-40, 0, 40), er = Vector3(-40, 0, -40)}]],
	punhos = [[0.5, {hip = Vector3(0, 1.02, -0.15), hl = Vector3(0.75, 1.15, 1.0), hr = Vector3(-0.75, 1.15, 1.0), hed = Vector3(-14, 0, 0)}],
		[0.8, {hip = Vector3(0, 1.0, -0.12), hl = Vector3(0.24, 1.12, 1.05), hr = Vector3(-0.24, 1.12, 1.05), el = Vector3(-60, -40, 0), er = Vector3(-60, 40, 0), hed = Vector3(-8, 0, 0)}],
		[1.2, {hip = Vector3(0, 1.04, -0.15), hl = Vector3(0.9, 1.2, 0.95), hr = Vector3(-0.9, 1.2, 0.95), hed = Vector3(-14, 0, 0)}],
		[1.5, {hip = Vector3(0, 0.98, -0.1), hl = Vector3(0.23, 1.1, 1.05), hr = Vector3(-0.23, 1.1, 1.05), el = Vector3(-60, -40, 0), er = Vector3(-60, 40, 0), hed = Vector3(-6, 0, 0)}],
		[2.5, {hip = Vector3(0, 1.0, -0.12), hl = Vector3(0.24, 1.08, 1.03), hr = Vector3(-0.24, 1.08, 1.03), el = Vector3(-60, -40, 0), er = Vector3(-60, 40, 0), hed = Vector3(4, 0, 0)}]],
}

# Chamas presas ao corpo: osso, ponto (altura do modelo = 1), altura e largura.
const FLAMES := [["uarm.L", Vector3(0.25, 0.86, -0.03), 0.95, 1.0], ["uarm.R", Vector3(-0.25, 0.86, -0.03), 0.95, 1.0], ["chest", Vector3(0.09, 0.86, -0.1), 1.0, 1.1], ["chest", Vector3(-0.1, 0.86, -0.09), 0.9, 1.1], ["chest", Vector3(0, 0.74, -0.16), 0.8, 1.0], ["head", Vector3(-0.02, 0.97, -0.01), 0.75, 0.7], ["farm.L", Vector3(0.37, 0.56, -0.08), 0.6, 0.75], ["farm.R", Vector3(-0.37, 0.56, -0.08), 0.6, 0.75], ["hand.L", Vector3(0.37, 0.33, 0.03), 0.5, 0.8], ["hand.R", Vector3(-0.37, 0.33, 0.03), 0.5, 0.8], ["hips", Vector3(0.08, 0.5, -0.12), 0.55, 0.8], ["hips", Vector3(-0.08, 0.5, -0.12), 0.55, 0.8], ["shin.L", Vector3(0.15, 0.27, -0.05), 0.45, 0.7], ["shin.R", Vector3(-0.15, 0.27, -0.05), 0.45, 0.7]]

const TALL := 2.7
## Luz de cada cor de chama: laranja, azul, verde e branca.
const LUZ := [Color(1, 0.5, 0.16), Color(0.2, 0.5, 1.0), Color(0.3, 1.0, 0.35), Color(0.85, 0.92, 1.0), Color(0.45, 0.16, 0.75)]
const LINKS := 8
const GAP := 0.112
## Algemas no espaco do corpo em repouso: centro e eixo seguem o antebraco, um palmo acima da junta da mao.
const CUFF := Vector3(0.978, 1.165, -0.050)
const CUFF_UP := Vector3(-0.165, 0.953, -0.246)
const LUG := Vector3(0.338, -0.076, 0.0)

var J: Array[Vector3] = []            # articulacoes no repouso
var G: Array[Transform3D] = []        # ossos neste quadro, no espaco do corpo
var tongues: Array[Lingua] = []
var lamp := OmniLight3D.new()
var iron := MultiMeshInstance3D.new()
var cuffs: Array[MeshInstance3D] = []
var gloves: Array[Luva] = []
var rope := []                        # pontos das correntes
var old := []
var rope_t := 0.0
var clink := 0.0
var skin: MeshInstance3D

# Comandos do dono, lidos a cada quadro.
var vel := Vector3.ZERO     # no espaco do corpo
var ground := true
var leap := false
var load_ := 0.0            # carga do pulo, 0 a 1
var loading := false
var violet := 0.0          # maos banhadas na cratera
var hue := 0               # cor das chamas e rachaduras
var bound := 0.0           # punhos presos um no outro, 0 a 1
var locked := false
var rune_k := -1.0         # runas das algemas; negativo segue "violet"
var scene := PackedVector3Array()   # pose escrita por uma cena
var scene_k := 0.0
var strain := 0.0          # calor que ele tenta segurar
var nova := -1.0            # 0 a 1 agachado, acima de 1 abre os bracos
var ram := false
var dying := -1.0
var up_look := 0.0
var fire_k := 1.0           # tamanho das chamas
var heat_k := 1.0
var floor_at := Callable()  # altura do chao em um ponto do mundo

var gest := ""              # gesto parado, com tempo e peso vindos do Foley
var gest_t := 0.0
var gest_k := 0.0
var cycle := 0.0
var clock := randf() * 9
var w := {air = 0.0, load = 0.0, land = 0.0, atk = 0.0, nova = 0.0, ram = 0.0, move = 0.0, up = 0.0}
var act_id := -1
var act_t := 0.0
var act_from := PackedVector3Array()
var act_now := PackedVector3Array()
var speed := 1.0
var on := [true, true, true, true]
var tread := [0.0, 0.0, 0.0, 0.0]
var slope := 0.0
var lift := 0.0
var book := {}


func _ready() -> void:
	var body: Node3D = load("res://assets/rex/rex.glb").instantiate()
	add_child(body)
	skel = body.find_child("Skeleton3D", true, false)
	skin = body.find_child("rex", true, false)
	skin.material_override = coat()
	skin.extra_cull_margin = 2
	skins.append(skin)
	for i in NAMES.size():
		var b := skel.find_bone(NAMES[i])
		J.append(skel.get_bone_global_rest(b).origin)
		G.append(Transform3D(Basis(), J[i]))
	for k in POSES:
		book[k] = page(POSES[k], STAND)
	book.rest = page(REST, REST)
	book.stand = page(STAND, STAND)
	act_now = book.stand.duplicate()
	var link: MeshInstance3D = body.find_child("elo", true, false)
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = Lib.parts("rex/algema").elo
	mm.instance_count = LINKS * 2
	link.queue_free()
	iron.multimesh = mm
	iron.material_override = forged()
	iron.top_level = true
	iron.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	iron.custom_aabb = AABB(Vector3.ONE * -2000, Vector3.ONE * 4000)
	add_child(iron)
	for i in 2:
		var c := Lib.piece(self, "rex/algema", "algema", forged())
		c.extra_cull_margin = 1
		c.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
		cuffs.append(c)
		skins.append(c)
		var l := Luva.dress(skin, "R" if i else "L")
		add_child(l)
		gloves.append(l)
	for q in FLAMES:
		var a := []
		for i in 6:
			var o: Vector2 = Vector2.from_angle(i * TAU / 5 + randf()) * (0.0 if i == 0 else 0.11 * q[3])
			var tall: float = q[2] * (0.72 if i == 0 else randf_range(0.34, 0.52))
			a.append([Vector3(o.x, -0.06, o.y), Vector3(o.x * 1.2, 1, o.y * 1.2 - 0.12), tall, (0.1 if i == 0 else 0.07) * q[3]])
		var l := Lingua.make(a)
		l.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
		add_child(l)
		tongues.append(l)
	lamp.light_color = Color(1, 0.5, 0.16)
	lamp.omni_range = 7.5
	lamp.light_energy = 1.6
	lamp.position = Vector3(0, 1.7, 0.4)
	add_child(lamp)
	add_child(muzzle)
	solve(0.016)


func _notification(what: int) -> void:
	# Pecas da outra personagem que o Rex nao usa.
	if what == NOTIFICATION_PREDELETE:
		for x: Node in [tree, pose, cape, big]:
			if is_instance_valid(x) and not x.is_inside_tree():
				x.free()


static func coat() -> ShaderMaterial:
	if "rex" not in Lib.mats:
		var m := ShaderMaterial.new()
		m.shader = load("res://shaders/rex.gdshader")
		m.set_shader_parameter("cor", load("res://assets/rex/cor.png"))
		m.set_shader_parameter("rel", load("res://assets/rex/normal.png"))
		m.set_shader_parameter("mapa", load("res://assets/rex/mapa.png"))
		Lib.mats.rex = m
	return Lib.mats.rex


static func forged() -> ShaderMaterial:
	if "grilhao" not in Lib.mats:
		var m := ShaderMaterial.new()
		m.shader = load("res://shaders/grilhao.gdshader")
		m.set_shader_parameter("blot", load("res://assets/world/noise.png"))
		Lib.mats.grilhao = m
	return Lib.mats.grilhao


static func cuff_rest(s: int) -> Transform3D:
	## Encaixe da algema no corpo em repouso: x para fora, y pelo antebraco acima.
	var m := Vector3(1 if s == 0 else -1, 1, 1)
	var y := (CUFF_UP * m).normalized()
	var x := Vector3(m.x, 0, 0)
	x = (x - y * x.dot(y)).normalized()
	return Transform3D(Basis(x, y, x.cross(y)), CUFF * m)


func cuff_at(s: int) -> Transform3D:
	var b := 6 + s * 4
	return G[b] * Transform3D(Basis(), -J[b]) * cuff_rest(s)


static func page(q: Dictionary, base: Dictionary) -> PackedVector3Array:
	var a := PackedVector3Array()
	a.resize(COUNT)
	for k in KEY:
		a[KEY[k]] = q.get(k, base[k])
	return a


static func mirror(a: PackedVector3Array) -> PackedVector3Array:
	var b := a.duplicate()
	for q in [[HL, HR], [FL, FR], [HIP, HIP]]:
		b[q[0]] = a[q[1]] * Vector3(-1, 1, 1)
		b[q[1]] = a[q[0]] * Vector3(-1, 1, 1)
	for q in [[EL, ER], [GL, GR], [TOR, TOR], [SPN, SPN], [HED, HED]]:
		b[q[0]] = a[q[1]] * Vector3(1, -1, -1)
		b[q[1]] = a[q[0]] * Vector3(1, -1, -1)
	b[FIST] = Vector3(a[FIST].y, a[FIST].x, 0)
	return b


static func mix(a: PackedVector3Array, b: PackedVector3Array, k: float) -> PackedVector3Array:
	if k <= 0.001:
		return a
	var c := PackedVector3Array()
	c.resize(COUNT)
	for i in COUNT:
		c[i] = a[i].lerp(b[i], k)
	return c


# ------------------------------------------------------------------ Golpes

func swing(i: int, rate: float) -> void:
	## Comeca um golpe do combo: 0 direita, 1 esquerda, 2 de baixo para cima, 3 martelo.
	act_from = act_now.duplicate() if w.atk > 0.05 else book.stand
	act_id = i
	act_t = 0.0
	speed = rate


func act_len() -> float:
	return [HOOK, HOOK, UPPER, SMASH, SLAP][act_id][-1][0]


func act_pose(d: float) -> void:
	if act_id < 0:
		w.atk = maxf(w.atk - d * 4.5, 0)
		return
	act_t += d * speed
	w.atk = minf(w.atk + d * 16, 1)
	var keys: Array = [HOOK, HOOK, UPPER, SMASH, SLAP][act_id]
	var a := act_from
	var t0 := 0.0
	for i in keys.size():
		var b := page(keys[i][1], STAND)
		if act_id == 1:
			b = mirror(b)
		if act_t < keys[i][0]:
			var x: float = (act_t - t0) / (keys[i][0] - t0)
			# A batida acelera; preparo e volta sao macios.
			x = x * x if i == 1 else smoothstep(0, 1, x)
			act_now = mix(a, b, x)
			return
		a = b
		t0 = keys[i][0]
	act_now = a
	act_id = -1


# ------------------------------------------------------------------ Corpo

func move_to(k: String, to: float, rate: float, d: float) -> void:
	w[k] = lerpf(w[k], to, 1 - exp(-rate * d))


func solve(d: float) -> void:
	clock += d
	var sp := Vector2(vel.x, vel.z).length()
	move_to("move", smoothstep(0.3, 1.8, sp) if ground else 0.0, 11, d)
	move_to("air", 0.0 if ground else 1.0, 13, d)
	move_to("up", 1.0 if vel.y > 0 else 0.0, 7, d)
	move_to("load", 1.0 if loading else 0.0, 13, d)
	move_to("ram", 1.0 if ram else 0.0, 18, d)
	move_to("nova", 1.0 if nova >= 0 else 0.0, 9, d)
	w.land = maxf(w.land - d * 2.6, 0)
	act_pose(d)
	var g := gait(d, sp)
	if gest_k > 0.005:
		g = mix(g, idle(g), gest_k * (1 - w.move) * (1 - w.air))
	if w.air > 0.002:
		g = mix(g, mix(book.slam if leap else book.fall, book.rise, w.up), w.air)
	g = mix(g, book.ram, w.ram * 0.9)
	g = mix(g, book.land, smoothstep(0, 0.55, w.land) * (1 - w.air))
	if w.load > 0.002:
		var q: PackedVector3Array = mix(g, book.load, w.load)
		q[HIP] += Vector3(sin(clock * 61), sin(clock * 47), 0) * 0.012 * load_ + Vector3.DOWN * 0.07 * load_
		g = q
	if w.atk > 0.002:
		var q := act_now.duplicate()
		# O golpe segue a altura da mira.
		var tilt := Basis(Vector3.RIGHT, -up_look * 0.85 * (0.35 if act_id == 3 else 1.0))
		for i in [HL, HR]:
			var o := Vector3(0, 1.55, 0)
			q[i] = q[i].lerp(o + tilt * (q[i] - o), smoothstep(0.5, 1.1, q[i].z))
		q[SPN].x -= rad_to_deg(up_look) * 0.3
		# Correndo, as pernas seguem no passo delas.
		var legs: float = 1 - w.move
		var m := mix(g, q, w.atk)
		for i in [FL, FR, GL, GR]:
			m[i] = g[i].lerp(q[i], w.atk * legs)
		g = m
	if w.nova > 0.002:
		var q: PackedVector3Array = mix(book.curl, book.open, smoothstep(1.0, 1.05, nova))
		var k := clampf(nova, 0, 1)
		q[HIP] += Vector3(sin(clock * 67), sin(clock * 53), sin(clock * 59)) * 0.018 * k * k * float(nova < 1)
		g = mix(g, q, w.nova)
	if strain > 0.01:
		# Anda curvado, bracos fechados no peito, tremendo cada vez mais.
		var q := g.duplicate()
		for i in [HL, HR]:
			q[i] = q[i].lerp(book.curl[i], 0.75)
		q[SPN].x += 22 * strain
		q[HIP] += Vector3(sin(clock * 67), sin(clock * 53) * 0.6 - 2.0, sin(clock * 59)) * 0.03 * strain
		g = mix(g, q, smoothstep(0, 0.25, strain))
	bound = move_toward(bound, 1.0 if locked and dying < 0 else 0.0, d * 3)
	if bound > 0.01:
		# Correntes trancadas: os punhos ficam juntos na frente do corpo.
		var q := g.duplicate()
		var sway := Vector3(sin(clock * 2.1) * 0.02, sin(clock * 1.7) * 0.02 + sin(cycle * TAU * 2) * 0.03 * w.move, 0)
		# Bracos quase esticados: dobrados demais, a pele do cotovelo e do ombro esticava.
		q[HIP].y += 0.10
		q[TOR].x -= 12.0
		q[SPN].x -= 8.0
		q[HED].x += 14.0
		q[HL] = Vector3(0.37, 0.80, 0.86) + sway
		q[HR] = Vector3(-0.37, 0.80, 0.86) + sway
		q[EL] = Vector3(-24, -10, 0)
		q[ER] = Vector3(-24, 10, 0)
		q[FIST] = Vector3(48, 48, 0)
		g = mix(g, q, bound * (1 - w.nova) * (1 - w.load * 0.6))
	if dying >= 0:
		var q: PackedVector3Array = mix(book.knee, book.fallen, smoothstep(0.75, 1.35, dying) ** 1.6)
		g = mix(g, q, smoothstep(0, 0.45, dying))
	if pose.upright > 0.002:
		var u := page({}, STAND)
		u[HL] = Vector3(0.86, 0.95, 0.35)
		u[HR] = Vector3(-0.86, 0.95, 0.35)
		u[EL] = Vector3(-20, 0, 0)
		u[ER] = Vector3(-20, 0, 0)
		u[HED] = Vector3(-14, 0, 0)
		u[SPN].x -= maxf(pose.gaze, 0) * 30
		u[HIP].y += sin(clock * 1.5) * 0.008
		g = mix(g, u, pose.upright)
	if pose.touch > 0.002 and (gest != "toque" or gest_k < 0.01):
		# Cena da pedra: a mao esquerda vai ate o ponto pedido e vira a palma.
		var q := page({}, STAND)
		for i in [FL, FR, GL, GR]:
			q[i] = g[i]
		q[HL] = skel.global_transform.affine_inverse() * pose.touch_at
		q[EL] = (Basis(Vector3.BACK, pose.cup * 3.0) * Basis(Vector3.RIGHT, deg_to_rad(lerpf(-88, -80, pose.cup)))).get_euler() * 57.29578
		q[HED] = Vector3(-14 - rad_to_deg(pose.gaze) * 0.75, 10 * pose.touch, 0)
		q[SPN].x -= maxf(pose.gaze, 0) * 22
		q[FIST] = Vector3(lerpf(4, 70, pose.fist), 40, 0)
		g = mix(g, q, pose.touch)
	elif pose.gaze != 0:
		g[HED].x -= rad_to_deg(pose.gaze) * 0.75
	if absf(pose.swivel) > 0.004:
		# Muda de rumo: cabeca e ombros viram primeiro.
		var s_ := rad_to_deg(pose.swivel)
		g[TOR] += Vector3(0, s_ * 0.14, -s_ * 0.10)
		g[SPN].y += s_ * 0.38
		g[HED].y += s_ * 0.34
	if pose.brake > 0.004:
		# Freada: senta para tras e crava os dois punhos na frente.
		g = mix(g, page({hip = Vector3(0, 0.80, -0.42), tor = Vector3(16, 0, 0), spn = Vector3(10, 0, 0), hed = Vector3(-30, 0, 0), hl = Vector3(0.80, 0.50, 1.02), hr = Vector3(-0.80, 0.50, 0.90), el = Vector3(-26, 0, 0), er = Vector3(-26, 0, 0), fl = Vector3(0.50, 0.26, 0.10), fr = Vector3(-0.50, 0.26, -0.05)}, REST), pose.brake)
	g[SPN] += Vector3(-16, 14 * sin(clock * 3), 0) * pose.flinch
	g[SPN].x -= rad_to_deg(pose.recoil) * 0.02
	if scene_k > 0.002 and scene.size() == COUNT:
		g = mix(g, scene, scene_k)
	rig(g)
	flare(d)


func idle(g: PackedVector3Array) -> PackedVector3Array:
	var t := gest_t
	if gest in IDLE:
		var keys: Array = IDLE[gest]
		var a := page(keys[0][1], STAND)
		var t0 := 0.0
		for q in keys:
			var b := page(q[1], STAND)
			if t < q[0]:
				var x: float = (t - t0) / (q[0] - t0)
				a = mix(a, b, x * x * (3 - 2 * x))
				break
			a = b
			t0 = q[0]
		for i in [FL, FR, GL, GR]:
			a[i] = g[i]
		return a
	var a := g.duplicate()
	if gest == "ombros":
		# Um ombro de cada vez sobe e gira; a cabeca acompanha e estala.
		var l := maxf(sin(t * 1.9), 0)
		var r := maxf(-sin(t * 1.9), 0)
		a[TOR] += Vector3(-7, (l - r) * 13, (r - l) * 8)
		a[SPN] += Vector3(-6, (l - r) * 12, 0)
		a[HED] += Vector3(8, (r - l) * 26, (l - r) * 16)
		a[HL] += Vector3(0.06, 0.34, -0.12) * l
		a[HR] += Vector3(-0.06, 0.34, -0.12) * r
		a[HIP].y += 0.05
	elif gest == "sacode":
		# Sacode as pedras soltas como um bicho molhado.
		var s := sin(t * 24) * smoothstep(0.3, 0.7, t) * (1 - smoothstep(1.4, 2.0, t))
		a[TOR] += Vector3(-6, s * 10, s * 7)
		a[SPN] += Vector3(-4, -s * 16, 0)
		a[HED] += Vector3(10, s * 24, -s * 12)
		a[HIP].x += s * 0.03
	return a


func gait(d: float, sp: float) -> PackedVector3Array:
	## Parado apoia nos punhos; devagar anda; rapido corre em diagonal, um lado de cada vez.
	var a: PackedVector3Array = book.rest.duplicate()
	var breath := sin(clock * 1.7)
	a[HIP].y += breath * 0.014
	a[SPN].x += breath * 1.8
	a[HED] += Vector3(-breath * 1.5, sin(clock * 0.43) * 14 + sin(clock * 0.9) * 6, 0) * (1 - w.move)
	var run := smoothstep(4.0, 7.6, sp)
	var hop: float = run * (1 - w.atk)
	var long := lerpf(1.9, lerpf(4.1, 5.6, clampf((sp - 8) / 4.4, 0, 1.4)), run)
	var duty := lerpf(0.62, 0.36, run)
	if ground:
		cycle = fposmod(cycle + sp * d / long, 1.0)
	var off := [lerpf(0.25, 0.0, hop), lerpf(0.75, 0.42, hop), lerpf(0.0, 0.54, hop), lerpf(0.5, 0.96, hop)]
	var way := Vector3(vel.x, 0, vel.z) / maxf(sp, 0.01)
	var travel := minf(long * duty, 1.9)
	var here := get_global_transform_interpolated() if is_inside_tree() else Transform3D()
	var m: float = w.move
	var hs := [0.0, 0.0, 0.0, 0.0]
	for i in 4:
		var hand := i < 2
		var c: int = [HL, HR, FL, FR][i]
		var e: int = [EL, ER, GL, GR][i]
		var home := a[c]
		if hand:
			home.z += 0.28 * hop
			home.x *= lerpf(1.0, 0.8, hop)
		else:
			home.z += 0.22 * hop
			home.x *= lerpf(1.0, 0.86, m)
		var u := fposmod(cycle - off[i], 1.0)
		var p := home
		var down := u < duty
		if down:
			p += way * travel * (0.5 - u / duty) * m
		else:
			var s := (u - duty) / (1 - duty)
			p += way * travel * (smoothstep(0, 1, s) - 0.5) * m
			p.y += sin(s * PI) * lerpf(0.2, 0.34, run) * m
			a[e].x += sin(minf(s * 1.3, 1) * PI) * (42.0 if hand else 48.0) * m
		# Cada apoio acompanha a altura do terreno.
		if floor_at.is_valid() and ground:
			var f: Vector3 = here * Vector3(p.x, 0, p.z)
			var y: float = clampf(floor_at.call(f) - here.origin.y, -0.55, 0.7)
			tread[i] = lerpf(tread[i], y, 1 - exp(-24 * d))
		else:
			tread[i] = lerpf(tread[i], 0.0, 1 - exp(-6 * d))
		hs[i] = tread[i]
		p.y += tread[i]
		a[c] = p
		if ground and m > 0.4 and down and not on[i] and not (hand and w.atk > 0.5):
			stepped.emit(i, here * Vector3(p.x, tread[i], p.z))
		on[i] = down
	# O tronco segue o terreno e balanca com o ritmo.
	var front: float = (hs[0] + hs[1]) / 2
	var back_: float = (hs[2] + hs[3]) / 2
	lift = lerpf(lift, clampf(minf(front, back_) * 0.5 + back_ * 0.5, -0.4, 0.5), 1 - exp(-10 * d))
	slope = lerpf(slope, clampf(front - back_, -0.55, 0.6), 1 - exp(-10 * d))
	a[HIP].y += lift
	a[TOR].x -= slope * 26
	var c1 := cycle * TAU
	# Ombro acompanha a mao que avanca, quadril acompanha o pe: a coluna torce entre os dois.
	var arms := (cos(c1 - TAU * off[0]) - cos(c1 - TAU * off[1])) * 0.5
	var legs := (cos(c1 - TAU * off[2]) - cos(c1 - TAU * off[3])) * 0.5
	var side := cos(c1 - TAU * (off[2] + duty * 0.5)) - cos(c1 - TAU * (off[3] + duty * 0.5))
	a[HIP].y += 0.05 * hop * m + sin(c1 * 2 - 1.2) * lerpf(0.02, 0.045, hop) * m
	a[HIP].x += side * lerpf(0.035, 0.022, hop) * m
	a[HIP].z += (0.1 + 0.03 * sin(c1 * 2)) * hop
	a[TOR].x += (cos(c1 * 2 - 0.6) * 4 - 3) * hop * m
	a[SPN].x += cos(c1 * 2 - 1.7) * 5 * hop * m
	a[HED].x -= (cos(c1 * 2 - 0.6) * 3 + cos(c1 * 2 - 1.7) * 4) * hop * m
	a[TOR].y -= legs * lerpf(7.0, 13.0, hop) * m
	a[TOR].z -= side * lerpf(2.5, 3.5, hop) * m
	a[SPN].y += (legs * lerpf(7.0, 13.0, hop) - arms * lerpf(9.0, 17.0, hop)) * m
	a[SPN].z += side * lerpf(2.0, 3.0, hop) * m
	a[HED].y += arms * lerpf(8.0, 15.0, hop) * m
	a[TOR].z += pose.lean.x * 40
	return a


func turned(e: Vector3) -> Basis:
	return Basis.from_euler(e * (PI / 180.0))


func rig(a: PackedVector3Array) -> void:
	var hips := Transform3D(turned(a[TOR]), a[HIP])
	G[1] = hips
	G[2] = Transform3D(hips.basis * turned(a[SPN] * 0.5), hips * (J[2] - J[1]))
	G[3] = Transform3D(G[2].basis * turned(a[SPN] * 0.5), G[2] * (J[3] - J[2]))
	G[4] = Transform3D(G[3].basis * turned(a[HED]), G[3] * (J[4] - J[3]))
	for s in 2:
		var x := 1.0 if s == 0 else -1.0
		var i := 5 + s * 4
		limb(i, G[3] * (J[i] - J[3]), a[HL + s], Vector3(x * 0.9, -0.15, -0.7))
		var h := wrist(G[i + 1].basis, turned(a[EL + s]))
		G[i + 2] = Transform3D(h, G[i + 1] * (J[i + 2] - J[i + 1]))
		G[i + 3] = Transform3D(h * Basis(Vector3.BACK, -x * deg_to_rad(a[FIST][s])), G[i + 2] * (J[i + 3] - J[i + 2]))
		var k := 13 + s * 3
		limb(k, G[1] * (J[k] - J[1]), a[FL + s], Vector3(x * 0.35, 0.1, 1))
		G[k + 2] = Transform3D(turned(a[GL + s]), G[k + 1] * (J[k + 2] - J[k + 1]))
	for i in range(1, NAMES.size()):
		var b := skel.find_bone(NAMES[i])
		var up := skel.get_bone_parent(b)
		var local := G[NAMES.find(skel.get_bone_name(up))].affine_inverse() * G[i] if up > 0 else G[i]
		skel.set_bone_pose_position(b, local.origin)
		skel.set_bone_pose_rotation(b, local.basis.get_rotation_quaternion())


func wrist(arm: Basis, hand: Basis) -> Basis:
	## O pulso tem limite: passou dele, a algema ficaria virada para um lado e a mao para o outro.
	var r := arm.inverse() * hand
	var v := (r * Vector3.DOWN).normalized()
	var over := v.angle_to(Vector3.DOWN) - deg_to_rad(BEND)
	var ax := v.cross(Vector3.DOWN)
	if over <= 0 or ax.length() < 0.001:
		return hand
	return arm * Basis(ax.normalized(), over) * r


func limb(i: int, from: Vector3, to: Vector3, pole: Vector3) -> void:
	## Dois ossos ate o alvo, com o cotovelo ou joelho virado para "pole".
	var r1 := J[i + 1] - J[i]
	var r2 := J[i + 2] - J[i + 1]
	var a := r1.length()
	var b := r2.length()
	var v := to - from
	var l := clampf(v.length(), absf(a - b) + 0.08, a + b - 0.004)
	var dir := v.normalized()
	var x := (a * a - b * b + l * l) / (2 * l)
	var side := (pole - dir * pole.dot(dir)).normalized()
	var mid := from + dir * x + side * sqrt(maxf(a * a - x * x, 0))
	var end := from + dir * l
	G[i] = Transform3D(frame(mid - from, pole) * frame(r1, pole).inverse(), from)
	G[i + 1] = Transform3D(frame(end - mid, pole) * frame(r2, pole).inverse(), mid)


func frame(dir: Vector3, pole: Vector3) -> Basis:
	var y := dir.normalized()
	var x := pole.cross(y).normalized()
	return Basis(x, y, x.cross(y))


func flare(d: float) -> void:
	## Chamas sempre para cima, puxadas pelo movimento.
	var fury := clampf(load_ * 0.7 + maxf(nova, 0) + strain * 1.1 + w.atk * 0.5, 0, 1.3)
	for i in tongues.size():
		var q: Array = FLAMES[i]
		var b: int = NAMES.find(q[0])
		var p: Vector3 = G[b] * ((q[1] as Vector3) * TALL - J[b])
		var s := fire_k * (1 + fury * 0.35)
		if violet > 0 and i in [6, 7, 8, 9]:
			# Antebracos e maos: chama maior e roxa.
			s *= 1.0 + (0.95 if i > 7 else 0.45) * violet
			tongues[i].set_instance_shader_parameter("violet", violet)
		if i in [8, 9]:
			s *= 0.55          # o punho ja queima pela luva de fogo
		tongues[i].visible = s > 0.05
		tongues[i].transform = Transform3D(Basis.from_scale(Vector3(1, 1, 1) * maxf(s, 0.01)), p)
		tongues[i].drag(global_basis.orthonormalized() * vel, d, 0.11)
		tongues[i].set_instance_shader_parameter("fury", fury)
		tongues[i].set_instance_shader_parameter("hue", float(hue))
	for i in 2:
		cuffs[i].transform = cuff_at(i)
		cuffs[i].set_instance_shader_parameter("violet", rune_k if rune_k >= 0 else violet)
		cuffs[i].set_instance_shader_parameter("heat", heat_k)
		cuffs[i].set_instance_shader_parameter("hue", float(hue))
		for m in gloves[i].mesh_:
			m.set_instance_shader_parameter("hue", float(hue))
		if is_inside_tree():
			gloves[i].burn(get_global_transform_interpolated() * (G[7 + i * 4] * Vector3(0, -0.2, 0)), get_global_transform_interpolated().basis, fire_k * (0.62 + 0.30 * violet + 0.4 * fury) * (1.0 - 0.42 * bound), violet, d)
	lamp.light_energy = (1.5 + fury * 2.5 + sin(clock * 11) * 0.15 + sin(clock * 17) * 0.12) * minf(fire_k, 1.0)
	lamp.light_color = LUZ[hue]
	skin.set_instance_shader_parameter("violet", violet)
	skin.set_instance_shader_parameter("hue", float(hue))
	skin.set_instance_shader_parameter("heat", heat_k * (1 + fury * 0.7))


# ------------------------------------------------------------------ Correntes

func chains(d: float) -> void:
	## Elos pendurados nas algemas, com peso, chao e punho no caminho.
	if not is_inside_tree():
		return
	var here := get_global_transform_interpolated()
	var fresh := rope.is_empty()
	for s in 2:
		var b := 6 + s * 4
		var top: Vector3 = here * (cuff_at(s) * LUG)
		if fresh or rope[s][0].distance_to(top) > 3.5:
			var line := PackedVector3Array()
			for i in LINKS + 1:
				line.append(top + Vector3.DOWN * GAP * i)
			if fresh:
				rope.append(line)
				old.append(line.duplicate())
			else:
				rope[s] = line
				old[s] = line.duplicate()
	rope_t = minf(rope_t + d, 0.05)
	var h := 1.0 / 120
	var n := int(rope_t / h)
	rope_t -= n * h
	for s in 2:
		var b := 6 + s * 4
		var top: Vector3 = here * (cuff_at(s) * LUG)
		var fist: Vector3 = here * (G[b + 1] * Vector3(0, -0.25, 0.03))
		var p: PackedVector3Array = rope[s]
		var o: PackedVector3Array = old[s]
		var start := p[0]
		var low: float = floor_at.call(p[LINKS]) if floor_at.is_valid() else here.origin.y
		for q in n:
			var anchor := start.lerp(top, (q + 1.0) / n)
			for i in range(1, LINKS + 1):
				var v := (p[i] - o[i]) * 0.985
				o[i] = p[i]
				p[i] += v.limit_length(0.32) + Vector3.DOWN * 16 * h * h
			for k in 5:
				p[0] = anchor
				for i in LINKS:
					var x := p[i + 1] - p[i]
					var l := maxf(x.length(), 0.0001)
					x *= (l - GAP) / l
					if i == 0:
						p[1] -= x
					else:
						p[i] += x * 0.5
						p[i + 1] -= x * 0.5
			if bound > 0.9:
				# Trancada: a ponta de uma corrente e a ponta da outra.
				var tie: Vector3 = (p[LINKS] + rope[1 - s][LINKS]) * 0.5
				p[LINKS] = tie
				rope[1 - s][LINKS] = tie
			for i in range(1, LINKS + 1):
				var x := p[i] - fist
				if x.length() < 0.34:
					p[i] = fist + x.normalized() * 0.34
				if p[i].y < low + 0.035:
					p[i].y = low + 0.035
					o[i] = o[i].lerp(p[i], 0.35)
		if n == 0:
			p[0] = top
		rope[s] = p
		old[s] = o
		var face := here.basis.z
		for i in LINKS:
			var y := p[i] - p[i + 1]
			y = y.normalized() if y.length() > 0.001 else Vector3.UP
			var x := face - y * face.dot(y)
			x = x.normalized() if x.length() > 0.01 else y.cross(here.basis.x).normalized()
			if i % 2 == 1:
				x = y.cross(x)
			iron.multimesh.set_instance_transform(s * LINKS + i, Transform3D(Basis(x, y, x.cross(y)), (p[i] + p[i + 1]) / 2))


func _process(d: float) -> void:
	if not is_inside_tree():
		return
	if not (get_parent() is Player):
		# Vitrine do menu: ninguem comanda, entao ele so respira.
		d = minf(d, 0.05)
		if not floor_at.is_valid() and World.me:
			floor_at = func(p: Vector3) -> float: return World.me.h(p.x, p.z)
		solve(d)
		chains(d)


# ------------------------------------------------------------------ Itens

## Mesmos itens, em tamanho de Rex: osso, ponto, giro e escala.
const WEAR_REX := {
	# v41
	ferradura = [["hips", Vector3(0.382, 0.992, 0.057), Vector3(4.0, 66.0, 8.0), 0.95]],
	guizo = [["hips", Vector3(-0.423, 0.921, 0.095), Vector3(-17.9, -104.7, -10.7), 1.45]],
	sino = [["hips", Vector3(0.459, 1.153, -0.099), Vector3(0.0, 92.0, 6.0), 1.15]],
	ampulheta = [["hips", Vector3(0.399, 1.093, -0.160), Vector3(0.0, 150.0, 4.0), 1.15]],
	grimorio = [["hips", Vector3(-0.489, 1.011, -0.156), Vector3(4.0, 215.0, 6.0), 1.35]],
	aurora = [["hips", Vector3(0.210, 0.906, -0.208), Vector3(0.0, 26.0, 0.0), 1.34]],
	elmo_vazio = [["hips", Vector3(-0.371, 1.024, -0.280), Vector3(0.0, 200.0, 8.0), 1.40]],
	escama_alva = [["uarm.L", Vector3(0.917, 1.862, -0.175), Vector3(0.0, 78.0, 14.0), 1.14]],
	laco = [["uarm.L", Vector3(0.787, 1.710, 0.088), Vector3(0.0, 76.0, 14.0), 0.98]],
	trevo = [["chest", Vector3(0.390, 2.085, 0.395), Vector3(0.0, 18.0, 0.0), 0.70]],
	cronometro = [["hips", Vector3(-0.603, 1.051, -0.237), Vector3(0.0, -18.0, 0.0), 1.16]],
	seringa = [["uarm.R", Vector3(-0.737, 1.634, 0.105), Vector3(0.0, -80.0, 10.0), 1.02]],
	pomba = [["chest", Vector3(-0.359, 2.424, -0.119), Vector3(0.0, 40.0, 0.0), 1.11]],
	obsidiana = [["chest", Vector3(0.000, 1.980, 0.431), Vector3(-6.0, 0.0, 0.0), 1.10]],
	jura = [["chest", Vector3(0.233, 1.768, -0.517), Vector3(0.0, 180.0, -146.0), 5.43]],
	mochila = [["chest", Vector3(0.450, 1.768, -0.669), Vector3(0.0, 180.0, 30.0), 2.72]],
	socorro = [["thigh.L", Vector3(0.390, 0.684, 0.128), Vector3(0.0, 180.0, 0.0), 1.62]],
	# fim v41
	# v17
	sangue = [["farm.L", Vector3(1.084, 1.449, -0.040), Vector3(11.3, 90.0, 14.0), 4]],
	furia = [["uarm.R", Vector3(-0.714, 2.030, 0.013), Vector3(-19.1, -59.9, 0.0), 1.9]],
	colar = [["chest", Vector3(0.000, 2.120, 0.391), Vector3(-8.0, 0.0, 0.0), 2]],
	fivela = [["hips", Vector3(0.000, 1.220, 0.299), Vector3(0.0, 0.0, 0.0), 2.1]],
	golpe = [["hips", Vector3(0.047, 1.249, -0.270), Vector3(-1.4, 179.4, 125.0), 2.3]],
	mira = [["thigh.R", Vector3(-0.447, 0.884, -0.093), Vector3(-3.2, -101.3, -174.4), 1.8]],
	municao = [["thigh.R", Vector3(-0.359, 0.960, 0.239), Vector3(-2.1, -17.8, -0.4), 1.7]],
	cometa = [["hips", Vector3(0.410, 1.273, -0.105), Vector3(2.7, 132.1, -4.8), 1.5]],
	pavio = [["hips", Vector3(-0.378, 1.334, -0.016), Vector3(12.7, -150.1, -4.8), 1.45]],
	ions = [["spine", Vector3(0.174, 1.490, -0.275), Vector3(-0.6, 173.8, -1.6), 1.7]],
	carga = [["spine", Vector3(-0.191, 1.519, -0.259), Vector3(22.3, 174.9, 1.0), 2]],
	mutagenico_x = [["uarm.R", Vector3(-0.712, 1.761, 0.105), Vector3(-7.2, -62.3, -17.4), 1.4]],
	ampola = [["uarm.L", Vector3(0.735, 1.891, 0.088), Vector3(1.5, 67.5, 20.2), 1.6]],
	parasita = [["hips", Vector3(0.384, 1.328, -0.074), Vector3(2.3, 91.4, 9.3), 1.5]],
	chave = [["hips", Vector3(-0.373, 1.146, 0.045), Vector3(-17.9, -104.7, -10.7), 1.5]],
	flauta = [["chest", Vector3(-0.088, 2.024, -0.407), Vector3(-0.2, 181.0, 11.8), 2.4]],
	# fim v17
	fenda = [["thigh.L", Vector3(0.513, 0.850, -0.011), Vector3(-0.7, 91.1, 33.6), 1.7]],
	manual = [["spine", Vector3(0.060, 1.407, -0.256), Vector3(0.2, 189.4, 1.2), 1.3]],
	racao = [["hips", Vector3(0.324, 1.243, -0.160), Vector3(9.0, 149.3, -7.0), 1.45]],
	machado = [["chest", Vector3(0.324, 1.839, -0.338), Vector3(5.1, 182.2, 34.3), 3.0]],
	ceu = [["chest", Vector3(-0.36, 2.06, 0.37), Vector3(0, -15, 0), 1.0]],
	noite = [["chest", Vector3(0.233, 1.811, -0.452), Vector3(1.5, 177.3, 160.9), 5]],
	calice = [["hips", Vector3(-0.298, 1.242, -0.159), Vector3(-2.7, 214.8, -14.3), 1.5]],
	galinha = [["chest", Vector3(0.463, 2.424, -0.119), Vector3(21.8, -76.3, -0.0), 1.6]],
	cubo = [["chest", Vector3(-0.403, 2.453, -0.225), Vector3(6.9, 0.0, -11.7), 1.4]],
	lente = [["head", Vector3(0.08, 2.47, 0.22), Vector3(0, 0, 0), 1.3]],
	bateria = [["farm.R", Vector3(-1.0, 1.35, -0.07), Vector3(75, 10, 0), 2.2]],
	solado = [["foot.L", Vector3(0.43, 0.07, -0.05), Vector3(0, 12, 0), 2.3], ["foot.R", Vector3(-0.43, 0.07, -0.05), Vector3(0, -12, 0), 2.3]],
	placa = [["chest", Vector3(0, 1.88, 0.43), Vector3(2, 0, 0), 1.8]],
	musgo = [["head", Vector3(0.106, 2.515, 0.001), Vector3(-11.9, -0.4, -1.6), 1.2], ["uarm.L", Vector3(0.563, 2.045, 0.156), Vector3(65.6, -0.4, 1.0), 1.2], ["chest", Vector3(-0.127, 1.935, -0.383), Vector3(-81.7, 6.7, 7.5), 1.2]],
	espinho = [["uarm.L", Vector3(0.86, 1.9, -0.08), Vector3(0, 0, -62), 1.8]],
	atlas = [["thigh.L", Vector3(0.413, 0.887, 0.240), Vector3(-1.7, 35.0, 10.7), 1.8]],
	bolsa = [["hips", Vector3(-0.416, 1.205, -0.180), Vector3(-19.9, 193.9, 8.1), 1.5]],
	ima = [["hips", Vector3(0.42, 1.2, 0), Vector3(0, 90, 0), 1.8]],
	bobina = [["chest", Vector3(0.32, 2.2, -0.36), Vector3(-20, 0, -14), 1.7]],
	asa = [["chest", Vector3(0.2, 2.05, -0.44), Vector3(0, 25, 10), 2.4], ["chest", Vector3(-0.2, 2.05, -0.44), Vector3(0, -25, -10), -2.4]],
	capsula = [["thigh.L", Vector3(0.5, 1.0, -0.02), Vector3(0, 0, 0), 1.9], ["thigh.R", Vector3(-0.5, 1.0, -0.02), Vector3(0, 180, 0), 1.9]],
	sifao = [["spine", Vector3(-0.058, 1.456, 0.370), Vector3(8.5, -0.3, -9.2), 1.8]],
	nucleo = [["chest", Vector3(0.022, 1.773, -0.407), Vector3(1.1, 19.0, 1.0), 1.9]],
	relogio = [["farm.L", Vector3(1.12, 1.34, -0.05), Vector3(0, 80, 10), 1.8]],
	fenix = [["head", Vector3(0, 2.48, -0.12), Vector3(-25, 0, 0), 1.7]],
	coroa = [["head", Vector3(0, 2.56, 0.03), Vector3(-6, 0, 0), 1.25]],
	veu = [["chest", Vector3(0, 2.36, 0.02), Vector3(0, 0, 0), 2.0]],
	presa = [["chest", Vector3(-0.091, 2.037, 0.381), Vector3(-28.3, -1.7, 8.9), 1.6]],
	dente = [["hips", Vector3(-0.340, 1.263, 0.002), Vector3(-15.0, -87.1, 7.7), 1.8]],
	brasa = [["hips", Vector3(0.007, 1.341, -0.266), Vector3(16.6, 179.7, -2.2), 1.8]],
	escama = [["uarm.R", Vector3(-0.645, 2.196, -0.035), Vector3(-1.3, -1.7, 36.2), 2.3]],
	gota = [["chest", Vector3(0.022, 1.888, 0.391), Vector3(-0.8, 4.1, -6.1), 1.7]],
}


func slots() -> Dictionary:
	return WEAR_REX


func flash(v: float) -> void:
	for m in skins:
		if is_instance_valid(m):
			m.set_instance_shader_parameter("flash", v)


func smoke(_d: float) -> void:
	pass


func dive(id: String, to := "", k := 0.0) -> void:
	## Escreve a pose da queda; "to" e "k" misturam com a seguinte.
	var a := page(DIVE[id], STAND)
	scene = mix(a, page(DIVE[to], STAND), k) if to else a
	scene_k = 1.0

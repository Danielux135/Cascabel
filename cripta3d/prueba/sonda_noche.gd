extends SceneTree

## LA SONDA DE LA NOCHE. Dos partes, y las dos imprimen:
##
##   1. CASOS DIRIGIDOS: cada regla de `noche.gd` (RUMBO 3.2 y 3.3) con un caso
##      que la aísla. Imprime OK o FALLA por caso y el total. Incluye uno que
##      juega la mesa de la prueba con la campana de hoy (`campana_nueva` apagada)
##      y la de siempre (`mesa_cripta.gd`) con las mismas semillas y el mismo
##      figurante, y exige los mismos drenajes en el mismo instante: es lo que
##      garantiza que la mesa de siempre no ha cambiado.
##   2. NOCHES con el jugador automático que no apunta (el figurante de
##      `sonda_cripta.gd`, coma por coma): la mesa de la prueba con la campana
##      nueva, a paso fijo de 1/120 s, sin caza y con bolas sin fin, alimentando
##      una `noche`. Imprime cada noche y al final las cifras que se comparan con
##      la medida de `RUMBO.md`.
##
##     python cripta3d/herramientas/godot3d.py guion res://cripta3d/prueba/sonda_noche.gd --tiempo 900 --lineas 120 -- --noches=40
##     ... -- --solo-casos                 (solo la primera parte)
##     ... -- --noches=10 --desde=10       (otras semillas: mesa 7 + 100·k, figurante 11 + 100·k)
##     ... -- --k=1.6                      (cada hora cuesta esto más que la anterior)

const Noche := preload("res://cripta3d/prueba/noche.gd")
const MesaPrueba := preload("res://cripta3d/prueba/mesa_prueba.gd")
const MESA_DE_SIEMPRE := "res://cripta3d/mesa_cripta.gd"
const DT := 1.0 / 120.0
const HILOS := 5
## Una noche que llegue a esto se corta y se apunta: es un seguro, no un récord.
const TOPE_NOCHE := 3600.0
## Bolas de la comparación entre la mesa de la prueba y la de siempre.
const BOLAS_COMPARA := 20
## A los 90 s se corta la bola en la comparación, como en `sonda_cripta.gd`.
const TOPE_BOLA := 90.0

var _ok := 0
var _falla := 0

func _init() -> void:
	var noches := 40
	var desde := 0
	var k := 1.2
	var solo_casos := false
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--noches="):
			noches = maxi(int(arg.trim_prefix("--noches=")), 0)
		elif arg.begins_with("--desde="):
			desde = maxi(int(arg.trim_prefix("--desde=")), 0)
		elif arg.begins_with("--k="):
			k = float(arg.trim_prefix("--k="))
		elif arg == "--solo-casos":
			solo_casos = true
	var t0 := Time.get_ticks_msec()
	print("== LA NOCHE · casos dirigidos ==")
	_casos()
	print("CASOS: %d OK · %d FALLA (%.0f s)" % [_ok, _falla, (Time.get_ticks_msec() - t0) / 1000.0])
	if not solo_casos and noches > 0:
		_noches(noches, desde, k)
	print("FIN en %.0f s" % ((Time.get_ticks_msec() - t0) / 1000.0))
	quit()

# ======================================================================= casos

func _comprobar(nombre: String, bien: bool, detalle: String = "") -> void:
	if bien:
		_ok += 1
		print("  OK     ", nombre)
	else:
		_falla += 1
		print("  FALLA  ", nombre, ("   → " + detalle) if detalle != "" else "")

func _cerca(a: float, b: float, tol: float = 1e-6) -> bool:
	return absf(a - b) <= tol

## Una noche nueva con la vela encendida, fuera del saque.
func _encendida() -> Noche:
	var n: Noche = Noche.new()
	n.reiniciar()
	n.encendida = true
	n.poner_en_saque(false)
	return n

## La deja ARMADA por el raíl «orbita» (suma sus 1.500 al completarlo).
func _armar(n: Noche) -> void:
	n.entra_rail("orbita", n.carga_entradas)
	n.completa_rail("orbita")

func _casos() -> void:
	# --- el saque no carga
	var n: Noche = Noche.new()
	n.entra_rail("lanzadera", 5.0)
	n.completa_rail("lanzadera")
	_comprobar("el saque (CAMPANARIO) ni carga ni arma ni paga",
		n.carga == 0.0 and n.llena_por == "" and not n.armada and n.repique == 0.0,
		"carga %s llena_por «%s» repique %s" % [n.carga, n.llena_por, n.repique])

	# --- la carga es ratio2 / carga_entradas
	n = Noche.new()
	n.entra_rail("cometa", 1.05)
	_comprobar("una entrada carga ratio² / 2,1", _cerca(n.carga, 0.5) and n.llena_por == "",
		"carga %s" % n.carga)
	n.entra_rail("cometa", 1.05)
	_comprobar("la que llega a 1 deja la campana «llena por» ese raíl",
		_cerca(n.carga, 1.0) and n.llena_por == "cometa" and n.estado_campana() == "LLENA",
		"carga %s llena_por «%s» estado %s" % [n.carga, n.llena_por, n.estado_campana()])
	n.entra_rail("orbita", 3.0)
	_comprobar("llena, otra entrada no cambia quién la llenó",
		n.llena_por == "cometa" and _cerca(n.carga, 1.0), "llena_por «%s»" % n.llena_por)

	# --- llena → arma al completar ESE raíl, y esa salida no toca
	n = Noche.new()
	var tocadas := [0]
	n.campana_tocada.connect(func(_r: String, _s: float, _g: float) -> void: tocadas[0] += 1)
	n.entra_rail("orbita", 2.1)
	n.completa_rail("cometa")
	var arm_otro: bool = n.armada
	n.completa_rail("orbita")
	_comprobar("llena por la GALERÍA: completar el TOBOGÁN no la arma",
		not arm_otro, "armada %s" % arm_otro)
	_comprobar("llena por la GALERÍA: completarla la ARMA, y esa salida no toca",
		n.armada and n.llena_por == "" and n.toques == 0 and tocadas[0] == 0
		and n.estado_campana() == "ARMADA",
		"armada %s toques %d estado %s" % [n.armada, n.toques, n.estado_campana()])
	_comprobar("los puntos de los raíles se suman igual (1.200 + 1.500)",
		_cerca(n.repique, 2700.0), "repique %s" % n.repique)

	# --- fallar el raíl que la llenó la deja llena; la arma el siguiente
	n = Noche.new()
	n.entra_rail("estacion", 2.5)
	n.falla_rail("cometa")
	var sigue := n.llena_por
	n.falla_rail("estacion")
	_comprobar("fallar OTRO raíl no la suelta", sigue == "estacion", "llena_por «%s»" % sigue)
	_comprobar("fallar el que la llenó: llena (carga 1) y sin raíl",
		n.llena_por == "" and _cerca(n.carga, 1.0) and not n.armada
		and n.estado_campana() == "LLENA", "llena_por «%s» carga %s" % [n.llena_por, n.carga])
	n.completa_rail("gusano")
	var arm_sin_entrar: bool = n.armada
	n.entra_rail("gusano", 0.01)
	var llena_ahora := n.llena_por
	n.completa_rail("gusano")
	_comprobar("llena sin raíl: completar uno en el que no se ha entrado no la arma",
		not arm_sin_entrar, "armada %s" % arm_sin_entrar)
	_comprobar("llena sin raíl: el siguiente en que se entra la «llena», y al completarlo se arma",
		llena_ahora == "gusano" and n.armada and n.toques == 0,
		"llena_por «%s» armada %s" % [llena_ahora, n.armada])

	# --- la ESCALERA carga y arma, pero no toca; el CAMPANARIO tampoco toca
	n = Noche.new()
	n.entra_rail("bajada", 2.1)
	n.completa_rail("bajada")
	_comprobar("la ESCALERA carga y arma", n.armada and n.repique == 0.0,
		"armada %s repique %s" % [n.armada, n.repique])
	n.completa_rail("bajada")
	n.completa_rail("lanzadera")
	_comprobar("armada + ESCALERA o CAMPANARIO: no toca", n.armada and n.toques == 0,
		"armada %s toques %d" % [n.armada, n.toques])

	# --- armada + uno de los cuatro: toca y suelta TODO, también los puntos de ese raíl
	n = Noche.new()
	n.poner_en_saque(false)
	var toque := {"rail": "", "soltado": -1.0, "segundos": -1.0}
	n.campana_tocada.connect(func(r: String, s: float, g: float) -> void:
		toque["rail"] = r
		toque["soltado"] = s
		toque["segundos"] = g)
	_armar(n)                     # +1.500
	n.golpe("bumper")             # +100
	n.completa_rail("gusano")     # +800 y toca
	_comprobar("armada + CATACUMBA: toca y suelta 1.500 + 100 + 800 = 2.400",
		_cerca(float(toque["soltado"]), 2400.0) and toque["rail"] == "gusano"
		and n.repique == 0.0 and n.toques == 1 and not n.armada and n.carga == 0.0
		and _cerca(n.sonando, 4.0) and n.estado_campana() == "SONANDO",
		"toque %s repique %s" % [toque, n.repique])
	_comprobar("el toque enciende la vela y le da 2.400 / 250 = 9,6 s",
		n.encendida and _cerca(n.vela, 179.6) and _cerca(float(toque["segundos"]), 9.6)
		and _cerca(n.animas, 9.6), "vela %s animas %s" % [n.vela, n.animas])
	for rail: String in ["orbita", "cometa", "estacion"]:
		var m: Noche = Noche.new()
		_armar(m)
		m.completa_rail(rail)
		_comprobar("armada + %s: toca" % rail, m.toques == 1 and not m.armada)

	# --- lo que suma cada golpe
	n = Noche.new()
	var sumas: Array = []
	for tipo: String in ["bumper", "sling", "diana", "banco", "torno", "poste"]:
		sumas.append(n.golpe(tipo))
	_comprobar("golpes: brasero 100, sling 30, diana 250, banco 2.500, torno 80, poste 0",
		sumas == [100.0, 30.0, 250.0, 2500.0, 80.0, 0.0] and _cerca(n.repique, 2960.0),
		"sumas %s" % [sumas])

	# --- el SARCÓFAGO: 5.000, 2.500, 1.250 y vuelve a 5.000 tras un toque
	n = Noche.new()
	var s1: float = n.golpe("sarcofago")
	var s2: float = n.golpe("sarcofago")
	n.drena()
	var s3: float = n.golpe("sarcofago")
	_armar(n)
	n.completa_rail("cometa")
	var s4: float = n.golpe("sarcofago")
	_comprobar("SARCÓFAGO 5.000 · 2.500 · (drenar no lo reinicia) 1.250 · tras un toque 5.000",
		s1 == 5000.0 and s2 == 2500.0 and s3 == 1250.0 and s4 == 5000.0,
		"%s %s %s %s" % [s1, s2, s3, s4])

	# --- drenar derrama la mitad, no desarma, y corta el «sonando»
	n = Noche.new()
	var perdidos: Array = []
	n.derramado.connect(func(p: float) -> void: perdidos.append(p))
	_armar(n)                     # 1.500
	n.golpe("bumper")             # 1.600
	n.drena()
	_comprobar("drenar derrama la mitad (1.600 → 800) y no desarma",
		_cerca(n.repique, 800.0) and _cerca(n.repique_derramado, 800.0) and n.armada
		and perdidos.size() == 1 and _cerca(float(perdidos[0]), 800.0) and n.drenajes == 1,
		"repique %s armada %s perdidos %s" % [n.repique, n.armada, perdidos])
	n.completa_rail("estacion")   # toca: sonando 4
	n.drena()
	_comprobar("drenar corta el «sonando»", n.sonando == 0.0 and n.estado_campana() == "CARGANDO",
		"sonando %s" % n.sonando)
	n.entra_rail("cometa", 2.2)
	n.drena()
	_comprobar("drenar suelta el raíl que la llenó (queda llena, sin raíl)",
		n.llena_por == "" and _cerca(n.carga, 1.0), "llena_por «%s»" % n.llena_por)

	# --- mientras suena no carga
	n = Noche.new()
	_armar(n)
	n.completa_rail("orbita")     # toca
	n.entra_rail("cometa", 2.1)
	var carga_sonando: float = n.carga
	n.avanzar(3.9)
	n.entra_rail("cometa", 2.1)
	var carga_39: float = n.carga
	n.avanzar(0.2)
	n.entra_rail("cometa", 1.05)
	_comprobar("mientras suena (4 s) no carga; después sí",
		carga_sonando == 0.0 and carga_39 == 0.0 and _cerca(n.carga, 0.5),
		"%s %s %s" % [carga_sonando, carga_39, n.carga])
	n = Noche.new()
	_armar(n)
	n.entra_rail("cometa", 2.1)
	_comprobar("armada no carga", n.carga == 1.0 and n.llena_por == "", "llena_por «%s»" % n.llena_por)

	# --- un toque que cruza de hora paga el resto al precio nuevo (a mano)
	# vela 100, ánimas 170 de 180 en la hora 1 (precio 250). Repique: SARCÓFAGO
	# 5.000 + GALERÍA 1.500 + CATACUMBA 800 = 7.300. Faltan 10 s · 250 = 2.500
	# para cumplir la hora: vela +10 +20 de regalo; quedan 4.800 al precio de la
	# hora 2, 250 · 1,2 = 300 → 16 s. Vela 100 + 10 + 20 + 16 = 146; ánimas 16.
	n = _encendida()
	n.vela = 100.0
	n.animas = 170.0
	var horas: Array = []
	n.hora_cumplida.connect(func(h: int) -> void: horas.append(h))
	n.golpe("sarcofago")
	_armar(n)
	var vale: float = n.segundos_de(n.repique + 800.0)
	n.completa_rail("gusano")
	_comprobar("segundos_de(7.300) antes del toque = 10 + 20 + 16 = 46", _cerca(vale, 46.0),
		"%s" % vale)
	_comprobar("el toque que cruza la hora 1: vela 146, ánimas 16, hora 2, precio 300",
		_cerca(n.vela, 146.0) and _cerca(n.animas, 16.0) and n.hora == 2
		and n.horas_cumplidas == 1 and _cerca(n.precio, 300.0) and horas == [1]
		and n.instantes_hora.size() == 1,
		"vela %s animas %s hora %d precio %s" % [n.vela, n.animas, n.hora, n.precio])

	# --- el tope de 200, al final del toque; las ánimas siguen contando
	n = _encendida()
	n.vela = 190.0
	n.golpe("sarcofago")
	_armar(n)
	var dio := [0.0]
	n.campana_tocada.connect(func(_r: String, _s: float, g: float) -> void: dio[0] = g)
	n.completa_rail("gusano")     # 7.300 / 250 = 29,2 s
	_comprobar("tope de 200: vela 200, ánimas 29,2 (lo que rebosa cuenta para la hora), da 10 s",
		_cerca(n.vela, 200.0) and _cerca(n.animas, 29.2) and _cerca(float(dio[0]), 10.0),
		"vela %s animas %s dio %s" % [n.vela, n.animas, dio[0]])
	n = _encendida()
	n.vela = 195.0
	n.animas = 175.0
	n.golpe("sarcofago")
	_armar(n)
	n.completa_rail("gusano")     # 5 s a 250 = 1.250, +20; 6.050 / 300 = 20,1667
	_comprobar("el tope va al final y no en cada vuelta (195 + 5 + 20 + 20,17 → 200)",
		_cerca(n.vela, 200.0) and n.horas_cumplidas == 1 and _cerca(n.animas, 6050.0 / 300.0),
		"vela %s animas %s" % [n.vela, n.animas])

	# --- la vela no arde en el saque ni apagada
	n = Noche.new()
	n.poner_en_saque(false)
	n.avanzar(10.0)
	_comprobar("apagada no arde", n.vela == 170.0 and not n.encendida, "vela %s" % n.vela)
	n = _encendida()
	n.saque()
	n.avanzar(10.0)
	var en_saque: float = n.vela
	n.poner_en_saque(false)
	n.avanzar(10.0)
	_comprobar("en el saque no arde; fuera, un segundo cada segundo",
		en_saque == 170.0 and _cerca(n.vela, 160.0) and _cerca(n.reloj, 20.0)
		and _cerca(n.reloj_juego, 10.0), "en saque %s fuera %s" % [en_saque, n.vela])

	# --- se enciende sola a los 30 s de juego fuera del saque
	n = Noche.new()
	var luces := [0]
	n.vela_encendida.connect(func() -> void: luces[0] += 1)
	n.avanzar(100.0)              # en el saque: no cuenta
	n.poner_en_saque(false)
	n.avanzar(29.9)
	var antes_30: bool = n.encendida
	n.avanzar(0.2)
	_comprobar("se enciende sola a los 30 s de juego (no cuenta el saque) y arde solo lo que sobra",
		not antes_30 and n.encendida and luces[0] == 1 and _cerca(n.vela, 169.9, 1e-6),
		"antes %s ahora %s vela %s" % [antes_30, n.encendida, n.vela])

	# --- drenar apagada no quita; encendida quita 8
	n = Noche.new()
	n.drena()
	var apagada_dren: float = n.vela
	n = _encendida()
	var golpes_vela: Array = []
	n.vela_golpe.connect(func(c: float) -> void: golpes_vela.append(c))
	n.drena()
	_comprobar("drenar apagada no quita; encendida quita 8",
		apagada_dren == 170.0 and _cerca(n.vela, 162.0) and golpes_vela == [-8.0],
		"%s %s %s" % [apagada_dren, n.vela, golpes_vela])

	# --- se apaga y termina
	n = _encendida()
	var apagones := [0]
	n.vela_apagada.connect(func() -> void: apagones[0] += 1)
	n.vela = 10.0
	n.drena()
	n.avanzar(1.9)
	var viva: bool = not n.terminada
	n.avanzar(0.2)
	n.avanzar(5.0)
	var tras: Array = [n.golpe("banco"), n.repique, n.toques]
	n.entra_rail("orbita", 5.0)
	n.drena()
	_comprobar("arde hasta 0: se apaga una vez, termina y ya no cambia nada",
		viva and n.terminada and n.vela == 0.0 and apagones[0] == 1 and tras == [0.0, 0.0, 0]
		and n.carga == 0.0 and n.drenajes == 1,
		"viva %s terminada %s vela %s apagones %d tras %s" % [viva, n.terminada, n.vela,
		apagones[0], tras])
	n = _encendida()
	n.vela = 5.0
	n.drena()
	_comprobar("un drenaje que la deja a 0 o menos la apaga", n.terminada and n.vela == 0.0,
		"vela %s" % n.vela)

	# --- el alba en la hora 4
	# 100 bancos (250.000) + GALERÍA 1.500 + CATACUMBA 800 = 252.300. Las cuatro
	# horas piden 180 · (250 + 300 + 360 + 432) = 241.560; sobran 10.740 al precio
	# de la hora 5 (518,4) → 20,7176 ánimas.
	n = _encendida()
	var albas := [0]
	n.amanece.connect(func() -> void: albas[0] += 1)
	for _i in 100:
		n.golpe("banco")
	_armar(n)
	n.completa_rail("gusano")
	_comprobar("un toque de 252.300 cumple cuatro horas: ALBA (una vez), hora 5, el resto a 518,4",
		n.alba and albas[0] == 1 and n.horas_cumplidas == 4 and n.hora == 5
		and _cerca(n.animas, 10740.0 / 518.4, 1e-6) and _cerca(n.vela, 200.0),
		"alba %s horas %d animas %s" % [n.alba, n.horas_cumplidas, n.animas])
	n = _encendida()
	var horas3 := 0
	for _h in 3:
		for _i in 30:
			n.golpe("banco")
		_armar(n)
		n.completa_rail("gusano")
		n.avanzar(5.0)
		horas3 = n.horas_cumplidas
	_comprobar("con tres horas no hay alba", not n.alba and horas3 <= 3, "horas %d" % horas3)

	# --- sin vela: solo campana y repique
	n = Noche.new()
	n.con_vela = false
	n.reiniciar()
	n.poner_en_saque(false)
	n.avanzar(100.0)
	_armar(n)
	n.completa_rail("cometa")
	n.drena()
	_comprobar("con_vela = false: toca y derrama, pero la vela ni se enciende ni cambia",
		n.toques == 1 and not n.encendida and n.vela == 170.0 and not n.terminada
		and n.horas_cumplidas == 0, "vela %s encendida %s" % [n.vela, n.encendida])

	# --- reiniciar con los números puestos
	n = Noche.new()
	n.vela_inicial = 250.0
	n.precio_hora_1 = 100.0
	n.golpe("banco")
	n.reiniciar()
	_comprobar("reiniciar: vela al tope (250 → 200), precio 100, todo a cero, en el saque",
		n.vela == 200.0 and n.precio == 100.0 and n.repique == 0.0 and n.en_saque
		and n.repique_sumado == 0.0, "vela %s precio %s" % [n.vela, n.precio])

	# --- la señal de la campana dice «llena» solo a tope y sin armar
	n = Noche.new()
	var avisos: Array = []
	n.campana_cambiada.connect(func(c: float, l: bool, a: bool) -> void: avisos.append([c, l, a]))
	n.entra_rail("orbita", 2.1)
	n.completa_rail("orbita")
	_comprobar("campana_cambiada: llena y luego armada (y ya no «llena»)",
		avisos.size() == 2 and avisos[0] == [1.0, true, false] and avisos[1] == [1.0, false, true],
		"%s" % [avisos])

	# --- el resumen
	var r: Dictionary = n.resumen()
	var claves_ok := true
	for clave: String in ["toques", "repique_sumado", "repique_soltado", "repique_derramado",
			"mayor_toque", "drenajes", "instantes_toque", "instantes_hora", "reloj",
			"reloj_juego", "horas_cumplidas", "alba", "vela"]:
		claves_ok = claves_ok and r.has(clave)
	_comprobar("resumen() trae los acumulados y los relojes", claves_ok, "%s" % [r.keys()])

	# --- la mesa de siempre no ha cambiado
	_comparar_mesas()

# ------------------------------------------- la mesa de la prueba = la de siempre

func _comparar_mesas() -> void:
	var de_siempre := load(MESA_DE_SIEMPRE) as GDScript
	var semillas_ok := true
	var detalle := ""
	for k in 2:
		var a: Array = _drenajes_figurante(de_siempre, k, false)
		var b: Array = _drenajes_figurante(MesaPrueba, k, false)
		var iguales := a == b
		print("    semillas %d/%d: %d bolas, la de siempre %.4f s y la de la prueba %.4f s en total · %s" % [
			7 + 100 * k, 11 + 100 * k, a.size(), _suma_t(a), _suma_t(b),
			"IGUALES" if iguales else "DISTINTAS"])
		if not iguales:
			semillas_ok = false
			for i in mini(a.size(), b.size()):
				if a[i] != b[i]:
					detalle = "bola %d: %s contra %s" % [i, a[i], b[i]]
					break
	_comprobar("con campana_nueva = false la mesa de la prueba da la MISMA partida que mesa_cripta.gd (%d bolas, dos pares de semillas: instante y sitio de cada drenaje)" % BOLAS_COMPARA,
		semillas_ok, detalle)

func _suma_t(lista: Array) -> float:
	var s := 0.0
	for x: Array in lista:
		s += float(x[0])
	return s

## El bucle de `sonda_cripta.gd`, coma por coma, para BOLAS_COMPARA bolas.
## Devuelve, por bola, [instante del drenaje (reloj de la serie), x, y, carga de la
## campana de hoy al drenar].
func _drenajes_figurante(guion: GDScript, k: int, campana_nueva: bool) -> Array:
	var mesa: Mesa = guion.new()
	if campana_nueva:
		mesa.set("campana_nueva", true)
	mesa.rng.seed = 7 + 100 * k
	var rng := RandomNumberGenerator.new()
	rng.seed = 11 + 100 * k
	var reloj := [0.0]
	var drenada := [false]
	var salida: Array = []
	mesa.bola_drenada.connect(func() -> void:
		drenada[0] = true
		salida.append([reloj[0], mesa.bolas[0].pos.x, mesa.bolas[0].pos.y, mesa.carga]))
	var dt := DT
	for _n in BOLAS_COMPARA:
		mesa.nueva_bola()
		mesa.reiniciar_targets()
		drenada[0] = false
		var t := 0.0
		var carga := 0.0
		var pulso_i := 0.0
		var pulso_d := 0.0
		var descanso_i := 0.0
		var descanso_d := 0.0
		while not drenada[0] and t < TOPE_BOLA:
			var b: Bola = mesa.bolas[0]
			var lanzar := false
			if b.en_carril and b.libre():
				carga += dt
				lanzar = carga < 1.0
				if carga > 1.2:
					carga = 0.0
			else:
				carga = 0.0
			if lanzar:
				mesa.cargar_lanzador(dt)
			elif mesa.cargando:
				mesa.soltar_lanzador()
			pulso_i = maxf(pulso_i - dt, 0.0)
			pulso_d = maxf(pulso_d - dt, 0.0)
			descanso_i = maxf(descanso_i - dt, 0.0)
			descanso_d = maxf(descanso_d - dt, 0.0)
			if b.libre() and b.vel.y > -20.0:
				for k2 in mesa.flippers.size():
					var f: Flipper = mesa.flippers[k2]
					if not f.en_capa(b.capa):
						continue
					var d := b.pos - f.eje
					var lado: int = mesa.get("lado_pala")[k2]
					var ocupada := (pulso_i > 0.0 or descanso_i > 0.0) if lado < 0 \
						else (pulso_d > 0.0 or descanso_d > 0.0)
					if ocupada:
						continue
					if absf(d.y + 12.0) < 18.0 and d.x * float(-lado) > f.longitud * 0.25 \
							and absf(d.x) < f.longitud + 8.0 \
							and rng.randf() < 0.5:
						var pulso := rng.randf_range(0.08, 0.2)
						if lado < 0:
							pulso_i = pulso
							descanso_i = pulso + 0.35
						else:
							pulso_d = pulso
							descanso_d = pulso + 0.35
			for k2 in mesa.flippers.size():
				var lado: int = mesa.get("lado_pala")[k2]
				mesa.flippers[k2].pulsado = (pulso_i if lado < 0 else pulso_d) > 0.0
			mesa.avanzar(dt)
			t += dt
			reloj[0] += dt
		if not drenada[0]:
			salida.append([reloj[0], -1.0, -1.0, -1.0])
	return salida

# ====================================================================== noches

func _noches(cuantas: int, desde: int, k: float) -> void:
	print("== NOCHES con el jugador automático que no apunta · %d noches desde la %d · cada hora ×%s · tope %d min ==" % [
		cuantas, desde, str(k), int(TOPE_NOCHE / 60.0)])
	var t0 := Time.get_ticks_msec()
	var res: Array = []
	var i := 0
	while i < cuantas:
		var hilos: Array[Thread] = []
		for j in mini(HILOS, cuantas - i):
			var hilo := Thread.new()
			hilo.start(_una_noche.bind(desde + i + j, k))
			hilos.append(hilo)
		for hilo in hilos:
			var r: Dictionary = hilo.wait_to_finish()
			res.append(r)
			print("  noche %2d (semillas %d/%d): %5.2f min · %d horas%s · %3d toques · %3d bolas perdidas · soltado %7.0f · derramado %6.0f · en el saque %4.1f %%%s" % [
				int(r["k"]), 7 + 100 * int(r["k"]), 11 + 100 * int(r["k"]),
				float(r["dur"]) / 60.0, int(r["horas"]), " · ALBA" if bool(r["alba"]) else "",
				int(r["toques"]), int(r["drenajes"]), float(r["soltado"]), float(r["derramado"]),
				100.0 * (1.0 - float(r["reloj_juego"]) / maxf(float(r["dur"]), 0.001)),
				" · CORTADA AL TOPE" if bool(r["tope"]) else ""])
		i += hilos.size()
	print("  (%.0f s)" % ((Time.get_ticks_msec() - t0) / 1000.0))
	_resumen_noches(res)

func _una_noche(k: int, subida: float) -> Dictionary:
	var mesa: MesaPrueba = MesaPrueba.new()
	mesa.campana_nueva = true
	mesa.rng.seed = 7 + 100 * k
	var rng := RandomNumberGenerator.new()
	rng.seed = 11 + 100 * k
	var noche: Noche = Noche.new()
	noche.subida_precio = subida
	noche.reiniciar()
	var nombres: Array[String] = []
	for r in mesa.rampas:
		nombres.append(r.nombre)
	var st := {"drenada": false}

	# --- la mesa le cuenta a la noche
	mesa.rail_entrado.connect(func(i: int, ratio2: float) -> void:
		noche.entra_rail(nombres[i], ratio2))
	mesa.rampa_salida.connect(func(_p: Vector2, i: int) -> void: noche.completa_rail(nombres[i]))
	mesa.rampa_fallada.connect(func(_p: Vector2, i: int, _r: float) -> void: noche.falla_rail(nombres[i]))
	mesa.rampa_devuelta.connect(func(_p: Vector2, i: int) -> void: noche.falla_rail(nombres[i]))
	mesa.bumper_golpeado.connect(func(_p: Vector2, _f: float) -> void: noche.golpe("bumper"))
	mesa.slingshot_golpeado.connect(func(_p: Vector2, _f: float) -> void: noche.golpe("sling"))
	mesa.target_abatido.connect(func(_p: Vector2, _b: int) -> void: noche.golpe("diana"))
	mesa.banco_completado.connect(func(_p: Vector2, _b: int) -> void: noche.golpe("banco"))
	mesa.girador_girado.connect(func(_p: Vector2, _i: int, _f: float) -> void: noche.golpe("torno"))
	mesa.platillo_capturado.connect(func(_p: Vector2, _i: int) -> void: noche.golpe("sarcofago"))
	mesa.bola_drenada.connect(func() -> void:
		noche.drena()
		st["drenada"] = true)
	# --- y la noche le escribe a la mesa la campana que se ve, como hará la escena
	# (en CRIPTA `descarga_factor_salida` es 1: no cambia ni un rebote)
	noche.campana_cambiada.connect(func(c: float, _l: bool, a: bool) -> void:
		mesa.carga = c
		mesa.descarga_armada = a
		mesa.carga_cambiada.emit(c, a))
	noche.campana_tocada.connect(func(_r: String, _s: float, _g: float) -> void:
		mesa.descarga_restante = mesa.p.descarga_tiempo
		mesa.descarga_empezada.emit(mesa.bolas[0].pos, mesa.descarga_restante))

	var dt := DT
	var t := 0.0
	var carga := 0.0
	var pulso_i := 0.0
	var pulso_d := 0.0
	var descanso_i := 0.0
	var descanso_d := 0.0
	mesa.nueva_bola()
	mesa.reiniciar_targets()
	noche.saque()
	while not noche.terminada and t < TOPE_NOCHE:
		# Como `cripta_3d.gd`: la bola perdida se repone al tic siguiente.
		if st["drenada"]:
			st["drenada"] = false
			mesa.nueva_bola()
			noche.saque()
		var b: Bola = mesa.bolas[0]
		var lanzar := false
		if b.en_carril and b.libre():
			carga += dt
			lanzar = carga < 1.0
			if carga > 1.2:
				carga = 0.0
		else:
			carga = 0.0
		if lanzar:
			mesa.cargar_lanzador(dt)
		elif mesa.cargando:
			mesa.soltar_lanzador()
		pulso_i = maxf(pulso_i - dt, 0.0)
		pulso_d = maxf(pulso_d - dt, 0.0)
		descanso_i = maxf(descanso_i - dt, 0.0)
		descanso_d = maxf(descanso_d - dt, 0.0)
		# EL FIGURANTE, coma por coma el de `sonda_cripta.gd`.
		if b.libre() and b.vel.y > -20.0:
			for k2 in mesa.flippers.size():
				var f: Flipper = mesa.flippers[k2]
				if not f.en_capa(b.capa):
					continue
				var d := b.pos - f.eje
				var lado: int = mesa.get("lado_pala")[k2]
				var ocupada := (pulso_i > 0.0 or descanso_i > 0.0) if lado < 0 \
					else (pulso_d > 0.0 or descanso_d > 0.0)
				if ocupada:
					continue
				if absf(d.y + 12.0) < 18.0 and d.x * float(-lado) > f.longitud * 0.25 \
						and absf(d.x) < f.longitud + 8.0 \
						and rng.randf() < 0.5:
					var pulso := rng.randf_range(0.08, 0.2)
					if lado < 0:
						pulso_i = pulso
						descanso_i = pulso + 0.35
					else:
						pulso_d = pulso
						descanso_d = pulso + 0.35
		for k2 in mesa.flippers.size():
			var lado: int = mesa.get("lado_pala")[k2]
			mesa.flippers[k2].pulsado = (pulso_i if lado < 0 else pulso_d) > 0.0
		mesa.avanzar(dt)
		# En el saque: la bola espera en el carril o sube por el CAMPANARIO (o se
		# acaba de perder y la siguiente aún no está servida).
		var bb: Bola = mesa.bolas[0]
		noche.poner_en_saque(not bb.viva or bb.en_carril
			or (bb.rampa >= 0 and nombres[bb.rampa] == "lanzadera"))
		noche.avanzar(dt)
		t += dt
	var r: Dictionary = noche.resumen()
	var toques: Array = r["instantes_toque"]
	var huecos: Array = []
	for j in range(1, toques.size()):
		huecos.append(float(toques[j]) - float(toques[j - 1]))
	return {"k": k, "dur": float(noche.reloj), "reloj_juego": float(noche.reloj_juego),
		"horas": int(noche.horas_cumplidas), "alba": bool(noche.alba),
		"toques": int(noche.toques), "drenajes": int(noche.drenajes),
		"soltado": float(noche.repique_soltado), "derramado": float(noche.repique_derramado),
		"sumado": float(noche.repique_sumado), "mayor": float(noche.mayor_toque),
		"huecos": huecos, "primer_toque": float(toques[0]) if not toques.is_empty() else -1.0,
		"tope": not noche.terminada}

func _resumen_noches(res: Array) -> void:
	var dur: Array = []
	var horas: Array = []
	var huecos: Array = []
	var albas := 0
	var topes := 0
	var min_total := 0.0
	var soltado := 0.0
	var derramado := 0.0
	var sumado := 0.0
	var drenajes := 0
	var toques := 0
	var mayores: Array = []
	for r: Dictionary in res:
		var m := float(r["dur"]) / 60.0
		dur.append(m)
		horas.append(int(r["horas"]))
		huecos.append_array(r["huecos"])
		albas += 1 if bool(r["alba"]) else 0
		topes += 1 if bool(r["tope"]) else 0
		min_total += m
		soltado += float(r["soltado"])
		derramado += float(r["derramado"])
		sumado += float(r["sumado"])
		drenajes += int(r["drenajes"])
		toques += int(r["toques"])
		mayores.append(float(r["mayor"]))
	var n := res.size()
	print("== RESUMEN de %d noches ==" % n)
	print("  dura la noche (p10 · mediana · p90): %.1f · %.1f · %.1f min      [medida: 6,9 · 8,6 · 10,4]" % [
		_q(dur, 0.1), _q(dur, 0.5), _q(dur, 0.9)])
	print("  horas cumplidas (mediana · máximo): %s · %d                 [medida: 2 · 4]" % [
		_txt(_q(horas, 0.5)), int(_max(horas))])
	print("  ve el alba: %.0f %% (%d de %d)                               [medida: 2 %%]" % [
		100.0 * float(albas) / float(maxi(n, 1)), albas, n])
	print("  s entre toques (mediana · p90 · máximo): %.1f · %.1f · %.1f    [medida: un toque cada 19 s]" % [
		_q(huecos, 0.5), _q(huecos, 0.9), _max(huecos)])
	print("  toques por minuto: %.2f (un toque cada %.1f s de reloj)" % [
		float(toques) / maxf(min_total, 0.001), 60.0 * min_total / float(maxi(toques, 1))])
	print("  repique soltado por minuto: %.0f                         [medida: 19.661]" % (soltado / maxf(min_total, 0.001)))
	print("  repique derramado por minuto: %.0f · sumado por minuto: %.0f · derramado de cada 100 sumados: %.0f" % [
		derramado / maxf(min_total, 0.001), sumado / maxf(min_total, 0.001),
		100.0 * derramado / maxf(sumado, 0.001)])
	print("  bolas perdidas por minuto: %.2f" % (float(drenajes) / maxf(min_total, 0.001)))
	print("  el toque más grande de cada noche (mediana · máximo): %.0f · %.0f" % [_q(mayores, 0.5), _max(mayores)])
	print("  noches cortadas al tope de %d min: %d" % [int(TOPE_NOCHE / 60.0), topes])
	var med := _q(dur, 0.5)
	var rpm := soltado / maxf(min_total, 0.001)
	print("  DIANA: mediana %s (7-10,5 min) · repique por minuto %s (19.661 ± 15 %%)" % [
		"DENTRO" if med >= 7.0 and med <= 10.5 else "FUERA",
		"DENTRO" if absf(rpm / 19661.0 - 1.0) <= 0.15 else "FUERA (%+.0f %%)" % (100.0 * (rpm / 19661.0 - 1.0))])

# ------------------------------------------------------------------ utilidades

## Cuantil con interpolación lineal entre los dos vecinos.
func _q(lista: Array, p: float) -> float:
	if lista.is_empty():
		return 0.0
	var orden := lista.duplicate()
	orden.sort()
	var x := p * float(orden.size() - 1)
	var i := int(floor(x))
	var j := mini(i + 1, orden.size() - 1)
	return float(orden[i]) + (float(orden[j]) - float(orden[i])) * (x - float(i))

func _max(lista: Array) -> float:
	var m := 0.0
	for x in lista:
		m = maxf(m, float(x))
	return m

func _txt(x: float) -> String:
	return ("%d" % int(x)) if is_equal_approx(x, round(x)) else ("%.1f" % x)

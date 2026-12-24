extends SceneTree

## NOCHES ENTERAS DE «UNA NOCHE» CON JUGADORES AUTOMÁTICOS, sin dibujar. No es
## una prueba: no falla, imprime una línea por noche y un resumen.
##
## Cada noche es la mesa grande de verdad (`MesaGrande`, con la campana nueva
## puesta, como la pone la escena), una `ReglasNoche` con los números de
## `numeros.cfg` y el jugador automático de `cripta_3d.gd:_pilotar`, coma por
## coma, con las semillas por noche de `prueba/sonda_noche.gd` (mesa 7 + 100·k,
## jugador 11 + 100·k). Dentro de un tic, el MISMO orden que la escena
## (`cripta_3d.gd` y `prueba/prueba.gd:_physics_process`): bola nueva si se
## perdió la anterior, el jugador decide, palas y lanzador, la mesa se mueve (y
## lo que cuenta llega a las reglas, cada golpe con su pieza sacada con
## `ReglasNoche.clave_de` del mismo dato y el mismo sitio que da la escena), el
## saque, «en el saque» y la noche avanza.
##
##     python cripta3d/herramientas/godot3d.py guion res://cripta3d/una_noche/sonda_noches.gd --tiempo 900 --lineas 0 -- --noches=12
##
## OPCIONES (detrás de `--`)
##   --noches=N        cuántas noches (40)
##   --desde=K         la primera noche es la K: semillas 7 + 100·K y 11 + 100·K (0)
##   --numeros=RUTA    el fichero de números (`numeros.cfg` del repo); res:// o disco
##   --reglas-de-hoy   sin aplicar números: las reglas de la prueba (`noche.gd`)
##   --acierto=P       la probabilidad de que el jugador reaccione en cada tic con
##                     la bola a tiro de una pala. 0,5 es el de siempre; menos, más
##                     torpe. Con 0,5 la partida es la de `_pilotar` sin cambiar nada.
##   --tope=MIN        una noche que llegue a esto se corta y se dice (45)
##   --hilos=H         cuántas noches a la vez (3)
##   --datos=FICHERO   añade una línea por noche (JSON) a ese fichero, para juntar
##                     tandas lanzadas por separado
##   --resumir=F1,F2   no juega: lee esos ficheros de datos y saca el resumen de
##                     todas sus noches juntas (una noche repetida cuenta una vez)
##   --con-mejora=M    SOLO DE ESTA SONDA (no es una opción del juego ni va a
##                     numeros.cfg): con `[mejoras] encendidas = true`, la mejora M
##                     (una de `MejorasNoche.MEJORAS`) se lleva puesta desde el primer
##                     segundo de cada noche y NO hay ofertas. Sirve para medir lo que
##                     da cada mejora por separado, sin lo que cuesta coger su sitio.
##                     El resumen lo dice.
##   --vigilar-lapidas con las mejoras encendidas, en cada golpe de lápida o de fila
##                     compara la cuenta de lápidas tumbadas de las reglas con las que
##                     la mesa tiene tumbadas en ese banco, y dice los desajustes
##
## EL LIBRO: con `[libro] encendido = true` en el fichero de `--numeros=`, cada noche se
## juega con él (los jugadores no apuntan a ninguna misión: cumplen lo que cae sin querer) y
## dice qué misiones tenía a la vista, cuál cumplió y en qué segundo, hasta dónde llegó en las
## otras y la cera; y el resumen, cuántas noches cumplen cada una y la cera que da la noche
## entera contra cortarla antes. Cada noche empieza IGUAL (no se acumula de una a otra), con:
##   --misiones=RUTA   otra lista de misiones (`misiones.cfg` del repo)
##   --cumplidas=A+B   esas misiones ya cumplidas, con sus mejoras abiertas
##   --faciles=A+B     esas, en su versión fácil (con `facil_tras` a 1 o más)
## Se cobra UNA por noche, y cobrada una las demás se paran: para saber cuántas noches cumplen
## UNA misión, `a_la_vista = 1` y las otras en `--cumplidas=`.
##
## LAS MEJORAS: con `[mejoras] encendidas = true` en el fichero de `--numeros=`, cada
## noche apunta además cuándo se abrió la primera oferta y qué mejoras se cogieron, en
## qué sitio y cuándo, y el resumen dice quién se lleva la primera, cuándo y cuántas
## noches la cogen antes de 2 minutos. Para medir una mejora sola, las líneas
## `braseros`, `lapidas`, `vela`, `cuenco`, `fuelle`, `pabilo` y `tres_golpes` de ese
## fichero. Con el pabilo cogido, la noche dice además cuántos segundos guardó la vela y
## cuántas entradas cortó el tope (tienen que ser 0). Los jugadores NO apuntan a lo
## encendido: lo que se coge es lo que cae sin querer. Con ellas apagadas, las líneas
## de cada noche y el resumen son los de siempre.
##
## LO DEL 23-DIC, solo encendido (con `[libro] despertares = true` o `[sala] subir_vale` de más de
## 1; con las dos líneas apagadas, cada noche sale byte a byte como siempre). Tiempos en s de reloj:
##   "despertares"  (con `despertares`) `despiertos`, qué está despierto; y `actua`, una lista
##                  [segundo, cual, entraron, valia, horas cumplidas ya] por aviso. «regalo»: los
##                  s de vela de más de esa hora, los que entran y los que valía (desde el 24-dic
##                  la vela crece y son los mismos; en lo medido antes, no). Dos horas en una sola
##                  campanada son UN aviso de 20 s, que el resumen cuenta en la segunda de las dos.
##                  «doble»: repique
##   "primera"      la primera campanada: `t`, `repique` que entregó (con lo doblado dentro),
##                  `doble` y `de_mas`, lo que puso el doble. Sin campanadas no está
##   "subidas"      (con `subir_vale` > 1) `veces`, cada una [segundo en que se enciende, s
##                  encendido, repique de más por el multiplicador]; `entradas` a la
##                  ESCALINATA, `completas`, y `fallos`, cada uno [entra, vuelve a la mesa, se
##                  pierde esa bola] (−1 si no llega a pasar). El resumen compara los fallos
##                  que acaban en bola perdida con perderla en un momento cualquiera EN LA NAVE,
##                  que es adonde vuelve la bola: en el ÁBSIDE no se pierde ninguna. Es «como
##                  mucho»: cuenta 4 s por bola perdida, y hay bolas que duran menos. Con quien
##                  pierde una cada pocos segundos, sale bastante más de lo que es
## `despertares = true` con `cera_prestada = 0` no despierta nada: es la partida de antes, coma por
## coma, pero con su primera campanada apuntada. Sirve de base para compararla.
##
## Las medidas largas se parten en tandas con `--desde`/`--noches` y `--datos` al
## mismo fichero, y al final `--resumir`: así ninguna tanda tiene el candado de
## Godot mucho rato.

const MesaGrande := preload("res://cripta3d/grande/mesa_grande.gd")
const ReglasNoche := preload("res://cripta3d/una_noche/reglas_noche.gd")
const Numeros := preload("res://cripta3d/una_noche/numeros.gd")
const MejorasNoche := preload("res://cripta3d/una_noche/mejoras_noche.gd")

## El tic de la escena (`physics_ticks_per_second` = 120).
const DT := 1.0 / 120.0
const TOPE_MIN := 45.0
const HILOS := 3

## Los objetivos del apartado 8 del contrato.
const OBJ_ALBA_MAX := 20.0          # % de noches que ven el alba, como mucho (jugador de siempre)
const OBJ_NOCHE_MAX_MIN := 40.0     # ninguna noche pasa de esto (jugador de siempre)
const OBJ_TOQUE := [15.0, 30.0]     # un toque cada tantos s (jugador de siempre)
const OBJ_DURA := [5.0, 9.0]        # mediana de la noche, min (torpe y bolas de Daniel)
const OBJ_HORA1_MIN := 60.0         # % que cumple la hora 1, como poco (torpe y bolas de Daniel)
const OBJ_MISMO_MAX := 25.0         # % de toques dados por el raíl que la armó, como mucho
const OBJ_RAIL_MAX := 40.0          # % de los toques de un solo raíl, como mucho
## Los minutos a los que el resumen corta la noche para contar la cera (con el libro).
const CORTES_CERA := [2.0, 3.0, 5.0, 8.0]
## Los s, desde que la bola vuelve a la mesa, en que perderla se le apunta a la ESCALINATA fallada.
const TRAS_FALLAR := 4.0

func _init() -> void:
	var noches := 40
	var desde := 0
	var ruta := Numeros.RUTA_POR_DEFECTO
	var de_hoy := false
	var acierto := 0.5
	var tope_min := TOPE_MIN
	var hilos := HILOS
	var datos := ""
	var resumir := ""
	var con_mejora := ""
	var vigilar := false
	var misiones := ReglasNoche.LibroNoche.RUTA_POR_DEFECTO
	var cumplidas := PackedStringArray()
	var faciles := PackedStringArray()
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--noches="):
			noches = maxi(int(arg.trim_prefix("--noches=")), 0)
		elif arg.begins_with("--desde="):
			desde = maxi(int(arg.trim_prefix("--desde=")), 0)
		elif arg.begins_with("--numeros="):
			ruta = arg.trim_prefix("--numeros=")
		elif arg == "--reglas-de-hoy":
			de_hoy = true
		elif arg.begins_with("--acierto="):
			acierto = clampf(float(arg.trim_prefix("--acierto=")), 0.0, 1.0)
		elif arg.begins_with("--tope="):
			tope_min = maxf(float(arg.trim_prefix("--tope=")), 0.1)
		elif arg.begins_with("--hilos="):
			hilos = clampi(int(arg.trim_prefix("--hilos=")), 1, 8)
		elif arg.begins_with("--datos="):
			datos = arg.trim_prefix("--datos=")
		elif arg.begins_with("--resumir="):
			resumir = arg.trim_prefix("--resumir=")
		elif arg.begins_with("--con-mejora="):
			con_mejora = arg.trim_prefix("--con-mejora=")
		elif arg == "--vigilar-lapidas":
			vigilar = true
		elif arg.begins_with("--misiones="):
			misiones = arg.trim_prefix("--misiones=")
		elif arg.begins_with("--cumplidas="):
			cumplidas = arg.trim_prefix("--cumplidas=").split("+", false)
		elif arg.begins_with("--faciles="):
			faciles = arg.trim_prefix("--faciles=").split("+", false)

	if resumir != "":
		var juntas := leer_datos(resumir)
		print("== RESUMEN de lo apuntado en %s ==" % resumir)
		for linea in resumen(juntas):
			print(linea)
		quit()
		return

	var n: Numeros = null
	var que := "las reglas de la prueba (sin números)"
	if not de_hoy:
		n = Numeros.new()
		if not n.leer(ruta):
			print("NO SE PUEDEN LEER LOS NÚMEROS: ", n.error)
			quit()
			return
		que = "números %s · huella %s" % [ruta, n.huella()]
	var encendidas := n != null and bool(n.dame("mejoras", "encendidas", false))
	if con_mejora != "" and (not encendidas or not (con_mejora in MejorasNoche.MEJORAS)):
		print("NO SE PUEDE: --con-mejora=%s pide `[mejoras] encendidas = true` en los números y una de %s" % [
			con_mejora, ", ".join(PackedStringArray(MejorasNoche.MEJORAS))])
		quit()
		return
	if vigilar and not encendidas:
		print("NO SE PUEDE: --vigilar-lapidas pide `[mejoras] encendidas = true` en los números")
		quit()
		return
	var libro := _libro_de(n, misiones, cumplidas, faciles)
	if libro.has("error"):
		print("NO SE PUEDE: ", libro["error"])
		quit()
		return
	que += str(libro.get("dice", ""))
	if con_mejora != "":
		que += " · con la mejora %s PUESTA desde el primer segundo, sin ofertas (opción de la sonda)" % con_mejora
	print("== NOCHES · %d desde la %d · %s · acierto %s · tope %s min · %d hilos ==" % [
		noches, desde, que, str(acierto), str(tope_min), hilos])
	var t0 := Time.get_ticks_msec()
	var res: Array = []
	var i := 0
	while i < noches:
		var lanzados: Array[Thread] = []
		for j in mini(hilos, noches - i):
			var hilo := Thread.new()
			hilo.start(_una_noche.bind(desde + i + j, acierto, tope_min, n, con_mejora, vigilar, libro))
			lanzados.append(hilo)
		for hilo in lanzados:
			var r: Dictionary = hilo.wait_to_finish()
			r["acierto"] = acierto
			r["huella"] = "hoy" if de_hoy else n.huella()
			r["fuente"] = "sonda"
			res.append(r)
			print(linea_noche(r))
			if datos != "":
				_apuntar_datos(datos, r)
		i += lanzados.size()
	print("  (%.0f s de cálculo)" % ((Time.get_ticks_msec() - t0) / 1000.0))
	for linea in resumen(res):
		print(linea)
	quit()

# ===================================================================== una noche

func _una_noche(k: int, acierto: float, tope_min: float, n: Numeros, con_mejora: String = "",
		vigilar: bool = false, libro: Dictionary = {}) -> Dictionary:
	var mesa: MesaGrande = MesaGrande.new()
	mesa.campana_nueva = true
	mesa.rng.seed = 7 + 100 * k
	var rng := RandomNumberGenerator.new()
	rng.seed = 11 + 100 * k
	var reglas: ReglasNoche = ReglasNoche.new()
	if libro.has("misiones"):
		reglas.ruta_misiones = libro["misiones"]
	if n != null:
		reglas.aplicar(n)
	var nombres: Array[String] = []
	for r in mesa.rampas:
		nombres.append(r.nombre)
	var st := {"pide": false}

	# --- lo que la mesa le cuenta a las reglas, como `prueba.gd:_conectar_prueba`
	# (y la pieza como la pondrá la escena de la demo en `_golpe`).
	var subidas := {}      # lo que se apunta de la ESCALINATA; vacío con `subir_vale` a 1
	var golpe := func(tipo: String, dato: Variant, donde: Vector2) -> void:
		reglas.pieza = ReglasNoche.clave_de(tipo, dato, donde)
		reglas.banco_golpe = ReglasNoche.banco_de(tipo, dato)
		var suma := reglas.golpe(tipo)
		if not subidas.is_empty() and reglas.abside_encendido and reglas.pieza in ReglasNoche.ARRIBA:
			subidas["veces"][-1][2] += suma - suma / reglas.subir_vale
		reglas.pieza = ""
		reglas.banco_golpe = -1
	mesa.bumper_golpeado.connect(func(q: Vector2, _f: float) -> void: golpe.call("bumper", "", q))
	mesa.slingshot_golpeado.connect(func(q: Vector2, _f: float) -> void: golpe.call("sling", "", q))
	mesa.target_abatido.connect(func(q: Vector2, banco: int) -> void: golpe.call("diana", banco, q))
	mesa.banco_completado.connect(func(_p: Vector2, banco: int) -> void:
		golpe.call("banco", banco, Vector2.INF))
	mesa.girador_girado.connect(func(_p: Vector2, i: int, _f: float) -> void:
		golpe.call("torno", i, Vector2.INF))
	mesa.platillo_capturado.connect(func(_p: Vector2, i: int) -> void:
		golpe.call("sarcofago", i, Vector2.INF))
	mesa.rail_entrado.connect(func(i: int, ratio2: float) -> void:
		if i >= 0:
			reglas.entra_rail(nombres[i], ratio2))
	mesa.rampa_salida.connect(func(_p: Vector2, i: int) -> void:
		# (Antes de completarlo: el toque que dé puede acabar la noche y apagar el ÁBSIDE.)
		if not subidas.is_empty() and reglas.abside_encendido and nombres[i] == "altar":
			subidas["veces"][-1][2] += float(reglas.pagan.get("altar", 0.0)) * (reglas.subir_vale - 1.0)
		reglas.completa_rail(nombres[i]))
	mesa.rampa_fallada.connect(func(_p: Vector2, i: int, _r: float) -> void: reglas.falla_rail(nombres[i]))
	mesa.rampa_devuelta.connect(func(_p: Vector2, i: int) -> void: reglas.falla_rail(nombres[i]))
	mesa.bola_drenada.connect(func() -> void:
		st["pide"] = true
		reglas.drena())
	# La pala (como `una_noche.gd`): con mejoras corta la cuenta de braseros seguidos.
	mesa.flipper_golpeado.connect(func(_q: Vector2, _f: float) -> void: reglas.toca_pala())
	# LAS MEJORAS, solo encendidas: cuándo se abre cada oferta y qué se coge, dónde y cuándo.
	var apunte := {}
	if reglas.mejoras != null:
		apunte = {"ofertas": [], "mejoras": []}
		reglas.mejoras.mejora_actua.connect(func(m: String, cuanto: float) -> void:
			var a: Dictionary = apunte.get_or_add("actua", {})
			var s: Array = a.get_or_add(m, [0, 0.0])
			s[0] += 1
			s[1] += cuanto)
		reglas.mejoras.oferta_abierta.connect(func(_num: int) -> void:
			apunte["ofertas"].append(float(reglas.reloj)))
		reglas.mejoras.mejora_cogida.connect(func(m: String, sitio: String) -> void:
			apunte["mejoras"].append([m, sitio, float(reglas.reloj)]))
	# EL LIBRO, solo encendido: la misión cobrada y cada cera, con su segundo.
	if reglas.libro != null:
		apunte["libro"] = {"ini": str(libro.get("ini", "")), "cumplida": "", "version": "", "premio": "", "t": -1.0, "ceras": []}
		reglas.libro.mision_cumplida.connect(func(id: String, version: String, premio: String) -> void:
			(apunte["libro"] as Dictionary).merge({"cumplida": id, "version": version, "premio": premio,
				"t": float(reglas.reloj)}, true))
		reglas.libro.cera_ganada.connect(func(cuanta: int, de: String) -> void:
			apunte["libro"]["ceras"].append([float(reglas.reloj), cuanta, de]))
	# LO DEL 23-DIC, solo encendido.
	if reglas.con_despertares or reglas.subir_vale > 1.0:
		_apuntar_primera(reglas, apunte)
	if reglas.con_despertares:
		_apuntar_despertares(reglas, apunte)
	if reglas.subir_vale > 1.0:
		_apuntar_subidas(mesa, reglas, nombres, subidas)
		apunte["subidas"] = subidas
	# `--vigilar-lapidas`: después de que las reglas cuenten el golpe (se conecta
	# después), su cuenta de tumbadas contra la mesa. Tras la fila, las reglas ya están
	# a cero y la mesa la tiene entera abajo medio segundo: ahí se mira que estén a cero.
	var vig := {"mirados": 0, "mal": 0, "ej": ""}
	if vigilar and reglas.mejoras != null:
		var mirar := func(banco: int, fila: bool) -> void:
			if reglas.terminada or banco < 0 or banco >= reglas.mejoras.tumbadas.size():
				return
			var abajo := 0
			for c in mesa.bancos[banco]:
				if not c.activo:
					abajo += 1
			var quiere := 0 if fila else abajo
			vig["mirados"] += 1
			if reglas.mejoras.tumbadas[banco] != quiere:
				vig["mal"] += 1
				if vig["ej"] == "":
					vig["ej"] = "a los %.1f s, %s del banco %d: reglas %d, mesa %d abajo" % [
						reglas.reloj, "fila" if fila else "lápida", banco, reglas.mejoras.tumbadas[banco], abajo]
		mesa.target_abatido.connect(func(_q: Vector2, banco: int) -> void: mirar.call(banco, false))
		mesa.banco_completado.connect(func(_p: Vector2, banco: int) -> void: mirar.call(banco, true))
	# --- y las reglas le escriben a la mesa la campana que se ve, como
	# `prueba.gd:_reflejar_campana` y `_al_tocar`.
	var reflejar := func() -> void:
		var cambia := not is_equal_approx(mesa.carga, reglas.carga) \
			or mesa.descarga_armada != reglas.armada
		mesa.carga = reglas.carga
		mesa.descarga_armada = reglas.armada
		if cambia:
			mesa.carga_cambiada.emit(mesa.carga, mesa.descarga_armada)
	reglas.campana_cambiada.connect(func(_c: float, _ll: bool, _a: bool) -> void: reflejar.call())
	reglas.campana_tocada.connect(func(_r: String, _s: float, _g: float) -> void:
		reflejar.call()
		mesa.descarga_restante = reglas.sonando_tiempo
		mesa.descarga_empezada.emit(mesa.bola_en_peligro().pos, mesa.descarga_restante))
	# Los segundos de vela de cada toque y las horas que cumplió (un toque que cumple
	# hora no da campanada: da la hora), para el tamaño de las campanadas.
	var segundos: Array = []
	var horas_toque: Array = []
	var en_toque := [0]
	reglas.hora_cumplida.connect(func(_h: int) -> void: en_toque[0] += 1)
	reglas.campana_tocada.connect(func(_r: String, _s: float, g: float) -> void:
		segundos.append(g)
		horas_toque.append(en_toque[0])
		en_toque[0] = 0)

	# --- `prueba.gd:_preparar_mesa` y `_empezar_tramo`
	mesa.reiniciar_targets()
	mesa.reiniciar_carga()
	mesa.nueva_bola()
	reglas.reiniciar()
	reglas.empezar_con(libro.get("estado", {}))
	if con_mejora != "" and reglas.mejoras != null:
		# `--con-mejora`: la lleva desde el primer segundo y no se ofrece ninguna.
		for m: String in MejorasNoche.MEJORAS:
			reglas.mejoras.ofrecer[m] = false
		reglas.mejoras.poner(con_mejora)
		apunte["con_mejora"] = con_mejora
	if vigilar:
		apunte["vigilar"] = vig
	reglas.saque()

	var dt := DT
	var tope_s := tope_min * 60.0
	var carga_piloto := 0.0
	var pulso_i := 0.0
	var pulso_d := 0.0
	var descanso_i := 0.0
	var descanso_d := 0.0
	var t_fuera := 0.0
	var t_abside := 0.0
	while not reglas.terminada and reglas.reloj < tope_s:
		# `cripta_3d.gd:_physics_process`: la bola perdida se repone al tic siguiente.
		var servia: bool = st["pide"]
		if servia:
			st["pide"] = false
			mesa.nueva_bola()
		# `cripta_3d.gd:_pilotar`, coma por coma, con `acierto` donde dice 0,5.
		pulso_i = maxf(pulso_i - dt, 0.0)
		pulso_d = maxf(pulso_d - dt, 0.0)
		descanso_i = maxf(descanso_i - dt, 0.0)
		descanso_d = maxf(descanso_d - dt, 0.0)
		var en_carril := false
		for b in mesa.bolas:
			if not b.viva:
				continue
			if b.en_carril and b.libre():
				en_carril = true
			if not b.libre() or b.vel.y < -20.0:
				continue
			for i in mesa.flippers.size():
				var f: Flipper = mesa.flippers[i]
				if not f.en_capa(b.capa):
					continue
				var d := b.pos - f.eje
				var lado: int = mesa.lado_pala[i]
				var ocupada := (pulso_i > 0.0 or descanso_i > 0.0) if lado < 0 \
					else (pulso_d > 0.0 or descanso_d > 0.0)
				if ocupada:
					continue
				if absf(d.y + 12.0) < 18.0 and d.x * float(-lado) > f.longitud * 0.25 \
						and absf(d.x) < f.longitud + 8.0 and rng.randf() < acierto:
					var pulso := rng.randf_range(0.08, 0.2)
					if lado < 0:
						pulso_i = pulso
						descanso_i = pulso + 0.35
					else:
						pulso_d = pulso
						descanso_d = pulso + 0.35
		var lanzar := false
		if en_carril:
			carga_piloto += dt
			lanzar = carga_piloto < 1.0
			if carga_piloto > 1.2:
				carga_piloto = 0.0
		else:
			carga_piloto = 0.0
		var izq := pulso_i > 0.0
		var der := pulso_d > 0.0
		for i in mesa.flippers.size():
			mesa.flippers[i].pulsado = izq if mesa.lado_pala[i] < 0 else der
		if lanzar:
			mesa.cargar_lanzador(dt)
		elif mesa.cargando:
			mesa.soltar_lanzador()
		mesa.avanzar(dt)
		# `prueba.gd:_physics_process`, después de mover la mesa.
		if servia:
			reglas.saque()
		var en_saque := _bola_en_saque(mesa)
		reglas.poner_en_saque(en_saque)
		reglas.avanzar(dt)
		if not en_saque:
			var bp: Bola = mesa.bola_en_peligro()
			if bp.viva:
				t_fuera += dt
				if mesa.zona_de(bp.pos) == "abside":
					t_abside += dt
	reglas.dejar()   # cortada al tope: el libro se cierra como al dejarla (acabada, ya lo está)
	return resultado(k, reglas, t_fuera, t_abside, not reglas.terminada, tope_min, segundos,
		horas_toque, apunte)

## La primera campanada de la noche. (`campana_tocada` sale antes que `despertar_actua`.)
static func _apuntar_primera(reglas: ReglasNoche, apunte: Dictionary) -> void:
	reglas.campana_tocada.connect(func(_r: String, soltado: float, _g: float) -> void:
		if not apunte.has("primera"):
			apunte["primera"] = {"t": float(reglas.reloj), "repique": soltado, "doble": false, "de_mas": 0.0})
	reglas.despertar_actua.connect(func(cual: String, entraron: float, _valia: float) -> void:
		if cual == "doble":
			(apunte["primera"] as Dictionary).merge({"doble": true, "de_mas": entraron}, true))

static func _apuntar_despertares(reglas: ReglasNoche, apunte: Dictionary) -> void:
	var actua: Array = []
	apunte["despertares"] = {"actua": actua}
	reglas.despertar_actua.connect(func(cual: String, entraron: float, valia: float) -> void:
		actua.append([float(reglas.reloj), cual, entraron, valia, int(reglas.horas_cumplidas)]))

## Las subidas que encienden el ÁBSIDE y las entradas a la ESCALINATA que no llegan arriba.
static func _apuntar_subidas(mesa: MesaGrande, reglas: ReglasNoche, nombres: Array[String],
		subidas: Dictionary) -> void:
	var veces: Array = []
	var fallos: Array = []
	subidas.merge({"veces": veces, "entradas": 0, "completas": 0, "fallos": fallos})
	var va := {"entra": -1.0}
	mesa.rail_entrado.connect(func(i: int, _ratio2: float) -> void:
		if i >= 0 and nombres[i] == "escalinata":
			va["entra"] = float(reglas.reloj)
			subidas["entradas"] += 1)
	mesa.rampa_salida.connect(func(_p: Vector2, i: int) -> void:
		if nombres[i] == "escalinata":
			subidas["completas"] += 1)
	mesa.rampa_fallada.connect(func(_p: Vector2, i: int, _r: float) -> void:
		if nombres[i] == "escalinata":
			fallos.append([va["entra"], -1.0, -1.0]))
	mesa.rampa_devuelta.connect(func(_p: Vector2, i: int) -> void:
		if nombres[i] == "escalinata" and not fallos.is_empty():
			fallos[-1][1] = float(reglas.reloj))
	mesa.bola_drenada.connect(func() -> void:
		for f: Array in fallos:
			if f[1] >= 0.0 and f[2] < 0.0:
				f[2] = float(reglas.reloj))
	reglas.abside_cambiado.connect(func(si: bool) -> void:
		if si:
			veces.append([float(reglas.reloj), -1.0, 0.0])
		else:
			veces[-1][1] = float(reglas.reloj) - veces[-1][0])

## Lo que hace falta para jugar con el libro: {"misiones", "estado", "ini", "dice"}; vacío si
## está apagado en los números; {"error"} si no se puede.
static func _libro_de(n: Numeros, misiones: String, cumplidas: PackedStringArray, faciles: PackedStringArray) -> Dictionary:
	if n == null or not bool(n.dame("libro", "encendido", false)):
		if not cumplidas.is_empty() or not faciles.is_empty():
			return {"error": "--cumplidas= y --faciles= piden `[libro] encendido = true` en los números"}
		return {}
	var r := ReglasNoche.new()
	r.ruta_misiones = misiones
	r.aplicar(n)
	if r.libro == null:
		return {"error": r.libro_error}
	var de_mision := {}
	for m: Dictionary in r.libro.misiones:
		de_mision[m["id"]] = m["premio"]
	for id in cumplidas + faciles:
		if not de_mision.has(id):
			return {"error": "no hay ninguna misión «%s». Las que hay: %s" % [id, ", ".join(PackedStringArray(de_mision.keys()))]}
	if not faciles.is_empty() and r.libro.facil_tras < 1:
		return {"error": "--faciles= pide `[libro] facil_tras` a 1 o más"}
	var abiertas: Array = []
	for id in cumplidas:
		if str(de_mision[id]).begins_with("mejora:"):
			abiertas.append(str(de_mision[id]).trim_prefix("mejora:"))
	var fallos := {}
	for id in faciles:
		fallos[id] = r.libro.facil_tras
	r.empezar_con({"cumplidas": Array(cumplidas), "abiertas": abiertas, "fallos": fallos})
	# Lo que distingue unas noches de otras al juntarlas: cómo empieza el libro (las misiones
	# a la vista con lo que piden, y las mejoras cerradas).
	var ini := PackedStringArray()
	for x: Array in r.renglones_ini():
		ini.append(" ".join(PackedStringArray(x.map(func(v: Variant) -> String: return str(v)))).strip_edges())
	return {"misiones": misiones, "estado": {"cumplidas": Array(cumplidas), "abiertas": abiertas, "fallos": fallos},
		"ini": " | ".join(ini), "dice": " · con el LIBRO de %s · cada noche empieza con: %s" % [misiones, " | ".join(ini)]}

## `prueba.gd:_bola_en_saque`.
static func _bola_en_saque(mesa: MesaGrande) -> bool:
	var b: Bola = mesa.bolas[0]
	if not b.viva or b.en_carril:
		return true
	return b.rampa >= 0 and mesa.rampas[b.rampa].nombre == "lanzadera"

## Lo que se guarda de una noche (lo usa también `repetir.gd`). `segundos`: los
## de vela de cada toque, en orden, y `horas_toque`, las horas que cumplió cada
## uno; con ellos y los cortes de [sonido] del fichero se cuenta de qué tamaño fue
## cada campanada. `apunte` (solo con mejoras): `ofertas`, el reloj de cada una, y
## `mejoras`, [mejora, sitio, reloj] de cada una cogida; sin él, nada nuevo.
static func resultado(k: int, reglas: ReglasNoche, t_fuera: float, t_abside: float,
		cortada: bool, tope_min: float, segundos: Array = [], horas_toque: Array = [],
		apunte: Dictionary = {}) -> Dictionary:
	var toques: Array = []
	for x in reglas.instantes_toque:
		toques.append(float(x))
	var horas: Array = []
	for x in reglas.instantes_hora:
		horas.append(float(x))
	var r := {"k": k, "dur": float(reglas.reloj), "reloj_juego": float(reglas.reloj_juego),
		"horas": int(reglas.horas_cumplidas), "alba": bool(reglas.alba),
		"t_hora1": horas[0] if horas.size() >= 1 else -1.0,
		"t_alba": horas[reglas.horas_alba - 1] if reglas.alba and horas.size() >= reglas.horas_alba else -1.0,
		"instantes_toque": toques, "toques": int(reglas.toques),
		"drenajes": int(reglas.drenajes), "soltado": float(reglas.repique_soltado),
		"derramado": float(reglas.repique_derramado), "sumado": float(reglas.repique_sumado),
		"mayor_s": float(reglas.mayor_toque_s),
		"toques_por_rail": reglas.toques_por_rail.duplicate(),
		"mismo": int(reglas.toques_mismo_rail),
		"t_fuera": t_fuera, "t_abside": t_abside, "tope": cortada, "tope_min": tope_min,
		"segundos_toque": segundos.duplicate(), "horas_toque": horas_toque.duplicate(),
		"cortes": [float(reglas._otros.get("sonido.toque_mediano_s", 8.0)),
			float(reglas._otros.get("sonido.toque_grande_s", 20.0))]}
	if apunte.has("mejoras"):
		var of: Array = apunte["ofertas"]
		r["t_oferta1"] = float(of[0]) if not of.is_empty() else -1.0
		r["ofertas"] = of.duplicate()
		r["mejoras"] = (apunte["mejoras"] as Array).duplicate(true)
		r["actua"] = (apunte.get("actua", {}) as Dictionary).duplicate(true)
		if reglas.mejoras != null and reglas.mejoras.tiene("pabilo"):
			r["pabilo_s"] = float(reglas.mejoras.pabilo_ahorrado)
			r["pabilo_topes"] = int(reglas.mejoras.pabilo_topes)
	if apunte.has("libro") and reglas.libro != null:
		var li: Dictionary = (apunte["libro"] as Dictionary).duplicate(true)
		li["cera"] = int(reglas.libro.cera_noche)
		li["vistas"] = []
		for v: Dictionary in reglas.libro.a_la_vista():
			li["vistas"].append([v["id"], v["mejor"], v["pide"], v["facil"]])
		r["libro"] = li
	if apunte.has("despertares"):
		r["despertares"] = (apunte["despertares"] as Dictionary).duplicate(true)
		r["despertares"]["despiertos"] = Array(reglas.despiertos)
	if apunte.has("primera"):
		r["primera"] = (apunte["primera"] as Dictionary).duplicate(true)
	if apunte.has("subidas"):
		var su: Dictionary = (apunte["subidas"] as Dictionary).duplicate(true)
		for x: Array in su["veces"]:
			if x[1] < 0.0:      # cortada al tope con el ÁBSIDE encendido
				x[1] = float(reglas.reloj) - x[0]
		r["subidas"] = su
	if apunte.has("con_mejora"):
		r["con_mejora"] = str(apunte["con_mejora"])
	if apunte.has("vigilar"):
		var v: Dictionary = apunte["vigilar"]
		r["lapidas_mirados"] = int(v["mirados"])
		r["lapidas_mal"] = int(v["mal"])
		r["lapidas_ej"] = str(v["ej"])
	return r

## «chica», «mediana» o «grande»: la campanada de un toque que da `s` segundos de
## vela, con los cortes de [sonido] (como `sonido_noche.gd::campanada`).
static func tamano(s: float, cortes: Array) -> String:
	if s < float(cortes[0]):
		return "chica"
	if s < float(cortes[1]):
		return "mediana"
	return "grande"

# ===================================================================== imprimir

static func linea_noche(r: Dictionary) -> String:
	var dur := float(r["dur"])
	var horas := int(r["horas"])
	var txt := "  noche %3d: %5.2f min · %d %s" % [int(r["k"]), dur / 60.0, horas,
		"hora" if horas == 1 else "horas"]
	if float(r["t_hora1"]) >= 0.0:
		txt += " (la 1.ª a los %.1f min)" % (float(r["t_hora1"]) / 60.0)
	if bool(r["alba"]):
		txt += " · ALBA a los %.1f min" % (float(r["t_alba"]) / 60.0)
	var mins := maxf(dur / 60.0, 0.001)
	txt += " · %3d toques · %3d bolas perdidas (%.1f/min) · baja %5.0f/min · ábside %2.0f %%" % [
		int(r["toques"]), int(r["drenajes"]), float(r["drenajes"]) / mins,
		float(r["soltado"]) / mins,
		100.0 * float(r["t_abside"]) / maxf(float(r["t_fuera"]), 0.001)]
	if bool(r["tope"]):
		txt += " · CORTADA AL TOPE"
	if r.has("mejoras"):
		var cog := PackedStringArray()
		for x: Array in r["mejoras"]:
			cog.append("%s en %s a los %.1f min" % [str(x[0]), str(x[1]), float(x[2]) / 60.0])
		txt += " · MEJORAS: 1.ª oferta %s · %s" % [
			("a los %.1f min" % (float(r["t_oferta1"]) / 60.0)) if float(r["t_oferta1"]) >= 0.0 else "nunca",
			", ".join(cog) if not cog.is_empty() else "ninguna cogida"]
		if r.has("con_mejora"):
			txt += " (PUESTA desde el principio: %s)" % str(r["con_mejora"])
		if r.has("pabilo_s"):
			txt += " · el PABILO guardó %.1f s de vela%s" % [float(r["pabilo_s"]),
				(" · OJO: %d entradas cortadas por el tope" % int(r["pabilo_topes"])) if int(r["pabilo_topes"]) > 0 else ""]
	if r.has("libro"):
		var li: Dictionary = r["libro"]
		var vs := PackedStringArray()
		for v: Array in li["vistas"]:
			vs.append("%s%s %d/%d" % [str(v[0]), " (fácil)" if bool(v[3]) else "", int(v[1]), int(v[2])])
		txt += " · LIBRO: %s · %s · cera %d" % [", ".join(vs) if not vs.is_empty() else "ninguna misión a la vista",
			("cumple %s a los %.1f s (%s)" % [str(li["cumplida"]), float(li["t"]), str(li["premio"])]) if str(li["cumplida"]) != "" \
			else "no cumple ninguna", int(li["cera"])]
	if r.has("primera"):
		var pr: Dictionary = r["primera"]
		txt += " · 1.ª CAMPANADA a los %.1f s, %.0f de repique%s" % [float(pr["t"]), float(pr["repique"]),
			(" (DOBLE: %.0f de más)" % float(pr["de_mas"])) if bool(pr["doble"]) else ""]
	if r.has("despertares"):
		var de: Dictionary = r["despertares"]
		var rg := PackedStringArray()
		for x: Array in de["actua"]:
			if str(x[1]) == "regalo":
				rg.append("%.1f de %.0f" % [float(x[2]), float(x[3])])
		txt += " · DESPIERTO: %s%s" % ["+".join(PackedStringArray(de["despiertos"])) if not (de["despiertos"] as Array).is_empty() else "nada",
			(" · s de más por hora: " + ", ".join(rg)) if not rg.is_empty() else ""]
	if r.has("subidas"):
		var su := _cuenta_subidas(r["subidas"])
		txt += " · ÁBSIDE ENCENDIDO: %d veces, %.1f s, %.0f de repique de más · ESCALINATA: %d entradas, %d completas, %d falladas (%d con la bola perdida en %.0f s)" % [
			su["veces"], su["s"], su["de_mas"], su["entradas"], su["completas"], su["fallos"], su["pierde"], TRAS_FALLAR]
	if r.has("lapidas_mirados"):
		txt += " · LÁPIDAS reglas/mesa: %d golpes mirados, %d desajustes%s" % [int(r["lapidas_mirados"]),
			int(r["lapidas_mal"]), (" (" + str(r["lapidas_ej"]) + ")") if int(r["lapidas_mal"]) > 0 else ""]
	return txt

## El resumen de unas noches, en renglones.
static func resumen(res: Array) -> PackedStringArray:
	var L := PackedStringArray()
	var n := res.size()
	if n == 0:
		L.append("  (ninguna noche)")
		return L
	var dur: Array = []
	var horas: Array = []
	var huecos: Array = []
	var t_h1: Array = []
	var t_alba: Array = []
	var por_horas := {}
	var con_h1 := 0
	var albas := 0
	var topes := 0
	var min_total := 0.0
	var drenajes := 0
	var toques := 0
	var soltado := 0.0
	var mismo := 0
	var por_rail := {}
	var t_fuera := 0.0
	var t_abside := 0.0
	var tope_min := 0.0
	var cortes_bajos := false
	for r: Dictionary in res:
		var m := float(r["dur"]) / 60.0
		dur.append(m)
		var h := int(r["horas"])
		horas.append(h)
		por_horas[h] = int(por_horas.get(h, 0)) + 1
		var it: Array = r["instantes_toque"]
		for j in range(1, it.size()):
			huecos.append(float(it[j]) - float(it[j - 1]))
		if float(r["t_hora1"]) >= 0.0:
			con_h1 += 1
			t_h1.append(float(r["t_hora1"]) / 60.0)
		if bool(r["alba"]):
			albas += 1
			t_alba.append(float(r["t_alba"]) / 60.0)
		if bool(r["tope"]):
			topes += 1
			if float(r["tope_min"]) < OBJ_NOCHE_MAX_MIN:
				cortes_bajos = true
		tope_min = maxf(tope_min, float(r["tope_min"]))
		min_total += m
		drenajes += int(r["drenajes"])
		toques += int(r["toques"])
		soltado += float(r["soltado"])
		mismo += int(r["mismo"])
		var tr: Dictionary = r["toques_por_rail"]
		for rail: String in tr:
			por_rail[rail] = int(por_rail.get(rail, 0)) + int(tr[rail])
		t_fuera += float(r["t_fuera"])
		t_abside += float(r["t_abside"])
	var fn := float(n)
	var mt := maxf(min_total, 0.001)
	var reparto := PackedStringArray()
	var claves := por_horas.keys()
	claves.sort()
	for h in claves:
		reparto.append("%d h: %d" % [int(h), int(por_horas[h])])
	L.append("== RESUMEN de %d noches ==" % n)
	L.append("  dura la noche (p10 · mediana · p90): %.1f · %.1f · %.1f min   (la más corta %.1f · la más larga %.1f)" % [
		_q(dur, 0.1), _q(dur, 0.5), _q(dur, 0.9), _min(dur), _max(dur)])
	L.append("  horas cumplidas (mediana · máximo): %s · %d   (%s)" % [_txt(_q(horas, 0.5)),
		int(_max(horas)), " · ".join(reparto)])
	L.append("  cumplen la hora 1: %.0f %% (%d de %d)%s" % [100.0 * con_h1 / fn, con_h1, n,
		(" · la cumplen a los %.1f min (mediana)" % _q(t_h1, 0.5)) if con_h1 > 0 else ""])
	L.append("  ven el alba: %.0f %% (%d de %d)%s" % [100.0 * albas / fn, albas, n,
		(" · amanece a los %.1f min (mediana)" % _q(t_alba, 0.5)) if albas > 0 else ""])
	var cada := 60.0 * min_total / float(maxi(toques, 1))
	L.append("  toques: %d en total · un toque cada %.1f s de reloj · s entre toques (mediana · p90): %.1f · %.1f" % [
		toques, cada, _q(huecos, 0.5), _q(huecos, 0.9)])
	L.append("  bolas perdidas por minuto: %.2f" % (float(drenajes) / mt))
	L.append("  repique que baja por minuto: %.0f" % (soltado / mt))
	var rails := por_rail.keys()
	rails.sort_custom(func(a: String, b: String) -> bool:
		return int(por_rail[a]) > int(por_rail[b]) if por_rail[a] != por_rail[b] else a < b)
	var partes := PackedStringArray()
	var mayor_rail := 0.0
	var nombre_mayor := ""
	for rail: String in rails:
		var p := 100.0 * float(por_rail[rail]) / float(maxi(toques, 1))
		partes.append("%s %.0f %%" % [rail, p])
		if p > mayor_rail:
			mayor_rail = p
			nombre_mayor = rail
	L.append("  toques por raíl: %s" % (" · ".join(partes) if not partes.is_empty() else "ninguno"))
	var p_mismo := 100.0 * float(mismo) / float(maxi(toques, 1))
	L.append("  toques dados por el mismo raíl que armó la campana: %.0f %% (%d de %d)" % [
		p_mismo, mismo, toques])
	L.append("  bola en el ÁBSIDE: %.0f %% del tiempo de juego (fuera del saque)" % (
		100.0 * t_abside / maxf(t_fuera, 0.001)))
	L.append("  noches cortadas al tope de %s min: %d" % [_txt(tope_min), topes])
	# --- el tamaño de las campanadas (solo si las noches traen sus segundos). Un
	# toque que cumple hora no da campanada (da la hora): no cuenta.
	var segs: Array = []
	var tam := {"chica": 0, "mediana": 0, "grande": 0}
	var cortes_vistos := {}
	var de_hora := 0
	for r: Dictionary in res:
		if not r.has("segundos_toque") or not r.has("cortes"):
			continue
		var co: Array = r["cortes"]
		cortes_vistos["%s y %s" % [_txt(float(co[0])), _txt(float(co[1]))]] = true
		var ht: Array = r.get("horas_toque", [])
		var sg: Array = r["segundos_toque"]
		for j in sg.size():
			if j < ht.size() and int(ht[j]) > 0:
				de_hora += 1
				continue
			segs.append(float(sg[j]))
			tam[tamano(float(sg[j]), co)] += 1
	if not segs.is_empty():
		var ts := float(segs.size())
		L.append("  campanadas (cortes %s s; sin los %d toques que cumplen hora): chicas %.0f %% · medianas %.0f %% · grandes %.0f %% · s de vela por toque (p25 · mediana · p80): %.1f · %.1f · %.1f" % [
			" / ".join(cortes_vistos.keys()), de_hora, 100.0 * tam["chica"] / ts,
			100.0 * tam["mediana"] / ts, 100.0 * tam["grande"] / ts, _q(segs, 0.25), _q(segs, 0.5),
			_q(segs, 0.8)])
	# --- las mejoras (solo si las noches las traen: con ellas encendidas)
	for linea in _resumen_mejoras(res):
		L.append(linea)
	for linea in _resumen_libro(res):
		L.append(linea)
	for linea in _resumen_nuevo(res):
		L.append(linea)
	# --- los objetivos del contrato (apartado 8), uno por uno
	var med := _q(dur, 0.5)
	var p_alba := 100.0 * albas / fn
	var p_h1 := 100.0 * con_h1 / fn
	L.append("  OBJETIVOS (jugador de siempre):")
	L.append("    ve el alba en el %.0f %% de las noches (≤ %.0f %%): %s" % [p_alba, OBJ_ALBA_MAX,
		_dentro(p_alba <= OBJ_ALBA_MAX)])
	var largo := "la más larga %.1f min (≤ %.0f): " % [_max(dur), OBJ_NOCHE_MAX_MIN]
	if topes > 0 and cortes_bajos:
		largo += "NO SE PUEDE DECIR (hay noches cortadas a un tope menor)"
	else:
		largo += _dentro(_max(dur) <= OBJ_NOCHE_MAX_MIN and topes == 0)
	L.append("    " + largo)
	L.append("    un toque cada %.1f s (%.0f–%.0f): %s" % [cada, OBJ_TOQUE[0], OBJ_TOQUE[1],
		_dentro(cada >= OBJ_TOQUE[0] and cada <= OBJ_TOQUE[1])])
	L.append("  OBJETIVOS (jugador torpe y bolas de Daniel):")
	L.append("    la noche dura %.1f min de mediana (%.0f–%.0f): %s" % [med, OBJ_DURA[0], OBJ_DURA[1],
		_dentro(med >= OBJ_DURA[0] and med <= OBJ_DURA[1])])
	L.append("    cumple la hora 1 en el %.0f %% (≥ %.0f %%): %s" % [p_h1, OBJ_HORA1_MIN,
		_dentro(p_h1 >= OBJ_HORA1_MIN)])
	L.append("  OBJETIVOS (todos): nada se toca solo en bucle")
	L.append("    mismo raíl que armó %.0f %% (≤ %.0f %%): %s" % [p_mismo, OBJ_MISMO_MAX,
		_dentro(p_mismo <= OBJ_MISMO_MAX)])
	L.append("    el raíl que más toca, %s, %.0f %% (≤ %.0f %%): %s" % [
		nombre_mayor if nombre_mayor != "" else "ninguno", mayor_rail, OBJ_RAIL_MAX,
		_dentro(mayor_rail <= OBJ_RAIL_MAX)])
	return L

## Las líneas del resumen de las mejoras: quién se lleva la primera (y todas),
## cuándo la primera y cuántas noches la cogen antes de 2 min (el umbral del paso 1
## de la propuesta: ningún sitio más de la mitad; antes de 2 min en 9 de cada 10
## noches del que juega mal). Vacío si ninguna noche trae mejoras.
static func _resumen_mejoras(res: Array) -> PackedStringArray:
	var L := PackedStringArray()
	var con := 0
	var t_of1: Array = []
	var t_pri: Array = []
	var espera: Array = []
	var antes_2 := 0
	var sin_primera := 0
	var pri_sitio := {}
	var todas_sitio := {}
	var cuantas := {}
	for r: Dictionary in res:
		if not r.has("mejoras"):
			continue
		con += 1
		var cog: Array = r["mejoras"]
		cuantas[cog.size()] = int(cuantas.get(cog.size(), 0)) + 1
		var of1 := float(r.get("t_oferta1", -1.0))
		if of1 >= 0.0:
			t_of1.append(of1 / 60.0)
		if cog.is_empty():
			sin_primera += 1
			continue
		var t1 := float(cog[0][2])
		t_pri.append(t1 / 60.0)
		if of1 >= 0.0:
			espera.append((t1 - of1) / 60.0)
		if t1 < 120.0:
			antes_2 += 1
		pri_sitio[str(cog[0][1])] = int(pri_sitio.get(str(cog[0][1]), 0)) + 1
		for x: Array in cog:
			todas_sitio[str(x[1])] = int(todas_sitio.get(str(x[1]), 0)) + 1
	if con == 0:
		return L
	var puestas := {}
	var mirados := 0
	var mal := 0
	var noches_vig := 0
	for r: Dictionary in res:
		if r.has("con_mejora"):
			puestas[str(r["con_mejora"])] = int(puestas.get(str(r["con_mejora"]), 0)) + 1
		if r.has("lapidas_mirados"):
			noches_vig += 1
			mirados += int(r["lapidas_mirados"])
			mal += int(r["lapidas_mal"])
	if not puestas.is_empty():
		L.append("  OJO: mejora PUESTA desde el primer segundo y SIN ofertas (opción --con-mejora de la sonda, no del juego): %s" % str(puestas))
	if noches_vig > 0:
		L.append("  LÁPIDAS, la cuenta de las reglas contra la mesa: %d golpes mirados en %d noches, %d desajustes: %s" % [
			mirados, noches_vig, mal, "BIEN" if mal == 0 and mirados > 0 else "FALLA"])
	var reparto := func(d: Dictionary, total: int) -> String:
		var p := PackedStringArray()
		var ks := d.keys()
		ks.sort()
		for s in ks:
			p.append("%s %d (%.0f %%)" % [str(s), int(d[s]), 100.0 * float(d[s]) / float(maxi(total, 1))])
		return " · ".join(p) if not p.is_empty() else "ninguno"
	var con_pri := con - sin_primera
	L.append("  MEJORAS (%d noches con ellas encendidas):" % con)
	L.append("    se abre la 1.ª oferta: en %d de %d · a los %.1f min (mediana)" % [t_of1.size(), con, _q(t_of1, 0.5)])
	L.append("    cogen la 1.ª mejora: %d de %d · a los %.1f min de la noche (mediana; p90 %.1f) · %.1f min después de abrirse (mediana)" % [
		con_pri, con, _q(t_pri, 0.5), _q(t_pri, 0.9), _q(espera, 0.5)])
	L.append("    la 1.ª antes de 2 min de noche: %d de %d (%.0f %%; el umbral pide 9 de cada 10 del que juega mal)" % [
		antes_2, con, 100.0 * float(antes_2) / float(con)])
	L.append("    quién se lleva la 1.ª: %s (el umbral: ningún sitio más de la mitad)" % reparto.call(pri_sitio, con_pri))
	var tot := 0
	for s in todas_sitio:
		tot += int(todas_sitio[s])
	L.append("    todas las cogidas por sitio: %s" % reparto.call(todas_sitio, tot))
	# Con alguna de las cuatro de aparte, un sitio da más de una: se dice también por mejora,
	# y cuántas veces ha hecho algo cada una. Sin ellas, nada nuevo.
	var por_mejora := {}
	var veces := {}
	var hay_aparte := false
	for r: Dictionary in res:
		for x: Array in r.get("mejoras", []):
			por_mejora[str(x[0])] = int(por_mejora.get(str(x[0]), 0)) + 1
			hay_aparte = hay_aparte or not (str(x[0]) in ["braseros", "lapidas", "vela"])
		hay_aparte = hay_aparte or not (str(r.get("con_mejora", "vela")) in ["braseros", "lapidas", "vela"])
		var ac: Dictionary = r.get("actua", {})
		for m: String in ac:
			veces[m] = int(veces.get(m, 0)) + int(ac[m][0])
	if hay_aparte:
		L.append("    todas las cogidas por mejora: %s" % reparto.call(por_mejora, tot))
		var pv := PackedStringArray()
		for m: String in MejorasNoche.MEJORAS:
			if veces.has(m):
				pv.append("%s %d" % [m, int(veces[m])])
		L.append("    veces que ha hecho algo cada una: %s" % " · ".join(pv))
	var cu := PackedStringArray()
	var cks := cuantas.keys()
	cks.sort()
	for c in cks:
		cu.append("%d cogidas: %d noches" % [int(c), int(cuantas[c])])
	L.append("    mejoras por noche: %s" % " · ".join(cu))
	return L

## Las líneas del libro: por misión, cuántas de las noches que la tenían a la vista la
## cumplen, cuándo, y hasta dónde llegan; y la cera de la noche entera contra la de esas
## mismas noches cortadas antes (la que acaba antes del corte cuenta con lo que duró).
## Vacío si ninguna noche trae libro.
static func _resumen_libro(res: Array) -> PackedStringArray:
	var L := PackedStringArray()
	var con := 0
	var alguna := 0
	var por := {}            # misión -> {"n", "si", "t", "mejor", "pide"}
	var ceras: Array = []
	var minutos := 0.0
	var de_corte := {}       # minuto -> [cera, minutos jugados]
	for c: float in CORTES_CERA:
		de_corte[c] = [0, 0.0]
	for r: Dictionary in res:
		if not r.has("libro"):
			continue
		con += 1
		var li: Dictionary = r["libro"]
		var dur := float(r["dur"]) / 60.0
		minutos += dur
		ceras.append(int(li["cera"]))
		alguna += 1 if str(li["cumplida"]) != "" else 0
		for v: Array in li["vistas"]:
			var clave := str(v[0]) + (" (fácil)" if bool(v[3]) else "")
			var p: Dictionary = por.get_or_add(clave, {"n": 0, "si": 0, "t": [], "mejor": [], "pide": int(v[2])})
			p["n"] += 1
			p["mejor"].append(int(v[1]))
			if str(v[0]) == str(li["cumplida"]):
				p["si"] += 1
				p["t"].append(float(li["t"]))
		for c: float in CORTES_CERA:
			de_corte[c][1] += minf(dur, c)
			for x: Array in li["ceras"]:
				if float(x[0]) <= c * 60.0:
					de_corte[c][0] += int(x[1])
	if con == 0:
		return L
	var suma := 0
	for x: int in ceras:
		suma += x
	L.append("  LIBRO (%d noches con él; una misión por noche como mucho): cumplen alguna %d (%.0f %%)" % [con, alguna,
		100.0 * float(alguna) / float(con)])
	for clave: String in por:
		var p: Dictionary = por[clave]
		L.append("    %s: a la vista en %d, la cumplen %d (%.0f %%)%s · lo más que llegan, de %d (p10 · mediana · p90): %s · %s · %s" % [
			clave, p["n"], p["si"], 100.0 * float(p["si"]) / float(p["n"]),
			(" · a los %.0f s (mediana)" % _q(p["t"], 0.5)) if int(p["si"]) > 0 else "", p["pide"],
			_txt(_q(p["mejor"], 0.1)), _txt(_q(p["mejor"], 0.5)), _txt(_q(p["mejor"], 0.9))])
	L.append("    cera por noche (p10 · mediana · p90): %s · %s · %s · de media %.1f, %.2f por minuto jugado" % [
		_txt(_q(ceras, 0.1)), _txt(_q(ceras, 0.5)), _txt(_q(ceras, 0.9)), float(suma) / float(con), float(suma) / maxf(minutos, 0.001)])
	var cortes := PackedStringArray()
	for c: float in CORTES_CERA:
		cortes.append("a los %s min, %.1f (%.2f por minuto)" % [_txt(c), float(de_corte[c][0]) / float(con),
			float(de_corte[c][0]) / maxf(float(de_corte[c][1]), 0.001)])
	L.append("    cera de media si se corta la noche: %s" % " · ".join(cortes))
	return L

## Las cuentas de `subidas` de una noche. «pierde»: los fallos con la bola perdida en los
## `TRAS_FALLAR` s de después de volver a la mesa (dos fallos seguidos pueden ser la misma bola).
static func _cuenta_subidas(su: Dictionary) -> Dictionary:
	var c := {"veces": 0, "s": 0.0, "de_mas": 0.0, "entradas": int(su["entradas"]),
		"completas": int(su["completas"]), "fallos": 0, "pierde": 0}
	for x: Array in su["veces"]:
		c["veces"] += 1
		c["s"] += float(x[1])
		c["de_mas"] += float(x[2])
	for f: Array in su["fallos"]:
		c["fallos"] += 1
		if float(f[2]) >= 0.0 and float(f[2]) - float(f[1]) <= TRAS_FALLAR:
			c["pierde"] += 1
	return c

## Las líneas de lo del 23-dic. Vacío si ninguna noche lo trae.
static func _resumen_nuevo(res: Array) -> PackedStringArray:
	var L := PackedStringArray()
	var t1: Array = []
	var rep1: Array = []
	var mas1: Array = []
	var con_primera := 0
	var con_desp := 0
	var por_hora := {}       # horas cumplidas ya -> [avisos, entraron, valían, los que no entró nada]
	var con_sub := 0
	var su := {}
	var s_vez: Array = []
	var mas_vez: Array = []
	var sumado := 0.0
	var en_la_nave := 0.0
	var perdidas := 0
	for r: Dictionary in res:
		con_primera += 1 if r.has("despertares") or r.has("subidas") else 0
		if r.has("primera"):
			t1.append(float(r["primera"]["t"]))
			rep1.append(float(r["primera"]["repique"]))
			if bool(r["primera"]["doble"]):
				mas1.append(float(r["primera"]["de_mas"]))
		if r.has("despertares"):
			con_desp += 1
			for x: Array in r["despertares"]["actua"]:
				if str(x[1]) != "regalo":
					continue
				var h: Array = por_hora.get_or_add(int(x[4]), [0, 0.0, 0.0, 0])
				h[0] += 1
				h[1] += float(x[2])
				h[2] += float(x[3])
				h[3] += 1 if float(x[2]) <= 0.0 else 0
		if r.has("subidas"):
			con_sub += 1
			var c := _cuenta_subidas(r["subidas"])
			for k: String in c:
				su[k] = su.get(k, 0) + c[k]
			for x: Array in r["subidas"]["veces"]:
				s_vez.append(float(x[1]))
				mas_vez.append(float(x[2]))
			sumado += float(r["sumado"])
			en_la_nave += float(r["t_fuera"]) - float(r["t_abside"])
			perdidas += int(r["drenajes"])
	if con_primera > 0 and t1.is_empty():
		L.append("  1.ª CAMPANADA (0 de %d noches la dan): ninguna" % con_primera)
	elif con_primera > 0:
		L.append("  1.ª CAMPANADA (%d de %d noches la dan; medianas): a los %.1f s · %.0f de repique · doble en %d%s" % [
			t1.size(), con_primera, _q(t1, 0.5), _q(rep1, 0.5), mas1.size(),
			(", que pone %.0f de más" % _q(mas1, 0.5)) if not mas1.is_empty() else ""])
	if con_desp > 0:
		var tot := [0, 0.0, 0.0, 0]
		var hs := por_hora.keys()
		hs.sort()
		var partes := PackedStringArray()
		for h: int in hs:
			var x: Array = por_hora[h]
			for j in 4:
				tot[j] += x[j]
			partes.append("hora %d: %.1f de %.0f s (%.0f %%; %d avisos, %d sin entrar nada)" % [h, x[1], x[2],
				100.0 * x[1] / maxf(x[2], 0.001), x[0], x[3]])
		L.append("  LOS 10 s DE MÁS POR HORA (%d noches con `despertares`): %s" % [con_desp,
			("entran %.1f de %.0f s (%.0f %%) · %s" % [tot[1], tot[2], 100.0 * tot[1] / maxf(tot[2], 0.001),
				" · ".join(partes)]) if tot[0] > 0 else "ninguno"])
	if con_sub > 0:
		var n := float(con_sub)
		L.append("  EL ÁBSIDE ENCENDIDO (%d noches): %.1f veces por noche, %.1f s por noche · cada vez (medianas) %.1f s y %.0f de repique de más · de más en total, el %.1f %% de lo que suma la noche" % [
			con_sub, su["veces"] / n, su["s"] / n, _q(s_vez, 0.5), _q(mas_vez, 0.5),
			100.0 * su["de_mas"] / maxf(sumado, 0.001)])
		L.append("  LA ESCALINATA: %d entradas, %d completas, %d falladas · tras fallar se pierde la bola en %.0f s: %d (%.0f %%; en un momento cualquiera en la NAVE, el %.0f %% como mucho)" % [
			su["entradas"], su["completas"], su["fallos"], TRAS_FALLAR, su["pierde"],
			100.0 * su["pierde"] / maxf(su["fallos"], 1.0),
			minf(100.0 * TRAS_FALLAR * perdidas / maxf(en_la_nave, 0.001), 100.0)])
	return L

static func _dentro(si: bool) -> String:
	return "DENTRO" if si else "FUERA"

# ======================================================================== datos

func _apuntar_datos(ruta: String, r: Dictionary) -> void:
	var f: FileAccess = null
	if FileAccess.file_exists(ruta):
		f = FileAccess.open(ruta, FileAccess.READ_WRITE)
		if f != null:
			f.seek_end()
	else:
		DirAccess.make_dir_recursive_absolute(ruta.get_base_dir())
		f = FileAccess.open(ruta, FileAccess.WRITE)
	if f == null:
		print("  NO PUEDO ESCRIBIR ", ruta)
		return
	f.store_line(JSON.stringify(r))
	f.close()

## Las noches apuntadas en uno o varios ficheros de datos (separados por comas).
## Una noche (su `k`, su acierto y su huella) que salga dos veces cuenta una vez:
## la última.
static func leer_datos(rutas: String) -> Array:
	var por_clave := {}
	var orden: Array = []
	for ruta in rutas.split(",", false):
		if not FileAccess.file_exists(ruta):
			print("  no existe ", ruta)
			continue
		for linea in FileAccess.get_file_as_string(ruta).split("\n", false):
			var v: Variant = JSON.parse_string(linea)
			if typeof(v) != TYPE_DICTIONARY:
				continue
			var r: Dictionary = v
			# `con_mejora` entra en la clave: la misma noche con una mejora PUESTA (opción
			# --con-mejora) es otra medida y no pisa a la normal ni a la de otra mejora.
			# Y cómo empieza el libro: la misma noche con otras misiones a la vista es otra medida.
			var clave := "%s|%s|%s|%s|%s|%s" % [str(r.get("k", "")), str(r.get("acierto", "")),
				str(r.get("huella", "")), str(r.get("fuente", "")), str(r.get("con_mejora", "")),
				str((r.get("libro", {}) as Dictionary).get("ini", ""))]
			if not por_clave.has(clave):
				orden.append(clave)
			por_clave[clave] = r
	var res: Array = []
	for c in orden:
		res.append(por_clave[c])
	return res

# =================================================================== utilidades

## Cuantil con interpolación lineal entre los dos vecinos.
static func _q(lista: Array, p: float) -> float:
	if lista.is_empty():
		return 0.0
	var orden := lista.duplicate()
	orden.sort()
	var x := p * float(orden.size() - 1)
	var i := int(floor(x))
	var j := mini(i + 1, orden.size() - 1)
	return float(orden[i]) + (float(orden[j]) - float(orden[i])) * (x - float(i))

static func _max(lista: Array) -> float:
	var m := 0.0
	for x in lista:
		m = maxf(m, float(x))
	return m

static func _min(lista: Array) -> float:
	if lista.is_empty():
		return 0.0
	var m := INF
	for x in lista:
		m = minf(m, float(x))
	return m

static func _txt(x: float) -> String:
	return ("%d" % int(x)) if is_equal_approx(x, round(x)) else ("%.1f" % x)

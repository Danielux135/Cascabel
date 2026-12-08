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
##
## Las medidas largas se parten en tandas con `--desde`/`--noches` y `--datos` al
## mismo fichero, y al final `--resumir`: así ninguna tanda tiene el candado de
## Godot mucho rato.

const MesaGrande := preload("res://cripta3d/grande/mesa_grande.gd")
const ReglasNoche := preload("res://cripta3d/una_noche/reglas_noche.gd")
const Numeros := preload("res://cripta3d/una_noche/numeros.gd")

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
	print("== NOCHES · %d desde la %d · %s · acierto %s · tope %s min · %d hilos ==" % [
		noches, desde, que, str(acierto), str(tope_min), hilos])
	var t0 := Time.get_ticks_msec()
	var res: Array = []
	var i := 0
	while i < noches:
		var lanzados: Array[Thread] = []
		for j in mini(hilos, noches - i):
			var hilo := Thread.new()
			hilo.start(_una_noche.bind(desde + i + j, acierto, tope_min, n))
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

func _una_noche(k: int, acierto: float, tope_min: float, n: Numeros) -> Dictionary:
	var mesa: MesaGrande = MesaGrande.new()
	mesa.campana_nueva = true
	mesa.rng.seed = 7 + 100 * k
	var rng := RandomNumberGenerator.new()
	rng.seed = 11 + 100 * k
	var reglas: ReglasNoche = ReglasNoche.new()
	if n != null:
		reglas.aplicar(n)
	var nombres: Array[String] = []
	for r in mesa.rampas:
		nombres.append(r.nombre)
	var st := {"pide": false}

	# --- lo que la mesa le cuenta a las reglas, como `prueba.gd:_conectar_prueba`
	# (y la pieza como la pondrá la escena de la demo en `_golpe`).
	var golpe := func(tipo: String, dato: Variant, donde: Vector2) -> void:
		reglas.pieza = ReglasNoche.clave_de(tipo, dato, donde)
		reglas.golpe(tipo)
		reglas.pieza = ""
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
	mesa.rampa_salida.connect(func(_p: Vector2, i: int) -> void: reglas.completa_rail(nombres[i]))
	mesa.rampa_fallada.connect(func(_p: Vector2, i: int, _r: float) -> void: reglas.falla_rail(nombres[i]))
	mesa.rampa_devuelta.connect(func(_p: Vector2, i: int) -> void: reglas.falla_rail(nombres[i]))
	mesa.bola_drenada.connect(func() -> void:
		st["pide"] = true
		reglas.drena())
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
	return resultado(k, reglas, t_fuera, t_abside, not reglas.terminada, tope_min, segundos,
		horas_toque)

## `prueba.gd:_bola_en_saque`.
static func _bola_en_saque(mesa: MesaGrande) -> bool:
	var b: Bola = mesa.bolas[0]
	if not b.viva or b.en_carril:
		return true
	return b.rampa >= 0 and mesa.rampas[b.rampa].nombre == "lanzadera"

## Lo que se guarda de una noche (lo usa también `repetir.gd`). `segundos`: los
## de vela de cada toque, en orden, y `horas_toque`, las horas que cumplió cada
## uno; con ellos y los cortes de [sonido] del fichero se cuenta de qué tamaño fue
## cada campanada.
static func resultado(k: int, reglas: ReglasNoche, t_fuera: float, t_abside: float,
		cortada: bool, tope_min: float, segundos: Array = [], horas_toque: Array = []) -> Dictionary:
	var toques: Array = []
	for x in reglas.instantes_toque:
		toques.append(float(x))
	var horas: Array = []
	for x in reglas.instantes_hora:
		horas.append(float(x))
	return {"k": k, "dur": float(reglas.reloj), "reloj_juego": float(reglas.reloj_juego),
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
			var clave := "%s|%s|%s|%s" % [str(r.get("k", "")), str(r.get("acierto", "")),
				str(r.get("huella", "")), str(r.get("fuente", ""))]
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

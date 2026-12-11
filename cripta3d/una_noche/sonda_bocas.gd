extends SceneTree

## SONDA DE «LAS BOCAS QUE ARDEN» (UNA NOCHE, `mundo/railes.gd` de la demo). La
## escena entera, con ventana y a 60 fotogramas fijos:
##
##     python -X utf8 cripta3d/herramientas/godot3d.py crudo --tiempo 900 --lineas 0 -- \
##         --path C:/dev/tilt-os-3d --windowed --fixed-fps 60 \
##         --script res://cripta3d/una_noche/sonda_bocas.gd -- \
##         --numeros=C:/ruta/fuera/numeros_bocas.cfg --registro=C:/ruta/fuera/grab \
##         --sin-pausa-foco [--mis-capturas=C:/ruta/fuera] [--railes=C:/ruta/mutante.gd]
##
## `--numeros=` y `--registro=` tienen que estar FUERA del repo: la sonda escribe
## ahí su fichero de números (una copia de `numeros.cfg` con otro [tocan] y otro
## `[sala] bocas_arden`) y la escena graba ahí la noche que juega. La escena lo
## relee como al empezar una noche (`_releer`, `_aplicar_numeros`), así que se
## prueba el camino entero: del fichero a las reglas y de ahí a la luz.
## `--railes=` carga otro `railes.gd` en lugar del de la demo (para ver fallar la
## sonda con roturas hechas adrede, en copias fuera del repo).
##
## Lo que comprueba, leyendo lo que se DIBUJA (las listas y el color que lleva el
## material de cada flecha), no lo que el módulo cree:
##   (a) hay flecha en GALERÍA, TOBOGÁN, CORO, CATACUMBA y ALTAR, cada una con sus
##       materiales colgados en una malla, la del ALTAR en su boca; y no en la
##       ESCALINATA ni en la ESCALERA;
##   (b) sin armar, ninguna arde (con el [tocan] de serie y con otros);
##   (c) armada, arden EXACTAMENTE las de [tocan], con varios [tocan] distintos
##       del de serie (las cuentas esperadas van escritas a mano);
##   (d) con `[sala] bocas_arden = false`, lo de antes: sin armar, todas en reposo;
##       armada, todas más deprisa y por igual, en ámbar;
##   (e) la luz de la flecha que arde sigue el latido del disco de la campana
##       (el del material del disco, cuadro a cuadro), y ese latido se mueve.
## Y deja capturas: reposo, armada con la bola abajo, armada con la bola arriba y
## con otro [tocan].
##
## Imprime «FALLO: …» por fallo, «DATO: …» y al final
## «sonda_bocas: N comprobaciones, F fallos».

const UnaNoche := preload("res://cripta3d/una_noche/una_noche.gd")
const Prueba := preload("res://cripta3d/prueba/prueba.gd")
const ESCENA := "res://cripta3d/una_noche/una_noche.tscn"
const CFG_REPO := "res://cripta3d/una_noche/numeros.cfg"
const RUTA_RAILES := "res://cripta3d/una_noche/mundo/railes.gd"
const REPO := "C:/dev/tilt-os-3d"
const FPS := 60.0

## Las flechas que tiene que haber, y las que no.
const CON_FLECHA := ["orbita", "cometa", "estacion", "gusano", "altar"]
const SIN_FLECHA := ["escalinata", "bajada", "lanzadera"]
## Dónde cae la placa del ALTAR, en px de mesa, escrito a mano: su boca (250, 424)
## 18 px hacia atrás por su primer tramo, que va hacia (268, 404), en línea con
## ella: (250 − 12,1, 424 + 13,3). A 53 px del centro del disco del ábside
## (centro (188, 456), radio 38). (Antes iba a 22 px y 34 a la derecha, en
## (260,6, 463,0), porque el disco de entonces pisaba la boca.)
const ALTAR_PLACA := Vector2(237.9, 437.3)

## LO QUE SE ESPERA, A MANO. Las casillas de una flecha:
## en reposo (y las que no arden): reposo 0,10 · ola 0,75 · 0,7 olas/s · charco
## 0,30 · energía 4 · ámbar de siempre (NARANJA hacia ORO, 35 %);
const REPOSO := {"corre": 0.75, "velocidad": 0.7, "reposo": 0.10, "charco": 0.30, "energia": 4.0,
	"fuerza": 0.55}
const AMBAR := Color(0.899, 0.557, 0.271)
const CHARCO_AMBAR := Color(0.896, 0.571, 0.265)
const CENTRO := Color(0.969, 0.847, 0.420)   # ORO_CLARO
## ardiendo: ola 1,2 · 2,4 olas/s · reposo de 0,45 a 0,85 · charco de 1,2 a
## 1,8, con fuerza 0,9 · energía 7 · ascua (NARANJA hacia ROJO_LUZ, 60 %; el
## charco, 40 %) y el centro naranja claro (ORO_CLARO hacia NARANJA, 55 %);
const ARDE := {"corre": 1.2, "velocidad": 2.4, "energia": 7.0, "fuerza": 0.9}
const ASCUA := Color(0.832, 0.376, 0.257)
const CHARCO_ASCUA := Color(0.858, 0.420, 0.268)
const CENTRO_ASCUA := Color(0.936, 0.659, 0.348)
## lo de antes con la campana armada (`bocas_arden = false`): ola 1,10 · 1,6
## olas/s · reposo 0,10 · charco 0,60, todas por igual. Y el reposo de las
## bombillas de cada raíl: 0,13, y 0,20 si sube (todas, antes; solo las que la
## tocan, ahora).
const ANTES_ARMADA := {"corre": 1.10, "velocidad": 1.6, "reposo": 0.10, "charco": 0.60, "energia": 4.0,
	"fuerza": 0.55}

## Dónde se sujeta la bola: abajo, en la nave, entre los tirachinas (no tapa
## ninguna flecha); arriba, en el ábside, a la izquierda.
const BOLA_ABAJO := Vector2(200.0, 1140.0)
const BOLA_ARRIBA := Vector2(120.0, 420.0)

var inst: UnaNoche = null
var _ruta_cfg := ""
var _registro := ""
var _capturas := ""
var _railes_otro := ""
var _n := 0
var _fallos := 0
var _idx: Dictionary = {}
var _cfg_repo := ""
## La bola sujeta en este sitio (Vector2.INF: suelta).
var _sujeta := Vector2.INF

func _initialize() -> void:
	_correr()

# ------------------------------------------------------------------ utilidades

func _ok(cond: bool, que: String) -> void:
	_n += 1
	if not cond:
		_fallos += 1
		print("FALLO: " + que)

func _dato(texto: String) -> void:
	print("DATO: " + texto)

func _tecla(k: Key, pulsada: bool) -> void:
	var ev := InputEventKey.new()
	ev.physical_keycode = k
	ev.keycode = k
	ev.pressed = pulsada
	Input.parse_input_event(ev)

func _cuadros(n: int) -> void:
	for _i in n:
		await process_frame

func _segundos(s: float) -> void:
	await _cuadros(int(ceil(s * FPS)))

func _pulsar(k: Key) -> void:
	_tecla(k, true)
	await process_frame
	_tecla(k, false)

func _capturar(nombre: String) -> void:
	if _capturas == "":
		return
	await RenderingServer.frame_post_draw
	var img := root.get_texture().get_image()
	var ruta := _capturas.path_join(nombre + ".png")
	img.save_png(ruta)
	_dato("captura %s (%dx%d)" % [ruta, img.get_width(), img.get_height()])

## Antes de cada paso de la física, la bola vuelve a su sitio, quieta.
func _sujetar() -> void:
	if inst == null or _sujeta == Vector2.INF:
		return
	var b = inst.mesa.bolas[0]
	b.pos = _sujeta
	b.vel = Vector2.ZERO
	b.en_carril = false
	b.rampa = -1

func _fuera_del_repo(ruta: String) -> bool:
	var r := ruta.replace("\\", "/").to_lower()
	return r != "" and not r.begins_with(REPO.to_lower()) and not r.begins_with("res://")

# ------------------------------------------------------------ el fichero de números

## Una copia de `numeros.cfg` con el [tocan] cambiado por `tocan` (nombre → bool;
## lo que no esté, no toca) y, si `arden` no es null, `[sala] bocas_arden`. Devuelve
## false si no se puede (no hay `[sala] bocas_arden` que cambiar).
func _escribir_cfg(tocan: Dictionary, arden: Variant = null) -> bool:
	var salida := PackedStringArray()
	var seccion := ""
	var puesto_arden := false
	for linea in _cfg_repo.split("\n"):
		var l := linea.strip_edges()
		if l.begins_with("["):
			if seccion == "tocan":
				for k: String in tocan:
					salida.append("%s = %s" % [k, "true" if bool(tocan[k]) else "false"])
			seccion = l.trim_prefix("[").get_slice("]", 0).strip_edges()
			salida.append(linea)
			continue
		var es_clave := l != "" and not l.begins_with(";") and l.find("=") > 0
		if seccion == "tocan" and es_clave:
			continue
		if seccion == "sala" and es_clave and arden != null \
				and l.get_slice("=", 0).strip_edges() == "bocas_arden":
			salida.append("bocas_arden = %s" % ("true" if bool(arden) else "false"))
			puesto_arden = true
			continue
		salida.append(linea)
	if seccion == "tocan":
		for k: String in tocan:
			salida.append("%s = %s" % [k, "true" if bool(tocan[k]) else "false"])
	var f := FileAccess.open(_ruta_cfg, FileAccess.WRITE)
	f.store_string("\n".join(salida))
	f.close()
	return arden == null or puesto_arden

## El [tocan] de serie, leído del texto de `numeros.cfg` (no del código).
func _tocan_de_serie() -> Dictionary:
	var t := {}
	var seccion := ""
	for linea in _cfg_repo.split("\n"):
		var l := linea.strip_edges()
		if l.begins_with("["):
			seccion = l.trim_prefix("[").get_slice("]", 0).strip_edges()
		elif seccion == "tocan" and l != "" and not l.begins_with(";") and l.find("=") > 0:
			t[l.get_slice("=", 0).strip_edges()] = l.get_slice("=", 1).strip_edges() == "true"
	return t

## Relee los números como al empezar una noche. Devuelve el error ("" si ninguno).
func _releer() -> String:
	inst.call("_releer")
	inst.call("_aplicar_numeros")
	return str(inst.get("_error_cfg"))

# ------------------------------------------------------------- lo que se dibuja

func _railes() -> Object:
	return inst._mundo_n.modulos.get("railes")

## Lo que lleva el material de la flecha de `nombre`: {corre, velocidad, reposo,
## charco, energia, ambar, charco_color, cuerpo (reposo de las bombillas de su
## raíl)}. Vacío si no tiene.
func _flecha(nombre: String) -> Dictionary:
	var rl := _railes()
	var luz_de: Variant = rl.get("_luz_de")
	if not (luz_de is Dictionary) or not (luz_de as Dictionary).has(nombre):
		return {}
	var luz: ShaderMaterial = luz_de[nombre]
	var charco: ShaderMaterial = (rl.get("_charco_flecha") as Dictionary)[nombre]
	var i: int = _idx[nombre]
	var f := 8 + i
	return {
		"corre": float(luz.get_shader_parameter("corre")[f]),
		"velocidad": float(luz.get_shader_parameter("velocidad")[f]),
		"reposo": float(luz.get_shader_parameter("reposo")[f]),
		"cuerpo": float(luz.get_shader_parameter("reposo")[i]),
		"energia": float(luz.get_shader_parameter("energia")),
		"ambar": luz.get_shader_parameter("luz_ambar"),
		"centro": luz.get_shader_parameter("luz_clara"),
		"fuerza": float(charco.get_shader_parameter("fuerza")) if charco.get_shader_parameter("fuerza") != null else 0.55,
		"charco": float(charco.get_shader_parameter("luz")[f]),
		"charco_color": charco.get_shader_parameter("color"),
	}

## El reposo de las bombillas del raíl `nombre`, en el material de siempre.
func _cuerpo(nombre: String) -> float:
	var luces: ShaderMaterial = _railes().get("_luces")
	return float(luces.get_shader_parameter("reposo")[int(_idx[nombre])])

static func _cerca(a: float, b: float, tol: float = 0.002) -> bool:
	return absf(a - b) <= tol

static func _color_cerca(a: Variant, b: Color, tol: float = 0.01) -> bool:
	if not (a is Color):
		return false
	var c: Color = a
	return absf(c.r - b.r) <= tol and absf(c.g - b.g) <= tol and absf(c.b - b.b) <= tol

func _texto(d: Dictionary) -> String:
	if d.is_empty():
		return "(sin flecha)"
	return "ola %.3f · %.2f olas/s · reposo %.3f · charco %.3f · energía %.2f · color %s" % [
		d["corre"], d["velocidad"], d["reposo"], d["charco"], d["energia"], str(d["ambar"])]

func _en_reposo(d: Dictionary) -> bool:
	return not d.is_empty() and _cerca(d["corre"], REPOSO["corre"]) \
		and _cerca(d["velocidad"], REPOSO["velocidad"]) and _cerca(d["reposo"], REPOSO["reposo"]) \
		and _cerca(d["charco"], REPOSO["charco"]) and _cerca(d["energia"], REPOSO["energia"]) \
		and _color_cerca(d["ambar"], AMBAR) and _color_cerca(d["charco_color"], CHARCO_AMBAR) \
		and _color_cerca(d["centro"], CENTRO) and _cerca(d["fuerza"], REPOSO["fuerza"])

func _ardiendo(d: Dictionary) -> bool:
	return not d.is_empty() and _cerca(d["corre"], ARDE["corre"]) \
		and _cerca(d["velocidad"], ARDE["velocidad"]) and _cerca(d["energia"], ARDE["energia"]) \
		and d["reposo"] >= 0.45 - 0.002 and d["reposo"] <= 0.85 + 0.002 \
		and d["charco"] >= 1.2 - 0.002 and d["charco"] <= 1.8 + 0.002 \
		and _color_cerca(d["ambar"], ASCUA) and _color_cerca(d["charco_color"], CHARCO_ASCUA) \
		and _color_cerca(d["centro"], CENTRO_ASCUA) and _cerca(d["fuerza"], ARDE["fuerza"])

func _como_antes_armada(d: Dictionary) -> bool:
	return not d.is_empty() and _cerca(d["corre"], ANTES_ARMADA["corre"]) \
		and _cerca(d["velocidad"], ANTES_ARMADA["velocidad"]) \
		and _cerca(d["reposo"], ANTES_ARMADA["reposo"]) and _cerca(d["charco"], ANTES_ARMADA["charco"]) \
		and _cerca(d["energia"], ANTES_ARMADA["energia"]) and _color_cerca(d["ambar"], AMBAR) \
		and _color_cerca(d["charco_color"], CHARCO_AMBAR) and _color_cerca(d["centro"], CENTRO) \
		and _cerca(d["fuerza"], ANTES_ARMADA["fuerza"])

## Arden EXACTAMENTE las flechas de `esperadas`, y las demás, en reposo; y el
## reposo de las bombillas de cada raíl sube solo en los de `cuerpo_sube`.
func _mirar_arden(que: String, esperadas: Array, cuerpo_sube: Array) -> void:
	for nombre: String in CON_FLECHA:
		var d := _flecha(nombre)
		if nombre in esperadas:
			_ok(_ardiendo(d), "(c) %s: la flecha de %s tenía que arder y lleva %s" % [que, nombre, _texto(d)])
		else:
			_ok(_en_reposo(d), "(c) %s: la flecha de %s tenía que estar en reposo y lleva %s" % [que, nombre, _texto(d)])
	for nombre: String in _idx:
		if str(nombre).begins_with("sumidero"):
			continue
		var c := _cuerpo(nombre)
		var esperado := 0.20 if nombre in cuerpo_sube else 0.13
		_ok(_cerca(c, esperado), "(c) %s: el reposo de las bombillas de %s tenía que ser %.2f y es %.3f" % [
			que, nombre, esperado, c])

func _armar() -> void:
	var r = inst._reglas
	for _i in 600:
		if float(r.sonando) <= 0.0:
			break
		await process_frame
	if not bool(r.armada):
		r.entra_rail("estacion", 100.0)
		r.completa_rail("estacion")
	_ok(bool(r.armada), "la campana se ha armado a mano")

func _desarmar() -> void:
	var r = inst._reglas
	if bool(r.armada):
		r.completa_rail("orbita")
	if bool(r.armada):
		# Con un [tocan] en que no toca la GALERÍA: se desarma con un toque a mano.
		r.armada = false
		r.call("_avisar_campana")
	_ok(not bool(r.armada), "la campana se ha desarmado")

# -------------------------------------------------------------------- la sonda

func _correr() -> void:
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--numeros="):
			_ruta_cfg = arg.trim_prefix("--numeros=")
		elif arg.begins_with("--registro="):
			_registro = arg.trim_prefix("--registro=")
		elif arg.begins_with("--mis-capturas="):
			_capturas = arg.trim_prefix("--mis-capturas=")
		elif arg.begins_with("--railes="):
			_railes_otro = arg.trim_prefix("--railes=")
	if not _fuera_del_repo(_ruta_cfg) or not _fuera_del_repo(_registro) \
			or (_capturas != "" and not _fuera_del_repo(_capturas)):
		print("sonda_bocas: hacen falta --numeros= y --registro= (y --mis-capturas=, si se pone) FUERA del repo")
		print("sonda_bocas: 0 comprobaciones, 1 fallos")
		quit(1)
		return
	DirAccess.make_dir_recursive_absolute(_registro)
	if _capturas != "":
		DirAccess.make_dir_recursive_absolute(_capturas)
	if _railes_otro != "":
		var otro := load(_railes_otro)
		if otro == null:
			print("sonda_bocas: no se puede cargar --railes=%s" % _railes_otro)
			print("sonda_bocas: 0 comprobaciones, 1 fallos")
			quit(1)
			return
		otro.take_over_path(RUTA_RAILES)
		_dato("railes.gd cambiado por %s" % _railes_otro)
	_cfg_repo = FileAccess.get_file_as_string(CFG_REPO)
	var serie := _tocan_de_serie()
	_dato("[tocan] de serie en numeros.cfg: %s" % str(serie))
	_escribir_cfg(serie)
	physics_frame.connect(_sujetar)

	inst = (load(ESCENA) as PackedScene).instantiate() as UnaNoche
	root.add_child(inst)
	for _i in 3600:
		if not inst._cargando:
			break
		await process_frame
	await _cuadros(10)
	for r in inst.mesa.rampas.size():
		_idx[inst.mesa.rampas[r].nombre] = r
	_ok(str(inst.get("_error_cfg")) == "", "el fichero de números de la sonda se lee: «%s»" % str(inst.get("_error_cfg")))
	_ok(_railes() != null and _railes().get_script().resource_path == RUTA_RAILES,
		"el mundo ha cargado el railes.gd de la demo")

	# --- (a) las flechas
	for nombre: String in CON_FLECHA:
		_ok(not _flecha(nombre).is_empty(), "(a) %s tiene flecha con su material" % nombre)
	for nombre: String in SIN_FLECHA:
		_ok(_flecha(nombre).is_empty(), "(a) %s no tiene flecha" % nombre)
	_mirar_mallas()

	# --- a jugar: la D, la vela encendida (la sala con su luz) y la bola sujeta abajo
	_tecla(KEY_D, true)
	await _cuadros(2)
	_tecla(KEY_D, false)
	await _cuadros(5)
	_ok(inst._estado == Prueba.Estado.JUGANDO, "se juega (estado %d)" % inst._estado)
	inst._reglas.call("_encender")
	_sujeta = BOLA_ABAJO
	await _segundos(2.0)

	# --- (b) sin armar, con el [tocan] de serie
	var con_flecha_serie: Array = []
	for nombre: String in CON_FLECHA:
		if bool(serie.get(nombre, false)):
			con_flecha_serie.append(nombre)
	var cuerpo_serie: Array = []
	for nombre: String in serie:
		if bool(serie[nombre]):
			cuerpo_serie.append(nombre)
	_mirar_arden("de serie, sin armar", [], [])
	await _capturar("1_reposo")

	# --- (c) armada, con el [tocan] de serie: abajo y arriba
	await _armar()
	await _segundos(1.0)
	_mirar_arden("de serie, armada", con_flecha_serie, cuerpo_serie)
	await _mirar_latido()
	await _capturar("2_armada_abajo")
	_sujeta = BOLA_ARRIBA
	await _segundos(3.0)
	_mirar_arden("de serie, armada, bola arriba", con_flecha_serie, cuerpo_serie)
	_dato("cámara del ábside: alta = %s" % str(inst.get("_camara_grande").get("alta")))
	await _capturar("3_armada_arriba")
	_sujeta = BOLA_ABAJO

	# --- (c) otros [tocan], escritos a mano
	var casos := [
		["solo TOBOGÁN y CATACUMBA", {"cometa": true, "gusano": true}, ["cometa", "gusano"], ["cometa", "gusano"]],
		["CORO, ALTAR y ESCALINATA (y GALERÍA que no)", {"estacion": true, "altar": true, "escalinata": true, "orbita": false},
			["estacion", "altar"], ["estacion", "altar", "escalinata"]],
		["ninguno", {"orbita": false, "cometa": false, "estacion": false, "gusano": false, "altar": false}, [], []],
		["solo la ESCALERA (sin flecha)", {"bajada": true}, [], ["bajada"]],
	]
	var primero := true
	for caso: Array in casos:
		_escribir_cfg(caso[1])
		var err := _releer()
		_ok(err == "", "(c) %s: el fichero se lee: «%s»" % [caso[0], err])
		_ok(bool(inst._reglas.armada), "(c) %s: sigue armada" % caso[0])
		await _segundos(1.0)
		_mirar_arden(str(caso[0]) + ", armada", caso[2], caso[3])
		if primero:
			primero = false
			await _capturar("4_otro_tocan_tobogan_catacumba")

	# --- (b) sin armar, con un [tocan] que no es el de serie
	_escribir_cfg({"cometa": true, "gusano": true, "altar": true})
	_releer()
	await _desarmar()
	await _segundos(1.0)
	_mirar_arden("otro [tocan], sin armar", [], [])

	# --- (d) bocas_arden = false: lo de antes
	var hay_sala := _escribir_cfg({"cometa": true, "gusano": true}, false)
	_ok(hay_sala, "(d) numeros.cfg tiene [sala] bocas_arden para poder ponerlo a false")
	if hay_sala:
		var err := _releer()
		_ok(err == "", "(d) el fichero con bocas_arden = false se lee: «%s»" % err)
		await _segundos(1.0)
		for nombre: String in CON_FLECHA:
			var d := _flecha(nombre)
			_ok(_en_reposo(d), "(d) sin arder y sin armar, %s como siempre: %s" % [nombre, _texto(d)])
		await _armar()
		await _segundos(1.0)
		for nombre: String in CON_FLECHA:
			var d := _flecha(nombre)
			_ok(_como_antes_armada(d), "(d) sin arder y armada, %s como antes (todas por igual): %s" % [nombre, _texto(d)])
		for nombre: String in _idx:
			if str(nombre).begins_with("sumidero"):
				continue
			_ok(_cerca(_cuerpo(nombre), 0.20), "(d) sin arder y armada, el reposo de las bombillas de %s sube a 0,20 como antes: %.3f" % [
				nombre, _cuerpo(nombre)])
		await _capturar("5_sin_arder_armada")

	print("sonda_bocas: %d comprobaciones, %d fallos" % [_n, _fallos])
	quit(0 if _fallos == 0 else 1)

## (e) EL LATIDO ES EL DEL DISCO. Durante 48 cuadros repartidos en 5,6 s (más de seis
## latidos), lo que lleva la flecha ardiendo (su reposo, 0,45 + 0,40 · latido, y su
## charco, 1,2 + 0,6 · latido; escritos a mano) se calcula con el latido que lleva
## el material DEL DISCO ese mismo cuadro, no con el que cree tener el módulo de
## las flechas: si se desfasan o van a otro reloj, esto falla. Y que el latido se
## mueva de verdad (que no se quede quieto en un valor).
func _mirar_latido() -> void:
	var disco: Object = inst._mundo_n.modulos.get("disco")
	_ok(disco != null, "(e) hay un disco con el que comparar el latido")
	if disco == null:
		return
	var mat: ShaderMaterial = disco.get("_mat")
	var peor := 0.0
	var minimo := 1.0
	var maximo := 0.0
	for _i in 48:
		await _cuadros(7)
		var late := float(mat.get_shader_parameter("latido"))
		var d := _flecha("estacion")
		peor = maxf(peor, absf(float(d["reposo"]) - (0.45 + 0.40 * late)))
		peor = maxf(peor, absf(float(d["charco"]) - (1.2 + 0.6 * late)))
		minimo = minf(minimo, late)
		maximo = maxf(maximo, late)
	_ok(peor < 0.001, "(e) la luz de la flecha ardiendo sigue el latido del DISCO: la mayor diferencia es %.4f" % peor)
	_ok(minimo < 0.1 and maximo > 0.9, "(e) el latido del disco se mueve de verdad: de %.2f a %.2f" % [minimo, maximo])

## (a) Cada flecha tiene sus dos materiales colgados en alguna malla del mundo, y
## las bombillas del ALTAR están en su boca.
func _mirar_mallas() -> void:
	var rl := _railes()
	var luz_de: Dictionary = rl.get("_luz_de")
	var charcos: Dictionary = rl.get("_charco_flecha")
	var vistos: Dictionary = {}
	var altar := Vector3.INF
	for nodo in inst._mundo_n.find_children("*", "MeshInstance3D", true, false):
		var mi := nodo as MeshInstance3D
		var malla := mi.mesh as ArrayMesh
		if malla == null:
			continue
		for s in malla.get_surface_count():
			var m := malla.surface_get_material(s)
			for nombre: String in luz_de:
				if m == luz_de[nombre]:
					vistos["luz@" + nombre] = true
					if nombre == "altar":
						var v: PackedVector3Array = malla.surface_get_arrays(s)[Mesh.ARRAY_VERTEX]
						var suma := Vector3.ZERO
						for p in v:
							suma += mi.global_transform * p
						altar = suma / maxf(float(v.size()), 1.0)
				if m == charcos.get(nombre):
					vistos["charco@" + nombre] = true
	for nombre: String in CON_FLECHA:
		_ok(vistos.has("luz@" + nombre), "(a) las bombillas de la flecha de %s están en una malla" % nombre)
		_ok(vistos.has("charco@" + nombre), "(a) el charco de la flecha de %s está en una malla" % nombre)
	var px := Vector2(altar.x, altar.z) / 0.01
	_ok(altar != Vector3.INF and px.distance_to(ALTAR_PLACA) < 8.0 and altar.y < 0.03,
		"(a) las bombillas del ALTAR están en su boca, a ras de suelo: se esperaba cerca de %s y están en %s (altura %.3f)" % [
		str(ALTAR_PLACA), str(px), altar.y])

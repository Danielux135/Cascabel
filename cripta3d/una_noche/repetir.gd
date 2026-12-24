extends SceneTree

## REPETIR GRABACIONES CON LAS REGLAS DE LA DEMO. Lee grabaciones de la prueba o
## de la demo (los `.csv` de `prueba/telemetria.gd`) y pasa sus sucesos por la
## `ReglasNoche` DE VERDAD, sin copiar ninguna regla. No es una prueba: imprime.
##
## Dos usos:
##
##   --cruzar        repite cada noche grabada y la compara con lo que el juego
##                   apuntó: cada toque (`n_toca`: raíl, repique y segundos), cada
##                   hora (`n_hora`), el alba (`n_alba`), cuándo se encendió la vela
##                   (`n_luz`), cómo iba la vela cada 5 s (`n_vela`) y el final
##                   (`n_fin`); con las mejoras encendidas, también cada oferta
##                   (`n_oferta`: número, sitios y lo que ofrecen) y cada mejora
##                   cogida (`n_mejora`: mejora, sitio y número de oferta), en orden
##                   (sin esos renglones ni mejoras, la salida es la de siempre).
##                   Si la noche trae `n_reparto` (las mejoras que cerraba el libro y las
##                   que iban las primeras), se repite con ese reparto.
##                   Si trae `n_libro` (se jugó con el libro), se repite CON el libro,
##                   que empieza como dice ese renglón, y se comparan las misiones
##                   cobradas (`n_mision`) y la cera (`n_cera`). Lo que pedía cada misión
##                   sale de sus renglones `n_pide`, no de `misiones.cfg`: así se cruza
##                   aunque ese fichero haya cambiado después, falte o esté mal. Solo hace
##                   falta si la noche tenía misiones a la vista y no trae ningún `n_pide`.
##                   Es lo que dice si la repetición es fiel. Acaba con
##                   «cruce: N noches, D diferencias» y, si alguna grabación no se
##                   cruzó (otra huella, sin números, no es de la demo), «, S SIN
##                   CRUZAR». Sale con código 1 si hay diferencias o alguna sin
##                   cruzar, y con 0 si no. Si no llega a cruzar nada (no hay
##                   grabaciones, o el --numeros= no se puede leer), también
##                   sale con 1: quien mire solo el código no lo da por bueno.
##   --remuestrear   parte las grabaciones en BOLAS (de saque a bola perdida, con
##                   sus sucesos y sus tiempos), las sortea con reposición y semilla
##                   fija hasta que la vela se apaga, y da el resumen de
##                   `sonda_noches.gd`. Es una ESTIMACIÓN hecha con pocas bolas, y
##                   lo dice siempre: con cuántas bolas y segundos de juego cuenta.
##
##     python cripta3d/herramientas/godot3d.py guion res://cripta3d/una_noche/repetir.gd --tiempo 600 --lineas 0 -- --cruzar --grabaciones=C:/ruta/noche.csv --reglas-de-hoy
##     ... -- --cruzar --grabaciones=C:/carpeta [--numeros=RUTA]
##     ... -- --remuestrear --grabaciones=C:/ruta/aire.csv --numeros=RUTA [--noches=1000 --semilla=0 --tope=45 --hilos=3]
##
## OPCIONES (detrás de `--`)
##   --grabaciones=RUTA   un `.csv` o una carpeta (todos sus `.csv`)
##   --numeros=RUTA       el fichero de números. Sin él: al remuestrear, `numeros.cfg`
##                        del repo; al cruzar, los de la CABECERA de cada grabación
##                        (sus líneas «# n.»), y se comprueba que dan su misma huella.
##                        Así una noche se cruza aunque el fichero haya cambiado después.
##   --reglas-de-hoy      sin aplicar números: las reglas de la prueba (`noche.gd`),
##                        con la subida de precio de la cabecera de cada grabación
##   --noches=N --semilla=S --tope=MIN --hilos=H   (remuestrear) 1000 · 0 · 45 · 3
##   --datos=FICHERO      (remuestrear) una línea por noche, como `sonda_noches.gd`
##
## CÓMO SE REPITE. La escena (`prueba/prueba.gd:_physics_process`) avanza a tics
## de 1/`fisica_hz` s y apunta cada suceso con el reloj del tic en que pasa: todo
## lo que la mesa cuenta dentro de un tic llega a las reglas ANTES de que la noche
## avance ese tic. Aquí se hace igual, tic a tic (1/120 s): los sucesos de un tic,
## «en el saque» y `avanzar`. «En el saque» se saca de los sucesos como lo mira la
## escena: desde `saque` (o la bola perdida) hasta que la bola sale del
## CAMPANARIO (`r_out lanzadera`). Cada golpe lleva su pieza
## (`ReglasNoche.clave_de`) con el dato y el sitio que la escena apunta.

const ReglasNoche := preload("res://cripta3d/una_noche/reglas_noche.gd")
const Numeros := preload("res://cripta3d/una_noche/numeros.gd")
const MesaGrande := preload("res://cripta3d/grande/mesa_grande.gd")
const SondaNoches := preload("res://cripta3d/una_noche/sonda_noches.gd")
const LibroNoche := preload("res://cripta3d/una_noche/libro_noche.gd")

const HZ := 120.0
const TOL_T := 0.01
const TOL_SEG := 0.01
const TOL_SOLTADO := 0.1
const TOL_FIN := 0.05
## «n_vela» va redondeado: la vela y las ánimas a 0,1 y el repique a 1.
const TOL_VELA := 0.1
const TOL_REPIQUE := 1.0
## Las diferencias que se escriben de cada noche (se cuentan todas).
const MAX_ESCRITAS := 40
const MOSTRAR_NOCHES := 20

## Los sucesos que mueven las reglas. `toque` (la pala) solo mueve algo con las
## mejoras encendidas: corta los braseros seguidos.
const DE_REGLAS := ["bumper", "sling", "diana", "banco", "torno", "plat_in", "r_in", "r_out",
	"r_fail", "r_dev", "drena", "saque", "toque"]

## raíl → velocidad de escape, para una entrada apuntada sin su cociente.
var _escape := {}
## Al cruzar: las ofertas y las mejoras cogidas comparadas (solo con las mejoras encendidas).
var _ofertas_cruzadas := 0
var _mejoras_cruzadas := 0
## Y las noches con libro, y sus misiones y sus renglones de cera comparados.
var _libros_cruzados := 0
var _misiones_cruzadas := 0
var _ceras_cruzadas := 0

func _init() -> void:
	var cruzar := false
	var remuestrear := false
	var grabaciones := ""
	var ruta := ""
	var de_hoy := false
	var noches := 1000
	var semilla := 0
	var tope_min := SondaNoches.TOPE_MIN
	var hilos := 3
	var datos := ""
	for arg in OS.get_cmdline_user_args():
		if arg == "--cruzar":
			cruzar = true
		elif arg == "--remuestrear":
			remuestrear = true
		elif arg.begins_with("--grabaciones="):
			grabaciones = arg.trim_prefix("--grabaciones=")
		elif arg.begins_with("--numeros="):
			ruta = arg.trim_prefix("--numeros=")
		elif arg == "--reglas-de-hoy":
			de_hoy = true
		elif arg.begins_with("--noches="):
			noches = maxi(int(arg.trim_prefix("--noches=")), 1)
		elif arg.begins_with("--semilla="):
			semilla = maxi(int(arg.trim_prefix("--semilla=")), 0)
		elif arg.begins_with("--tope="):
			tope_min = maxf(float(arg.trim_prefix("--tope=")), 0.1)
		elif arg.begins_with("--hilos="):
			hilos = clampi(int(arg.trim_prefix("--hilos=")), 1, 8)
		elif arg.begins_with("--datos="):
			datos = arg.trim_prefix("--datos=")
	if cruzar == remuestrear or grabaciones == "":
		print("repetir: hace falta --cruzar o --remuestrear (uno), y --grabaciones=RUTA")
		quit()
		return
	var mesa: MesaGrande = MesaGrande.new()
	for r in mesa.rampas:
		_escape[r.nombre] = r.velocidad_escape if r.velocidad_escape > 0.0 else mesa.p.carga_escape_llano
	var ficheros := _ficheros(grabaciones)
	if ficheros.is_empty():
		print("repetir: no hay grabaciones en ", grabaciones)
		# Al cruzar, no haber cruzado nada no es un cruce bueno.
		quit(1 if cruzar else 0)
		return
	var n: Numeros = null
	# Al cruzar sin --numeros, cada grabación trae los suyos en la cabecera.
	var de_cabecera := cruzar and ruta == "" and not de_hoy
	if not de_hoy and not de_cabecera:
		n = Numeros.new()
		if ruta == "":
			ruta = Numeros.RUTA_POR_DEFECTO
		if not n.leer(ruta):
			print("NO SE PUEDEN LEER LOS NÚMEROS: ", n.error)
			quit(1 if cruzar else 0)
			return
	if cruzar:
		quit(_cruzar(ficheros, n, ruta, de_cabecera))
		return
	_remuestrear(ficheros, n, ruta, noches, semilla, tope_min, hilos, datos)
	quit()

# ===================================================================== leer

func _ficheros(ruta: String) -> PackedStringArray:
	var lista := PackedStringArray()
	if ruta.get_extension().to_lower() == "csv":
		if FileAccess.file_exists(ruta):
			lista.append(ruta)
		return lista
	var d := DirAccess.open(ruta)
	if d == null:
		return lista
	for f in d.get_files():
		if f.get_extension().to_lower() == "csv":
			lista.append(ruta.path_join(f))
	lista.sort()
	return lista

## {"ruta", "nombre", "meta": {clave: texto}, "eventos": [[t, tramo, tipo, a, b, c], …]}.
## Lee como `resultados.py:leer`: la cabecera hasta la línea de columnas y los
## renglones de siete campos.
static func leer(ruta: String) -> Dictionary:
	var meta := {}
	var eventos: Array = []
	var columnas := false
	var texto := FileAccess.get_file_as_string(ruta).trim_prefix(char(0xFEFF))
	for bruta in texto.split("\n"):
		var linea := bruta.trim_suffix("\r")
		if linea.strip_edges() == "":
			continue
		if linea.begins_with("#"):
			var cuerpo := linea.substr(1).strip_edges()
			var i := cuerpo.find("=")
			if i > 0 and not columnas:
				var k := cuerpo.substr(0, i).strip_edges()
				if k != "pieza" and k != "zona" and k != "campo":
					meta[k] = cuerpo.substr(i + 1).strip_edges()
			continue
		if linea.begins_with("t;tramo;tipo"):
			columnas = true
			continue
		var p := linea.split(";")
		if p.size() != 7 or not p[0].is_valid_float() or p[2] == "":
			continue
		eventos.append([float(p[0]), p[1], p[2], p[3], p[4], p[5]])
	return {"ruta": ruta, "nombre": ruta.get_file(), "meta": meta, "eventos": eventos}

## Los tramos, como `resultados.py:partir_tramos`: {"clave", "modo", "t0",
## "eventos", "fin"} (fin = el renglón de `tramo_fin`, o [] si se cortó).
static func tramos(eventos: Array) -> Array:
	var lista: Array = []
	var cur: Dictionary = {}
	for ev: Array in eventos:
		var tipo: String = ev[2]
		var clave: String = ev[1]
		if tipo == "tramo_ini":
			if not cur.is_empty():
				lista.append(cur)
			cur = {"clave": clave, "modo": str(ev[3]) if str(ev[3]) != "" else clave.rstrip("0123456789"),
				"t0": float(ev[0]), "eventos": [], "fin": []}
			continue
		if cur.is_empty() or (clave != "" and clave != str(cur["clave"])):
			if not cur.is_empty():
				lista.append(cur)
			cur = {"clave": clave, "modo": clave.rstrip("0123456789"), "t0": float(ev[0]),
				"eventos": [], "fin": []}
		if tipo == "tramo_fin":
			cur["fin"] = ev
			lista.append(cur)
			cur = {}
			continue
		(cur["eventos"] as Array).append(ev)
	if not cur.is_empty():
		lista.append(cur)
	return lista

# ===================================================================== aplicar

## Un suceso de la grabación, a las reglas. `st["saque"]` lleva si la bola está
## en el saque.
func _aplicar(reglas: ReglasNoche, ev: Array, st: Dictionary) -> void:
	var a: String = ev[3]
	var b: String = ev[4]
	var c: String = ev[5]
	match str(ev[2]):
		"bumper", "sling":
			_golpe(reglas, str(ev[2]), "", _sitio(a, b))
		"diana":
			_golpe(reglas, "diana", _entero(a), _sitio(b, c))
		"banco":
			_golpe(reglas, "banco", _entero(a), Vector2.INF)
		"torno":
			_golpe(reglas, "torno", _entero(a), Vector2.INF)
		"plat_in":
			_golpe(reglas, "sarcofago", _entero(a), Vector2.INF)
		"r_in":
			reglas.entra_rail(a, _ratio2(a, b, c))
		"r_out":
			reglas.completa_rail(a)
			if a == "lanzadera":
				st["saque"] = false
		"r_fail":
			reglas.falla_rail(a)
		"r_dev":
			reglas.falla_rail(a)
			if a == "lanzadera":
				st["saque"] = false
		"drena":
			reglas.drena()
			st["saque"] = true
		"saque":
			reglas.saque()
			st["saque"] = true
		"toque":
			# La pala: solo cuenta con las mejoras encendidas (corta los braseros seguidos).
			reglas.toca_pala()

static func _golpe(reglas: ReglasNoche, tipo: String, dato: Variant, donde: Vector2) -> void:
	reglas.pieza = ReglasNoche.clave_de(tipo, dato, donde)
	reglas.banco_golpe = ReglasNoche.banco_de(tipo, dato)
	reglas.golpe(tipo)
	reglas.pieza = ""
	reglas.banco_golpe = -1

static func _sitio(x: String, y: String) -> Vector2:
	if x.is_valid_float() and y.is_valid_float():
		return Vector2(float(x), float(y))
	return Vector2.INF

static func _entero(a: String) -> Variant:
	return int(a) if a.is_valid_int() else a

## El cociente de la entrada: el apuntado con seis decimales, o si no lo hay, la
## velocidad apuntada entre la de escape de ese raíl, al cuadrado.
func _ratio2(rail: String, v: String, r2: String) -> float:
	if r2.is_valid_float():
		return float(r2)
	if v.is_valid_float():
		var e := float(_escape.get(rail, 900.0))
		return pow(float(v) / maxf(e, 1.0), 2.0)
	return 0.0

## Los números con los que se jugó una grabación de la demo, rehechos de las
## líneas «# n.seccion.clave=valor» de su cabecera (los sí/no van como 1/0); null
## si no las trae o alguna no se entiende. No pasan por `Numeros.leer` (son los
## que el juego ya usó): quien llama compara su huella con la apuntada.
static func numeros_de_cabecera(meta: Dictionary) -> Numeros:
	var v := {}
	for k: String in meta:
		if not k.begins_with("n."):
			continue
		var clave := k.substr(2)
		var s := clave.get_slice(".", 0)
		var c := clave.get_slice(".", 1)
		var texto := str(meta[k]).strip_edges()
		var tipo := -1
		if Numeros.CERRADAS.has(s) and (Numeros.CERRADAS[s] as Dictionary).has(c):
			tipo = int(Numeros.CERRADAS[s][c])
		elif Numeros.DE_RAILES.has(s):
			tipo = int(Numeros.DE_RAILES[s])
		if tipo < 0 or not texto.is_valid_float():
			return null
		v[clave] = (float(texto) != 0.0) if tipo == Numeros.SI_NO else float(texto)
	if v.is_empty():
		return null
	var n := Numeros.new()
	n.valores = v
	n.ruta = "la cabecera"
	return n

func _reglas(n: Numeros, meta: Dictionary) -> ReglasNoche:
	var reglas: ReglasNoche = ReglasNoche.new()
	if n != null:
		reglas.aplicar(n)
	else:
		var s := str(meta.get("subida_precio", "1.2"))
		reglas.subida_precio = float(s) if s.is_valid_float() else 1.2
	reglas.reiniciar()
	reglas.empezar_con({})
	return reglas

## El libro de una noche grabada: empieza con lo que dicen sus renglones `n_libro` [a la
## vista, fáciles, cera que ya tenía] y `n_pide` (las misiones). Las mejoras cerradas y las
## primeras NO salen de aquí, sino de `n_reparto`. Sin números (`--reglas-de-hoy`) no hay
## libro que repetir. Una noche grabada SIN libro (su lista de misiones estaba mal) no despertó
## nada: `_reglas` la empezó con uno, y con `cera_prestada` habría despertado cosas; ya sin
## libro, `empezar_con` lo deshace.
func _poner_libro(reglas: ReglasNoche, n: Numeros, g_libro: Array, g_pide: Array[Dictionary]) -> void:
	reglas.libro = null
	if n == null or g_libro.is_empty():
		reglas.empezar_con({})
		return
	var l := libro_de(n, g_libro, g_pide, reglas.ruta_misiones)
	reglas.libro = l
	reglas.empezar_con(estado_de(l, g_libro))

## El libro con las misiones de esa noche, sin empezar. De `misiones.cfg` solo salen si había
## alguna a la vista y no hay ningún `n_pide`. Sin ninguna a la vista (ya las tenía todas),
## una de relleno, que `estado_de` da por cumplida: el libro está abierto, no enseña nada y
## cuenta la cera de las horas, como aquella noche.
static func libro_de(n: Numeros, g_libro: Array, g_pide: Array[Dictionary], ruta_misiones: String) -> LibroNoche:
	var l := LibroNoche.new()
	l.aplicar(n)
	l.misiones = g_pide.duplicate()
	if g_pide.is_empty() and str(g_libro[0]) == "":
		l.misiones.append(LibroNoche.mision_de_renglon("ninguna", "horas+6+0", "cera:1"))
	elif g_pide.is_empty():
		l.leer_misiones(ruta_misiones)
	return l

## Lo que traía la persona aquella noche, para que el libro enseñe lo mismo que enseñó.
static func estado_de(l: LibroNoche, g_libro: Array) -> Dictionary:
	var vistas: Array = Array(str(g_libro[0]).split("+", false))
	var cumplidas: Array = []
	for m: Dictionary in l.misiones:
		if not vistas.has(m["id"]):
			cumplidas.append(m["id"])
	var fallos := {}
	for id: String in str(g_libro[1]).split("+", false):
		fallos[id] = maxi(l.facil_tras, 1)
	return {"cumplidas": cumplidas, "fallos": fallos, "cera": int(str(g_libro[2]).to_float())}

## Por qué el libro repetido no tiene las misiones de aquella noche, para decirlo junto a la
## diferencia. "" si no hay nada que decir.
static func causa_del_libro(l: LibroNoche) -> String:
	return " (la grabación no trae sus `n_pide` y el fichero de las misiones no vale: %s)" % l.error \
		if l != null and l.error != "" else ""

# ===================================================================== cruzar

## Devuelve 0 si todo se cruzó sin diferencias; 1 si hay alguna diferencia o
## alguna grabación SIN CRUZAR (y eso es el código de salida del guion).
func _cruzar(ficheros: PackedStringArray, n_fijo: Numeros, ruta: String, de_cabecera: bool) -> int:
	var con := "números %s · huella %s" % [ruta, n_fijo.huella()] if n_fijo != null \
		else "los números de la cabecera de cada grabación" if de_cabecera \
		else "las reglas de la prueba (sin números; subida de cada cabecera)"
	print("== CRUZAR · %d grabación(es) · %s ==" % [ficheros.size(), con])
	var noches := 0
	var difs := 0
	var sin_cruzar := 0      # grabaciones que se dejan sin cruzar («No la cruzo.»)
	for f in ficheros:
		var g := leer(f)
		var meta: Dictionary = g["meta"]
		var demo := str(meta.get("juego", "")).strip_edges().to_lower() == "una_noche"
		var n := n_fijo
		if de_cabecera:
			if not demo:
				print("  %s: no es una grabación de la demo; para cruzarla, --reglas-de-hoy. No la cruzo." % g["nombre"])
				sin_cruzar += 1
				continue
			n = numeros_de_cabecera(meta)
			if n == null:
				print("  %s: su cabecera no trae los números (las líneas «# n.»). No la cruzo." % g["nombre"])
				sin_cruzar += 1
				continue
			print("  %s: números rehechos de su cabecera · huella %s" % [g["nombre"], n.huella()])
		if n != null:
			if not demo:
				print("  %s: no es una grabación de la demo; para cruzarla, --reglas-de-hoy. No la cruzo." % g["nombre"])
				sin_cruzar += 1
				continue
			var h := str(meta.get("huella", ""))
			if h != n.huella():
				print("  %s: se jugó con la huella «%s» y el fichero de números tiene «%s». No la cruzo." % [
					g["nombre"], h, n.huella()])
				sin_cruzar += 1
				continue
		elif demo:
			print("  %s: es de la demo y se cruza con las reglas de la prueba: saldrán diferencias." % g["nombre"])
		var hz := float(str(meta.get("fisica_hz", "120"))) if str(meta.get("fisica_hz", "")).is_valid_float() else HZ
		var tope := float(str(meta.get("tope_noche", "-1"))) if str(meta.get("tope_noche", "")).is_valid_float() else -1.0
		for tr: Dictionary in tramos(g["eventos"]):
			if str(tr["modo"]) != "noche":
				continue
			noches += 1
			var lista := _cruzar_tramo(_reglas(n, meta), n, tr, hz, tope, "%s · %s" % [g["nombre"], tr["clave"]])
			difs += lista.size()
			for i in mini(lista.size(), MAX_ESCRITAS):
				print("      ", lista[i])
			if lista.size() > MAX_ESCRITAS:
				print("      … y %d más" % (lista.size() - MAX_ESCRITAS))
	# Lo que no se cruzó va en la última línea: «0 diferencias» de nada no es un
	# cruce bueno.
	var linea := "cruce: %d noches, %d diferencias" % [noches, difs]
	if _ofertas_cruzadas > 0 or _mejoras_cruzadas > 0:
		linea += " (con %d ofertas y %d mejoras cogidas comparadas)" % [_ofertas_cruzadas, _mejoras_cruzadas]
	if _libros_cruzados > 0:
		linea += " (con el libro en %d noches: %d misiones cobradas y %d renglones de cera comparados)" % [
			_libros_cruzados, _misiones_cruzadas, _ceras_cruzadas]
	if sin_cruzar > 0:
		linea += ", %d SIN CRUZAR" % sin_cruzar
	print(linea)
	return 1 if difs > 0 or sin_cruzar > 0 else 0

## Repite un tramo de noche y devuelve las diferencias, una por renglón.
func _cruzar_tramo(reglas: ReglasNoche, n: Numeros, tr: Dictionary, hz: float, tope: float, nombre: String) -> PackedStringArray:
	var dt := 1.0 / hz
	var t0 := float(tr["t0"])
	var tic := [0]
	var toques: Array = []     # [tic, raíl, soltado, segundos]
	var horas: Array = []      # [tic, n]
	var albas: Array = []      # tic
	var luces: Array = []      # tic
	reglas.campana_tocada.connect(func(r: String, s: float, g: float) -> void:
		toques.append([tic[0], r, s, g]))
	reglas.hora_cumplida.connect(func(h: int) -> void: horas.append([tic[0], h]))
	reglas.amanece.connect(func() -> void: albas.append(tic[0]))
	reglas.vela_encendida.connect(func() -> void: luces.append(tic[0]))
	# Las mejoras (solo encendidas): cada oferta que se abre y cada mejora que se coge.
	var ofertas: Array = []    # [número, sitios, mejoras]
	var cogidas: Array = []    # [mejora, sitio, número de oferta]
	var m = reglas.mejoras
	if m != null:
		m.oferta_abierta.connect(func(num: int) -> void:
			ofertas.append([num, "+".join(PackedStringArray(m.encendidos.keys())),
				"+".join(PackedStringArray(m.encendidos.values()))]))
		m.mejora_cogida.connect(func(mejora: String, sitio: String) -> void:
			cogidas.append([mejora, sitio, m.ofertas_hechas]))

	var por_tic := {}
	var k_max := 0
	var g_toca: Array = []
	var g_hora: Array = []
	var g_alba: Array = []
	var g_luz: Array = []
	var g_fin: Array = []
	var g_oferta: Array = []
	var g_mejora: Array = []
	var g_reparto := ["", ""]
	var g_libro: Array = []      # [a la vista, fáciles, cera que ya tenía]; vacío si no hubo libro
	var g_pide: Array[Dictionary] = []
	var g_mision: Array = []     # [tic, "misión · versión · premio"]
	var g_cera: Array = []       # [tic, "cuánta · de qué · la de la noche"]
	var con_reparto := ""
	var eventos: Array = (tr["eventos"] as Array).duplicate()
	if not (tr["fin"] as Array).is_empty():
		eventos.append(tr["fin"])
	for ev: Array in eventos:
		var k := int(round((float(ev[0]) - t0) * hz))
		k_max = maxi(k_max, k)
		if not por_tic.has(k):
			por_tic[k] = []
		(por_tic[k] as Array).append(ev)
		match str(ev[2]):
			"n_toca":
				g_toca.append([k, str(ev[3]), float(ev[4]), float(ev[5])])
			"n_hora":
				g_hora.append([k, int(ev[3])])
			"n_alba":
				g_alba.append(k)
			"n_luz":
				g_luz.append(k)
			"n_fin":
				g_fin = [k, float(ev[3]), int(ev[4]), str(ev[5]).strip_edges() == "1"]
			"n_oferta":
				g_oferta.append([int(ev[3]), str(ev[4]).strip_edges(), str(ev[5]).strip_edges()])
			"n_mejora":
				g_mejora.append([str(ev[3]).strip_edges(), str(ev[4]).strip_edges(), int(ev[5])])
			"n_reparto":
				# El reparto de esa noche: se pone abajo, antes del primer suceso.
				con_reparto = " · reparto grabado (cerradas: %s · primero: %s)" % [
					str(ev[3]).strip_edges(), str(ev[4]).strip_edges()]
				g_reparto = [str(ev[3]).strip_edges(), str(ev[4]).strip_edges()]
			"n_libro":
				g_libro = [str(ev[3]).strip_edges(), str(ev[4]).strip_edges(), str(ev[5]).strip_edges()]
			"n_pide":
				var mision := LibroNoche.mision_de_renglon(str(ev[3]).strip_edges(), str(ev[4]).strip_edges(),
					str(ev[5]).strip_edges())
				if not mision.is_empty():
					g_pide.append(mision)
			"n_mision":
				g_mision.append([k, _linea_m([ev[3], ev[4], str(ev[5]).strip_edges()])])
			"n_cera":
				g_cera.append([k, _linea_m([ev[3], ev[4], str(ev[5]).strip_edges()])])
	_poner_libro(reglas, n, g_libro, g_pide)
	if m != null:
		m.poner_reparto(g_reparto[0], g_reparto[1])
	var misiones: Array = []
	var ceras: Array = []
	var l := reglas.libro
	if l != null:
		l.mision_cumplida.connect(func(id: String, version: String, premio: String) -> void:
			misiones.append([tic[0], _linea_m([id, version, premio])]))
		l.cera_ganada.connect(func(cuanta: int, de: String) -> void:
			ceras.append([tic[0], _linea_m([cuanta, de, reglas.libro.cera_noche])]))

	var dif := PackedStringArray()
	var st := {"saque": true}
	var velas := 0
	var fin: Array = []
	for ev: Array in por_tic.get(0, []):
		if str(ev[2]) in DE_REGLAS:
			_aplicar(reglas, ev, st)
	for k in range(1, k_max + 1):
		tic[0] = k
		var del_tic: Array = por_tic.get(k, [])
		for ev: Array in del_tic:
			if str(ev[2]) in DE_REGLAS:
				_aplicar(reglas, ev, st)
		reglas.poner_en_saque(st["saque"])
		reglas.avanzar(dt)
		for ev: Array in del_tic:
			if str(ev[2]) != "n_vela":
				continue
			velas += 1
			var v := float(ev[3])
			var rq := float(ev[4])
			var an := float(ev[5])
			if absf(v - reglas.vela) > TOL_VELA or absf(rq - reglas.repique) > TOL_REPIQUE \
					or absf(an - reglas.animas) > TOL_VELA:
				dif.append("vela a los %.2f s: el juego apuntó vela %.1f · repique %.0f · ánimas %.1f, y la repetición da %.2f · %.1f · %.2f" % [
					float(ev[0]) - t0, v, rq, an, reglas.vela, reglas.repique, reglas.animas])
		if reglas.terminada:
			fin = [k, reglas.reloj, reglas.horas_cumplidas, reglas.alba]
			break
		if tope > 0.0 and reglas.reloj >= tope:
			reglas.apagar_ya()
	# La noche dejada a medias: el libro se cierra como lo cierra la escena.
	reglas.dejar()

	# --- los toques, uno a uno
	for i in maxi(toques.size(), g_toca.size()):
		if i >= toques.size():
			var g: Array = g_toca[i]
			dif.append("toque %d: el juego lo apuntó a los %.2f s (%s, %.1f de repique, %.2f s) y la repetición no lo da" % [
				i + 1, float(g[0]) / hz, g[1], g[2], g[3]])
			continue
		var r: Array = toques[i]
		if i >= g_toca.size():
			dif.append("toque %d: la repetición toca a los %.2f s (%s, %.1f de repique, %.2f s) y el juego no lo apuntó" % [
				i + 1, float(r[0]) / hz, r[1], r[2], r[3]])
			continue
		var g: Array = g_toca[i]
		var malo := PackedStringArray()
		if absf(float(r[0] - g[0]) / hz) > TOL_T + 1e-9:
			malo.append("a los %.2f s y no a los %.2f" % [float(r[0]) / hz, float(g[0]) / hz])
		if str(r[1]) != str(g[1]):
			malo.append("con %s y no con %s" % [r[1], g[1]])
		if absf(float(r[2]) - float(g[2])) > TOL_SOLTADO + 1e-9:
			malo.append("%.1f de repique y no %.1f" % [r[2], g[2]])
		if absf(float(r[3]) - float(g[3])) > TOL_SEG + 1e-9:
			malo.append("%.3f s de vela y no %.2f" % [r[3], g[3]])
		if not malo.is_empty():
			dif.append("toque %d: la repetición lo da %s" % [i + 1, ", ".join(malo)])
	# --- las horas, el alba y la luz
	for i in maxi(horas.size(), g_hora.size()):
		if i >= horas.size() or i >= g_hora.size():
			dif.append("hora %d: %s" % [i + 1, "el juego la apuntó y la repetición no la cumple" if i >= horas.size()
				else "la repetición la cumple y el juego no la apuntó"])
			continue
		var r: Array = horas[i]
		var g: Array = g_hora[i]
		if int(r[1]) != int(g[1]) or absf(float(r[0] - g[0]) / hz) > TOL_T + 1e-9:
			dif.append("hora %d: la repetición la cumple a los %.2f s y el juego a los %.2f" % [
				int(g[1]), float(r[0]) / hz, float(g[0]) / hz])
	_comparar_instantes(dif, "alba", albas, g_alba, hz)
	_comparar_instantes(dif, "la vela se enciende", luces, g_luz, hz)
	# --- las mejoras: cada oferta (número, sitios y lo que ofrecen) y cada mejora cogida
	# (la mejora, el sitio y el número de su oferta), en orden. Sin renglones ni mejoras,
	# nada (y el renglón de la noche es el de siempre).
	# Van DELANTE de las demás diferencias: si no, las de la vela (hasta 60 por noche)
	# las dejan fuera de las MAX_ESCRITAS que se escriben y no se ven.
	var dif_m := PackedStringArray()
	for i in maxi(ofertas.size(), g_oferta.size()):
		if i >= ofertas.size() or i >= g_oferta.size():
			dif_m.append("oferta %d: %s" % [i + 1, "el juego la apuntó (%s) y la repetición no la abre" % _linea_m(g_oferta[i])
				if i >= ofertas.size() else "la repetición la abre (%s) y el juego no la apuntó" % _linea_m(ofertas[i])])
		elif str(ofertas[i]) != str(g_oferta[i]):
			dif_m.append("oferta %d: la repetición abre %s y el juego apuntó %s" % [i + 1, _linea_m(ofertas[i]),
				_linea_m(g_oferta[i])])
	for i in maxi(cogidas.size(), g_mejora.size()):
		if i >= cogidas.size() or i >= g_mejora.size():
			dif_m.append("mejora %d: %s" % [i + 1, "el juego apuntó que se cogió (%s) y la repetición no la coge" % _linea_m(g_mejora[i])
				if i >= cogidas.size() else "la repetición la coge (%s) y el juego no lo apuntó" % _linea_m(cogidas[i])])
		elif str(cogidas[i]) != str(g_mejora[i]):
			dif_m.append("mejora %d: la repetición coge %s y el juego apuntó %s" % [i + 1, _linea_m(cogidas[i]),
				_linea_m(g_mejora[i])])
	# --- el libro: lo que estaba a la vista, la misión cobrada y cada renglón de cera
	if not g_libro.is_empty():
		_libros_cruzados += 1
		var sale: Array = ["", "", ""] if l == null else (l.renglones_ini()[0] as Array).slice(1)
		if _linea_m(sale) != _linea_m(g_libro):
			dif_m.append("el libro: el juego empezó con «%s» y la repetición con «%s»%s" % [_linea_m(g_libro), _linea_m(sale),
				causa_del_libro(l)])
		# Y sus `n_pide`, si los hay, son los de esas misiones: ni más, ni menos, ni otras.
		var pedidas := "+".join(PackedStringArray(g_pide.map(func(x: Dictionary) -> String: return str(x["id"]))))
		if pedidas != "" and pedidas != str(g_libro[0]):
			dif_m.append("el libro: a la vista estaban «%s» y los `n_pide` que se entienden son de «%s»" % [g_libro[0], pedidas])
	_comparar_renglones(dif_m, "misión cobrada", misiones, g_mision, hz)
	_comparar_renglones(dif_m, "cera", ceras, g_cera, hz)
	_misiones_cruzadas += maxi(misiones.size(), g_mision.size())
	_ceras_cruzadas += maxi(ceras.size(), g_cera.size())
	_ofertas_cruzadas += maxi(ofertas.size(), g_oferta.size())
	_mejoras_cruzadas += maxi(cogidas.size(), g_mejora.size())
	if not dif_m.is_empty():
		dif = dif_m + dif
	# --- el final
	var como := ""
	if not g_fin.is_empty():
		if fin.is_empty():
			dif.append("final: el juego apagó la vela a los %.2f s y la repetición no la apaga" % g_fin[1])
		else:
			var malo := PackedStringArray()
			if absf(float(fin[1]) - float(g_fin[1])) > TOL_FIN + 1e-9:
				malo.append("a los %.2f s y no a los %.2f" % [fin[1], g_fin[1]])
			if int(fin[2]) != int(g_fin[2]):
				malo.append("con %d horas y no %d" % [fin[2], g_fin[2]])
			if bool(fin[3]) != bool(g_fin[3]):
				malo.append("con alba %s y no %s" % ["sí" if fin[3] else "no", "sí" if g_fin[3] else "no"])
			if not malo.is_empty():
				dif.append("final: la repetición apaga la vela " + ", ".join(malo))
		como = "vela apagada a los %.2f s" % g_fin[1]
	else:
		var motivo := str((tr["fin"] as Array)[3]) if not (tr["fin"] as Array).is_empty() else "cortada"
		como = "sin final de vela (acabó por «%s» a los %.2f s)" % [motivo, float(k_max) / hz]
		if not fin.is_empty():
			dif.append("final: la repetición apaga la vela a los %.2f s y el juego siguió hasta los %.2f" % [
				fin[1], float(k_max) / hz])
	var de_mejoras := ""
	if not (ofertas.is_empty() and g_oferta.is_empty() and cogidas.is_empty() and g_mejora.is_empty()):
		de_mejoras = " · ofertas %d (grabadas %d) · mejoras cogidas %d (grabadas %d)" % [ofertas.size(),
			g_oferta.size(), cogidas.size(), g_mejora.size()]
	de_mejoras += con_reparto
	if not g_libro.is_empty():
		de_mejoras += " · libro: misiones cobradas %d (grabadas %d), renglones de cera %d (grabados %d)" % [
			misiones.size(), g_mision.size(), ceras.size(), g_cera.size()]
	print("  %s: %s · toques %d (grabados %d) · horas %d (grabadas %d) · alba %s%s · %d «n_vela» comprobados · %d diferencias" % [
		nombre, como, toques.size(), g_toca.size(), horas.size(), g_hora.size(),
		"sí" if not albas.is_empty() else "no", de_mejoras, velas, dif.size()])
	return dif

## Una oferta o una mejora cogida, para los renglones de diferencias.
static func _linea_m(x: Array) -> String:
	var t := PackedStringArray()
	for v: Variant in x:
		t.append(str(v))
	return " · ".join(t)

## Renglones del libro, [tic, texto], uno a uno y en orden: el mismo texto y a la vez.
func _comparar_renglones(dif: PackedStringArray, que: String, rep: Array, gra: Array, hz: float) -> void:
	for i in maxi(rep.size(), gra.size()):
		if i >= rep.size():
			dif.append("%s %d: el juego apuntó «%s» a los %.2f s y la repetición no lo da" % [que, i + 1, gra[i][1], float(gra[i][0]) / hz])
		elif i >= gra.size():
			dif.append("%s %d: la repetición da «%s» a los %.2f s y el juego no lo apuntó" % [que, i + 1, rep[i][1], float(rep[i][0]) / hz])
		elif rep[i][1] != gra[i][1] or absf(float(int(rep[i][0]) - int(gra[i][0])) / hz) > TOL_T + 1e-9:
			dif.append("%s %d: la repetición da «%s» a los %.2f s y el juego apuntó «%s» a los %.2f" % [que, i + 1, rep[i][1],
				float(rep[i][0]) / hz, gra[i][1], float(gra[i][0]) / hz])

func _comparar_instantes(dif: PackedStringArray, que: String, rep: Array, gra: Array, hz: float) -> void:
	for i in maxi(rep.size(), gra.size()):
		if i >= rep.size():
			dif.append("%s: el juego lo apuntó a los %.2f s y la repetición no" % [que, float(gra[i]) / hz])
		elif i >= gra.size():
			dif.append("%s: la repetición lo da a los %.2f s y el juego no lo apuntó" % [que, float(rep[i]) / hz])
		elif absf(float(int(rep[i]) - int(gra[i])) / hz) > TOL_T + 1e-9:
			dif.append("%s: la repetición a los %.2f s y el juego a los %.2f" % [que,
				float(rep[i]) / hz, float(gra[i]) / hz])

# ================================================================= remuestrear

## Las bolas de unas grabaciones: de cada `saque` a su `drena`, con sus sucesos en
## tics desde el saque (a 120 por segundo). Lo que no acaba en bola perdida no
## vale. Devuelve {"bolas": [...], "cortadas": n, "segundos": s, "fuera": s}.
func _partir_bolas(ficheros: PackedStringArray) -> Dictionary:
	var bolas: Array = []
	var cortadas := 0
	var segundos := 0.0
	var fuera := 0.0
	for f in ficheros:
		var g := leer(f)
		for tr: Dictionary in tramos(g["eventos"]):
			var cur: Dictionary = {}
			for ev: Array in tr["eventos"]:
				var tipo := str(ev[2])
				if tipo == "saque":
					if not cur.is_empty():
						cortadas += 1
					cur = {"t0": float(ev[0]), "evs": [], "fichero": g["nombre"], "fuera_t": -1.0}
				if cur.is_empty():
					continue
				if tipo in DE_REGLAS or tipo == "pos":
					var k := int(round((float(ev[0]) - float(cur["t0"])) * HZ))
					(cur["evs"] as Array).append([k, ev])
				if tipo == "r_out" and str(ev[3]) == "lanzadera" and float(cur["fuera_t"]) < 0.0:
					cur["fuera_t"] = float(ev[0])
				if tipo == "drena":
					var evs: Array = cur["evs"]
					var dur := int((evs[evs.size() - 1] as Array)[0])
					cur["dur"] = dur
					bolas.append(cur)
					segundos += float(ev[0]) - float(cur["t0"])
					if float(cur["fuera_t"]) >= 0.0:
						fuera += float(ev[0]) - float(cur["fuera_t"])
					cur = {}
			if not cur.is_empty():
				cortadas += 1
	return {"bolas": bolas, "cortadas": cortadas, "segundos": segundos, "fuera": fuera}

func _remuestrear(ficheros: PackedStringArray, n: Numeros, ruta: String, noches: int,
		semilla: int, tope_min: float, hilos: int, datos: String) -> void:
	var partes := _partir_bolas(ficheros)
	var bolas: Array = partes["bolas"]
	var cuenta := "cuento con %d bolas de %d grabación(es): %.1f s de juego de saque a bola perdida (%.1f s fuera del saque); %d sin perder, que no valen" % [
		bolas.size(), ficheros.size(), float(partes["segundos"]), float(partes["fuera"]),
		int(partes["cortadas"])]
	print("== REMUESTREAR · %d noches · semilla %d · %s · tope %s min ==" % [noches, semilla,
		"las reglas de la prueba (sin números)" if n == null else "números %s · huella %s" % [ruta, n.huella()],
		str(tope_min)])
	print("  " + cuenta)
	if bolas.is_empty():
		print("  sin bolas no hay nada que sortear")
		return
	var mesa_zonas: MesaGrande = MesaGrande.new()
	var t0 := Time.get_ticks_msec()
	var res: Array = []
	res.resize(noches)
	var trozo := int(ceil(float(noches) / float(hilos)))
	var lanzados: Array[Thread] = []
	for h in hilos:
		var desde := h * trozo
		var hasta := mini(noches, desde + trozo)
		if desde >= hasta:
			break
		var hilo := Thread.new()
		hilo.start(_noches_sorteadas.bind(desde, hasta, bolas, n, semilla, tope_min, mesa_zonas))
		lanzados.append(hilo)
	for hilo in lanzados:
		var parte: Array = hilo.wait_to_finish()
		for r: Dictionary in parte:
			res[int(r["k"])] = r
	var usadas: Array = []
	for r: Dictionary in res:
		r["huella"] = "hoy" if n == null else n.huella()
		r["fuente"] = "remuestreo:%d" % semilla
		usadas.append(int(r["bolas_usadas"]))
		if datos != "":
			_apuntar_datos(datos, r)
	for i in mini(noches, MOSTRAR_NOCHES):
		print(SondaNoches.linea_noche(res[i]) + " · %d bolas sorteadas" % int(res[i]["bolas_usadas"]))
	if noches > MOSTRAR_NOCHES:
		print("  … (las %d primeras de %d)" % [MOSTRAR_NOCHES, noches])
	print("  (%.0f s de cálculo)" % ((Time.get_ticks_msec() - t0) / 1000.0))
	for linea in SondaNoches.resumen(res):
		print(linea)
	print("  bolas sorteadas por noche (mediana · máximo): %s · %d" % [
		SondaNoches._txt(SondaNoches._q(usadas, 0.5)), int(SondaNoches._max(usadas))])
	print("  ESTIMACIÓN: " + cuenta)

func _noches_sorteadas(desde: int, hasta: int, bolas: Array, n: Numeros, semilla: int,
		tope_min: float, mesa_zonas: MesaGrande) -> Array:
	var salida: Array = []
	for i in range(desde, hasta):
		salida.append(_una_sorteada(i, bolas, n, semilla, tope_min, mesa_zonas))
	return salida

## Una noche hecha de bolas sorteadas. La primera empieza antes del primer tic
## (como `_empezar_tramo`); cada una de las siguientes, en el tic de después de
## perder la anterior (como `cripta_3d.gd:_physics_process`).
func _una_sorteada(i: int, bolas: Array, n: Numeros, semilla: int, tope_min: float,
		mesa_zonas: MesaGrande) -> Dictionary:
	var rng := RandomNumberGenerator.new()
	rng.seed = 1000003 * semilla + 7919 * i + 1
	var reglas := _reglas(n, {})
	var segundos: Array = []
	var horas_toque: Array = []
	var en_toque := [0]
	reglas.hora_cumplida.connect(func(_h: int) -> void: en_toque[0] += 1)
	reglas.campana_tocada.connect(func(_r: String, _s: float, g: float) -> void:
		segundos.append(g)
		horas_toque.append(en_toque[0])
		en_toque[0] = 0)
	var st := {"saque": true}
	var dt := 1.0 / HZ
	var tope_s := tope_min * 60.0
	var t_fuera := 0.0
	var t_abside := 0.0
	var usadas := 0
	var primera := true
	var tic := 0
	while not reglas.terminada and reglas.reloj < tope_s:
		var bola: Dictionary = bolas[rng.randi_range(0, bolas.size() - 1)]
		usadas += 1
		var evs: Array = bola["evs"]
		var dur := int(bola["dur"])
		var j := 0
		var base := 0
		var desde := 0
		if primera:
			primera = false
			while j < evs.size() and int((evs[j] as Array)[0]) <= 0:
				_suceso_sorteado(reglas, (evs[j] as Array)[1], st)
				j += 1
			desde = 1
		else:
			base = tic + 1
		var acabo := false
		for rel in range(desde, dur + 1):
			tic = base + rel
			while j < evs.size() and int((evs[j] as Array)[0]) <= rel:
				var ev: Array = (evs[j] as Array)[1]
				if str(ev[2]) == "pos":
					if not st["saque"]:
						t_fuera += 0.25
						if mesa_zonas.zona_de(_sitio(str(ev[3]), str(ev[4]))) == "abside":
							t_abside += 0.25
				else:
					_suceso_sorteado(reglas, ev, st)
				j += 1
			reglas.poner_en_saque(st["saque"])
			reglas.avanzar(dt)
			if reglas.terminada or reglas.reloj >= tope_s:
				acabo = true
				break
		if acabo:
			break
	var r := SondaNoches.resultado(i, reglas, t_fuera, t_abside, not reglas.terminada, tope_min,
		segundos, horas_toque)
	r["bolas_usadas"] = usadas
	return r

func _suceso_sorteado(reglas: ReglasNoche, ev: Array, st: Dictionary) -> void:
	if str(ev[2]) in DE_REGLAS:
		_aplicar(reglas, ev, st)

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

extends RefCounted

## EL LIBRO de «UNA NOCHE», sin escena (lógica pura): las misiones y la cera. A la
## manera de `mejoras_noche.gd`: las reglas le cuentan lo que pasa y él dice, con sus
## tres señales, lo que hay que apuntar y enseñar. No mira la mesa ni toca la vela ni el
## repique: con libro o sin él, la noche es la misma.
##
## La regla, en una frase: cada noche hay a la vista una o tres misiones; la primera que
## cumplas te da su premio, y las otras siguen ahí la noche siguiente; y cada hora
## cumplida da tanta cera como su número. Lo de cada paso:
##
##   · LA LISTA sale de `misiones.cfg` (`leer_misiones`). Si falta o tiene un error, no
##     hay libro: devuelve false y `error` dice qué línea y cómo se arregla.
##   · A LA VISTA van las `cuantas_a_la_vista` primeras sin cumplir, en el orden del
##     fichero. Se salta la que esta noche no se puede cumplir o pagar: la que da una
##     mejora que esta noche no existe (su línea de `[mejoras]` está en false) o que esta
##     persona ya tiene, y la que pide coger más mejoras de las que pueden salir.
##   · LA VERSIÓN FÁCIL: tras `facil_tras` noches sin cumplirla (las cuenta
##     `progreso.gd`; la noche en que se cobra otra no cuenta), pide menos. Con 0, nunca.
##   · SE CUMPLE dentro de una noche, y se cobra UNA por noche. Al cobrarla, las otras se
##     quedan quietas hasta la noche siguiente.
##   · DOS A LA VEZ: el mismo raíl puede ser «un raíl más», tocar la campana, cumplir la
##     hora y dar una mejora. Por eso un suceso no cobra en el acto: marca la misión, y
##     la siguiente llamada a `avanzar()` (o `cerrar()`) cobra la primera de la LISTA
##     entre las marcadas. Es un fotograma.
##   · LAS VENTANAS DE TIEMPO («4 campanadas en un minuto») se deslizan: cuentan los
##     sucesos de los últimos T segundos, estén donde estén. Justo a los T segundos vale.
##   · EL RELOJ es el de la noche (`noche.gd::reloj`), el que dice el cartel del final:
##     corre también en el saque y se para con la pausa.
##   · EL PREMIO: la cera entra al momento. La mejora NO entra esta noche: se apunta, y
##     `progreso.gd` la da por abierta desde la noche siguiente.
##
## LO QUE SE LE CUENTA (todo se ignora tras `cerrar()`):
##   `aplicar(n)` · `leer_misiones(ruta)` · `empezar(estado)` · `avanzar(reloj)` ·
##   `al_toque(horas_cumplidas)` · `al_rail(nombre)` · `al_fila(banco)` · `al_brasero()` ·
##   `al_pala()` · `al_drenar()` · `al_mejora(mejora)` · `cerrar()`

## El avance de una misión a la vista ha subido (al bajar no se avisa: se lee).
signal mision_avanzada(id: String, avance: int, pide: int)
## Se ha cobrado la misión de esta noche. `version` es «normal» o «facil»; `premio`,
## «mejora:<nombre>» o «cera:<cuánta>». Son las tres columnas del renglón `n_mision`.
signal mision_cumplida(id: String, version: String, premio: String)
## Ha entrado cera: `n`, y de qué («hora» o «mision»). Va en el renglón `n_cera`.
signal cera_ganada(n: int, de: String)

const MejorasNoche := preload("res://cripta3d/una_noche/mejoras_noche.gd")
const Progreso := preload("res://cripta3d/una_noche/progreso.gd")

const RUTA_POR_DEFECTO := "res://cripta3d/una_noche/misiones.cfg"

## Las clases de misión y lo que lleva cada una en el fichero.
const CLASES := {
	"campanadas_en": ["cuantas", "segundos"],
	"campanadas_sin_perder": ["cuantas"],
	"filas_en": ["cuantas", "segundos"],
	"braseros_seguidos": ["cuantas"],
	"hora_antes": ["hora", "segundos"],
	"horas": ["cuantas"],
	"railes_en": ["cuantas", "segundos"],
	"mejoras": ["cuantas"],
}
## Las que cuentan sucesos dentro de una ventana de tiempo.
const CON_VENTANA := ["campanadas_en", "filas_en", "railes_en"]
## Lo menos que puede pedir cada clase (las demás, 1): una cosa «en un minuto» o «seguida»
## no quiere decir nada.
const DESDE := {"campanadas_en": 2, "campanadas_sin_perder": 2, "filas_en": 2,
	"braseros_seguidos": 2, "railes_en": 2}
## Lo más que puede pedir cada clase (las demás, `TOPE_CUANTAS`). El candelero tiene 6
## velitas de hora, y mejoras caben `CABEN` en una noche.
const HASTA := {"hora_antes": 6, "horas": 6, "mejoras": MejorasNoche.CABEN}
const TOPE_CUANTAS := 99
const SEGUNDOS_MIN := 5
const SEGUNDOS_MAX := 3600
const CERA_MAX := 99
## Las mejoras que puede dar una misión. La que esté encendida en `[mejoras]` y no la dé
## ninguna misión de la lista sale desde la primera noche, como las tres de salida.
const MEJORAS_DE_PREMIO := ["cuenco", "fuelle", "pabilo", "tres_golpes"]
const MEJORAS_DE_SALIDA := ["braseros", "lapidas", "vela"]
## Los raíles que se completan solos y no cuentan: el saque y los dos sumideros.
const SAQUE := "lanzadera"
const SUMIDERO := "sumidero"
## Lo que se copia de una línea del fichero en un error (como `numeros.gd`).
const CITA_MAX := 40
## Lo más largo que puede ser el renglón de una misión de `misiones.cfg` tal como se enseña,
## con su avance («TOCA LA CAMPANA 3 VECES EN MEDIO MINUTO · 2 DE 3»), en letras. Aquí no se
## corta nada: lo mira `sonda_libro.gd`.
const RENGLON_MAX := 55
## Los instantes son sumas de fotogramas: «a los 60 s justos» sale con esta holgura.
const HOLGURA := 1e-6

# Los números (los pone `aplicar`; estos son los de serie de `numeros.cfg`).
var cuantas_a_la_vista := 3
var dejar_cobra := true
var facil_tras := 2
## Las mejoras que existen esta noche según `[mejoras]` (ninguna si están apagadas).
var existen: Array[String] = []

## El fichero de las misiones: "" si se leyó bien (o no se ha leído aún: `misiones`
## vacía); si no, el primer error, en llano. En `errores`, todos.
var error := ""
var errores := PackedStringArray()
## La lista entera, en orden: {id, clase, cuantas, segundos, facil_cuantas,
## facil_segundos, premio}. La hora de «hora_antes» va en `cuantas`.
var misiones: Array[Dictionary] = []

# --- esta noche
var ahora := 0.0                 # el reloj de la noche, el del último `avanzar`
var horas := 0
var cera_noche := 0              # la que ha entrado esta noche
## La misión cobrada esta noche ("" ninguna), con su versión y su premio.
var cobrada := ""
var cobrada_version := ""
var cobrada_premio := ""
var cerrado := true

## Las de a la vista, en orden. Cada una: {id, clase, cuantas, segundos, facil, premio,
## marcas (instantes de la ventana), avance, mejor (lo más que llegó), hecha}.
var _vistas: Array[Dictionary] = []
## Lo que queda de otras noches (`progreso.gd`), tal como estaba al empezar esta.
var _estado: Dictionary = {}
## Las mejoras cogidas esta noche, en orden.
var _cogidas: Array[String] = []

# ------------------------------------------------------------------- preparar

## Pasa los números de `[libro]`, y de `[mejoras]` cuáles existen esta noche. `n` es un
## `numeros.gd` ya leído. Si el libro está encendido o no lo mira quien lo crea.
func aplicar(n) -> void:
	cuantas_a_la_vista = maxi(int(round(float(n.dame("libro", "a_la_vista", cuantas_a_la_vista)))), 1)
	dejar_cobra = bool(n.dame("libro", "dejar_cobra", dejar_cobra))
	facil_tras = maxi(int(round(float(n.dame("libro", "facil_tras", facil_tras)))), 0)
	existen = []
	if bool(n.dame("mejoras", "encendidas", false)):
		for m: String in MEJORAS_DE_SALIDA:
			if bool(n.dame("mejoras", m, true)):
				existen.append(m)
		for m: String in MEJORAS_DE_PREMIO:
			if bool(n.dame("mejoras", m, false)):
				existen.append(m)

## Lee la lista. Es todo o nada: con un error, `misiones` se queda vacía y no hay libro
## (`hay_libro()` es false).
func leer_misiones(ruta: String = RUTA_POR_DEFECTO) -> bool:
	var lista := PackedStringArray()
	var nuevas: Array[Dictionary] = []
	_leer_en(ruta, lista, nuevas)
	errores = lista
	misiones = nuevas
	error = ""
	if not lista.is_empty():
		misiones = []
		error = lista[0]
		if lista.size() > 1:
			error += " (y %d %s más)" % [lista.size() - 1, "error" if lista.size() == 2 else "errores"]
	return lista.is_empty()

func hay_libro() -> bool:
	return not misiones.is_empty()

## Empieza una noche. `estado` es lo que esta persona trae de otras noches
## (`Progreso.de(...)`; vacío, la primera vez).
func empezar(estado: Dictionary) -> void:
	_estado = estado.duplicate(true)
	reiniciar()

## La noche, de cero, con lo que ya se sabía de la persona.
func reiniciar() -> void:
	ahora = 0.0
	horas = 0
	cera_noche = 0
	cobrada = ""
	cobrada_version = ""
	cobrada_premio = ""
	_cogidas = []
	_vistas = []
	cerrado = not hay_libro()
	var fallos: Dictionary = _estado.get("fallos", {})
	for m: Dictionary in misiones:
		if _vistas.size() >= cuantas_a_la_vista:
			break
		if (_estado.get("cumplidas", []) as Array).has(m["id"]):
			continue
		var facil := facil_tras > 0 and int(fallos.get(m["id"], 0)) >= facil_tras
		var v := {"id": m["id"], "clase": m["clase"], "premio": m["premio"], "facil": facil,
			"cuantas": m["facil_cuantas"] if facil else m["cuantas"],
			"segundos": m["facil_segundos"] if facil else m["segundos"],
			"marcas": [], "avance": 0, "mejor": 0, "hecha": false}
		if _se_puede(v):
			_vistas.append(v)

# ------------------------------------------------------------------ los sucesos

## El reloj de la noche, cada fotograma, después de mover la mesa. Cobra lo que se
## cumplió en el fotograma anterior y desliza las ventanas.
func avanzar(reloj: float) -> void:
	if cerrado:
		return
	_cobrar()
	ahora = reloj
	if cobrada != "":
		return
	for v in _vistas:
		if v["clase"] in CON_VENTANA:
			_recortar(v)

## Una campanada. `horas_cumplidas`, las de la noche tras el toque. Con la cuenta de las
## horas nuevas hecha aquí, el toque que cumple una hora es un solo suceso.
func al_toque(horas_cumplidas: int) -> void:
	if cerrado:
		return
	while horas < horas_cumplidas:
		horas += 1
		_dar_cera(horas, "hora")
	for v in _vistas:
		match str(v["clase"]):
			"campanadas_en":
				_marcar(v)
			"campanadas_sin_perder":
				_poner(v, int(v["avance"]) + 1)
			"horas":
				_poner(v, horas)
			"hora_antes":
				if ahora <= float(v["segundos"]) + HOLGURA:
					_poner(v, horas)

## Un raíl COMPLETADO (el saque y los sumideros no cuentan).
func al_rail(nombre: String) -> void:
	if cerrado or nombre == SAQUE or nombre.begins_with(SUMIDERO):
		return
	for v in _vistas:
		if v["clase"] == "railes_en":
			_marcar(v)

## Una fila de dianas ENTERA: cuentan los tres bancos.
func al_fila(_banco: int = -1) -> void:
	if cerrado:
		return
	for v in _vistas:
		if v["clase"] == "filas_en":
			_marcar(v)

## Un BRASERO de la nave (los incensarios no son braseros).
func al_brasero() -> void:
	if cerrado:
		return
	for v in _vistas:
		if v["clase"] == "braseros_seguidos":
			_poner(v, int(v["avance"]) + 1)

func al_pala() -> void:
	if not cerrado:
		_a_cero("braseros_seguidos")

## Bola perdida. (Las ventanas de tiempo no se cortan: solo pide «en un minuto».)
func al_drenar() -> void:
	if not cerrado:
		_a_cero("braseros_seguidos")
		_a_cero("campanadas_sin_perder")

func al_mejora(mejora: String = "") -> void:
	if cerrado:
		return
	_cogidas.append(mejora)
	for v in _vistas:
		if v["clase"] == "mejoras":
			_poner(v, _cogidas.size())

## La noche se ha acabado (vela apagada, o dejada). Cobra lo que estuviera cumplido y no
## escucha nada más. Hay que llamarla ANTES de apuntar el final en la grabación.
func cerrar() -> void:
	if cerrado:
		return
	_cobrar()
	cerrado = true

# --------------------------------------------------------------- las preguntas

## Los nombres de las misiones a la vista esta noche, en orden.
func ids_a_la_vista() -> PackedStringArray:
	var t := PackedStringArray()
	for v in _vistas:
		t.append(v["id"])
	return t

## Los de las que hoy piden la versión fácil.
func ids_faciles() -> PackedStringArray:
	var t := PackedStringArray()
	for v in _vistas:
		if v["facil"]:
			t.append(v["id"])
	return t

## Los renglones de la grabación al empezar la noche, [tipo, a, b, c]:
##   n_libro   las de a la vista, juntas con «+» · las que van fáciles · la cera que ya tenía
##   n_pide    uno por misión a la vista: su nombre · lo que pide HOY, «clase+cuántas+segundos»
##             (0 segundos si no lleva) · su premio. Con él la noche se puede repetir aunque
##             `misiones.cfg` haya cambiado después.
func renglones_ini() -> Array:
	var lista: Array = [["n_libro", "+".join(ids_a_la_vista()), "+".join(ids_faciles()),
		int(_estado.get("cera", 0))]]
	for v in _vistas:
		lista.append(["n_pide", v["id"], "%s+%d+%d" % [v["clase"], v["cuantas"], v["segundos"]], v["premio"]])
	return lista

## Una misión como las de `misiones`, sacada de su renglón `n_pide` (la normal y la fácil
## piden lo mismo: lo que se pidió). Vacía si el renglón no se entiende.
static func mision_de_renglon(id: String, pide: String, premio: String) -> Dictionary:
	var p := pide.split("+")
	if id == "" or p.size() != 3 or not CLASES.has(p[0]) or not p[1].is_valid_int() or not p[2].is_valid_int():
		return {}
	return {"id": id, "clase": p[0], "cuantas": int(p[1]), "segundos": int(p[2]),
		"facil_cuantas": int(p[1]), "facil_segundos": int(p[2]), "premio": premio}

## Cada misión a la vista, para enseñarla: {id, texto, avance, pide, mejor, texto_avance,
## premio, texto_premio, facil, cobrada, queda_s (lo que le queda a su ventana o a su
## plazo; −1 si no corre ninguno), se_paso (ya no se puede cumplir esta noche)}.
func a_la_vista() -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for v in _vistas:
		out.append({"id": v["id"], "texto": texto_de(v["clase"], v["cuantas"], v["segundos"]),
			"avance": v["avance"], "pide": v["cuantas"], "mejor": v["mejor"],
			"texto_avance": _texto_avance(v), "premio": v["premio"],
			"texto_premio": texto_premio(v["premio"]), "facil": v["facil"],
			"cobrada": v["id"] == cobrada, "queda_s": _queda(v), "se_paso": _se_paso(v)})
	return out

## Los renglones para junto a la vela mientras se juega: uno por misión, con su avance; al
## cobrar una, uno solo que lo dice.
func renglones() -> PackedStringArray:
	if cobrada != "":
		return PackedStringArray(["MISIÓN CUMPLIDA · %s" % texto_premio(cobrada_premio)])
	var t := PackedStringArray()
	for v in _vistas:
		t.append("%s · %s" % [texto_de(v["clase"], v["cuantas"], v["segundos"]), _texto_avance(v)])
	return t

## Los párrafos del libro para el cartel del final (o el de dejar la noche). `acabada`,
## si la vela se apagó. Después de `cerrar()`.
func renglones_fin(acabada: bool) -> PackedStringArray:
	var t := PackedStringArray()
	if not hay_libro():
		return t
	if not cobra(acabada):
		t.append("Has dejado la noche antes de que se apagara la vela: no da cera ni misiones.")
		return t
	for v in _vistas:
		if v["id"] == cobrada:
			t.append("Misión cumplida: %s. %s" % [texto_de(v["clase"], v["cuantas"], v["segundos"]),
				_frase_premio(cobrada_premio)])
	if cobrada == "":
		var manana := _textos_de_manana(acabada)
		for v in _vistas:
			t.append("Te espera: %s. %s Premio: %s." % [
				manana.get(v["id"], texto_de(v["clase"], v["cuantas"], v["segundos"])), _frase_mejor(v),
				texto_premio(v["premio"])])
	if _vistas.is_empty():
		t.append(por_que_ninguna())
	t.append("Cera de esta noche: %d. De todas tus noches: %d." % [cera_noche,
		int(_estado.get("cera", 0)) + cera_noche])
	return t

## Por qué no hay ninguna misión a la vista: están todas cumplidas, o las que quedan no
## pueden salir. "" si hay alguna.
func por_que_ninguna() -> String:
	if not _vistas.is_empty() or not hay_libro():
		return ""
	var quedan := misiones.filter(func(m: Dictionary) -> bool:
		return not (_estado.get("cumplidas", []) as Array).has(m["id"]))
	if quedan.is_empty():
		return "Ya has cumplido todas las misiones que hay."
	if quedan.any(func(m: Dictionary) -> bool: return _premio_vale(m["premio"])):
		return "Las misiones que quedan no pueden salir con las mejoras que hay encendidas."
	return "Las misiones que quedan dan mejoras que están apagadas o que ya tienes."

## ¿Lo de esta noche se queda? Con `dejar_cobra = false`, solo si la vela se apagó.
func cobra(acabada: bool) -> bool:
	return acabada or dejar_cobra

## Las mejoras que pueden salir en las ofertas de esta noche: las que existen, menos las
## que da una misión que esta persona no ha cumplido todavía.
func mejoras_de_la_noche() -> Array[String]:
	var out: Array[String] = []
	for m in existen:
		if not _cerrada(m):
			out.append(m)
	return out

## Las recién abiertas, que tienen que salir en la PRIMERA oferta de esta noche (vacía si
## no hay ninguna por estrenar).
func mejoras_por_estrenar() -> Array[String]:
	var out: Array[String] = []
	for m: String in _estado.get("por_estrenar", []):
		if existen.has(m):
			out.append(m)
	return out

## La noche como la suma `Progreso.sumar_noche` (la misma cuenta que saldría de leer su
## grabación). `ofertas`, cuántas se han abierto esta noche.
func noche(acabada: bool, ofertas: int) -> Dictionary:
	return {"vistas": Array(ids_a_la_vista()), "cera": cera_noche, "horas": horas,
		"misiones": [[cobrada, cobrada_version, cobrada_premio]] if cobrada != "" else [],
		"acabada": acabada, "dejar_cobra": dejar_cobra, "ofrecidas": _ofrecidas(ofertas)}

# ------------------------------------------------------------------- los textos

## Lo que pide una misión, como se lee: «TOCA LA CAMPANA 4 VECES EN UN MINUTO».
static func texto_de(clase: String, cuantas: int, segundos: int) -> String:
	match clase:
		"campanadas_en":
			return "TOCA LA CAMPANA %d VECES EN %s" % [cuantas, _tiempo(segundos)]
		"campanadas_sin_perder":
			return "TOCA LA CAMPANA %d VECES SIN PERDER LA BOLA" % cuantas
		"filas_en":
			return "TUMBA %d FILAS ENTERAS EN %s" % [cuantas, _tiempo(segundos)]
		"braseros_seguidos":
			return "%d BRASEROS SIN TOCAR PALA NI PERDER LA BOLA" % cuantas
		"hora_antes":
			return "CUMPLE %d %s ANTES DE %s" % [cuantas, "HORA" if cuantas == 1 else "HORAS", _tiempo(segundos)]
		"horas":
			return "CUMPLE UNA HORA" if cuantas == 1 else "CUMPLE %d HORAS" % cuantas
		"railes_en":
			return "COMPLETA %d RAÍLES EN %s" % [cuantas, _tiempo(segundos)]
		"mejoras":
			return "COGE UNA MEJORA" if cuantas == 1 else "COGE %d MEJORAS" % cuantas
	return ""

static func texto_premio(premio: String) -> String:
	var que := premio.get_slice(":", 1)
	if premio.begins_with("mejora:"):
		return "MEJORA NUEVA: %s" % MejorasNoche.nombre_de(que)
	return "%s DE CERA" % que

static func _frase_premio(premio: String) -> String:
	if premio.begins_with("mejora:"):
		return "La próxima noche te espera la mejora %s." % MejorasNoche.nombre_de(
			premio.get_slice(":", 1))
	return "Te ha dado %s de cera." % premio.get_slice(":", 1)

## «MEDIO MINUTO», «UN MINUTO», «UN MINUTO Y MEDIO», «2 MINUTOS», «45 SEGUNDOS».
static func _tiempo(s: int) -> String:
	if s == 30:
		return "MEDIO MINUTO"
	if s < 60 or s % 30 != 0:
		return "%d SEGUNDOS" % s
	return "%s%s" % ["UN MINUTO" if s < 120 else "%d MINUTOS" % (s / 60),
		" Y MEDIO" if s % 60 == 30 else ""]

func _texto_avance(v: Dictionary) -> String:
	if cobrada != "" and v["id"] != cobrada:
		return "OTRA NOCHE"
	if v["hecha"]:
		return "CUMPLIDA"
	if _se_paso(v):
		return "HOY YA NO"
	if v["clase"] == "hora_antes":
		var q := int(ceil(_queda(v) - HOLGURA))
		return "QUEDAN %d:%02d" % [q / 60, q % 60]
	return "%d DE %d" % [v["avance"], v["cuantas"]]

func _frase_mejor(v: Dictionary) -> String:
	if v["clase"] == "hora_antes":
		return "Esta noche no llegaste a tiempo." if _se_paso(v) else "Esta noche no la cumpliste."
	if int(v["mejor"]) == 0:
		return "Esta noche, %s." % ("ninguno" if v["clase"] in ["braseros_seguidos", "railes_en"] else "ninguna")
	# (Sin el «de 3»: la próxima noche puede pedir menos que esta.)
	return "Lo más que llegaste: %d." % v["mejor"]

# ------------------------------------------------------------------- por dentro

## Cobra la primera de la lista entre las cumplidas, si esta noche no se ha cobrado.
func _cobrar() -> void:
	if cobrada != "":
		return
	for v in _vistas:
		if not v["hecha"]:
			continue
		cobrada = v["id"]
		cobrada_version = "facil" if v["facil"] else "normal"
		cobrada_premio = v["premio"]
		mision_cumplida.emit(cobrada, cobrada_version, cobrada_premio)
		if cobrada_premio.begins_with("cera:"):
			_dar_cera(int(cobrada_premio.get_slice(":", 1)), "mision")
		return

func _dar_cera(n: int, de: String) -> void:
	cera_noche += n
	cera_ganada.emit(n, de)

## Un suceso más en la ventana de `v`.
func _marcar(v: Dictionary) -> void:
	if cobrada != "" or v["hecha"]:
		return
	(v["marcas"] as Array).append(ahora)
	_recortar(v, false)
	_poner(v, (v["marcas"] as Array).size())

## Quita de la ventana lo que ya tiene más de T segundos.
func _recortar(v: Dictionary, poner: bool = true) -> void:
	if v["hecha"]:
		return
	var marcas: Array = v["marcas"]
	while not marcas.is_empty() and ahora - float(marcas[0]) > float(v["segundos"]) + HOLGURA:
		marcas.pop_front()
	if poner:
		v["avance"] = marcas.size()

func _poner(v: Dictionary, avance: int) -> void:
	if cobrada != "" or v["hecha"] or avance == int(v["avance"]):
		return
	var sube := avance > int(v["avance"])
	v["avance"] = mini(avance, v["cuantas"])
	v["mejor"] = maxi(v["mejor"], v["avance"])
	v["hecha"] = int(v["avance"]) >= int(v["cuantas"])
	if sube:
		mision_avanzada.emit(v["id"], v["avance"], v["cuantas"])

func _a_cero(clase: String) -> void:
	for v in _vistas:
		if v["clase"] == clase and not v["hecha"] and cobrada == "":
			v["avance"] = 0

func _queda(v: Dictionary) -> float:
	if v["hecha"] or cobrada != "":
		return -1.0
	if v["clase"] == "hora_antes":
		return maxf(float(v["segundos"]) - ahora, 0.0)
	if v["clase"] in CON_VENTANA and not (v["marcas"] as Array).is_empty():
		return maxf(float(v["marcas"][0]) + float(v["segundos"]) - ahora, 0.0)
	return -1.0

func _se_paso(v: Dictionary) -> bool:
	return v["clase"] == "hora_antes" and not v["hecha"] and ahora > float(v["segundos"]) + HOLGURA

## (Una misión ya cumplida no cierra nada aunque no abriera su mejora: si `misiones.cfg` le
## cambia el premio después, no volverá a salir y la mejora se quedaría cerrada para siempre.)
func _cerrada(mejora: String) -> bool:
	if (_estado.get("abiertas", []) as Array).has(mejora):
		return false
	for m in misiones:
		if m["premio"] == "mejora:" + mejora and not (_estado.get("cumplidas", []) as Array).has(m["id"]):
			return true
	return false

func _se_puede(v: Dictionary) -> bool:
	return _premio_vale(v["premio"]) and (v["clase"] != "mejoras"
		or mejoras_de_la_noche().size() >= int(v["cuantas"]))

## La cera, siempre; una mejora, si existe esta noche y no la tiene ya.
func _premio_vale(premio: String) -> bool:
	var mejora := premio.trim_prefix("mejora:")
	return mejora == premio or (existen.has(mejora) and not (_estado.get("abiertas", []) as Array).has(mejora))

## Lo que pedirá cada misión la noche siguiente (misión -> texto), con esta ya sumada: es la
## misma cuenta que hará ella al empezar, y no otra.
func _textos_de_manana(acabada: bool) -> Dictionary:
	var estado := Progreso.estado_vacio()
	estado.merge(_estado.duplicate(true), true)
	Progreso.sumar_noche(estado, noche(acabada, 0))
	var otro = get_script().new()
	otro.cuantas_a_la_vista = cuantas_a_la_vista
	otro.facil_tras = facil_tras
	otro.existen = existen
	otro.misiones = misiones
	otro.empezar(estado)
	var out := {}
	for v: Dictionary in otro.a_la_vista():
		out[v["id"]] = v["texto"]
	return out

## Las mejoras que han salido en las `ofertas` de esta noche. Sale de lo cogido, sin que
## nadie lo cuente aparte: cada oferta se abre cuando ya se ha cogido una de la anterior, y
## qué enseña cada sitio lo dice la regla de siempre (`MejorasNoche.de_sitio`).
func _ofrecidas(ofertas: int) -> Array:
	var m := MejorasNoche.new()
	for mejora: String in MejorasNoche.MEJORAS:
		m.ofrecer[mejora] = existen.has(mejora) and not _cerrada(mejora)
	m.primero = mejoras_por_estrenar()
	var out: Array = []
	for i in ofertas:
		for sitio: String in MejorasNoche.SITIOS:
			var mejora := m.de_sitio(sitio)
			if mejora != "" and not out.has(mejora):
				out.append(mejora)
		if i < _cogidas.size():
			m.cogidas.append(_cogidas[i])
	return out

# ------------------------------------------------------------- leer misiones.cfg

## Se lee a mano y no con `ConfigFile`, que con una línea mal escrita calla o se queja de
## otra (`numeros.gd` lo cuenta entero) y escribe un ERROR en la consola.
func _leer_en(ruta: String, lista: PackedStringArray, nuevas: Array[Dictionary]) -> void:
	var f := ruta.get_file() + ": "
	var fa: FileAccess = FileAccess.open(ruta, FileAccess.READ) if FileAccess.file_exists(ruta) else null
	if fa == null:
		lista.append(f + "no se puede leer. Mira que exista y que no esté abierto en otro programa.")
		return
	var lineas := fa.get_as_text().trim_prefix(char(0xFEFF)).split("\n")
	fa.close()
	var nombre_bueno := RegEx.create_from_string("^[a-z0-9_]+$")
	var forma := RegEx.create_from_string("^([^=]+?)\\s*=\\s*(.*)$")
	# Cada misión: [id, su línea, {clave: valor escrito}].
	var crudas: Array = []
	var ids := {}
	for i in lineas.size():
		var l := lineas[i].strip_edges()
		if l == "" or l.begins_with(";"):
			continue
		var que := f + "la línea %d, «%s», " % [i + 1, _cita(l)]
		if l.begins_with("["):
			var id := l.trim_prefix("[").trim_suffix("]").strip_edges()
			if not l.ends_with("]") or nombre_bueno.search(id) == null:
				lista.append(que + "no se entiende. El nombre de una misión va entre corchetes, en minúsculas y sin espacios ni tildes: [dos_filas].")
				id = ""
			elif ids.has(id):
				lista.append(que + "repite una misión que ya está en la línea %d. Ponle otro nombre." % ids[id])
			else:
				ids[id] = i + 1
			crudas.append([id, i + 1, {}])
			continue
		var m := forma.search(l)
		if m == null:
			lista.append(que + "no se entiende. Cada línea tiene que ser «nombre = valor», un comentario que empieza por «;» o el nombre de una misión entre corchetes.")
			continue
		if crudas.is_empty():
			lista.append(que + "está antes de la primera misión. Ponla debajo del nombre de la suya, entre corchetes.")
			continue
		var claves: Dictionary = crudas[-1][2]
		if claves.has(m.get_string(1)):
			lista.append(que + "repite «%s» en la misma misión. Deja solo una." % _cita(m.get_string(1)))
			continue
		claves[m.get_string(1)] = m.get_string(2).trim_prefix("\"").trim_suffix("\"")
	var mejoras_dadas := {}
	for c: Array in crudas:
		if str(c[0]) == "":
			continue
		var antes := lista.size()
		var mision := _mision(str(c[0]), c[2], f + "en [%s] (línea %d), " % [c[0], c[1]], lista)
		if lista.size() > antes:
			continue
		if str(mision["premio"]).begins_with("mejora:"):
			if mejoras_dadas.has(mision["premio"]):
				lista.append(f + "[%s] y [%s] dan la misma mejora. Cada mejora la da una sola misión." % [
					mejoras_dadas[mision["premio"]], c[0]])
			mejoras_dadas[mision["premio"]] = c[0]
		nuevas.append(mision)
	if crudas.is_empty() and lista.is_empty():
		lista.append(f + "no hay ninguna misión. Cada una empieza por su nombre entre corchetes: [dos_filas].")

## Una misión, con sus claves miradas una a una. Los errores van a `lista`.
func _mision(id: String, claves: Dictionary, donde: String, lista: PackedStringArray) -> Dictionary:
	var clase := str(claves.get("clase", ""))
	if not CLASES.has(clase):
		lista.append(donde + ("falta la línea «clase»." if not claves.has("clase")
			else "no hay ninguna clase «%s»." % _cita(clase)) + " Las que valen: %s." % ", ".join(
			PackedStringArray(CLASES.keys())))
		return {}
	var piden: Array = CLASES[clase]
	var valen := ["clase", "mejora", "cera"]
	for k: String in piden:
		valen.append_array([k, "facil_" + k])
	for k: String in claves:
		if not valen.has(k):
			lista.append(donde + "la línea «%s» sobra. Las que valen aquí: %s." % [_cita(k),
				", ".join(PackedStringArray(valen))])
	var m := {"id": id, "clase": clase, "cuantas": 0, "segundos": 0, "facil_cuantas": 0,
		"facil_segundos": 0, "premio": ""}
	var bien := true
	var hay_facil := false
	for k: String in piden:
		var con_tiempo := k == "segundos"
		var desde: int = SEGUNDOS_MIN if con_tiempo else int(DESDE.get(clase, 1))
		var hasta: int = SEGUNDOS_MAX if con_tiempo else int(HASTA.get(clase, TOPE_CUANTAS))
		var campo := "segundos" if con_tiempo else "cuantas"
		if not claves.has(k):
			lista.append(donde + "falta la línea «%s»." % k)
			bien = false
			continue
		var normal := _entero(claves[k], k, desde, hasta, donde, lista)
		var facil := normal
		if claves.has("facil_" + k):
			hay_facil = true
			facil = _entero(claves["facil_" + k], "facil_" + k, desde, hasta, donde, lista)
		if normal < 0 or facil < 0:
			bien = false
			continue
		if (facil < normal) if con_tiempo else (facil > normal):
			lista.append(donde + "facil_%s (%d) pide más que %s (%d): la versión fácil tiene que ser más fácil." % [
				k, facil, k, normal])
			bien = false
		m[campo] = normal
		m["facil_" + campo] = facil
	if bien and not hay_facil:
		lista.append(donde + "falta su versión fácil: %s." % " o ".join(PackedStringArray(
			piden.map(func(k: String) -> String: return "facil_" + k))))
	elif bien and m["cuantas"] == m["facil_cuantas"] and m["segundos"] == m["facil_segundos"]:
		lista.append(donde + "la versión fácil pide lo mismo que la normal. Tiene que ser más fácil.")
	if claves.has("mejora") == claves.has("cera"):
		lista.append(donde + "el premio es uno solo: una línea «mejora» o una línea «cera», y %s." % (
			"están las dos" if claves.has("cera") else "no hay ninguna"))
	elif claves.has("mejora"):
		if not MEJORAS_DE_PREMIO.has(claves["mejora"]):
			lista.append(donde + "no hay ninguna mejora «%s» que se gane con una misión. Las que valen: %s." % [
				_cita(str(claves["mejora"])), ", ".join(PackedStringArray(MEJORAS_DE_PREMIO))])
		m["premio"] = "mejora:" + str(claves["mejora"])
	else:
		m["premio"] = "cera:%d" % _entero(claves["cera"], "cera", 1, CERA_MAX, donde, lista)
	return m

## El número entero de una línea, o −1 (con su error apuntado) si no vale.
func _entero(v: Variant, k: String, desde: int, hasta: int, donde: String,
		lista: PackedStringArray) -> int:
	var t := str(v)
	if not t.is_valid_int() or t.length() > 9 or int(t) < desde or int(t) > hasta:
		lista.append(donde + "%s tiene que ser un número entero de %d a %d, y pone «%s»." % [k, desde,
			hasta, _cita(t)])
		return -1
	return int(t)

static func _cita(linea: String) -> String:
	return linea if linea.length() <= CITA_MAX else linea.substr(0, CITA_MAX) + "…"

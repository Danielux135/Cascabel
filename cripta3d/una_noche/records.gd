extends RefCounted

## LAS MEJORES NOCHES de cada persona, sacadas de las grabaciones de «UNA NOCHE».
## No hay fichero de récords aparte: lo jugado ya está apuntado, y se lee de ahí.
##
##   · Solo cuentan los ficheros `*.csv` con `# juego=una_noche` y
##     `# automatico=0` en la cabecera: el jugador automático no tiene récords.
##   · La persona sale de la línea `# persona=` de la cabecera, con sus tildes,
##     NUNCA del nombre del fichero (que la lleva sin tildes).
##   · De cada noche se lee su `n_fin` (a = segundos, b = horas cumplidas, c = 1
##     si hubo alba). Una noche sin `n_fin` (dejada a medias o con la ventana
##     cerrada) no es una noche acabada y no cuenta.
##   · La mejor es la de más horas cumplidas; a igualdad, la que duró más.
##   · Como mucho se leen los `MAX_FICHEROS` ficheros más nuevos.
##
## Lo que devuelve `leer`:
##   {"personas": {"DANIEL": {"noches": int, "mejor_horas": int,
##                            "mejor_segundos": float, "alba": bool}},
##    "ultima": String, "tres_horas": bool}
## «noches» cuenta las noches acabadas; «alba», si alguna de sus noches vio el
## alba; «ultima» es quien jugó la grabación más nueva (aunque la dejara a medias),
## "" si no hay ninguna; «tres_horas», si alguien cumplió ya 3 horas en una noche.
##
## Con `huellas` (`[ayuda] mejores_de_ahora`), devuelve además «personas_ahora»: lo
## mismo que «personas», pero contando solo las noches de los ficheros cuya línea
## `# huella=` es una de esas (un fichero sin huella no cuenta). «personas», «ultima» y
## «tres_horas» no cambian: salen de todas las noches, como sin `huellas`. Sin
## `huellas` (lo de serie), «personas_ahora» no está y todo es como antes.

const MAX_FICHEROS := 300
const JUEGO := "una_noche"
## El renglón de los nombres de columna: lo que hay antes es la cabecera.
const COLUMNAS := "t;tramo;tipo;a;b;c;campana"

static func leer(carpeta: String, huellas: PackedStringArray = PackedStringArray()) -> Dictionary:
	var salida := {"personas": {}, "ultima": "", "tres_horas": false}
	if carpeta == "" or not DirAccess.dir_exists_absolute(carpeta):
		return salida
	# Los más nuevos primero: por la fecha del fichero y, a igualdad, por el nombre
	# (que empieza por el sello de fecha y hora).
	var lista: Array = []
	for nombre in DirAccess.get_files_at(carpeta):
		if nombre.to_lower().ends_with(".csv"):
			var ruta := carpeta.path_join(nombre)
			lista.append([FileAccess.get_modified_time(ruta), nombre, ruta])
	lista.sort_custom(func(x: Array, y: Array) -> bool:
		if int(x[0]) != int(y[0]):
			return int(x[0]) > int(y[0])
		return str(x[1]) > str(y[1]))
	var personas: Dictionary = salida["personas"]
	var ahora := {}
	if not huellas.is_empty():
		salida["personas_ahora"] = ahora
	var leidos := 0
	for fila: Array in lista:
		if leidos >= MAX_FICHEROS:
			break
		leidos += 1
		var texto := FileAccess.get_file_as_string(str(fila[2]))
		if texto == "":
			continue
		var meta := _cabecera(texto)
		if str(meta.get("juego", "")).strip_edges().to_lower() != JUEGO:
			continue
		if str(meta.get("automatico", "")).strip_edges() != "0":
			continue
		var persona := str(meta.get("persona", "")).strip_edges().to_upper()
		if persona == "":
			continue
		if str(salida["ultima"]) == "":
			salida["ultima"] = persona
		var de_ahora := not huellas.is_empty() \
			and str(meta.get("huella", "")).strip_edges() in huellas
		for nf: Array in _noches_acabadas(texto):
			var segundos: float = nf[0]
			var horas: int = nf[1]
			var alba: bool = nf[2]
			_sumar(personas, persona, segundos, horas, alba)
			if de_ahora:
				_sumar(ahora, persona, segundos, horas, alba)
			if horas >= 3:
				salida["tres_horas"] = true
	return salida

## Una noche acabada más de `persona`, en `personas`.
static func _sumar(personas: Dictionary, persona: String, segundos: float, horas: int,
		alba: bool) -> void:
	var previo: Dictionary = personas.get(persona, {})
	if previo.is_empty():
		previo = {"noches": 0, "mejor_horas": 0, "mejor_segundos": 0.0, "alba": false}
		personas[persona] = previo
	if es_mejor(horas, segundos, previo):
		previo["mejor_horas"] = horas
		previo["mejor_segundos"] = segundos
	previo["noches"] = int(previo["noches"]) + 1
	previo["alba"] = bool(previo["alba"]) or alba

## Si una noche de `horas` cumplidas y `segundos` de duración supera a la mejor
## de `previo` (vacío o sin noches: la supera).
static func es_mejor(horas: int, segundos: float, previo: Dictionary) -> bool:
	if previo.is_empty() or int(previo.get("noches", 0)) <= 0:
		return true
	var mh := int(previo.get("mejor_horas", 0))
	if horas != mh:
		return horas > mh
	return segundos > float(previo.get("mejor_segundos", 0.0))

# ------------------------------------------------------------------- por dentro

## Las líneas «# clave=valor» de antes del renglón de columnas.
static func _cabecera(texto: String) -> Dictionary:
	var meta := {}
	var fin := texto.find(COLUMNAS)
	var parte := texto if fin < 0 else texto.substr(0, fin)
	for linea in parte.split("\n", false):
		var l := linea.strip_edges()
		if not l.begins_with("#"):
			continue
		l = l.substr(1).strip_edges()
		var igual := l.find("=")
		if igual <= 0:
			continue
		var clave := l.substr(0, igual).strip_edges()
		# Si una clave se repite (la de las piezas), vale la primera: aquí no hace falta más.
		if not meta.has(clave):
			meta[clave] = l.substr(igual + 1)
	return meta

## Cada `n_fin` del fichero como [segundos, horas, alba].
static func _noches_acabadas(texto: String) -> Array:
	var out: Array = []
	var marca := ";n_fin;"
	var desde := texto.find(marca)
	while desde >= 0:
		var ini := texto.rfind("\n", desde) + 1
		var fin := texto.find("\n", desde)
		if fin < 0:
			fin = texto.length()
		var campos := texto.substr(ini, fin - ini).strip_edges().split(";")
		# t;tramo;n_fin;a;b;c;campana
		if campos.size() >= 6 and campos[2] == "n_fin":
			var segundos := campos[3].to_float() if campos[3].is_valid_float() else 0.0
			var horas := int(campos[4].to_float()) if campos[4].is_valid_float() else 0
			out.append([segundos, horas, campos[5].strip_edges() == "1"])
		desde = texto.find(marca, fin)
	return out

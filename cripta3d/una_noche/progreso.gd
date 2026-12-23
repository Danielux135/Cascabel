extends RefCounted

## LO QUE QUEDA ENTRE NOCHES (el libro): la cera de toda la vida, las misiones cumplidas,
## las mejoras abiertas y las noches que lleva cada misión sin cumplirse, por persona.
## Como los récords (`records.gd`), no hay fichero de partida aparte: sale de las
## grabaciones, leyendo las noches de la más vieja a la más nueva.
##
## CUENTA una noche si:
##   · su fichero es de «UNA NOCHE» (`# juego=una_noche`), de una persona
##     (`# automatico=0`) y con el libro encendido (`# n.libro.encendido=1`);
##   · tiene su renglón `n_libro` (si `misiones.cfg` estaba mal, no hubo libro y no lo
##     hay), y
##   · se acabó (`n_fin`), o se dejó a medias con `dejar_cobra`. Manda lo que decía
##     `[libro] dejar_cobra` AQUELLA noche (`# n.libro.dejar_cobra=`), no lo que diga
##     ahora: así cambiar esa línea no quita cera ya ganada ni da la que no se dio.
## Dos ficheros iguales letra a letra (una copia hecha con el Explorador) cuentan una vez.
##
## LO QUE LEE de cada noche (los apunta la escena):
##   n_libro   a = misiones a la vista, juntas con «+» · b = las que iban fáciles · c = la
##             cera que ya tenía
##   n_mision  a = misión cobrada · b = normal o facil · c = premio («mejora:x», «cera:n»)
##   n_cera    a = cuánta entra · b = de qué (hora o mision) · c = la de la noche
## y, de los de siempre, `n_hora` (las horas), `n_oferta` (c = las mejoras que salieron,
## juntas con «+») y `n_fin`.
## El último renglón, si el fichero se cortó a media línea, no vale. Y si se cortó entre
## `n_mision` y su `n_cera` (la misión ya no vuelve a salir), la cera sale de su premio.
##
## EL ESTADO de una persona (`estado_vacio`):
##   cera          la de toda la vida. Nunca baja.
##   cumplidas     los nombres de las misiones cobradas, en orden.
##   abiertas      las mejoras que le han abierto las misiones, en orden.
##   por_estrenar  las abiertas que aún no han salido en ninguna oferta: van las primeras.
##   fallos        misión -> noches que lleva a la vista sin cumplirse (solo las que
##                 cumplieron al menos la hora 1 y no cobraron ninguna misión: como solo se
##                 cobra una por noche, a las otras no se les cuenta).
##   noches        las noches contadas.
##
## Sin tope de ficheros (los récords leen los 300 más nuevos): si se olvidaran los
## viejos, la cera bajaría sola. Para que no pese, cada fichero se lee una vez por
## partida abierta, y otra solo si ha cambiado (`_ya`).

const Records := preload("res://cripta3d/una_noche/records.gd")
const JUEGO := "una_noche"
## Los renglones que se miran. El `tramo_ini` separa las noches de un mismo fichero.
const RENGLONES := ["tramo_ini", "n_libro", "n_mision", "n_cera", "n_hora", "n_oferta", "n_fin"]

## Lo ya leído: ruta -> [fecha, tamaño, ficha]. La ficha es [sesión, nombre, persona,
## noches, huella del texto], o vacía si ese fichero no cuenta.
static var _ya := {}

static func olvidar() -> void:
	_ya = {}

static func estado_vacio() -> Dictionary:
	return {"cera": 0, "cumplidas": [], "abiertas": [], "por_estrenar": [], "fallos": {},
		"noches": 0}

## Todas las personas de la carpeta: "DANIEL" -> su estado.
static func leer(carpeta: String) -> Dictionary:
	var personas := {}
	if carpeta == "" or not DirAccess.dir_exists_absolute(carpeta):
		return personas
	# De la más vieja a la más nueva, por el sello de fecha y hora de la cabecera (la
	# fecha del fichero cambia al copiarlo).
	var lista: Array = []
	for nombre in DirAccess.get_files_at(carpeta):
		if not nombre.to_lower().ends_with(".csv"):
			continue
		var ficha := _ficha(carpeta.path_join(nombre))
		if not ficha.is_empty():
			lista.append(ficha)
	lista.sort_custom(func(x: Array, y: Array) -> bool:
		return str(x[1]) < str(y[1]) if x[0] == y[0] else str(x[0]) < str(y[0]))
	var sumadas := {}
	for f: Array in lista:
		if sumadas.has(f[4]):
			continue
		sumadas[f[4]] = true
		if not personas.has(f[2]):
			personas[f[2]] = estado_vacio()
		for n: Dictionary in f[3]:
			sumar_noche(personas[f[2]], n)
	return personas

## El estado de `persona` en lo que devuelve `leer` (vacío si no hay nada suyo).
static func de(personas: Dictionary, persona: String) -> Dictionary:
	return personas.get(persona.strip_edges().to_upper(), estado_vacio())

## Suma UNA noche a `estado`. La misma cuenta para una noche leída de su grabación
## (`noches_de`) que para la que se acaba de jugar (`libro_noche.gd::noche`).
static func sumar_noche(estado: Dictionary, noche: Dictionary) -> void:
	if not bool(noche.get("acabada", false)) and not bool(noche.get("dejar_cobra", true)):
		return
	estado["noches"] = int(estado["noches"]) + 1
	estado["cera"] = int(estado["cera"]) + int(noche.get("cera", 0))
	# Las que han salido en una oferta ya no están por estrenar. ANTES de abrir las de hoy,
	# que son para la noche siguiente.
	var ofrecidas: Array = noche.get("ofrecidas", [])
	estado["por_estrenar"] = (estado["por_estrenar"] as Array).filter(
		func(m: String) -> bool: return not ofrecidas.has(m))
	var fallos: Dictionary = estado["fallos"]
	for m: Array in noche.get("misiones", []):
		var id := str(m[0])
		if not (estado["cumplidas"] as Array).has(id):
			(estado["cumplidas"] as Array).append(id)
		fallos.erase(id)
		var premio := str(m[2])
		if premio.begins_with("mejora:"):
			var mejora := premio.trim_prefix("mejora:")
			if mejora != "" and not (estado["abiertas"] as Array).has(mejora):
				(estado["abiertas"] as Array).append(mejora)
				(estado["por_estrenar"] as Array).append(mejora)
	if int(noche.get("horas", 0)) < 1 or not (noche.get("misiones", []) as Array).is_empty():
		return
	for id: String in noche.get("vistas", []):
		if not (estado["cumplidas"] as Array).has(id):
			fallos[id] = int(fallos.get(id, 0)) + 1

## Las noches CON LIBRO de una grabación, en orden.
static func noches_de(texto: String, dejar_cobra: bool) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	var noche := {}
	for campos: PackedStringArray in _renglones(texto):
		if campos[2] == "tramo_ini":
			noche = {"vistas": [], "cera": 0, "horas": 0, "misiones": [], "acabada": false,
				"dejar_cobra": dejar_cobra, "ofrecidas": [], "con_libro": false, "cera_de_mision": false}
			continue
		if noche.is_empty():
			continue
		match campos[2]:
			"n_libro":
				noche["vistas"] = Array(campos[3].split("+", false))
				# (Por marca y no con `out.has`: dos noches sin nada son iguales y son dos.)
				if not bool(noche["con_libro"]):
					noche["con_libro"] = true
					out.append(noche)
			"n_mision":
				(noche["misiones"] as Array).append([campos[3], campos[4], campos[5]])
			"n_cera":
				noche["cera"] = int(noche["cera"]) + maxi(_entero(campos[3]), 0)
				if campos[4] == "mision":
					noche["cera_de_mision"] = true
			"n_hora":
				noche["horas"] = maxi(noche["horas"], _entero(campos[3]))
			"n_oferta":
				(noche["ofrecidas"] as Array).append_array(Array(campos[5].split("+", false)))
			"n_fin":
				noche["acabada"] = true
	# Solo si en toda la noche no hay cera de misión: así no se cuenta dos veces. (Cada lectura
	# hace la cuenta entera; lo que se ponga aquí no se guarda en ningún sitio.)
	for x in out:
		if not bool(x["cera_de_mision"]):
			for m: Array in x["misiones"]:
				# (Si el premio era una mejora no hay número, y suma 0.)
				x["cera"] = int(x["cera"]) + maxi(_entero(str(m[2]).trim_prefix("cera:")), 0)
	return out

# ------------------------------------------------------------------- por dentro

## [sesión, nombre, persona, noches, huella] de un fichero, o vacía si no cuenta.
static func _ficha(ruta: String) -> Array:
	var fa := FileAccess.open(ruta, FileAccess.READ)
	if fa == null:
		return []
	var fecha := FileAccess.get_modified_time(ruta)
	var antes: Array = _ya.get(ruta, [])
	if not antes.is_empty() and antes[0] == fecha and antes[1] == fa.get_length():
		return antes[2]
	var ficha: Array = []
	var texto := fa.get_as_text()
	# El libro encendido, lo primero: los ficheros de antes del libro se van aquí.
	if texto.find("# n.libro.encendido=1") >= 0:
		var meta := Records._cabecera(texto)
		var persona := str(meta.get("persona", "")).strip_edges().to_upper()
		if persona != "" and str(meta.get("juego", "")).strip_edges().to_lower() == JUEGO \
				and str(meta.get("automatico", "")).strip_edges() == "0":
			var nombre := ruta.get_file()
			ficha = [str(meta.get("sesion", nombre)).strip_edges(), nombre, persona,
				noches_de(texto, str(meta.get("n.libro.dejar_cobra", "1")).strip_edges() != "0"),
				texto.md5_text()]
	_ya[ruta] = [fecha, fa.get_length(), ficha]
	return ficha

## Los renglones de `RENGLONES`, partidos en columnas y en el orden del fichero. Una
## grabación tiene miles y aquí interesan pocos: se buscan los que empiezan por «n_» y el
## `tramo_ini` (dos pasadas por el texto, y no una por nombre), y de esos se elige.
static func _renglones(texto: String) -> Array:
	var sitios: Array = []
	for marca: String in [";tramo_ini;", ";n_"]:
		var p := texto.find(marca)
		while p >= 0:
			sitios.append(p)
			p = texto.find(marca, p + 1)
	sitios.sort()
	var out: Array = []
	var fin := -1
	for p: int in sitios:
		# (Otra marca en el mismo renglón: una misión puede llamarse «n_algo».)
		if p < fin:
			continue
		fin = texto.find("\n", p)
		if fin < 0:
			break
		var ini := texto.rfind("\n", p) + 1
		# t;tramo;tipo;a;b;c;campana
		var campos := texto.substr(ini, fin - ini).strip_edges().split(";")
		if campos.size() == 7 and RENGLONES.has(campos[2]):
			out.append(campos)
	return out

static func _entero(t: String) -> int:
	return int(t.to_float()) if t.is_valid_float() else 0

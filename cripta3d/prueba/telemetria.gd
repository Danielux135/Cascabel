extends RefCounted

## LA GRABADORA de la prueba: apunta en un fichero, renglón a renglón, lo que
## pasa en la partida y en qué segundo. No decide nada y no mira la mesa: la
## escena (`prueba.gd`) le dice qué ha pasado y ella lo escribe.
##
## Con eso `cripta3d/herramientas/resultados.py` saca después la hoja: cuánto
## dura cada bola, por dónde se pierde, cada cuánto toca la campana, cuánto rato
## se tiene la bola parada en la pala, y si apuntando se saca más que
## aporreando.
##
## UN FICHERO POR SESIÓN, fuera del repo: en la carpeta hermana
## `<repo>/../cascabel-prueba/` (o donde diga `-- --registro=<carpeta>`). Se
## llama `<fecha>-<hora>_<PERSONA>_<modo>.csv`, va en UTF-8, separado por punto y
## coma, con unos renglones de cabecera que empiezan por `#`:
##
##     # cascabel-cripta-prueba 1
##     # sesion=20261204-093512
##     # persona=DANIEL
##     # modo=duelo
##     t;tramo;tipo;a;b;c;campana
##     0.0000;apuntar1;tramo_ini;apuntar;300;;0
##
## La lista de sucesos (`tipo`) y lo que lleva cada uno en `a`, `b` y `c` está en
## `cripta3d/prueba/LEEME.md`.
##
## SE VUELCA A DISCO A MENUDO (`volcar`, que la escena llama cada segundo de
## juego) porque la prueba se cierra con Alt+F4: lo que no esté volcado en ese
## momento se pierde. Un fichero que acaba a medias vale hasta su último renglón
## entero.

const VERSION := 1
const COLUMNAS := "t;tramo;tipo;a;b;c;campana"

## Dónde ha quedado el fichero (ruta de verdad, no `res://`). Vacía si no hay.
var ruta := ""
## Renglones de sucesos escritos.
var renglones := 0

var _f: FileAccess = null

## La carpeta hermana del repo. Fuera de él a propósito: Godot escanea todo lo
## que hay dentro, y lo que se juega no es del proyecto.
##
## LO QUE SE LANZA SIN NADIE DELANTE NO GRABA AHÍ. `godot3d.py` (con lo que se
## lanzan las pruebas automáticas y las capturas) deja dicha una carpeta de paso
## en la variable de entorno `CASCABEL_REGISTRO_AUTOMATICO`, y entonces la de
## por defecto es esa. Jugando de verdad (el `.bat`, el editor, la web) la
## variable no existe y todo es como siempre. Nació el 11-dic-2026: dos guiones
## de captura montaron la demo sin `--registro=` y dejaron 19 «noches» de un
## segundo entre las partidas de verdad. Una regla escrita no bastó; esto sí.
static func carpeta_por_defecto() -> String:
	var de_paso := OS.get_environment("CASCABEL_REGISTRO_AUTOMATICO")
	if de_paso != "":
		return de_paso
	return ProjectSettings.globalize_path("res://").path_join("../cascabel-prueba").simplify_path()

## "2026-12-04 09:35:12" → "20261204-093512".
static func sello() -> String:
	var ahora := Time.get_datetime_string_from_system(false, true)
	return ahora.replace("-", "").replace(":", "").replace(" ", "-")

## Un nombre de persona para el nombre del fichero: sin tildes ni espacios.
static func para_fichero(texto: String) -> String:
	var limpio := ""
	var con := "ÁÉÍÓÚÜÑáéíóúüñ"
	var sin := "AEIOUUNAEIOUUN"
	for letra in texto:
		var i := con.find(letra)
		var l: String = sin[i] if i >= 0 else letra
		if (l >= "A" and l <= "Z") or (l >= "a" and l <= "z") or (l >= "0" and l <= "9"):
			limpio += l.to_upper()
	return limpio if limpio != "" else "ANONIMO"

## Abre el fichero de una sesión y escribe la cabecera. `datos` son más
## renglones `# clave=valor` (los números con los que se ha jugado y la mesa).
## Un valor que sea una lista escribe UN RENGLÓN POR ELEMENTO con la misma
## clave (`# pieza=...`, una por pieza): en un diccionario la clave no se puede
## repetir. En la cabecera el `;` se deja tal cual, que ahí no separa columnas.
func abrir(carpeta: String, sesion: String, persona: String, modo: String,
		datos: Dictionary = {}) -> bool:
	cerrar()
	var err := DirAccess.make_dir_recursive_absolute(carpeta)
	if err != OK and not DirAccess.dir_exists_absolute(carpeta):
		push_warning("PRUEBA: no puedo crear la carpeta %s (error %d)" % [carpeta, err])
		return false
	var base := "%s_%s_%s" % [sesion, para_fichero(persona), modo]
	var destino := carpeta.path_join(base + ".csv")
	var n := 2
	while FileAccess.file_exists(destino):
		destino = carpeta.path_join("%s_%d.csv" % [base, n])
		n += 1
	_f = FileAccess.open(destino, FileAccess.WRITE)
	if _f == null:
		push_warning("PRUEBA: no puedo escribir %s (error %d)" % [destino, FileAccess.get_open_error()])
		return false
	ruta = destino
	renglones = 0
	_f.store_line("# cascabel-cripta-prueba %d" % VERSION)
	_f.store_line("# sesion=%s" % sesion)
	_f.store_line("# persona=%s" % persona)
	_f.store_line("# modo=%s" % modo)
	_f.store_line("# empezada=%s" % Time.get_datetime_string_from_system(false, true))
	for clave: String in datos:
		var valor: Variant = datos[clave]
		if valor is Array or valor is PackedStringArray:
			for elemento: Variant in valor:
				_f.store_line("# %s=%s" % [clave, _texto_cabecera(elemento)])
		else:
			_f.store_line("# %s=%s" % [clave, _texto_cabecera(valor)])
	_f.store_line(COLUMNAS)
	_f.flush()
	return true

func abierta() -> bool:
	return _f != null

## Un suceso: en qué segundo de juego, en qué tramo, qué, y hasta tres datos.
## `campana` dice si la campana que se ve estaba sonando en ese instante.
func apuntar(t: float, tramo: String, tipo: String, a: Variant = "", b: Variant = "",
		c: Variant = "", campana: bool = false) -> void:
	if _f == null:
		return
	_f.store_line("%.4f;%s;%s;%s;%s;%s;%d" % [t, tramo, tipo, _texto(a), _texto(b),
		_texto(c), 1 if campana else 0])
	renglones += 1

## Un renglón de comentario en mitad del fichero (`# ...`).
func nota(texto: String) -> void:
	if _f != null:
		_f.store_line("# " + texto.replace("\n", " "))

func volcar() -> void:
	if _f != null:
		_f.flush()

func cerrar() -> void:
	if _f == null:
		return
	_f.store_line("# cerrada=%s" % Time.get_datetime_string_from_system(false, true))
	_f.flush()
	_f.close()
	_f = null

## Un dato, como se escribe: los decimales con punto y cuatro cifras como mucho,
## y nada que rompa el renglón.
func _texto(v: Variant) -> String:
	match typeof(v):
		TYPE_FLOAT:
			return String.num(float(v), 4)
		TYPE_BOOL:
			return "1" if bool(v) else "0"
		TYPE_NIL:
			return ""
	return str(v).replace(";", ",").replace("\n", " ")

## Un valor de la cabecera: igual que un dato, pero el `;` se queda (las líneas
## `# campo=` y `# pieza=` lo usan para separar sus números).
func _texto_cabecera(v: Variant) -> String:
	if typeof(v) == TYPE_STRING or typeof(v) == TYPE_STRING_NAME:
		return str(v).replace("\n", " ").replace("\r", " ")
	return _texto(v)

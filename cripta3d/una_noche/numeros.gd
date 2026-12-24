extends RefCounted

## LOS NÚMEROS DE «UNA NOCHE»: lee `numeros.cfg`, lo valida y saca su huella.
##
## Es EL ÚNICO sitio de donde salen los números de balance y tacto de la demo.
## Por eso es estricto: en las secciones cerradas TODAS las claves son
## obligatorias y de su tipo, y una clave que falta, sobra o es de otro tipo es
## un error. Así ningún número sale de un valor escondido en el código.
##
##   · Secciones CERRADAS: vela, horas, campana, piezas, sonido, fin, ayuda, pantalla,
##     sala, mejoras, libro.
##   · Secciones de RAÍLES: carga, pagan, tocan. Sus claves son nombres de raíl
##     de la mesa grande (`MesaGrande.new().rampas`); un nombre que no es de un
##     raíl es un error, para cazar erratas. Lo que no aparece: carga ×1, no
##     paga, no toca (eso lo decide `reglas_noche.gd`, no esto).
##   · Una sección que no es ninguna de esas, error. Un fichero que no existe,
##     también.
##
## Y es estricto con los VALORES: un número que colgaría el juego, dividiría por
## cero o dejaría la noche sin fin es un error, no un número raro. Lo que pasa en
## los dos extremos de cada clave está en `MINIMOS`, `MAXIMOS` y compañía, con su
## porqué. El más grave: con `[horas] subida` por debajo de 1, el reparto «hora
## por hora» del toque (`noche.gd::_tocar`) no acaba nunca (un 0.15 escrito por
## 1.5 colgaba el juego en el segundo o tercer toque).
##
## Y es estricto con CÓMO ESTÁ ESCRITO, antes de dárselo a `ConfigFile` (que con
## varias cosas mal escritas no se queja, o se queja de otra cosa): cada línea mal
## escrita se dice con su número y con cómo se arregla. Ahí entran una línea que
## empieza por «#» (los comentarios empiezan por «;»), un número escrito «.5» o
## «+5», una línea antes del primer apartado, y una línea o un apartado REPETIDOS
## (`ConfigFile` se queda con el último sin avisar, y quien cambia el primero cree
## que el número no hace nada). Una línea o un apartado con mayúsculas de más
## («TOPE», «[VELA]») da un solo error que lo dice, no «falta» y «sobra». Un
## comentario detrás de un apartado («[vela] ; la vela») se dice como tal. Y un
## «.5» o un «+5» en una línea de sí/no, o un «.5» en una de número entero, no
## propone el número arreglado (sería el error siguiente): dice qué va ahí, con
## su ejemplo. Un «+5» en una de número entero sí se propone («5»): ya es entero.
##
## La línea que un error copia entre «…» va recortada a sus primeros `CITA_MAX`
## caracteres (`_cita`): copiada entera, un comentario largo sacaba el cartel de
## la portada por debajo de la pantalla.
##
## `leer` es todo o nada: si el fichero tiene un error, `valores` y `ruta` se
## quedan como estaban (los últimos números buenos) y `error` dice qué pasa y cómo
## se arregla, empezando por el nombre del fichero, para que quien lo lea en el
## cartel sepa qué tocar con el Bloc de notas.
##
## Los números se guardan como `float` y los sí/no como `bool`: `4` y `4.0` son
## el mismo número, y la huella no los distingue.

const MesaGrande := preload("res://cripta3d/grande/mesa_grande.gd")

const RUTA_POR_DEFECTO := "res://cripta3d/una_noche/numeros.cfg"

const NUMERO := 0
const SI_NO := 1

## Las secciones cerradas, con todas sus claves y el tipo de cada una.
const CERRADAS := {
	"vela": {"inicial": NUMERO, "tope": NUMERO, "por_drenaje": NUMERO,
		"encendido_solo": NUMERO, "regalo_hora": NUMERO, "baja": NUMERO},
	"horas": {"precio_hora_1": NUMERO, "animas_por_hora": NUMERO, "subida": NUMERO,
		"horas_alba": NUMERO, "alba_termina": SI_NO},
	"campana": {"carga_entradas": NUMERO, "sonando": NUMERO, "derrame": NUMERO},
	"piezas": {"bumper": NUMERO, "incensario": NUMERO, "sling": NUMERO, "diana": NUMERO,
		"exvoto": NUMERO, "banco": NUMERO, "banco_exvotos": NUMERO, "torno": NUMERO,
		"torno_abside": NUMERO, "sarcofago": NUMERO, "relicario": NUMERO,
		"relicario_aparte": SI_NO},
	"sonido": {"toque_mediano_s": NUMERO, "toque_grande_s": NUMERO, "campanas_db": NUMERO,
		"esquila_db": NUMERO, "vela_db": NUMERO, "cripta": SI_NO, "llamada_cada_s": NUMERO,
		"llamada_db": NUMERO, "llamada_arriba": SI_NO, "latido_en_saque": SI_NO,
		"ensena_db": NUMERO, "agache_db": NUMERO, "mesa_cripta": SI_NO,
		"braseros_afinados": SI_NO, "mesa_db": NUMERO, "pala_db": NUMERO, "sala_db": NUMERO,
		"tope_rafaga": NUMERO, "agache_hora": SI_NO, "aire_calla_al_final": SI_NO,
		"primera_bola_suena": SI_NO, "dianas_sueltas": SI_NO, "campanada_por_valor": SI_NO,
		"mejoras": SI_NO, "mejoras_db": NUMERO},
	"fin": {"apagado": NUMERO, "espera": NUMERO, "cuenta_mejoras": SI_NO},
	"ayuda": {"pistas_noches": NUMERO, "pistas_campana": SI_NO, "vela_2d": SI_NO,
		"espera_portada": NUMERO, "mejores_de_ahora": SI_NO, "pausa_explica": SI_NO,
		"pistas_guia": SI_NO, "mas_claro": SI_NO},
	"pantalla": {"letrero_campana": SI_NO, "segundos_vela": SI_NO},
	"sala": {"disco": SI_NO, "bocas_arden": SI_NO, "campanilla": SI_NO,
		"campana_grande": NUMERO, "rotulo_campana": SI_NO, "derrame_visible": SI_NO,
		"subir_vale": NUMERO},
	"mejoras": {"encendidas": SI_NO, "braseros": SI_NO, "lapidas": SI_NO, "vela": SI_NO,
		"mas_brasero": NUMERO, "tope_brasero": NUMERO, "paso_lapida": NUMERO,
		"fila_doble": NUMERO, "vela_fila": NUMERO, "letrero": NUMERO, "se_nota": SI_NO,
		"cuenco": SI_NO, "fuelle": SI_NO, "pabilo": SI_NO, "tres_golpes": SI_NO,
		"fuelle_menos": NUMERO, "tercera_vale": NUMERO},
	"libro": {"encendido": SI_NO, "a_la_vista": NUMERO, "dejar_cobra": SI_NO,
		"facil_tras": NUMERO, "linea": SI_NO, "despertares": SI_NO, "cera_prestada": NUMERO,
		"despierta_campana": NUMERO, "despierta_anima": NUMERO, "despierta_doble": NUMERO,
		"despierta_regalo": NUMERO},
}
## Las secciones de raíles y el tipo de sus valores.
const DE_RAILES := {"carga": NUMERO, "pagan": NUMERO, "tocan": SI_NO}
## El orden en que se nombran las secciones en los errores.
const ORDEN := ["vela", "horas", "campana", "carga", "pagan", "tocan", "piezas", "sonido",
	"fin", "ayuda", "pantalla", "sala", "mejoras", "libro"]

## Cómo se escribe cada línea, para el «por ejemplo» de un error. El juego NUNCA
## los usa, pero quien lee el error puede copiarlos tal cual: son los valores que
## trae `numeros.cfg`, y `sonda_reglas.gd` comprueba que lo sigan siendo (los de
## [carga], [pagan] y [tocan], que valen para cualquier raíl, son el de alguno).
const EJEMPLOS := {
	"vela.inicial": "170.0", "vela.tope": "200.0", "vela.por_drenaje": "4.0",
	"vela.encendido_solo": "30.0", "vela.regalo_hora": "20.0", "vela.baja": "20.0",
	"horas.precio_hora_1": "180.0", "horas.animas_por_hora": "180.0", "horas.subida": "1.35",
	"horas.horas_alba": "4", "horas.alba_termina": "false",
	"campana.carga_entradas": "1.6", "campana.sonando": "4.0", "campana.derrame": "0.5",
	"piezas.bumper": "100", "piezas.incensario": "50", "piezas.sling": "30",
	"piezas.diana": "250", "piezas.exvoto": "125", "piezas.banco": "2500",
	"piezas.banco_exvotos": "1250", "piezas.torno": "80", "piezas.torno_abside": "80",
	"piezas.sarcofago": "5000", "piezas.relicario": "2500", "piezas.relicario_aparte": "true",
	"sonido.toque_mediano_s": "17.0", "sonido.toque_grande_s": "31.0",
	"sonido.campanas_db": "0.0", "sonido.esquila_db": "0.0", "sonido.vela_db": "0.0",
	"sonido.cripta": "true", "sonido.llamada_cada_s": "8.0", "sonido.llamada_db": "-6.0",
	"sonido.llamada_arriba": "true", "sonido.latido_en_saque": "true",
	"sonido.ensena_db": "0.0", "sonido.agache_db": "-8.0",
	"sonido.mesa_cripta": "true", "sonido.braseros_afinados": "false", "sonido.mesa_db": "0.0",
	"sonido.pala_db": "0.0", "sonido.sala_db": "0.0", "sonido.tope_rafaga": "3",
	"sonido.agache_hora": "false", "sonido.aire_calla_al_final": "false",
	"sonido.primera_bola_suena": "false", "sonido.dianas_sueltas": "false",
	"sonido.campanada_por_valor": "false", "sonido.mejoras": "false", "sonido.mejoras_db": "0.0",
	"fin.apagado": "1.0", "fin.espera": "0.5", "fin.cuenta_mejoras": "false",
	"ayuda.pistas_noches": "3", "ayuda.pistas_campana": "false", "ayuda.vela_2d": "false",
	"ayuda.espera_portada": "0.0", "ayuda.mejores_de_ahora": "false",
	"ayuda.pausa_explica": "false", "ayuda.pistas_guia": "false", "ayuda.mas_claro": "false",
	"pantalla.letrero_campana": "false", "pantalla.segundos_vela": "false",
	"sala.disco": "true", "sala.bocas_arden": "true", "sala.campanilla": "false",
	"sala.campana_grande": "2", "sala.rotulo_campana": "false",
	"sala.derrame_visible": "false", "sala.subir_vale": "1.0",
	"mejoras.encendidas": "false", "mejoras.braseros": "true", "mejoras.lapidas": "true",
	"mejoras.vela": "true", "mejoras.mas_brasero": "100", "mejoras.tope_brasero": "1000",
	"mejoras.paso_lapida": "1.0", "mejoras.fila_doble": "2.0", "mejoras.vela_fila": "12.0",
	"mejoras.letrero": "0", "mejoras.se_nota": "false", "mejoras.cuenco": "false",
	"mejoras.fuelle": "false", "mejoras.pabilo": "false", "mejoras.tres_golpes": "false",
	"mejoras.fuelle_menos": "1.0", "mejoras.tercera_vale": "3.0",
	"libro.encendido": "false", "libro.a_la_vista": "3", "libro.dejar_cobra": "true",
	"libro.facil_tras": "2", "libro.linea": "true",
	"libro.despertares": "false", "libro.cera_prestada": "0", "libro.despierta_campana": "1",
	"libro.despierta_anima": "5", "libro.despierta_doble": "12", "libro.despierta_regalo": "25",
	"carga": "1.0", "pagan": "1500", "tocan": "true",
}

## Los raíles con el nombre que tienen en el juego, en el orden en que se dicen.
## Los de la mesa que no están aquí (el saque y los sumideros) van detrás, sin él.
const NOMBRES_DE_JUEGO := {"orbita": "GALERÍA", "cometa": "TOBOGÁN", "estacion": "CORO",
	"gusano": "CATACUMBA", "escalinata": "ESCALINATA", "altar": "ALTAR", "bajada": "ESCALERA"}

## LO QUE CADA CLAVE ADMITE, y por qué. Ningún número puede ser negativo (salvo
## los decibelios) ni pasar de `TECHO`; además:
##
## Desde un mínimo (incluido). Con menos, la cuenta de la vela no acaba:
##   · subida < 1: lo que falta para la siguiente hora encoge en cada vuelta del
##     reparto y un toque grande no termina nunca de repartirse;
##   · precio_hora_1 o animas_por_hora < 1: con subida 1, una hora cuesta casi
##     nada y un toque son millones de horas (y con 0, una división por cero).
## (Y tres de las mejoras, que no cuelgan nada pero con menos no son mejora:
## `tope_brasero` por debajo de un brasero normal, y `fila_doble` y `tercera_vale` por
## debajo de 1, harían valer MENOS la pieza o la campanada con la mejora que sin ella. Y
## `subir_vale` por debajo de 1 no haría nada: el ÁBSIDE no se enciende.)
const MINIMOS := {"horas.subida": 1.0, "horas.precio_hora_1": 1.0,
	"horas.animas_por_hora": 1.0, "mejoras.tope_brasero": 100.0, "mejoras.fila_doble": 1.0,
	"mejoras.tercera_vale": 1.0, "sala.subir_vale": 1.0}
## Mayor que cero. Con 0: `tope` deja la vela sin sitio; `carga_entradas` divide
## por cero al cargar.
const POSITIVOS := ["vela.tope", "campana.carga_entradas"]
## Hasta un máximo (incluido). Con más, la noche no acaba en la práctica:
##   · tope: una vela de horas no se apaga nunca jugando;
##   · encendido_solo: si nadie toca, la vela sin encender no arde, y la noche
##     no avanzaría;
##   · apagado y espera: el cartel de fin no sale, o no responde, y no se puede
##     seguir;
##   · horas_alba: el candelero (`mundo/candelero.gd`) solo tiene `MAX_HORAS` =
##     5 velitas de hora y la del alba, así que como mucho 6. Con 7 o más, las
##     horas de la sexta en adelante no tendrían velita (y el fogonazo de la
##     sexta saldría en la del alba). Ojo: que haya velita no es que quepa en
##     la repisa. Mirado en captura a 1920×1080: con 4 hay hueco, con 5 salen
##     justas y con 6 se pisan unos 2 px (la del alba, unos 5) y se cuentan por
##     las llamas. `sonda_reglas.gd` comprueba que este máximo sigue siendo
##     `MAX_HORAS` + 1;
##   · los decibelios: más de 12 satura el sonido (antes se admitía hasta 24, y
##     con eso el sonido se rompía);
##   · agache_db: es cuánto BAJA la mesa con la campanada. Con más de 0 la subiría
##     (con 24, un golpe de la mesa pasaría de 0 dB y saturaría).
const MAXIMOS := {"vela.tope": 3600.0, "vela.encendido_solo": 3600.0, "fin.apagado": 10.0,
	"fin.espera": 10.0, "horas.horas_alba": 6.0, "sonido.campanas_db": 12.0,
	"sonido.esquila_db": 12.0, "sonido.vela_db": 12.0, "sonido.llamada_db": 12.0,
	"sonido.ensena_db": 12.0, "sonido.agache_db": 0.0, "sonido.mesa_db": 12.0,
	"sonido.pala_db": 12.0, "sonido.sala_db": 12.0, "sala.campana_grande": 2.0,
	"ayuda.espera_portada": 5.0, "mejoras.mas_brasero": 1000.0,
	"mejoras.tope_brasero": 10000.0, "mejoras.paso_lapida": 5.0, "mejoras.fila_doble": 5.0,
	"mejoras.vela_fila": 60.0, "mejoras.letrero": 2.0, "mejoras.fuelle_menos": 2.0,
	"mejoras.tercera_vale": 5.0, "libro.a_la_vista": 3.0, "sonido.mejoras_db": 12.0,
	"sala.subir_vale": 5.0, "libro.cera_prestada": 1000.0, "libro.despierta_campana": 1000.0,
	"libro.despierta_anima": 1000.0, "libro.despierta_doble": 1000.0,
	"libro.despierta_regalo": 1000.0}
## Por qué no se puede pasar del máximo, cuando no se ve solo: va detrás del error.
const POR_QUE_MAXIMO := {
	"horas.horas_alba": "el candelero solo tiene cinco velitas de hora y la del alba",
	"sonido.agache_db": "el agache solo baja la mesa (0 = no baja)",
	"sonido.campanas_db": "más fuerte, el sonido se rompe",
	"sonido.esquila_db": "más fuerte, el sonido se rompe",
	"sonido.vela_db": "más fuerte, el sonido se rompe",
	"sonido.llamada_db": "más fuerte, el sonido se rompe",
	"sonido.ensena_db": "más fuerte, el sonido se rompe",
	"sonido.mesa_db": "más fuerte, el sonido se rompe",
	"sonido.pala_db": "más fuerte, el sonido se rompe",
	"sonido.sala_db": "más fuerte, el sonido se rompe",
	"sonido.mejoras_db": "más fuerte, el sonido se rompe",
	"sala.campana_grande": "2 es la campana entera, 1 apagada y 0 fuera",
	"ayuda.espera_portada": "más, la portada tardaría demasiado en dejar empezar"}
## LO QUE VALE, dicho detrás de CUALQUIER error de su línea (negativo, con decimales,
## de otro tipo o mal escrito), cuando lo que pide el error no basta para acertar. Con
## `campana_grande` = -1, 1.5 o «si» el aviso decía qué estaba mal, pero no qué valía (y
## con «si» proponía «true / false», que ahí no vale). Con 3 lo dice ya `POR_QUE_MAXIMO`.
const LO_QUE_VALE := {
	"sala.campana_grande": "Vale 0, 1 o 2: 2, la campana grande entera; 1, apagada; 0, fuera",
	"mejoras.letrero": "Vale 0, 1 o 2: 0, no sale; 1, al coger una mejora; 2, además en el suelo",
	"libro.a_la_vista": "Con 1 se ve una misión; con 3, tres"}
## Lo que solo vale con unos números contados (22-dic): el resto, aunque caiga en medio,
## es un error. `a_la_vista`: una misión o tres (con dos, nadie ha pensado qué se ve).
const SOLO_VALEN := {"libro.a_la_vista": [1, 3]}
## O 0 o desde un mínimo (incluido). `llamada_cada_s`: 0 es «no repite»; entre 0 y 1 el
## tintín (0,8 s) se pisaría a sí mismo y, con muy poco, repetiría cada fotograma y les
## quitaría la voz a las campanadas, que van en su misma rueda. `tope_rafaga`: 0 es «sin
## tope»; con 1, el banco completo no suena nunca (la diana que lo completa llega en el
## mismo instante y se queda el único sitio), así que desde 2.
const CERO_O_DESDE := {"sonido.llamada_cada_s": 1.0, "sonido.tope_rafaga": 2.0}
## Por qué no vale lo de entre 0 y el mínimo, cuando no se ve solo: va detrás del error.
const POR_QUE_CERO_O_DESDE := {
	"sonido.tope_rafaga": "con 1, el banco completo no sonaría nunca (0 = sin tope)"}
## Ningún otro número pasa de aquí: más es una errata (un repique así desborda
## la cuenta de la campana).
const TECHO := 1000000.0
## Lo que tiene que ser un número entero (vale `4` y vale `4.0`), y desde cuál.
const ENTEROS := {"horas.horas_alba": 1, "ayuda.pistas_noches": 0, "sonido.tope_rafaga": 0,
	"sala.campana_grande": 0, "mejoras.letrero": 0, "libro.a_la_vista": 1, "libro.facil_tras": 0,
	"libro.cera_prestada": 0, "libro.despierta_campana": 1, "libro.despierta_anima": 1,
	"libro.despierta_doble": 1, "libro.despierta_regalo": 1}
## Lo que va de 0 a 1.
const PARTES := ["campana.derrame"]
## Lo que puede ser negativo (son decibelios), y hasta dónde.
const NEGATIVOS_VALEN := {"sonido.campanas_db": -60.0, "sonido.esquila_db": -60.0,
	"sonido.vela_db": -60.0, "sonido.llamada_db": -60.0, "sonido.ensena_db": -60.0,
	"sonido.agache_db": -60.0, "sonido.mesa_db": -60.0, "sonido.pala_db": -60.0,
	"sonido.sala_db": -60.0, "sonido.mejoras_db": -60.0}

## Lo más que se copia de una línea del fichero en un error. Más, y el cartel no
## cabe: el comentario de `[horas] subida` pasa de 390 caracteres, y con «#» en
## vez de «;» delante el error medía unos 470.
const CITA_MAX := 40

var ruta := ""
var error := ""                 # "" si todo bien; si no, qué pasa, en castellano llano
var errores := PackedStringArray()   # todos los errores de la última lectura, uno por renglón
var valores: Dictionary = {}    # "seccion.clave" -> Variant

static var _railes := PackedStringArray()

## Los nombres de los raíles de la mesa grande, en su orden.
static func railes_de_la_mesa() -> PackedStringArray:
	if _railes.is_empty():
		var mesa := MesaGrande.new()
		for r in mesa.rampas:
			_railes.append(r.nombre)
	return _railes

## true si se leyó entero y sin error. Admite rutas `res://` y de disco (`C:/…`).
func leer(p_ruta: String) -> bool:
	var lista := PackedStringArray()
	var nuevos := {}
	_leer_en(p_ruta, lista, nuevos)
	errores = lista
	if lista.is_empty():
		ruta = p_ruta
		valores = nuevos
		error = ""
		return true
	error = lista[0]
	if lista.size() > 1:
		error += " (y %d %s más)" % [lista.size() - 1,
			"error" if lista.size() == 2 else "errores"]
	return false

func dame(seccion: String, clave: String, por_defecto: Variant) -> Variant:
	return valores.get("%s.%s" % [seccion, clave], por_defecto)

## clave -> valor de esa sección.
func tabla(seccion: String) -> Dictionary:
	var t := {}
	var prefijo := seccion + "."
	for k: String in valores:
		if k.begins_with(prefijo):
			t[k.substr(prefijo.length())] = valores[k]
	return t

## Los 8 primeros hex del sha256 de las líneas «seccion.clave=valor» ordenadas,
## con el valor en forma canónica: no cambia con comentarios, espacios ni orden,
## y `4` y `4.0` dan lo mismo.
func huella() -> String:
	return _huella_de(valores)

## La huella que tendrían los números de ahora con `cambios` ("seccion.clave" -> valor)
## puestos encima: la de serie no cambia. La usa `[ayuda] mejores_de_ahora`, que cambia
## la huella ella sola: así se sabe la de los mismos números con ella encendida y apagada.
func huella_con(cambios: Dictionary) -> String:
	var v := valores.duplicate()
	for k: String in cambios:
		v[k] = cambios[k]
	return _huella_de(v)

static func _huella_de(vals: Dictionary) -> String:
	var lineas := PackedStringArray()
	for k: String in vals:
		lineas.append("%s=%s" % [k, canonico(vals[k])])
	lineas.sort()
	return "\n".join(lineas).sha256_text().substr(0, 8)

static func canonico(v: Variant) -> String:
	if typeof(v) == TYPE_BOOL:
		return "true" if v else "false"
	return var_to_str(float(v))

## «orbita (GALERÍA), cometa (TOBOGÁN), …, lanzadera, sumidero_izq, sumidero_der»:
## los raíles que valen en [carga], [pagan] y [tocan], con su nombre del juego.
static func railes_que_valen() -> String:
	var mesa := railes_de_la_mesa()
	var t := PackedStringArray()
	for k: String in NOMBRES_DE_JUEGO:
		if k in mesa:
			t.append("%s (%s)" % [k, NOMBRES_DE_JUEGO[k]])
	for k: String in mesa:
		if not NOMBRES_DE_JUEGO.has(k):
			t.append(k)
	return ", ".join(t)

# ------------------------------------------------------------------- por dentro

func _leer_en(p_ruta: String, lista: PackedStringArray, nuevos: Dictionary) -> void:
	if p_ruta == "":
		lista.append("No se ha dicho qué fichero de números leer.")
		return
	var f := p_ruta.get_file() + ": "
	var fa: FileAccess = null
	if FileAccess.file_exists(p_ruta):
		fa = FileAccess.open(p_ruta, FileAccess.READ)
	if fa == null:
		lista.append(f + "no se puede leer. Mira que exista y que no esté abierto en otro programa.")
		return
	# Sin la marca que el Bloc de notas pone delante al guardar en UTF-8.
	var texto := fa.get_as_text().trim_prefix(char(0xFEFF))
	fa.close()
	var mala := _linea_mala(texto)
	if mala != "":
		lista.append(f + mala)
		return
	# Lo repetido no impide leer (ConfigFile se queda con lo último), pero es un
	# error: se dice, y se sigue mirando lo demás.
	for r: String in _repetidas(texto):
		lista.append(f + r)
	var cfg := ConfigFile.new()
	if cfg.parse(texto) != OK:
		lista.append(f + "no se entiende cómo está escrito. Cada línea tiene que ser «nombre = valor», un comentario que empieza por «;» o un apartado entre corchetes, como [vela].")
		return
	var secciones := cfg.get_sections()
	# Un apartado bueno escrito con mayúsculas («[VELA]»): un solo error, el de la
	# mayúscula, y no además «no hay ningún apartado [VELA]» y «falta [vela]».
	var en_mayusculas := {}
	for s: String in secciones:
		if CERRADAS.has(s) or DE_RAILES.has(s):
			continue
		var bueno := s.to_lower()
		if (CERRADAS.has(bueno) or DE_RAILES.has(bueno)) and not cfg.has_section(bueno):
			en_mayusculas[bueno] = true
			lista.append(f + "el apartado [%s] va en minúsculas: [%s]." % [s, bueno])
			continue
		lista.append(f + "no hay ningún apartado [%s]. Los que valen: %s. Mira si está bien escrito." % [
			s, _lista(ORDEN, "[%s]")])
	for s: String in ORDEN:
		if en_mayusculas.has(s):
			continue
		if CERRADAS.has(s):
			_cerrada(cfg, s, f, lista, nuevos)
		elif cfg.has_section(s):
			_de_railes(cfg, s, f, lista, nuevos)
	# Lo que depende de dos claves a la vez.
	if nuevos.has("sonido.toque_mediano_s") and nuevos.has("sonido.toque_grande_s"):
		var m := float(nuevos["sonido.toque_mediano_s"])
		var g := float(nuevos["sonido.toque_grande_s"])
		if m >= g:
			lista.append(f + "en [sonido], toque_mediano_s tiene que ser menor que toque_grande_s (si no, nunca suena la campanada mediana), y pone %s y %s." % [
				_numero(m), _numero(g)])

func _cerrada(cfg: ConfigFile, s: String, f: String, lista: PackedStringArray,
		nuevos: Dictionary) -> void:
	var claves: Dictionary = CERRADAS[s]
	if not cfg.has_section(s):
		lista.append(f + "falta el apartado [%s] entero. Añádelo, con sus líneas: %s." % [s,
			_lista(claves.keys())])
		return
	# Una línea buena escrita con mayúsculas («TOPE»): un solo error, el de la
	# mayúscula, en vez de «falta tope» y «TOPE sobra». Clave buena -> como está.
	var en_mayusculas := {}
	for k: String in cfg.get_section_keys(s):
		if not claves.has(k) and claves.has(k.to_lower()) and not cfg.has_section_key(s, k.to_lower()):
			en_mayusculas[k.to_lower()] = k
	for k: String in claves:
		if not cfg.has_section_key(s, k):
			if en_mayusculas.has(k):
				lista.append(f + "en [%s], la línea «%s» va en minúsculas: %s." % [s,
					en_mayusculas[k], k])
				continue
			lista.append(f + "falta la línea «%s» en [%s]. Añádela, por ejemplo: %s = %s." % [k, s,
				k, EJEMPLOS.get("%s.%s" % [s, k], "")])
			continue
		_valor(s, k, cfg.get_value(s, k), int(claves[k]), f, lista, nuevos)
	for k: String in cfg.get_section_keys(s):
		if not claves.has(k) and en_mayusculas.get(k.to_lower(), "") != k:
			lista.append(f + "en [%s], la línea «%s» sobra: ahí no vale. Las que valen: %s. Quítala, o mira si está bien escrita." % [
				s, k, _lista(claves.keys())])

func _de_railes(cfg: ConfigFile, s: String, f: String, lista: PackedStringArray,
		nuevos: Dictionary) -> void:
	var railes := railes_de_la_mesa()
	for k: String in cfg.get_section_keys(s):
		if k not in railes and k.to_lower() in railes and not cfg.has_section_key(s, k.to_lower()):
			lista.append(f + "en [%s], la línea «%s» va en minúsculas: %s." % [s, k, k.to_lower()])
			continue
		if k not in railes:
			lista.append(f + "en [%s], «%s» no es un raíl. Los que valen: %s." % [s, k,
				railes_que_valen()])
			continue
		_valor(s, k, cfg.get_value(s, k), int(DE_RAILES[s]), f, lista, nuevos)

## Mira un valor y, si está mal, apunta el error en `lista`. Detrás del error de una
## línea con `LO_QUE_VALE` va lo que vale (salvo en el de pasarse del máximo, que ya
## lo dice con su `POR_QUE_MAXIMO`).
func _valor(s: String, k: String, v: Variant, tipo: int, f: String, lista: PackedStringArray,
		nuevos: Dictionary) -> void:
	var antes := lista.size()
	_valor_sin_mas(s, k, v, tipo, f, lista, nuevos)
	var clave := "%s.%s" % [s, k]
	if lista.size() > antes and LO_QUE_VALE.has(clave):
		var ultimo := lista[lista.size() - 1]
		if not (POR_QUE_MAXIMO.has(clave) and ultimo.ends_with(str(POR_QUE_MAXIMO[clave]) + ".")):
			lista[lista.size() - 1] = ultimo + " " + str(LO_QUE_VALE[clave]) + "."

func _valor_sin_mas(s: String, k: String, v: Variant, tipo: int, f: String, lista: PackedStringArray,
		nuevos: Dictionary) -> void:
	var donde := f + "en [%s], %s" % [s, k]
	var clave := "%s.%s" % [s, k]
	var ejemplo := "%s = %s" % [k, EJEMPLOS.get(clave, EJEMPLOS.get(s, ""))]
	if tipo == SI_NO:
		if typeof(v) != TYPE_BOOL:
			lista.append("%s tiene que ser true (sí) o false (no), y pone «%s». Por ejemplo: %s." % [
				donde, _dicho(v), ejemplo])
			return
		nuevos[clave] = bool(v)
		return
	if typeof(v) != TYPE_INT and typeof(v) != TYPE_FLOAT:
		lista.append("%s tiene que ser un número, y pone «%s». Por ejemplo: %s." % [donde, _dicho(v),
			ejemplo])
		return
	var x := float(v)
	var bajo := float(NEGATIVOS_VALEN.get(clave, 0.0))
	var alto := float(MAXIMOS.get(clave, TECHO))
	if not is_finite(x) or x > alto:
		var por_que := (": " + str(POR_QUE_MAXIMO[clave])) if POR_QUE_MAXIMO.has(clave) else ""
		lista.append("%s no puede pasar de %s, y pone %s%s." % [donde, _numero(alto), _dicho(v),
			por_que])
		return
	if MINIMOS.has(clave) and x < float(MINIMOS[clave]):
		lista.append("%s tiene que ser %s o más, y pone %s." % [donde,
			_numero(float(MINIMOS[clave])), _dicho(v)])
		return
	if clave in POSITIVOS and x <= 0.0:
		lista.append("%s tiene que ser mayor que 0, y pone %s." % [donde, _dicho(v)])
		return
	if CERO_O_DESDE.has(clave) and x > 0.0 and x < float(CERO_O_DESDE[clave]):
		var por_que_cero := (": " + str(POR_QUE_CERO_O_DESDE[clave])) if POR_QUE_CERO_O_DESDE.has(clave) else ""
		lista.append("%s tiene que ser 0 o %s o más, y pone %s%s." % [donde,
			_numero(float(CERO_O_DESDE[clave])), _dicho(v), por_que_cero])
		return
	if x < bajo:
		if bajo == 0.0:
			lista.append("%s no puede ser negativo, y pone %s." % [donde, _dicho(v)])
		else:
			lista.append("%s no puede bajar de %s, y pone %s." % [donde, _numero(bajo), _dicho(v)])
		return
	if ENTEROS.has(clave) and x != floorf(x):
		lista.append("%s tiene que ser un número entero (sin decimales), y pone %s." % [donde,
			_dicho(v)])
		return
	if ENTEROS.has(clave) and x < float(ENTEROS[clave]):
		lista.append("%s tiene que ser %d o más, y pone %s." % [donde, int(ENTEROS[clave]), _dicho(v)])
		return
	if SOLO_VALEN.has(clave) and int(x) not in (SOLO_VALEN[clave] as Array):
		var valen := PackedStringArray()
		for bueno: int in SOLO_VALEN[clave]:
			valen.append(str(bueno))
		lista.append("%s tiene que ser %s, y pone %s." % [donde, " o ".join(valen), _dicho(v)])
		return
	if clave in PARTES and x > 1.0:
		lista.append("%s va de 0 a 1, y pone %s." % [donde, _dicho(v)])
		return
	nuevos[clave] = x

## Lo que pone en el fichero, para decirlo en un error. Un número enorme, en su
## forma corta («1e+300»), no con trescientas cifras.
static func _dicho(v: Variant) -> String:
	if typeof(v) == TYPE_FLOAT and is_finite(float(v)) and absf(float(v)) >= 1e7:
		return String.num_scientific(float(v))
	return str(v)

## Un número como se escribe en el fichero: «1», «0.5», «3600».
static func _numero(x: float) -> String:
	if x == floorf(x) and absf(x) < 1e15:
		return str(int(x))
	return str(x)

## «a, b, c», con cada cosa escrita según `forma`.
static func _lista(cosas: Array, forma: String = "%s") -> String:
	var t := PackedStringArray()
	for x: Variant in cosas:
		t.append(forma % str(x))
	return ", ".join(t)

## La primera línea que no tiene forma de nada, dicha con su número y con cómo
## se arregla; "" si todas la tienen. Se mira ANTES de dárselo a `ConfigFile`,
## que con algunas cosas mal escritas no se queja: con «tope = 200,0» se come las
## líneas de después y el error salía como que faltaba otra cosa, que no es donde
## está. También es la primera línea mala:
##   · una que empieza por «#»: aquí sería un comentario, pero `ConfigFile` la pega
##     a la línea de debajo y el error salía como que faltaba esa;
##   · un número escrito «.5», «-.5» o «+5»: `ConfigFile` no lo entiende, y el
##     error salía sin número de línea (y Godot escribía un ERROR en la consola);
##   · una línea «nombre = valor» antes del primer apartado: `ConfigFile` la mete
##     en un apartado sin nombre y el error hablaba de un «[]» que nadie escribió;
##   · un apartado con algo detrás («[vela] ; la vela»): el error decía que un
##     apartado lleva los dos corchetes, y ya los llevaba.
## Va apuntando en qué apartado está, para saber si una línea es de sí/no o de
## número entero.
func _linea_mala(texto: String) -> String:
	# Las formas de número que entiende `ConfigFile` (medido): «5», «5.», «-5.5»,
	# «1e5», «1.5e-3». NO entiende «+5», «.5» ni «-.5»: esas van aparte, abajo.
	var forma := RegEx.create_from_string(
		"^[A-Za-z0-9_]+\\s*=\\s*(true|false|-?[0-9]+\\.?[0-9]*([eE][-+]?[0-9]+)?|\"[^\"]*\")$")
	var partes := RegEx.create_from_string("^([A-Za-z0-9_]+)\\s*=\\s*(.*)$")
	var coma := RegEx.create_from_string("^([-+]?[0-9]+),([0-9]+)$")
	var sin_cero := RegEx.create_from_string("^[-+]?\\.?[0-9]+\\.?[0-9]*([eE][-+]?[0-9]+)?$")
	var lineas := texto.split("\n")
	var con_apartado := false
	var apartado := ""
	for i in lineas.size():
		var l := lineas[i].strip_edges()
		if l == "" or l.begins_with(";"):
			continue
		if l.begins_with("#"):
			return "la línea %d, «%s», empieza por #. Los comentarios empiezan por punto y coma (;)." % [
				i + 1, _cita(l)]
		if l.begins_with("[") and l.ends_with("]"):
			con_apartado = true
			apartado = l.trim_prefix("[").trim_suffix("]").strip_edges()
			continue
		var m := partes.search(l)
		if forma.search(l) != null:
			if not con_apartado:
				return "la línea %d, «%s», está antes del primer apartado. Ponla debajo del suyo%s." % [
					i + 1, _cita(l), _apartado_de(m.get_string(1))]
			continue
		var que := "la línea %d, «%s», no se entiende. " % [i + 1, _cita(l)]
		if m == null:
			# «[vela] ; la vela»: los dos corchetes están; lo que sobra es lo de detrás.
			var cierra := l.find("]")
			if l.begins_with("[") and cierra > 0 and cierra < l.length() - 1:
				return que + "Detrás del corchete no va nada: deja «%s» y pon el comentario en su propia línea, empezando por «;»." % _cita(
					l.substr(0, cierra + 1))
			if l.begins_with("["):
				return que + "Un apartado se escribe entre corchetes, los dos: [vela]."
			return que + "Cada línea tiene que ser «nombre = valor», un comentario que empieza por «;» o un apartado entre corchetes, como [vela]."
		var nombre := m.get_string(1)
		var valor := m.get_string(2).strip_edges()
		var c := coma.search(valor)
		if c != null:
			return que + "Los decimales van con punto: %s = %s.%s." % [nombre, c.get_string(1),
				c.get_string(2)]
		var corte := _corte_de_comentario(valor)
		if corte > 0:
			return que + "Los comentarios van en su propia línea: deja «%s» y pon el comentario en la línea de encima, empezando por «;»." % _cita(
				"%s = %s" % [nombre, valor.substr(0, corte).strip_edges()])
		if valor == "":
			return que + "Le falta el valor detrás del «=». Por ejemplo: %s = %s." % [nombre,
				_ejemplo_en(apartado, nombre)]
		if sin_cero.search(valor) != null:
			# «+5», «.5», «-.5», «+.5»: es un número, escrito de una forma que no vale.
			var bueno := valor.trim_prefix("+")
			if bueno.begins_with("."):
				bueno = "0" + bueno
			elif bueno.begins_with("-."):
				bueno = "-0" + bueno.substr(1)
			# En una línea de sí/no, y en una de número entero si el número arreglado
			# lleva decimales («.5» → «0.5»), ese número sería el error siguiente: se
			# dice qué va ahí, con su ejemplo. «+5» en una de número entero sí se
			# propone («5»): ya es un entero, y lo único que sobra es el «+».
			var debe := _que_va(apartado, nombre)
			var entero_bueno := ENTEROS.has("%s.%s" % [apartado.to_lower(), nombre.to_lower()]) \
					and bueno.is_valid_int()
			if debe != "" and not entero_bueno:
				return que + "%s %s. Por ejemplo: %s = %s." % [nombre, debe, nombre,
					_ejemplo_en(apartado, nombre)]
			# Si el número arreglado se sale de lo que admite su línea («llamada_cada_s =
			# .5» → 0.5, que tiene que ser 0 o desde 1; «agache_db = +3» → 3, que no puede
			# pasar de 0), proponerlo sería el error siguiente: se dice su ejemplo.
			if not _bueno_vale(apartado, nombre, bueno):
				return que + "Escrito bien sería «%s = %s», y tampoco vale ahí. Por ejemplo: %s = %s." % [
					nombre, bueno, nombre, _ejemplo_en(apartado, nombre)]
			return que + "Escríbelo así: %s = %s." % [nombre, bueno]
		# Una línea que dice lo que vale (`LO_QUE_VALE`): eso, y no «un número o true / false».
		var vale := str(LO_QUE_VALE.get("%s.%s" % [apartado.to_lower(), nombre.to_lower()], ""))
		if vale != "":
			return que + "%s. Por ejemplo: %s = %s." % [vale, nombre, _ejemplo_en(apartado, nombre)]
		# Lo que va ahí según la línea (17-dic): en una de sí o no, true o false; en una de
		# número, un número. Solo si no se sabe de qué es la línea, las dos cosas.
		var tipo := _tipo_de(apartado, nombre)
		var va := "un número (con punto en los decimales) o true / false"
		if tipo == SI_NO:
			va = "true o false"
		elif tipo == NUMERO:
			va = "un número (con punto en los decimales)"
		return que + "Ahí va %s. Por ejemplo: %s = %s." % [va, nombre, _ejemplo_en(apartado, nombre)]
	return ""

## ¿El número `bueno` (ya arreglado) pasa las comprobaciones de la línea `nombre` de
## `apartado`? Solo se mira en las líneas de número de los apartados cerrados; en las
## demás (raíles, apartados que no se conocen) se da por bueno, como hasta ahora.
func _bueno_vale(apartado: String, nombre: String, bueno: String) -> bool:
	var s := apartado.to_lower()
	var k := nombre.to_lower()
	if not bueno.is_valid_float() or not CERRADAS.has(s) or not (CERRADAS[s] as Dictionary).has(k):
		return true
	if int((CERRADAS[s] as Dictionary)[k]) != NUMERO:
		return true
	var mal := PackedStringArray()
	_valor(s, k, float(bueno), NUMERO, "", mal, {})
	return mal.is_empty()

## Las líneas y los apartados REPETIDOS, uno por renglón y con sus dos números de
## línea: «tope» dos veces en [vela], o [vela] dos veces. `ConfigFile` los junta
## y se queda con el último valor sin decir nada. Se cuentan por su nombre tal
## cual (como los cuenta `ConfigFile`), y siempre contra la primera vez que salió.
func _repetidas(texto: String) -> PackedStringArray:
	var partes := RegEx.create_from_string("^([A-Za-z0-9_]+)\\s*=")
	var dichas := PackedStringArray()
	var apartados := {}     # apartado -> línea en que salió primero
	var claves := {}        # "apartado.clave" -> línea en que salió primero
	var apartado := ""
	var lineas := texto.split("\n")
	for i in lineas.size():
		var l := lineas[i].strip_edges()
		if l == "" or l.begins_with(";"):
			continue
		if l.begins_with("[") and l.ends_with("]"):
			apartado = l.substr(1, l.length() - 2).strip_edges()
			if apartados.has(apartado):
				dichas.append("el apartado [%s] sale más de una vez (líneas %d y %d). Junta sus líneas en uno solo, o quita el que sobra." % [
					apartado, int(apartados[apartado]), i + 1])
			else:
				apartados[apartado] = i + 1
			continue
		var m := partes.search(l)
		if m == null:
			continue
		var k := m.get_string(1)
		var donde := "%s.%s" % [apartado, k]
		if claves.has(donde):
			dichas.append("la línea %d repite «%s» de [%s], que ya está en la línea %d. Deja solo una." % [
				i + 1, k, apartado, int(claves[donde])])
		else:
			claves[donde] = i + 1
	return dichas

## Para decir debajo de qué apartado va una línea: «, [vela]» si es de un apartado
## cerrado, « ([carga], [pagan] o [tocan])» si es un raíl, y si no se sabe,
## « (por ejemplo, [vela])».
static func _apartado_de(nombre: String) -> String:
	for s: String in CERRADAS:
		if (CERRADAS[s] as Dictionary).has(nombre):
			return ", [%s]" % s
	if nombre in railes_de_la_mesa():
		return " ([carga], [pagan] o [tocan])"
	return " (por ejemplo, [vela])"

## Dónde empieza un comentario puesto detrás del valor; -1 si no lo hay.
static func _corte_de_comentario(valor: String) -> int:
	for marca in [";", "#"]:
		var p := valor.find(marca)
		if p > 0:
			return p
	return -1

## El ejemplo de una línea por su nombre, mire en el apartado que mire.
static func _ejemplo_de(nombre: String) -> String:
	for k: String in EJEMPLOS:
		if k.get_slice(".", 1) == nombre:
			return str(EJEMPLOS[k])
	return "1.0"

## El ejemplo de la línea `nombre` del apartado `apartado` (el de cualquier raíl
## en [carga], [pagan] y [tocan]); si el apartado no se conoce, por su nombre.
static func _ejemplo_en(apartado: String, nombre: String) -> String:
	var s := apartado.to_lower()
	return str(EJEMPLOS.get("%s.%s" % [s, nombre.to_lower()], EJEMPLOS.get(s, _ejemplo_de(nombre))))

## De qué es la línea `nombre` de `apartado`: `NUMERO` o `SI_NO` (las de los apartados
## cerrados y las de los raíles), o −1 si no se sabe.
static func _tipo_de(apartado: String, nombre: String) -> int:
	var s := apartado.to_lower()
	var k := nombre.to_lower()
	if CERRADAS.has(s) and (CERRADAS[s] as Dictionary).has(k):
		return int((CERRADAS[s] as Dictionary)[k])
	if DE_RAILES.has(s):
		return int(DE_RAILES[s])
	return -1

## Lo que va en la línea `nombre` del apartado `apartado` cuando NO es un número
## con decimales, dicho como en los errores de tipo: «tiene que ser true (sí) o
## false (no)» o «tiene que ser un número entero (sin decimales)». "" si es un
## número con decimales o no se sabe.
static func _que_va(apartado: String, nombre: String) -> String:
	var s := apartado.to_lower()
	var k := nombre.to_lower()
	var tipo := NUMERO
	if CERRADAS.has(s):
		tipo = int((CERRADAS[s] as Dictionary).get(k, NUMERO))
	elif DE_RAILES.has(s):
		tipo = int(DE_RAILES[s])
	if tipo == SI_NO:
		return "tiene que ser true (sí) o false (no)"
	if ENTEROS.has("%s.%s" % [s, k]):
		return "tiene que ser un número entero (sin decimales)"
	return ""

## Una línea del fichero, para copiarla entre «…» en un error: tal cual si tiene
## `CITA_MAX` caracteres o menos; si no, sus primeros `CITA_MAX` y «…».
static func _cita(linea: String) -> String:
	if linea.length() <= CITA_MAX:
		return linea
	return linea.substr(0, CITA_MAX) + "…"

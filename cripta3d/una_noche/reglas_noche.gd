extends "res://cripta3d/prueba/noche.gd"

## LAS REGLAS DE «UNA NOCHE» sobre la mesa grande. Es `noche.gd` (la campana, la
## vela, las horas y el alba, que no se tocan) con esto encima:
##
##   · LAS TABLAS. Lo que paga cada raíl al completarlo (`pagan`), cuáles tocan la
##     campana armada (`tocan`), por cuánto se multiplica lo que carga cada uno
##     (`carga_x`) y lo que suma cada pieza (`valor`). Las de `noche.gd` son
##     constantes; aquí son variables y las llena `aplicar()` desde `numeros.cfg`.
##   · LA PIEZA. Quien llama pone `pieza` (sale de `clave_de`) justo antes de
##     `golpe()` y la borra después: así un INCENSARIO no vale lo que un BRASERO ni
##     un EXVOTO lo que una LÁPIDA, sin cambiar la firma de `golpe`.
##   · EL RELICARIO, con su propia cuenta de visitas si `relicario_aparte`.
##   · LO QUE SE APUNTA de los toques (`mayor_toque_s`, `toques_por_rail`,
##     `toques_mismo_rail`), el alba que acaba la noche si `alba_termina`, y
##     `apagar_ya()` para quien tenga que cortar una noche.
##   · LAS MEJORAS (`mejoras_noche.gd`), solo con `[mejoras] encendidas = true`:
##     entonces `aplicar()` crea `mejoras` y `golpe`, `completa_rail`, `_tocar`,
##     `drena` y `toca_pala` le cuentan lo que pasa (quien llama pone también
##     `banco_golpe` con `pieza`). Apagadas, `mejoras` es null, nada de eso corre
##     y la noche es la de siempre. Lo único nuevo que pueden emitir es un
##     `vela_golpe` positivo (los segundos de la mejora de la vela) y, en la tercera
##     campanada, un `repique_cambiado` con el repique ya multiplicado, antes del toque.
##     Las cuatro de aparte, sin tocar `noche.gd`: el CUENCO pone el derrame a cero solo
##     durante esa bola perdida; el FUELLE escala lo que carga la entrada; el PABILO avanza
##     como si la bola estuviera en el saque; los TRES GOLPES suman al repique lo que falta
##     antes de tocar (por `_sumar`, para que lo sumado siga siendo lo soltado más lo
##     derramado más lo que hay en la campana).
##   · EL LIBRO (`libro_noche.gd`: las misiones y la cera), solo con `[libro] encendido =
##     true` y su lista bien escrita: entonces `aplicar()` crea `libro` y se le cuenta lo
##     mismo que a las mejoras. Apagado, `libro` es null y nada de eso corre. Con él, salvo
##     con `despertares` (lo de más abajo), la noche es la misma que sin él: lo único que
##     cambia son las mejoras que pueden salir (`empezar_con`). Quien juega una noche llama,
##     además de lo de siempre:
##       `empezar_con(estado)`   al empezar CADA noche, después de `reiniciar()`
##       `renglones_ini()`       lo que hay que apuntar en la grabación al empezar
##       `dejar()`               al dejar la noche a medias, ANTES de apuntar su final
##   · LO QUE DESPIERTA LA CERA, solo con `[libro] despertares = true` y libro:
##     `empezar_con` mira la cera de toda la vida de quien juega (más `cera_prestada`) y
##     apunta en `despiertos` lo que esa noche está despierto: la campana empieza medio
##     llena, 1 ánima encendida, la primera campanada vale doble y 10 s más de vela por hora
##     cumplida (la vela CRECE esos 10 s, así que entran siempre; `vela_crecida`). Lo que se
##     gane esta noche despierta para la siguiente. La cera no se gasta
##     ni se apunta nada: sale de `n_libro`, y por eso la noche se repite igual. Apagado, no
##     se escribe ni una variable de la noche.
##   · EL ÁBSIDE ENCENDIDO, solo con `[sala] subir_vale` de más de 1: completar la ESCALINATA
##     lo enciende (`abside_encendido`), y mientras dura, los golpes en las piezas de arriba
##     (`ARRIBA`) y lo que paga el ALTAR suman × `subir_vale`. Se apaga al bajar por un
##     sumidero, al perder la bola, al salir otra y al acabarse la noche. No mira dónde está
##     la bola (la grabación no lo sabe tic a tic): solo esos sucesos, que están todos
##     apuntados, y por eso la noche se repite igual. El saque, que también deja la bola
##     arriba, no enciende nada. Con 1.0 no se enciende nunca.
##   · EL TOPE DE HORAS POR TOQUE, solo con números del fichero (`aplicar()`):
##     un toque no cumple más de `TOPE_HORAS_TOQUE` horas de golpe. El reparto
##     «hora por hora» de `noche.gd::_tocar` no tiene tope de vueltas; con lo que
##     admite `numeros.gd` (subida, precio y ánimas de 1 o más) siempre acaba, pero
##     con horas casi gratis un toque serían millones de vueltas, y con un repique
##     desbordado, infinitas. Con números de verdad no se llega ni de lejos.
##
## SIN `aplicar()`, con las tablas de abajo, da EXACTAMENTE lo mismo que
## `noche.gd`, suceso a suceso, estado y señales: lo comprueba `sonda_reglas.gd`.
## Las señales son las de `noche.gd` más las de aquí abajo, que solo salen con lo suyo
## encendido (las de las mejoras son de `mejoras_noche.gd`, y las del libro, de
## `libro_noche.gd`).

## Un despertar de la cera ha hecho algo en esta campanada. `cual`: «doble» (la primera vale
## doble; `entraron` y `valia`, el repique de más) o «regalo» (los segundos de más por hora
## cumplida: los que han entrado en la vela y los que valían. La vela crece para que quepan, así que
## son los mismos; solo sin vela (`con_vela` en false) `entraron` es 0).
signal despertar_actua(cual: String, entraron: float, valia: float)
## El ÁBSIDE se enciende (true) o se apaga (false). Solo cuando cambia; al empezar otra noche
## (`reiniciar`) se apaga sin avisar.
signal abside_cambiado(encendido: bool)

const Numeros := preload("res://cripta3d/una_noche/numeros.gd")
const MesaGrande := preload("res://cripta3d/grande/mesa_grande.gd")
const MejorasNoche := preload("res://cripta3d/una_noche/mejoras_noche.gd")
const LibroNoche := preload("res://cripta3d/una_noche/libro_noche.gd")

## Las tablas por defecto son las de `noche.gd` (`RAILES_QUE_PAGAN`, `PUNTOS`,
## `SARCOFAGO`), y cada pieza nueva vale lo que la vieja de la que sale.
var pagan: Dictionary = {"orbita": 1500.0, "cometa": 1200.0, "estacion": 1500.0, "gusano": 800.0}
var tocan: Dictionary = {"orbita": true, "cometa": true, "estacion": true, "gusano": true}
var carga_x: Dictionary = {}
var valor: Dictionary = {"bumper": 100.0, "incensario": 100.0, "sling": 30.0,
	"diana": 250.0, "exvoto": 250.0, "banco": 2500.0, "banco_exvotos": 2500.0,
	"torno": 80.0, "torno_abside": 80.0, "sarcofago": 5000.0, "relicario": 5000.0}
var relicario_aparte := false
var alba_termina := false
var pieza := ""                  # la pone quien llama justo antes de golpe() y la borra después
var banco_golpe := -1            # el banco de una diana o una fila; lo pone quien llama con `pieza`
var visitas_relicario := 0
var mayor_toque_s := 0.0         # los segundos de vela del toque que más dio
var toques_por_rail: Dictionary = {}    # nombre de raíl -> cuántas veces tocó
var toques_mismo_rail := 0       # toques dados por el mismo raíl que la armó

## El raíl que armó la campana que está armada ahora; "" si ninguno.
var armada_por := ""
## Las horas que, como mucho, cumple un solo toque con los números del fichero.
const TOPE_HORAS_TOQUE := 100
## El tope en uso: 0 es sin tope, como `noche.gd` (y así sin `aplicar()` da lo
## mismo que ella); `aplicar()` lo pone a `TOPE_HORAS_TOQUE`.
var tope_horas_toque := 0
## Lo que va tal cual de `numeros.cfg` a `cabecera()`: [vela] baja, [sonido], [fin], [ayuda],
## [pantalla], [sala], [libro] y [mejoras]. Casi todo no son reglas de la noche: lo usan la
## sala, el sonido y la escena, que lo leen ellos del mismo `Numeros`. Las que sí (`subir_vale`,
## lo que despierta la cera, las mejoras y el libro) las lee también `aplicar`.
var _otros: Dictionary = {}

## LAS MEJORAS (`mejoras_noche.gd`): null = apagadas, que es lo de serie. Solo
## `aplicar()` con `[mejoras] encendidas = true` la crea, y reutiliza la que haya
## (la escena se queda conectada a sus señales de una noche a otra).
var mejoras: MejorasNoche = null
## Si este toque cuenta para los TRES GOLPES: se mira ANTES de que el raíl coja nada, para
## que la campanada del raíl que da la mejora no cuente.
var _cuenta_tres := false

## EL LIBRO (`libro_noche.gd`): null = no hay, que es lo de serie. Lo crea `aplicar()` con
## `[libro] encendido = true`, y reutiliza el que haya, como las mejoras. Con la lista de
## misiones mal escrita tampoco hay, y `libro_error` dice en llano qué línea es.
var libro: LibroNoche = null
var libro_error := ""
## De dónde se leen las misiones (se cambia antes de `aplicar()`; el juego no la toca).
var ruta_misiones := LibroNoche.RUTA_POR_DEFECTO

## LO QUE DESPIERTA LA CERA, en su orden fijo (decide los empates de umbral y cómo se listan).
const DESPERTARES: Array[String] = ["campana", "anima", "doble", "regalo"]
## Con cuánta carga empieza la campana (0..1).
const CAMPANA_DE_SALIDA := 0.5
## Las llamas azules de una hora en el candelero: el ánima de salida es una de ellas.
const ANIMAS_POR_HORA_VISTAS := 6.0
## Los segundos de vela de más por cada hora cumplida. La vela crece otro tanto: entran siempre.
const REGALO_DE_MAS := 10.0
## Lo que hace cada uno, como se lee: entero, y corto para detrás de «PARA:».
const DESPIERTA_QUE := {
	"campana": "LA CAMPANA EMPIEZA MEDIO LLENA",
	"anima": "EMPIEZAS CON 1 ÁNIMA ENCENDIDA",
	"doble": "LA PRIMERA CAMPANADA VALE DOBLE",
	"regalo": "CADA HORA CUMPLIDA DA 10 S MÁS DE VELA",
}
const DESPIERTA_PARA := {
	"campana": "LA CAMPANA MEDIO LLENA",
	"anima": "1 ÁNIMA YA ENCENDIDA",
	"doble": "LA PRIMERA CAMPANADA DOBLE",
	"regalo": "10 S MÁS DE VELA POR HORA",
}
# Los números de `[libro]` (los pone `aplicar`; estos son los de serie: apagado).
var con_despertares: bool = false
var cera_prestada: int = 0
var umbral: Dictionary = {"campana": 1, "anima": 5, "doble": 12, "regalo": 25}
## La cera con la que se ha mirado qué está despierto esta noche (con la prestada), y lo que lo está.
var cera_inicio: int = 0
var despiertos: Array[String] = []
## Si `_despertar` ha puesto carga o ánimas en esta noche sin empezar (lo quita `dormir`).
var _despertar_puesto: bool = false
## LO QUE HA CRECIDO LA VELA esta noche: `REGALO_DE_MAS` por hora cumplida con el «regalo»
## despierto. Va dentro de `vela_tope`, que es el tope que vale en cada momento, y dura hasta la
## noche siguiente: `reiniciar` (y `aplicar`) dejan el tope como estaba, también si alguien lo puso
## a mano antes de empezar. El de los números, sin lo crecido, lo da `tope_sin_crecer()`.
var vela_crecida: float = 0.0
## El tope de antes de crecer. Se guarda y no se resta: restar un número con decimales no siempre
## devuelve el mismo, y la huella de la grabación tiene que cuadrar.
var _tope_de_antes: float = 0.0

## EL ÁBSIDE ENCENDIDO: las piezas de arriba, como las llama `clave_de`. Las gomas y los postes
## de arriba no están: `clave_de` no los separa de los de abajo.
const ARRIBA: Array[String] = ["incensario", "exvoto", "banco_exvotos", "torno_abside", "relicario"]
## Por cuánto se multiplica lo de arriba mientras está encendido (`[sala] subir_vale`; 1, apagado).
var subir_vale := 1.0
var abside_encendido := false

## Pasa los números del fichero a las reglas. Los de `noche.gd` van a sus
## variables; los de `[mejoras]`, a `_otros` (para la cabecera) y, si están
## encendidas, a `mejoras`; las tablas se SUSTITUYEN (no se mezclan) por las del fichero. No
## llama a `reiniciar()`: lo hace quien llama. Con un `Numeros` que nunca se leyó
## bien (sin valores), no hace nada.
func aplicar(n: Numeros) -> void:
	if n == null or n.valores.is_empty():
		return
	_quitar_lo_crecido()
	tope_horas_toque = TOPE_HORAS_TOQUE
	vela_inicial = float(n.dame("vela", "inicial", vela_inicial))
	vela_tope = float(n.dame("vela", "tope", vela_tope))
	vela_por_drenaje = float(n.dame("vela", "por_drenaje", vela_por_drenaje))
	encendido_solo = float(n.dame("vela", "encendido_solo", encendido_solo))
	regalo_hora = float(n.dame("vela", "regalo_hora", regalo_hora))
	precio_hora_1 = float(n.dame("horas", "precio_hora_1", precio_hora_1))
	animas_por_hora = float(n.dame("horas", "animas_por_hora", animas_por_hora))
	subida_precio = float(n.dame("horas", "subida", subida_precio))
	horas_alba = int(round(float(n.dame("horas", "horas_alba", horas_alba))))
	alba_termina = bool(n.dame("horas", "alba_termina", alba_termina))
	carga_entradas = float(n.dame("campana", "carga_entradas", carga_entradas))
	sonando_tiempo = float(n.dame("campana", "sonando", sonando_tiempo))
	derrame = float(n.dame("campana", "derrame", derrame))
	carga_x = _numeros(n.tabla("carga"))
	pagan = _numeros(n.tabla("pagan"))
	tocan = {}
	var t := n.tabla("tocan")
	for k: String in t:
		tocan[k] = bool(t[k])
	var piezas := n.tabla("piezas")
	relicario_aparte = bool(piezas.get("relicario_aparte", relicario_aparte))
	piezas.erase("relicario_aparte")
	valor = _numeros(piezas)
	_otros = {}
	for s: String in ["sonido", "fin", "ayuda", "pantalla", "sala", "libro"]:
		var tabla := n.tabla(s)
		for k: String in tabla:
			_otros["%s.%s" % [s, k]] = tabla[k]
	# El valor por defecto es el de APAGADO, no el que hubiera: las grabaciones de antes no
	# traen estas líneas y `repetir.gd` rehace los números solo con las que traen.
	con_despertares = bool(n.dame("libro", "despertares", false))
	cera_prestada = int(round(float(n.dame("libro", "cera_prestada", 0))))
	umbral = {
		"campana": int(round(float(n.dame("libro", "despierta_campana", 1)))),
		"anima": int(round(float(n.dame("libro", "despierta_anima", 5)))),
		"doble": int(round(float(n.dame("libro", "despierta_doble", 12)))),
		"regalo": int(round(float(n.dame("libro", "despierta_regalo", 25)))),
	}
	subir_vale = float(n.dame("sala", "subir_vale", 1.0))
	if n.valores.has("vela.baja"):
		_otros["vela.baja"] = n.valores["vela.baja"]
	var tabla_mejoras := n.tabla("mejoras")
	for k: String in tabla_mejoras:
		_otros["mejoras." + k] = tabla_mejoras[k]
	if bool(tabla_mejoras.get("encendidas", false)):
		if mejoras == null:
			mejoras = MejorasNoche.new()
		mejoras.aplicar(n)
	else:
		mejoras = null
	libro_error = ""
	if bool(n.dame("libro", "encendido", false)):
		var l := libro if libro != null else LibroNoche.new()
		l.aplicar(n)
		libro = l if l.leer_misiones(ruta_misiones) else null
		libro_error = l.error
	else:
		libro = null

## "n.seccion.clave" -> valor EFECTIVO, uno por clave del fichero: números como
## números y sí/no como 1/0. Es lo que lleva la cabecera de la grabación. (El tope de la vela,
## sin lo que haya crecido esta noche: si no, no serían los números del fichero.)
func cabecera() -> Dictionary:
	var c := {}
	c["n.vela.inicial"] = vela_inicial
	c["n.vela.tope"] = tope_sin_crecer()
	c["n.vela.por_drenaje"] = vela_por_drenaje
	c["n.vela.encendido_solo"] = encendido_solo
	c["n.vela.regalo_hora"] = regalo_hora
	c["n.horas.precio_hora_1"] = precio_hora_1
	c["n.horas.animas_por_hora"] = animas_por_hora
	c["n.horas.subida"] = subida_precio
	c["n.horas.horas_alba"] = horas_alba
	c["n.horas.alba_termina"] = 1 if alba_termina else 0
	c["n.campana.carga_entradas"] = carga_entradas
	c["n.campana.sonando"] = sonando_tiempo
	c["n.campana.derrame"] = derrame
	for k: String in carga_x:
		c["n.carga." + k] = float(carga_x[k])
	for k: String in pagan:
		c["n.pagan." + k] = float(pagan[k])
	for k: String in tocan:
		c["n.tocan." + k] = 1 if bool(tocan[k]) else 0
	for k: String in valor:
		c["n.piezas." + k] = float(valor[k])
	c["n.piezas.relicario_aparte"] = 1 if relicario_aparte else 0
	for k: String in _otros:
		var v: Variant = _otros[k]
		c["n." + k] = (1 if v else 0) if typeof(v) == TYPE_BOOL else v
	return c

## La pieza que es cada golpe, con lo que llega a la escena (`prueba.gd:_golpe`):
## el tipo, su dato (el banco, el torno o el platillo; "" en bumpers y gomas) y el
## sitio en px (Vector2.INF, que cuenta como NAVE, si el suceso no lo trae).
static func clave_de(tipo: String, dato: Variant, donde: Vector2) -> String:
	match tipo:
		"bumper":
			if donde.y < MesaGrande.ZONA_ABSIDE.end.y:
				return "incensario"
		"diana":
			if _entero(dato) == MesaGrande.BANCO_EXVOTOS:
				return "exvoto"
		"banco":
			if _entero(dato) == MesaGrande.BANCO_EXVOTOS:
				return "banco_exvotos"
		"torno":
			if _entero(dato) == MesaGrande.TORNO_ABSIDE:
				return "torno_abside"
		"sarcofago":
			if _entero(dato) == MesaGrande.PLATILLO_RELICARIO:
				return "relicario"
	return tipo

func reiniciar() -> void:
	# ANTES de `super`, que saca de `vela_tope` la vela con la que se empieza.
	_quitar_lo_crecido()
	super.reiniciar()
	visitas_relicario = 0
	mayor_toque_s = 0.0
	toques_por_rail = {}
	toques_mismo_rail = 0
	armada_por = ""
	# (Una lista NUEVA, no `clear()`: la de antes puede tenerla otro.)
	cera_inicio = 0
	despiertos = []
	_despertar_puesto = false
	abside_encendido = false
	if mejoras != null:
		mejoras.reiniciar()
	if libro != null:
		libro.reiniciar()

## EL ÚNICO SITIO DONDE EMPIEZA UNA NOCHE CON LO QUE LA PERSONA TRAE DE OTRAS. Lo llaman la
## escena, `repetir.gd` y `sonda_noches.gd` en cada noche, después de `reiniciar()`, haya
## libro o no. `estado` es `Progreso.de(...)`; {} si no hay persona. Empieza el libro y le
## dice a las mejoras cuáles no salen (su misión está sin cumplir) y cuáles van las
## primeras (recién abiertas). Sin libro, las dos listas vacías: salen todas las de siempre.
## Y despierta lo que toque con su cera (`_despertar`), haya mejoras o no.
func empezar_con(estado: Dictionary = {}) -> void:
	if libro != null:
		libro.empezar(estado)
	_despertar(estado)
	if mejoras == null:
		return
	mejoras.cerradas.clear()
	mejoras.primero.clear()
	if libro == null:
		return
	var salen := libro.mejoras_de_la_noche()
	for m: String in MejorasNoche.MEJORAS:
		if bool(mejoras.ofrecer[m]) and not salen.has(m):
			mejoras.cerradas.append(m)
	mejoras.primero.assign(libro.mejoras_por_estrenar())

## Los despertares que da esa cera, en el orden fijo.
func despiertos_con(cera: int) -> Array[String]:
	var salen: Array[String] = []
	for d in DESPERTARES:
		if cera >= int(umbral[d]):
			salen.append(d)
	return salen

## El de umbral más bajo de los que faltan; a igualdad, el primero en el orden fijo. "" si no
## falta ninguno.
func siguiente_con(cera: int) -> String:
	var cual := ""
	for d in DESPERTARES:
		if cera < int(umbral[d]) and (cual == "" or int(umbral[d]) < int(umbral[cual])):
			cual = d
	return cual

## El de umbral más alto de `lista`; a igualdad, el último en el orden fijo (`lista` va en ese
## orden, como la da `despiertos_con`). "" con la lista vacía.
func ultimo_de(lista: Array[String]) -> String:
	var cual := ""
	for d in lista:
		if cual == "" or int(umbral[d]) >= int(umbral[cual]):
			cual = d
	return cual

## Lo que la cera de esta persona despierta esta noche. PONE valores, no los suma: llamarla dos
## veces da lo mismo que una. Apagado o sin libro no despierta nada y no escribe ni `carga` ni
## `animas`.
func _despertar(estado: Dictionary) -> void:
	dormir()
	despiertos = []
	cera_inicio = 0
	if not con_despertares or libro == null:
		return
	cera_inicio = maxi(int(estado.get("cera", 0)), 0) + cera_prestada
	despiertos = despiertos_con(cera_inicio)
	if despiertos.has("campana"):
		carga = CAMPANA_DE_SALIDA
		_despertar_puesto = true
	if despiertos.has("anima"):
		animas = animas_por_hora / ANIMAS_POR_HORA_VISTAS
		_despertar_puesto = true

## Quita de la noche SIN EMPEZAR lo que puso `_despertar` (la portada enseña el candelero
## apagado). No olvida qué está despierto. Solo se llama antes de la primera bola.
func dormir() -> void:
	if not _despertar_puesto:
		return
	carga = 0.0
	animas = 0.0
	_despertar_puesto = false

## Lo que se apunta en la grabación al empezar la noche, después de `empezar_con`: una lista
## de [tipo, a, b, c]. Con libro, `n_libro` y un `n_pide` por misión a la vista; y
## `n_reparto` si alguna mejora está cerrada o va la primera. Sin libro, vacía.
func renglones_ini() -> Array:
	var lista: Array = []
	if libro != null:
		lista.append_array(libro.renglones_ini())
	if mejoras != null and mejoras.hay_reparto():
		var t := mejoras.reparto()
		lista.append(["n_reparto", t[0], t[1], ""])
	return lista

## La noche se deja a medias: el libro cobra lo que estuviera cumplido y no escucha más.
## ANTES de apuntar el final (sus señales aún se apuntan). Si la vela se apagó, ya está
## cerrado y no hace nada; sin libro, tampoco. No toca nada más: el ÁBSIDE encendido y lo que
## haya crecido la vela se quedan así hasta el `reiniciar()` de la noche siguiente.
func dejar() -> void:
	if libro != null:
		libro.cerrar()

## Lo que suma un golpe. La clave es `pieza` si la hay; si no, el tipo.
func golpe(tipo: String) -> float:
	if terminada:
		return 0.0
	var clave := pieza if pieza != "" else tipo
	var suma := 0.0
	if clave == "relicario" and relicario_aparte:
		suma = float(valor.get("relicario", 0.0)) / pow(2.0, float(visitas_relicario))
		visitas_relicario += 1
	elif clave == "sarcofago" or clave == "relicario":
		# Sin cuenta aparte, el RELICARIO es el SARCÓFAGO: su cuenta y su valor.
		suma = float(valor.get("sarcofago", 0.0)) / pow(2.0, float(visitas_sarcofago))
		visitas_sarcofago += 1
	else:
		suma = float(valor.get(clave, 0.0))
	var vela_fila := 0.0
	if libro != null:
		if clave == "bumper":
			libro.al_brasero()
		elif tipo == "banco":
			libro.al_fila(banco_golpe)
	if mejoras != null:
		# Con el estado de ANTES de coger: la mejora vale desde el golpe siguiente.
		if clave == "bumper":
			suma = mejoras.al_brasero(suma)
		elif tipo == "diana":
			suma = mejoras.al_diana(banco_golpe, suma)
		elif tipo == "banco":
			suma = mejoras.al_fila(banco_golpe, suma)
			vela_fila = mejoras.vela_de_fila(banco_golpe)
	# Después de las mejoras, y aquí, no en `_sumar` ni en las tablas: por `_sumar` pasa todo.
	if abside_encendido and clave in ARRIBA:
		suma *= subir_vale
	if suma > 0.0:
		_sumar(suma)
	if mejoras != null and tipo == "banco":
		var entraron := _dar_vela(vela_fila)
		mejoras.vela_entro(entraron, vela_fila)
		_cogida(mejoras.al_banco(banco_golpe))
	return suma

func entra_rail(nombre: String, ratio2: float) -> void:
	var limpio := ratio2 * float(carga_x.get(nombre, 1.0))
	if mejoras == null:
		super.entra_rail(nombre, limpio)
		return
	var antes := carga
	var pide := mejoras.entradas_con_fuelle(carga_entradas) if mejoras.tiene("fuelle") else carga_entradas
	if pide != carga_entradas:
		super.entra_rail(nombre, limpio * carga_entradas / pide)
		if carga > antes:
			mejoras.fuelle_carga(carga - minf(antes + limpio / carga_entradas, 1.0))
	else:
		super.entra_rail(nombre, limpio)
	# El saque no cuenta, y sin vela encendida no hay nada que guardar.
	if nombre != SAQUE and con_vela and encendida and not terminada:
		mejoras.al_entrar()

func completa_rail(nombre: String) -> void:
	if terminada:
		return
	if libro != null:
		libro.al_rail(nombre)
	if mejoras != null:
		mejoras.al_salir()
		_cuenta_tres = mejoras.tiene("tres_golpes")
		# ANTES de pagar y tocar: el toque que dé este raíl no coge la oferta que abra.
		_cogida(mejoras.al_rail(nombre))
	var paga := float(pagan.get(nombre, 0.0))
	if abside_encendido and nombre == "altar":
		paga *= subir_vale
	if paga > 0.0:
		_sumar(paga)
	if armada and bool(tocan.get(nombre, false)):
		_tocar(nombre)
	elif llena_por != "" and llena_por == nombre:
		# La salida que arma no toca.
		armada = true
		armada_por = nombre
		llena_por = ""
		_avisar_campana()
	# DESPUÉS de pagar, tocar o armar: la ESCALINATA cobra lo de siempre.
	if nombre == "escalinata":
		_poner_abside(true)
	elif nombre.begins_with("sumidero"):
		_poner_abside(false)

func falla_rail(nombre: String) -> void:
	super.falla_rail(nombre)
	if mejoras != null:
		mejoras.al_salir()

func drena() -> void:
	_drena()
	_poner_abside(false)
	if libro != null:
		libro.al_drenar()

func _drena() -> void:
	if mejoras == null or terminada or not mejoras.cuenco_lleno:
		super.drena()
		if mejoras != null:
			mejoras.al_drenar()
		return
	# EL CUENCO: esta bola no derrama nada. Todo lo demás de perderla (la vela, lo que
	# estaba a medias) es lo de siempre.
	var salvado := repique * derrame
	var de_siempre := derrame
	derrame = 0.0
	super.drena()
	derrame = de_siempre
	mejoras.al_drenar(salvado, terminada)

func saque() -> void:
	super.saque()
	_poner_abside(false)
	if mejoras != null:
		mejoras.al_salir()

func avanzar(dt: float) -> void:
	_avanza(dt)
	if libro != null:
		libro.avanzar(reloj)

func _avanza(dt: float) -> void:
	if mejoras == null or not mejoras.pabilo_guarda or en_saque or terminada \
			or not con_vela or not encendida:
		super.avanzar(dt)
		return
	# EL PABILO: el tiempo pasa como con la bola en el saque (la vela no arde), pero cuenta
	# como tiempo de juego. Lo que pase del tope arde como siempre.
	var guarda := mejoras.pabilo_guardara(dt)
	en_saque = true
	super.avanzar(guarda)
	en_saque = false
	reloj_juego += guarda
	mejoras.pabilo_pasa(guarda)
	if dt > guarda:
		super.avanzar(dt - guarda)

## La bola ha tocado una pala (la mesa solo avisa de golpes con fuerza). Sin
## mejoras ni libro no hace nada.
func toca_pala() -> void:
	if mejoras != null:
		mejoras.al_pala()
	if libro != null:
		libro.al_pala()

## Vela a cero y se apaga, si no estaba terminada.
func apagar_ya() -> void:
	if terminada:
		return
	_apagar()

func _tocar(rail: String) -> void:
	toques_por_rail[rail] = int(toques_por_rail.get(rail, 0)) + 1
	if armada_por != "" and rail == armada_por:
		toques_mismo_rail += 1
	armada_por = ""
	visitas_relicario = 0
	# La PRIMERA campanada de la noche vale doble. Lo de más se mira aquí, antes de los TRES
	# GOLPES: si coincidieran, los dos extras se suman, no se multiplican.
	var doble := repique if despiertos.has("doble") and toques == 0 else 0.0
	var de_mas := 0.0
	if mejoras != null and _cuenta_tres:
		de_mas = mejoras.al_campanada(repique)
		if de_mas > 0.0:
			_sumar(de_mas)
	if doble > 0.0:
		_sumar(doble)
	if tope_horas_toque > 0:
		repique = _hasta_el_tope(repique)
	var antes := vela
	var horas_antes := horas_cumplidas
	super._tocar(rail)
	if doble > 0.0:
		despertar_actua.emit("doble", doble, doble)
	# Los segundos de más por hora, ANTES de que el alba apague la vela: en esa hora también. El
	# toque ya ha topado en el tope de antes; ahora la vela crece y los segundos entran enteros.
	var horas_ahora := horas_cumplidas - horas_antes
	if despiertos.has("regalo") and horas_ahora > 0:
		var valia := REGALO_DE_MAS * float(horas_ahora)
		_crecer(valia)
		despertar_actua.emit("regalo", _dar_vela(valia), valia)
	mayor_toque_s = maxf(mayor_toque_s, vela - antes)
	if mejoras != null:
		mejoras.tercera_dada(de_mas)
	if libro != null:
		# ANTES de que el alba apague la vela: apagada, el libro ya no escucha.
		libro.al_toque(horas_cumplidas)
	if alba_termina and alba and not terminada:
		apagar_ya()
	if mejoras != null and not terminada:
		mejoras.tras_toque(toques == 1, horas_cumplidas - horas_antes)

# ------------------------------------------------------------------- por dentro

## Enciende o apaga el ÁBSIDE, y avisa solo si cambia. Encender, solo con `subir_vale` de más
## de 1 y la vela sin apagar (la misma subida puede haber dado el toque que acaba la noche).
func _poner_abside(si: bool) -> void:
	if abside_encendido == si or (si and (subir_vale <= 1.0 or terminada)):
		return
	abside_encendido = si
	abside_cambiado.emit(si)

## La vela crece: le caben `s` segundos más hasta que acabe la noche. Con la vela apagada o sin
## vela, nada, como `_dar_vela`.
func _crecer(s: float) -> void:
	if s <= 0.0 or terminada or not con_vela:
		return
	if vela_crecida <= 0.0:
		_tope_de_antes = vela_tope
	vela_tope += s
	vela_crecida += s

## El tope de la vela sin lo que ha crecido esta noche: el de los números.
func tope_sin_crecer() -> float:
	return _tope_de_antes if vela_crecida > 0.0 else vela_tope

func _quitar_lo_crecido() -> void:
	vela_tope = tope_sin_crecer()
	vela_crecida = 0.0

## Segundos sueltos a la vela (la mejora de la vela y los de más por hora de la cera), sin
## pasar del tope que tenga en ese momento y sin contar para la hora (no son ánimas). Sale por
## `vela_golpe(+lo dado)`. Devuelve lo que ha entrado de verdad: 0 con la vela en su tope, cosa que
## a los de la cera no les pasa, porque `_crecer` lo sube justo antes. Aquí no crece nada.
func _dar_vela(s: float) -> float:
	if s <= 0.0 or terminada or not con_vela:
		return 0.0
	var antes := vela
	vela = minf(vela + s, maxf(vela_tope, vela))
	if vela != antes:
		vela_golpe.emit(vela - antes)
	return maxf(vela - antes, 0.0)

## La mejora que se acaba de coger ("" si ninguna), al libro.
func _cogida(mejora: String) -> void:
	if libro != null and mejora != "":
		libro.al_mejora(mejora)

## La vela se apaga (se acabó la noche): con mejoras, la oferta abierta y la cola
## se apagan con ella; con libro, antes se cobra lo cumplido en este mismo instante. Sin
## ninguno, lo de `noche.gd` tal cual.
func _apagar() -> void:
	if libro != null:
		libro.cerrar()
	super._apagar()
	_poner_abside(false)
	if mejoras != null:
		mejoras.cerrar()

## El repique que cabe en `tope_horas_toque` horas desde donde está la noche (lo
## que sobre se pierde); si no llega al tope, el mismo. Recorre las horas igual
## que el reparto de `noche.gd::_tocar`, pero con tope de vueltas y sin tocar
## nada. Con subida de 1 o más, el reparto da después como mucho una vuelta más
## que el tope, aunque el repique se haya desbordado a infinito.
func _hasta_el_tope(rep: float) -> float:
	var an := animas
	var pr := precio
	var r := rep
	var cabe := 0.0
	for i in tope_horas_toque:
		var falta := (animas_por_hora - an) * pr
		if r < falta:
			return rep
		r -= falta
		cabe += falta
		an = 0.0
		pr *= subida_precio
	return cabe

## El banco de un golpe de diana o de fila (el dato que trae la mesa); −1 si no lo es.
static func banco_de(tipo: String, dato: Variant) -> int:
	if tipo == "diana" or tipo == "banco":
		return _entero(dato)
	return -1

static func _entero(dato: Variant) -> int:
	match typeof(dato):
		TYPE_INT:
			return int(dato)
		TYPE_FLOAT:
			return int(dato)
		TYPE_STRING, TYPE_STRING_NAME:
			var t := str(dato)
			return t.to_int() if t.is_valid_int() else -1
	return -1

static func _numeros(t: Dictionary) -> Dictionary:
	var d := {}
	for k: String in t:
		d[k] = float(t[k])
	return d

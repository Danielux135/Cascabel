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
##     `vela_golpe` positivo (los segundos de la mejora de la vela).
##   · EL TOPE DE HORAS POR TOQUE, solo con números del fichero (`aplicar()`):
##     un toque no cumple más de `TOPE_HORAS_TOQUE` horas de golpe. El reparto
##     «hora por hora» de `noche.gd::_tocar` no tiene tope de vueltas; con lo que
##     admite `numeros.gd` (subida, precio y ánimas de 1 o más) siempre acaba, pero
##     con horas casi gratis un toque serían millones de vueltas, y con un repique
##     desbordado, infinitas. Con números de verdad no se llega ni de lejos.
##
## SIN `aplicar()`, con las tablas de abajo, da EXACTAMENTE lo mismo que
## `noche.gd`, suceso a suceso, estado y señales: lo comprueba `sonda_reglas.gd`.
## Las señales son las de `noche.gd`, sin ninguna nueva (las de las mejoras son de
## `mejoras_noche.gd`).

const Numeros := preload("res://cripta3d/una_noche/numeros.gd")
const MesaGrande := preload("res://cripta3d/grande/mesa_grande.gd")
const MejorasNoche := preload("res://cripta3d/una_noche/mejoras_noche.gd")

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
## Lo que viene de `numeros.cfg` y no son reglas de la noche ([vela] baja,
## [sonido], [fin], [ayuda], [pantalla], [sala], y [mejoras] tal cual): solo para `cabecera()`. Lo usan la sala, el sonido
## y la escena, que lo leen ellos del mismo `Numeros`.
var _otros: Dictionary = {}

## LAS MEJORAS (`mejoras_noche.gd`): null = apagadas, que es lo de serie. Solo
## `aplicar()` con `[mejoras] encendidas = true` la crea, y reutiliza la que haya
## (la escena se queda conectada a sus señales de una noche a otra).
var mejoras: MejorasNoche = null

## Pasa los números del fichero a las reglas. Los de `noche.gd` van a sus
## variables; los de `[mejoras]`, a `_otros` (para la cabecera) y, si están
## encendidas, a `mejoras`; las tablas se SUSTITUYEN (no se mezclan) por las del fichero. No
## llama a `reiniciar()`: lo hace quien llama. Con un `Numeros` que nunca se leyó
## bien (sin valores), no hace nada.
func aplicar(n: Numeros) -> void:
	if n == null or n.valores.is_empty():
		return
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
	for s: String in ["sonido", "fin", "ayuda", "pantalla", "sala"]:
		var tabla := n.tabla(s)
		for k: String in tabla:
			_otros["%s.%s" % [s, k]] = tabla[k]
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

## "n.seccion.clave" -> valor EFECTIVO, uno por clave del fichero: números como
## números y sí/no como 1/0. Es lo que lleva la cabecera de la grabación.
func cabecera() -> Dictionary:
	var c := {}
	c["n.vela.inicial"] = vela_inicial
	c["n.vela.tope"] = vela_tope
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
	super.reiniciar()
	visitas_relicario = 0
	mayor_toque_s = 0.0
	toques_por_rail = {}
	toques_mismo_rail = 0
	armada_por = ""
	if mejoras != null:
		mejoras.reiniciar()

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
	if mejoras != null:
		# Con el estado de ANTES de coger: la mejora vale desde el golpe siguiente.
		if clave == "bumper":
			suma = mejoras.al_brasero(suma)
		elif tipo == "diana":
			suma = mejoras.al_diana(banco_golpe, suma)
		elif tipo == "banco":
			suma = mejoras.al_fila(banco_golpe, suma)
			vela_fila = mejoras.vela_de_fila(banco_golpe)
	if suma > 0.0:
		_sumar(suma)
	if mejoras != null and tipo == "banco":
		mejoras.vela_entro(_dar_vela(vela_fila))
		mejoras.al_banco(banco_golpe)
	return suma

func entra_rail(nombre: String, ratio2: float) -> void:
	super.entra_rail(nombre, ratio2 * float(carga_x.get(nombre, 1.0)))

func completa_rail(nombre: String) -> void:
	if terminada:
		return
	if mejoras != null:
		# ANTES de pagar y tocar: el toque que dé este raíl no coge la oferta que abra.
		mejoras.al_rail(nombre)
	var paga := float(pagan.get(nombre, 0.0))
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

func drena() -> void:
	super.drena()
	if mejoras != null:
		mejoras.al_drenar()

## La bola ha tocado una pala (la mesa solo avisa de golpes con fuerza). Sin
## mejoras no hace nada.
func toca_pala() -> void:
	if mejoras != null:
		mejoras.al_pala()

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
	if tope_horas_toque > 0:
		repique = _hasta_el_tope(repique)
	var antes := vela
	var horas_antes := horas_cumplidas
	super._tocar(rail)
	mayor_toque_s = maxf(mayor_toque_s, vela - antes)
	if alba_termina and alba and not terminada:
		apagar_ya()
	if mejoras != null and not terminada:
		mejoras.tras_toque(toques == 1, horas_cumplidas - horas_antes)

# ------------------------------------------------------------------- por dentro

## Segundos sueltos a la vela (la mejora de la vela), sin pasar del tope y sin
## contar para la hora (no son ánimas). Sale por `vela_golpe(+lo dado)`.
## Devuelve lo que ha entrado de verdad (0 con la vela en su tope).
func _dar_vela(s: float) -> float:
	if s <= 0.0 or terminada or not con_vela:
		return 0.0
	var antes := vela
	vela = minf(vela + s, maxf(vela_tope, vela))
	if vela != antes:
		vela_golpe.emit(vela - antes)
	return maxf(vela - antes, 0.0)

## La vela se apaga (se acabó la noche): con mejoras, la oferta abierta y la cola
## se apagan con ella. Sin mejoras, lo de `noche.gd` tal cual.
func _apagar() -> void:
	super._apagar()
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

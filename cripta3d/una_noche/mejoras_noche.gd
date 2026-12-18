extends RefCounted

## LAS MEJORAS de «UNA NOCHE», sin escena (lógica pura). Solo existen con
## `[mejoras] encendidas = true`: entonces `reglas_noche.gd` crea UNA de estas en
## `aplicar()` y le cuenta los sucesos; con el interruptor apagado, `mejoras` es
## null y nada de aquí corre.
##
## La regla, en una frase: con la primera campanada de la noche se encienden tres
## sitios de la mesa, cada uno con una mejora; el primero que completes te da la
## suya y los otros se apagan; con cada hora cumplida, otra oferta con las que
## queden. Lo de cada paso:
##
##   · LA OFERTA se pide con el primer toque de campana y con cada hora cumplida
##     (`tras_toque`). Si ya hay una abierta, la nueva espera en cola y se abre al
##     coger la de ahora. Enciende el sitio de cada mejora que quede por coger (3,
##     luego 2, luego 1); cuando no queda ninguna, no hay más ofertas.
##   · LOS SITIOS: el raíl del CORO (`estacion`) da la de los braseros; la
##     CATACUMBA (`gusano`), la de la vela; la fila de LÁPIDAS (banco 0), la de las
##     lápidas. Se coge con el acierto ENTERO: completar el raíl, tumbar la fila.
##   · PERDER LA BOLA: la oferta espera encendida; la cuenta de braseros seguidos
##     vuelve a cero.
##   · EL FIN DE LA NOCHE (vela apagada, alba que termina, noche dejada): la oferta
##     abierta se apaga y la cola se vacía (`cerrar`).
##   · LA MEJORA empieza a valer en el golpe SIGUIENTE al que la da: quien llama
##     pregunta el valor ANTES de coger.
##   · LOS BRASEROS: el k-ésimo brasero seguido vale `base + mas_brasero × (k−1)`,
##     sin pasar de `tope_brasero` (ni bajar de la base). Una pala, una bola
##     perdida o COGER esta mejora ponen la cuenta a cero.
##   · LAS LÁPIDAS: cada lápida vale `base × (1 + paso_lapida × las ya tumbadas en
##     su fila)`, y la fila entera `base × fila_doble`.
##   · LA VELA: cada fila completa de lápidas o de escudos da `vela_fila` segundos
##     (el tope lo pone quien llama; `velas_dadas` solo cuenta si entró algo).
##
## El lote de lo que se ve lee SOLO: las cuatro constantes de arriba, `encendidos`,
## `cogidas`, `racha_braseros`, `tumbadas`, `velas_dadas`, `tiene()` y las dos
## señales.

signal oferta_abierta(numero: int)
signal mejora_cogida(mejora: String, sitio: String)

const SITIOS := ["coro", "catacumba", "lapidas"]
const MEJORAS := ["braseros", "lapidas", "vela"]
const MEJORA_DE_SITIO := {"coro": "braseros", "catacumba": "vela", "lapidas": "lapidas"}
const RAIL_DE_SITIO := {"coro": "estacion", "catacumba": "gusano"}
## El banco que es sitio (la fila de LÁPIDAS) y los que dan vela (lápidas y escudos).
const BANCO_SITIO := 0
const BANCOS_VELA := [0, 1]
const BANCOS := 3

## sitio -> mejora que ofrece; vacío si no hay oferta abierta.
var encendidos: Dictionary = {}
## Las mejoras que llevas, en el orden en que se cogieron (la 0, la más antigua).
var cogidas: Array[String] = []
## Braseros seguidos desde la última pala o bola perdida.
var racha_braseros := 0
## Lápidas (dianas) tumbadas ahora en cada banco [0, 1, 2].
var tumbadas: Array[int] = [0, 0, 0]
## Cuántas filas han dado vela esta noche.
var velas_dadas := 0
## Ofertas abiertas esta noche (1, 2, 3) y las que esperan su turno.
var ofertas_hechas := 0
var ofertas_en_cola := 0

# Los números (los pone `aplicar`; estos son los de serie de `numeros.cfg`).
var ofrecer: Dictionary = {"braseros": true, "lapidas": true, "vela": true}
var mas_brasero := 100.0
var tope_brasero := 1000.0
var paso_lapida := 1.0
var fila_doble := 2.0
var vela_fila := 12.0

## Pasa los números de `[mejoras]`. `n` es un `numeros.gd` ya leído.
func aplicar(n) -> void:
	for m: String in MEJORAS:
		ofrecer[m] = bool(n.dame("mejoras", m, true))
	mas_brasero = float(n.dame("mejoras", "mas_brasero", mas_brasero))
	tope_brasero = float(n.dame("mejoras", "tope_brasero", tope_brasero))
	paso_lapida = float(n.dame("mejoras", "paso_lapida", paso_lapida))
	fila_doble = float(n.dame("mejoras", "fila_doble", fila_doble))
	vela_fila = float(n.dame("mejoras", "vela_fila", vela_fila))

func reiniciar() -> void:
	encendidos = {}
	cogidas = []
	racha_braseros = 0
	tumbadas = [0, 0, 0]
	velas_dadas = 0
	ofertas_hechas = 0
	ofertas_en_cola = 0

func tiene(mejora: String) -> bool:
	return cogidas.has(mejora)

## Las mejoras que aún pueden salir en una oferta.
func quedan() -> Array[String]:
	var q: Array[String] = []
	for m: String in MEJORAS:
		if bool(ofrecer.get(m, false)) and not cogidas.has(m):
			q.append(m)
	return q

# ------------------------------------------------------------------ los sucesos

## Tras un toque de campana: `primero` si es el primero de la noche, y las horas
## que ha cumplido. Cada cosa pide una oferta.
func tras_toque(primero: bool, horas: int) -> void:
	var pedidas := (1 if primero else 0) + maxi(horas, 0)
	for i in pedidas:
		_pedir()

## Un raíl completado. Si es el de un sitio encendido, coge su mejora y la
## devuelve; si no, "".
func al_rail(nombre: String) -> String:
	for sitio: String in encendidos:
		if RAIL_DE_SITIO.get(sitio, "") == nombre:
			return _coger(sitio)
	return ""

## Una fila completa. Si es la de LÁPIDAS y está encendida, coge su mejora.
## La cuenta de tumbadas del banco vuelve a cero (la mesa la levanta entera).
func al_banco(banco: int) -> String:
	if banco >= 0 and banco < BANCOS:
		tumbadas[banco] = 0
	if banco == BANCO_SITIO and encendidos.has("lapidas"):
		return _coger("lapidas")
	return ""

## Un BRASERO de la nave: cuenta uno más seguido y devuelve lo que vale.
func al_brasero(base: float) -> float:
	racha_braseros += 1
	if not tiene("braseros"):
		return base
	var v := base + mas_brasero * float(racha_braseros - 1)
	return maxf(base, minf(v, tope_brasero))

## Una lápida (diana) tumbada en `banco`: devuelve lo que vale y la cuenta.
func al_diana(banco: int, base: float) -> float:
	var v := base
	if banco == BANCO_SITIO and tiene("lapidas"):
		v = base * (1.0 + paso_lapida * float(tumbadas[banco]))
	if banco >= 0 and banco < BANCOS:
		tumbadas[banco] += 1
	return v

## Lo que vale la fila entera de `banco` (antes de coger nada).
func al_fila(banco: int, base: float) -> float:
	if banco == BANCO_SITIO and tiene("lapidas"):
		return base * fila_doble
	return base

## Los segundos de vela que da la fila completa de `banco` (antes de coger nada).
## No cuenta nada: lo que de verdad entra en la vela lo dice quien llama con
## `vela_entro` (con la vela en su tope no entra nada).
func vela_de_fila(banco: int) -> float:
	if not tiene("vela") or not BANCOS_VELA.has(banco) or vela_fila <= 0.0:
		return 0.0
	return vela_fila

## Los segundos que han entrado de verdad en la vela por una fila. Solo si son más
## de 0 cuenta en `velas_dadas` (lo que hace subir la gota por la vela).
func vela_entro(s: float) -> void:
	if s > 0.0:
		velas_dadas += 1

func al_pala() -> void:
	racha_braseros = 0

## Bola perdida: la oferta espera; la cuenta de braseros, a cero.
func al_drenar() -> void:
	racha_braseros = 0

## La noche se ha acabado (vela apagada, alba que termina, noche dejada): la oferta
## abierta se apaga y la cola se vacía. Lo cogido se queda (lo enseñan las fichas
## hasta la noche siguiente, que empieza de cero con `reiniciar`).
func cerrar() -> void:
	encendidos = {}
	ofertas_en_cola = 0

# ------------------------------------------------------------------- por dentro

func _pedir() -> void:
	var q := quedan()
	if q.is_empty():
		return
	if encendidos.is_empty():
		_abrir()
	else:
		# La abierta se llevará una: en cola caben como mucho las que queden después.
		ofertas_en_cola = mini(ofertas_en_cola + 1, q.size() - 1)

func _abrir() -> void:
	var q := quedan()
	if q.is_empty():
		return
	encendidos = {}
	for sitio: String in SITIOS:
		var m: String = MEJORA_DE_SITIO[sitio]
		if q.has(m):
			encendidos[sitio] = m
	ofertas_hechas += 1
	oferta_abierta.emit(ofertas_hechas)

func _coger(sitio: String) -> String:
	var m: String = encendidos[sitio]
	cogidas.append(m)
	encendidos = {}
	if m == "braseros":
		# La cuenta de braseros seguidos empieza al COGERLA: el primero tras cogerla vale la base.
		racha_braseros = 0
	mejora_cogida.emit(m, sitio)
	if ofertas_en_cola > 0 and not quedan().is_empty():
		ofertas_en_cola -= 1
		_abrir()
	else:
		ofertas_en_cola = 0
	return m

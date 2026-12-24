extends RefCounted

## LAS MEJORAS de «UNA NOCHE», sin escena (lógica pura). Solo existen con
## `[mejoras] encendidas = true`: entonces `reglas_noche.gd` crea UNA de estas en
## `aplicar()` y le cuenta los sucesos; con el interruptor apagado, `mejoras` es
## null y nada de aquí corre.
##
## La regla, en una frase: con la primera campanada de la noche se encienden tres
## sitios de la mesa, cada uno con una mejora; el primero que completes te da la
## suya y los otros se apagan; con cada hora cumplida, otra oferta con las que
## queden, hasta llevar `CABEN`. Lo de cada paso:
##
##   · LA OFERTA se pide con el primer toque de campana y con cada hora cumplida
##     (`tras_toque`). Si ya hay una abierta, la nueva espera en cola y se abre al
##     coger la de ahora. Cuando no queda ninguna, o ya llevas `CABEN`, no hay más.
##   · EL REPARTO: cada sitio tiene su lista en orden (`LISTA_DE_SITIO`) y ofrece la
##     PRIMERA que esta noche pueda salir y que no lleves; si no le queda ninguna, ese
##     sitio no se enciende. Sin azar: una noche grabada se tiene que poder repetir. Con
##     las tres de siempre (lo de serie) es una por sitio: 3 sitios, luego 2, luego 1.
##     Puede salir la que tiene su línea de `[mejoras]` en true y no está en `cerradas`;
##     las de `primero` pasan delante en la lista de su sitio. Las dos las pone la escena
##     (el libro) al empezar la noche; vacías, no cambian nada.
##   · LOS SITIOS: el raíl del CORO (`estacion`), la CATACUMBA (`gusano`) y la fila de
##     LÁPIDAS (banco 0). Se coge con el acierto ENTERO: completar el raíl, tumbar la fila.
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
##     (el tope lo pone quien llama; `velas_dadas` solo cuenta si entró algo;
##     `ultima_vela_s` y `ultima_vela_valia` dicen lo que entró y lo que valía).
##   · EL CUENCO: la primera bola perdida tras cada campanada no le quita nada a la
##     campana (la vela paga lo suyo). Se llena al cogerlo y con cada campanada; se gasta
##     al perder la bola, aunque la campana estuviera vacía.
##   · EL FUELLE: la campana pide `fuelle_menos` entradas menos, sin bajar de
##     `FUELLE_SUELO` (`entradas_con_fuelle`).
##   · EL PABILO: la vela no arde desde que la bola entra en un raíl hasta que lo
##     completa, lo falla o se pierde (al fallarlo, la bola aún vuelve por el raíl: ahí ya
##     arde). El saque no cuenta. Los desagües de los lados tampoco: la mesa no avisa de
##     que la bola entra en ellos. Como mucho `PABILO_TOPE_S` por entrada, por si un raíl
##     no avisara de su final.
##   · LOS TRES GOLPES: de cada tres campanadas desde que la llevas, la tercera vale
##     `tercera_vale` veces. La campanada del mismo raíl que la da no cuenta.
##
## LO QUE SE LEE Y SU COLOR también salen de aquí, para que haya un solo sitio:
## `nombre_de`, `frase_de` (con los números de esta noche) y `color_de`.
##
## Lo que se ve, lo que se lee y lo que suena leen SOLO: las constantes de arriba,
## `encendidos`, `cogidas`, `racha_braseros`, `tumbadas`, `velas_dadas`, las dos
## `ultima_vela_*`, `cuenco_lleno`, `golpes_tres`, `pabilo_guarda`, `tiene()`, lo de leer
## y las cuatro señales. No cambian nada.

signal oferta_abierta(numero: int)
signal mejora_cogida(mejora: String, sitio: String)
## Una fila ha intentado dar vela con la mejora de la vela: los segundos que han entrado
## de verdad (0 con la vela en su tope) y los que valía. Sin la mejora, o con
## `vela_fila = 0`, no sale.
signal vela_de_fila_dada(entraron: float, valia: float)
## Una mejora que LLEVAS ha hecho algo que se nota. `cuanto`, en lo suyo:
##   braseros · lapidas   repique de más de ese golpe (o de la fila entera)
##   vela                 segundos que han entrado en la vela (si no cupo nada, no sale)
##   cuenco               `cuenco_lleno` ya dice cuál de las dos: true, se acaba de llenar
##                        con una campanada (0); false, se acaba de gastar (el repique que
##                        ha salvado: 0 si la campana estaba vacía)
##   fuelle               la carga de más de esa entrada, de 0 a 1 (la campana entera)
##   pabilo               empieza a guardar la vela (0: aún no se sabe cuánto)
##   tres_golpes          la tercera campanada: el repique de más
## Al COGER una no sale (para eso está `mejora_cogida`).
signal mejora_actua(mejora: String, cuanto: float)

const SITIOS := ["coro", "catacumba", "lapidas"]
const MEJORAS := ["braseros", "lapidas", "vela", "cuenco", "fuelle", "pabilo", "tres_golpes"]
## Lo que ofrece cada sitio, en orden: la primera que pueda salir y que no lleves.
const LISTA_DE_SITIO := {"coro": ["braseros", "fuelle", "tres_golpes"],
	"catacumba": ["vela", "pabilo"], "lapidas": ["lapidas", "cuenco"]}
## Cuántas mejoras caben en una noche: con tantas cogidas no hay más ofertas.
const CABEN := 4
## Con el fuelle la campana nunca pide menos entradas que estas (con «carga_entradas» 1.6
## y «fuelle_menos» 2 saldría por debajo de cero).
const FUELLE_SUELO := 0.5
## Lo más que guarda la vela una sola entrada a un raíl, en segundos (el raíl más largo de
## las noches de verdad, con su vuelta, dura menos de 2).
const PABILO_TOPE_S := 8.0
const RAIL_DE_SITIO := {"coro": "estacion", "catacumba": "gusano"}
## El banco que es sitio (la fila de LÁPIDAS) y los que dan vela (lápidas y escudos).
const BANCO_SITIO := 0
const BANCOS_VELA := [0, 1]
const BANCOS := 3
## Lo que da una fila «no cabe» en la vela si entra menos de esto, en segundos. Lo usan a una
## el texto («NO CABE MÁS VELA»), el dibujo (la gota no sube) y el sonido (la gota sorda): antes cada
## uno cortaba por su lado y bastaba que entrara una centésima para que se contradijeran.
const CABE_S := 0.5

## El nombre que se lee de cada mejora: las tres de hoy y las cuatro de aparte.
const NOMBRES := {"braseros": "BRASEROS", "lapidas": "LÁPIDAS", "vela": "VELA",
	"cuenco": "CUENCO", "fuelle": "FUELLE", "pabilo": "PABILO", "tres_golpes": "TRES GOLPES"}
## El color de cada una (lineal). Ninguno dorado ni naranja: son los de la campana y los
## de las flechas que arden. Los tres primeros son los del 18-dic, tal cual.
const COLORES := {
	"braseros": Color(1.0, 0.10, 0.22),      # carmesí
	"lapidas": Color(0.20, 1.0, 0.52),       # verde jade
	"vela": Color(0.62, 0.42, 1.0),          # lila
	"cuenco": Color(0.10, 0.80, 1.0),        # celeste
	"fuelle": Color(1.0, 0.34, 0.70),        # rosa
	"pabilo": Color(0.80, 0.90, 1.0),        # blanco frío
	"tres_golpes": Color(0.62, 1.0, 0.08),   # verde lima
}
## Lo más larga que puede ser una frase de `frase_de`, en letras.
const FRASE_MAX := 34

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
## La última vez que una fila dio vela: los segundos que entraron de verdad y los que
## valía (los pone `vela_entro`; 0 y 0 si esta noche no ha pasado).
var ultima_vela_s := 0.0
var ultima_vela_valia := 0.0
## Ofertas abiertas esta noche (1, 2, 3) y las que esperan su turno.
var ofertas_hechas := 0
var ofertas_en_cola := 0
## EL CUENCO: lleno, la próxima bola perdida no derrama.
var cuenco_lleno := false
## LOS TRES GOLPES: las campanadas que llevas de tres en tres: 0, 1 o 2 (a la tercera
## vuelve a 0).
var golpes_tres := 0
## EL PABILO: la vela está guardada ahora mismo (la bola va por un raíl y no arde).
var pabilo_guarda := false
## Los segundos de vela que ha guardado el pabilo esta noche, y las entradas que se han
## cortado por `PABILO_TOPE_S` (tendría que ser 0).
var pabilo_ahorrado := 0.0
var pabilo_topes := 0
var _pabilo_resta := 0.0

## EL LIBRO, que pone la escena al empezar CADA noche (`reiniciar` no las toca): las que
## esta noche no se ofrecen porque su misión no está cumplida, y las recién abiertas, que
## van las primeras de la lista de su sitio. `cerradas` manda sobre `primero`, y ninguna
## hace salir una mejora con su línea en false.
var cerradas: Array[String] = []
var primero: Array[String] = []

# Los números (los pone `aplicar`; estos son los de serie de `numeros.cfg`).
var ofrecer: Dictionary = {"braseros": true, "lapidas": true, "vela": true,
	"cuenco": false, "fuelle": false, "pabilo": false, "tres_golpes": false}
var mas_brasero := 100.0
var tope_brasero := 1000.0
var paso_lapida := 1.0
var fila_doble := 2.0
var vela_fila := 12.0
var fuelle_menos := 1.0
var tercera_vale := 3.0
# «carga_entradas» de [campana] y «bumper» de [piezas] (lo que vale un brasero): solo para que
# las frases del fuelle y de los braseros digan lo que de verdad dan.
var _pide := 1.6
var _brasero := 100.0
## `[ayuda] mas_claro`: las frases de BRASEROS y VELA que se entienden. Va aquí y no en quien las
## pide, para que el letrero, la pausa y el suelo digan lo mismo.
var mas_claro := false

## Pasa los números de `[mejoras]`. `n` es un `numeros.gd` ya leído.
func aplicar(n) -> void:
	for m: String in MEJORAS:
		ofrecer[m] = bool(n.dame("mejoras", m, ofrecer[m]))
	mas_brasero = float(n.dame("mejoras", "mas_brasero", mas_brasero))
	tope_brasero = float(n.dame("mejoras", "tope_brasero", tope_brasero))
	paso_lapida = float(n.dame("mejoras", "paso_lapida", paso_lapida))
	fila_doble = float(n.dame("mejoras", "fila_doble", fila_doble))
	vela_fila = float(n.dame("mejoras", "vela_fila", vela_fila))
	fuelle_menos = float(n.dame("mejoras", "fuelle_menos", fuelle_menos))
	tercera_vale = float(n.dame("mejoras", "tercera_vale", tercera_vale))
	_pide = float(n.dame("campana", "carga_entradas", _pide))
	_brasero = float(n.dame("piezas", "bumper", _brasero))
	mas_claro = bool(n.dame("ayuda", "mas_claro", false))

func reiniciar() -> void:
	encendidos = {}
	cogidas = []
	racha_braseros = 0
	tumbadas = [0, 0, 0]
	velas_dadas = 0
	ultima_vela_s = 0.0
	ultima_vela_valia = 0.0
	ofertas_hechas = 0
	ofertas_en_cola = 0
	cuenco_lleno = false
	golpes_tres = 0
	pabilo_guarda = false
	pabilo_ahorrado = 0.0
	pabilo_topes = 0
	_pabilo_resta = 0.0

func tiene(mejora: String) -> bool:
	return cogidas.has(mejora)

## Si esa mejora puede salir en una oferta: su línea en true, sin cerrar y sin coger.
func puede_salir(mejora: String) -> bool:
	return bool(ofrecer.get(mejora, false)) and not cerradas.has(mejora) and not cogidas.has(mejora)

## Las mejoras que aún pueden salir en una oferta; ninguna si ya llevas `CABEN`.
func quedan() -> Array[String]:
	var q: Array[String] = []
	if cogidas.size() >= CABEN:
		return q
	for m: String in MEJORAS:
		if puede_salir(m):
			q.append(m)
	return q

## Las que podían salir esta noche y no se han cogido, para el cartel del final. Al revés que
## `quedan`, también con `CABEN` cogidas; no decide ninguna oferta.
func sin_coger() -> Array[String]:
	var q: Array[String] = []
	for m: String in MEJORAS:
		if puede_salir(m):
			q.append(m)
	return q

## Lo que ofrecería ahora ese sitio: la primera de su lista que pueda salir (las de
## `primero`, delante); "" si no le queda ninguna.
func de_sitio(sitio: String) -> String:
	var lista: Array = LISTA_DE_SITIO.get(sitio, [])
	for m: String in lista:
		if primero.has(m) and puede_salir(m):
			return m
	for m: String in lista:
		if puede_salir(m):
			return m
	return ""

## Las entradas que pide la campana con el fuelle, si sin él pide `pide`.
func entradas_con_fuelle(pide: float) -> float:
	if fuelle_menos <= 0.0:
		return pide
	return minf(pide, maxf(FUELLE_SUELO, pide - fuelle_menos))

## EL REPARTO EN LA GRABACIÓN: el renglón `n_reparto` lleva en `a` las cerradas y en `b` las
## primeras, cada lista junta con «+» (vacía si no hay). La escena lo apunta al empezar la
## noche si alguna de las dos trae algo (`hay_reparto`), y `repetir.gd` lo lee con
## `poner_reparto`.
func hay_reparto() -> bool:
	return not cerradas.is_empty() or not primero.is_empty()

func reparto() -> PackedStringArray:
	return PackedStringArray(["+".join(PackedStringArray(cerradas)), "+".join(PackedStringArray(primero))])

func poner_reparto(las_cerradas: String, las_primeras: String) -> void:
	cerradas.assign(Array(las_cerradas.split("+", false)))
	primero.assign(Array(las_primeras.split("+", false)))

# ----------------------------------------------------------- lo que se lee y su color

## ¿Lo que dio una fila «no cabe» en la vela? No cabe si entra menos de «CABE_S» segundos
## y además menos de lo que valía (con «vela_fila» muy pequeño, lo poco que da sí cabe).
## También con un número que no es un número. «valia» es lo que daba la fila entera.
static func no_cabe(entraron: float, valia: float = INF) -> bool:
	if entraron >= CABE_S:
		return false
	return not (entraron >= valia - 0.001)

## El nombre que se lee; "" si no es ninguna mejora.
static func nombre_de(mejora: String) -> String:
	return str(NOMBRES.get(mejora, ""))

## El color de cada mejora; blanco si no es ninguna.
static func color_de(mejora: String) -> Color:
	return COLORES.get(mejora, Color.WHITE)

## Qué hace la mejora, en `FRASE_MAX` letras como mucho y con los números de esta noche.
## Si con el número no cabe, sale sin él. "" si no es ninguna mejora.
func frase_de(mejora: String) -> String:
	match mejora:
		"braseros":
			# Con el tope por medio: lo que de verdad sube el segundo seguido.
			if mas_brasero <= 0.0 or tope_brasero <= _brasero:
				return "LOS BRASEROS SEGUIDOS VALEN IGUAL"
			if mas_claro:
				if tope_brasero < _brasero + mas_brasero:
					return "SIN TOCAR PALA, BRASEROS A MÁS"
				return _que_quepa("SIN TOCAR PALA, CADA BRASERO +%s" % _cifra(mas_brasero),
					"SIN TOCAR PALA, BRASEROS A MÁS")
			if tope_brasero < _brasero + mas_brasero:
				return "CADA BRASERO SEGUIDO VALE MÁS"
			return _que_quepa("CADA BRASERO SEGUIDO VALE %s MÁS" % _cifra(mas_brasero),
				"CADA BRASERO SEGUIDO VALE MÁS")
		"lapidas":
			var fila := _cifra(fila_doble)
			if paso_lapida <= 0.0:
				return ("LA FILA DE LÁPIDAS VALE ×%s" % fila) if fila_doble > 1.0 \
					else "LAS LÁPIDAS VALEN IGUAL"
			if fila_doble <= 1.0:
				return "CADA LÁPIDA, MÁS QUE LA ANTERIOR"
			return _que_quepa("CADA LÁPIDA VALE MÁS Y LA FILA ×%s" % fila,
				"CADA LÁPIDA VALE MÁS; FILA ×%s" % fila)
		"vela":
			# Nombra las filas de `BANCOS_VELA`: la de los exvotos no da.
			if vela_fila <= 0.0:
				return "LAS FILAS NO DAN VELA"
			if mas_claro:
				# «De abajo»: `BANCOS_VELA` son todas las filas de la nave.
				return _que_quepa("CADA FILA ENTERA DE ABAJO: +%s S" % _cifra(vela_fila),
					"CADA FILA ENTERA DE ABAJO DA VELA")
			return _que_quepa("FILA DE LÁPIDAS O ESCUDOS: +%s S" % _cifra(vela_fila),
				"FILA DE LÁPIDAS O ESCUDOS DA VELA")
		"cuenco":
			return "PERDER 1 BOLA NO TE QUITA REPIQUE"
		"fuelle":
			# Lo que de verdad quita (con el suelo puede ser menos que «fuelle_menos»).
			var quita := _pide - entradas_con_fuelle(_pide)
			if quita <= 0.0:
				return "LA CAMPANA SE LLENA IGUAL"
			return _que_quepa("CAMPANA LLENA CON %s %s MENOS" % [_cifra(quita),
				"RAÍL" if _cifra(quita) == "1" else "RAÍLES"], "LA CAMPANA SE LLENA ANTES")
		"pabilo":
			# «NO ARDE» sonaba a «se ha apagado» (segundo examen): lo que no pasa es que se gaste.
			return "BOLA EN UN RAÍL: NO SE GASTA VELA"
		"tres_golpes":
			# Lo que se multiplica es el repique de esa campanada: que lo diga la frase.
			if tercera_vale <= 1.0:
				return "CADA 3 CAMPANADAS, REPIQUE IGUAL"
			var cuanto := "×" + _cifra(tercera_vale)
			if tercera_vale == 2.0:
				cuanto = "DOBLE"
			elif tercera_vale == 3.0:
				cuanto = "TRIPLE"
			return _que_quepa("CADA 3 CAMPANADAS, REPIQUE %s" % cuanto,
				"CADA 3 CAMPANADAS, MÁS REPIQUE")
	return ""

static func _que_quepa(entera: String, sin_numero: String) -> String:
	return entera if entera.length() <= FRASE_MAX else sin_numero

## Un número para leerlo: sin decimales si es entero; si no, con coma y dos como mucho.
static func _cifra(x: float) -> String:
	var redondo := snappedf(x, 0.01)
	if is_equal_approx(redondo, roundf(redondo)):
		return str(int(roundf(redondo)))
	return str(redondo).replace(".", ",")

# ------------------------------------------------------------------ los sucesos

## Tras un toque de campana: `el_primero` si es el primero de la noche, y las horas
## que ha cumplido. Cada cosa pide una oferta. Y el cuenco se llena.
func tras_toque(el_primero: bool, horas: int) -> void:
	if tiene("cuenco") and not cuenco_lleno:
		cuenco_lleno = true
		mejora_actua.emit("cuenco", 0.0)
	var pedidas := (1 if el_primero else 0) + maxi(horas, 0)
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
	var v := maxf(base, minf(base + mas_brasero * float(racha_braseros - 1), tope_brasero))
	_actua("braseros", v - base)
	return v

## Una lápida (diana) tumbada en `banco`: devuelve lo que vale y la cuenta.
func al_diana(banco: int, base: float) -> float:
	var v := base
	if banco == BANCO_SITIO and tiene("lapidas"):
		v = base * (1.0 + paso_lapida * float(tumbadas[banco]))
		_actua("lapidas", v - base)
	if banco >= 0 and banco < BANCOS:
		tumbadas[banco] += 1
	return v

## Lo que vale la fila entera de `banco` (antes de coger nada).
func al_fila(banco: int, base: float) -> float:
	if banco == BANCO_SITIO and tiene("lapidas"):
		_actua("lapidas", base * fila_doble - base)
		return base * fila_doble
	return base

## Los segundos de vela que da la fila completa de `banco` (antes de coger nada).
## No cuenta nada: lo que de verdad entra en la vela lo dice quien llama con
## `vela_entro` (con la vela en su tope no entra nada).
func vela_de_fila(banco: int) -> float:
	if not tiene("vela") or not BANCOS_VELA.has(banco) or vela_fila <= 0.0:
		return 0.0
	return vela_fila

## Una fila ha dado vela: los segundos que han entrado de verdad y los que valía (lo que
## dijo `vela_de_fila`). Con `valia` 0 (sin la mejora, o una fila que no da vela) no hay
## nada que contar. Solo si entró algo cuenta en `velas_dadas` (lo que hace subir la gota
## por la vela); la señal sale también si no cupo nada.
func vela_entro(entraron: float, valia: float) -> void:
	if valia <= 0.0:
		return
	ultima_vela_s = entraron
	ultima_vela_valia = valia
	if entraron > 0.0:
		velas_dadas += 1
	vela_de_fila_dada.emit(entraron, valia)
	_actua("vela", entraron)

func al_pala() -> void:
	racha_braseros = 0

## Bola perdida: la oferta espera; la cuenta de braseros, a cero; el pabilo deja de
## guardar. `salvado`: el repique que el cuenco (lleno) ha evitado que se derrame, y
## entonces se gasta; −1 si no había cuenco lleno. `acabada`: esa bola ha apagado la vela, y
## el cuenco se gasta sin avisar (no queda noche que salvar).
func al_drenar(salvado: float = -1.0, acabada: bool = false) -> void:
	racha_braseros = 0
	pabilo_guarda = false
	if salvado >= 0.0:
		cuenco_lleno = false
		if not acabada:
			mejora_actua.emit("cuenco", salvado)

## La bola entra en un raíl con la vela encendida (el saque no llega aquí): con el pabilo,
## la vela deja de arder. Entrar en otro sin haber avisado del final del primero vuelve a
## contar el tope desde cero.
func al_entrar() -> void:
	if not tiene("pabilo"):
		return
	_pabilo_resta = PABILO_TOPE_S
	if not pabilo_guarda:
		pabilo_guarda = true
		mejora_actua.emit("pabilo", 0.0)

## La bola ya no va por el raíl (completado, fallado) o sale una nueva.
func al_salir() -> void:
	pabilo_guarda = false

## Lo que el pabilo guarda de `dt` segundos: todo, o lo que quede del tope.
func pabilo_guardara(dt: float) -> float:
	return minf(dt, _pabilo_resta) if pabilo_guarda else 0.0

## Han pasado `s` segundos con la vela guardada.
func pabilo_pasa(s: float) -> void:
	pabilo_ahorrado += s
	_pabilo_resta -= s
	if _pabilo_resta <= 1.0e-9:
		pabilo_guarda = false
		pabilo_topes += 1

## Una entrada ha cargado la campana `de_mas` más de lo que habría cargado sin el fuelle.
func fuelle_carga(de_mas: float) -> void:
	_actua("fuelle", de_mas)

## Una campanada con los tres golpes puestos y `repique` en la campana: la cuenta, y lo que
## hay que sumarle (0 si no es la tercera). Quien llama avisa con `tercera_dada` después.
func al_campanada(repique: float) -> float:
	golpes_tres += 1
	if golpes_tres < 3:
		return 0.0
	golpes_tres = 0
	return maxf(repique * (tercera_vale - 1.0), 0.0)

func tercera_dada(de_mas: float) -> void:
	_actua("tres_golpes", de_mas)

## La noche se ha acabado (vela apagada, alba que termina, noche dejada): la oferta
## abierta se apaga y la cola se vacía. Lo cogido se queda (lo enseñan las fichas
## hasta la noche siguiente, que empieza de cero con `reiniciar`).
func cerrar() -> void:
	encendidos = {}
	ofertas_en_cola = 0
	pabilo_guarda = false

# ------------------------------------------------------------------- por dentro

func _pedir() -> void:
	var q := quedan()
	if q.is_empty():
		return
	if encendidos.is_empty():
		_abrir()
	else:
		# La abierta se llevará una: en cola caben como mucho las que se puedan coger después.
		ofertas_en_cola = mini(ofertas_en_cola + 1, mini(q.size(), CABEN - cogidas.size()) - 1)

func _abrir() -> void:
	if quedan().is_empty():
		return
	encendidos = {}
	for sitio: String in SITIOS:
		var m := de_sitio(sitio)
		if m != "":
			encendidos[sitio] = m
	ofertas_hechas += 1
	oferta_abierta.emit(ofertas_hechas)

func _coger(sitio: String) -> String:
	var m: String = encendidos[sitio]
	poner(m)
	encendidos = {}
	mejora_cogida.emit(m, sitio)
	if ofertas_en_cola > 0 and not quedan().is_empty():
		ofertas_en_cola -= 1
		_abrir()
	else:
		ofertas_en_cola = 0
	return m

## La mejora pasa a llevarse, con su cuenta desde el principio. Lo usa `_coger`, y las
## sondas para llevar una puesta sin oferta (no avisa).
func poner(mejora: String) -> void:
	cogidas.append(mejora)
	match mejora:
		"braseros":
			# La cuenta de braseros seguidos empieza al COGERLA: el primero tras cogerla vale la base.
			racha_braseros = 0
		"cuenco":
			cuenco_lleno = true
		"tres_golpes":
			golpes_tres = 0

func _actua(mejora: String, cuanto: float) -> void:
	if cuanto > 0.0:
		mejora_actua.emit(mejora, cuanto)

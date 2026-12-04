extends "res://cripta3d/prueba/mesa_prueba.gd"

## LA MESA GRANDE, «CRIPTA MAYOR» (4-dic-2026). Es un INTENTO que juzgan Daniel y
## Fátima jugando, y va aparte: la CRIPTA de siempre queda debajo, intacta.
##
## DOS PLANTAS, y la de arriba no se parece a la de abajo:
##
##   · LA NAVE (abajo) es la mesa de siempre, pieza por pieza. Solo cambia por
##     dónde sale el CAMPANARIO: ya no suelta la bola en la nave.
##   · EL ÁBSIDE (arriba) es la sala nueva, entre el arco viejo —que pasa a ser
##     el murete entre plantas— y un arco nuevo 430 px más arriba. Dos palas
##     cortas, sin outlanes ni slingshots: solo se pierde por el hueco del medio.
##
## EL RECORRIDO: saque → CAMPANARIO, por fuera de la banda derecha, hasta arriba
## del ÁBSIDE → se juega arriba → lo que cae entre las palas rueda por el lomo del
## arco viejo a un rincón, y un SUMIDERO lo baja a la NAVE (el izquierdo junto a
## los BRASEROS, el derecho sobre el CORO) → se juega abajo como siempre → la
## ESCALINATA, por el centro, vuelve a subir. Las plantas no se comunican por
## gravedad: se sube por raíl y se baja por los sumideros.
##
## Coordenadas en px de mesa, Y hacia abajo. El diseño entero está en el DISENO.md
## de la tanda; aquí cada pieza lleva lo que midió la sonda al ponerla
## (`cripta3d/grande/sonda_grande.gd`).

const ROTULOS_GRANDE := {
	"abside": "EL ÁBSIDE",
	"nave": "LA NAVE",
	"escalinata": "ESCALINATA",
	"altar": "ALTAR",
	"sumidero_izq": "SUMIDERO",
	"sumidero_der": "SUMIDERO",
	"relicario": "RELICARIO",
	"exvotos": "EXVOTOS",
	"incensarios": "INCENSARIOS",
	"girador_abside": "TORNO DEL ÁBSIDE",
}

## Los índices de lo nuevo, para que nadie escriba un número a pelo. El orden de
## `rampas` está decidido: los ocho primeros son los que se dibujan, y los
## sumideros van los últimos porque van bajo el suelo y no se ven.
const RAIL_LANZADERA := 0
const RAIL_ESCALINATA := 6
const RAIL_ALTAR := 7
const RAIL_SUMIDERO_IZQ := 8
const RAIL_SUMIDERO_DER := 9
const BANCO_EXVOTOS := 2
const TORNO_ABSIDE := 2
const PLATILLO_RELICARIO := 1
## Las palas: 0 y 1 las de la nave, 2 la del coro, 3 y 4 las del ábside.
const PALA_ABSIDE_IZQ := 3
const PALA_ABSIDE_DER := 4

const ARCO_ALTO_CENTRO := Vector2(200.0, 270.0)
const ARCO_ALTO_RADIOS := Vector2(180.0, 130.0)

## El rectángulo de cada planta, para quien cuente tiempo por zona. La frontera
## es el lomo del arco viejo (cumbre en y=570): por encima solo hay ábside.
const ZONA_ABSIDE := Rect2(20.0, 140.0, 360.0, 430.0)
const ZONA_NAVE := Rect2(20.0, 570.0, 360.0, 730.0)

## Palas del ábside: cortas, a la altura y separación de partida.
const EJE_PALA_ABSIDE_IZQ := Vector2(132.0, 500.0)
const EJE_PALA_ABSIDE_DER := Vector2(268.0, 500.0)
const LARGO_PALA_ABSIDE := 54.0

## Los sumideros: dónde se mete la bola a mano y a qué velocidad baja.
const SUMIDERO_Y_MIN := 600.0
const SUMIDERO_Y_MAX := 700.0
const SUMIDERO_X_IZQ := 90.0
const SUMIDERO_X_DER := 310.0
const SUMIDERO_VELOCIDAD := 650.0

## LA CUESTA DE LOS DOS RAÍLES QUE SUBEN. Corona por encima del 60 % de la
## velocidad de escape, y la frontera se pone contra las velocidades con las que
## la mesa ENTRA en cada boca (la sonda las imprime por tramos de 100 px/s).
##
## La ESCALINATA: con escape 1000 (corona por encima de 600) coronaron 8 de 8
## entradas en 30 bolas, que entraban a 600-1000 px/s. Con 1350 (810), 60 bolas:
## 14 de 16; con 1550 (930), otras 60: 24 de 26, que entran casi todas a
## 1000-1100 px/s. Queda en 1700 (1020).
const ESCALINATA_ESCAPE := 1700.0
## El ALTAR: con el escape del diseño (700, corona por encima de 420) era un
## bucle RELICARIO → pala → ALTAR → RELICARIO: 44 entradas por bola, 16 de 20
## bolas cortadas a los 90 s. El RELICARIO escupe siempre igual, la bola cae
## siempre igual y la pala la mete a 1000-1200 px/s. Con 1800 (1080), 60 bolas:
## 186 coronadas de 359 entradas (52 %), 3,1 visitas al RELICARIO por bola, y
## ninguna bola cortada por el bucle. Sigue pidiendo un palazo en cada vuelta.
## Lo que quedaba del bucle no era de la cuesta, sino de a dónde escupe el
## RELICARIO: ver `_altar()` (RELICARIO_APUNTA).
const ALTAR_ESCAPE := 1800.0
const ALTAR_ENTRADA_RADIO := 14.0
## Hacia dónde y con cuánto escupe el RELICARIO (ver `_altar`): al otro lado de
## la sala, para que la bola baje a la pala IZQUIERDA y no a la que mete el ALTAR.
const RELICARIO_APUNTA := Vector2(278.0, 345.0)
const RELICARIO_IMPULSO := 700.0

## El arco de la mesa de siempre, que pasa a ser el murete entre las dos plantas.
var arco_bajo: Array[Vector2] = []
var arco_bajo_centro := Vector2(200.0, 700.0)
var arco_bajo_radios := Vector2(180.0, 130.0)
var flipper_abside_izq: Flipper
var flipper_abside_der: Flipper
var altar: Plataforma
## Los centros de los tres bumpers del ábside (`bumpers[3..5]`; los de la nave
## siguen siendo `bumpers[0..2]`).
var incensarios: Array[Vector2] = []
## El pico de encima de la cumbre del arco viejo: dos paredes.
var tejadillo: Array[Colisionador] = []
## Las guías del ábside, de la pared al codo de cada pala.
var guias_abside: Array[Colisionador] = []

func _construir() -> void:
	super._construir()
	var antes := colisionadores.size()
	var palas_antes := flippers.size()
	_contorno()
	_campanario()
	_palas_abside()
	_incensarios()
	_exvotos()
	_torno_abside()
	_altar()
	_escalinata()
	_subida_altar()
	_sumideros()
	# Lo que se crea después de la construcción de ÓRBITA nace con rozamiento
	# cero: se le da aquí el de su tipo, también a las palas.
	for i in range(antes, colisionadores.size()):
		colisionadores[i].friccion = p.friccion_de(colisionadores[i].tipo)
	for i in range(palas_antes, flippers.size()):
		flippers[i].friccion = p.friccion_flipper

# ------------------------------------------------------------------ el contorno

func _contorno() -> void:
	for q in arco:
		arco_bajo.append(q)
	arco_bajo_centro = arco_centro
	arco_bajo_radios = arco_radios
	var lado_abajo := arco_centro.y
	arco_centro = ARCO_ALTO_CENTRO
	arco_radios = ARCO_ALTO_RADIOS
	arco.clear()
	for i in SEGMENTOS_ARCO + 1:
		var t := PI * float(i) / float(SEGMENTOS_ARCO)
		arco.append(Vector2(arco_centro.x + arco_radios.x * cos(t),
			arco_centro.y - arco_radios.y * sin(t)))
	for i in SEGMENTOS_ARCO:
		_pared(arco[i], arco[i + 1])
	_pared(Vector2(20.0, arco_centro.y), Vector2(20.0, lado_abajo))
	_pared(Vector2(380.0, arco_centro.y), Vector2(380.0, lado_abajo))
	# EL TEJADILLO: un pico encima de la cumbre del arco viejo. Sin él, la bola
	# que cae justo por el centro del hueco entre las palas puede quedarse en
	# equilibrio sobre la cumbre. Los faldones mueren sobre el arco (en x=170 el
	# arco está en y=571,8): no queda rendija.
	tejadillo.append(_pared(Vector2(170.0, 570.0), Vector2(200.0, 556.0)))
	tejadillo.append(_pared(Vector2(200.0, 556.0), Vector2(230.0, 570.0)))

# ------------------------------------------------------------------ el campanario

## EL CAMPANARIO se re-traza: mismo nombre, mismo índice (0), misma boca y mismos
## ajustes, pero ya no suelta la bola en la nave. Sube por la franja de fuera de
## la banda derecha (x≈391, que es carril) y la deja arriba del ÁBSIDE,
## moviéndose hacia la izquierda.
func _campanario() -> void:
	var viejo := rampas[RAIL_LANZADERA]
	var r := Rampa.new(PackedVector2Array([
		Vector2(369, 990), Vector2(369, 900), Vector2(386, 820),
		Vector2(391, 700), Vector2(391, 420), Vector2(384, 300),
		Vector2(352, 238), Vector2(312, 230),
	]))
	r.nombre = viejo.nombre
	r.premio = viejo.premio
	r.entrada_radio = viejo.entrada_radio
	r.velocidad_minima = viejo.velocidad_minima
	r.bidireccional = viejo.bidireccional
	r.factor_salida = viejo.factor_salida
	r.velocidad_escape = viejo.velocidad_escape
	r.capa_entrada = viejo.capa_entrada
	r.capa_salida = viejo.capa_salida
	r.subterranea = viejo.subterranea
	r.abierta = viejo.abierta
	rampas[RAIL_LANZADERA] = r

# ------------------------------------------------------------- las palas y guías

func _palas_abside() -> void:
	flipper_abside_izq = Flipper.new(
		EJE_PALA_ABSIDE_IZQ, LARGO_PALA_ABSIDE, p.flipper_radio, p.flipper_rebote,
		p.flipper_reposo_izq, p.flipper_activo_izq, p.flipper_velocidad_giro)
	flipper_abside_der = Flipper.new(
		EJE_PALA_ABSIDE_DER, LARGO_PALA_ABSIDE, p.flipper_radio, p.flipper_rebote,
		p.flipper_reposo_der, p.flipper_activo_der, p.flipper_velocidad_giro)
	flippers.append(flipper_abside_izq)
	lado_pala.append(-1)
	flippers.append(flipper_abside_der)
	lado_pala.append(1)
	# LAS GUÍAS NO MUEREN EN EL EJE: acaban en un codo 12 px por encima (el radio
	# del eje y cuatro más), como en `Mesa._arena()`. Una pared que muere en el
	# eje es una silla: la bola se queda en el rincón entre las dos.
	var alza := p.flipper_radio + 4.0
	# El codo, justo encima del eje (como en `Mesa._arena()`). El diseño lo ponía
	# 6 px por fuera, en (126,488): 1 parada en 20 bolas en (134,484), la bola
	# sentada entre la punta de la guía y la base de la pala.
	var codo_izq := EJE_PALA_ABSIDE_IZQ + Vector2(0.0, -alza)
	var codo_der := EJE_PALA_ABSIDE_DER + Vector2(0.0, -alza)
	guias_abside.append(_pared(Vector2(20.0, 392.0), codo_izq))
	guias_abside.append(_pared(Vector2(380.0, 392.0), codo_der))

# ------------------------------------------------------------------ las piezas

## LOS INCENSARIOS: el racimo de siempre, con dos bumpers abajo, porque la bola
## le llega SUBIENDO desde las palas del ábside.
func _incensarios() -> void:
	var n := bumpers.size()
	_racimo(Vector2(200.0, 262.0))
	for i in range(n, bumpers.size()):
		incensarios.append(bumpers[i])

## LOS EXVOTOS: tres dianas en la pared izquierda. Detrás quedan 9 px hasta la
## pared y la bola mide 18: no cabe.
func _exvotos() -> void:
	_banco_targets(Vector2(33.0, 282.0), Vector2(33.0, 362.0), 3)
	info_bancos.append({"rotulo": ROTULOS_GRANDE["exvotos"], "clave": "exvotos",
		"cara": Vector2.RIGHT})

func _torno_abside() -> void:
	_girador(Vector2(84.0, 318.0))
	info_tornos.append({"rotulo": ROTULOS_GRANDE["girador_abside"],
		"clave": "girador_abside", "boca": "", "eje": Vector2.RIGHT})

## EL ALTAR: una isla elevada pegada a la pared derecha, abierta por la
## izquierda. El borde de arriba cae hacia la izquierda (que no sea repisa) y el
## de abajo también, para que lo que escupe el RELICARIO ruede hacia fuera.
func _altar() -> void:
	altar = Plataforma.new(Rect2(), CAPA_ALTA, CAPA_TABLERO)
	altar.nombre = "altar"
	altar.poligono = PackedVector2Array([
		Vector2(278, 332), Vector2(380, 312), Vector2(380, 412), Vector2(278, 420),
	])
	plataformas.append(altar)
	# La falda, solo para quien va por el tablero, metida 8 px: cuando el centro
	# de la bola sale de la región, la bola ya está fuera de la pared.
	var falda: PackedVector2Array = Geometry2D.offset_polygon(
		altar.poligono, -p.plataforma_falda, Geometry2D.JOIN_MITER)[0]
	var n := falda.size()
	for i in n:
		var m := _pared(falda[i], falda[(i + 1) % n])
		m.capas = Colisionador.bit(CAPA_TABLERO)
	# Las barandas, solo para quien va por arriba: arriba y abajo. Por la derecha
	# ya está la banda, y por la izquierda se cae.
	for tramo in [
		[Vector2(278, 332), Vector2(380, 312)],
		[Vector2(380, 412), Vector2(278, 420)],
	]:
		var baranda := _pared(tramo[0], tramo[1])
		baranda.capas = Colisionador.bit(CAPA_ALTA)
	# EL RELICARIO: escupe FUERTE hacia la izquierda y un pelo hacia arriba. La bola
	# sale del altar por encima de la boca de su subida, cruza la sala por debajo
	# de los INCENSARIOS, da en lo alto de la guía izquierda y baja rodando a la
	# PALA IZQUIERDA (llega en ~1 s). No mira capa, pero desde el tablero no se
	# llega a él: está dentro de la falda.
	#
	# UN PLATILLO QUE SUELTA LA BOLA SOBRE LA PALA QUE METE EL TIRO ES UN BUCLE.
	# Escupía flojo (260 px/s hacia (−0.92, 0.40)): la bola se caía del altar y
	# aterrizaba a media PALA DERECHA, debajo de la boca del ALTAR, y cualquier
	# palazo la volvía a subir: ALTAR → RELICARIO → pala → ALTAR sin apuntar. 60
	# bolas: 5,5 entradas al ALTAR por bola, 203 de 329 a 1000-1200 px/s; y en LA
	# NOCHE, rachas de 8 visitas seguidas. Con 700 px/s hacia `RELICARIO_APUNTA`,
	# otras 60: 3,5 entradas por bola repartidas de 600 a 1400 px/s, 1,8 visitas
	# por bola, y ninguna drena en los 4 s de después. Volver al ALTAR pasa a ser
	# un tiro cruzado desde la pala izquierda.
	var relicario := Vector2(336, 356)
	platillos.append(Platillo.new(relicario, (RELICARIO_APUNTA - relicario).normalized(),
		13.0, 1.0, RELICARIO_IMPULSO))

# ------------------------------------------------------------------ los raíles

## LA ESCALINATA: de la NAVE al ÁBSIDE por el centro. Boca entre los BRASEROS y
## la boca del coro; cruza el arco viejo por la cumbre y deja la bola cayendo
## sobre la pala izquierda del ábside, despacio. Tubo: si no corona, vuelve.
func _escalinata() -> void:
	# La boca, a la derecha de las LÁPIDAS y por debajo de su línea. El diseño la
	# ponía en (220,842) con 18 px: 5 entradas en 30 bolas. Contadas las bolas del
	# tablero que cruzan y=866 subiendo a 500 px/s o más (30 bolas), las del
	# centro se reparten de x=120 a x=230: la boca baja a (208,856) y abre a 22.
	_recorrido(PackedVector2Array([
		Vector2(208, 856), Vector2(224, 790), Vector2(226, 730),
		Vector2(218, 670), Vector2(206, 612), Vector2(204, 540), Vector2(190, 486),
		Vector2(164, 470),
	]), "escalinata", Rampa.Premio.DANO_FUERTE, 0.30, ESCALINATA_ESCAPE, 0.50)
	rampas[rampas.size() - 1].entrada_radio = 22.0

## LA SUBIDA AL ALTAR: del suelo del ábside a la isla, con cuesta. Acaba mirando
## al RELICARIO: completarla es visita segura.
func _subida_altar() -> void:
	_recorrido(PackedVector2Array([
		Vector2(250, 424), Vector2(268, 404), Vector2(286, 382),
		Vector2(304, 366), Vector2(322, 360),
	]), "altar", Rampa.Premio.DANO_FUERTE, 0.35, ALTAR_ESCAPE, 0.34)
	var r := rampas[rampas.size() - 1]
	r.velocidad_minima = 300.0
	r.entrada_radio = ALTAR_ENTRADA_RADIO
	r.capa_salida = CAPA_ALTA

## LOS SUMIDEROS: dos túneles sin boca (nadie entra por ella). La bola se mete a
## mano, por región, en `_desalojar_arena()`.
##
## LOS DOS DEVUELVEN LA BOLA A UNA PALA DE LA NAVE, Y SIEMPRE IGUAL. El derecho la
## saca sobre el CORO y baja por la ESCALERA al carril de la pala derecha. El
## izquierdo corre bajo el suelo pegado a la pared y la deja en la boca del
## carril de la pala izquierda: sale a los 0,7 s, llega a la pala a unos
## 300 px/s y, con la pala mantenida, se queda acunada (10 de 10). Sin tocar
## nada, drena por el centro: caerse del ÁBSIDE se paga con atención, no con
## suerte.
##
## EL IZQUIERDO SOLTABA LA BOLA EN LOS BRASEROS, Y ESO ERA UN TIRO REGALADO O UNA
## LOTERÍA. Con la salida fija en (96,728) la bola iba clavada: BRASERO, BRASERO,
## por el hueco de la LÁPIDA que ya estuviera tirada, goma, goma, TORNO DEL CORO
## y al CORO a 1068 px/s sin que nadie tocara una pala (11 de 12 bolas, sin
## reponer dianas; en LA NOCHE, 9 de los 20 toques de campana llegaban así). Con
## la velocidad de bajada al azar (±25 %) el CORO regalado se iba (2 de 40), pero
## entonces 18 de 44 bolas drenaban antes de 4 s sin que nadie pudiera hacer
## nada. Ninguna de las dos cosas es un pase; esto sí.
##
## LA SALIDA EXACTA IMPORTA. 36 px más arriba, en (50,1064), la bola bota en la
## guía, llega a la pala a 511–547 px/s y la pala mantenida solo para 2 de 10.
func _sumideros() -> void:
	_tunel(PackedVector2Array([
		Vector2(34, 664), Vector2(30, 700), Vector2(27, 820), Vector2(27, 960),
		Vector2(44, 1050), Vector2(54, 1080), Vector2(54, 1100),
	]), "sumidero_izq")
	_tunel(PackedVector2Array([
		Vector2(366, 664), Vector2(360, 684), Vector2(340, 684), Vector2(318, 690),
	]), "sumidero_der")
	for i in [RAIL_SUMIDERO_IZQ, RAIL_SUMIDERO_DER]:
		var r := rampas[i]
		r.bidireccional = false
		r.velocidad_minima = INF
		r.factor_salida = 0.30
		info_rampas[r.nombre] = {"lomo": 0.0}
	rampas[RAIL_SUMIDERO_DER].capa_salida = CAPA_ALTA

## ¿Está por encima del arco viejo? Es la frontera de verdad entre plantas.
func fuera_del_arco_bajo(q: Vector2) -> bool:
	var d := (q - arco_bajo_centro) / arco_bajo_radios
	return q.y < arco_bajo_centro.y and d.length_squared() > 1.0

## LOS SUMIDEROS SE COMPRUEBAN CADA SUBPASO. El motor llama a esta función
## después de mover todas las bolas; la de `Mesa` vacía la planta alta del juego
## 2D, que aquí está apagada (`arena_drenaje_y` en −1e6), así que se le deja hacer
## su nada y después se mira lo nuestro: toda bola libre del tablero que esté en
## un rincón del lomo del arco viejo baja por su sumidero. Los rincones acaban
## en cuña: ahí no puede quedarse ninguna bola.
func _desalojar_arena() -> void:
	super._desalojar_arena()
	for b in bolas:
		if not (b.viva and b.libre() and b.capa == CAPA_TABLERO):
			continue
		if b.pos.y <= SUMIDERO_Y_MIN or b.pos.y >= SUMIDERO_Y_MAX:
			continue
		if not fuera_del_arco_bajo(b.pos):
			continue
		if b.pos.x < SUMIDERO_X_IZQ:
			_meter_en_sumidero(b, RAIL_SUMIDERO_IZQ)
		elif b.pos.x > SUMIDERO_X_DER:
			_meter_en_sumidero(b, RAIL_SUMIDERO_DER)

func _meter_en_sumidero(b: Bola, i: int) -> void:
	var r := rampas[i]
	b.rampa = i
	b.rampa_sentido = 1
	b.rampa_subida = 1
	b.rampa_velocidad = SUMIDERO_VELOCIDAD
	b.rampa_distancia = 0.0
	b.pos = r.punto_en(0.0)
	b.vel = Vector2.ZERO
	b.busqueda = 0.0
	rampa_entrada.emit(b.pos, i)

## CAER POR UN SUMIDERO NO ES METER UN TIRO. El motor, al completar CUALQUIER raíl
## con la campana armada, la toca y saca la bola al doble de velocidad; y un
## sumidero «se completa» solo, sin que nadie haya apuntado a nada. Caerse del
## ÁBSIDE tocaba la campana, lo ponía todo a valer doble y soltaba la bola en la
## nave el doble de deprisa. Mientras una bola baja por un sumidero la campana
## se aparta, y al acabar el subpaso vuelve a estar como estaba.
func _avanzar_rampa(b: Bola, h: float) -> void:
	if b.rampa != RAIL_SUMIDERO_IZQ and b.rampa != RAIL_SUMIDERO_DER:
		super._avanzar_rampa(b, h)
		return
	var armada := descarga_armada
	descarga_armada = false
	super._avanzar_rampa(b, h)
	descarga_armada = armada

## UNA BOLA QUE SE QUEDA SIN CUESTA EN UN TUBO CORTO SE QUEDA DENTRO PARA SIEMPRE,
## y no da error. La velocidad en un raíl se calcula desde la altura:
## v² = v0² − c²·h/H. En un raíl que sube poco (el ALTAR sube 64 px) y con
## mucha cuesta, cada subpaso le quita a v² más de lo que le queda, así que v no
## pasa por 8 px/s: salta a CERO. El motor la da por fallada y le da la vuelta,
## pero con v = 0 no se mueve, y en el subpaso siguiente sigue en cero. Medido
## con la sonda, 20 bolas con el ALTAR a escape 1700: 9 bolas metidas en el raíl
## hasta el tope de 90 s, todas entre (267,405) y (291,376).
##
## El arreglo es lo que haría la bola: al quedarse sin cuesta empieza a bajar.
## Se la retrasa 2 px por la curva, que es más de lo que avanza en un subpaso a
## esa velocidad, y desde ahí la cuenta de energía ya le da velocidad.
func _estancar(b: Bola, r: Rampa) -> void:
	super._estancar(b, r)
	if b.rampa >= 0 and not r.abierta:
		b.rampa_distancia = clampf(b.rampa_distancia - 2.0 * float(b.rampa_subida),
			0.0, r.largo)

## En qué planta está un punto: "abside", "nave" o "" (fuera).
func zona_de(q: Vector2) -> String:
	if q.x < 0.0 or q.x > 400.0:
		return ""
	if fuera_del_arco_bajo(q) or q.y < ZONA_ABSIDE.end.y - 10.0:
		return "abside"
	return "nave"

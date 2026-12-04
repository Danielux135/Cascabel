extends RefCounted

## LA CÁMARA DE JUEGO EN LA MESA GRANDE. La comparten las dos escenas de la mesa
## grande (`cripta_grande.gd` y `prueba_grande.gd`), que heredan de sitios
## distintos y no tienen otra forma de compartir código.
##
## La cámara de siempre (SEGUIMIENTO, `cripta_3d.gd:_seguimiento`) solo sabe de
## la NAVE: con la bola en el ÁBSIDE se quedaba en su toma de arriba y la sala
## nueva salía aplastada en el 13 % de arriba de la pantalla. Aquí se le añade
## una TERCERA toma, la del ÁBSIDE, y un número `alta` (0 = la de siempre, 1 = la
## del ábside) que sigue a la bola. La toma que se usa es la de siempre mezclada
## con la del ábside según `alta`: el paso de una planta a otra es un travelling,
## con el mismo campo de visión, y con `alta` = 0 la cámara es EXACTAMENTE la de
## siempre (no se toca ni un número).
##
## No guarda nada de la escena: solo su `alta` y hacia dónde va. Cada escena
## tiene el suyo (`var _camara_grande := CamaraGrande.new()`).

const Escena := preload("res://cripta3d/cripta_3d.gd")
const MesaGrande := preload("res://cripta3d/grande/mesa_grande.gd")
const MundoCripta := preload("res://cripta3d/mundo_cripta.gd")

## LA TOMA DEL ÁBSIDE. Es la de abajo de siempre (la de las palas, t = 1)
## llevada al ábside y con el ojo DELANTE de la viga de la campana (z = 7,42):
## detrás, la cadena derecha de la viga (x = 2,44, de y = 1,95 a 6,22) caía en
## mitad de la pantalla, a medio metro del ojo. Delante, la viga, la campana y
## sus cadenas quedan a la espalda de la cámara. Cuentas a 16:9 (toma.py de la
## tanda): las palas del ábside caen entre el 75 y el 81 % del alto (las de la
## nave, con la toma de siempre, entre el 69 y el 84 %), la cumbre del arco nuevo
## al 24 % y la cumbre del arco viejo al 91 %.
const OJO_ABSIDE := Vector3(2.0, 4.4, 7.3)
const MIRA_ABSIDE := Vector3(2.0, 0.0, 3.6)

## Qué parte de la toma del ábside pide la bola según su altura en la mesa (px,
## y hacia abajo): toda por encima de Y_ARRIBA (las palas del ábside están en
## y = 500), nada por debajo de Y_ABAJO. Entre las dos, a partes: así, al caer
## entre las palas por el lomo del arco viejo hacia un sumidero, o al subir por
## el CAMPANARIO o la ESCALINATA, la cámara va acompañando a la bola.
const Y_ARRIBA := 530.0
const Y_ABAJO := 660.0
## Lo deprisa que va `alta` hacia lo que pide la bola (por segundo). Subiendo,
## como la de siempre: una bola que sube rápido se escaparía por arriba.
const RAPIDEZ_SUBE := 5.0
const RAPIDEZ_BAJA := 3.0
## Por debajo de esto `alta` es cero de verdad: la toma de siempre, sin mezcla.
const CERO := 0.002
## Lo que se adelanta `alta` de cada vez cuando la bola se sale de plano por arriba.
const PASO_EN_PLANO := 0.005

## 0 = la toma de siempre; 1 = la del ábside.
var alta := 0.0
## Lo que pide la bola ahora mismo.
var objetivo := 0.0

## Cada fotograma, ANTES de `super._process`: mueve `alta` hacia lo que pide la
## bola en peligro (la más baja de las vivas, como la cámara de siempre).
func avanzar(escena: Escena, delta: float) -> void:
	var mesa := escena.mesa as MesaGrande
	if mesa == null or escena.mundo == null:
		return
	var b := mesa.bola_en_peligro()
	if not b.viva:
		return
	var pide := pedido(mesa, b)
	if pide >= 0.0:
		objetivo = pide
	var rapidez := RAPIDEZ_SUBE if objetivo > alta else RAPIDEZ_BAJA
	alta = lerpf(alta, objetivo, 1.0 - exp(-rapidez * delta))
	if objetivo <= 0.0 and alta < CERO:
		alta = 0.0
	# LA BOLA NO SALE DE PLANO. La de siempre se echa atrás hasta su toma de
	# arriba (t = 0) para no perder la bola por arriba; si ni con esa cabe (la
	# bola ya está en el ábside y `alta` aún no ha llegado), se adelanta aquí lo
	# que haga falta en este mismo fotograma.
	# A pasos FINOS: con pasos de 0,05 el empujón se pasaba de largo, el fotograma
	# siguiente no hacía falta, y al otro otra vez: en cada saque por el CAMPANARIO
	# el ojo iba a tirones (0,17 → 0,42 → 0,27 → 0,37 u por fotograma, 1.312 u/s²
	# medidos; verif_vis/r1.log y r2.log, líneas SALTO).
	var p3 := escena.mundo.posicion_bola(b)
	while alta < 1.0 and not escena._bola_en_plano(p3, 0.0):
		alta = minf(alta + PASO_EN_PLANO, 1.0)

## Lo que pide una bola: 0 la toma de siempre, 1 la del ábside, −1 «lo de
## antes» (fuera de la mesa, en el carril de fuera de las bandas).
func pedido(mesa: MesaGrande, b: Bola) -> float:
	if b.rampa >= 0 and b.rampa < mesa.rampas.size():
		# En un raíl que sube al ábside o es suyo (CAMPANARIO, ESCALINATA,
		# ALTAR), por la altura; en uno de la nave o en un sumidero, la de siempre.
		var r := mesa.rampas[b.rampa]
		if r.puntos.size() >= 2 and (mesa.zona_de(r.puntos[0]) == "abside"
				or mesa.zona_de(r.puntos[r.puntos.size() - 1]) == "abside"):
			# UNA ESCALINATA FALLADA NO SUBE A NINGÚN SITIO. La bola que no va a
			# coronar vuelve a la pala de la nave en un cuarto de segundo, y con
			# la cámara a medio camino del ábside llegaba fuera de la vista de
			# quien tiene que darle. Si el raíl nace en la nave y la bola no
			# lleva velocidad para coronarlo (la cuenta es la del motor), la
			# cámara se queda abajo. Si aun así la bola se saliera de plano por
			# arriba, la red de `avanzar` adelanta `alta` lo justo.
			if mesa.zona_de(r.puntos[0]) == "nave" and not _corona(b, r):
				return 0.0
			return por_altura(b.pos.y)
		return 0.0
	match mesa.zona_de(b.pos):
		"abside":
			return por_altura(b.pos.y)
		"nave":
			return 0.0
	return -1.0

## ¿Va a coronar el raíl la bola que lo sube? La que ya viene de vuelta, no.
func _corona(b: Bola, r: Rampa) -> bool:
	if b.rampa_sentido != b.rampa_subida:
		return false
	return r.corona(b.rampa_velocidad, b.rampa_subida)

func por_altura(y: float) -> float:
	return clampf((Y_ABAJO - y) / (Y_ABAJO - Y_ARRIBA), 0.0, 1.0)

## La toma de seguimiento: la de siempre (`toma`, lo que devuelve el
## `_seguimiento` de la escena madre) mezclada con la del ábside. Con la misma
## desviación hacia el lado de la bola que la de siempre.
func toma(escena: Escena, de_siempre: Array) -> Array:
	if alta <= 0.0:
		return de_siempre
	var ojo := OJO_ABSIDE
	var mira := MIRA_ABSIDE
	ojo.x += escena._cam_x * 0.10
	mira.x += escena._cam_x * 0.22
	# Suave al salir y al llegar.
	var k := alta * alta * (3.0 - 2.0 * alta)
	return [(de_siempre[0] as Vector3).lerp(ojo, k), (de_siempre[1] as Vector3).lerp(mira, k)]

# ------------------------------------------------------------ la vista fija del ábside

## LA VISTA «ÁBSIDE» de la tecla C, detrás de CRIATURA: la sala de arriba entera,
## quieta, para mirarla. También con el ojo delante de la viga de la campana, y
## más alto que la de juego para que entren los dos rincones de los sumideros.
## Cuentas a 16:9: la cumbre del arco nuevo al 16 % del alto, las palas del ábside
## al 65-69 %, los rincones al 88 %, y la viga por debajo del borde (119 %).
const VISTA_ABSIDE := "ÁBSIDE"
const OJO_VISTA_ABSIDE := Vector3(2.0, 5.6, 7.3)
const MIRA_VISTA_ABSIDE := Vector3(2.0, 0.0, 4.1)
const FOV_VISTA_ABSIDE := 48.0

## La tecla C: SEGUIMIENTO → … → CRIATURA → ÁBSIDE → SEGUIMIENTO. `VISTAS` es
## una constante de la escena madre y no se puede alargar, así que la vista del
## ábside va aparte, en `fija`. Devuelve si se ha quedado con la tecla (si no, que
## la escena haga lo de siempre).
var fija := false

func tecla_camara(escena: Escena) -> bool:
	if fija:
		# Vuelve a SEGUIMIENTO por el camino de siempre (de la última a la primera),
		# también si se arrancó con `--vista=abside` desde otra.
		fija = false
		escena.vista = Escena.VISTAS.size() - 1
		return false
	if escena.vista == Escena.VISTAS.size() - 1:
		fija = true
		_recien = true
		escena._cal_reintento = 6.0
		escena._refrescar_marcador()
		return true
	return false

## Detrás de `super._process` de la escena: si está puesta la vista del ábside,
## vuelve a colocar la cámara (y su reflejo, y dónde cae la bola para el aviso),
## que es lo que la escena madre hace al final de su `_process`. Ni cargando (el
## cuadradito de la carga ya está delante de la cámara de la madre) ni con la
## cámara libre o las tomas de las capturas, que mandan sobre cualquier vista.
func colocar_vista_fija(escena: Escena) -> void:
	if not fija or escena._cargando or escena._camara_libre or not escena._tomas.is_empty():
		return
	var fov := escena._fov_ventana(FOV_VISTA_ABSIDE)
	var pos := OJO_VISTA_ABSIDE
	var mira := MIRA_VISTA_ABSIDE
	escena.camara.fov = fov
	escena.camara.look_at_from_position(pos, mira, Vector3.UP)
	if escena.marcador != null:
		escena.marcador.bola_pantalla = Vector2(-1.0, -1.0)
		var b := escena.mesa.bola_en_peligro()
		var p3 := escena.mundo.posicion_bola(b)
		if b.viva and not escena.camara.is_position_behind(p3):
			escena.marcador.bola_pantalla = escena.camara.unproject_position(p3) \
				/ Vector2(escena.vp.size) * escena.marcador.size
	# Una vista de mirar: el reflejo lleva también lo menudo, como las de cerca.
	escena.camara_reflejo.cull_mask = 1 | MundoCripta.CAPA_A_SU_SOMBRA \
		| MundoCripta.CAPA_DETALLE
	escena.camara_reflejo.fov = fov
	escena.camara_reflejo.look_at_from_position(
		Vector3(pos.x, -pos.y, pos.z), Vector3(mira.x, -mira.y, mira.z), Vector3.UP)

## Detrás de `super._refrescar_marcador`: el nombre de la vista. La madre acaba de
## decirle al marcador el nombre de la suya (CRIATURA), y el marcador, al cambiar
## de nombre, vuelve a enseñarlo desde cero: cada fotograma, para siempre. Así que
## se le pone el nombre a mano y se le devuelve el reloj que tenía (`t_antes`,
## leído ANTES de `super`), salvo justo al pulsar C, que sí tiene que enseñarse.
var _recien := false

func nombre_de_vista(escena: Escena, t_antes: float) -> void:
	if not fija or escena.marcador == null:
		return
	escena.marcador._vista = VISTA_ABSIDE
	if not _recien:
		escena.marcador._vista_t = t_antes
	_recien = false

extends "res://cripta3d/grande/mundo/atrezzo.gd"

## UNA NOCHE · MÓDULO «atrezzo». Es el de la mesa grande con un solo cambio: con
## `[sala] disco = true` (lo de serie) el resplandor dorado del suelo, bajo la
## campana grande, no se enciende nunca. Se ha mudado delante de las palas: es la
## campana del suelo (`mundo/disco.gd`). Con `disco = false`, como el 7-dic.

##
## Y con `[sala] campana_grande` (solo cambia lo que se ve; la campana sigue
## llevando su cuenta por dentro, como siempre):
##   2  ENTERA, como siempre (lo de serie): no se toca nada.
##   1  APAGADA: en su sitio, pero QUIETA (a plomo, sin ladearse ni temblar ni
##      voltear), con las cenefas sin luz, el bronce oscuro y mate y sin su
##      templado, y sin lo que echa al tocar (la onda dorada del suelo, el polvo y
##      el destello). Tampoco sale de ella el oro que corre a la vela.
##   0  FUERA: no se ve ni la campana ni lo que cuelga con ella (el yugo, el
##      badajo, las cenefas y el forro de la boca), ni lo que echa al tocar. LA
##      VIGA, sus hierros y sus dos cadenas SE QUEDAN: de ella cuelgan los
##      tirantes del tobogán y del puentecillo (`cripta3d/mundo/atrezzo.gd`, regla
##      8), y sin ella quedarían colgando de la nada.
## Lo que no es de la campana no cambia: los fuegos de la sala se siguen avivando
## al tocar (sin la ola del tañido, el aro dorado que cruza el campo: ese sale de
## la campana y con 1 y con 0 no sale), y los cirios de las albardillas siguen la
## carga.

const ENTERA := 2
const APAGADA := 1
const FUERA := 0
## LA CAMPANA APAGADA: el bronce, por cuánto se multiplica su color (más oscuro),
## y su metal y su rugosidad (mate: nada de reflejos que llamen).
const TINTE_APAGADA := Color(0.32, 0.30, 0.28)
const METAL_APAGADA := 0.35
const RUGOSIDAD_APAGADA := 0.95

var _nivel := ENTERA
## El tinte del bronce de la biblioteca, para volver a él.
var _tinte_bronce: Variant = null

func actualizar(delta: float) -> void:
	_nivel = _nivel_pedido()
	super.actualizar(delta)
	if _resplandor != null and (_manda_el_disco() or _nivel != ENTERA):
		_f_resplandor = 0.0
		_resplandor.visible = false
	_aplicar_nivel()

## Lo que dice `[sala] campana_grande` (sin números o sin la clave, 2), de 0 a 2.
func _nivel_pedido() -> int:
	if _mundo == null or not _mundo.has_method("numero"):
		return ENTERA
	return clampi(int(round(float(_mundo.call("numero", "sala", "campana_grande", float(ENTERA))))), FUERA, ENTERA)

## Lo que se ve de la campana según el nivel. Se llama cada cuadro, después del
## atrezzo de siempre (que la mueve y la enciende): aquí se deshace lo que no toca.
func _aplicar_nivel() -> void:
	if _campana == null:
		return
	# FUERA: el nodo que voltea (yugo, campana, cenefas, badajo, forro) se esconde
	# entero. El de siempre nunca toca su `visible`, solo el de sus hijos.
	_campana.visible = _nivel != FUERA
	if _bronce != null:
		if _tinte_bronce == null:
			_tinte_bronce = _bronce.get_shader_parameter("tinte")
		if _nivel == APAGADA:
			_bronce.set_shader_parameter("tinte", TINTE_APAGADA)
			_bronce.set_shader_parameter("metal", METAL_APAGADA)
			_bronce.set_shader_parameter("rugosidad", RUGOSIDAD_APAGADA)
			_bronce.set_shader_parameter("emision", 0.0)
		elif _tinte_bronce != null:
			# El metal, la rugosidad y la emisión los pone el de siempre cada cuadro.
			_bronce.set_shader_parameter("tinte", _tinte_bronce)
	if _nivel == APAGADA:
		_campana.rotation.z = 0.0
		_campana.position.x = 0.0
		_badajo.rotation.z = 0.0
		for sm in _brasas_campana:
			sm.set_shader_parameter("energia", 0.0)
			sm.set_shader_parameter("calor", 0.0)
		# Desde arriba o mirando al ábside, el de siempre esconde la campana y deja
		# las cenefas solo si dicen algo (armada, cargando o tocando). Apagadas no
		# dicen nada: serían tres aros oscuros flotando sin campana.
		if _desde_arriba:
			for cen in _cenefas:
				cen.visible = false

## El badajo da en el labio: la onda dorada, el polvo y el destello, solo con la
## campana entera. Lo demás (los fuegos que se avivan, el latido) es de la sala.
func _golpe_badajo(fuerza: float) -> void:
	if _nivel == ENTERA:
		super._golpe_badajo(fuerza)
		return
	if fuerza < 1.2:
		return
	_aviva = maxf(_aviva, 0.6)
	for luz in _luces:
		_mundo.avivar(luz, 0.18)
	_avivar_campo(0.3)
	_mundo.latir(0.25)

## Si la campana grande luce (entera): el candelero solo saca de ella el oro que
## corre a la vela si es así.
func campana_luce() -> bool:
	return _nivel == ENTERA

## El nivel que se está enseñando (para las comprobaciones).
func nivel_campana() -> int:
	return _nivel

func _manda_el_disco() -> bool:
	if not _mundo.has_method("interruptor"):
		return false
	return bool(_mundo.call("interruptor", "sala", "disco", true))

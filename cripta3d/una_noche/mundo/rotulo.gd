extends RefCounted

## UNA NOCHE · MÓDULO «rotulo» · LA PALABRA «CAMPANA» GRABADA EN EL SUELO.
##
## Con `[sala] rotulo_campana = true`, la palabra CAMPANA junto a cada disco
## (`mundo/disco.gd`), como si estuviera grabada en la piedra: letra de
## inscripción, en versales y espaciada, oscura como el fondo de un surco, con la
## luz de la sala (se oscurece con ella). En la nave va DEBAJO del disco, entre
## las puntas de las palas (encima está la rosa del suelo); en el ábside, ENCIMA
## del suyo (debajo pasa la escalinata). No tapa el disco ni las palas: va a ras
## de suelo, por debajo del disco, y las palas pasan por encima.
##
## Con `false` (lo de serie) no se ve nada ni se crea nada (ni letreros ni letra).
## Es solo dibujo: nada choca con él. Sin noche, o con `[sala] disco = false`,
## tampoco se ve.
##
## LO QUE SE LE PREGUNTA: `visibles()` (cuántos rótulos se ven) y `contar()`.

const Nucleo := preload("res://cripta3d/mundo_cripta.gd")

const TEXTO := "CAMPANA"
## ---- LOS NÚMEROS DE TACTO (se preguntarán) ----
## Dónde va el centro de la palabra (px de mesa) y lo alto de sus letras (px de
## mesa). El disco de la nave tiene el centro en (200, 1128) y 66 de radio; con
## y = 1214 las puntas de las palas, en reposo, tapaban la C y la última A (visto
## en captura): va más abajo, entre las puntas y la raya dorada del fondo. El del
## ábside, (188, 456) y 38 de radio.
const CENTRO_NAVE := Vector2(200.0, 1239.0)
const ALTO_NAVE := 9.0
const CENTRO_ABSIDE := Vector2(188.0, 401.0)
const ALTO_ABSIDE := 8.0
## Sobre el suelo: por debajo del disco (que va a 0,015), para no pelearse con él.
const ALTO_SUELO := 0.011
## El color: el fondo de un surco en la piedra, algo transparente para que se vea
## la piedra a través.
const COLOR := Color(0.045, 0.032, 0.024, 0.82)
## La letra: inscripción (como el número del repique), y el aire entre letras, en
## fracción del cuerpo.
const LETRA := ["Palatino Linotype", "Cambria", "Georgia"]
const CUERPO := 96
const AIRE := 0.22
## Lo alto de una mayúscula en fracción del cuerpo (Palatino, Cambria y Georgia
## andan por 0,68-0,70).
const MAYUSCULA := 0.69

var _mundo: Nucleo
var _nave: Label3D
var _abside: Label3D
var _mios: Array[Label3D] = []
var _encendido := false

## Los letreros (y su letra) no se crean al montar, sino la primera vez que hacen
## falta: de serie no hay ni nodos ni fuente cargada. Así se puede encender igual
## al releer `numeros.cfg` con el juego abierto.
func montar(mundo: Node3D) -> void:
	_mundo = mundo as Nucleo
	actualizar(0.0)

func _crear_letreros() -> void:
	if not _mios.is_empty():
		return
	var letra := FontVariation.new()
	var sistema := SystemFont.new()
	sistema.font_names = PackedStringArray(LETRA)
	sistema.font_weight = 600
	letra.base_font = sistema
	letra.spacing_glyph = int(round(CUERPO * AIRE))
	_nave = _letrero("RotuloNave", CENTRO_NAVE, ALTO_NAVE, letra)
	_abside = _letrero("RotuloAbside", CENTRO_ABSIDE, ALTO_ABSIDE, letra)

func _letrero(nombre: String, centro: Vector2, alto: float, letra: Font) -> Label3D:
	var l := Label3D.new()
	l.name = nombre
	l.text = TEXTO
	l.font = letra
	l.font_size = CUERPO
	l.outline_size = 0
	l.modulate = COLOR
	l.pixel_size = alto * Nucleo.E / (float(CUERPO) * MAYUSCULA)
	l.billboard = BaseMaterial3D.BILLBOARD_DISABLED
	l.shaded = true
	l.double_sided = false
	l.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	l.layers = Nucleo.CAPA_SIN_REFLEJO
	# Tumbada en el suelo, leyéndose desde las palas: lo de arriba de la letra mira
	# hacia el fondo de la mesa (z menor) y la cara, hacia arriba.
	l.rotation = Vector3(-PI * 0.5, 0.0, 0.0)
	l.position = Vector3(centro.x * Nucleo.E, _mundo.altura_en(centro) + ALTO_SUELO, centro.y * Nucleo.E)
	l.visible = false
	_mundo.add_child(l)
	_mios.append(l)
	return l

## Va junto al disco: sin disco (`[sala] disco = false`), tampoco hay rótulo.
func _interruptor() -> bool:
	if not _mundo.has_method("interruptor"):
		return false
	return bool(_mundo.call("interruptor", "sala", "rotulo_campana", false)) \
		and bool(_mundo.call("interruptor", "sala", "disco", true))

func actualizar(_delta: float) -> void:
	if _mundo == null:
		return
	var si := _mundo.get("noche") != null and _interruptor()
	if si == _encendido:
		return
	_encendido = si
	if si:
		_crear_letreros()
	for l in _mios:
		l.visible = si

## Cuántos letreros hay creados (0 de serie; 2 desde que se encendió una vez).
func creados() -> int:
	return _mios.size()

## Cuántos rótulos se ven (0 o 2).
func visibles() -> int:
	var n := 0
	for l in _mios:
		if is_instance_valid(l) and l.visible:
			n += 1
	return n

func contar() -> Dictionary:
	var n := visibles()
	return {"mallas": n, "llamadas": n}

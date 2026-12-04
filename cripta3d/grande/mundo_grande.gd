extends "res://cripta3d/mundo_cripta.gd"

## EL MUNDO DE LA MESA GRANDE. Es el de la cripta de siempre con dos cosas:
##
##   1. Un módulo de `res://cripta3d/grande/mundo/` con el MISMO nombre que uno
##      de siempre lo sustituye (ahí se pone solo lo que la mesa grande rompe).
##   2. Los módulos de `EXTRA` se montan después de los de siempre y se avanzan
##      cada cuadro: es donde va lo que la mesa de siempre no tiene (el suelo de
##      la planta de arriba, sus luces, las bocas de sus túneles).
##
## El contrato de un módulo es el de siempre: `montar(mundo)`, `actualizar(delta)`
## y, si quiere, `calidad(n)`.

const RUTA_GRANDE := "res://cripta3d/grande/mundo/%s.gd"
## Los módulos que solo existen en la mesa grande, en orden de montaje.
const EXTRA: Array[String] = ["abside"]

func _cargar_modulo(nombre: String, ruta: String = "") -> void:
	if ruta == "" and ResourceLoader.exists(RUTA_GRANDE % nombre):
		ruta = RUTA_GRANDE % nombre
	super._cargar_modulo(nombre, ruta)

func montar(la_mesa: MesaCripta) -> void:
	super.montar(la_mesa)
	for nombre in EXTRA:
		_cargar_modulo(nombre)

func actualizar(delta: float) -> void:
	super.actualizar(delta)
	for nombre in EXTRA:
		var m: Object = modulos.get(nombre)
		if m != null and m.has_method("actualizar"):
			m.call("actualizar", delta)

func poner_calidad(n: int) -> void:
	super.poner_calidad(n)
	for nombre in EXTRA:
		var m: Object = modulos.get(nombre)
		if m != null and m.has_method("calidad"):
			m.call("calidad", calidad)

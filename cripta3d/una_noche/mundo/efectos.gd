extends "res://cripta3d/mundo/efectos.gd"

## UNA NOCHE · MÓDULO «efectos». Es el de siempre con un solo cambio: con
## `[sala] campana_grande` en 1 (apagada) o 0 (fuera) no sale el TAÑIDO, el aro
## dorado que nace en la vertical de la campana grande y cruza el campo al tocar
## (sin campana que lo eche, o con ella quieta y a oscuras, no tiene de dónde
## salir). Lo demás del toque (la onda pequeña y las chispas donde se toca, el
## latido y la sacudida) sigue igual. Con 2, lo de serie, no cambia nada.

func tanido(punto: Vector2 = CAMPANA_PX) -> void:
	if _mundo != null and _mundo.has_method("numero") \
			and int(round(float(_mundo.call("numero", "sala", "campana_grande", 2.0)))) < 2:
		return
	super.tanido(punto)

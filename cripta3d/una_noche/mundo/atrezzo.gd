extends "res://cripta3d/grande/mundo/atrezzo.gd"

## UNA NOCHE · MÓDULO «atrezzo». Es el de la mesa grande con un solo cambio: con
## `[sala] disco = true` (lo de serie) el resplandor dorado del suelo, bajo la
## campana grande, no se enciende nunca. Se ha mudado delante de las palas: es la
## campana del suelo (`mundo/disco.gd`). Con `disco = false`, como el 7-dic.

func actualizar(delta: float) -> void:
	super.actualizar(delta)
	if _resplandor != null and _manda_el_disco():
		_f_resplandor = 0.0
		_resplandor.visible = false

func _manda_el_disco() -> bool:
	if not _mundo.has_method("interruptor"):
		return false
	return bool(_mundo.call("interruptor", "sala", "disco", true))

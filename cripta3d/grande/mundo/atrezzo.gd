extends "res://cripta3d/mundo/atrezzo.gd"

## MESA GRANDE · MÓDULO «atrezzo» · LA CAMPANA SE APARTA CUANDO SE MIRA ARRIBA.
##
## Es el atrezzo de siempre con un solo cambio. La campana mayor y su viga
## cuelgan sobre el arco de la mesa de siempre (viga en z = 7,42, a 1,95 de alto;
## su sitio está atado a los tirantes de «railes» y no se mueve). En la mesa
## grande ese arco es el murete entre plantas, y desde cualquier cámara que mire
## al ÁBSIDE por encima de la nave la viga cae justo delante de sus palas: en la
## toma de prueba (ojo 2, 4,2, 9,6 mirando a 2, 0, 4,9) las tapaba enteras.
##
## El atrezzo de siempre ya sabe esconder la campana, la viga y lo colgado sin
## perder lo que cuenta la campana: desde la cenital deja solo las tres cenefas
## (`_desvanecer`). Aquí se hace lo mismo también cuando la cámara MIRA AL ÁBSIDE:
## cuando el centro de la imagen cae en el suelo por encima de `Z_ABSIDE_ESCONDE`.
## Con un margen para que no parpadee si la cámara se queda en el borde.

## Dónde cae en el suelo el centro de la imagen (z en unidades 3D) para que la
## campana se aparte, y para que vuelva.
const Z_ABSIDE_ESCONDE := 6.3
const Z_ABSIDE_VUELVE := 6.7

var _mirando_abside := false

## LAS VELAS DEL ÁBSIDE: racimos de velas sobre su charco de cera, en lo alto de
## las albardillas de la sala nueva, a los lados de sus palas (la albardilla va de
## la banda hacia fuera 52 px: aquí, a 22-26 px de la banda, la bola no llega).
## Sin luz propia, como todas las velas (regla 5 de la cabecera: las luces
## están contadas); entran en los mismos MultiMesh de velas y llamas, así que
## no suman llamadas de dibujo. La derecha va más lejos de la banda: por encima
## de esa albardilla sube el CAMPANARIO (x ≈ 3,84-3,91).
## (x, z del sitio en unidades 3D; cuántas velas; radio del corro)
const VELAS_ABSIDE: Array[Vector4] = [
	Vector4(-0.04, 4.35, 4.0, 0.05),
	Vector4(-0.06, 5.45, 3.0, 0.045),
	Vector4(4.19, 5.05, 3.0, 0.045),
]

func _montar_faroles() -> void:
	super._montar_faroles()
	for v in VELAS_ABSIDE:
		var xf := Transform3D(Basis(Vector3.UP, _azar.randf() * TAU), Vector3(v.x, _h_borde, v.y))
		_racimo(xf, int(v.z), v.w)

## Mirando al ábside, las cenefas se quedan solo si la campana está ARMADA o
## TOCANDO. Con la carga a medias eran tres aros oscuros flotando delante del
## murete, justo encima del hueco entre las palas de arriba.
func actualizar(delta: float) -> void:
	super.actualizar(delta)
	if _mirando_abside:
		var dicen := _mesa.descarga_armada or _mesa.descarga_restante > 0.0
		for cen in _cenefas:
			cen.visible = dicen

## EN EL VIAJE DE LA CÁMARA DE JUEGO ENTRE PLANTAS la regla del centro de la
## imagen llega tarde: el centro no baja de z = 6,3 hasta la mitad del viaje, y
## en la primera mitad la campana y su viga cruzan la pantalla justo delante de
## las palas del ábside (medido en una ráfaga jugando sola: en las tres subidas o
## bajadas de 33 s, la campana tapaba el centro de la imagen; capturas
## verif_vis/r1/v0_14, v0_33 y v0_49). Así que con SEGUIMIENTO, en cuanto la
## cámara empieza a subir (`alta` de `camara_grande.gd`) la campana se aparta, y
## no vuelve hasta que la cámara ha bajado del todo (allí la campana queda fuera
## de plano por arriba, y no se la ve volver).
const ALTA_ESCONDE := 0.03
const ALTA_VUELVE := 0.005
var _escena: Object = null
var _subiendo := false

func _camara_subiendo() -> bool:
	if _escena == null:
		var n: Node = _mundo.get_parent()
		while n != null and n.get("_camara_grande") == null:
			n = n.get_parent()
		_escena = n
		if _escena == null:
			return false
	var cg: Object = _escena.get("_camara_grande")
	if cg == null or cg.get("fija") or _escena.get("vista") != 0 \
			or _escena.get("_camara_libre") or not (_escena.get("_tomas") as Array).is_empty():
		_subiendo = false
		return false
	var alta: float = cg.get("alta")
	_subiendo = alta > (ALTA_VUELVE if _subiendo else ALTA_ESCONDE)
	return _subiendo

func _desvanecer() -> void:
	var cam := _mundo.get_viewport().get_camera_3d()
	var arriba := cam != null and cam.global_transform.basis.z.y > 0.9
	if not arriba and _camara_subiendo():
		_mirando_abside = true
		arriba = true
	elif cam != null and not arriba:
		var hacia := -cam.global_transform.basis.z
		if hacia.y < -0.05:
			var o := cam.global_position
			var z_suelo := o.z + hacia.z * (o.y / -hacia.y)
			if _mirando_abside:
				_mirando_abside = z_suelo < Z_ABSIDE_VUELVE
			else:
				_mirando_abside = z_suelo < Z_ABSIDE_ESCONDE
		else:
			_mirando_abside = false
	arriba = arriba or _mirando_abside
	if arriba == _desde_arriba:
		return
	_desde_arriba = arriba
	for gi in _piezas_campana:
		if is_instance_valid(gi):
			gi.visible = not arriba
	for gi in _colgado:
		if is_instance_valid(gi):
			gi.visible = not arriba
	if _mm_chicas != null and _llama_colgada >= 0 and _llama_colgada < _mm_chicas.instance_count:
		var c := _mm_chicas.get_instance_custom_data(_llama_colgada)
		_mm_chicas.set_instance_custom_data(_llama_colgada, Color(c.r, c.g, 1.0 if arriba else 0.0, 0.0))
	if _mm_velas_0 != null and _vela_colgada >= 0 and _vela_colgada < _mm_velas_0.instance_count:
		var xf := _xf_vela_colgada
		if arriba:
			xf = Transform3D(Basis.from_scale(Vector3.ONE * 0.0001), xf.origin)
		_mm_velas_0.set_instance_transform(_vela_colgada, xf)

extends "res://cripta3d/mundo/suelo.gd"

## MESA GRANDE · MÓDULO «suelo» · LAS LOSAS, HASTA EL ÁBSIDE.
##
## Es el suelo de siempre (`cripta3d/mundo/suelo.gd`) con el rectángulo
## estirado hacia arriba: el de siempre va de y = 548 a 1300 y deja sin suelo la
## sala nueva (EL ÁBSIDE, entre el arco viejo y el nuevo). Aquí empieza 22 px por
## encima de la cumbre del arco NUEVO, igual que el de siempre sobraba 22 px por
## encima de la del viejo: por detrás del arco lo tapa el muro del ábside, que
## «arquitectura» ya pone siguiendo al arco de la mesa.
##
## POR QUÉ EL MISMO SUELO Y NO UNO APARTE PARA LA SALA NUEVA. Las dos plantas
## están a la misma altura (el tablero, y = 0), así que un suelo aparte tendría
## que ir pegado al de la nave en el mismo plano: o se pisan (pelea de
## profundidad) o queda una raya entre los dos. Con UN SOLO suelo no hay junta,
## el reflejo sigue en y = 0 exacto (la regla 2 de la cabecera del de siempre) y
## el sombreador, que dibuja en coordenadas de mundo, sigue el aparejo de la nave
## sin costura. Todo lo del de siempre (mapas, horno, reflejo) sale tal cual.
##
## LO QUE CAMBIA (y solo eso):
##   · `Y_ARRIBA_GRANDE` en vez de `Y_ARRIBA`, en las cuatro funciones que lo usan.
##   · Más hiladas, para que cada trozo siga midiendo ~1,3 u de largo (8 luces
##     por malla, regla 4 del de siempre).
##   · Una zona de USO más (la lista tiene 8 huecos y la nave gasta 7): el centro
##     del ábside, delante de sus palas. Sin ella la sala nueva salía mojada
##     entera, y el agua refleja: parecía otro suelo.
##   · Con más de 4 bumpers el sombreador solo pinta el hollín de 4 (`braseros[4]`).
##     Se dejan los de la NAVE: pintar uno solo de los de arriba cantaba.

## La cumbre del arco nuevo está en y = 140 (mesa_grande.gd: centro 270, radio
## 130). 22 px por encima, como el de siempre (548 = 570 − 22).
const Y_ARRIBA_GRANDE := 118.0
const HILADAS_GRANDE := 9
## La zona de uso del ábside: centro, radios (px) y peso.
const USO_ABSIDE := Vector4(200.0, 430.0, 120.0, 80.0)
const PESO_ABSIDE := 0.6
## Lo que separa una planta de otra: el arco viejo tiene la cumbre en y = 570.
const Y_ENTRE_PLANTAS := 570.0

func montar(mundo: Node3D) -> void:
	_mundo = mundo as Nucleo
	_mat = _material()
	_mundo.mat_suelo = _mat
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--suelo-depura="):
			var depura := Shader.new()
			depura.code = LOSA.code.replace("shader_type spatial;", "shader_type spatial;\n#define SUELO_DEPURA")
			_mat.shader = depura
			_mat.set_shader_parameter("depura", int(arg.get_slice("=", 1)))
	_hornear()
	var ancho := Mesa.ANCHO * Nucleo.E / float(BALDAS)
	var largo := (Y_ABAJO - Y_ARRIBA_GRANDE) * Nucleo.E / float(HILADAS_GRANDE)
	var plano := PlaneMesh.new()
	plano.size = Vector2(ancho, largo)
	for i in BALDAS:
		for j in HILADAS_GRANDE:
			var mi := MeshInstance3D.new()
			mi.mesh = plano
			mi.material_override = _mat
			mi.position = Vector3(ancho * (float(i) + 0.5), 0.0,
				Y_ARRIBA_GRANDE * Nucleo.E + largo * (float(j) + 0.5))
			mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			_mundo.add_child(mi)

func _material() -> ShaderMaterial:
	var m := super._material()
	var rect := Vector4(0.0, Y_ARRIBA_GRANDE * Nucleo.E, Mesa.ANCHO * Nucleo.E,
		(Y_ABAJO - Y_ARRIBA_GRANDE) * Nucleo.E)
	m.set_shader_parameter("rect_mapa", rect)
	_params_horno["rect_mapa"] = rect
	return m

func _hornear() -> void:
	var datos := _datos()
	var alto := Y_ABAJO - Y_ARRIBA_GRANDE
	var tam_a := Vector2i(roundi(Mesa.ANCHO * RES_A), roundi(alto * RES_A))
	var tam_b := Vector2i(roundi(Mesa.ANCHO * RES_B), roundi(alto * RES_B))
	var rect_px := Vector4(0.0, Y_ARRIBA_GRANDE, Mesa.ANCHO, alto)
	_horno_a = _horno(tam_a, MAPAS, datos.merged({"modo": 0, "rect_px": rect_px}))
	_horno_b = _horno(tam_b, MAPAS, datos.merged({"modo": 1, "rect_px": rect_px}))

func _hornear_atlas(a: Texture2D, b: Texture2D) -> void:
	var alto_a := roundi((Y_ABAJO - Y_ARRIBA_GRANDE) * RES_A)
	var alto_b := roundi((Y_ABAJO - Y_ARRIBA_GRANDE) * RES_B)
	var rect: Vector4 = _params_horno["rect_mapa"]
	var tamanos: Array[Vector2i] = [
		Vector2i(roundi(Mesa.ANCHO * RES_A) * REGIONES_FINO, alto_a),
		Vector2i(roundi(Mesa.ANCHO * RES_B) * REGIONES_BASTO, alto_b),
		Vector2i(PX_ROSA * 2, PX_ROSA),
	]
	var emblema: Vector3 = _params_horno["emblema"]
	var rects: Array[Vector4] = [rect, rect, _rect_rosa(emblema)]
	var regiones: Array[int] = [REGIONES_FINO, REGIONES_BASTO, 2]
	for i in ATLAS.size():
		var p := _params_horno.merged({"atlas": i, "regiones": regiones[i], "rect": rects[i],
			"mapa_a": a, "mapa_b": b})
		var vp := _horno(tamanos[i], HORNO, p)
		vp.transparent_bg = true
		_atlas.append(vp)
		_mat.set_shader_parameter(ATLAS[i], vp.get_texture())

func _datos() -> Dictionary:
	var d := super._datos()
	# La zona de uso del ábside, en el hueco que queda.
	var n: int = d["n_zonas"]
	if n < 8:
		var zonas: PackedVector4Array = d["zonas"]
		var pesos: PackedVector4Array = d["zonas_peso"]
		zonas[n] = USO_ABSIDE
		pesos[n] = Vector4(PESO_ABSIDE, 0.0, 0.0, 0.0)
		d["zonas"] = zonas
		d["zonas_peso"] = pesos
		d["n_zonas"] = n + 1
	# El hollín de los braseros: si no caben todos, solo los de la nave.
	var mesa := _mundo.mesa
	if mesa.bumpers.size() > 4:
		var braseros := PackedVector4Array()
		for b in mesa.bumpers:
			if b.y > Y_ENTRE_PLANTAS and braseros.size() < 4:
				braseros.append(Vector4(b.x, b.y, mesa.p.bumper_radio, 30.0))
		d["n_braseros"] = braseros.size()
		d["braseros"] = _llenar(braseros, 4)
	return d

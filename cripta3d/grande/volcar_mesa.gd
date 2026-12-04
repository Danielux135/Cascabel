extends SceneTree

## Vuelca la geometría de una mesa a un JSON, para dibujarla en plano
## (`cripta3d/grande/plano.py`). No juega: construye la mesa y la describe.
##
##     python cripta3d/herramientas/godot3d.py guion res://cripta3d/grande/volcar_mesa.gd --tiempo 60 --lineas 10 -- --salida=C:/ruta/mesa.json
##     ... -- --mesa=res://cripta3d/mesa_cripta.gd --salida=...
##
## Coordenadas en px de mesa, Y hacia abajo. Cada colisionador va con su tipo y su
## máscara de capas (`capas`: 511 = todas; `bit(0)` = 2 tablero; `bit(1)` = 4 alta).

const MESA_POR_DEFECTO := "res://cripta3d/grande/mesa_grande.gd"
const TIPOS := ["pared", "bumper", "slingshot", "poste", "puerta", "flipper", "target"]

func _init() -> void:
	var ruta := MESA_POR_DEFECTO
	var salida := ""
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--mesa="):
			ruta = arg.trim_prefix("--mesa=")
		elif arg.begins_with("--salida="):
			salida = arg.trim_prefix("--salida=")
	var guion := load(ruta) as GDScript
	if guion == null or salida == "":
		print("uso: -- --salida=<ruta.json> [--mesa=res://...]")
		quit()
		return
	var mesa: Mesa = guion.new()
	var datos := {"mesa": ruta, "ancho": Mesa.ANCHO, "alto": Mesa.ALTO,
		"todas": Colisionador.TODAS, "bit_tablero": Colisionador.bit(Mesa.CAPA_TABLERO),
		"bit_alta": Colisionador.bit(Mesa.CAPA_ALTA)}
	var col: Array = []
	for c in mesa.colisionadores:
		col.append({"tipo": TIPOS[c.tipo], "a": _xy(c.a), "b": _xy(c.b), "radio": c.radio,
			"capas": c.capas, "banco": c.banco})
	datos["colisionadores"] = col
	var palas: Array = []
	var lados: Array = mesa.get("lado_pala") if "lado_pala" in mesa else []
	for i in mesa.flippers.size():
		var f: Flipper = mesa.flippers[i]
		var punta := f.eje + Vector2.from_angle(f.angulo_reposo) * f.longitud
		var punta_activa := f.eje + Vector2.from_angle(f.angulo_activo) * f.longitud
		palas.append({"eje": _xy(f.eje), "punta": _xy(punta), "punta_activa": _xy(punta_activa),
			"radio": f.radio, "longitud": f.longitud, "capas": f.capas,
			"lado": int(lados[i]) if i < lados.size() else 0})
	datos["palas"] = palas
	var tornos: Array = []
	for g in mesa.giradores:
		tornos.append(_xy(g))
	datos["tornos"] = tornos
	var platillos: Array = []
	for pl in mesa.platillos:
		platillos.append({"centro": _xy(pl.centro), "radio": pl.radio,
			"direccion": _xy(pl.direccion), "impulso": pl.impulso})
	datos["platillos"] = platillos
	var cubiertas: Array = []
	for pl in mesa.plataformas:
		var poli: Array = []
		var puntos := pl.poligono
		if puntos.size() < 3:
			var r := pl.region
			puntos = PackedVector2Array([r.position, Vector2(r.end.x, r.position.y),
				r.end, Vector2(r.position.x, r.end.y)])
		for q in puntos:
			poli.append(_xy(q))
		cubiertas.append({"nombre": pl.nombre, "capa": pl.capa, "poligono": poli})
	datos["cubiertas"] = cubiertas
	var railes: Array = []
	for i in mesa.rampas.size():
		var r: Rampa = mesa.rampas[i]
		var pts: Array = []
		var paso := 6.0
		var d := 0.0
		while d < r.largo:
			pts.append(_xy(r.punto_en(d)))
			d += paso
		pts.append(_xy(r.punto_en(r.largo)))
		railes.append({"indice": i, "nombre": r.nombre, "puntos": pts,
			"subterranea": r.subterranea, "abierta": r.abierta,
			"velocidad_escape": r.velocidad_escape, "velocidad_minima": r.velocidad_minima,
			"entrada_radio": r.entrada_radio, "capa_entrada": r.capa_entrada,
			"capa_salida": r.capa_salida, "bidireccional": r.bidireccional})
	datos["railes"] = railes
	var rotulos := {}
	for fuente: String in ["ROTULOS", "ROTULOS_GRANDE"]:
		var dic: Variant = guion.get_script_constant_map().get(fuente)
		if dic == null:
			var base := guion.get_base_script()
			while base != null and dic == null:
				dic = base.get_script_constant_map().get(fuente)
				base = base.get_base_script()
		if dic is Dictionary:
			for k in dic:
				rotulos[k] = dic[k]
	datos["rotulos"] = rotulos
	var zonas := {}
	for z: String in ["ZONA_ABSIDE", "ZONA_NAVE"]:
		var v: Variant = guion.get_script_constant_map().get(z)
		if v is Rect2:
			zonas[z] = [v.position.x, v.position.y, v.size.x, v.size.y]
	datos["zonas"] = zonas
	var f := FileAccess.open(salida, FileAccess.WRITE)
	if f == null:
		print("no puedo escribir ", salida)
		quit()
		return
	f.store_string(JSON.stringify(datos, "  "))
	f.close()
	print("volcada %s: %d colisionadores · %d palas · %d raíles · %d cubiertas → %s" % [
		ruta, col.size(), palas.size(), railes.size(), cubiertas.size(), salida])
	quit()

func _xy(v: Vector2) -> Array:
	return [snappedf(v.x, 0.1), snappedf(v.y, 0.1)]

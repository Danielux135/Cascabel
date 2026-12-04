extends Node

## EL BANCO DE LA PANTALLA DE LA PRUEBA. Enseña, uno por uno, cada estado de
## `pantalla_prueba.gd` con los textos de verdad, encima del marcador de verdad
## y de un fondo que imita la mesa, para MIRARLO en vez de deducirlo.
##
##   --capturas=<carpeta>  guarda un PNG de cada estado (y ya no da más vueltas)
##   --fondo=<png>         una captura de CRIPTA de fondo (mejor sin marcador:
##                         `cripta_3d.tscn -- --sin-marcador`). Sin ella, un
##                         fondo dibujado: casi negro, con zonas cálidas y una clara
##   --sin-marcador        sin el marcador de debajo
##
## Se lanza con `godot3d.py escena res://cripta3d/prueba/banco_pantalla.tscn
## --fotogramas 900 -- --capturas=<carpeta> --fondo=<png>`: se cierra solo con
## `--fotogramas`.

const Pantalla := preload("res://cripta3d/prueba/pantalla_prueba.gd")
const Marcador := preload("res://cripta3d/marcador.gd")

## Los fotogramas que se espera en cada estado antes de capturarlo.
const ESPERA := 30
## Los destellos se capturan a media subida.
const ESPERA_DESTELLO := 16

const ESTADOS := [
	"01_inicio", "02_que_jugar", "03_aporrear", "04_descanso", "05_cinta",
	"06_cinta_urgente", "07_noche_saque", "08_noche_cargando", "09_noche_armada",
	"10_noche_sonando", "11_noche_poca", "12_noche_alba", "13_destello_mas",
	"14_destello_menos", "15_destello_hora", "16_destello_alba", "17_fin_noche",
	"18_cartel_largo", "19_cinta_noche", "20_mesa_libre",
]

var pantalla: Control
var marcador: Control
var _capturas := ""
var _fondo := ""
var _sin_marcador := false

func _ready() -> void:
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--capturas="):
			_capturas = arg.trim_prefix("--capturas=")
		elif arg.begins_with("--fondo="):
			_fondo = arg.trim_prefix("--fondo=")
		elif arg == "--sin-marcador":
			_sin_marcador = true
	get_window().content_scale_stretch = Window.CONTENT_SCALE_STRETCH_FRACTIONAL
	get_window().title = "Cascabel 3D · banco de la pantalla de la prueba"
	if _capturas != "":
		DirAccess.make_dir_recursive_absolute(_capturas)

	var capa_fondo := CanvasLayer.new()
	capa_fondo.layer = -1
	add_child(capa_fondo)
	capa_fondo.add_child(_nuevo_fondo())

	var capa := CanvasLayer.new()
	add_child(capa)
	marcador = Marcador.new()
	marcador.visible = not _sin_marcador
	capa.add_child(marcador)
	# Sin el sello ni las teclas del principio: en la prueba se juega después de
	# los carteles, y para entonces se han ido.
	marcador.set("_t", 60.0)
	marcador.set("_jugando_t", 60.0)
	var filas: Array[Dictionary] = [
		{"nombre": "BRASA", "estado": "SUELTA", "color": Color("E07A3C"), "consejo": "", "nivel": 2},
		{"nombre": "CALAVERA", "estado": "SUELTA", "color": Color("D9BF95"), "consejo": "", "nivel": 2},
		{"nombre": "ESPECTRO", "estado": "HUYENDO", "color": Color("9A7BE0"),
			"consejo": "ASÚSTALO A GOLPES · TÁPALE LAS BOCAS", "nivel": 3},
	]
	marcador.call("poner_caza", 1, filas)
	marcador.set("puntos", 98400)
	marcador.set("piloto", false)

	var capa_prueba := CanvasLayer.new()
	capa_prueba.layer = 2
	add_child(capa_prueba)
	pantalla = Pantalla.new()
	capa_prueba.add_child(pantalla)
	_recorrer()

func _nuevo_fondo() -> Control:
	if _fondo != "":
		var img := Image.load_from_file(_fondo)
		if img != null and not img.is_empty():
			var tr := TextureRect.new()
			tr.texture = ImageTexture.create_from_image(img)
			tr.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
			tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
			return tr
		push_warning("banco: no se pudo leer el fondo %s; va el dibujado" % _fondo)
	var c := Control.new()
	c.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	c.draw.connect(func() -> void: _dibujar_fondo(c))
	return c

## Un fondo que imita la mesa: casi negro, una mesa más clara en el centro, dos
## fuegos cálidos a los lados y una zona clara arriba (el rayo de luna).
func _dibujar_fondo(c: Control) -> void:
	var s := c.size
	c.draw_rect(Rect2(Vector2.ZERO, s), Color(0.035, 0.03, 0.045))
	var mesa := PackedVector2Array([Vector2(s.x * 0.36, 0.0), Vector2(s.x * 0.64, 0.0),
		Vector2(s.x * 0.76, s.y), Vector2(s.x * 0.24, s.y)])
	c.draw_colored_polygon(mesa, Color(0.28, 0.22, 0.16))
	for i in 8:
		c.draw_circle(Vector2(s.x * 0.5, s.y * 0.1), 120.0 - 14.0 * i, Color(0.9, 0.85, 0.75, 0.06))
	for lado: float in [0.13, 0.87]:
		for i in 10:
			c.draw_circle(Vector2(s.x * lado, s.y * 0.62), 90.0 - 8.0 * i, Color(1.0, 0.55, 0.2, 0.05))
	c.draw_line(Vector2(s.x * 0.36, s.y * 0.78), Vector2(s.x * 0.46, s.y * 0.83), Color(0.1, 0.08, 0.08), 8.0)
	c.draw_line(Vector2(s.x * 0.64, s.y * 0.78), Vector2(s.x * 0.54, s.y * 0.83), Color(0.1, 0.08, 0.08), 8.0)

func _recorrer() -> void:
	var vuelta := 0
	while true:
		for i in ESTADOS.size():
			var nombre: String = ESTADOS[i]
			_limpiar()
			var espera := _aplicar(nombre)
			for k in espera:
				await get_tree().process_frame
			if _capturas != "" and vuelta == 0:
				var ruta := _capturas.path_join(nombre + ".png")
				var img := get_viewport().get_texture().get_image()
				img.save_png(ruta)
				print("banco: %s (%d×%d)" % [ruta, img.get_width(), img.get_height()])
			elif _capturas == "":
				for k in 90:
					await get_tree().process_frame
			# Un destello no se puede quitar: se espera a que se vaya solo para que
			# no salga en la captura siguiente.
			if nombre.contains("destello"):
				for k in 75:
					await get_tree().process_frame
		if _capturas != "" and vuelta == 0:
			print("banco: hechas %d capturas" % ESTADOS.size())
		vuelta += 1

func _limpiar() -> void:
	pantalla.call("ocultar_cartel")
	pantalla.call("ocultar_cinta")
	pantalla.call("ocultar_noche")
	marcador.set("rotulo_campana", "CAMPANA MAYOR")
	marcador.set("carga", 0.35)
	marcador.set("armada", false)
	marcador.set("tocando", 0.0)

func _noche(vela: float, encendida: bool, saque: bool, hora: int, animas: float, alba: bool,
		repique: float, vale: float, campana: String, carga: float) -> Dictionary:
	return {"vela": vela, "tope": 200.0, "encendida": encendida, "en_saque": saque,
		"hora": hora, "animas": animas, "horas_alba": 4, "alba": alba,
		"repique": repique, "vale": vale, "campana": campana, "carga": carga}

## Pone un estado y devuelve cuántos fotogramas hay que esperar para verlo.
func _aplicar(nombre: String) -> int:
	marcador.set("rotulo_campana", "CAMPANA")
	match nombre:
		"01_inicio":
			pantalla.call("mostrar_cartel", "CASCABEL · CRIPTA · LA PRUEBA",
				PackedStringArray(["¿Quién juega?"]),
				[["D", "DANIEL"], ["F", "FÁTIMA"], ["O", "OTRA PERSONA"]],
				"Para salir del todo: Alt + F4")
		"02_que_jugar":
			pantalla.call("mostrar_cartel", "¿QUÉ JUGAMOS, DANIEL?", PackedStringArray(), [
				["1", "A MI AIRE — 20 minutos. Juega como juegues siempre: el juego apunta solo lo que pasa."],
				["2", "APUNTAR CONTRA APORREAR — 6 tramos de 5 minutos. Para saber si en esta mesa apuntar sirve de algo."],
				["3", "LA NOCHE — el boceto del juego nuevo: una vela, una campana y cuatro horas hasta el alba."],
				["4", "MESA LIBRE — CRIPTA como siempre, con sus criaturas."],
				["ESC", "CAMBIAR DE JUGADOR"]])
		"03_aporrear":
			pantalla.call("mostrar_cartel", "TRAMO 2 DE 6 · APORREAR SIN MIRAR", PackedStringArray([
				"Aparta la vista de la pantalla: mira al techo o cierra los ojos.",
				"Dale a las dos palas sin parar y sin ritmo fijo durante 5 minutos. No intentes acertar.",
				"El juego saca la bola solo. Cuando acabe el tramo sonará un aviso."]),
				[["ENTER", "EMPEZAR"]])
		"04_descanso":
			pantalla.call("mostrar_cartel", "TRAMO 2 DE 6 · HECHO", PackedStringArray([
				"Bolas: 31 · La campana tocó 14 veces · Bajó de la campana: 98.400",
				"Hasta ahora: APUNTANDO 21.300 por minuto · APORREANDO 18.900 por minuto"]),
				[["ENTER", "SIGUIENTE: APUNTAR"]])
		"05_cinta":
			pantalla.call("poner_cinta", "DANIEL · APUNTANDO · 3 DE 6", "3:41",
				"B: NO VEO LA BOLA · P: PAUSA", 0.0)
		"06_cinta_urgente":
			pantalla.call("poner_cinta", "DANIEL · APUNTANDO · 3 DE 6", "0:07",
				"B: NO VEO LA BOLA · P: PAUSA", 1.0)
		"07_noche_saque":
			marcador.set("carga", 0.0)
			marcador.set("puntos", 0)
			pantalla.call("poner_noche", _noche(170.0, false, true, 1, 0.0, false, 0.0, 0.0, "CARGANDO", 0.0))
		"08_noche_cargando":
			marcador.set("carga", 0.6)
			marcador.set("puntos", 3400)
			pantalla.call("poner_noche", _noche(132.4, true, false, 2, 0.42, false, 3400.0, 11.0, "CARGANDO", 0.6))
		"09_noche_armada":
			marcador.set("carga", 1.0)
			marcador.set("armada", true)
			marcador.set("puntos", 7250)
			pantalla.call("poner_noche", _noche(118.0, true, false, 2, 0.42, false, 7250.0, 24.0, "ARMADA", 1.0))
		"10_noche_sonando":
			marcador.set("carga", 0.0)
			marcador.set("tocando", 0.7)
			marcador.set("puntos", 0)
			pantalla.call("poner_noche", _noche(142.0, true, false, 2, 0.55, false, 0.0, 0.0, "SONANDO", 0.0))
		"11_noche_poca":
			marcador.set("carga", 0.3)
			marcador.set("puntos", 1260)
			pantalla.call("poner_noche", _noche(14.0, true, false, 3, 0.1, false, 1260.0, 3.0, "CARGANDO", 0.3))
		"12_noche_alba":
			marcador.set("carga", 0.5)
			marcador.set("puntos", 2100)
			pantalla.call("poner_noche", _noche(88.0, true, false, 5, 0.2, true, 2100.0, 4.0, "CARGANDO", 0.5))
		"13_destello_mas":
			pantalla.call("poner_noche", _noche(157.0, true, false, 2, 0.6, false, 0.0, 0.0, "SONANDO", 0.0))
			pantalla.call("destello", "+25 s", Paleta.ORO)
			return ESPERA_DESTELLO
		"14_destello_menos":
			pantalla.call("poner_noche", _noche(124.0, true, true, 2, 0.6, false, 1700.0, 5.0, "CARGANDO", 0.2))
			pantalla.call("destello", "−8 s", Paleta.ROJO_LUZ)
			return ESPERA_DESTELLO
		"15_destello_hora":
			pantalla.call("poner_noche", _noche(180.0, true, false, 2, 0.0, false, 0.0, 0.0, "SONANDO", 0.0))
			pantalla.call("destello", "HORA 2 CUMPLIDA", Paleta.ORO)
			return ESPERA_DESTELLO
		"16_destello_alba":
			pantalla.call("poner_noche", _noche(200.0, true, false, 5, 0.0, true, 0.0, 0.0, "SONANDO", 0.0))
			pantalla.call("destello", "ALBA", Paleta.ORO)
			return ESPERA_DESTELLO
		"17_fin_noche":
			pantalla.call("poner_noche", _noche(0.0, true, false, 3, 0.3, false, 800.0, 3.0, "CARGANDO", 0.1))
			pantalla.call("mostrar_cartel", "LA VELA SE APAGA", PackedStringArray([
				"La noche duró 8:42.",
				"Horas cumplidas: 2 de 4. No llegaste a ver el alba.",
				"La campana tocó 21 veces. El toque más grande: 9.300."]),
				[["ENTER", "OTRA NOCHE"], ["ESC", "VOLVER"]])
		"18_cartel_largo":
			# El peor caso del contrato: unos 12 renglones y 5 opciones.
			pantalla.call("mostrar_cartel", "TRAMO 6 DE 6 · HECHO", PackedStringArray([
				"Bolas: 31 · La campana tocó 14 veces · Bajó de la campana: 98.400",
				"Hasta ahora: APUNTANDO 21.300 por minuto · APORREANDO 18.900 por minuto",
				"Aparta la vista de la pantalla: mira al techo o cierra los ojos. Dale a las dos palas sin parar y sin ritmo fijo durante 5 minutos. No intentes acertar.",
				"El juego saca la bola solo. Cuando acabe el tramo sonará un aviso. Ñandú, pingüino, acción, ¿qué?, ¡ya!",
				"Horas cumplidas: 2 de 4. No llegaste a ver el alba. La campana tocó 21 veces."]),
				[["1", "A MI AIRE — 20 minutos. Juega como juegues siempre: el juego apunta solo lo que pasa."],
				["2", "APUNTAR CONTRA APORREAR — 6 tramos de 5 minutos."],
				["3", "LA NOCHE — una vela, una campana y cuatro horas hasta el alba."],
				["4", "MESA LIBRE"],
				["ESC", "VOLVER"]], "Para salir del todo: Alt + F4")
		"19_cinta_noche":
			# La noche se juega con la cinta puesta: el tiempo cuenta hacia arriba.
			marcador.set("carga", 0.6)
			pantalla.call("poner_cinta", "DANIEL · LA NOCHE · NOCHE 1", "4:12",
				"P: PAUSA · ESC: DEJARLO", 0.0)
			pantalla.call("poner_noche", _noche(132.4, true, false, 2, 0.42, false, 3400.0, 11.0, "CARGANDO", 0.6))
		"20_mesa_libre":
			pantalla.call("poner_cinta", "MESA LIBRE", "", "ESC: VOLVER", 0.0)
	return ESPERA

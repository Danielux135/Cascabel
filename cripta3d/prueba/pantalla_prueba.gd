extends Control

## LO QUE SE VE ENCIMA DE LA MESA DURANTE LA PRUEBA. Presentación pura, como
## `cripta3d/marcador.gd`: la escena le dice qué hay que enseñar y aquí se decide
## cómo. No cuenta, no lee teclas y no sabe de reglas.
##
## Cuatro cosas, y ninguna pisa lo que ya pinta el marcador:
##
##   EL CARTEL      en el centro, con la mesa oscurecida detrás: menús,
##                  instrucciones, descansos y finales
##   LA CINTA       arriba a la derecha, debajo de donde el marcador enseña un
##                  momento la cámara: quién juega y a qué, el tiempo que queda
##                  (grande) y una ayuda corta. A la izquierda está la caza y en
##                  el centro el aviso: por eso no es una franja de lado a lado
##   LA NOCHE       la VELA a la izquierda, a la altura de las palas (lo que más
##                  se mira); el REPIQUE justo encima de la campana del marcador,
##                  con lo que vale en vela; la HORA a la derecha, encima de los
##                  puntos
##   LOS DESTELLOS  saltan junto a lo que cambian: «+25 s» y «−8 s» encima de la
##                  vela, «HORA 2» y «ALBA» encima de la hora. En el centro de la
##                  pantalla está la bola
##
## EL LIENZO es el del marcador: 960×540 lógicos que crecen por el lado que sobre.
## Todo se coloca contra los cantos de `size`, con sus mismos márgenes y el mismo
## ancho de bloque, para que las columnas caigan alineadas con las suyas.

const MARFIL := Paleta.TIERRA_6
const CLARO := Paleta.TIERRA_5
const ORO := Paleta.ORO
const TENUE := Paleta.TIERRA_4
const ALERTA := Paleta.ROJO_LUZ

## Los tres cuerpos del marcador, y uno más para el título del cartel.
const PEQ := 9
const MED := 14
const GRA := 34
const TITULO := 22
## La letra de las explicaciones de cada opción del cartel.
const DESC := 12
## La cifra de la vela: más grande que la de los puntos, porque es lo que más importa.
const VELA_CIFRA := 48

## Los del marcador: así las columnas de aquí caen sobre las suyas.
const MARGEN := 24.0
const ARRIBA := 20.0
const ABAJO := 14.0
const ANCHO_ESQUINA := 178.0
const ANCHO_ESQUINA_MIN := 150.0

## EL CARTEL. El ancho de texto deja unos 70 caracteres de la letra de los
## párrafos por renglón.
const ANCHO_TEXTO := 470.0
const RELLENO := 30.0
const RENGLON := 19.0
const RENGLON_DESC := 16.0

## Por debajo de esto la vela late en rojo.
const VELA_POCA := 20.0
## Lo que dura un destello.
const DESTELLO_DURA := 1.2

const SOMBRA := preload("res://cripta3d/marcador_sombra.gdshader")

## Con la letra de reserva, como el marcador en el navegador.
var web := OS.has_feature("web")

var _letra_rotulo: FontVariation
var _letra_nombre: FontVariation
var _letra_cifra: FontVariation
var _letra_texto: FontVariation
var _letra_titulo: FontVariation

var _tinta: Control
var _sombra: ColorRect
var _cajas: Array[Vector4] = []
var _fuerzas: Array[float] = []
var _t := 0.0

# --- el cartel
var _cartel := false
var _cartel_t := 0.0
var _titulo := ""
var _parrafos := PackedStringArray()
## Cada opción como [tecla, cabeza, explicación].
var _opciones: Array[PackedStringArray] = []
var _pie := ""

# --- la cinta
## Lo que ocupa a la derecha el panel de ayuda del marcador cuando está abierto
## (0, cerrado). Lo dice la escena cada vez que refresca el marcador.
var hueco_derecha := 0.0
var _cinta := false
var _cinta_izq := ""
var _cinta_centro := ""
var _cinta_der := ""
var _urgencia := 0.0

# --- la noche
var _noche := false
var _d: Dictionary = {}

# --- los destellos: {texto, color, t}
var _destellos: Array[Dictionary] = []
## Dónde salen los destellos de la vela («+N s», «−N s»), en el lienzo: dónde
## empieza el texto y su línea de base. Con x < 0, encima del panel de la vela,
## como siempre. Una escena con la vela en otro sitio los lleva junto a la suya.
var destellos_vela := Vector2(-1.0, -1.0)

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	var palo := PackedStringArray(["Bahnschrift", "Segoe UI", "Arial"])
	var inscripcion := PackedStringArray(["Palatino Linotype", "Cambria", "Georgia"])
	var cifras := {"lnum": 1, "tnum": 1}
	_letra_rotulo = _letra(palo, 500, 2, {"wdth": 80, "wght": 450})
	_letra_nombre = _letra(palo, 600, 1, {"wdth": 85, "wght": 600})
	_letra_cifra = _letra(inscripcion, 400, 0, {}, cifras)
	_letra_texto = _letra(inscripcion, 400, 0, {}, cifras)
	_letra_titulo = _letra(inscripcion, 400, 3, {}, cifras)

	_sombra = ColorRect.new()
	_sombra.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_sombra.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var m := ShaderMaterial.new()
	m.shader = SOMBRA
	_sombra.material = m
	add_child(_sombra)
	_tinta = Control.new()
	_tinta.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_tinta.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_tinta.draw.connect(_dibujar)
	add_child(_tinta)

## La misma receta que `marcador.gd`: una letra del sistema con su reserva.
func _letra(nombres: PackedStringArray, peso: int, espacio: int, ejes: Dictionary,
		rasgos: Dictionary = {}) -> FontVariation:
	var s := SystemFont.new()
	if not web:
		s.font_names = nombres
	s.font_weight = peso
	s.hinting = TextServer.HINTING_NONE
	var f := FontVariation.new()
	f.base_font = s
	f.spacing_glyph = maxi(espacio - 1, 0) if web else espacio
	var ts := TextServerManager.get_primary_interface()
	if not ejes.is_empty():
		var v := {}
		for eje: String in ejes:
			v[ts.name_to_tag(eje)] = ejes[eje]
		f.variation_opentype = v
	if not rasgos.is_empty():
		var r := {}
		for rasgo: String in rasgos:
			r[ts.name_to_tag(rasgo)] = rasgos[rasgo]
		f.opentype_features = r
	return f

# ------------------------------------------------- lo que pide la escena

## Un cartel en el centro, con la mesa oscurecida detrás: menús, instrucciones,
## descansos y finales. `opciones` son pares [tecla, texto]: «[1] A MI AIRE».
## Si el texto lleva « — », lo de delante es el nombre de la opción y lo de
## detrás su explicación, que va debajo, más pequeña.
func mostrar_cartel(titulo: String, parrafos: PackedStringArray, opciones: Array, pie: String = "") -> void:
	if not _cartel:
		_cartel_t = 0.0
	_cartel = true
	_titulo = titulo
	_parrafos = parrafos
	_pie = pie
	_opciones.clear()
	for par: Variant in opciones:
		var tecla := ""
		var texto := ""
		if par is Array and (par as Array).size() >= 2:
			tecla = str((par as Array)[0])
			texto = str((par as Array)[1])
		elif par is PackedStringArray and (par as PackedStringArray).size() >= 2:
			tecla = (par as PackedStringArray)[0]
			texto = (par as PackedStringArray)[1]
		else:
			texto = str(par)
		tecla = tecla.strip_edges().trim_prefix("[").trim_suffix("]")
		var cabeza := texto
		var explica := ""
		var corte := texto.find(" — ")
		if corte >= 0:
			cabeza = texto.substr(0, corte)
			explica = texto.substr(corte + 3).strip_edges()
		_opciones.append(PackedStringArray([tecla, cabeza.strip_edges(), explica]))
	_tinta.queue_redraw()

func ocultar_cartel() -> void:
	_cartel = false

func hay_cartel() -> bool:
	return _cartel

## La cinta mientras se juega un tramo: quién y qué, el tiempo que queda
## (grande) y una ayuda corta. `urgencia` de 0 a 1 hace latir el tiempo.
func poner_cinta(izquierda: String, centro: String, derecha: String, urgencia: float = 0.0) -> void:
	_cinta = true
	_cinta_izq = izquierda
	_cinta_centro = centro
	_cinta_der = derecha
	_urgencia = clampf(urgencia, 0.0, 1.0)

func ocultar_cinta() -> void:
	_cinta = false

## El panel de LA NOCHE. Claves de `d`: vela, tope, encendida, en_saque, hora,
## animas (0..1), horas_alba, alba, repique, vale, campana, carga.
func poner_noche(d: Dictionary) -> void:
	_noche = true
	_d = d

func ocultar_noche() -> void:
	_noche = false

## Un número o una palabra que salta y se va en ~1,2 s: «+25 s», «−8 s»,
## «HORA 2», «ALBA».
func destello(texto: String, color: Color) -> void:
	_destellos.append({"texto": texto, "color": color, "t": 0.0})
	while _destellos.size() > 4:
		_destellos.remove_at(0)

# ------------------------------------------------------------ el reloj

func _process(delta: float) -> void:
	_t += delta
	_cartel_t += delta
	var vivos: Array[Dictionary] = []
	for dd: Dictionary in _destellos:
		var t: float = dd["t"]
		dd["t"] = t + delta
		if t + delta < DESTELLO_DURA:
			vivos.append(dd)
	_destellos = vivos
	_tinta.queue_redraw()

func _pulso(rapidez: float = 5.0) -> float:
	return 0.5 + 0.5 * sin(_t * rapidez)

# ------------------------------------------------------------- dibujar

func _dibujar() -> void:
	var lienzo := size
	_cajas.clear()
	_fuerzas.clear()
	if _noche:
		_dibujar_vela(lienzo)
		_dibujar_repique(lienzo)
		_dibujar_hora(lienzo)
	if _cinta:
		_dibujar_cinta(lienzo)
	_dibujar_destellos(lienzo)
	# El cartel va el último: oscurece todo lo de debajo, también lo de aquí.
	if _cartel:
		_dibujar_cartel(lienzo)
	var m := _sombra.material as ShaderMaterial
	while _cajas.size() < 8:
		_cajas.append(Vector4.ZERO)
		_fuerzas.append(0.0)
	m.set_shader_parameter("tam", lienzo)
	m.set_shader_parameter("cajas", PackedVector4Array(_cajas))
	m.set_shader_parameter("fuerzas", PackedFloat32Array(_fuerzas))

func _penumbra(r: Rect2, fuerza: float) -> void:
	if fuerza <= 0.01 or _cajas.size() >= 8:
		return
	_cajas.append(Vector4(r.position.x, r.position.y, r.size.x, r.size.y))
	_fuerzas.append(fuerza)

func _ancho(f: FontVariation, cuerpo: int, texto: String) -> float:
	return f.get_string_size(texto, HORIZONTAL_ALIGNMENT_LEFT, -1.0, cuerpo).x \
		- float(f.spacing_glyph)

## Escribe con sombra fina, como el marcador, y devuelve el ancho. `alinear`: 0
## izquierda, 1 derecha, 2 centro. `pos.y` es la línea base.
func _texto(f: FontVariation, cuerpo: int, pos: Vector2, texto: String, col: Color,
		alinear: int = 0, densidad: float = 0.32) -> float:
	var w := _ancho(f, cuerpo, texto)
	if texto == "" or col.a <= 0.005:
		return w
	var x := pos.x
	if alinear == 1:
		x -= w
	elif alinear == 2:
		x -= w * 0.5
	var p := Vector2(x, pos.y)
	var halo := Color(0.0, 0.0, 0.0, densidad * col.a)
	_tinta.draw_string_outline(f, p, texto, HORIZONTAL_ALIGNMENT_LEFT, -1.0, cuerpo,
		maxi(int(cuerpo * 0.25), 2), halo)
	_tinta.draw_string(f, p + Vector2(0.0, 1.0), texto, HORIZONTAL_ALIGNMENT_LEFT, -1.0,
		cuerpo, Color(0.0, 0.0, 0.0, 0.7 * col.a))
	_tinta.draw_string(f, p, texto, HORIZONTAL_ALIGNMENT_LEFT, -1.0, cuerpo, col)
	return w

func _raya(desde: Vector2, hasta: Vector2, col: Color, grueso: float = 1.0) -> void:
	_tinta.draw_line(desde + Vector2(0.0, 1.0), hasta + Vector2(0.0, 1.0),
		Color(0.0, 0.0, 0.0, 0.5 * col.a), grueso)
	_tinta.draw_line(desde, hasta, col, grueso)

func _rombo(c: Vector2, r: float, col: Color, lleno: bool) -> void:
	var p := PackedVector2Array([c + Vector2(0, -r), c + Vector2(r, 0), c + Vector2(0, r),
		c + Vector2(-r, 0)])
	if lleno:
		_tinta.draw_colored_polygon(p, col)
	else:
		p.append(p[0])
		_tinta.draw_polyline(p, col, 1.0, true)

func _ancho_esquina(lienzo: Vector2) -> float:
	return clampf(lienzo.x * 0.16, ANCHO_ESQUINA_MIN, ANCHO_ESQUINA)

## 1234567 → «1.234.567».
func _miles(n: int) -> String:
	var s := str(absi(n))
	var out := ""
	while s.length() > 3:
		out = "." + s.substr(s.length() - 3) + out
		s = s.substr(0, s.length() - 3)
	return ("-" if n < 0 else "") + s + out

## Parte un texto en renglones que no pasen de `ancho`, por los espacios.
func _renglones(f: FontVariation, cuerpo: int, texto: String, ancho: float) -> PackedStringArray:
	var out := PackedStringArray()
	for trozo in texto.split("\n"):
		var linea := ""
		for palabra in trozo.split(" ", false):
			var prueba := palabra if linea == "" else linea + " " + palabra
			if linea != "" and _ancho(f, cuerpo, prueba) > ancho:
				out.append(linea)
				linea = palabra
			else:
				linea = prueba
		out.append(linea)
	return out

func _numero(clave: String, defecto: float) -> float:
	var v: Variant = _d.get(clave, defecto)
	if v is float or v is int:
		return float(v)
	return defecto

func _si(clave: String) -> bool:
	return bool(_d.get(clave, false))

# ------------------------------------------------------------ el cartel

func _dibujar_cartel(lienzo: Vector2) -> void:
	var a := clampf(_cartel_t / 0.18, 0.0, 1.0)
	_tinta.draw_rect(Rect2(Vector2.ZERO, lienzo), Color(0.0, 0.0, 0.0, 0.58 * a))

	# Primero se mide todo, para centrar la caja en el alto.
	var titulos := _renglones(_letra_titulo, TITULO, _titulo, ANCHO_TEXTO)
	var parrafos: Array[PackedStringArray] = []
	for p in _parrafos:
		parrafos.append(_renglones(_letra_texto, MED, p, ANCHO_TEXTO))
	var tecla_ancho := 0.0
	for op in _opciones:
		tecla_ancho = maxf(tecla_ancho, _ancho(_letra_nombre, PEQ + 1, op[0]))
	var tapa := maxf(tecla_ancho + 14.0, 24.0)
	var x_op := tapa + 12.0
	var explicaciones: Array[PackedStringArray] = []
	var cabezas: Array[PackedStringArray] = []
	for op in _opciones:
		cabezas.append(_renglones(_letra_nombre, MED, op[1], ANCHO_TEXTO - x_op))
		if op[2] != "":
			explicaciones.append(_renglones(_letra_texto, DESC, op[2], ANCHO_TEXTO - x_op))
		else:
			explicaciones.append(PackedStringArray())

	var alto := RELLENO + 26.0 * float(titulos.size()) + 6.0
	for ls in parrafos:
		alto += RENGLON * float(ls.size()) + 7.0
	if not _opciones.is_empty():
		alto += 14.0
		for i in _opciones.size():
			alto += 18.0 * float(cabezas[i].size()) + RENGLON_DESC * float(explicaciones[i].size()) + 9.0
	if _pie != "":
		alto += 22.0
	alto += RELLENO - 9.0
	var ancho := ANCHO_TEXTO + 2.0 * RELLENO
	var caja := Rect2((lienzo.x - ancho) * 0.5, maxf((lienzo.y - alto) * 0.5, 6.0), ancho, alto)
	caja.position.y += 6.0 * (1.0 - a)

	var fondo := StyleBoxFlat.new()
	fondo.bg_color = Color(0.03, 0.022, 0.02, 0.9 * a)
	fondo.border_color = Color(ORO.r, ORO.g, ORO.b, 0.4 * a)
	fondo.set_border_width_all(1)
	fondo.set_corner_radius_all(2)
	fondo.shadow_color = Color(0.0, 0.0, 0.0, 0.5 * a)
	fondo.shadow_size = 18
	_tinta.draw_style_box(fondo, caja)

	var x := caja.position.x + RELLENO
	var cx := caja.position.x + ancho * 0.5
	var y := caja.position.y + RELLENO + 12.0
	for linea in titulos:
		_texto(_letra_titulo, TITULO, Vector2(cx, y), linea, Color(ORO.r, ORO.g, ORO.b, a), 2, 0.5)
		y += 26.0
	_raya(Vector2(cx - 22.0, y - 14.0), Vector2(cx + 22.0, y - 14.0), Color(ORO.r, ORO.g, ORO.b, 0.7 * a), 1.0)
	y += 6.0
	for ls in parrafos:
		for linea in ls:
			_texto(_letra_texto, MED, Vector2(x, y), linea, Color(MARFIL.r, MARFIL.g, MARFIL.b, a))
			y += RENGLON
		y += 7.0
	if not _opciones.is_empty():
		y += 14.0
		for i in _opciones.size():
			var op := _opciones[i]
			# La tecla, en su tapa, como una tecla de verdad.
			var tw := _ancho(_letra_nombre, PEQ + 1, op[0])
			var r := Rect2(x, y - 12.0, tapa, 16.0)
			var tecla_caja := StyleBoxFlat.new()
			tecla_caja.bg_color = Color(ORO.r, ORO.g, ORO.b, 0.14 * a)
			tecla_caja.border_color = Color(ORO.r, ORO.g, ORO.b, 0.75 * a)
			tecla_caja.set_border_width_all(1)
			tecla_caja.set_corner_radius_all(2)
			_tinta.draw_style_box(tecla_caja, r)
			_texto(_letra_nombre, PEQ + 1, Vector2(x + (tapa - tw) * 0.5, y), op[0],
				Color(ORO.r, ORO.g, ORO.b, a))
			for linea in cabezas[i]:
				_texto(_letra_nombre, MED, Vector2(x + x_op, y), linea, Color(MARFIL.r, MARFIL.g, MARFIL.b, a))
				y += 18.0
			for linea in explicaciones[i]:
				_texto(_letra_texto, DESC, Vector2(x + x_op, y - 2.0), linea, Color(CLARO.r, CLARO.g, CLARO.b, 0.9 * a))
				y += RENGLON_DESC
			y += 9.0
	if _pie != "":
		y += 8.0
		_texto(_letra_rotulo, PEQ, Vector2(cx, y), _pie.to_upper(), Color(TENUE.r, TENUE.g, TENUE.b, a), 2)

# ------------------------------------------------------------- la cinta

## Arriba a la derecha, con la raya de oro del marcador. Empieza por debajo de
## donde el marcador enseña la cámara al cambiarla.
func _dibujar_cinta(lienzo: Vector2) -> void:
	# Con el panel de ayuda del marcador abierto (H), la cinta se corre a su
	# izquierda: los dos nacen arriba a la derecha y el reloj caía encima de las
	# teclas del panel.
	var x1 := lienzo.x - MARGEN - hueco_derecha
	var xr := x1 - 11.0
	var y := ARRIBA + 48.0
	var w := _texto(_letra_rotulo, PEQ, Vector2(xr, y), _cinta_izq, MARFIL, 1)
	var col := MARFIL
	if _urgencia > 0.0:
		col = MARFIL.lerp(ALERTA, _urgencia * (0.55 + 0.45 * _pulso(9.0)))
	# Sin tiempo (la mesa libre), la ayuda sube debajo del rótulo.
	var y_der := y + 49.0
	if _cinta_centro != "":
		w = maxf(w, _texto(_letra_cifra, GRA, Vector2(xr, y + 33.0), _cinta_centro, col, 1))
	else:
		y_der = y + 14.0
	w = maxf(w, _texto(_letra_rotulo, PEQ, Vector2(xr, y_der), _cinta_der, TENUE, 1))
	_raya(Vector2(x1, y - 13.0), Vector2(x1, y_der + 4.0), Color(ORO.r, ORO.g, ORO.b, 0.8), 1.5)
	_penumbra(Rect2(xr - w, y - 13.0, x1 - xr + w, y_der - y + 19.0), 0.5)

# ------------------------------------------------------------- la noche

## LA VELA: a la izquierda, a la altura de las palas. La cifra grande es lo que
## le queda, en segundos; la vela dibujada mengua con ella. Por debajo de
## `VELA_POCA` late en rojo. En el saque o sin encender, la llama no se mueve y
## el rótulo lo dice.
func _dibujar_vela(lienzo: Vector2) -> void:
	var x0 := MARGEN
	var w := _ancho_esquina(lienzo)
	var x1 := x0 + w
	var yv := lienzo.y - 196.0
	var vela := maxf(_numero("vela", 0.0), 0.0)
	var tope := maxf(_numero("tope", 200.0), 1.0)
	var encendida := _si("encendida")
	var saque := _si("en_saque")
	var apagada := encendida and vela <= 0.0
	var arde := encendida and not saque and not apagada
	var poca := arde and vela < VELA_POCA
	var latido := _pulso(10.0) if poca else 0.0

	var estado := "ARDE"
	var estado_col := ORO
	var pista := "SEGUNDOS QUE QUEDAN"
	var pista_col := TENUE
	var cifra_col := MARFIL
	if apagada:
		estado = "APAGADA"
		estado_col = ALERTA
		pista = "SE ACABÓ LA NOCHE"
		cifra_col = TENUE
	elif not encendida:
		estado = "SIN ENCENDER"
		estado_col = TENUE
		pista = "LA ENCIENDE LA CAMPANA"
		cifra_col = CLARO
	elif saque:
		estado = "EN EL SAQUE · NO ARDE"
		estado_col = TENUE
		pista = "LANZA Y VUELVE A ARDER"
	elif poca:
		estado = "SE APAGA"
		estado_col = ALERTA.lerp(MARFIL, 0.3 * latido)
		pista = "TOCA LA CAMPANA YA"
		pista_col = ALERTA.lerp(MARFIL, 0.3 * latido)
		cifra_col = ALERTA.lerp(MARFIL, 0.35 * latido)

	_texto(_letra_rotulo, PEQ, Vector2(x0, yv), "VELA", MARFIL)
	_texto(_letra_rotulo, PEQ, Vector2(x1, yv), estado, estado_col, 1)

	# La vela dibujada: el cuerpo mengua con lo que queda, sobre la marca del tope.
	var cx := x0 + 7.0
	var base := yv + 70.0
	var largo := 52.0
	var ancho_vela := 11.0
	var hueco := Rect2(cx - ancho_vela * 0.5, base - largo, ancho_vela, largo)
	_tinta.draw_rect(hueco, Color(TENUE.r, TENUE.g, TENUE.b, 0.22), false, 1.0)
	var alto_cera := largo * clampf(vela / tope, 0.0, 1.0)
	var cera := CLARO if not poca else CLARO.lerp(ALERTA, 0.5 + 0.5 * latido)
	if not encendida or apagada:
		cera = TENUE
	if alto_cera > 0.5:
		_tinta.draw_rect(Rect2(cx - ancho_vela * 0.5, base - alto_cera, ancho_vela, alto_cera), cera)
		# Un brillo a un lado, para que parezca cera y no una barra.
		_tinta.draw_rect(Rect2(cx - ancho_vela * 0.5 + 1.0, base - alto_cera + 1.0, 2.0,
			maxf(alto_cera - 2.0, 0.0)), Color(1.0, 1.0, 1.0, 0.18))
	var mecha := Vector2(cx, base - alto_cera)
	_tinta.draw_line(mecha, mecha + Vector2(0.0, -3.0), Color(0.1, 0.08, 0.07), 1.0)
	if encendida and not apagada:
		# La llama: tiembla si arde; en el saque, quieta y más pequeña.
		var temblor := 0.0
		var alto_llama := 9.0
		if arde:
			temblor = sin(_t * 23.0) * 0.8 + sin(_t * 37.0) * 0.5
			alto_llama = 12.0 + 2.0 * sin(_t * 17.0)
		var c := mecha + Vector2(0.0, -4.0)
		var punta := c + Vector2(temblor, -alto_llama)
		var llama := PackedVector2Array([c + Vector2(-4.0, 0.0), c + Vector2(-3.0, -4.5), punta,
			c + Vector2(3.0, -4.5), c + Vector2(4.0, 0.0), c + Vector2(0.0, 2.5)])
		var col_llama := ORO if not poca else ALERTA.lerp(ORO, latido)
		if not arde:
			col_llama = Color(ORO.r, ORO.g, ORO.b, 0.55)
		_tinta.draw_circle(c + Vector2(0.0, -alto_llama * 0.35), alto_llama * 0.9,
			Color(col_llama.r, col_llama.g, col_llama.b, 0.12 if arde else 0.05))
		_tinta.draw_colored_polygon(llama, col_llama)
		_tinta.draw_colored_polygon(PackedVector2Array([c + Vector2(-1.2, 0.0),
			c + Vector2(temblor * 0.5, -alto_llama * 0.5), c + Vector2(1.2, 0.0)]),
			Color(1.0, 0.95, 0.8, 0.85 if arde else 0.4))
	# El pie de la vela.
	_tinta.draw_line(Vector2(cx - 7.0, base + 1.0), Vector2(cx + 7.0, base + 1.0), TENUE, 2.0)

	var xn := x0 + 28.0
	var cifra := str(ceili(vela)) if vela > 0.0 else "0"
	var wn := _texto(_letra_cifra, VELA_CIFRA, Vector2(xn, yv + 56.0), cifra, cifra_col)
	_texto(_letra_rotulo, PEQ, Vector2(xn + wn + 5.0, yv + 56.0), "S", cifra_col)
	_texto(_letra_rotulo, PEQ, Vector2(xn, yv + 72.0), pista, pista_col)
	var fuerza := 0.5 + (0.15 * latido if poca else 0.0)
	_penumbra(Rect2(x0, yv - 11.0, w, 88.0), fuerza)

## EL REPIQUE: encima de la campana del marcador, con lo que valdría ahora en vela.
## Armada, el «= 11 s» late en oro: es lo que da tocarla.
func _dibujar_repique(lienzo: Vector2) -> void:
	var x0 := MARGEN
	var x1 := x0 + _ancho_esquina(lienzo)
	var y2 := lienzo.y - 54.0
	var y1 := y2 - 16.0
	var repique := _numero("repique", 0.0)
	var vale := _numero("vale", 0.0)
	var campana := str(_d.get("campana", "CARGANDO"))
	var pista := ""
	var vale_col := Color(ORO.r, ORO.g, ORO.b, 0.85)
	if campana == "ARMADA":
		var latido := _pulso(5.0)
		pista = "¡TÓCALA!"
		vale_col = ORO.lerp(MARFIL, 0.35 * latido)
	elif campana == "SONANDO":
		pista = "HA BAJADO A LA VELA"
	var pista_col := ORO if campana == "ARMADA" else TENUE
	_texto(_letra_rotulo, PEQ, Vector2(x0, y1), "REPIQUE", MARFIL)
	_texto(_letra_rotulo, PEQ, Vector2(x1, y1), pista, pista_col, 1)
	_texto(_letra_cifra, MED + 4, Vector2(x0, y2 + 1.0), _miles(roundi(repique)), MARFIL)
	_texto(_letra_cifra, MED + 4, Vector2(x1, y2 + 1.0), "= %d s" % roundi(vale), vale_col, 1)
	_penumbra(Rect2(x0, y1 - 10.0, x1 - x0, y2 - y1 + 14.0), 0.5)

## LA HORA: a la derecha, encima de los puntos. Un rombo por hora hasta el alba
## (lleno, las cumplidas; el que late, la de ahora) y una barra con lo que lleva
## de la hora. Al alba, en oro, y sigue contando.
func _dibujar_hora(lienzo: Vector2) -> void:
	var x1 := lienzo.x - MARGEN
	var x0 := x1 - _ancho_esquina(lienzo)
	var y := lienzo.y - 110.0
	var hora := int(_numero("hora", 1.0))
	var alba_n := maxi(int(_numero("horas_alba", 4.0)), 1)
	var alba := _si("alba")
	var animas := clampf(_numero("animas", 0.0), 0.0, 1.0)
	var rotulo := "HORA %d DE %d" % [hora, alba_n]
	var col := MARFIL
	if alba:
		rotulo = "ALBA · HORA %d" % hora
		col = ORO
	_texto(_letra_nombre, MED, Vector2(x1, y), rotulo, col, 1)
	for i in alba_n:
		var c := Vector2(x0 + 5.0 + 13.0 * float(i), y - 5.0)
		var n := i + 1
		if alba or n < hora:
			_rombo(c, 4.0, ORO, true)
		elif n == hora:
			var latido := _pulso(4.0)
			_rombo(c, 4.0 + latido, Color(ORO.r, ORO.g, ORO.b, 0.6 + 0.4 * latido), false)
		else:
			_rombo(c, 3.5, Color(TENUE.r, TENUE.g, TENUE.b, 0.6), false)
	var yb := y + 10.0
	_tinta.draw_line(Vector2(x0, yb), Vector2(x1, yb), Color(TENUE.r, TENUE.g, TENUE.b, 0.28), 2.0)
	if animas > 0.0:
		_tinta.draw_line(Vector2(x0, yb), Vector2(x0 + (x1 - x0) * animas, yb),
			Color(ORO.r, ORO.g, ORO.b, 0.25), 6.0)
		_tinta.draw_line(Vector2(x0, yb), Vector2(x0 + (x1 - x0) * animas, yb), ORO, 2.0)
	_texto(_letra_rotulo, PEQ, Vector2(x0, yb + 15.0), "ÁNIMAS DE LA HORA", TENUE)
	_texto(_letra_rotulo, PEQ, Vector2(x1, yb + 15.0), "%d %%" % roundi(animas * 100.0), MARFIL, 1)
	_penumbra(Rect2(x0, y - 13.0, x1 - x0, 42.0), 0.5)

# ----------------------------------------------------------- los destellos

## Junto a lo que cambian: lo que empieza por «+» o «−», encima de la vela; lo
## demás, encima de la hora. Suben un poco y se van.
func _dibujar_destellos(lienzo: Vector2) -> void:
	var w := _ancho_esquina(lienzo)
	var izq := Vector2(MARGEN + w * 0.5, lienzo.y - 214.0)
	var der := Vector2(lienzo.x - MARGEN - w * 0.5, lienzo.y - 136.0)
	var pila_izq := 0
	var pila_der := 0
	for i in range(_destellos.size() - 1, -1, -1):
		var dd := _destellos[i]
		var texto: String = dd["texto"]
		var color: Color = dd["color"]
		var t: float = dd["t"]
		var u := t / DESTELLO_DURA
		var a := clampf(t / 0.08, 0.0, 1.0) * clampf((DESTELLO_DURA - t) / 0.45, 0.0, 1.0)
		var sube := 20.0 * (1.0 - pow(1.0 - u, 2.0))
		var lado_izq := texto.begins_with("+") or texto.begins_with("−") or texto.begins_with("-")
		var junto := lado_izq and destellos_vela.x >= 0.0
		var p := destellos_vela if junto else (izq if lado_izq else der)
		var pila := pila_izq if lado_izq else pila_der
		if lado_izq:
			pila_izq += 1
		else:
			pila_der += 1
		p.y -= sube + 30.0 * float(pila)
		var col := color
		col.a = a
		# Lo largo («HORA 2 CUMPLIDA») baja de cuerpo y se mete dentro del lienzo:
		# centrado en su columna se salía por el canto.
		var cuerpo := GRA
		var ancho := _ancho(_letra_cifra, cuerpo, texto)
		if ancho > w * 1.25:
			cuerpo = TITULO
			ancho = _ancho(_letra_cifra, cuerpo, texto)
		if junto:
			p.x = destellos_vela.x + ancho * 0.5
		p.x = clampf(p.x, MARGEN + ancho * 0.5, lienzo.x - MARGEN - ancho * 0.5)
		_texto(_letra_cifra, cuerpo, p, texto, col, 2, 0.6)
		var alto := float(cuerpo) * 0.8
		_penumbra(Rect2(p.x - ancho * 0.5, p.y - alto, ancho, alto + 4.0), 0.55 * a)

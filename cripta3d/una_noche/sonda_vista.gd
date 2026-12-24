extends "res://cripta3d/una_noche/sonda_disco.gd"

## LA SONDA DE LO QUE SE VE DE LAS MEJORAS Y DEL DERRAME (22-dic). Es la sonda del
## disco (abre la escena de verdad, para la física, clava la bola y pone los estados a
## mano) con otras comprobaciones:
##
##   1. TODO APAGADO (de serie): ni un letrero creado, la gota y los braseros como
##      siempre, y perder la bola no crea ninguna chispa.
##   2. EL LETRERO (`[mejoras] letrero = 2`): con oferta, junto a cada sitio encendido
##      la frase de su mejora, entera, en su color, en el suelo, dentro de la pantalla
##      con la bola en el saque, con las letras de un alto que se lee, sin pisar otro
##      letrero, ni un aro, ni la rosa, ni el disco, ni las palas; y luce en la imagen.
##      Con las siete mejoras. Se va al cerrar la oferta. Con 0 y con 1, nada. Los tres
##      están ya hechos (y escondidos) antes de que se abra la primera oferta. Todo eso, otra vez con
##      `[ayuda] mas_claro` (23-dic): sus frases, en sus sitios, y con aire entre las dos de la izquierda.
##   3. SE NOTA (`se_nota`): la gota de 12 s más grande que la de 3,3; con 0 s no sube y
##      cae por fuera, y lo mismo con lo que entra de verdad cuando la vela lleva un momento
##      ardiendo (las reglas, no un 0 puesto a mano), y entonces tampoco late la ficha de la
##      vela; los braseros, de golpe desde el segundo seguido. Dejando la noche en la pausa, la gota a medias no pasa a la portada.
##   4. LOS HUECOS de las lápidas: con la fila entera en el suelo, ninguno.
##   5. LA PAUSA: con la escena en pausa no late ni se mueve nada de esto, y al seguir,
##      sigue.
##   6. EL DERRAME (`[sala] derrame_visible`): chispas en los dos pisos, más cuantas más
##      se pierdan, que van del disco al hueco entre las palas y se acaban; el dibujo del
##      disco no cambia; lucen en la imagen; no salen al empezar otra noche.
##
##   python -X utf8 cripta3d/herramientas/godot3d.py crudo --tiempo 600 --lineas 0 -- \
##     --path C:/dev/tilt-os-3d --windowed --fixed-fps 60 \
##     --script res://cripta3d/una_noche/sonda_vista.gd -- --registro=CARPETA --sin-pausa-foco
##
## `--capturas=CARPETA` saca una foto de cada estado. `--sustituir=` como la del disco.
## Una línea por fallo y, al final, «sonda_vista: N comprobaciones, M fallos».

const LAS_SIETE := ["braseros", "vela", "lapidas", "cuenco", "fuelle", "pabilo", "tres_golpes"]
## Donde espera la bola para salir (`parametros_mesa.gd::inicio_bola`).
const BOLA_SAQUE := Vector2(369.0, 1251.0)
## Lo menos alta que puede salir una mayúscula del letrero en la imagen de 1080.
const LETRA_MIN_PX := 11.0
## La rosa del suelo (`mundo/suelo.gd::EMBLEMA`), que no se puede pisar, en px de mesa.
const ROSA := Vector2(214.0, 1018.0)
const ROSA_RADIO := 42.0
## Con `mas_claro`: los sitios de las tres frases del suelo, escritos a mano (px de mesa), y el aire que
## tiene que quedar entre dos (sin él, dos frases se leían como una).
const SITIOS_CLAROS := {"coro": Rect2(156.0, 925.0, 66.0, 45.0), "catacumba": Rect2(257.0, 1032.0, 60.0, 52.0),
	"lapidas": Rect2(119.0, 852.0, 88.0, 44.0)}
const AIRE := 20.0

var m: Object = null
var mej: Object = null

func _acabar() -> void:
	print("sonda_vista: %d comprobaciones, %d fallos" % [_n, _f])
	quit(1 if _f > 0 else 0)

func _correr() -> void:
	_sustituir()
	if _sustituir_mal:
		_acabar()
		return
	inst = (load(ESCENA) as PackedScene).instantiate()
	root.add_child(inst)
	for _i in 6000:
		if not inst._cargando:
			break
		await process_frame
	await _cuadros(20)
	inst.set_physics_process(false)
	mn = inst._mundo_n
	r = inst._reglas
	r.encendida = true
	r.vela = 150.0
	disco = mn.get("_disco")
	mej = mn.get("_mejoras")
	# De serie, las tres líneas apagadas en el numeros.cfg DE VERDAD (escrito a mano).
	_comprobar("(1) numeros.cfg trae letrero = 0", mn.numero("mejoras", "letrero", -1.0) == 0.0)
	_comprobar("(1) numeros.cfg trae se_nota = false", not mn.interruptor("mejoras", "se_nota", true))
	_comprobar("(1) numeros.cfg trae derrame_visible = false", not mn.interruptor("sala", "derrame_visible", true))
	mn.numeros = falsos
	m = (load(RUTA_MEJORAS_NOCHE) as GDScript).new()
	r.mejoras = m
	sitio = BOLA_SAQUE
	_campana(0.0, false)
	await _segundos(1.0)
	await _apagado()
	await _letrero()
	await _letrero(true)
	await _al_cambiar_mas_claro()
	await _nota_gota()
	await _nota_reglas()
	await _gota_a_la_portada()
	await _nota_braseros()
	await _huecos()
	await _pausa()
	await _derrame()
	r.mejoras = null
	_acabar()

func _oferta(d: Dictionary) -> void:
	m.encendidos = d

func _fuerza(mi: MeshInstance3D) -> float:
	return float((mi.material_override as ShaderMaterial).get_shader_parameter("fuerza"))

# --------------------------------------------------------------- (1) todo apagado

func _apagado() -> void:
	falsos.tabla = {}
	_oferta({"coro": "braseros", "catacumba": "vela", "lapidas": "lapidas"})
	await _segundos(0.3)
	_comprobar("(1) letrero apagado: con oferta no se crea ningún letrero", int(mej.call("letreros_creados")) == 0,
		"%d" % int(mej.call("letreros_creados")))
	await _captura("00_oferta_como_hasta_ahora")
	falsos.tabla = {"mejoras.letrero": 1.0}
	await _segundos(0.2)
	_comprobar("(1) letrero = 1: en el suelo tampoco hay ninguno", int(mej.call("letreros_creados")) == 0)
	falsos.tabla = {}
	_oferta({})
	r.repique = 6000.0
	r.drena()
	mn.derrame()
	await _cuadros(5)
	_comprobar("(1) derrame_visible apagado: perder la bola no crea ninguna chispa",
		int(disco.call("chispas_creadas")) == 0 and int(disco.call("chispas_vistas")) == 0)
	_comprobar("(1) y en la escena no hay ningún nodo del derrame", _llamados(root, "Derrame") == 0)

func _llamados(n: Node, como: String) -> int:
	var k := 1 if String(n.name).begins_with(como) else 0
	for h in n.get_children():
		k += _llamados(h, como)
	return k

# ----------------------------------------------------------------- (2) el letrero

## La caja de un letrero en el suelo, en px de mesa.
func _caja(l: Label3D) -> Rect2:
	var b := l.get_aabb()
	var caja := Rect2()
	for k in 8:
		var p := l.global_transform * b.get_endpoint(k)
		var q := Vector2(p.x, p.z) / Nucleo.E
		caja = Rect2(q, Vector2.ZERO) if k == 0 else caja.expand(q)
	return caja

## `claro`: con `[ayuda] mas_claro` (en las frases y en lo que se dibuja).
func _letrero(claro: bool = false) -> void:
	var con := {"mejoras.letrero": 2.0}
	if claro:
		con["ayuda.mas_claro"] = true
	m.mas_claro = claro
	var con_que := "mas_claro, " if claro else ""
	var foto_de := "claro_" if claro else ""
	falsos.tabla = con
	await _segundos(0.3)
	_comprobar("(2) " + con_que + "sin oferta, ningún letrero", (mej.call("letreros_vistos") as Dictionary).is_empty())
	_comprobar("(2) " + con_que + "pero ya están hechos los tres, escondidos (que no se hagan con la bola en juego)",
		int(mej.call("letreros_creados")) == 3, "%d" % int(mej.call("letreros_creados")))
	_oferta({"coro": "braseros", "catacumba": "vela", "lapidas": "lapidas"})
	var t0 := Time.get_ticks_usec()
	mej.call("_poner_letreros", m)
	print("sonda_vista: (2) lo que cuesta escribir los tres letreros al abrirse la oferta: %.1f ms"
		% ((Time.get_ticks_usec() - t0) / 1000.0))
	await _segundos(1.0)
	await _mirar_letreros(con_que + "con la bola en el saque")
	# Lucen de verdad en la imagen: con ellos y sin ellos, en el cuadro de al lado.
	var foto_con: Array = await _foto()
	falsos.tabla = {}
	await _cuadros(1)
	var foto_sin: Array = await _foto()
	falsos.tabla = con
	await _cuadros(2)
	var vistos: Dictionary = mej.call("letreros_vistos")
	for s: String in vistos:
		var dif := _cambian(foto_con[0], foto_sin[0], foto_con[1], _caja(vistos[s]))
		print("sonda_vista: (2) letrero de %s · píxeles de su caja que cambian de verdad: %.1f %%" % [s, dif * 100.0])
		_comprobar("(2) " + con_que + "el letrero de %s se ve en la imagen" % s, dif > 0.10, "%.3f" % dif)
	await _captura(foto_de + "01_letrero_bola_en_el_saque")
	# Con la bola en juego y con la vela baja (la sala a oscuras).
	sitio = BOLA_NAVE
	await _segundos(1.5)
	await _mirar_letreros(con_que + "con la bola en juego")
	await _captura(foto_de + "02_letrero_bola_en_juego")
	# La bola encima de las letras, para mirar en la foto que no se pierde.
	sitio = Vector2(172.0, 936.0)
	await _segundos(1.0)
	await _captura(foto_de + "02_letrero_bola_encima")
	sitio = BOLA_NAVE
	await _segundos(0.7)
	r.vela = 10.0
	await _segundos(2.0)
	await _captura(foto_de + "03_letrero_vela_baja")
	r.vela = 150.0
	_campana(1.0, true)
	await _segundos(2.0)
	await _captura(foto_de + "04_letrero_campana_armada")
	_campana(0.0, false)
	await _segundos(1.0)
	# La frase sale de los números de esta noche: si cambian, cambia.
	m.vela_fila = 7.0
	await _cuadros(2)
	vistos = mej.call("letreros_vistos")
	_comprobar("(2) " + con_que + "la frase lleva el número de esta noche", vistos.has("catacumba")
		and (vistos["catacumba"] as Label3D).text.contains("+7 S"),
		(vistos["catacumba"] as Label3D).text if vistos.has("catacumba") else "no se ve")
	m.vela_fila = 12.0
	# Las siete mejoras, en cualquiera de los tres sitios (las cuatro nuevas saldrán ahí).
	sitio = BOLA_SAQUE
	await _segundos(1.5)
	for k in 7:
		_oferta({"coro": LAS_SIETE[k], "catacumba": LAS_SIETE[(k + 1) % 7], "lapidas": LAS_SIETE[(k + 2) % 7]})
		await _cuadros(3)
		await _mirar_letreros(con_que + "reparto %d" % k)
		if k in [3, 5]:
			await _captura(foto_de + "05_letrero_otras_mejoras_%d" % k)
	# Oferta de uno: solo ese. Y al cogerla, ninguno.
	_oferta({"lapidas": "lapidas"})
	await _cuadros(2)
	vistos = mej.call("letreros_vistos")
	_comprobar("(2) " + con_que + "oferta de uno: solo su letrero", vistos.keys() == ["lapidas"], str(vistos.keys()))
	_oferta({})
	await _cuadros(2)
	_comprobar("(2) " + con_que + "al cogerla se va", (mej.call("letreros_vistos") as Dictionary).is_empty())
	_oferta({"coro": "braseros"})
	await _cuadros(2)
	falsos.tabla = {}
	await _cuadros(2)
	_comprobar("(2) " + con_que + "con letrero = 0 otra vez, no se ve ninguno", (mej.call("letreros_vistos") as Dictionary).is_empty())
	falsos.tabla = con
	await _cuadros(2)
	_comprobar("(2) " + con_que + "(y con 2 vuelve)", (mej.call("letreros_vistos") as Dictionary).size() == 1)
	r.mejoras = null
	await _cuadros(2)
	_comprobar("(2) " + con_que + "con las mejoras apagadas, ninguno", (mej.call("letreros_vistos") as Dictionary).is_empty())
	r.mejoras = m
	_oferta({})
	m.mas_claro = false
	falsos.tabla = {}
	await _cuadros(2)

func _mirar_letreros(cuando: String) -> void:
	var vistos: Dictionary = mej.call("letreros_vistos")
	_comprobar("(2) %s: un letrero por sitio encendido, y ninguno más" % cuando,
		vistos.size() == m.encendidos.size() and vistos.has_all(m.encendidos.keys()), str(vistos.keys()))
	var cam: Camera3D = mn.get_viewport().get_camera_3d()
	var pant := cam.get_viewport().get_visible_rect()
	var escala := 1080.0 / pant.size.y
	var cajas: Array[Rect2] = []
	var aros: Dictionary = mej.call("nodos_sitio")
	for s: String in vistos:
		var l: Label3D = vistos[s]
		var mejora := str(m.encendidos[s])
		var frase: String = m.frase_de(mejora)
		_comprobar("(2) %s, %s: dice la frase entera de su mejora" % [cuando, s],
			frase != "" and l.text.replace("\n", " ") == frase, "«%s» / «%s»" % [l.text, frase])
		# Su color: el matiz es el de la mejora (aclarado, pero el que más manda sigue mandando).
		var c := l.modulate.srgb_to_linear()
		var q: Color = m.color_de(mejora)
		_comprobar("(2) %s, %s: en el color de su mejora" % [cuando, s], absf(c.h - q.h) < 0.03 and c.s > 0.12 * signf(q.s),
			"%s / %s" % [str(c), str(q)])
		var caja := _caja(l)
		cajas.append(caja)
		# En pantalla, y con las letras de un alto que se lee.
		var bien := true
		for p in [caja.position, caja.end, Vector2(caja.position.x, caja.end.y), Vector2(caja.end.x, caja.position.y)]:
			if not pant.has_point(cam.unproject_position(Vector3(p.x * Nucleo.E, 0.02, p.y * Nucleo.E))):
				bien = false
		var alto := 0.7 * l.font_size * l.pixel_size * l.scale.y
		var cen := l.global_position
		var px := cam.unproject_position(cen + Vector3(0.0, 0.0, alto * 0.5)).distance_to(
			cam.unproject_position(cen - Vector3(0.0, 0.0, alto * 0.5))) * escala
		if cuando.contains("con la bola") or cuando == "reparto 3":
			print("sonda_vista: (2) %s · %s · «%s» · mayúsculas de %.1f px · caja %s" % [cuando, s, l.text.replace("\n", " / "), px, str(caja)])
		_comprobar("(2) %s, %s: entero dentro de la pantalla" % [cuando, s], bien)
		_comprobar("(2) %s, %s: las letras se pueden leer (alto en la imagen)" % [cuando, s], px >= LETRA_MIN_PX, "%.1f px" % px)
		_comprobar("(2) %s, %s: tumbado en el suelo, a ras y mirando arriba" % [cuando, s],
			l.global_transform.basis.z.normalized().dot(Vector3.UP) > 0.99 and absf(cen.y) < 0.03
			and l.layers == Nucleo.CAPA_SIN_REFLEJO and l.cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_OFF)
		# Junto a su sitio, y sin pisar ningún aro ni charco de otro, ni la rosa, ni el disco.
		var cerca := 1e6
		for s2: String in aros:
			for mi: MeshInstance3D in aros[s2]:
				var en := Vector2(mi.global_position.x, mi.global_position.z) / Nucleo.E
				var d := _hasta(caja, en)
				if s2 == s:
					cerca = minf(cerca, d)
				if s2 != "lapidas":
					_comprobar("(2) %s, %s: no pisa el aro de %s" % [cuando, s, s2], d >= 28.0, "%.1f" % d)
		_comprobar("(2) %s, %s: junto a su sitio" % [cuando, s], cerca < 60.0, "%.1f" % cerca)
		_comprobar("(2) %s, %s: no pisa la rosa ni el disco" % [cuando, s], _hasta(caja, ROSA) >= ROSA_RADIO
			and _hasta(caja, Vector2(200.0, 1128.0)) >= 66.0, str(caja))
		var palas := true
		for fl in inst.mesa.flippers:
			if fl.eje.y > 1000.0 and _hasta(caja, fl.eje) < fl.longitud:
				palas = false
		_comprobar("(2) %s, %s: lejos de las palas" % [cuando, s], palas)
	for a in cajas.size():
		for b in range(a + 1, cajas.size()):
			_comprobar("(2) %s: dos letreros no se pisan" % cuando, not cajas[a].intersects(cajas[b]),
				"%s %s" % [str(cajas[a]), str(cajas[b])])
			if m.mas_claro:
				var aire := _entre(cajas[a], cajas[b])
				_comprobar("(2) %s: %.0f px o más de aire entre dos letreros" % [cuando, AIRE], aire >= AIRE,
					"%.1f · %s %s" % [aire, str(cajas[a]), str(cajas[b])])

## Encender y apagar `mas_claro` con la oferta abierta y sin que cambie ninguna frase: cada letrero va a su
## sitio, y vuelve. (La de las LÁPIDAS dice lo mismo con la línea y sin ella.)
func _al_cambiar_mas_claro() -> void:
	_oferta({"coro": "fuelle", "catacumba": "pabilo", "lapidas": "lapidas"})
	var antes := {}
	for vez in 3:
		var claro: bool = vez == 1
		falsos.tabla = {"mejoras.letrero": 2.0, "ayuda.mas_claro": claro}
		await _cuadros(3)
		var vistos: Dictionary = mej.call("letreros_vistos")
		var en := {}
		for s: String in vistos:
			var l: Label3D = vistos[s]
			en[s] = [_caja(l), l.text]
		if vez == 0:
			antes = en
		elif claro:
			for s: String in SITIOS_CLAROS:
				var q: Rect2 = en[s][0]
				_comprobar("(2) al encender mas_claro, el letrero de %s va a su sitio" % s,
					q.get_center().distance_to((SITIOS_CLAROS[s] as Rect2).get_center()) < 2.0 and (SITIOS_CLAROS[s] as Rect2).grow(3.0).encloses(q),
					"%s / %s" % [str(q), str(SITIOS_CLAROS[s])])
		else:
			_comprobar("(2) y al apagarlo vuelven los tres a donde estaban, igual de grandes", str(en) == str(antes), "%s / %s" % [str(en), str(antes)])
	_oferta({})
	falsos.tabla = {}
	await _cuadros(2)

## Lo que hay entre dos cajas (0 si se tocan).
static func _entre(a: Rect2, b: Rect2) -> float:
	return Vector2(maxf(maxf(b.position.x - a.end.x, a.position.x - b.end.x), 0.0),
		maxf(maxf(b.position.y - a.end.y, a.position.y - b.end.y), 0.0)).length()

## La distancia de un punto a una caja (0 dentro).
static func _hasta(caja: Rect2, p: Vector2) -> float:
	return p.distance_to(p.clamp(caja.position, caja.end))

## Qué fracción de los píxeles de una caja del suelo cambia de una imagen a otra.
func _cambian(a: Image, b: Image, cam: Camera3D, caja: Rect2) -> float:
	var q0 := _en_imagen(a, cam, Vector3(caja.position.x * Nucleo.E, 0.016, caja.position.y * Nucleo.E))
	var q1 := _en_imagen(a, cam, Vector3(caja.end.x * Nucleo.E, 0.016, caja.end.y * Nucleo.E))
	var n := 0
	var k := 0
	for y in range(int(minf(q0.y, q1.y)), int(maxf(q0.y, q1.y)) + 1):
		for x in range(int(minf(q0.x, q1.x)), int(maxf(q0.x, q1.x)) + 1):
			if x < 0 or y < 0 or x >= a.get_width() or y >= a.get_height():
				continue
			n += 1
			var u := a.get_pixel(x, y)
			var v := b.get_pixel(x, y)
			if maxf(absf(u.r - v.r), maxf(absf(u.g - v.g), absf(u.b - v.b))) > 0.18:
				k += 1
	return float(k) / maxf(n, 1.0)

# ------------------------------------------------------------- (3) se nota: la gota

## Una fila da vela: lo que harían las reglas (`vela_entro` avisa y cuenta).
func _fila(entran: float) -> void:
	m.vela_entro(entran, 12.0)

func _nota_gota() -> void:
	m.cogidas = _lista(["vela"])
	var alto := {}
	for caso: Array in [["apagado", 12.0], ["apagado", 3.3], ["encendido", 12.0], ["encendido", 3.3], ["encendido", 1.0]]:
		falsos.tabla = {"mejoras.se_nota": caso[0] == "encendido"}
		await _cuadros(2)
		_fila(caso[1])
		await _segundos(0.6)
		var g: MeshInstance3D = mej.call("goteron")
		_comprobar("(3) se_nota %s: con %.1f s sube la gota" % caso, g != null)
		alto["%s %.1f" % caso] = g.scale.y if g != null else 0.0
		if caso[0] == "encendido":
			await _captura("06_gota_%d_segundos" % int(caso[1]))
		elif caso[1] == 12.0:
			await _captura("06_gota_como_hasta_ahora")
		await _segundos(1.6)
		_comprobar("(3) se_nota %s: con %.1f s, la gota acaba y se va" % caso, mej.call("goteron") == null)
	print("sonda_vista: (3) tamaño de la gota · " + str(alto))
	_comprobar("(3) apagado: la gota es la de siempre, dé lo que dé", absf(alto["apagado 12.0"] - 1.0) < 0.001
		and absf(alto["apagado 3.3"] - 1.0) < 0.001, str(alto))
	_comprobar("(3) encendido: la de 12 s, mucho más grande que la de 3,3, y esa más que la de 1",
		alto["encendido 12.0"] > 1.6 * alto["encendido 3.3"] and alto["encendido 3.3"] > 1.1 * alto["encendido 1.0"], str(alto))
	# La que no cabe: apagado, nada; encendido, asoma arriba, no sube, y cae por fuera.
	r.vela = 200.0
	falsos.tabla = {}
	await _segundos(1.0)
	_fila(0.0)
	await _segundos(0.3)
	_comprobar("(3) apagado: si no entra nada, no se ve nada (como hasta ahora)", mej.call("goteron") == null)
	falsos.tabla = {"mejoras.se_nota": true}
	_fila(0.0)
	await _segundos(0.3)
	var g1: MeshInstance3D = mej.call("goteron")
	var p1 := g1.position if g1 != null else Vector3.ZERO
	await _segundos(0.45)
	var g2: MeshInstance3D = mej.call("goteron")
	var p2 := g2.position if g2 != null else Vector3.ZERO
	await _captura("06_gota_0_no_cabe")
	var arriba := 0.20 + float((mn.get("_candelero") as Object).get("_alto_visto"))
	_comprobar("(3) encendido: si no cabe, asoma en lo alto del cirio", g1 != null and absf(p1.y - arriba) < 0.06,
		"%.3f / %.3f" % [p1.y, arriba])
	_comprobar("(3) encendido: y no sube: cae por fuera del cirio", g2 != null and p2.y < p1.y - 0.04 and p2.x > 0.046,
		"%s → %s" % [str(p1), str(p2)])
	await _segundos(1.2)
	_comprobar("(3) encendido: la que no cabe se va", mej.call("goteron") == null)
	# Y una buena detrás de una que no cabía vuelve a subir.
	_fila(0.0)
	await _cuadros(2)
	_fila(12.0)
	await _segundos(0.6)
	var g3: MeshInstance3D = mej.call("goteron")
	_comprobar("(3) encendido: una fila que sí da, detrás de una que no cabía, sube", g3 != null and g3.position.x == 0.0
		and g3.scale.y > 2.0)
	await _segundos(1.6)
	r.vela = 150.0
	falsos.tabla = {}

## Lo mismo con LAS REGLAS: la vela en su tope, tantos pasos de juego ardiendo (120 por
## segundo) y una fila de lápidas entera. Jugando, entre el toque que llena la vela y la fila
## siempre pasa algo de tiempo: nunca entran 0 segundos justos. Con menos de medio segundo de
## sitio no cabe; con más, sube. La ficha de la vela dice lo mismo que la gota: late si sube, y
## si no cabe, no (sin `se_nota`, nunca).
func _nota_reglas() -> void:
	m.cogidas = _lista(["vela"])
	var en_saque: bool = r.en_saque
	r.en_saque = false
	for caso: Array in [[true, 0, 12.0, "no cabe"], [true, 1, 12.0, "no cabe"], [true, 59, 12.0, "no cabe"],
			[true, 70, 12.0, "sube"], [false, 1, 12.0, "sube"], [true, 600, 0.3, "sube"]]:
		falsos.tabla = {"mejoras.se_nota": caso[0]}
		r.vela = r.vela_tope
		for _k in int(caso[1]):
			r.avanzar(1.0 / 120.0)
		await _segundos(0.2)
		m.vela_fila = float(caso[2])
		r.banco_golpe = 0
		r.golpe("banco")
		m.vela_fila = 12.0
		var entro: float = m.ultima_vela_s
		var late := 1.0
		for _k in 18:
			await _cuadros(1)
			for mi: MeshInstance3D in mej.call("fichas_vistas"):
				late = maxf(late, mi.transform.basis.get_scale().x)
		var debe: bool = caso[0] and caso[3] == "sube"
		_comprobar("(3) con las reglas, se_nota %s, entran %.3f s de %.1f: la ficha de la vela %s"
			% [caso[0], entro, caso[2], "late" if debe else "no late"], (late > 1.35) if debe else (late < 1.001), "×%.2f" % late)
		var g: MeshInstance3D = mej.call("goteron")
		var p1 := g.position if g != null else Vector3(-1.0, -1.0, 0.0)
		await _segundos(0.45)
		g = mej.call("goteron")
		var p2 := g.position if g != null else Vector3(-1.0, -1.0, 0.0)
		var hace := "nada"
		if p1.x == 0.0 and p2.x == 0.0 and p2.y > p1.y + 0.04:
			hace = "sube"
		elif p2.x > 0.046 and p2.y < p1.y - 0.04:
			hace = "no cabe"
		_comprobar("(3) con las reglas, se_nota %s: %d pasos ardiendo tras llenarse y una fila de %.1f s (entran %.3f): %s"
			% [caso[0], caso[1], caso[2], entro, caso[3]], hace == caso[3], "%s · %s → %s" % [hace, str(p1), str(p2)])
		if caso[1] == 59:
			await _captura("06_gota_casi_llena_no_cabe")
		await _segundos(1.3)
	r.en_saque = en_saque
	r.vela = 150.0
	falsos.tabla = {}

## La gota a medio subir, la pausa, y ESC a la portada: el mundo empieza otra noche y la gota no
## puede seguir por donde iba.
func _gota_a_la_portada() -> void:
	m.cogidas = _lista(["vela"])
	_fila(12.0)
	await _segundos(0.2)
	var antes: int = inst._estado
	inst._estado = inst.Estado.PAUSA
	await _cuadros(5)
	var habia: bool = mej.call("goteron") != null
	r.reiniciar()
	mn.reiniciar_noche()
	inst._estado = antes
	var sigue := 0
	for _k in 90:
		await _cuadros(1)
		if mej.call("goteron") != null:
			sigue += 1
	_comprobar("(3) la gota que estaba a medias al dejar la noche no sigue en la portada", habia and sigue == 0,
		"había %s · %d fotogramas" % [str(habia), sigue])
	r.encendida = true
	r.vela = 150.0
	# Y la de la noche siguiente sube como siempre.
	m.cogidas = _lista(["vela"])
	await _cuadros(2)
	_fila(12.0)
	await _segundos(0.3)
	_comprobar("(3) y en la noche siguiente la gota sube", mej.call("goteron") != null)
	await _segundos(1.6)

# --------------------------------------------------------- (3) se nota: los braseros

func _nota_braseros() -> void:
	sitio = BOLA_NAVE
	m.cogidas = _lista(["braseros"])
	await _segundos(1.5)
	var luz := {}
	var fuerza := {}
	for nota: bool in [false, true]:
		falsos.tabla = {"mejoras.se_nota": nota}
		for racha in [1, 2, 3, 10]:
			m.racha_braseros = racha
			await _cuadros(4)
			var bv: Array = mej.call("braseros_vistos")
			_comprobar("(3) se_nota %s, %d seguidos: los tres braseros encendidos" % [str(nota), racha], bv.size() == 3)
			if bv.size() < 3:
				continue
			var clave := "%s %d" % ["si" if nota else "no", racha]
			fuerza[clave] = _fuerza(bv[0]) * (bv[0] as MeshInstance3D).scale.x
			var f: Array = await _foto()
			var suma := 0.0
			for mi: MeshInstance3D in bv:
				suma += _claridad(f[0], f[1], mi.global_position, 0.9)
			luz[clave] = suma / 3.0
			if racha in [2, 3, 10]:
				await _captura("07_braseros_%d_seguidos_%s" % [racha, "se_nota" if nota else "como_hasta_ahora"])
	m.racha_braseros = 0
	print("sonda_vista: (3) braseros · fuerza %s · claridad en la imagen %s" % [str(fuerza), str(luz)])
	_comprobar("(3) con uno solo, se_nota no cambia nada", absf(fuerza["si 1"] - fuerza["no 1"]) < 0.001)
	_comprobar("(3) con dos seguidos, se_nota los enciende de golpe (más del doble que hasta ahora)",
		fuerza["si 2"] > 2.0 * fuerza["no 2"] and fuerza["si 2"] > 2.0 * fuerza["si 1"], str(fuerza))
	_comprobar("(3) y en la imagen: del primero al segundo se nota el salto, y sin se_nota apenas",
		luz["si 2"] - luz["si 1"] > 0.02 and luz["si 2"] - luz["si 1"] > 3.0 * absf(luz["no 2"] - luz["no 1"]), str(luz))
	_comprobar("(3) y con diez, más que con dos", fuerza["si 10"] > 1.2 * fuerza["si 2"] and luz["si 10"] > luz["si 2"], str(luz))
	falsos.tabla = {}
	await _cuadros(3)

# ------------------------------------------------------------------ (4) los huecos

func _huecos() -> void:
	m.cogidas = _lista(["lapidas"])
	var lapidas: Array = inst.mesa.bancos[0]
	for k in 4:
		for j in 3:
			lapidas[j].activo = j >= k
		await _cuadros(2)
		_comprobar("(4) %d lápidas en el suelo: %d huecos encendidos" % [k, k % 3], int(mej.call("huecos_vistos")) == k % 3,
			"%d" % int(mej.call("huecos_vistos")))
	await _segundos(0.3)
	await _captura("08_fila_de_lapidas_entera_sin_huecos")
	for j in 3:
		lapidas[j].activo = true
	m.cogidas = _lista([])
	await _cuadros(2)

# ------------------------------------------------------------------- (5) la pausa

func _pausa() -> void:
	sitio = BOLA_SAQUE
	falsos.tabla = {"mejoras.se_nota": true, "mejoras.letrero": 2.0, "sala.derrame_visible": true}
	m.cogidas = _lista(["vela"])
	_oferta({"coro": "braseros", "lapidas": "lapidas"})
	await _segundos(1.0)
	_fila(12.0)
	r.repique = 5000.0
	r.drena()
	mn.derrame()
	await _segundos(0.5)
	var estado_antes: int = inst._estado
	_comprobar("(5) sin pausa, el mundo lo sabe", not bool(mn.en_pausa()))
	inst._estado = inst.Estado.PAUSA
	await _cuadros(2)
	_comprobar("(5) en pausa, el mundo lo sabe", bool(mn.en_pausa()))
	var a := _lo_que_se_mueve()
	await _segundos(0.7)
	var b := _lo_que_se_mueve()
	_comprobar("(5) en la pausa, las luces de los sitios no laten", a[0] == b[0], "%.3f %.3f" % [a[0], b[0]])
	_comprobar("(5) en la pausa, la gota no se mueve (y sigue ahí)", a[1] == b[1] and a[1] > 0.0, "%.3f %.3f" % [a[1], b[1]])
	_comprobar("(5) en la pausa, las chispas no se mueven (y siguen ahí)", a[2] == b[2] and (a[2] as PackedVector3Array).size() > 10,
		"%d" % (a[2] as PackedVector3Array).size())
	_comprobar("(5) en la pausa, el letrero se sigue leyendo", (mej.call("letreros_vistos") as Dictionary).size() == 2)
	inst._estado = estado_antes
	await _cuadros(6)
	var c := _lo_que_se_mueve()
	_comprobar("(5) al seguir, todo sigue", c[0] != b[0] and c[1] > b[1] and c[2] != b[2],
		"%.3f %.3f · %.3f %.3f" % [b[0], c[0], b[1], c[1]])
	await _segundos(2.0)
	_oferta({})
	m.cogidas = _lista([])
	falsos.tabla = {}

func _lo_que_se_mueve() -> Array:
	var aro: MeshInstance3D = ((mej.call("nodos_sitio") as Dictionary)["coro"] as Array)[0]
	var g: MeshInstance3D = mej.call("goteron")
	return [_fuerza(aro), g.position.y if g != null else -1.0, disco.call("sitios_chispas", 0)]

# ------------------------------------------------------------------ (6) el derrame

## Se pierde la bola con `rep` juntado: las reglas pierden su parte y la escena llama a
## `derrame()` (aquí, a mano: la noche no está empezada). Devuelve lo perdido.
func _perder(rep: float) -> float:
	var antes: float = r.repique_derramado
	r.repique = rep
	r.drena()
	mn.derrame()
	return r.repique_derramado - antes

func _derrame() -> void:
	falsos.tabla = {"sala.derrame_visible": true}
	sitio = BOLA_SAQUE
	_campana(0.6, false)
	await _segundos(2.0)
	r.repique = 0.0
	r.drena()
	mn.derrame()
	await _cuadros(5)
	_comprobar("(6) perder la bola sin nada juntado: ninguna chispa", int(disco.call("chispas_vistas")) == 0)
	var cuantas: Array[int] = []
	for caso: Array in [[200.0, "poco"], [2600.0, "medio"], [9000.0, "mucho"]]:
		# Siempre las mismas chispas: con tres o cuatro al azar, la media de «van hacia abajo» se
		# quedaba corta una de cada tantas veces sin que hubiera nada roto.
		(disco.get("_azar") as RandomNumberGenerator).seed = 22
		var perdido := _perder(caso[0])
		_comprobar("(6) se pierde la mitad de lo juntado (%.0f)" % caso[0], absf(perdido - caso[0] * 0.5) < 0.01)
		var mas := 0
		var antes: PackedVector3Array = []
		var desvio := 0.0
		for t in 6:
			for _k in 6:
				await _cuadros(1)
				desvio = maxf(desvio, absf(_param("carga") - 0.6))
			mas = maxi(mas, int(disco.call("chispas_vistas")))
			if t == 1:
				antes = disco.call("sitios_chispas", 0)
		cuantas.append(mas)
		_comprobar("(6) %s: salen en los dos pisos" % caso[1], int(disco.call("chispas_creadas")) == 2
			and _visible("DerrameNave") and _visible("DerrameAbside"))
		await _captura("09_derrame_%s_a_medio_caer" % caso[1])
		var luego: PackedVector3Array = disco.call("sitios_chispas", 0)
		_comprobar("(6) %s: van hacia abajo, a las palas" % caso[1], _media_z(luego) > _media_z(antes) + 0.1,
			"%.2f → %.2f" % [_media_z(antes), _media_z(luego)])
		await _segundos(0.4)
		if caso[1] == "mucho":
			await _captura("09_derrame_mucho_por_el_hueco")
		# Las que ya van por debajo de las palas, dentro del hueco (±20 px de mesa).
		var fuera := 0
		for p: Vector3 in disco.call("sitios_chispas", 0):
			if p.z > 12.25 and absf(p.x - 2.0) > 0.20:
				fuera += 1
		_comprobar("(6) %s: se van por el hueco, no por encima de las palas" % caso[1], fuera == 0, "%d" % fuera)
		_comprobar("(6) %s: el dibujo de la campana no se mueve (sigue a 0,6)" % caso[1],
			maxf(desvio, absf(_param("carga") - 0.6)) < 0.001, "%.3f" % desvio)
		await _segundos(1.2)
		_comprobar("(6) %s: en menos de dos segundos y medio no queda ninguna" % caso[1], int(disco.call("chispas_vistas")) == 0
			and not _visible("DerrameNave"))
	print("sonda_vista: (6) chispas a la vez · perdiendo 100, 1.300 y 4.500: %s" % str(cuantas))
	_comprobar("(6) más chispas cuantas más se pierdan", cuantas[0] >= 3 and cuantas[1] > 2 * cuantas[0]
		and cuantas[2] > 1.5 * cuantas[1], str(cuantas))
	# Lucen en la imagen: el hueco entre el disco y las palas, con chispas y sin ellas.
	_perder(9000.0)
	await _segundos(0.6)
	var f: Array = await _foto()
	var con := f[0] as Image
	falsos.tabla = {"sala.derrame_visible": true}
	_quita_chispas(true)
	var g: Array = await _foto()
	_quita_chispas(false)
	var dif := _cambian(con, g[0], f[1], Rect2(140.0, 1080.0, 120.0, 150.0))
	print("sonda_vista: (6) píxeles que cambian con el derrame grande: %.2f %%" % (dif * 100.0))
	_comprobar("(6) las chispas se ven en la imagen", dif > 0.005, "%.4f" % dif)
	await _segundos(2.0)
	# En el piso de arriba, con su cámara.
	sitio = BOLA_ABSIDE
	await _segundos(2.5)
	_perder(9000.0)
	await _segundos(0.6)
	await _captura("10_derrame_mucho_piso_de_arriba")
	var f2: Array = await _foto()
	_quita_chispas(true)
	var g2: Array = await _foto()
	_quita_chispas(false)
	var dif2 := _cambian(f2[0], g2[0], f2[1], Rect2(150.0, 420.0, 90.0, 130.0))
	_comprobar("(6) y se ven en el piso de arriba", dif2 > 0.005, "%.4f" % dif2)
	var fuera: Array[Vector3] = []
	for p: Vector3 in disco.call("sitios_chispas", 1):
		if p.z > 5.7 or p.z < 4.1:
			fuera.append(p)
	_comprobar("(6) las de arriba se quedan en su piso", fuera.is_empty(), str(fuera))
	await _segundos(2.0)
	# Abajo primero, para que la cámara baje (en el carril la cámara no se mueve de planta).
	sitio = BOLA_NAVE
	await _segundos(3.0)
	sitio = BOLA_SAQUE
	await _segundos(1.0)
	# Por el camino de verdad: con la noche en marcha, las reglas pierden la bola y es la
	# escena la que se lo dice al mundo. (Se pone y se quita el estado en el mismo cuadro.)
	var antes_estado: int = inst._estado
	var antes_tramo: Dictionary = inst._tramo
	inst._estado = inst.Estado.JUGANDO
	inst._tramo = {"modo": "noche"}
	r.repique = 5000.0
	r.drena()
	inst._estado = antes_estado
	inst._tramo = antes_tramo
	await _segundos(0.5)
	_comprobar("(6) la escena, al perder la bola, hace que salgan", int(disco.call("chispas_vistas")) > 20,
		"%d" % int(disco.call("chispas_vistas")))
	await _segundos(2.0)
	# Con la noche acabada por esa misma bola (la vela no llega): también se ven.
	r.vela = 4.0
	await _segundos(1.0)
	_perder(5000.0)
	_comprobar("(6) (la vela se ha apagado con esa bola)", bool(r.terminada))
	await _segundos(0.5)
	_comprobar("(6) la bola que acaba la noche también derrama", int(disco.call("chispas_vistas")) > 20)
	await _captura("11_derrame_la_bola_que_acaba_la_noche")
	# Otra noche: ni quedan chispas ni sale de golpe lo de la noche de antes.
	r.reiniciar()
	mn.reiniciar_noche()
	await _cuadros(2)
	_comprobar("(6) al empezar otra noche no queda ninguna", int(disco.call("chispas_vistas")) == 0)
	r.encendida = true
	mn.derrame()
	await _cuadros(3)
	_comprobar("(6) y sin perder nada no sale ninguna", int(disco.call("chispas_vistas")) == 0)
	var p2 := _perder(200.0)
	await _segundos(0.5)
	_comprobar("(6) la primera bola de otra noche derrama lo suyo, no lo de la anterior",
		absf(p2 - 100.0) < 0.01 and int(disco.call("chispas_vistas")) in range(3, 13), "%d" % int(disco.call("chispas_vistas")))
	await _segundos(2.0)
	# Sin disco no hay de dónde salgan.
	falsos.tabla = {"sala.derrame_visible": true, "sala.disco": false}
	await _cuadros(3)
	_perder(5000.0)
	await _segundos(0.3)
	_comprobar("(6) con disco = false no salen", int(disco.call("chispas_vistas")) == 0)
	falsos.tabla = {}

func _visible(nombre: String) -> bool:
	for mmi: Node3D in disco.get("_mm_chispas"):
		if mmi.name == nombre:
			return mmi.is_visible_in_tree()
	return false

## Esconde a mano el dibujo de las chispas (por capas: el módulo pone `visible` cada cuadro).
func _quita_chispas(si: bool) -> void:
	for mmi: VisualInstance3D in disco.get("_mm_chispas"):
		mmi.layers = 0 if si else Nucleo.CAPA_SIN_REFLEJO

static func _media_z(a: PackedVector3Array) -> float:
	var s := 0.0
	for p in a:
		s += p.z
	return s / maxf(a.size(), 1.0)

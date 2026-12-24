extends "res://cripta3d/una_noche/sonda_vista.gd"

## LA SONDA DE LO QUE SE VE DE LAS CUATRO MEJORAS QUE SE AÑADEN (22-dic): el cuenco, el fuelle,
## el pabilo y los tres golpes, y el latido de las fichas. Es la de `sonda_vista.gd` (la escena
## de verdad, con la bola clavada) con otras comprobaciones, y mueve las mejoras por sus propias
## funciones (`mejoras_noche.gd`), que son las que avisan:
##
##   1. SIN LAS CUATRO: con las tres de antes no nace ni un nodo de más, y sus fichas no laten
##      (salvo con `se_nota`). El candelero no tiene llama guardada.
##   2. LAS FICHAS: cuatro a la vez, cada una de su color y en su sitio; las siete laten cuando
##      su mejora actúa, y solo la suya. Con avisos muy seguidos se queda grande, sin parpadear.
##   3. LOS SITIOS: el color y la letra son los de la mejora que ofrece AHORA cada sitio.
##   4. EL CUENCO: con oro lleno, sin oro gastado; al gastarse el oro da el fogonazo sin irse y
##      luego se va; no tapa la bola ni las palas.
##   5. EL PABILO: la llama del cirio se cambia por una quieta y pálida, y vuelve.
##   6. LOS TRES GOLPES: una marca, dos, y a la tercera las tres y la onda.
##   7. EL FUELLE: el soplo en la campana del suelo.
##   8. LA PAUSA: nada de esto se mueve.
##   9. Al empezar otra noche no queda nada, tampoco lo que estaba a medias. Y al apagar las
##      mejoras se va todo lo que dibujan las cuatro, también la llama guardada.
##  10. LA NOCHE ACABADA: la bola que apaga la vela gasta el cuenco sin latido ni fogonazo.
##  12. ANTES DE COGERLAS: si pueden salir esta noche, lo suyo se crea escondido y se dibuja una
##      vez sin que se vea, para que no lo haga por primera vez con la bola en juego.
##  13. EL ÁBSIDE ENCENDIDO (23-dic, `[sala] subir_vale`): apagado, ni un nodo suyo, y sus luces de
##      siempre son las de la mesa grande; encendido, el aro late en la boca de la ESCALINATA con la bola
##      abajo, los charcos están arriba, cada uno en su pieza y a ras de su suelo, todos se ven en la
##      imagen y en la pausa no se mueve ninguno.
##  14. MÁS CLARO (23-dic, `[ayuda] mas_claro`): apagado, ni una luz de fila ni una letra. Encendido, al coger
##      la VELA (no al ofrecerse) lucen las seis dianas que la dan, 6 s; con otra oferta abierta no salen, ni
##      luego; en la pausa no corren, y ni otra noche, ni un mundo nuevo, ni la noche acabada las encienden. Y cada ficha, con su letra.
##  11. AL CERRAR LA ESCENA se suelta todo (nada se queda agarrado en la memoria).
##
## Se lanza como `sonda_vista.gd` (y admite `--capturas=CARPETA`). Al final, «sonda_nuevas: N
## comprobaciones, M fallos».

const LAS_CUATRO := ["cuenco", "fuelle", "pabilo", "tres_golpes"]
## Los sitios de cada mejora, escritos a mano.
const SITIO_DE := {"braseros": "coro", "fuelle": "coro", "tres_golpes": "coro", "vela": "catacumba",
	"pabilo": "catacumba", "lapidas": "lapidas", "cuenco": "lapidas"}
## Los nodos de las mejoras con las tres de antes: 2 aros, 3 charcos, 3 huecos, 3 braseros, 3
## fichas y la gota.
const NODOS_DE_ANTES := 15
const BOLA_CAE := Vector2(200.0, 1252.0)
const PALAS_Y := 1246.0

var cand: Object = null

func _acabar() -> void:
	print("sonda_nuevas: %d comprobaciones, %d fallos" % [_n, _f])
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
	cand = mn.get("_candelero")
	mn.numeros = falsos
	m = (load(RUTA_MEJORAS_NOCHE) as GDScript).new()
	sitio = BOLA_NAVE
	_campana(0.4, false)
	await _segundos(1.5)
	await _sin_las_cuatro()
	await _antes_de_cogerlas()
	await _las_fichas()
	await _avisos_seguidos()
	await _los_sitios()
	await _el_cuenco()
	await _el_pabilo()
	await _los_tres_golpes()
	await _el_fuelle()
	await _en_la_pausa()
	await _noche_acabada()
	await _otra_noche()
	await _mas_claro()
	r.mejoras = null
	await _el_abside_encendido()
	await _al_cerrar()
	_acabar()

func _nuevas() -> Object:
	return mej.call("nuevas")

func _llevar(cuales: Array) -> void:
	m.cogidas = _lista(cuales)

## Hace que una mejora actúe, por la función de las reglas que lo hace en la partida.
func _que_actue(mejora: String) -> void:
	match mejora:
		"braseros":
			m.racha_braseros = 3
			m.al_brasero(100.0)
		"vela":
			m.vela_entro(12.0, 12.0)
		"lapidas":
			m.mejora_actua.emit("lapidas", 5.0)
		"cuenco":
			m.cuenco_lleno = false
			m.tras_toque(false, 0)
		"fuelle":
			m.fuelle_carga(0.4)
		"pabilo":
			m.al_entrar()
		"tres_golpes":
			m.tercera_dada(500.0)

func _estado_ficha(f: MeshInstance3D) -> Array:
	return [f.transform, _fuerza(f)]

func _color_de_luz(mi: MeshInstance3D) -> Color:
	var v: Vector3 = (mi.material_override as ShaderMaterial).get_shader_parameter("color")
	return Color(v.x, v.y, v.z)

# ----------------------------------------------------------------- (1) sin las cuatro

func _sin_las_cuatro() -> void:
	r.mejoras = null
	await _cuadros(5)
	_comprobar("(1) sin mejoras, ni un nodo", int(mej.call("creados")) == 0 and _llamados(root, "Mejora") == 0
		and _llamados(root, "LlamaGuardada") == 0)
	r.mejoras = m
	_llevar(["braseros", "vela", "lapidas"])
	await _cuadros(5)
	_comprobar("(1) con las tres de antes: los nodos de siempre y ninguno más", int(mej.call("creados")) == NODOS_DE_ANTES
		and _llamados(root, "Mejora") == NODOS_DE_ANTES, "%d · %d" % [int(mej.call("creados")), _llamados(root, "Mejora")])
	_comprobar("(1) y lo de las nuevas, sin crear", _nuevas() == null and _llamados(root, "LlamaGuardada") == 0
		and not bool(cand.call("quieta_a_la_vista")))
	var fichas: Array = mej.call("fichas_vistas")
	var antes := fichas.map(_estado_ficha)
	var quietas := true
	for mejora in ["braseros", "vela", "lapidas"]:
		_que_actue(mejora)
		for _k in 6:
			await _cuadros(1)
			if str(fichas.map(_estado_ficha)) != str(antes):
				quietas = false
	_comprobar("(1) sin `se_nota`, las fichas de las tres de antes no se mueven cuando actúan (como hasta ahora)", quietas)
	_comprobar("(1) y sigue sin crearse nada", int(mej.call("creados")) == NODOS_DE_ANTES and _nuevas() == null)
	m.racha_braseros = 0
	await _segundos(2.0)

# ----------------------------------------------------------------- (12) antes de cogerlas

func _cuantos(como: Array) -> Array:
	return como.map(func(c: String) -> int: return _llamados(root, c))

func _antes_de_cogerlas() -> void:
	var clases := ["MejoraCuenco", "MejoraSoplo", "MejoraMarca", "MejoraOnda"]
	_llevar([])
	await _cuadros(5)
	var antes: Array = await _foto()
	# Los tres golpes, cerrados por el libro: esta noche no pueden salir.
	for mejora in LAS_CUATRO:
		m.ofrecer[mejora] = true
	m.cerradas = _lista(["tres_golpes"])
	await _cuadros(2)
	_comprobar("(12) lo de las que pueden salir está hecho antes de cogerlas, y lo de la cerrada no",
		_cuantos(clases) == [1, 2, 0, 0], str(_cuantos(clases)))
	_comprobar("(12) y escondido", int((mej.call("contar") as Dictionary)["llamadas"]) == 0)
	var estrenando := _llamados(root, "Estreno")
	_comprobar("(12) se está dibujando una vez cada cosa (el cuenco y los dos soplos)", estrenando == 3, "%d" % estrenando)
	# Con `u` a 0 el soplo no pinta nunca: a medio camino, lo único que lo esconde es su fuerza.
	for copia: MeshInstance3D in root.find_children("Estreno_MejoraSoplo*", "MeshInstance3D", true, false):
		(copia.material_override as ShaderMaterial).set_shader_parameter("u", 0.5)
	var durante: Array = await _foto()
	var se_ve := maxf(_cambian(antes[0], durante[0], antes[1], Rect2(178.0, 1250.0, 44.0, 40.0)),
		_cambian(antes[0], durante[0], antes[1], Rect2(150.0, 1080.0, 100.0, 96.0)))
	_comprobar("(12) sin que se vea nada, ni en el cuenco ni en la campana", se_ve < 0.002 and _llamados(root, "Estreno") == 3,
		"%.4f · %d" % [se_ve, _llamados(root, "Estreno")])
	await _cuadros(6)
	_comprobar("(12) y al momento se quita", _llamados(root, "Estreno") == 0, "%d" % _llamados(root, "Estreno"))
	m.cerradas = _lista([])
	await _cuadros(2)
	_comprobar("(12) si esa noche se abre la que estaba cerrada, también", _cuantos(clases) == [1, 2, 3, 2], str(_cuantos(clases)))
	await _cuadros(6)
	var creados := int(mej.call("creados"))
	_llevar(["cuenco", "fuelle", "pabilo", "tres_golpes"])
	await _cuadros(1)
	m.fuelle_carga(0.4)
	m.tercera_dada(100.0)
	await _cuadros(3)
	# Solo nace la cuarta ficha, que es de `mejoras.gd` y comparte sombreador con las otras.
	_comprobar("(12) al cogerlas y al actuar no se crea nada de ellas", _cuantos(clases) == [1, 2, 3, 2]
		and int(mej.call("creados")) == creados + 1 and _llamados(root, "Estreno") == 0, "%d → %d" % [creados, int(mej.call("creados"))])
	for mejora in LAS_CUATRO:
		m.ofrecer[mejora] = false
	_llevar([])
	await _segundos(1.0)

# ----------------------------------------------------------------- (2) las fichas

func _las_fichas() -> void:
	for juego: Array in [["cuenco", "fuelle", "pabilo", "tres_golpes"], ["braseros", "vela", "lapidas", "cuenco"]]:
		_llevar(juego)
		m.cuenco_lleno = true
		await _segundos(1.0)
		var fichas: Array = mej.call("fichas_vistas")
		_comprobar("(2) llevando cuatro, cuatro fichas (%s)" % str(juego), fichas.size() == 4, "%d" % fichas.size())
		# La cuarta se sale de la caja del candelero, pero se queda encima del muro: el suelo de
		# juego empieza, a esa altura, en 0,29 del ancho de la pantalla.
		var caja := Rect2(0.0, mn.candelero_en_pantalla().position.y, 0.26, mn.candelero_en_pantalla().size.y)
		var bien: bool = fichas.size() == 4
		var det := ""
		for k in fichas.size():
			var f: MeshInstance3D = fichas[k]
			bien = bien and _color_de_luz(f).is_equal_approx(m.color_de(juego[k]))
			var en: Vector2 = cand.call("_a_pantalla", f.position)
			det += "%s (%.3f, %.3f) · " % [juego[k], en.x, en.y]
			bien = bien and caja.has_point(en) and f.position.x > 0.063 + 0.026
		_comprobar("(2) cada una de su color, a la derecha del plato y sin llegar a la mesa", bien, det + str(caja))
		await _captura("fichas_cuatro_%s" % juego[0])
	# Las siete laten cuando la suya actúa, y solo la suya.
	falsos.tabla = {"mejoras.se_nota": true}
	for mejora: String in LAS_SIETE:
		var otra: String = "vela" if mejora != "vela" else "braseros"
		_llevar([mejora, otra])
		m.pabilo_guarda = false
		await _segundos(0.8)
		var f: Array = mej.call("fichas_vistas")
		var a0 := _estado_ficha(f[0])
		var b0 := _estado_ficha(f[1])
		_que_actue(mejora)
		var crece := 0.0
		var luce := 0.0
		var la_otra := false
		for _k in 20:
			await _cuadros(1)
			crece = maxf(crece, (f[0] as Node3D).transform.basis.get_scale().x)
			luce = maxf(luce, _fuerza(f[0]))
			la_otra = la_otra or str(_estado_ficha(f[1])) != str(b0)
		_comprobar("(2) la ficha de «%s» crece y se enciende cuando actúa" % mejora, crece > 1.35 and luce > 1.8 * float(a0[1]),
			"×%.2f · %.2f → %.2f" % [crece, a0[1], luce])
		_comprobar("(2) y la de al lado no", not la_otra)
		m.al_salir()
		m.racha_braseros = 0
		await _segundos(0.6)
		_comprobar("(2) la de «%s» vuelve a su tamaño" % mejora, (f[0] as Node3D).transform.basis.get_scale().x < 1.001)
	falsos.tabla = {}
	_llevar(["cuenco", "tres_golpes"])
	await _segundos(1.0)
	m.fuelle_carga(0.4)
	await _cuadros(5)
	_comprobar("(2) una mejora que no se lleva no hace latir ninguna",
		(mej.call("fichas_vistas") as Array).all(func(f: MeshInstance3D) -> bool: return f.transform.basis.get_scale().x < 1.001))

## Braseros muy seguidos: un aviso que llega con la ficha en alto no la baja; y uno por fotograma
## no la deja sin subir.
func _avisos_seguidos() -> void:
	falsos.tabla = {"mejoras.se_nota": true}
	_llevar(["braseros"])
	m.racha_braseros = 0
	await _segundos(0.8)
	var f: MeshInstance3D = (mej.call("fichas_vistas") as Array)[0]
	for cada: int in [6, 1]:
		var baja := 9.0
		for k in 48:
			if k % cada == 0:
				m.al_brasero(100.0)
				m.al_brasero(100.0)
			await _cuadros(1)
			if k >= 6:
				baja = minf(baja, f.transform.basis.get_scale().x)
		_comprobar("(2) con un aviso cada %d fotogramas, la ficha se queda grande y no parpadea" % cada, baja > 1.35, "lo más pequeña, ×%.2f" % baja)
		await _segundos(0.6)
		_comprobar("(2) y al acabar vuelve a su tamaño", f.transform.basis.get_scale().x < 1.001)
	m.racha_braseros = 0
	falsos.tabla = {}

# ----------------------------------------------------------------- (3) los sitios

func _los_sitios() -> void:
	_llevar([])
	falsos.tabla = {"mejoras.letrero": 2.0}
	for mejora: String in LAS_SIETE:
		var s: String = SITIO_DE[mejora]
		_comprobar("(3) «%s» se ofrece en su sitio" % mejora, (m.LISTA_DE_SITIO[s] as Array).has(mejora))
		_oferta({s: mejora})
		await _cuadros(3)
		var nodos: Array = (mej.call("nodos_sitio") as Dictionary)[s]
		var de_su_color := true
		for mi: MeshInstance3D in nodos:
			de_su_color = de_su_color and mi.is_visible_in_tree() and _color_de_luz(mi).is_equal_approx(m.color_de(mejora))
		_comprobar("(3) «%s»: su sitio luce de su color, y ningún otro sitio luce" % mejora,
			de_su_color and (mej.call("sitios_vistos") as Dictionary).keys() == [s], str(mej.call("sitios_vistos")))
		var letras: Dictionary = mej.call("letreros_vistos")
		_comprobar("(3) «%s»: la letra del suelo es la suya" % mejora, letras.keys() == [s]
			and (letras[s] as Label3D).text.replace("\n", " ") == m.frase_de(mejora))
	# La mejora de un sitio cambia sin que la oferta se cierre: cambia lo que se ve.
	_oferta({"coro": "tres_golpes", "catacumba": "pabilo", "lapidas": "cuenco"})
	await _segundos(1.0)
	await _captura("sitios_con_las_nuevas")
	_oferta({})
	falsos.tabla = {}
	await _cuadros(2)

# ----------------------------------------------------------------- (4) el cuenco

func _el_cuenco() -> void:
	_llevar(["fuelle"])
	await _cuadros(3)
	_comprobar("(4) sin la mejora del cuenco no hay cuenco", _nuevas() != null and _nuevas().call("cuenco") == null)
	_campana(0.4, false)
	m.cuenco_lleno = false
	_llevar(["cuenco"])
	sitio = BOLA_NAVE
	await _segundos(1.0)
	var nu := _nuevas()
	var c: MeshInstance3D = nu.call("cuenco")
	_comprobar("(4) con ella, el cuenco se ve; gastado, sin oro", c != null and float(nu.call("oro")) == 0.0)
	var vacio: Array = await _foto()
	await _captura("cuenco_vacio")
	m.tras_toque(false, 0)
	_comprobar("(4) (la campanada lo llena)", bool(m.cuenco_lleno))
	await _cuadros(8)
	var a_medias := float(nu.call("oro"))
	await _segundos(1.0)
	_comprobar("(4) se llena poco a poco y del todo", a_medias > 0.02 and a_medias < 0.9 and float(nu.call("oro")) == 1.0,
		"%.2f → %.2f" % [a_medias, float(nu.call("oro"))])
	var lleno: Array = await _foto()
	await _captura("cuenco_lleno")
	var caja := Rect2(c.position.x / Nucleo.E - 12.0, c.position.z / Nucleo.E - 14.0, 24.0, 14.0)
	var dif := _cambian(lleno[0], vacio[0], lleno[1], caja)
	_comprobar("(4) en la imagen, lleno y vacío no se parecen", dif > 0.6, "%.2f" % dif)
	_comprobar("(4) y lleno es oro (más rojo que azul)", _es_oro(lleno, c.global_position - Vector3(0.0, 0.0, 0.07)))
	_comprobar("(4) y vacío no", not _es_oro(vacio, c.global_position - Vector3(0.0, 0.0, 0.07)))
	# Dónde está: debajo de las palas, en medio, a ras de suelo, y sin colisión que valga.
	var en := Vector2(c.global_position.x, c.global_position.z) / Nucleo.E
	var radio := (c.mesh as PlaneMesh).size.x * 0.5 / Nucleo.E
	_comprobar("(4) está en medio y por debajo de las palas, a ras de suelo", absf(en.x - 200.0) < 0.5 and en.y - radio >= PALAS_Y
		and en.y + radio <= 1300.0 and absf(c.global_position.y) < 0.03 and c.get_child_count() == 0
		and c.layers == Nucleo.CAPA_SIN_REFLEJO, "%s radio %.1f" % [str(en), radio])
	var palas := true
	for fl in inst.mesa.flippers:
		if fl.eje.y > 1000.0:
			for ang: float in [fl.angulo_reposo, fl.angulo_activo]:
				var punta: Vector2 = fl.eje + Vector2.from_angle(ang) * fl.longitud
				palas = palas and punta.distance_to(en) > radio + 4.0
	_comprobar("(4) no lo pisa ninguna pala", palas)
	# La bola cayendo por encima: se ve la bola, no el cuenco.
	sitio = Vector2(200.0, 1262.0)
	await _segundos(0.6)
	await _captura("cuenco_con_la_bola_cayendo")
	var con_bola: Array = await _foto()
	c.layers = 0
	await _cuadros(1)
	var sin_cuenco: Array = await _foto()
	c.layers = Nucleo.CAPA_SIN_REFLEJO
	var bola := Vector3(sitio.x * Nucleo.E, 0.12, sitio.y * Nucleo.E)
	var tapa := _dif_en(con_bola, sin_cuenco, bola, 9)
	_comprobar("(4) la bola que cae se ve por encima del cuenco", tapa < 0.10, "%.3f" % tapa)
	# Se pierde la bola: el oro da el fogonazo y se queda; luego se va.
	r.repique = 5000.0
	var perdido_antes: float = r.repique_derramado
	r.mejoras = m
	r.drena()
	_comprobar("(4) (con el cuenco lleno no se pierde repique, y se gasta)",
		r.repique_derramado == perdido_antes and r.repique == 5000.0 and not bool(m.cuenco_lleno))
	await _cuadros(6)
	_comprobar("(4) al gastarse, el oro sigue ahí y da un fogonazo", float(nu.call("oro")) == 1.0
		and float(nu.call("destello_cuenco")) > 0.6, "%.2f %.2f" % [float(nu.call("oro")), float(nu.call("destello_cuenco"))])
	await _captura("cuenco_salva_el_oro")
	await _segundos(0.45)
	_comprobar("(4) medio segundo después el oro sigue ahí", float(nu.call("oro")) > 0.95)
	await _segundos(1.4)
	_comprobar("(4) y luego se va", float(nu.call("oro")) == 0.0 and float(nu.call("destello_cuenco")) == 0.0)
	# El derrame no suelta chispas: no se ha perdido nada.
	falsos.tabla = {"sala.derrame_visible": true}
	m.cuenco_lleno = true
	r.drena()
	mn.derrame()
	await _cuadros(5)
	_comprobar("(4) con el cuenco lleno, perder la bola no suelta chispas de la campana", int(disco.call("chispas_vistas")) == 0)
	falsos.tabla = {}
	r.vela = 150.0
	r.repique = 0.0
	sitio = BOLA_NAVE
	await _segundos(2.0)
	_llevar([])
	await _cuadros(2)
	_comprobar("(4) sin la mejora, el cuenco se quita", nu.call("cuenco") == null)

func _es_oro(f: Array, p: Vector3) -> bool:
	var q := _en_imagen(f[0], f[1], p)
	var c: Color = (f[0] as Image).get_pixelv(Vector2i(q))
	return c.r > 0.45 and c.r > 1.8 * c.b and c.r > c.g

## Lo que cambia de media un cuadrado de la imagen alrededor de un punto (0 a 1).
func _dif_en(a: Array, b: Array, p: Vector3, medio: int) -> float:
	var q := Vector2i(_en_imagen(a[0], a[1], p))
	var suma := 0.0
	var k := 0
	for y in range(q.y - medio, q.y + medio + 1):
		for x in range(q.x - medio, q.x + medio + 1):
			if x < 0 or y < 0 or x >= (a[0] as Image).get_width() or y >= (a[0] as Image).get_height():
				continue
			var u: Color = (a[0] as Image).get_pixel(x, y)
			var v: Color = (b[0] as Image).get_pixel(x, y)
			suma += maxf(absf(u.r - v.r), maxf(absf(u.g - v.g), absf(u.b - v.b)))
			k += 1
	return suma / maxf(k, 1.0)

# ----------------------------------------------------------------- (5) el pabilo

## La llama del cirio: cuánto de apagada está la de siempre.
func _apagada() -> float:
	return (cand.get("_mm_llamas") as MultiMesh).get_instance_custom_data(0).b

func _el_pabilo() -> void:
	_llevar(["pabilo"])
	await _segundos(0.5)
	_comprobar("(5) llevándola pero sin raíl, la llama es la de siempre", _apagada() == 0.0 and not bool(cand.call("quieta_a_la_vista")), "%.2f" % _apagada())
	await _captura("pabilo_arde")
	var arde: Array = await _foto()
	await _cuadros(9)
	var arde2: Array = await _foto()
	m.al_entrar()
	_comprobar("(5) (al entrar en un raíl, guarda)", bool(m.pabilo_guarda))
	await _segundos(0.5)
	_comprobar("(5) guardando: la de siempre se apaga y sale la quieta", _apagada() == 1.0 and bool(cand.call("quieta_a_la_vista")))
	_comprobar("(5) y es una sola llama más, colgada con el candelero", _llamados(root, "LlamaGuardada") == 1
		and (cand.get("_mios") as Array)[0].get_parent() == (cand.get("_mios") as Array).back().get_parent())
	await _captura("pabilo_guarda")
	var guarda: Array = await _foto()
	await _cuadros(9)
	var guarda2: Array = await _foto()
	var alto: float = 0.20 + float(cand.get("_alto_visto"))
	var lado := 34
	var arriba: Vector2 = cand.call("_a_pantalla", Vector3(0.0, alto + 0.045, 0.0))
	var se_mueve := _dif_px(arde[0], arde2[0], arriba, lado)
	var quieta := _dif_px(guarda[0], guarda2[0], arriba, lado)
	print("sonda_nuevas: (5) lo que se mueve la llama en 9 fotogramas: ardiendo %.4f · guardada %.4f" % [se_mueve, quieta])
	_comprobar("(5) en la imagen, la que arde se mueve y la guardada no", quieta < 0.25 * se_mueve and se_mueve > 0.01,
		"%.4f / %.4f" % [quieta, se_mueve])
	var ca := _color_medio(arde[0], arriba, lado)
	var cg := _color_medio(guarda[0], arriba, lado)
	print("sonda_nuevas: (5) color medio de la llama: ardiendo %s · guardada %s" % [str(ca), str(cg)])
	_comprobar("(5) y es fría: más azul que roja, y la de siempre al revés", cg.b > cg.r and ca.r > ca.b)
	var gi := (cand.get("_mios") as Array).back() as VisualInstance3D
	gi.layers = 0
	await _cuadros(1)
	var sin_ella: Array = await _foto()
	gi.layers = Nucleo.CAPA_SIN_REFLEJO
	var se_ve := _dif_px(guarda2[0], sin_ella[0], arriba, lado)
	print("sonda_nuevas: (5) lo que pone en la imagen la llama guardada: %.4f" % se_ve)
	_comprobar("(5) y se ve (no es que no haya llama)", se_ve > 0.03, "%.4f" % se_ve)
	# Vela baja: guardando no tiembla.
	r.vela = 10.0
	await _segundos(1.0)
	var tiembla := false
	for _k in 10:
		await _cuadros(1)
		tiembla = tiembla or _apagada() < 1.0
	_comprobar("(5) con la vela baja, guardando, tampoco tiembla", not tiembla)
	await _captura("pabilo_guarda_vela_baja")
	r.vela = 150.0
	m.al_salir()
	await _segundos(0.6)
	_comprobar("(5) al salir del raíl, la llama vuelve y la quieta se va", _apagada() == 0.0 and not bool(cand.call("quieta_a_la_vista")))
	# Escondido el candelero, no asoma; y con la vela apagada, tampoco.
	m.al_entrar()
	await _segundos(0.4)
	var la_quieta := (cand.get("_mios") as Array).back() as Node3D
	var antes := la_quieta.name == &"LlamaGuardada" and la_quieta.is_visible_in_tree()
	mn.ver_candelero(false)
	_comprobar("(5) con el candelero escondido no asoma", antes and not la_quieta.is_visible_in_tree())
	mn.ver_candelero(true)
	r.terminada = true
	await _segundos(0.5)
	_comprobar("(5) con la vela apagada no hay llama, ni la quieta", not bool(cand.call("quieta_a_la_vista")) and _apagada() == 1.0)
	r.terminada = false
	m.al_salir()
	mn.reiniciar_noche()
	r.encendida = true
	r.vela = 150.0
	await _segundos(1.5)

func _color_medio(img: Image, donde: Vector2, lado: int) -> Color:
	var q := Vector2i(Vector2(img.get_size()) * donde)
	var suma := Color(0, 0, 0)
	var k := 0
	for y in range(q.y - lado, q.y + lado):
		for x in range(q.x - lado / 2, q.x + lado / 2):
			if x >= 0 and y >= 0 and x < img.get_width() and y < img.get_height():
				suma += img.get_pixel(x, y)
				k += 1
	return suma / maxf(k, 1.0)

func _dif_px(a: Image, b: Image, donde: Vector2, lado: int) -> float:
	var q := Vector2i(Vector2(a.get_size()) * donde)
	var suma := 0.0
	var k := 0
	for y in range(q.y - lado, q.y + lado):
		for x in range(q.x - lado / 2, q.x + lado / 2):
			if x >= 0 and y >= 0 and x < a.get_width() and y < a.get_height():
				var u := a.get_pixel(x, y)
				var v := b.get_pixel(x, y)
				suma += maxf(absf(u.r - v.r), maxf(absf(u.g - v.g), absf(u.b - v.b)))
				k += 1
	return suma / maxf(k, 1.0)

# ----------------------------------------------------------------- (6) los tres golpes

func _encendidas() -> int:
	var k := 0
	for mi: MeshInstance3D in _nuevas().call("marcas"):
		if float((mi.material_override as ShaderMaterial).get_shader_parameter("aro")) == 0.0:
			k += 1
	return k

func _los_tres_golpes() -> void:
	_llevar(["fuelle", "tres_golpes"])
	m.golpes_tres = 0
	await _segundos(0.5)
	var nu := _nuevas()
	var ma: Array = nu.call("marcas")
	_comprobar("(6) tres marcas junto a la vela, ninguna encendida", ma.size() == 3 and _encendidas() == 0, "%d %d" % [ma.size(), _encendidas()])
	var ficha: MeshInstance3D = (mej.call("fichas_vistas") as Array)[1]
	var en_su_sitio: bool = ma.size() == 3
	for k in ma.size():
		var p: Vector3 = (ma[k] as Node3D).position - ficha.position
		en_su_sitio = en_su_sitio and absf(p.x) < 0.001 and p.y > 0.03 + 0.02 * k and p.y < 0.13
	_comprobar("(6) encima de su ficha, de abajo arriba", en_su_sitio)
	for van in [1, 2]:
		m.al_campanada(100.0)
		await _segundos(0.4)
		_comprobar("(6) campanada %d: %d encendidas" % [van, van], int(m.golpes_tres) == van and _encendidas() == van,
			"%d · %d" % [int(m.golpes_tres), _encendidas()])
		_comprobar("(6) campanada %d: todavía sin onda" % van, (nu.call("ondas") as Array).is_empty())
		await _captura("tres_golpes_van_%d" % van)
	var flojo := _fuerza(ma[2])
	var de_mas: float = m.al_campanada(100.0)
	m.tercera_dada(de_mas)
	await _cuadros(8)
	_comprobar("(6) la tercera: las tres a la vez, con más luz", _encendidas() == 3 and _fuerza(ma[2]) > 5.0 * flojo
		and _fuerza(ma[0]) > 2.4, "%d · %.2f" % [_encendidas(), _fuerza(ma[2])])
	_comprobar("(6) y la onda en las dos campanas del suelo", (nu.call("ondas") as Array).size() == 2)
	await _cuadros(8)
	await _captura("tres_golpes_la_tercera")
	await _mirar_en_el_disco("(6) la onda", "ondas")
	await _segundos(1.2)
	_comprobar("(6) y vuelta a empezar: ninguna encendida ni onda", _encendidas() == 0 and (nu.call("ondas") as Array).is_empty())
	_llevar(["fuelle"])
	await _cuadros(2)
	_comprobar("(6) sin la mejora, sin marcas", (nu.call("marcas") as Array).is_empty())

## Lo de la campana del suelo se ve en la imagen: con ello y sin ello.
func _mirar_en_el_disco(que: String, cual: String) -> void:
	var planos: Array = _nuevas().call(cual)
	if planos.is_empty():
		_comprobar("%s se ve en la imagen" % que, false, "no hay")
		return
	var con: Array = await _foto()
	for mi: MeshInstance3D in planos:
		mi.layers = 0
	var sin: Array = await _foto()
	for mi: MeshInstance3D in planos:
		mi.layers = Nucleo.CAPA_SIN_REFLEJO
	var dif := _cambian(con[0], sin[0], con[1], Rect2(125.0, 1053.0, 150.0, 150.0))
	print("sonda_nuevas: %s · píxeles que cambian en la campana: %.1f %%" % [que, dif * 100.0])
	_comprobar("%s se ve en la imagen" % que, dif > 0.03, "%.3f" % dif)

# ----------------------------------------------------------------- (7) el fuelle

func _el_fuelle() -> void:
	_llevar(["fuelle"])
	await _segundos(0.6)
	var nu := _nuevas()
	_comprobar("(7) sin entrada, sin soplo", (nu.call("soplos") as Array).is_empty())
	m.fuelle_carga(0.0)
	await _cuadros(4)
	_comprobar("(7) una entrada que no carga de más no sopla", (nu.call("soplos") as Array).is_empty())
	m.fuelle_carga(0.4)
	await _cuadros(8)
	var so: Array = nu.call("soplos")
	_comprobar("(7) una que sí: el soplo, en las dos campanas del suelo", so.size() == 2, "%d" % so.size())
	await _captura("fuelle_sopla")
	await _cuadros(4)
	await _captura("fuelle_sopla_despues")
	await _mirar_en_el_disco("(7) el soplo", "soplos")
	await _segundos(0.6)
	_comprobar("(7) y se acaba", (nu.call("soplos") as Array).is_empty())
	# En el piso de arriba.
	sitio = BOLA_ABSIDE
	await _segundos(2.5)
	m.fuelle_carga(0.4)
	await _cuadros(10)
	await _captura("fuelle_sopla_piso_de_arriba")
	sitio = BOLA_NAVE
	await _segundos(3.0)

# ----------------------------------------------------------------- (8) la pausa

func _todo() -> String:
	var nu := _nuevas()
	var a := [nu.call("oro"), nu.call("destello_cuenco")]
	for mi: MeshInstance3D in (nu.call("ondas") as Array) + (nu.call("soplos") as Array):
		a.append((mi.material_override as ShaderMaterial).get_shader_parameter("u"))
	for mi: MeshInstance3D in (nu.call("marcas") as Array) + (mej.call("fichas_vistas") as Array):
		a.append(_estado_ficha(mi))
	return str(a)

func _en_la_pausa() -> void:
	_llevar(["cuenco", "fuelle", "tres_golpes"])
	m.cuenco_lleno = true
	await _segundos(1.0)
	m.al_drenar(10.0)
	await _segundos(0.9)
	m.fuelle_carga(0.4)
	m.tercera_dada(100.0)
	await _cuadros(8)
	var antes: int = inst._estado
	inst._estado = inst.Estado.PAUSA
	await _cuadros(2)
	var a := _todo()
	var nu := _nuevas()
	_comprobar("(8) (hay algo a medias de todo)", (nu.call("ondas") as Array).size() == 2 and (nu.call("soplos") as Array).size() == 2
		and float(nu.call("oro")) > 0.0 and float(nu.call("oro")) < 1.0, a)
	await _segundos(0.7)
	_comprobar("(8) en la pausa no se mueve nada", _todo() == a)
	inst._estado = antes
	await _cuadros(4)
	_comprobar("(8) y al seguir, sigue", _todo() != a)
	await _segundos(1.5)

# ----------------------------------------------------------------- (14) más claro

func _filas() -> Array:
	return mej.call("filas_vela_vistas")

func _letras() -> String:
	return "".join((mej.call("letras_vistas") as Array).map(func(l: Label3D) -> String: return l.text))

## Coge la VELA: del sitio encendido a llevarla, con lo que quede encendido.
func _coger_vela(queda: Dictionary = {}) -> void:
	_llevar([])
	_oferta({"catacumba": "vela"})
	await _segundos(0.5)
	_llevar(["vela"])
	_oferta(queda)

func _mas_claro() -> void:
	r.mejoras = m
	falsos.tabla = {}
	sitio = BOLA_NAVE
	_llevar(["braseros", "vela", "lapidas", "cuenco"])
	_oferta({})
	await _segundos(1.0)
	_comprobar("(14) apagado: ni una luz de fila ni una letra en toda la escena", _cuantos(["MejoraFilaVela", "MejoraLetra"]) == [0, 0],
		str(_cuantos(["MejoraFilaVela", "MejoraLetra"])))
	# Un mundo nuevo con la VELA ya cogida: se crean, y no se encienden.
	var creados := int(mej.call("creados"))
	falsos.tabla = {"ayuda.mas_claro": true}
	await _cuadros(3)
	_comprobar("(14) encendido: seis luces de fila y ninguna más", int(mej.call("creados")) == creados + 6
		and _cuantos(["MejoraFilaVela", "MejoraLetra"]) == [6, 4], "%d → %d · %s" % [creados, int(mej.call("creados")), str(_cuantos(["MejoraFilaVela", "MejoraLetra"]))])
	_comprobar("(14) encender la línea con la VELA cogida de antes no las enciende", _filas().is_empty())
	# Y un dibujo nuevo a mitad de noche (se cambian los gráficos), con la VELA ya cogida.
	_llevar(["vela"])
	var otro: Object = (mej.get_script() as GDScript).new()
	otro.call("montar", mn)
	var lucen := 0
	for _k in 3:
		otro.call("actualizar", 1.0 / 60.0)
		lucen += (otro.call("filas_vela_vistas") as Array).size()
	_comprobar("(14) ni un mundo nuevo", (otro.get("_filas_vela") as Array).size() == 6 and lucen == 0, "%d · %d" % [(otro.get("_filas_vela") as Array).size(), lucen])
	for n: Node in otro.get("_mios"):
		n.queue_free()
	otro = null
	await _cuadros(2)
	await _las_letras()
	await _la_luz_de_las_filas()
	falsos.tabla = {}
	_llevar([])
	await _cuadros(2)

func _las_letras() -> void:
	var todas := {}
	for juego: Array in [["braseros", "vela", "lapidas", "cuenco"], ["cuenco", "fuelle", "pabilo", "tres_golpes"], ["lapidas"]]:
		_llevar(juego)
		await _cuadros(3)
		var espera: String = {"braseros": "BVLC", "cuenco": "CFPT", "lapidas": "L"}[juego[0]]
		_comprobar("(14) con %s, una letra por ficha y la suya" % str(juego), _letras() == espera, _letras())
		for c in espera:
			todas[c] = true
		var bien := true
		var ls: Array = mej.call("letras_vistas")
		var fs: Array = mej.call("fichas_vistas")
		for k in mini(ls.size(), fs.size()):
			var l: Label3D = ls[k]
			bien = bien and l.get_parent() == fs[k] and l.layers == Nucleo.CAPA_SIN_REFLEJO and l.position.z > 0.0 and l.position.length() < 0.01
		_comprobar("(14) cada una colgada de su ficha, delante de ella", bien and ls.size() == fs.size())
	_comprobar("(14) las siete letras son distintas", todas.size() == 7, str(todas.keys()))
	_llevar(["braseros", "vela", "lapidas", "cuenco"])
	await _segundos(0.5)
	var con: Array = await _foto()
	var letras: Array = mej.call("letras_vistas")
	for l: Label3D in letras:
		l.layers = 0
	var sin: Array = await _foto()
	for l: Label3D in letras:
		l.layers = Nucleo.CAPA_SIN_REFLEJO
	var menos := 1.0
	for f: MeshInstance3D in mej.call("fichas_vistas"):
		menos = minf(menos, _dif_px(con[0], sin[0], cand.call("_a_pantalla", f.position), 10))
	print("sonda_nuevas: (14) lo que pone en la imagen la letra que menos: %.3f" % menos)
	_comprobar("(14) las cuatro se ven en la imagen", letras.size() == 4 and menos > 0.05, "%.3f" % menos)
	await _captura("fichas_con_letra")
	falsos.tabla = {}
	await _cuadros(2)
	_comprobar("(14) apagado otra vez, las fichas se quedan y las letras se van", _letras() == "" and (mej.call("fichas_vistas") as Array).size() == 4)
	falsos.tabla = {"ayuda.mas_claro": true}
	await _cuadros(2)

## Las que más se han visto a la vez en `s` segundos.
func _las_mas(s: float) -> int:
	var n := 0
	await _cuadros(1)
	for _k in int(s * 60.0):
		await _cuadros(1)
		n = maxi(n, _filas().size())
	return n

func _la_luz_de_las_filas() -> void:
	_llevar([])
	await _cuadros(2)
	_oferta({"catacumba": "vela"})
	await _segundos(1.0)
	_comprobar("(14) mientras la VELA se ofrece, las filas no lucen", _filas().is_empty())
	_llevar(["vela"])
	_oferta({})
	await _cuadros(2)
	var luces := _filas()
	_comprobar("(14) al cogerla lucen las seis", luces.size() == 6, "%d" % luces.size())
	if luces.size() < 6:
		return
	var estado_antes: int = inst._estado
	# Dónde: las tres LÁPIDAS y los tres ESCUDOS (estos, 10 px a la izquierda), escritos con la mesa.
	var mal := []
	for k in 6:
		var mi: MeshInstance3D = luces[k]
		var c: Vector2 = inst.mesa.bancos[k / 3][k % 3].centro() - Vector2(10.0 if k > 2 else 0.0, 0.0)
		if Vector2(mi.global_position.x, mi.global_position.z).distance_to(c * Nucleo.E) > 0.001 or absf(mi.global_position.y - 0.020) > 0.001 \
				or not _color_de_luz(mi).is_equal_approx(m.color_de("vela")) or mi.layers != Nucleo.CAPA_SIN_REFLEJO \
				or mi.cast_shadow != GeometryInstance3D.SHADOW_CASTING_SETTING_OFF or mi.get_child_count() > 0:
			mal.append([k, mi.global_position, _color_de_luz(mi)])
	_comprobar("(14) cada una en su diana, lila, a ras del suelo y sin sombra", mal.is_empty(), str(mal))
	await _segundos(1.0)
	# En la pausa: quietas, y su reloj no corre (más rato del que duran).
	inst._estado = inst.Estado.PAUSA
	await _cuadros(2)
	var va: Array = await _se_ven_todas(luces.map(func(mi: MeshInstance3D) -> String: return String(mi.name)))
	_comprobar("(14) y se ven las seis en la imagen", (va[0] as Array).is_empty(), str(va))
	await _captura("filas_de_la_vela")
	var fuerza := _fuerza(luces[0])
	await _segundos(6.5)
	_comprobar("(14) en la pausa no corren: tras 6,5 s siguen las seis, igual", _filas().size() == 6 and _fuerza(luces[0]) == fuerza, "%d" % _filas().size())
	inst._estado = estado_antes
	await _segundos(3.6)
	_comprobar("(14) a los 4,6 s, enteras", _filas().size() == 6 and _fuerza(luces[5]) == fuerza, "%d · %.2f" % [_filas().size(), _fuerza(luces[5])])
	await _segundos(0.9)
	_comprobar("(14) a los 5,5 s se están yendo", _filas().size() == 6 and _fuerza(luces[0]) < 0.8 * fuerza and _fuerza(luces[0]) > 0.2 * fuerza,
		"%d · %.2f de %.2f" % [_filas().size(), _fuerza(luces[0]), fuerza])
	await _segundos(1.0)
	_comprobar("(14) a los 6,5 s no queda ninguna", _filas().is_empty(), "%d" % _filas().size())
	await _segundos(1.0)
	_comprobar("(14) y no vuelven solas", _filas().is_empty())
	# Con otra oferta abierta no salen, ni cuando se cierra: parecerían de la otra mejora.
	await _coger_vela({"lapidas": "lapidas"})
	var antes_de := 0
	for _k in 130:
		await _cuadros(1)
		antes_de = maxi(antes_de, _filas().size())
	_comprobar("(14) con otra oferta abierta no lucen", antes_de == 0, "%d" % antes_de)
	_oferta({})
	_comprobar("(14) ni al cerrarse", await _las_mas(1.0) == 0)
	await _coger_vela()
	await _segundos(0.5)
	var lucian := _filas().size()
	_oferta({"coro": "braseros"})
	await _cuadros(2)
	_comprobar("(14) si se abre otra a medias, se van", lucian == 6 and _filas().is_empty(), "%d" % lucian)
	_oferta({})
	_comprobar("(14) y al cerrarse no vuelven", await _las_mas(1.0) == 0)
	# Con las filas sin dar vela no hay nada que señalar.
	var da: float = m.vela_fila
	m.vela_fila = 0.0
	await _coger_vela()
	_comprobar("(14) con vela_fila = 0 no lucen", await _las_mas(1.0) == 0)
	m.vela_fila = da
	# LA NOCHE ACABADA: la vela se apaga con la VELA recién cogida, con otra oferta en cola y sin ella; y dejada.
	for x: Array in [[{"lapidas": "lapidas"}, false], [{}, false], [{}, true]]:
		await _coger_vela(x[0])
		await _segundos(0.5)
		lucian = _filas().size()
		if x[1]:
			mej.call("olvidar_filas")
		else:
			r.terminada = true
		_oferta({})
		var quedan := await _las_mas(7.0)
		_comprobar("(14) acabada la noche con la VELA recién cogida (oferta %s, dejada %s), ninguna" % [str(x[0]), str(x[1])],
			lucian == (6 if (x[0] as Dictionary).is_empty() else 0) and quedan == 0, "%d · %d" % [lucian, quedan])
		r.terminada = false
	# Coger otra mejora no las enciende.
	_llevar(["vela", "braseros"])
	await _cuadros(3)
	_comprobar("(14) coger otra mejora no las enciende", _filas().is_empty())
	# Apagar la línea a medias, y otra noche.
	await _coger_vela()
	await _segundos(0.5)
	var habia := _filas().size()
	falsos.tabla = {}
	await _cuadros(2)
	var sin := _filas().size()
	falsos.tabla = {"ayuda.mas_claro": true}
	await _cuadros(3)
	_comprobar("(14) apagada la línea a medias se van, y no vuelven al encenderla", habia == 6 and sin == 0 and _filas().is_empty(), "%d %d %d" % [habia, sin, _filas().size()])
	await _coger_vela()
	await _segundos(0.5)
	habia = _filas().size()
	r.reiniciar()
	mn.reiniciar_noche()
	r.encendida = true
	r.vela = 150.0
	var siguen := 0
	for _k in 30:
		await _cuadros(1)
		siguen += _filas().size()
	_comprobar("(14) otra noche empieza sin ellas", habia == 6 and siguen == 0, "%d · %d" % [habia, siguen])
	await _coger_vela()
	await _cuadros(2)
	_comprobar("(14) y al coger la VELA en esa noche, vuelven a lucir", _filas().size() == 6)
	await _segundos(6.5)

# ----------------------------------------------------------------- (13) el ábside encendido

## La fuerza de cada luz del ábside a la vista.
func _luces_abside() -> Dictionary:
	var d := {}
	for mi: MeshInstance3D in root.find_children("Abside*", "MeshInstance3D", true, false):
		if mi.is_visible_in_tree():
			d[String(mi.name)] = _fuerza(mi)
	return d

## ¿Se ve cada una de estas luces en la imagen? Con ella y sin ella: [las que no, lo menos que cambia].
func _se_ven_todas(nombres: Array) -> Array:
	var no := []
	var menos := 1.0
	for nombre: String in nombres:
		var mi: MeshInstance3D = root.find_child(nombre, true, false)
		var con: Array = await _foto()
		mi.layers = 0
		var sin: Array = await _foto()
		mi.layers = Nucleo.CAPA_SIN_REFLEJO
		var medio := (mi.mesh as PlaneMesh).size.x / Nucleo.E * 0.5
		var en := Vector2(mi.position.x, mi.position.z) / Nucleo.E
		var cambia := _cambian_poco(con[0], sin[0], con[1], mi.global_position.y, Rect2(en - Vector2.ONE * medio, Vector2.ONE * medio * 2.0))
		print("sonda_nuevas: (13) %s · píxeles de su sitio que cambian: %.1f %%" % [nombre, cambia * 100.0])
		menos = minf(menos, cambia)
		if cambia < 0.10:
			no.append(nombre)
	return [no, menos]

## Como `_cambian`, a la altura que se diga y contando también lo que se aclara poco (un charco).
func _cambian_poco(a: Image, b: Image, cam: Camera3D, alto: float, caja: Rect2) -> float:
	var q := Rect2(_en_imagen(a, cam, Vector3(caja.position.x * Nucleo.E, alto, caja.position.y * Nucleo.E)), Vector2.ZERO)
	for p: Vector2 in [caja.end, Vector2(caja.position.x, caja.end.y), Vector2(caja.end.x, caja.position.y)]:
		q = q.expand(_en_imagen(a, cam, Vector3(p.x * Nucleo.E, alto, p.y * Nucleo.E)))
	var n := 0
	var k := 0
	for y in range(maxi(int(q.position.y), 0), mini(int(q.end.y) + 1, a.get_height())):
		for x in range(maxi(int(q.position.x), 0), mini(int(q.end.x) + 1, a.get_width())):
			var u := a.get_pixel(x, y)
			var v := b.get_pixel(x, y)
			n += 1
			k += 1 if (u.r - v.r) + (u.g - v.g) + (u.b - v.b) > 0.12 else 0
	return float(k) / maxf(n, 1.0)

func _el_abside_encendido() -> void:
	# Los sitios y las alturas, escritos a mano (px de mesa): el RELICARIO, en la isla.
	var sitios := {"AbsideLuzTorno": Vector2(84.0, 318.0), "AbsideLuzRelicario": Vector2(336.0, 356.0), "AbsideLuzAltar": Vector2(250.0, 424.0)}
	for k in 3:
		sitios["AbsideLuzIncensario%d" % k] = inst.mesa.bumpers[3 + k]
	for k in inst.mesa.bancos[2].size():
		sitios["AbsideLuzExvotos%d" % k] = inst.mesa.bancos[2][k].centro()
	var guion := func() -> String: return (mn.modulos["abside"].get_script() as Script).resource_path
	var tramo_antes: Dictionary = inst._tramo
	var estado_antes: int = inst._estado
	sitio = BOLA_NAVE
	# Como en una noche: la escena pide el aro solo jugando.
	inst._tramo = {"modo": "noche", "clave": "noche1", "segundos": 0.0}
	inst._estado = inst.Estado.JUGANDO
	_campana(0.0, false)
	r.en_saque = false
	r.subir_vale = 1.0
	await _segundos(0.5)
	_comprobar("(13) apagado: las luces del ábside son las de la mesa grande", guion.call() == "res://cripta3d/grande/mundo/abside.gd", guion.call())
	_comprobar("(13) y no hay ni un nodo de lo nuevo en toda la escena", root.find_children("Abside*", "", true, false).is_empty(),
		str(root.find_children("Abside*", "", true, false)))
	r.subir_vale = 3.0
	await _segundos(1.5)
	_comprobar("(13) encendido y abajo: solo el aro de la ESCALINATA", _luces_abside().keys() == ["AbsideAro"], str(_luces_abside()))
	var aro: MeshInstance3D = root.find_child("AbsideAro", true, false)
	var en := Vector2(aro.global_position.x, aro.global_position.z) / Nucleo.E
	_comprobar("(13) en su boca, a ras del suelo", en.distance_to(Vector2(208.0, 856.0)) < 0.1 and absf(aro.global_position.y - 0.018) < 0.001,
		"%s · %.3f" % [str(en), aro.global_position.y])
	var va: Array = await _se_ven_todas(["AbsideAro"])
	_comprobar("(13) y se ve en la imagen", (va[0] as Array).is_empty(), str(va))
	await _captura("abside_aro")
	var alto := 0.0
	var bajo := INF
	for _k in 125:
		await _cuadros(1)
		alto = maxf(alto, _fuerza(aro))
		bajo = minf(bajo, _fuerza(aro))
	_comprobar("(13) late, sin apagarse del todo", bajo > 0.4 * alto and bajo < 0.7 * alto, "%.2f a %.2f" % [bajo, alto])
	inst._estado = inst.Estado.PAUSA
	await _cuadros(2)
	var quieto := str(_luces_abside())
	await _segundos(0.7)
	_comprobar("(13) en la pausa el aro se queda, quieto", str(_luces_abside()) == quieto and quieto.contains("AbsideAro"), quieto)
	inst._estado = inst.Estado.JUGANDO
	# Arriba, encendido.
	r._poner_abside(true)
	sitio = BOLA_ABSIDE
	await _segundos(2.5)
	var luces := _luces_abside()
	_comprobar("(13) encendido y arriba: una luz por pieza y la boca del ALTAR, y ninguna más", luces.size() == sitios.size() and luces.has_all(sitios.keys()), str(luces.keys()))
	var mal := []
	for nombre: String in sitios:
		var mi: MeshInstance3D = root.find_child(nombre, true, false)
		var suelo: float = mn.altura_capa(inst.mesa.altar.capa) if nombre == "AbsideLuzRelicario" else 0.0
		if Vector2(mi.global_position.x, mi.global_position.z).distance_to(sitios[nombre] * Nucleo.E) > 0.001 or absf(mi.global_position.y - suelo - 0.018) > 0.001 \
				or mi.layers != Nucleo.CAPA_SIN_REFLEJO or mi.cast_shadow != GeometryInstance3D.SHADOW_CASTING_SETTING_OFF or mi.get_child_count() > 0:
			mal.append([nombre, mi.global_position])
	_comprobar("(13) cada una en su pieza y a ras de su suelo, sin sombra, sin reflejo y sin nada que choque", mal.is_empty(), str(mal))
	var isla: MeshInstance3D = root.find_child("AbsideLuzRelicario", true, false)
	_comprobar("(13) la del RELICARIO, en lo alto de la isla", isla.global_position.y > 0.3, "%.3f" % isla.global_position.y)
	va = await _se_ven_todas(sitios.keys())
	_comprobar("(13) y se ven todas en la imagen", (va[0] as Array).is_empty(), str(va))
	await _captura("abside_encendido")
	var antes := str(_luces_abside())
	await _segundos(0.7)
	_comprobar("(13) no laten", str(_luces_abside()) == antes)
	inst._estado = inst.Estado.PAUSA
	await _segundos(0.7)
	_comprobar("(13) y en la pausa siguen igual", str(_luces_abside()) == antes)
	_comprobar("(13) encendido, las luces de siempre del ábside siguen siendo las suyas", guion.call() == "res://cripta3d/grande/mundo/abside.gd", guion.call())
	# Otra noche: no queda nada (`reiniciar` apaga sin avisar).
	inst._estado = estado_antes
	inst._tramo = tramo_antes
	r.reiniciar()
	mn.reiniciar_noche()
	var ya := _luces_abside().size()
	await _cuadros(5)
	_comprobar("(13) otra noche: ninguna a la vista", ya == 0 and _luces_abside().is_empty(), "%d · %s" % [ya, str(_luces_abside())])
	r.subir_vale = 1.0
	r.encendida = true
	sitio = BOLA_NAVE

# ----------------------------------------------------------------- (11) al cerrar

## El dibujo de las mejoras y el de las cuatro nuevas se nombran el uno al otro: si se agarran
## los dos, no se sueltan nunca (ni sus luces, ni la letra), y cada mundo nuevo deja otro.
func _al_cerrar() -> void:
	var casa: WeakRef = weakref(mej)
	var suyas: WeakRef = weakref(_nuevas())
	var escena := inst
	mej = null
	cand = null
	disco = null
	mn = null
	inst = null
	escena.queue_free()
	for _k in 5:
		await process_frame
	_comprobar("(11) al cerrar la escena se suelta el dibujo de las mejoras", casa.get_ref() == null and suyas.get_ref() == null,
		"%s · %s" % [str(casa.get_ref()), str(suyas.get_ref())])

# ----------------------------------------------------------------- (10) la noche acabada

func _noche_acabada() -> void:
	_llevar(["cuenco", "tres_golpes"])
	m.cuenco_lleno = true
	sitio = BOLA_NAVE
	await _segundos(1.0)
	var nu := _nuevas()
	_comprobar("(10) (el cuenco está lleno)", float(nu.call("oro")) == 1.0)
	r.repique = 5000.0
	r.vela = 2.0
	r.drena()
	_comprobar("(10) (esa bola apaga la vela)", bool(r.terminada))
	# Las reglas pueden callarse el aviso; aunque llegue, no se enseña.
	m.cuenco_lleno = false
	m.mejora_actua.emit("cuenco", 5000.0)
	m.mejora_actua.emit("tres_golpes", 5000.0)
	var f: Array = mej.call("fichas_vistas")
	var late := 1.0
	var fogonazo := 0.0
	var ondas := 0
	for _k in 40:
		await _cuadros(1)
		for mi: MeshInstance3D in f:
			late = maxf(late, mi.transform.basis.get_scale().x)
		fogonazo = maxf(fogonazo, float(nu.call("destello_cuenco")))
		ondas = maxi(ondas, (nu.call("ondas") as Array).size())
		if _k == 6:
			await _captura("noche_acabada_con_el_cuenco")
	_comprobar("(10) con la vela apagada ninguna ficha late", f.size() == 2 and late < 1.001, "%d · ×%.2f" % [f.size(), late])
	_comprobar("(10) ni el oro da el fogonazo de «salvado», ni sale la onda", fogonazo == 0.0 and ondas == 0,
		"%.2f · %d" % [fogonazo, ondas])
	await _segundos(0.8)
	_comprobar("(10) y el oro se va", float(nu.call("oro")) == 0.0, "%.2f" % float(nu.call("oro")))
	r.reiniciar()
	mn.reiniciar_noche()
	r.encendida = true
	r.vela = 150.0
	await _segundos(1.0)

# ----------------------------------------------------------------- (9) otra noche

func _otra_noche() -> void:
	_llevar(["cuenco", "fuelle", "pabilo", "tres_golpes"])
	m.cuenco_lleno = true
	m.al_entrar()
	await _segundos(1.0)
	await _captura("las_cuatro_a_la_vez")
	var creados := int(mej.call("creados"))
	# Lo que estaba a medias al dejar la noche: ni el soplo ni la onda siguen en la portada.
	m.fuelle_carga(0.4)
	m.tercera_dada(100.0)
	await _cuadros(4)
	var nu := _nuevas()
	var habia: bool = (nu.call("ondas") as Array).size() == 2 and (nu.call("soplos") as Array).size() == 2
	r.reiniciar()
	mn.reiniciar_noche()
	r.encendida = true
	var siguen := 0
	for _k in 15:
		await _cuadros(1)
		siguen += (nu.call("ondas") as Array).size() + (nu.call("soplos") as Array).size()
	_comprobar("(9) el soplo y la onda que estaban a medias no pasan a la otra noche", habia and siguen == 0,
		"había %s · %d" % [str(habia), siguen])
	_comprobar("(9) otra noche: sin fichas, sin cuenco, sin marcas y con la llama de siempre",
		(mej.call("fichas_vistas") as Array).is_empty() and nu.call("cuenco") == null and (nu.call("marcas") as Array).is_empty()
		and not bool(cand.call("quieta_a_la_vista")))
	_llevar(["cuenco"])
	await _cuadros(2)
	_comprobar("(9) y si se vuelve a coger, no se crea otra vez", int(mej.call("creados")) == creados and nu.call("cuenco") != null)
	# Las cuatro a la vez y todo lo suyo a la vista; se apagan las mejoras y no queda nada.
	_llevar(["cuenco", "fuelle", "pabilo", "tres_golpes"])
	m.cuenco_lleno = true
	m.al_entrar()
	await _segundos(0.6)
	m.fuelle_carga(0.4)
	m.tercera_dada(100.0)
	await _cuadros(4)
	var con := _a_la_vista()
	r.mejoras = null
	await _cuadros(3)
	var sin := _a_la_vista()
	await _segundos(0.6)
	var quieta := bool(cand.call("quieta_a_la_vista"))
	_comprobar("(9) (estaba todo a la vista: fichas, marcas, soplos, ondas, cuenco, todas las luces y la llama guardada)",
		con == [4, 3, 2, 2, 1, 12, 1], str(con))
	_comprobar("(9) con las mejoras apagadas no se ve nada de las nuevas", sin.slice(0, 6) == [0, 0, 0, 0, 0, 0], str(sin))
	_comprobar("(9) ni la llama guardada", not quieta and _apagada() == 0.0)

## Lo que se ve de las cuatro: fichas, marcas, soplos, ondas, cuenco, todas las luces de las
## mejoras juntas, y la llama guardada.
func _a_la_vista() -> Array:
	var nu := _nuevas()
	return [(mej.call("fichas_vistas") as Array).size(), (nu.call("marcas") as Array).size(), (nu.call("soplos") as Array).size(),
		(nu.call("ondas") as Array).size(), 1 if nu.call("cuenco") != null else 0, int((mej.call("contar") as Dictionary)["llamadas"]),
		1 if bool(cand.call("quieta_a_la_vista")) else 0]

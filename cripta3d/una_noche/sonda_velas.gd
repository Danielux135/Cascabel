extends SceneTree

## LA SONDA DE LAS VELAS QUE SE QUEDAN ENCENDIDAS (`mundo/velas_sala.gd`). Abre la
## escena de mirar la sala (`ver_sala.tscn`: la mesa, la sala y la cámara de jugar, con
## la bola clavada) y le va dando cera. Comprueba:
##
##   1. CON 0 NO HAY NADA: ni un nodo más en el mundo.
##   2. CON n HAY n LLAMAS hasta el tope de las chicas, encendidas del todo, dentro de
##      la pantalla con la cámara de jugar (con la bola en el centro y a los dos
##      lados), sin caer detrás del borde de la mesa ni del candelero. Y SE DIBUJAN: en
##      la imagen, donde toca cada llama luce mucho más que con 0.
##   3. EL SITIO DE CADA UNA NO CAMBIA al encender otra, y ENCENDER UNA NO REHACE LAS
##      ANTERIORES: el mismo nodo, y se escribe una sola vela.
##   4. DE AHÍ EN ADELANTE, CIRIOS: uno por cada 5 de cera, que crece con cada una; con
##      150 y con 300 hay muchas más; con una barbaridad no revienta.
##   5. CON MENOS CERA (otra persona) se quedan las que tocan; con 0, ninguna.
##   6. UNA GANADA A MITAD DE LA NOCHE prende poco a poco y acaba encendida del todo. Pero LAS
##      DE OTRAS NOCHES, al empezar la de otra persona (`de_golpe`), salen ya encendidas.
##   7. NI UNA LUZ de más, ni sombra, ni en el reflejo del suelo.
##
## Si el mundo ya tiene `poner_cera` (`mundo_noche.gd`), se usa ese camino; si no, la
## sonda monta el módulo ella misma y lo dice.
##
##   bash …/g.sh crudo --tiempo 300 --lineas 0 -- --path <la copia> --windowed \
##     --fixed-fps 60 --script res://cripta3d/una_noche/sonda_velas.gd -- --sin-marcador
##
## `--capturas-velas=CARPETA` guarda además las fotos; `--medir-velas`, lo que tarda cada fotograma
## con 0 y con 150. Al final: «sonda_velas: N comprobaciones, M fallos».

const ESCENA := "res://cripta3d/una_noche/ver_sala.tscn"
const RUTA := "res://cripta3d/una_noche/mundo/velas_sala.gd"
const Nucleo := preload("res://cripta3d/mundo_cripta.gd")
## Lo que se espera, escrito a mano (no leído del módulo que se prueba).
const TOPE_CHICAS := 40
const POR_CIRIO := 5
## El borde de fuera de la mesa por la derecha y su alto: lo que las taparía.
const BORDE_X := 4.52
const BORDE_Y := 0.22
## Lo mismo por la izquierda (la mesa es igual a los dos lados del eje, x = 2).
const BORDE_IZQ_X := 4.0 - BORDE_X
## Lo que tiene que subir la claridad (0..1) donde está la llama.
const LUCE_MIN := 0.35
## Dónde se clava la bola (px de mesa).
const CENTRO := Vector2(200.0, 1130.0)
const IZQUIERDA := Vector2(45.0, 1130.0)
const DERECHA := Vector2(345.0, 1130.0)
const ARRIBA := Vector2(200.0, 468.0)

var inst: Node = null
var mundo: Node3D = null
var velas: Object = null
var _por_mundo := false
var _n := 0
var _f := 0
var _dir := ""

func _initialize() -> void:
	_correr()

func _comprobar(nombre: String, bien: bool, detalle: String = "") -> void:
	_n += 1
	if not bien:
		_f += 1
		print("FALLO: %s%s" % [nombre, (" · " + detalle) if detalle != "" else ""])

func _cuadros(k: int) -> void:
	for _i in k:
		await process_frame

func _poner(n: int) -> void:
	if _por_mundo:
		mundo.call("poner_cera", n)
	else:
		velas.call("poner", n)

func _nodos() -> int:
	return mundo.find_children("*", "", true, false).size()

func _mm() -> MultiMesh:
	var nodo: MultiMeshInstance3D = velas.call("nodo")
	return nodo.multimesh if nodo != null else null

## La cámara de jugar (la mesa se dibuja en su propio lienzo).
func _camara() -> Camera3D:
	return inst.get("camara")

func _punta(k: int) -> Vector3:
	return _mm().get_instance_transform(k) * Vector3.UP + Vector3.UP * 0.03

func _imagen() -> Image:
	await _cuadros(2)
	await RenderingServer.frame_post_draw
	return (inst.get("vp") as Viewport).get_texture().get_image()

## La claridad más alta en un cuadrado de `r` píxeles alrededor de un punto.
func _claridad(img: Image, p: Vector2, r: int) -> float:
	var alta := 0.0
	for y in range(int(p.y) - r, int(p.y) + r + 1):
		for x in range(int(p.x) - r, int(p.x) + r + 1):
			if x >= 0 and y >= 0 and x < img.get_width() and y < img.get_height():
				alta = maxf(alta, img.get_pixel(x, y).get_luminance())
	return alta

func _foto(nombre: String) -> void:
	if _dir == "":
		return
	var img: Image = await _imagen()
	img.save_png("%s/%s.png" % [_dir, nombre])

## La bola a otro sitio, y lo que tarda la cámara en asentarse.
func _bola(sitio: Vector2) -> void:
	inst.set("_sitio_bola", sitio)
	await _cuadros(150)

## Cuántas de las `n` llamas quedan detrás de la mesa: por dónde pasa la mirada a la altura
## de su borde, a la derecha y a la izquierda.
func _detras_de_la_mesa(n: int) -> int:
	var o := _camara().global_position
	var tras := 0
	for k in n:
		var p := _punta(k)
		var x := lerpf(o.x, p.x, (o.y - BORDE_Y) / (o.y - p.y))
		if (p.x > 2.0 and x < BORDE_X) or (p.x <= 2.0 and x > BORDE_IZQ_X):
			tras += 1
	return tras

func _a_la_vista_de_la_mesa(n: int, desde: String) -> void:
	var tras := _detras_de_la_mesa(n)
	_comprobar("%s, con %d: ninguna detrás de la mesa" % [desde, n], tras == 0, "%d" % tras)

## Las `n` llamas, dentro de la pantalla y sin nada delante.
func _a_la_vista(n: int, desde: String) -> void:
	var cam := _camara()
	var medida := Vector2((inst.get("vp") as Viewport).get_visible_rect().size)
	var candelero: Rect2 = mundo.call("candelero_en_pantalla")
	var fuera := 0
	var tapadas := 0
	for k in n:
		var p := _punta(k)
		var q := cam.unproject_position(p) / medida
		if cam.is_position_behind(p) or q.x < 0.0 or q.x > 0.99 or q.y < 0.02 or q.y > 0.98:
			fuera += 1
		if candelero.has_point(q):
			tapadas += 1
	_comprobar("%s, con %d: todas dentro de la pantalla" % [desde, n], fuera == 0, "%d fuera" % fuera)
	_comprobar("%s, con %d: ninguna detrás del candelero" % [desde, n], tapadas == 0, "%d" % tapadas)
	_a_la_vista_de_la_mesa(n, desde)

## Las `n` llamas se ven dibujadas: en la imagen, donde toca cada una luce mucho más que en
## la de la sala sin velas (`vacia`).
func _lucen(n: int, vacia: Image) -> void:
	var img: Image = await _imagen()
	var cam := _camara()
	var sin_luz := 0
	for k in n:
		var q := cam.unproject_position(_punta(k))
		if _claridad(img, q, 3) - _claridad(vacia, q, 3) < LUCE_MIN:
			sin_luz += 1
	_comprobar("con %d, las %d se ven dibujadas" % [n, n], sin_luz == 0, "%d no lucen" % sin_luz)

## La cera de otra persona, al empezar su noche.
func _poner_de_golpe(n: int) -> void:
	if _por_mundo:
		mundo.call("poner_cera", n, true)
	else:
		velas.call("poner", n, true)

func _correr() -> void:
	var medir := false
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--capturas-velas="):
			_dir = a.trim_prefix("--capturas-velas=")
			DirAccess.make_dir_recursive_absolute(_dir)
		elif a == "--medir-velas":
			medir = true
	inst = (load(ESCENA) as PackedScene).instantiate()
	root.add_child(inst)
	await process_frame
	while bool(inst.get("_cargando")):
		await process_frame
	mundo = inst.get("mundo")
	await _cuadros(150)

	# 1. CON 0, NADA.
	_por_mundo = mundo.has_method("poner_cera")
	print("sonda_velas: %s" % ("por mundo.poner_cera" if _por_mundo \
		else "el mundo todavía no tiene poner_cera: monto el módulo aquí"))
	var nodos := _nodos()
	if _por_mundo:
		velas = (mundo.get("modulos") as Dictionary).get("velas_sala")
	else:
		velas = (load(RUTA) as GDScript).new()
		velas.call("montar", mundo)
	_comprobar("el módulo está", velas != null)
	if velas == null:
		_acabar()
		return
	_poner(0)
	_comprobar("con 0 no se crea ningún nodo", _nodos() == nodos and velas.call("nodo") == null,
		"%d → %d" % [nodos, _nodos()])
	_comprobar("con 0 no hay ninguna encendida", int(velas.call("encendidas")) == 0)
	var luces := mundo.find_children("*", "Light3D", true, false).size()
	var vacia: Image = await _imagen()
	await _foto("nave_cera_000")

	# 2 y 3. DE UNA EN UNA HASTA EL TOPE DE LAS CHICAS.
	var antes: Array[Transform3D] = []
	var movidas := 0
	var de_mas := 0
	var rehechos := 0
	var cuentan_mal := 0
	var primer_nodo: Object = null
	for n in range(1, TOPE_CHICAS + 1):
		var escritas := int(velas.get("escritas"))
		_poner(n)
		if primer_nodo == null:
			primer_nodo = velas.call("nodo")
		elif velas.call("nodo") != primer_nodo:
			rehechos += 1
		if int(velas.get("escritas")) - escritas != 1:
			de_mas += 1
		if int(velas.call("encendidas")) != n:
			cuentan_mal += 1
		for k in antes.size():
			if not _mm().get_instance_transform(k).is_equal_approx(antes[k]):
				movidas += 1
		antes.append(_mm().get_instance_transform(n - 1))
		if n in [1, 3, 12, TOPE_CHICAS]:
			await _cuadros(80)
			var apagadas := 0
			for k in n:
				var c := _mm().get_instance_custom_data(k)
				if c.b < 0.99 or c.a > 0.01:
					apagadas += 1
			_comprobar("con %d, las %d arden del todo" % [n, n], apagadas == 0, "%d no" % apagadas)
			_a_la_vista(n, "bola en el centro")
			await _lucen(n, vacia)
			await _foto("nave_cera_%03d" % n)
	_comprobar("de 1 a %d, tantas llamas como cera" % TOPE_CHICAS, cuentan_mal == 0, "%d veces no" % cuentan_mal)
	_comprobar("encender otra no mueve ninguna de las que había", movidas == 0, "%d movidas" % movidas)
	_comprobar("encender otra escribe una sola vela", de_mas == 0, "%d veces no" % de_mas)
	_comprobar("encender otra no rehace el dibujo", rehechos == 0, "%d veces" % rehechos)
	_comprobar("un solo nodo para todas", _nodos() == nodos + 1, "%d de más" % (_nodos() - nodos))
	var juntas := 0
	for i in antes.size():
		for j in i:
			if antes[i].origin.distance_to(antes[j].origin) < 0.09:
				juntas += 1
	_comprobar("ninguna encima de otra", juntas == 0, "%d parejas" % juntas)
	await _bola(IZQUIERDA)
	_a_la_vista(TOPE_CHICAS, "bola a la izquierda")
	await _foto("nave_izquierda_cera_040")
	await _bola(DERECHA)
	_a_la_vista(TOPE_CHICAS, "bola a la derecha")
	await _foto("nave_derecha_cera_040")
	await _bola(CENTRO)

	# 4. LOS CIRIOS.
	var alto := 0.0
	for n in range(TOPE_CHICAS + 1, TOPE_CHICAS + POR_CIRIO + 1):
		_poner(n)
		_comprobar("con %d hay %d velas" % [n, TOPE_CHICAS + 1],
			int(velas.call("encendidas")) == TOPE_CHICAS + 1, str(velas.call("encendidas")))
		var mide := _mm().get_instance_transform(TOPE_CHICAS).basis.y.length()
		_comprobar("con %d el cirio es más alto que con una menos" % n, mide > alto + 0.01, "%.3f" % mide)
		alto = mide
	_comprobar("el cirio es más gordo que una chica",
		_mm().get_instance_transform(TOPE_CHICAS).basis.x.length() > 1.5 * antes[0].basis.x.length())
	_poner(TOPE_CHICAS + POR_CIRIO + 1)
	_comprobar("con %d empieza el segundo" % (TOPE_CHICAS + POR_CIRIO + 1),
		int(velas.call("encendidas")) == TOPE_CHICAS + 2)
	_comprobar("y el primero se queda entero",
		absf(_mm().get_instance_transform(TOPE_CHICAS).basis.y.length() - alto) < 0.001)
	for par: Array in [[150, 62], [300, 92]]:
		_poner(par[0])
		_comprobar("con %d hay %d velas" % par, int(velas.call("encendidas")) == int(par[1]),
			str(velas.call("encendidas")))
		_a_la_vista(int(par[1]), "bola en el centro")
		await _cuadros(60)
		await _lucen(int(par[1]), vacia)
		await _foto("nave_cera_%d" % int(par[0]))
	var movidas_luego := 0
	for k in antes.size():
		if not _mm().get_instance_transform(k).is_equal_approx(antes[k]):
			movidas_luego += 1
	_comprobar("las chicas siguen en su sitio con los cirios puestos", movidas_luego == 0)
	var cabe := int(velas.call("cera_que_cabe"))
	print("sonda_velas: caben %d chicas y %d cirios, %d de cera" % [TOPE_CHICAS,
		int(velas.call("velas_de", cabe)) - TOPE_CHICAS, cabe])
	_poner(1000000)
	_comprobar("con una barbaridad, las que caben",
		int(velas.call("encendidas")) == int(velas.call("velas_de", cabe)) and cabe >= 300)
	_a_la_vista(int(velas.call("encendidas")), "bola en el centro, llena")
	await _cuadros(30)
	await _foto("nave_cera_llena")
	for a_lado: Array in [[IZQUIERDA, "izquierda"], [DERECHA, "derecha"]]:
		await _bola(a_lado[0])
		_a_la_vista_de_la_mesa(int(velas.call("encendidas")), "bola a la %s, llena" % a_lado[1])
		await _foto("nave_%s_cera_llena" % a_lado[1])

	# DESDE LA PLANTA DE ARRIBA.
	await _bola(ARRIBA)
	for n: int in [0, 12, 40, 60, 150, 300]:
		_poner(n)
		await _cuadros(160)
		await _foto("abside_cera_%03d" % n)
	await _bola(CENTRO)

	# 5. CON MENOS.
	_poner(5)
	_comprobar("de 300 a 5 se quedan 5", int(velas.call("encendidas")) == 5)
	_comprobar("y son las mismas cinco", _mm().get_instance_transform(4).is_equal_approx(antes[4]))
	_poner(0)
	_comprobar("de 5 a 0, ninguna a la vista", int(velas.call("encendidas")) == 0
		and not (velas.call("nodo") as Node3D).visible)

	# 6. UNA A MITAD DE LA NOCHE.
	_poner(7)
	await _cuadros(120)
	_poner(8)
	var al_pedir := _mm().get_instance_custom_data(7).b
	await _cuadros(12)
	var a_medias := _mm().get_instance_custom_data(7)
	await _foto("prendiendo_la_octava")
	await _cuadros(80)
	var al_final := _mm().get_instance_custom_data(7)
	_comprobar("la nueva empieza apagada", al_pedir < 0.05, "%.2f" % al_pedir)
	_comprobar("a las dos décimas ya prende, con su destello", a_medias.b > 0.2 and a_medias.a > 0.1,
		"%.2f %.2f" % [a_medias.b, a_medias.a])
	_comprobar("y acaba encendida y quieta", al_final.b > 0.99 and al_final.a < 0.01,
		"%.2f %.2f" % [al_final.b, al_final.a])
	_poner(9)
	await _cuadros(4)
	_poner(11)
	_comprobar("si llega más cera a medio prender, la de antes queda encendida",
		_mm().get_instance_custom_data(8).b > 0.99)
	await _cuadros(120)
	_comprobar("y las otras dos también acaban encendidas", _mm().get_instance_custom_data(9).b > 0.99
		and _mm().get_instance_custom_data(10).b > 0.99)

	# 6b. OTRA PERSONA: sus velas no son de ahora, así que no prenden una a una.
	_poner(3)
	await _cuadros(60)
	_poner_de_golpe(12)
	_comprobar("al empezar la noche de otra persona hay las suyas", int(velas.call("encendidas")) == 12)
	_comprobar("y arden todas del todo en ese mismo fotograma", _apagadas(12) == 0, "%d no" % _apagadas(12))
	_poner(13)
	_comprobar("la que gana después empieza apagada", _mm().get_instance_custom_data(12).b < 0.05)
	await _cuadros(6)
	_poner_de_golpe(13)
	_comprobar("y si empieza otra noche con esa a medio prender, queda encendida", _apagadas(13) == 0, "%d no" % _apagadas(13))

	# 7. BARATAS.
	var nodo: MultiMeshInstance3D = velas.call("nodo")
	_comprobar("ni una luz de más", mundo.find_children("*", "Light3D", true, false).size() == luces)
	_comprobar("sin sombra y fuera del reflejo",
		nodo.cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		and nodo.layers == Nucleo.CAPA_BAJO_SUELO)

	# LA NOCHE ACABADA (solo foto): la sala a oscuras y las velas ahí.
	if _dir != "":
		_poner(40)
		var noche: Object = inst.get("_noche_quieta")
		noche.set("terminada", true)
		await _cuadros(150)
		await _foto("apagada_cera_040")
		noche.set("terminada", false)
		await _cuadros(150)
	if medir:
		await _medir()
	_acabar()

## Cuántas de las `n` primeras no arden del todo (o están en su destello).
func _apagadas(n: int) -> int:
	var k := 0
	for i in n:
		var c := _mm().get_instance_custom_data(i)
		if c.b < 0.99 or c.a > 0.01:
			k += 1
	return k

## Lo que tarda un fotograma, con 0 y con 150, alternando para que lo demás que haga
## el equipo pese igual en los dos.
func _medir() -> void:
	var vp := (inst.get("vp") as Viewport).get_viewport_rid()
	RenderingServer.viewport_set_measure_render_time(vp, true)
	var tabla := {0: [], 150: []}
	for vuelta in 6:
		for n: int in [0, 150]:
			_poner(n)
			await _cuadros(40)
			var t0 := Time.get_ticks_usec()
			var cpu := 0.0
			var gpu := 0.0
			for _i in 150:
				await process_frame
				cpu += RenderingServer.viewport_get_measured_render_time_cpu(vp)
				gpu += RenderingServer.viewport_get_measured_render_time_gpu(vp)
			var ms := float(Time.get_ticks_usec() - t0) / 150.0 / 1000.0
			(tabla[n] as Array).append(ms)
			print("MEDIDA cera %3d: %.2f ms por fotograma (%.0f por segundo) · dibujar %.2f ms · tarjeta %.2f ms" % [
				n, ms, 1000.0 / ms, cpu / 150.0, gpu / 150.0])
	for n: int in tabla:
		var l: Array = tabla[n]
		l.sort()
		print("MEDIDA cera %3d, la del medio: %.2f ms (%.0f por segundo)" % [n, l[l.size() / 2],
			1000.0 / float(l[l.size() / 2])])

func _acabar() -> void:
	print("sonda_velas: %d comprobaciones, %d fallos" % [_n, _f])
	quit(1 if _f > 0 else 0)

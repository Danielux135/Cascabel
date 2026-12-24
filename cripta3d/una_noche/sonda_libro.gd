extends SceneTree

## LA SONDA DEL LIBRO: `libro_noche.gd` (las misiones y la cera), `progreso.gd` (lo que
## queda entre noches) y `misiones.cfg`. Sin escena ni mesa. Partes:
##
##   1. CADA CLASE de misión: se cumple justo con lo que pide y no con uno menos; las
##      ventanas se deslizan; el último instante vale y el siguiente no.
##   2. COBRAR: una por noche, la primera de la lista si dos se cumplen a la vez, y lo que
##      está a la vista (1 y 3).
##   3. EL LIBRO DENTRO DE LAS REGLAS (`reglas_noche.gd`): que cada suceso llega, también
##      cuando un solo raíl hace cuatro cosas; cuándo hay libro y cuándo no; cómo empieza
##      una noche (`empezar_con`), lo que se apunta (`renglones_ini`) y dejarla (`dejar`).
##   4. LO QUE QUEDA: grabaciones de mentira, escritas con la grabadora de verdad en una
##      carpeta de paso; y que leerlas da lo mismo que sumar la noche recién jugada. Y el
##      libro que monta `repetir.gd` para una noche grabada. Y LO QUE DESPIERTA LA CERA de
##      una noche a otra: noches enteras jugadas al azar por las reglas, grabadas como las
##      graba la escena y repetidas con `repetir.gd`, sin una diferencia. Y así también las
##      noches en que subir por la ESCALINATA enciende el ÁBSIDE (`[sala] subir_vale`).
##   5. `misiones.cfg`: los errores, con su texto; y el del repo (o el de `--misiones=`),
##      que se lee, y que cada misión suya se cumple y cabe en su renglón, con su avance.
##
##     python cripta3d/herramientas/godot3d.py guion res://cripta3d/una_noche/sonda_libro.gd --tiempo 300 --lineas 0
##     ... -- --carpeta=C:/otra/carpeta      (dónde escribe lo de paso; BORRA los .csv y .cfg que haya)
##     ... -- --misiones=C:/ruta/otras.cfg   (otra lista hace de «la de verdad»)
##
## Imprime una línea por fallo y, al final, «sonda_libro: N comprobaciones, F fallos».

const Libro := preload("res://cripta3d/una_noche/libro_noche.gd")
const Progreso := preload("res://cripta3d/una_noche/progreso.gd")
const ReglasNoche := preload("res://cripta3d/una_noche/reglas_noche.gd")
const Numeros := preload("res://cripta3d/una_noche/numeros.gd")
const Telemetria := preload("res://cripta3d/prueba/telemetria.gd")
const MejorasNoche := preload("res://cripta3d/una_noche/mejoras_noche.gd")
const Repetir := preload("res://cripta3d/una_noche/repetir.gd")

var _n := 0
var _f := 0
var _carpeta := "C:/dev/cascabel-rumbo/una_noche/sonda/libro"

## Hace de `numeros.gd`: solo lo que se le ponga.
class Nums:
	extends RefCounted
	var v := {}
	func _init(p: Dictionary = {}) -> void:
		v = p
	func dame(s: String, k: String, d: Variant) -> Variant:
		return v.get("%s.%s" % [s, k], d)

func _init() -> void:
	var real := Libro.RUTA_POR_DEFECTO
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--carpeta="):
			_carpeta = arg.trim_prefix("--carpeta=")
		elif arg.begins_with("--misiones="):
			real = arg.trim_prefix("--misiones=")
	DirAccess.make_dir_recursive_absolute(_carpeta)
	_clases()
	_cobrar()
	_fin_de_noche()
	_reglas()
	_enganche()
	_progreso()
	_repetir()
	_despertares()
	_abside()
	_ficheros()
	_de_verdad(real)
	print("sonda_libro: %d comprobaciones, %d fallos" % [_n, _f])
	quit(1 if _f > 0 else 0)

func _comprobar(nombre: String, bien: bool, detalle: String = "") -> void:
	_n += 1
	if not bien:
		_f += 1
		print("FALLA  ", nombre, ("   → " + detalle) if detalle != "" else "")

func _igual(nombre: String, sale: Variant, debe: Variant) -> void:
	_comprobar(nombre, sale == debe, "sale %s, debe %s" % [sale, debe])

func _escribe(nombre: String, texto: String) -> String:
	var ruta := _carpeta.path_join(nombre)
	var fa := FileAccess.open(ruta, FileAccess.WRITE)
	fa.store_string(texto)
	fa.close()
	return ruta

## Un libro con esas misiones (texto de fichero) y esos números, ya empezado.
func _libro(texto: String, nums: Dictionary = {}, estado: Dictionary = {}) -> Libro:
	var l := Libro.new()
	l.aplicar(Nums.new(nums))
	var bien := l.leer_misiones(_escribe("misiones.cfg", texto))
	_comprobar("la lista de prueba se lee", bien, l.error)
	l.empezar(estado)
	return l

const M_CAMPANAS := "[campanas]\nclase = campanadas_en\ncuantas = 3\nsegundos = 60\nfacil_cuantas = 2\ncera = 3\n"
const M_FILAS := "[filas]\nclase = filas_en\ncuantas = 2\nsegundos = 30\nfacil_segundos = 60\ncera = 2\n"
const M_HORA := "[hora]\nclase = horas\ncuantas = 2\nfacil_cuantas = 1\ncera = 5\n"
const M_RAILES := "[railes]\nclase = railes_en\ncuantas = 2\nsegundos = 60\nfacil_segundos = 90\nmejora = tres_golpes\n"
const M_BRASEROS := "[braseros]\nclase = braseros_seguidos\ncuantas = 4\nfacil_cuantas = 3\ncera = 1\n"
const CON_MEJORAS := {"mejoras.encendidas": true, "mejoras.tres_golpes": true, "mejoras.cuenco": true}

# ================================================================= 1. las clases

func _clases() -> void:
	# CAMPANADAS EN T SEGUNDOS: la ventana se desliza.
	var l := _libro(M_CAMPANAS)
	l.avanzar(10.0)
	l.al_toque(0)
	l.avanzar(50.0)
	l.al_toque(0)
	_igual("campanadas: dos en la ventana", l.a_la_vista()[0]["avance"], 2)
	_igual("campanadas: el renglón", l.renglones()[0], "TOCA LA CAMPANA 3 VECES EN UN MINUTO · 2 DE 3")
	_comprobar("campanadas: lo que queda de ventana", is_equal_approx(l.a_la_vista()[0]["queda_s"], 20.0),
		str(l.a_la_vista()[0]["queda_s"]))
	l.avanzar(70.0)
	_igual("campanadas: a los 60 s justos la primera aún cuenta", l.a_la_vista()[0]["avance"], 2)
	l.avanzar(70.1)
	_igual("campanadas: pasada la ventana, se cae sola", l.a_la_vista()[0]["avance"], 1)
	_igual("campanadas: lo más que llegó no baja", l.a_la_vista()[0]["mejor"], 2)
	l.al_toque(0)
	l.avanzar(75.0)
	_igual("campanadas: tres en la noche pero no en la ventana, no vale", l.cobrada, "")
	l.avanzar(100.0)
	l.al_toque(0)
	l.avanzar(100.1)
	_igual("campanadas: con la ventana deslizada (50, 70,1 y 100), sí", l.cobrada, "campanas")

	# EL ÚLTIMO INSTANTE, con el reloj a fotogramas (sumas de 1/60, que no dan justo).
	for caso: Array in [[3600, "campanas"], [3601, ""]]:
		l = _libro(M_CAMPANAS)
		var reloj := 0.0
		for i in 7:
			reloj += 1.0 / 60.0
			l.avanzar(reloj)
		l.al_toque(0)
		l.al_toque(0)
		for i in int(caso[0]):
			reloj += 1.0 / 60.0
			l.avanzar(reloj)
		l.al_toque(0)
		l.avanzar(reloj + 1.0 / 60.0)
		_igual("último instante: la tercera a los %d fotogramas" % caso[0], l.cobrada, caso[1])

	# SIN PERDER LA BOLA.
	var m := "[sin]\nclase = campanadas_sin_perder\ncuantas = 3\nfacil_cuantas = 2\ncera = 1\n"
	l = _libro(m)
	for i in 2:
		l.al_toque(0)
	l.al_drenar()
	l.al_toque(0)
	l.al_toque(0)
	l.avanzar(1.0)
	_igual("sin perder: la bola perdida pone la cuenta a cero", [l.cobrada, l.a_la_vista()[0]["avance"]], ["", 2])
	l.al_pala()
	l.al_toque(0)
	l.avanzar(900.0)
	_igual("sin perder: tres seguidas, y la pala no corta", l.cobrada, "sin")

	# FILAS: las de cualquier banco; la bola perdida no corta.
	l = _libro(M_FILAS)
	l.avanzar(5.0)
	l.al_fila(0)
	l.al_drenar()
	l.avanzar(35.0)
	l.al_fila(2)
	l.avanzar(35.1)
	_igual("filas: dos en 30 s, de bancos distintos y con una bola perdida", l.cobrada, "filas")

	# BRASEROS seguidos: la pala y la bola perdida cortan.
	l = _libro(M_BRASEROS)
	for i in 3:
		l.al_brasero()
	l.al_pala()
	for i in 3:
		l.al_brasero()
	l.al_drenar()
	for i in 3:
		l.al_brasero()
	l.al_toque(0)
	l.al_rail("orbita")
	l.avanzar(1.0)
	_igual("braseros: pala y bola perdida cortan la cuenta; lo demás, no",
		[l.cobrada, l.a_la_vista()[0]["avance"]], ["", 3])
	l.al_brasero()
	l.avanzar(1.1)
	_igual("braseros: cuatro seguidos", l.cobrada, "braseros")
	# Ya cumplida y aún sin cobrar (es un fotograma): ni la pala la baja ni otro brasero avisa.
	l = _libro(M_BRASEROS)
	var subidas: Array = []
	l.mision_avanzada.connect(func(_id: String, a: int, _p: int) -> void: subidas.append(a))
	for i in 5:
		l.al_brasero()
	l.al_pala()
	l.al_drenar()
	_igual("braseros: cumplida, ya no se mueve", [subidas, l.a_la_vista()[0]["avance"], l.a_la_vista()[0]["texto_avance"]],
		[[1, 2, 3, 4], 4, "CUMPLIDA"])

	# CUMPLIR LA HORA H ANTES DE T.
	m = "[pronto]\nclase = hora_antes\nhora = 2\nsegundos = 90\nfacil_segundos = 120\ncera = 1\n"
	for caso: Array in [[90.0, "pronto"], [90.01, ""]]:
		l = _libro(m)
		l.avanzar(20.0)
		_igual("hora antes: el tiempo que queda", l.renglones()[0], "CUMPLE 2 HORAS ANTES DE UN MINUTO Y MEDIO · QUEDAN 1:10")
		l.al_toque(1)
		l.avanzar(caso[0])
		l.al_toque(2)
		l.avanzar(100.0)
		_igual("hora antes: la hora 2 a los %s s" % caso[0], l.cobrada, caso[1])
		if caso[1] == "":
			_igual("hora antes: pasado el plazo, se dice", l.renglones()[0].get_slice(" · ", 1), "HOY YA NO")

	# HORAS: también dos de un solo toque. Y la cera, tanta como el número de cada hora.
	l = _libro(M_HORA)
	var cera: Array = []
	l.cera_ganada.connect(func(n: int, de: String) -> void: cera.append([n, de]))
	l.al_toque(0)
	l.al_toque(1)
	_igual("horas: con una no basta", [l.a_la_vista()[0]["avance"], l.cera_noche], [1, 1])
	l.al_toque(3)
	l.avanzar(1.0)
	_igual("horas: dos de golpe en un toque", l.cobrada, "hora")
	_igual("cera: una por hora, y luego la de la misión", cera, [[1, "hora"], [2, "hora"], [3, "hora"], [5, "mision"]])
	_igual("cera: la de la noche", l.cera_noche, 11)

	# RAÍLES: el saque y los sumideros no cuentan.
	l = _libro(M_RAILES, CON_MEJORAS)
	for r: String in ["lanzadera", "sumidero_izq", "sumidero_der", "lanzadera"]:
		l.al_rail(r)
	_igual("raíles: saque y sumideros no cuentan", l.a_la_vista()[0]["avance"], 0)
	l.al_rail("bajada")
	l.al_rail("orbita")
	l.avanzar(1.0)
	_igual("raíles: dos", [l.cobrada, l.cobrada_premio, l.cera_noche], ["railes", "mejora:tres_golpes", 0])

	# COGER MEJORAS.
	m = "[coge]\nclase = mejoras\ncuantas = 2\nfacil_cuantas = 1\ncera = 1\n"
	l = _libro(m, CON_MEJORAS)
	l.al_mejora("vela")
	l.avanzar(1.0)
	_igual("mejoras: con una no", l.cobrada, "")
	l.al_mejora("lapidas")
	l.avanzar(1.1)
	_igual("mejoras: con dos", l.cobrada, "coge")

	# LOS TEXTOS.
	for caso: Array in [["campanadas_en", 4, 60, "TOCA LA CAMPANA 4 VECES EN UN MINUTO"],
			["filas_en", 2, 30, "TUMBA 2 FILAS ENTERAS EN MEDIO MINUTO"],
			["railes_en", 5, 45, "COMPLETA 5 RAÍLES EN 45 SEGUNDOS"],
			["hora_antes", 1, 240, "CUMPLE 1 HORA ANTES DE 4 MINUTOS"],
			["hora_antes", 1, 150, "CUMPLE 1 HORA ANTES DE 2 MINUTOS Y MEDIO"],
			["horas", 1, 0, "CUMPLE UNA HORA"], ["horas", 3, 0, "CUMPLE 3 HORAS"],
			["mejoras", 1, 0, "COGE UNA MEJORA"], ["mejoras", 2, 0, "COGE 2 MEJORAS"],
			["campanadas_sin_perder", 3, 0, "TOCA LA CAMPANA 3 VECES SIN PERDER LA BOLA"],
			["braseros_seguidos", 6, 0, "6 BRASEROS SIN TOCAR PALA NI PERDER LA BOLA"]]:
		_igual("texto de %s" % caso[0], Libro.texto_de(caso[0], caso[1], caso[2]), caso[3])
	_igual("texto del premio, mejora", Libro.texto_premio("mejora:tres_golpes"), "MEJORA NUEVA: TRES GOLPES")
	for x: String in Libro.MEJORAS_DE_PREMIO:
		_comprobar("la mejora %s tiene nombre" % x, Libro.texto_premio("mejora:" + x).length() > "MEJORA NUEVA: ".length())
	_igual("texto del premio, cera", Libro.texto_premio("cera:3"), "3 DE CERA")

# =================================================================== 2. cobrar

func _cobrar() -> void:
	# A LA VISTA: 1 y 3, en orden, y sin las cumplidas.
	var todas := M_CAMPANAS + M_FILAS + M_HORA + M_BRASEROS
	_igual("a la vista 1", Array(_libro(todas, {"libro.a_la_vista": 1.0}).ids_a_la_vista()), ["campanas"])
	_igual("a la vista 3", Array(_libro(todas, {"libro.a_la_vista": 3.0}).ids_a_la_vista()), ["campanas", "filas", "hora"])
	_igual("a la vista 3, con la segunda cumplida", Array(_libro(todas, {}, {"cumplidas": ["filas"]}).ids_a_la_vista()),
		["campanas", "hora", "braseros"])
	var l := _libro(M_CAMPANAS, {}, {"cumplidas": ["campanas"], "cera": 9})
	_igual("todas cumplidas: ninguna a la vista", [l.ids_a_la_vista().size(), l.renglones().size()], [0, 0])
	l.al_toque(1)
	l.cerrar()
	_igual("todas cumplidas: la cera de las horas sigue", Array(l.renglones_fin(true)),
		["Ya has cumplido todas las misiones que hay.", "Cera de esta noche: 1. De todas tus noches: 10."])
	# Sin ninguna a la vista, pero sin haberlas cumplido todas: se dice por qué.
	var de_coger := "[coge]\nclase = mejoras\ncuantas = 4\nfacil_cuantas = 3\ncera = 1\n"
	const NO_VALEN := "Las misiones que quedan dan mejoras que están apagadas o que ya tienes."
	for caso: Array in [["su mejora está apagada", M_RAILES, {}, {}, NO_VALEN],
			["una cumplida y otra apagada", M_FILAS + M_RAILES, {}, {"cumplidas": ["filas"]}, NO_VALEN],
			["la mejora ya la tienes", M_RAILES, CON_MEJORAS, {"abiertas": ["tres_golpes"]}, NO_VALEN],
			["pide coger más mejoras de las que hay", M_RAILES + de_coger, {}, {},
				"Las misiones que quedan no pueden salir con las mejoras que hay encendidas."],
			["cumplida de verdad", M_RAILES, {}, {"cumplidas": ["railes"]}, "Ya has cumplido todas las misiones que hay."]]:
		l = _libro(caso[1], caso[2], caso[3])
		l.cerrar()
		_igual("ninguna a la vista, %s" % caso[0], [l.ids_a_la_vista().size(), l.renglones_fin(true)[0]], [0, caso[4]])
	# Lo que no está a la vista no se cumple.
	l = _libro(todas, {"libro.a_la_vista": 1.0})
	l.al_fila(0)
	l.al_fila(0)
	l.avanzar(1.0)
	_igual("con una a la vista, la segunda no se cobra", l.cobrada, "")

	# DOS CON EL MISMO SUCESO: la primera de la lista, y solo una.
	for orden: Array in [[M_CAMPANAS + M_HORA, "campanas", 3 + 3], [M_HORA + M_CAMPANAS, "hora", 3 + 5]]:
		l = _libro(orden[0])
		var cumplidas: Array = []
		l.mision_cumplida.connect(func(id: String, v: String, p: String) -> void: cumplidas.append([id, v, p]))
		l.al_toque(0)
		l.al_toque(0)
		l.al_toque(2)
		_igual("dos a la vez: no se cobra a medio suceso", cumplidas.size(), 0)
		l.avanzar(1.0)
		l.avanzar(2.0)
		l.cerrar()
		_igual("dos a la vez: se cobra una, la primera de la lista", [cumplidas.size(), l.cobrada], [1, orden[1]])
		_igual("dos a la vez: la cera, de una sola", l.cera_noche, orden[2])
	# UNA POR NOCHE: cumplida la segunda, la primera ya no se cobra; ni se mueve.
	l = _libro(M_CAMPANAS + M_FILAS)
	var avisos: Array = []
	l.mision_avanzada.connect(func(id: String, a: int, p: int) -> void: avisos.append([id, a, p]))
	l.al_toque(0)
	l.al_fila(0)
	l.al_fila(1)
	l.avanzar(1.0)
	_igual("la primera que se cumple es la segunda de la lista", l.cobrada, "filas")
	l.al_toque(0)
	l.al_toque(0)
	l.avanzar(2.0)
	_igual("ya cobrada una, la otra no se cobra", [l.cobrada, l.cera_noche], ["filas", 2])
	_igual("los avances avisados", avisos, [["campanas", 1, 3], ["filas", 1, 2], ["filas", 2, 2]])
	_igual("el renglón tras cobrar", Array(l.renglones()), ["MISIÓN CUMPLIDA · 2 DE CERA"])
	_igual("la otra, para otra noche", [l.a_la_vista()[0]["texto_avance"], l.a_la_vista()[1]["texto_avance"]],
		["OTRA NOCHE", "CUMPLIDA"])
	# Al bajar la ventana no se avisa.
	l = _libro(M_CAMPANAS)
	avisos = []
	l.mision_avanzada.connect(func(id: String, a: int, p: int) -> void: avisos.append([id, a, p]))
	l.al_toque(0)
	l.avanzar(61.0)
	l.avanzar(62.0)
	_igual("bajar no avisa", [avisos, l.a_la_vista()[0]["avance"]], [[["campanas", 1, 3]], 0])

	# LA VERSIÓN FÁCIL.
	for caso: Array in [[2.0, 1, 3, "normal"], [2.0, 2, 2, "facil"], [2.0, 5, 2, "facil"], [0.0, 9, 3, "normal"], [1.0, 1, 2, "facil"]]:
		l = _libro(M_CAMPANAS, {"libro.facil_tras": caso[0]}, {"fallos": {"campanas": caso[1]}})
		_igual("fácil tras %s, con %d noches: pide" % [caso[0], caso[1]], l.a_la_vista()[0]["pide"], caso[2])
		for i in 3:
			l.al_toque(0)
		l.cerrar()
		_igual("fácil tras %s, con %d noches: versión" % [caso[0], caso[1]], l.cobrada_version, caso[3])
	l = _libro(M_FILAS, {}, {"fallos": {"filas": 2}})
	_igual("la fácil con más tiempo", [l.a_la_vista()[0]["texto"], Array(l.ids_faciles())],
		["TUMBA 2 FILAS ENTERAS EN UN MINUTO", ["filas"]])

	# LO QUE ESTA NOCHE NO SE PUEDE: la que da una mejora que no existe, y la que pide
	# coger más mejoras de las que pueden salir.
	_igual("sin mejoras, se salta la que da una", Array(_libro(M_RAILES + M_FILAS).ids_a_la_vista()), ["filas"])
	_igual("con la mejora en false, también", Array(_libro(M_RAILES + M_FILAS,
		{"mejoras.encendidas": true}).ids_a_la_vista()), ["filas"])
	_igual("con ella, sale", Array(_libro(M_RAILES + M_FILAS, CON_MEJORAS).ids_a_la_vista()), ["railes", "filas"])
	var coge := "[coge]\nclase = mejoras\ncuantas = 4\nfacil_cuantas = 3\ncera = 1\n"
	_igual("coger 4 mejoras cuando solo salen 3: se salta", Array(_libro(coge + M_FILAS,
		{"mejoras.encendidas": true}).ids_a_la_vista()), ["filas"])
	_igual("coger 4 cuando salen 4", Array(_libro(coge + M_FILAS,
		{"mejoras.encendidas": true, "mejoras.cuenco": true}).ids_a_la_vista()), ["coge", "filas"])
	_igual("la que da una mejora que ya tienes, se salta", Array(_libro(M_RAILES + M_FILAS, CON_MEJORAS,
		{"abiertas": ["tres_golpes"]}).ids_a_la_vista()), ["filas"])
	# LAS MEJORAS CERRADAS.
	_comprobar("la que da una misión ya cumplida (antes daba otra cosa) no se queda cerrada",
		_libro(M_RAILES, CON_MEJORAS, {"cumplidas": ["railes"]}).mejoras_de_la_noche().has("tres_golpes"))
	l = _libro(M_RAILES, CON_MEJORAS)
	_igual("la que da una misión, cerrada; la que no la da ninguna, abierta", l.mejoras_de_la_noche(),
		["braseros", "lapidas", "vela", "cuenco"] as Array[String])
	l = _libro(M_RAILES, CON_MEJORAS, {"abiertas": ["tres_golpes"], "cumplidas": ["railes"], "por_estrenar": ["tres_golpes"]})
	_igual("abierta, sale", [l.mejoras_de_la_noche().has("tres_golpes"), l.mejoras_por_estrenar()],
		[true, ["tres_golpes"] as Array[String]])
	l = _libro(M_RAILES, {"mejoras.encendidas": true}, {"abiertas": ["tres_golpes"], "por_estrenar": ["tres_golpes"]})
	_igual("abierta pero apagada en los números: no sale", [l.mejoras_de_la_noche().has("tres_golpes"),
		l.mejoras_por_estrenar().size()], [false, 0])

# ------------------------------------------------------------- el fin de la noche

func _fin_de_noche() -> void:
	# Lo cumplido en el último fotograma se cobra al cerrar, y después no se escucha nada.
	var l := _libro(M_FILAS)
	l.al_fila(0)
	l.al_fila(0)
	l.cerrar()
	_igual("al cerrar se cobra lo del último fotograma", [l.cobrada, l.cera_noche], ["filas", 2])
	l.al_toque(3)
	l.avanzar(9.0)
	l.cerrar()
	_igual("cerrada la noche, nada cuenta", [l.cera_noche, l.horas], [2, 0])
	_igual("el cartel, cumplida", Array(l.renglones_fin(true)),
		["Misión cumplida: TUMBA 2 FILAS ENTERAS EN MEDIO MINUTO. Te ha dado 2 de cera.",
		"Cera de esta noche: 2. De todas tus noches: 2."])
	# Otra noche: de cero, con lo que se sabía de la persona.
	l.reiniciar()
	_igual("la noche siguiente empieza de cero", [l.cobrada, l.cera_noche, l.a_la_vista()[0]["avance"], l.cerrado,
		l.cobrada_version, l.cobrada_premio], ["", 0, 0, false, "", ""])
	_dos_noches()
	# Lo que trae la persona se copia: si fuera cambia, esta noche no se entera.
	var trae := {"cera": 5, "fallos": {"filas": 2}}
	l = _libro(M_FILAS, {}, trae)
	trae["cera"] = 50
	trae["fallos"]["filas"] = 0
	l.reiniciar()
	_igual("la noche no comparte lo que traía la persona", l.renglones_ini()[0], ["n_libro", "filas", "filas", 5])
	# El cartel de una noche dejada.
	for caso: Array in [[true, "Te espera: TUMBA 2 FILAS ENTERAS EN MEDIO MINUTO. Lo más que llegaste: 1. Premio: 2 DE CERA."],
			[false, "Has dejado la noche antes de que se apagara la vela: no da cera ni misiones."]]:
		l = _libro(M_FILAS, {"libro.dejar_cobra": caso[0]})
		l.al_fila(0)
		l.cerrar()
		_igual("noche dejada con dejar_cobra = %s" % caso[0], l.renglones_fin(false)[0], caso[1])
		_igual("noche acabada con dejar_cobra = %s" % caso[0], l.renglones_fin(true)[0].begins_with("Te espera"), true)
	# Y lo que se suma a lo de la persona, igual: sin `dejar_cobra`, la dejada no deja nada.
	for caso: Array in [[true, false, 3], [true, true, 3], [false, false, 0], [false, true, 3]]:
		l = _libro(M_FILAS, {"libro.dejar_cobra": caso[0]})
		l.al_toque(1)
		l.al_fila(0)
		l.al_fila(1)
		l.cerrar()
		var queda := Progreso.estado_vacio()
		Progreso.sumar_noche(queda, l.noche(caso[1], 0))
		_igual("con dejar_cobra = %s y acabada = %s, se queda" % [caso[0], caso[1]], [queda["cera"], queda["cumplidas"]],
			[caso[2], ["filas"] if int(caso[2]) > 0 else []])

	# LO QUE TE ESPERA es lo que saldrá la noche siguiente: fácil, si con la de hoy ya toca.
	# [noches que llevaba, con la hora 1, facil_tras, lo que espera]
	for caso: Array in [[0, true, 2.0, 3], [1, true, 2.0, 2], [1, false, 2.0, 3], [5, false, 2.0, 2], [1, true, 0.0, 3],
			[0, true, 1.0, 2]]:
		var estado := Progreso.estado_vacio()
		estado["fallos"] = {"campanas": caso[0]}
		var nums := {"libro.facil_tras": caso[2]}
		l = _libro(M_CAMPANAS, nums, estado)
		l.al_toque(1 if caso[1] else 0)
		l.cerrar()
		var espera := l.renglones_fin(true)[0]
		_igual("te espera %s" % [caso], espera,
			"Te espera: TOCA LA CAMPANA %d VECES EN UN MINUTO. Lo más que llegaste: 1. Premio: 3 DE CERA." % caso[3])
		Progreso.sumar_noche(estado, l.noche(true, 0))
		_comprobar("te espera %s: y es lo que sale" % [caso],
			espera.contains(_libro(M_CAMPANAS, nums, estado).a_la_vista()[0]["texto"]), espera)
	# SIN HABER HECHO NADA, cada clase con su palabra; y el plazo, según haya pasado o no.
	var pronto := "clase = hora_antes\nhora = 1\nsegundos = 90\nfacil_segundos = 120\ncera = 1\n"
	for caso: Array in [["campanas", M_CAMPANAS, 9.0, "Esta noche, ninguna."], ["filas", M_FILAS, 9.0, "Esta noche, ninguna."],
			["horas", M_HORA, 9.0, "Esta noche, ninguna."], ["raíles", M_RAILES, 9.0, "Esta noche, ninguno."],
			["braseros", M_BRASEROS, 9.0, "Esta noche, ninguno."],
			["sin perder", "[s]\nclase = campanadas_sin_perder\ncuantas = 3\nfacil_cuantas = 2\ncera = 1\n", 9.0, "Esta noche, ninguna."],
			["mejoras", "[m]\nclase = mejoras\ncuantas = 2\nfacil_cuantas = 1\ncera = 1\n", 9.0, "Esta noche, ninguna."],
			["hora antes, sin pasar el plazo", "[p]\n" + pronto, 90.0, "Esta noche no la cumpliste."],
			["hora antes, pasado el plazo", "[p]\n" + pronto, 90.01, "Esta noche no llegaste a tiempo."]]:
		l = _libro(caso[1], CON_MEJORAS)
		l.avanzar(caso[2])
		l.cerrar()
		_igual("sin hacer nada, %s" % caso[0], l.renglones_fin(false)[0].get_slice(". ", 1) + ".", caso[3])

## Dos noches iguales seguidas con las MISMAS reglas y el mismo libro, por el camino del juego
## (`reiniciar` y `empezar_con`): una mejora cogida, el reloj a 150 s y una hora. La segunda
## tiene que ir como la primera: ni una hora, ni una mejora, ni un segundo de la anterior.
func _dos_noches() -> void:
	var r := ReglasNoche.new()
	var l := _libro("[c]\nclase = mejoras\ncuantas = 2\nfacil_cuantas = 1\ncera = 1\n"
		+ "[h]\nclase = hora_antes\nhora = 1\nsegundos = 100\nfacil_segundos = 120\ncera = 1\n", CON_MEJORAS)
	r.libro = l
	var noches: Array = []
	for k in 2:
		r.reiniciar()
		r.empezar_con({})
		var como: Array = [Array(l.renglones()), l.horas]
		l.al_mejora("vela")
		l.avanzar(150.0)
		l.al_toque(1)
		l.cerrar()
		como.append_array([l.cobrada, l.cera_noche, l.horas, Array(l.renglones())])
		noches.append(como)
	_igual("dos noches seguidas: la primera", noches[0], [["COGE 2 MEJORAS · 0 DE 2",
		"CUMPLE 1 HORA ANTES DE 100 SEGUNDOS · QUEDAN 1:40"], 0, "", 1, 1,
		["COGE 2 MEJORAS · 1 DE 2", "CUMPLE 1 HORA ANTES DE 100 SEGUNDOS · HOY YA NO"]])
	_igual("dos noches seguidas: la segunda va como la primera", noches[1], noches[0])

# ================================================= 3. colgado de las reglas de verdad

func _reglas() -> void:
	# Un solo raíl que es el segundo raíl, toca la campana y cumple la hora 1. (El que además
	# coge una mejora está en `_enganche`.)
	var horas1 := M_HORA.replace("cuantas = 2\nfacil_cuantas = 1", "cuantas = 1\nfacil_cuantas = 1") \
		.replace("clase = horas\ncuantas = 1\nfacil_cuantas = 1", "clase = hora_antes\nhora = 1\nsegundos = 60\nfacil_segundos = 90")
	for orden: Array in [[horas1 + M_RAILES, "hora"], [M_RAILES + horas1, "railes"]]:
		var l := _libro(orden[0], CON_MEJORAS)
		var r := ReglasNoche.new()
		r.libro = l
		r.precio_hora_1 = 1.0
		r.animas_por_hora = 10.0
		r.alba_termina = true
		r.horas_alba = 1
		r.reiniciar()
		r.poner_en_saque(false)
		r.avanzar(1.0)
		r.golpe("sling")
		r.entra_rail("orbita", 5.0)
		r.completa_rail("orbita")
		r.avanzar(1.0)
		_igual("reglas: el raíl que arma cuenta como raíl", [r.armada, l.horas, l.cobrada], [true, 0, ""])
		r.completa_rail("cometa")
		# El toque cumple la hora del alba, que acaba la noche: el libro ya está cerrado.
		_igual("reglas: el toque que acaba la noche cobra la primera de la lista", [r.terminada, l.cerrado, l.cobrada],
			[true, true, orden[1]])
		_comprobar("reglas: y da la cera de sus horas", l.horas == r.horas_cumplidas and l.horas >= 1,
			"libro %d, reglas %d" % [l.horas, r.horas_cumplidas])
	# Braseros e incensarios, la pala y la bola perdida, por las reglas.
	var b := _libro(M_BRASEROS)
	var q := ReglasNoche.new()
	q.libro = b
	q.reiniciar()
	for p: String in ["bumper", "incensario", "bumper", "bumper"]:
		q.pieza = p
		q.golpe("bumper")
	q.pieza = ""
	_igual("reglas: los incensarios no son braseros", b.a_la_vista()[0]["avance"], 3)
	q.toca_pala()
	_igual("reglas: la pala corta", b.a_la_vista()[0]["avance"], 0)
	# Y el libro no toca la noche: la misma secuencia con él y sin él.
	var con := ReglasNoche.new()
	con.libro = _libro(M_CAMPANAS + M_FILAS + M_BRASEROS)
	var sin := ReglasNoche.new()
	var rng := RandomNumberGenerator.new()
	rng.seed = 20261222
	var railes := ["orbita", "cometa", "estacion", "gusano", "lanzadera"]
	var iguales := true
	for r: ReglasNoche in [con, sin]:
		r.precio_hora_1 = 20.0
		r.reiniciar()
	for i in 4000:
		var x := rng.randi() % 7
		var rail: String = railes[rng.randi() % railes.size()]
		var tipo: String = ["bumper", "banco", "diana", "sling"][rng.randi() % 4]
		var ratio := rng.randf_range(0.0, 2.0)
		for r: ReglasNoche in [con, sin]:
			match x:
				0: r.golpe(tipo)
				1: r.entra_rail(rail, ratio)
				2: r.completa_rail(rail)
				3: if ratio < 0.2: r.drena()
				4: r.toca_pala()
				_: r.avanzar(1.0 / 60.0)
		iguales = iguales and con.resumen() == sin.resumen() and con.repique == sin.repique
	_comprobar("reglas: con libro o sin él, la noche es la misma", iguales and sin.toques > 5, "toques %d" % sin.toques)

## Los números del repo con esos cambios («seccion.clave» -> valor), sin escribir nada.
func _nums(cambios: Dictionary) -> Numeros:
	var n := Numeros.new()
	_comprobar("numeros.cfg se lee", n.leer(Numeros.RUTA_POR_DEFECTO), n.error)
	n.valores.merge({"mejoras.encendidas": true, "mejoras.tres_golpes": true, "mejoras.cuenco": true,
		"libro.encendido": true, "horas.precio_hora_1": 1.0, "horas.animas_por_hora": 10.0,
		"horas.alba_termina": false, "vela.por_drenaje": 4.0}, true)
	n.valores.merge(cambios, true)
	return n

## Unas reglas con esos números y esa lista de misiones, con la noche recién empezada.
func _con_libro(lista: String, cambios: Dictionary = {}, estado: Dictionary = {}) -> ReglasNoche:
	var r := ReglasNoche.new()
	r.ruta_misiones = _escribe("enganche.cfg", lista)
	r.aplicar(_nums(cambios))
	_comprobar("enganche: con el libro encendido hay libro", r.libro != null, r.libro_error)
	r.reiniciar()
	r.empezar_con(estado)
	r.poner_en_saque(false)
	r.encendida = true
	return r

## Una campanada: arma por la GALERÍA y toca por el TOBOGÁN.
func _campanada(r: ReglasNoche) -> void:
	if r.sonando > 0.0:
		r.avanzar(r.sonando + 0.01)
	r.entra_rail("orbita", 9.0)
	r.completa_rail("orbita")
	r.completa_rail("cometa")

func _enganche() -> void:
	var lista := M_RAILES + M_CAMPANAS + M_FILAS
	# CUÁNDO HAY LIBRO. Apagado, nada: ni libro, ni renglones, ni una mejora cerrada.
	var r := ReglasNoche.new()
	r.ruta_misiones = _escribe("enganche.cfg", lista)
	r.aplicar(_nums({"libro.encendido": false}))
	r.reiniciar()
	r.empezar_con({"por_estrenar": ["tres_golpes"]})
	r.dejar()
	_igual("enganche: apagado no hay libro ni nada que apuntar", [r.libro, r.libro_error, r.renglones_ini(),
		r.mejoras.cerradas.size(), r.mejoras.primero.size()], [null, "", [], 0, 0])
	r.aplicar(_nums({"libro.a_la_vista": 1.0, "libro.facil_tras": 5.0, "libro.dejar_cobra": false}))
	var el_mismo := r.libro
	_igual("enganche: encendido, con sus números", [r.libro.cuantas_a_la_vista, r.libro.facil_tras, r.libro.dejar_cobra],
		[1, 5, false])
	r.aplicar(_nums({}))
	_comprobar("enganche: aplicar otra vez no cambia de libro (la escena sigue conectada a sus señales)", r.libro == el_mismo)
	# LAS MEJORAS DE LA NOCHE: la que da una misión, cerrada hasta cumplirla; recién abierta,
	# la primera; y al apagar el libro, ninguna de las dos cosas.
	r.reiniciar()
	r.empezar_con({})
	_igual("enganche: la que da una misión está cerrada", [r.mejoras.cerradas, r.mejoras.primero],
		[["tres_golpes"] as Array[String], [] as Array[String]])
	r.reiniciar()
	_igual("enganche: repetir la noche no la abre", r.mejoras.cerradas, ["tres_golpes"] as Array[String])
	r.empezar_con({"cumplidas": ["railes"], "abiertas": ["tres_golpes"], "por_estrenar": ["tres_golpes"]})
	_igual("enganche: abierta, sale, y la primera", [r.mejoras.cerradas, r.mejoras.primero],
		[[] as Array[String], ["tres_golpes"] as Array[String]])
	r.poner_en_saque(false)
	_campanada(r)
	_igual("enganche: y sale en la primera oferta, en su sitio", r.mejoras.encendidos.get("coro", ""), "tres_golpes")
	r.mejoras.cerradas.assign(["vela"])
	r.mejoras.primero.assign(["tres_golpes"])
	r.aplicar(_nums({"libro.encendido": false}))
	r.reiniciar()
	r.empezar_con({})
	_igual("enganche: apagado el libro, todas abiertas otra vez", [r.libro, r.mejoras.cerradas, r.mejoras.primero],
		[null, [] as Array[String], [] as Array[String]])
	# Con las mejoras apagadas, el libro vive solo.
	r.aplicar(_nums({"mejoras.encendidas": false}))
	r.reiniciar()
	r.empezar_con({})
	_igual("enganche: sin mejoras hay libro, y se salta la misión que da una", [r.mejoras, Array(r.libro.ids_a_la_vista())],
		[null, ["campanas", "filas"]])
	# LA LISTA MAL ESCRITA: se juega sin libro y se dice por qué; arreglada, vuelve.
	r.ruta_misiones = _escribe("mal.cfg", M_FILAS + "hola\n")
	r.aplicar(_nums({}))
	r.reiniciar()
	r.empezar_con({"cera": 5})
	_igual("enganche: con la lista mal no hay libro, y se dice", [r.libro, r.libro_error.begins_with("mal.cfg: la línea 7, «hola»"),
		r.renglones_ini(), r.mejoras.cerradas.size()], [null, true, [], 0])
	_campanada(r)
	r.ruta_misiones = _escribe("mal.cfg", M_FILAS)
	r.aplicar(_nums({}))
	_igual("enganche: arreglada, hay libro y no hay error", [r.libro != null, r.libro_error], [true, ""])

	# LO QUE SE APUNTA AL EMPEZAR, y que con ello se vuelve a tener la misma misión.
	r = _con_libro(lista + M_HORA, {}, {"cera": 7, "cumplidas": ["campanas"], "fallos": {"filas": 2}})
	_igual("enganche: los renglones del principio", r.renglones_ini(), [["n_libro", "railes+filas+hora", "filas", 7],
		["n_pide", "railes", "railes_en+2+60", "mejora:tres_golpes"], ["n_pide", "filas", "filas_en+2+60", "cera:2"],
		["n_pide", "hora", "horas+2+0", "cera:5"], ["n_reparto", "tres_golpes", "", ""]])
	var otro := Libro.new()
	otro.aplicar(_nums({}))
	for x: Array in r.renglones_ini():
		if x[0] == "n_pide":
			otro.misiones.append(Libro.mision_de_renglon(x[1], x[2], x[3]))
	otro.empezar({"cera": 7, "fallos": {"filas": 99}})
	_igual("enganche: y de ellos sale la misma noche", otro.renglones_ini(), r.libro.renglones_ini())
	_igual("enganche: un renglón que no se entiende no da misión", [Libro.mision_de_renglon("a", "filas_en+2", "cera:1"),
		Libro.mision_de_renglon("a", "bailar+2+0", "cera:1"), Libro.mision_de_renglon("", "horas+2+0", "cera:1")], [{}, {}, {}])

	# LOS SUCESOS que no miran las de arriba: la fila, la mejora cogida (por raíl y por fila),
	# la bola perdida, el tiempo.
	r = _con_libro(M_FILAS)
	r.avanzar(1.0)
	r.pieza = "banco_exvotos"
	r.banco_golpe = 2
	r.golpe("banco")
	r.pieza = ""
	r.avanzar(29.0)
	r.golpe("banco")
	_igual("enganche: dos filas en medio minuto; no se cobra hasta que pasa el tiempo", [r.libro.a_la_vista()[0]["avance"],
		r.libro.cobrada], [2, ""])
	r.avanzar(0.01)
	_igual("enganche: al avanzar, se cobra", [r.libro.cobrada, r.libro.cera_noche], ["filas", 2])
	r.reiniciar()
	_igual("enganche: otra noche, de cero", [r.libro.cobrada, r.libro.cera_noche, r.libro.a_la_vista()[0]["avance"]], ["", 0, 0])
	r.avanzar(1.0)
	r.golpe("banco")
	r.avanzar(30.01)
	r.golpe("banco")
	r.avanzar(0.01)
	_igual("enganche: con el tiempo pasado, no", r.libro.cobrada, "")
	# LOS TRES BANCOS, apuntados como los apunta la mesa: LÁPIDAS, ESCUDOS y EXVOTOS.
	for caso: Array in [[0, "LÁPIDAS"], [1, "ESCUDOS"], [2, "EXVOTOS"]]:
		r.reiniciar()
		Repetir._golpe(r, "banco", caso[0], Vector2.INF)
		_igual("enganche: una fila de %s cuenta" % caso[1], r.libro.a_la_vista()[0]["avance"], 1)
	var coge := "[coge]\nclase = mejoras\ncuantas = 2\nfacil_cuantas = 1\ncera = 1\n"
	r = _con_libro(coge)
	_campanada(r)
	r.completa_rail("estacion")
	_igual("enganche: una mejora por un raíl", [r.mejoras.cogidas.size(), r.libro.a_la_vista()[0]["avance"]], [1, 1])
	r.banco_golpe = 0
	r.golpe("banco")
	r.banco_golpe = -1
	_igual("enganche: y otra por la fila", [r.mejoras.cogidas.size(), r.libro.a_la_vista()[0]["avance"]], [2, 2])
	# UN RAÍL QUE HACE CUATRO COSAS: con la oferta abierta y la campana lista, ESTACIÓN es un
	# raíl más, coge la mejora, toca la campana y cumple una hora.
	r = _con_libro(coge.replace("cuantas = 2", "cuantas = 4") + M_CAMPANAS + M_HORA.replace("cuantas = 2", "cuantas = 6")
		+ M_RAILES.replace("cuantas = 2", "cuantas = 9"), {"libro.a_la_vista": 4.0, "horas.animas_por_hora": 1000.0})
	_campanada(r)
	r.avanzar(r.sonando + 0.01)
	r.entra_rail("orbita", 9.0)
	r.completa_rail("orbita")
	var antes := r.libro.a_la_vista().map(func(v: Dictionary) -> int: return v["avance"])
	var cera_antes := r.libro.cera_noche
	var hora_antes := r.horas_cumplidas
	r.completa_rail("estacion")
	var despues := r.libro.a_la_vista().map(func(v: Dictionary) -> int: return v["avance"])
	_comprobar("enganche: un raíl que cumple hora", r.horas_cumplidas > hora_antes and r.mejoras.cogidas.size() == 1,
		"horas %d, cogidas %s" % [r.horas_cumplidas, r.mejoras.cogidas])
	_igual("enganche: un solo raíl, cuatro cosas", [despues, r.libro.cera_noche > cera_antes],
		[[antes[0] + 1, antes[1] + 1, r.horas_cumplidas, antes[3] + 1], true])
	r = _con_libro("[sin]\nclase = campanadas_sin_perder\ncuantas = 3\nfacil_cuantas = 2\ncera = 1\n")
	r.mejoras.poner("cuenco")
	_campanada(r)
	_igual("enganche: una campanada sin perder", r.libro.a_la_vista()[0]["avance"], 1)
	r.drena()
	_igual("enganche: la bola perdida corta, también con el cuenco lleno", r.libro.a_la_vista()[0]["avance"], 0)

	# EL FINAL. La vela se apaga con una misión cumplida en ese mismo instante: se cobra, y
	# antes de que nadie sepa que la noche ha acabado (para que se apunte antes que el final).
	r = _con_libro(M_FILAS)
	var orden: Array = []
	r.libro.mision_cumplida.connect(func(id: String, _v: String, _p: String) -> void: orden.append(id))
	r.vela_apagada.connect(func() -> void: orden.append("apagada"))
	r.golpe("banco")
	r.golpe("banco")
	r.vela = 1.0
	r.drena()
	_igual("enganche: al apagarse la vela se cobra lo de ese instante, antes", [r.terminada, orden], [true, ["filas", "apagada"]])
	r.golpe("banco")
	r.completa_rail("orbita")
	r.avanzar(1.0)
	r.dejar()
	_igual("enganche: y después, nada más", [orden.size(), r.libro.cera_noche], [2, 2])
	# DEJARLA: cobra lo cumplido y no escucha más.
	r = _con_libro(M_FILAS)
	r.golpe("banco")
	r.golpe("banco")
	r.dejar()
	_campanada(r)
	_igual("enganche: al dejarla se cobra lo cumplido, y luego nada", [r.libro.cobrada, r.libro.cera_noche, r.libro.cerrado,
		r.horas_cumplidas > 0], ["filas", 2, true, true])

# =================================================================== 4. lo que queda

func _limpiar(sub: String) -> String:
	# Aquí se reescribe el mismo fichero en el mismo segundo: sin olvidar, valdría el de antes.
	Progreso.olvidar()
	var c := _carpeta.path_join(sub)
	DirAccess.make_dir_recursive_absolute(c)
	for nombre in DirAccess.get_files_at(c):
		if nombre.ends_with(".csv"):
			DirAccess.remove_absolute(c.path_join(nombre))
	return c

## Un fichero con la grabadora de verdad. Cada noche es una lista de renglones [tipo, a, b, c].
func _graba(carpeta: String, sesion: String, noches: Array, cambios: Dictionary = {}, persona: String = "Iñaki") -> String:
	var cab := {"automatico": 0, "juego": "una_noche", "n.libro.encendido": 1, "n.libro.dejar_cobra": 1}
	cab.merge(cambios, true)
	var g := Telemetria.new()
	g.abrir(carpeta, sesion, persona, "noche", cab)
	var i := 0
	for noche: Array in noches:
		i += 1
		g.apuntar(0.0, "noche%d" % i, "tramo_ini", "noche", 0.0)
		for r: Array in noche:
			g.apuntar(1.0, "noche%d" % i, r[0], r[1] if r.size() > 1 else "", r[2] if r.size() > 2 else "",
				r[3] if r.size() > 3 else "")
	g.cerrar()
	return g.ruta

const FIN := ["n_fin", 100.0, 1, 0]
const LIBRO_AB := ["n_libro", "a+b", "", 0]
const HORA := ["n_hora", 1]
const CERA := ["n_cera", 1, "hora", 1]

func _progreso() -> void:
	var vacio := Progreso.estado_vacio()
	_igual("una carpeta que no existe", Progreso.leer(_carpeta.path_join("no_existe")), {})
	_igual("quien no ha jugado", Progreso.de({}, "NADIE"), vacio)

	# LO QUE NO CUENTA.
	var noche := [LIBRO_AB, HORA, CERA, ["n_mision", "a", "normal", "cera:3"], ["n_cera", 3, "mision", 4], FIN]
	for caso: Array in [["una noche automática", {"automatico": 1}, noche],
			["una noche con el libro apagado", {"n.libro.encendido": 0}, noche],
			["una grabación de otra cosa", {"juego": "duelo"}, noche],
			["una noche en la que el libro no arrancó", {}, noche.slice(1)]]:
		var c := _limpiar("no_cuenta")
		_graba(c, "20261222-010000", [caso[2]], caso[1])
		var p := Progreso.de(Progreso.leer(c), "IÑAKI")
		_igual("no cuenta: %s" % caso[0], p, vacio)
	# Y una de antes del libro, sin sus líneas en la cabecera.
	var vieja := _limpiar("no_cuenta")
	var g := Telemetria.new()
	g.abrir(vieja, "20261221-010000", "IÑAKI", "noche", {"automatico": 0, "juego": "una_noche"})
	g.apuntar(0.0, "noche1", "tramo_ini", "noche")
	g.apuntar(1.0, "noche1", "n_hora", 1)
	g.cerrar()
	_igual("no cuenta: una noche de antes del libro", Progreso.leer(vieja), {})
	# La misma, buena, sí (con su nombre con eñe, en mayúsculas).
	var c1 := _limpiar("cuenta")
	_graba(c1, "20261222-010000", [noche])
	_igual("cuenta: una noche acabada", Progreso.de(Progreso.leer(c1), "iñaki"), {"cera": 4, "cumplidas": ["a"],
		"abiertas": [], "por_estrenar": [], "fallos": {}, "noches": 1})
	# COPIADA con otro nombre, no cuenta otra vez; otra noche con la misma fecha, sí.
	var una := Progreso.leer(c1)
	DirAccess.copy_absolute(c1.path_join(DirAccess.get_files_at(c1)[0]), c1.path_join("20261222-010000_INAKI_noche - copia.csv"))
	_igual("la misma grabación copiada no da la cera otra vez", Progreso.leer(c1), una)
	_graba(c1, "20261222-010000", [[["n_libro", "b", "", 4], HORA, CERA, FIN]])
	_igual("dos noches distintas con la misma fecha y hora son dos", [Progreso.de(Progreso.leer(c1), "IÑAKI")["noches"],
		Progreso.de(Progreso.leer(c1), "IÑAKI")["cera"]], [2, 5])

	# DEJAR LA NOCHE: manda lo que decía aquella noche.
	for caso: Array in [[1, 4], [0, 0]]:
		var c := _limpiar("dejada")
		_graba(c, "20261222-010000", [noche.slice(0, -1)], {"n.libro.dejar_cobra": caso[0]})
		_igual("dejada con dejar_cobra = %d: la cera" % caso[0], Progreso.de(Progreso.leer(c), "IÑAKI")["cera"], caso[1])
		_graba(c, "20261222-020000", [noche], {"n.libro.dejar_cobra": caso[0]})
		_igual("acabada con dejar_cobra = %d: la cera" % caso[0], Progreso.de(Progreso.leer(c), "IÑAKI")["cera"], int(caso[1]) + 4)

	# NOCHES SIN CUMPLIR: solo las de la hora 1; dos iguales en un fichero son dos.
	var c2 := _limpiar("fallos")
	_graba(c2, "20261222-010000", [[LIBRO_AB, FIN], [LIBRO_AB, FIN]])
	_igual("sin la hora 1 no cuentan para la fácil, pero son noches", [Progreso.de(Progreso.leer(c2), "IÑAKI")["fallos"],
		Progreso.de(Progreso.leer(c2), "IÑAKI")["noches"]], [{}, 2])
	var c7 := _limpiar("iguales")
	_graba(c7, "20261222-010000", [[LIBRO_AB], [LIBRO_AB]])
	_igual("dos noches dejadas nada más empezar son dos", Progreso.de(Progreso.leer(c7), "IÑAKI")["noches"], 2)
	_graba(c2, "20261222-020000", [[LIBRO_AB, HORA, FIN], [LIBRO_AB, HORA, FIN]])
	_igual("dos noches con la hora 1", Progreso.de(Progreso.leer(c2), "IÑAKI")["fallos"], {"a": 2, "b": 2})
	var l := _libro(M_CAMPANAS.replace("[campanas]", "[a]") + M_FILAS.replace("[filas]", "[c]"), {},
		Progreso.de(Progreso.leer(c2), "IÑAKI"))
	_igual("la noche siguiente, la que se atasca sale fácil y la otra no", Array(l.ids_faciles()), ["a"])
	_graba(c2, "20261222-030000", [[LIBRO_AB, HORA, ["n_mision", "a", "facil", "cera:3"], ["n_cera", 3, "mision", 3], FIN]])
	_igual("la noche en que se cobra una, a las otras no se les cuenta (solo se cobra una por noche)",
		Progreso.de(Progreso.leer(c2), "IÑAKI")["fallos"], {"b": 2})
	_graba(c2, "20261222-040000", [[["n_libro", "b", "b", 3], HORA, FIN]])
	_igual("y la siguiente sin cobrar ninguna, sí", Progreso.de(Progreso.leer(c2), "IÑAKI")["fallos"], {"b": 3})

	# EL PREMIO: entra la noche siguiente, y es «por estrenar» hasta que sale en una oferta.
	var c3 := _limpiar("premio")
	var oferta := ["n_oferta", 1, "coro", "braseros"]
	_graba(c3, "20261222-010000", [[LIBRO_AB, oferta, ["n_mision", "a", "normal", "mejora:tres_golpes"], FIN]])
	var p3 := Progreso.de(Progreso.leer(c3), "IÑAKI")
	_igual("abierta y por estrenar, aunque hubiera ofertas esa noche", [p3["abiertas"], p3["por_estrenar"], p3["cera"]],
		[["tres_golpes"], ["tres_golpes"], 0])
	_graba(c3, "20261222-020000", [[["n_libro", "b", "", 0], FIN]])
	_igual("una noche sin ofertas no la estrena", Progreso.de(Progreso.leer(c3), "IÑAKI")["por_estrenar"], ["tres_golpes"])
	_graba(c3, "20261222-030000", [[["n_libro", "b", "", 0], oferta, FIN]])
	_igual("una oferta en la que no sale, tampoco (esa noche estaba apagada)",
		Progreso.de(Progreso.leer(c3), "IÑAKI")["por_estrenar"], ["tres_golpes"])
	var con_ella := ["n_oferta", 2, "coro+catacumba", "tres_golpes+vela"]
	_graba(c3, "20261222-040000", [[["n_libro", "b", "", 0], oferta, con_ella, FIN]])
	p3 = Progreso.de(Progreso.leer(c3), "IÑAKI")
	_igual("la oferta en que sale, sí; y sigue abierta", [p3["abiertas"], p3["por_estrenar"]], [["tres_golpes"], []])

	# EL ORDEN es el de la fecha de la sesión, no el de escribirlas en el disco.
	var c4 := _limpiar("orden")
	_graba(c4, "20261222-030000", [[["n_libro", "b", "", 0], ["n_oferta", 1, "lapidas", "cuenco"], FIN]])
	_graba(c4, "20261222-010000", [[LIBRO_AB, ["n_mision", "a", "normal", "mejora:cuenco"], FIN]])
	_igual("de la más vieja a la más nueva", Progreso.de(Progreso.leer(c4), "IÑAKI")["por_estrenar"], [])

	# CADA PERSONA, lo suyo.
	_graba(c4, "20261222-040000", [noche], {}, "FÁTIMA")
	var dos := Progreso.leer(c4)
	_igual("dos personas", [dos.size(), Progreso.de(dos, "FÁTIMA")["cera"], Progreso.de(dos, "IÑAKI")["cera"]], [2, 4, 0])

	# UN FICHERO CORTADO a media línea, y uno con basura.
	var c5 := _limpiar("cortado")
	var ruta := _graba(c5, "20261222-010000", [[LIBRO_AB, HORA, CERA]])
	var texto := FileAccess.get_file_as_string(ruta)
	texto = texto.substr(0, texto.find("# cerrada=")) + "2.0;noche1;n_cera;50;hora;51;0"
	var fa := FileAccess.open(ruta, FileAccess.WRITE)
	fa.store_string(texto)
	fa.close()
	_igual("el último renglón a medias no vale", Progreso.de(Progreso.leer(c5), "IÑAKI")["cera"], 1)
	_graba(c5, "20261222-020000", [[LIBRO_AB, ["n_cera", -7, "hora", 0], ["n_cera", "x", "hora", 0], ["n_mision"], FIN]])
	_igual("la cera nunca baja", Progreso.de(Progreso.leer(c5), "IÑAKI")["cera"], 1)

	# LA PARTIDA ABIERTA: el fichero crece de una lectura a otra, y se vuelve a leer.
	var c6 := _limpiar("crece")
	var g6 := Telemetria.new()
	g6.abrir(c6, "20261222-010000", "IÑAKI", "noche", {"automatico": 0, "juego": "una_noche",
		"n.libro.encendido": 1, "n.libro.dejar_cobra": 1})
	for i in 3:
		g6.apuntar(0.0, "noche%d" % (i + 1), "tramo_ini", "noche")
		g6.apuntar(0.0, "noche%d" % (i + 1), "n_libro", "a", "", i)
		g6.apuntar(1.0, "noche%d" % (i + 1), "n_cera", 1, "hora", 1)
		g6.volcar()
		_igual("el fichero abierto, con %d noches" % (i + 1), Progreso.de(Progreso.leer(c6), "IÑAKI")["cera"], i + 1)
	g6.cerrar()

	_corte()
	_que_renglones()
	_que_ofertas()
	_ida_y_vuelta()
	_cuanto_tarda()

## EL JUEGO SE CIERRA DE GOLPE entre el renglón de la misión cobrada y el de su cera: la misión
## no vuelve a salir, así que su cera sale de su premio. Y nunca se cuenta dos veces.
func _corte() -> void:
	var antes := [LIBRO_AB, HORA, CERA, ["n_mision", "a", "normal", "cera:3"]]
	# [qué, cómo acaba el fichero detrás de `antes`, la cera que tiene que quedar]
	for caso: Array in [["sin el renglón de la cera", "", 4], ["con el renglón a medias", "1.0;noche1;n_cera;3;mis", 4],
			["con el renglón entero y nada más", "1.0;noche1;n_cera;3;mision;4;0\n", 4],
			["con el renglón entero y el final", "1.0;noche1;n_cera;3;mision;4;0\n9.0;noche1;n_fin;9;1;0;0\n", 4],
			["con el renglón entero y otra hora detrás", "1.0;noche1;n_cera;3;mision;4;0\n2.0;noche1;n_cera;2;hora;6;0\n", 6]]:
		var c := _limpiar("corte")
		var ruta := _graba(c, "20261222-010000", [antes])
		var texto := FileAccess.get_file_as_string(ruta)
		var fa := FileAccess.open(ruta, FileAccess.WRITE)
		fa.store_string(texto.substr(0, texto.find("# cerrada=")) + str(caso[1]))
		fa.close()
		var p := Progreso.de(Progreso.leer(c), "IÑAKI")
		_igual("corte tras la misión, %s" % caso[0], [p["cumplidas"], p["cera"]], [["a"], caso[2]])
	# Leída con la noche a medias y otra vez con su cera ya escrita: la misma, no el doble.
	var c2 := _limpiar("corte")
	var g := Telemetria.new()
	g.abrir(c2, "20261222-010000", "IÑAKI", "noche", {"automatico": 0, "juego": "una_noche",
		"n.libro.encendido": 1, "n.libro.dejar_cobra": 1})
	g.apuntar(0.0, "noche1", "tramo_ini", "noche")
	g.apuntar(0.0, "noche1", "n_libro", "a", "", 0)
	var va: Array = []
	for x: Array in [["n_mision", "a", "normal", "cera:3"], ["n_cera", 3, "mision", 3], ["n_fin", 9.0, 0, 0]]:
		g.apuntar(1.0, "noche1", x[0], x[1], x[2], x[3])
		g.volcar()
		va.append(Progreso.de(Progreso.leer(c2), "IÑAKI")["cera"])
	g.cerrar()
	_igual("corte: el fichero que crece no la cuenta dos veces", va, [3, 3, 3])
	# La noche de detrás, en el mismo fichero, no le presta su cera; y una mejora no da cera.
	var c3 := _limpiar("corte")
	_graba(c3, "20261222-010000", [antes, [["n_libro", "b", "", 4], ["n_mision", "b", "normal", "cera:2"],
		["n_cera", 2, "mision", 2], FIN], [["n_libro", "c", "", 6], ["n_mision", "c", "normal", "mejora:cuenco"], FIN]])
	_igual("corte: cada noche con lo suyo", Progreso.de(Progreso.leer(c3), "IÑAKI")["cera"], 1 + 3 + 2)
	# Con `dejar_cobra = false`, una noche cortada no da nada, tampoco esto.
	var c4 := _limpiar("corte")
	_graba(c4, "20261222-010000", [antes], {"n.libro.dejar_cobra": 0})
	_igual("corte: sin dejar_cobra, nada", Progreso.de(Progreso.leer(c4), "IÑAKI"), Progreso.estado_vacio())

## El libro que monta `repetir.gd` para cruzar una noche grabada: sale de la grabación, y de
## `misiones.cfg` solo si hace falta.
func _repetir() -> void:
	var n := _nums({})
	var mala := _escribe("mal.cfg", "hola\n")
	var buena := _escribe("misiones.cfg", M_FILAS + M_HORA)
	# QUIEN YA LAS HA CUMPLIDO TODAS: `n_libro` vacío y ningún `n_pide`. Su cera de las horas
	# sale igual, esté como esté `misiones.cfg`.
	var nada: Array[Dictionary] = []
	for ruta: String in [buena, mala, _carpeta.path_join("no_esta.cfg")]:
		var l := Repetir.libro_de(n, ["", "", "20"], nada, ruta)
		l.empezar(Repetir.estado_de(l, ["", "", "20"]))
		var sale := [l.renglones_ini(), l.cerrado, l.error]
		l.al_toque(2)
		l.cerrar()
		_igual("repetir: sin misiones a la vista, con %s" % ruta.get_file(), [sale, l.cera_noche, l.cobrada],
			[[[["n_libro", "", "", 20]], false, ""], 3, ""])
	# Con misiones a la vista y sus `n_pide`, el fichero tampoco se mira.
	var pide: Array[Dictionary] = [Libro.mision_de_renglon("filas", "filas_en+2+30", "cera:2")]
	var l1 := Repetir.libro_de(n, ["filas", "filas", "0"], pide, mala)
	l1.empezar(Repetir.estado_de(l1, ["filas", "filas", "0"]))
	_igual("repetir: con sus `n_pide`, lo que dicen ellos", [l1.renglones_ini(), l1.error],
		[[["n_libro", "filas", "filas", 0], ["n_pide", "filas", "filas_en+2+30", "cera:2"]], ""])
	# Con misiones a la vista y SIN `n_pide`, hace falta el fichero: con él sale; sin él, se dice.
	var l2 := Repetir.libro_de(n, ["hora", "", "7"], nada, buena)
	l2.empezar(Repetir.estado_de(l2, ["hora", "", "7"]))
	_igual("repetir: sin `n_pide`, las del fichero", [l2.renglones_ini()[0], l2.error], [["n_libro", "hora", "", 7], ""])
	for ruta: String in [mala, _carpeta.path_join("no_esta.cfg")]:
		var l3 := Repetir.libro_de(n, ["hora", "", "7"], nada, ruta)
		l3.empezar(Repetir.estado_de(l3, ["hora", "", "7"]))
		_comprobar("repetir: y si hace falta y no vale, la causa (%s)" % ruta.get_file(),
			Repetir.causa_del_libro(l3).contains("la grabación no trae sus `n_pide`")
			and Repetir.causa_del_libro(l3).contains(ruta.get_file() + ": "), Repetir.causa_del_libro(l3))
	_igual("repetir: sin causa que decir, nada", Repetir.causa_del_libro(l2), "")

## Los renglones que se buscan son los mismos que saldrían mirando el fichero línea a línea,
## una vez cada uno y en su orden (también con misiones que se llaman como un renglón).
func _que_renglones() -> void:
	var c := _limpiar("renglones")
	var ruta := _graba(c, "20261222-010000", [[["n_libro", "n_hora+tramo_ini", "", 0], ["n_pide", "n_hora", "horas+3+0", "cera:2"],
		["n_luz"], ["pos", 1, 2, 3], HORA, ["n_vela", 3, 2, 1], CERA, ["n_oferta", 1, "coro", "braseros"], ["bumper", 1],
		["n_mision", "n_hora", "normal", "cera:2"], ["n_cera", 2, "mision", 3], ["n_mejora", "vela"], FIN],
		[LIBRO_AB, HORA, CERA]])
	var texto := FileAccess.get_file_as_string(ruta)
	var a_mano: Array = []
	for linea in texto.split("\n"):
		var campos := linea.strip_edges().split(";")
		if campos.size() == 7 and Progreso.RENGLONES.has(campos[2]):
			a_mano.append(campos)
	_igual("los renglones de una grabación", Progreso._renglones(texto), a_mano)
	_igual("y son los que tienen que ser", a_mano.size(), 12)

## Las ofertas de la noche recién jugada, que el libro saca de cuántas hubo y de lo que se
## cogió, son las que de verdad se abrieron: cien noches al azar con las mejoras de verdad.
func _que_ofertas() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 20261223
	var mal := ""
	var estrenadas := 0
	var a_medias := 0
	var lista := M_RAILES + M_CAMPANAS.replace("cera = 3", "mejora = fuelle") + M_FILAS.replace("cera = 2", "mejora = pabilo") \
		+ M_HORA.replace("cera = 5", "mejora = cuenco")
	var ruta := _escribe("misiones.cfg", lista)
	for i in 100:
		var nums := {"mejoras.encendidas": true}
		var estado := Progreso.estado_vacio()
		for que: String in Libro.MEJORAS_DE_PREMIO:
			nums["mejoras." + que] = rng.randf() < 0.8
			if rng.randf() < 0.7:
				(estado["abiertas"] as Array).append(que)
				if rng.randf() < 0.8:
					(estado["por_estrenar"] as Array).append(que)
		var l := Libro.new()
		l.aplicar(Nums.new(nums))
		l.leer_misiones(ruta)
		l.empezar(estado)
		var m := MejorasNoche.new()
		m.aplicar(Nums.new(nums))
		m.reiniciar()
		m.primero.assign(l.mejoras_por_estrenar())
		for que: String in MejorasNoche.MEJORAS:
			if m.ofrecer[que] and not l.mejoras_de_la_noche().has(que):
				m.cerradas.append(que)
		var salieron: Array = []
		m.oferta_abierta.connect(func(_num: int) -> void: salieron.append_array(m.encendidos.values()))
		m.mejora_cogida.connect(func(que: String, _s: String) -> void: l.al_mejora(que))
		for k in rng.randi_range(0, 9):
			match rng.randi() % 4:
				0: m.tras_toque(k == 0, rng.randi() % 3)
				1: m.al_rail("estacion")
				2: m.al_rail("gusano")
				3: m.al_banco(0)
		var debe: Array = (estado["por_estrenar"] as Array).filter(func(que: String) -> bool: return not salieron.has(que))
		var habia: int = (estado["por_estrenar"] as Array).size()
		var noche := l.noche(true, m.ofertas_hechas)
		Progreso.sumar_noche(estado, noche)
		var distintas := {}
		for que: String in salieron:
			distintas[que] = true
		if estado["por_estrenar"] != debe or not distintas.has_all(noche["ofrecidas"]) \
				or distintas.size() != (noche["ofrecidas"] as Array).size():
			mal += " [%d: ofertas %d, cogidas %s, salieron %s: quedan %s, debe %s]" % [i, m.ofertas_hechas, m.cogidas, salieron,
				estado["por_estrenar"], debe]
		estrenadas += habia - debe.size()
		a_medias += 1 if m.ofertas_hechas > 0 and not debe.is_empty() else 0
	_igual("las que se estrenan son las que salieron en las ofertas", mal, "")
	_comprobar("(y hubo de todo)", estrenadas > 20 and a_medias > 10, "estrenadas %d, a medias %d" % [estrenadas, a_medias])

## Tres noches seguidas jugadas con el libro, apuntadas como las tiene que apuntar la
## escena: leer las grabaciones da lo mismo que sumar cada noche al acabarla.
func _ida_y_vuelta() -> void:
	var c := _limpiar("vuelta")
	var lista := M_RAILES + M_CAMPANAS + M_FILAS + M_HORA
	var estado := Progreso.estado_vacio()
	var vistas: Array = []
	for k in 4:
		var l := _libro(lista, CON_MEJORAS, estado)
		vistas.append([Array(l.ids_a_la_vista()), Array(l.ids_faciles()), l.mejoras_de_la_noche().has("tres_golpes"),
			l.mejoras_por_estrenar().size()])
		var g := Telemetria.new()
		g.abrir(c, "20261222-0%d0000" % (k + 1), "IÑAKI", "noche", {"automatico": 0, "juego": "una_noche",
			"n.libro.encendido": 1, "n.libro.dejar_cobra": 1})
		var apunta := func(tipo: String, x: Variant = "", y: Variant = "", z: Variant = "") -> void:
			g.apuntar(l.ahora, "noche1", tipo, x, y, z)
		l.mision_cumplida.connect(func(id: String, v: String, p: String) -> void: apunta.call("n_mision", id, v, p))
		l.cera_ganada.connect(func(n: int, de: String) -> void: apunta.call("n_cera", n, de, l.cera_noche))
		apunta.call("tramo_ini", "noche", 0.0)
		apunta.call("n_libro", "+".join(l.ids_a_la_vista()), "+".join(l.ids_faciles()), int(estado["cera"]))
		# (La recién abierta va la primera de su sitio.)
		apunta.call("n_oferta", 1, "coro", "tres_golpes" if l.mejoras_por_estrenar().has("tres_golpes") else "braseros")
		apunta.call("n_hora", 1)
		l.al_toque(1)
		if k == 0:
			# Se cumple a mitad de la noche: la mejora no entra en esta.
			l.al_rail("orbita")
			l.al_rail("cometa")
			l.avanzar(1.0)
			_igual("premio: esta noche todavía no", [l.cobrada, l.mejoras_de_la_noche().has("tres_golpes"),
				l.mejoras_por_estrenar().size()], ["railes", false, 0])
		if k == 3:
			l.al_toque(1)
		l.avanzar(2.0)
		l.cerrar()
		if k != 1:
			apunta.call("n_fin", 100.0, 1, 0)
		g.cerrar()
		Progreso.sumar_noche(estado, l.noche(k != 1, 1))
		_igual("noche %d: leída y sumada, lo mismo" % (k + 1), Progreso.de(Progreso.leer(c), "IÑAKI"), estado)
	_igual("lo que se vio cada noche", vistas, [
		[["railes", "campanas", "filas"], [], false, 0],
		[["campanas", "filas", "hora"], [], true, 1],
		[["campanas", "filas", "hora"], [], true, 0],
		[["campanas", "filas", "hora"], ["campanas", "filas", "hora"], true, 0]])
	# La noche 1 cobró una: no cuenta para la fácil de las otras. La 2 y la 3, sí, y en la 4 van
	# las tres fáciles: con dos toques, las campanadas y la hora a la vez, y se cobra la primera.
	_igual("al final", [estado["cumplidas"], estado["cera"], estado["abiertas"]], [["railes", "campanas"], 4 + 3, ["tres_golpes"]])

func _cuanto_tarda() -> void:
	var c := _limpiar("muchas")
	var relleno: Array = [LIBRO_AB, HORA, CERA]
	for i in 3000:
		relleno.append(["pos", 200, 700, i])
	relleno.append(FIN)
	for i in 40:
		_graba(c, "20261222-01%02d00" % i, [relleno])
	var t0 := Time.get_ticks_usec()
	var p := Progreso.de(Progreso.leer(c), "IÑAKI")
	var t1 := Time.get_ticks_usec()
	var otra := Progreso.de(Progreso.leer(c), "IÑAKI")
	print("  leer 40 noches de unos 90 KB: %.0f ms la primera vez, %.1f la segunda" % [(t1 - t0) / 1000.0,
		(Time.get_ticks_usec() - t1) / 1000.0])
	_igual("leídas otra vez, lo mismo", otra, p)
	_igual("cuarenta noches", [p["noches"], p["cera"]], [40, 40])
	_limpiar("muchas")

# ------------------------------------------- lo que despierta la cera, de noche en noche

const TODO_DESPIERTO: Array[String] = ["campana", "anima", "doble", "regalo"]

## Los números de estas noches: despertares encendidos, las siete mejoras, y horas y vela con
## las que una noche al azar cumple unas cuantas horas y se apaga.
func _nums_cera(cambios: Dictionary = {}) -> Numeros:
	var c := {"libro.despertares": true, "horas.precio_hora_1": 400.0, "horas.animas_por_hora": 60.0,
		"horas.subida": 2.5, "mejoras.fuelle": true, "mejoras.pabilo": true, "vela.tope": 250.0,
		"vela.por_drenaje": 10.0}
	c.merge(cambios, true)
	return _nums(c)

## Juega una sesión de noches al azar (semilla fija) y la graba como la graba la escena: los
## sucesos de cada tic, «en el saque» y `avanzar`; los mismos renglones, con sus redondeos; la
## cabecera, DESPUÉS de `empezar_con`; y lo que trae la persona, leído de las grabaciones al
## empezar cada noche. `noches`, un número por noche: a qué segundo se deja (0, cuando se apague
## la vela). Devuelve {ruta, noches: [{despiertos, carga, animas, cera, traia, actuan,
## horas, acabada, gana, dice, abside, tope, crece}]}. Con `guion` ({tic: [sucesos]}) pasan esos, y no los
## del azar. Los sucesos los pasa a las reglas `repetir.gd::_aplicar`, el mismo
## que los repite: lo que se compara es la noche, no esa traducción (la mira la escena).
func _juega(rep: Object, carpeta: String, sesion: String, persona: String, n: Numeros, noches: Array, semilla: int,
		lista: String = M_RAILES + M_CAMPANAS + M_FILAS + M_HORA, guion: Dictionary = {}) -> Dictionary:
	var r := ReglasNoche.new()
	r.ruta_misiones = _escribe("misiones.cfg", lista)
	r.aplicar(n)
	var g := Telemetria.new()
	var ahora := [0.0, ""]
	var apunta := func(tipo: String, a: Variant = "", b: Variant = "", c: Variant = "") -> void:
		if g.abierta():
			g.apuntar(ahora[0], ahora[1], tipo, a, b, c)
	r.campana_tocada.connect(func(x: String, s: float, v: float) -> void: apunta.call("n_toca", x, snappedf(s, 0.1), snappedf(v, 0.01)))
	r.hora_cumplida.connect(func(x: int) -> void: apunta.call("n_hora", x))
	r.amanece.connect(func() -> void: apunta.call("n_alba"))
	r.vela_encendida.connect(func() -> void: apunta.call("n_luz"))
	var actuan: Array = []
	r.despertar_actua.connect(func(cual: String, e: float, v: float) -> void: actuan.append([cual, e, v]))
	var abside: Array = []     # [a qué segundo de la noche, encendido]
	var empezo := [0.0]
	r.abside_cambiado.connect(func(si: bool) -> void: abside.append([snappedf(ahora[0] - empezo[0], 0.01), si]))
	if r.libro != null:
		r.libro.mision_cumplida.connect(func(id: String, v: String, p: String) -> void: apunta.call("n_mision", id, v, p))
		r.libro.cera_ganada.connect(func(x: int, de: String) -> void: apunta.call("n_cera", x, de, r.libro.cera_noche))
	var m = r.mejoras
	m.oferta_abierta.connect(func(num: int) -> void: apunta.call("n_oferta", num,
		"+".join(PackedStringArray(m.encendidos.keys())), "+".join(PackedStringArray(m.encendidos.values()))))
	m.mejora_cogida.connect(func(que: String, sitio: String) -> void: apunta.call("n_mejora", que, sitio, m.ofertas_hechas))
	var rng := RandomNumberGenerator.new()
	rng.seed = semilla
	var salen: Array = []
	var t0 := 0.0
	for k in noches.size():
		var tope := float(noches[k])
		ahora[0] = t0
		ahora[1] = "noche%d" % (k + 1)
		actuan.clear()
		abside.clear()
		empezo[0] = t0
		g.volcar()
		var trae := Progreso.de(Progreso.leer(carpeta), persona)
		r.reiniciar()
		r.empezar_con(trae)
		var como := {"despiertos": r.despiertos, "carga": r.carga, "animas": r.animas, "cera": r.cera_inicio,
			"traia": int(trae["cera"]), "tope": r.vela_tope}
		if not g.abierta():
			var cab := {"automatico": 0, "fisica_hz": 120, "juego": "una_noche", "huella": n.huella()}
			cab.merge(r.cabecera(), true)
			g.abrir(carpeta, sesion, persona, "noche", cab)
		var st := {"saque": true}
		apunta.call("tramo_ini", "noche", 0.0)
		apunta.call("saque")
		r.saque()
		for x: Array in r.renglones_ini():
			apunta.call(x[0], x[1], x[2], x[3])
		var tic := 0
		while not r.terminada and (tope <= 0.0 or tic < int(tope * 120.0)) and tic < 120 * 1800:
			tic += 1
			ahora[0] = t0 + tic / 120.0
			var pasan: Array = guion.get(tic, [])
			if guion.is_empty() and rng.randf() < 0.012:
				pasan = [_suceso_al_azar(rng, st["saque"], r.llena_por)]
			for fila: Array in pasan:
				apunta.callv(fila)
				rep._aplicar(r, [0.0, "", fila[0], str(fila[1]), str(fila[2]), str(fila[3])], st)
			r.poner_en_saque(st["saque"])
			r.avanzar(1.0 / 120.0)
			if tic % 600 == 0:
				apunta.call("n_vela", snappedf(r.vela, 0.1), snappedf(r.repique, 1.0), snappedf(r.animas, 0.1))
		r.dejar()
		if r.terminada:
			apunta.call("n_fin", snappedf(r.reloj, 0.01), r.horas_cumplidas, 1 if r.alba else 0)
		apunta.call("tramo_fin", "vela" if r.terminada else "abandono", snappedf(tic / 120.0, 0.01), 0)
		como.merge({"actuan": actuan.duplicate(true), "abside": abside.duplicate(true), "horas": r.horas_cumplidas, "acabada": r.terminada,
			"gana": r.libro.cera_noche if r.libro != null else 0, "crece": r.vela_crecida,
			"dice": r.libro.renglones_fin(r.terminada)[-1] if r.libro != null else ""})
		salen.append(como)
		t0 = ahora[0] + 1.0
	g.cerrar()
	return {"ruta": g.ruta, "noches": salen}

## Un suceso de la mesa, como lo apunta la escena: [tipo, a, b, c]. En el saque, salir de él.
func _suceso_al_azar(rng: RandomNumberGenerator, en_saque: bool, llena_por: String) -> Array:
	if en_saque:
		return ["r_out", "lanzadera", "", ""]
	var x := rng.randf()
	var rail: String = ["orbita", "cometa", "estacion", "gusano", "escalinata", "altar"][rng.randi() % 6]
	if llena_por != "" and rng.randf() < 0.6:
		rail = llena_por
	if x < 0.25:
		return ["bumper", 160, 742 if rng.randf() < 0.7 else 262, ""]
	if x < 0.32:
		return ["diana", rng.randi() % 3, 100, 700]
	if x < 0.36:
		return ["banco", rng.randi() % 3, "", ""]
	if x < 0.40:
		return ["plat_in", rng.randi() % 2, "", ""]
	if x < 0.50:
		return ["toque", 300, 150, 1200]
	if x < 0.68:
		return ["r_in", rail, 900, "%.6f" % rng.randf_range(0.4, 1.6)]
	if x < 0.95:
		return ["r_out", rail, "", ""]
	if x < 0.98:
		return ["r_fail", rail, "", ""]
	return ["drena", "centro", "", ""]

## Repite las grabaciones de `carpeta` con los números de su cabecera, como se cruzan las de
## verdad. 0, sin diferencias ni nada sin cruzar (si las hay, `repetir.gd` las escribe).
func _repite(rep: Object, carpeta: String) -> int:
	return rep._cruzar(rep._ficheros(carpeta), null, "", true)

## Que en esas noches hayan actuado los dos que actúan (si no, repetirlas no probaría nada).
func _actuaron(noches: Array) -> bool:
	for x: Dictionary in noches:
		var cuales: Array = (x["actuan"] as Array).map(func(a: Array) -> String: return a[0])
		if cuales.count("doble") != 1 or not cuales.has("regalo") or not (x["actuan"] as Array).any(
				func(a: Array) -> bool: return a[0] == "regalo" and a[1] > 0.0):
			return false
	return true

func _despertares() -> void:
	# (Al crearse sin órdenes dice «hace falta --cruzar…»: no es de esta sonda ni es un fallo.)
	var rep: Object = Repetir.new()
	# LOS CUATRO, con 25 de cera ganada: grabada y repetida, la misma noche.
	var c := _limpiar("cera")
	_graba(c, "20261220-010000", [[["n_libro", "a", "", 0], ["n_cera", 25, "hora", 25], FIN]])
	var j := _juega(rep, c, "20261221-010000", "IÑAKI", _nums_cera(), [0.0], 11)
	var x: Dictionary = j["noches"][0]
	_igual("cera: con 25 ganada en otra noche, los cuatro", [x["despiertos"], x["carga"], x["animas"], x["cera"]],
		[TODO_DESPIERTO, 0.5, 10.0, 25])
	_comprobar("cera: y en esa noche actúan el doble (una vez) y los 10 s por hora, y se apaga la vela",
		_actuaron(j["noches"]) and x["acabada"], str(x))
	DirAccess.remove_absolute(rep._ficheros(c)[0])
	_igual("cera: la noche con los cuatro, repetida: diferencias", _repite(rep, c), 0)
	# LO MISMO con 25 prestada y nada propio.
	c = _limpiar("cera")
	j = _juega(rep, c, "20261221-010000", "IÑAKI", _nums_cera({"libro.cera_prestada": 25.0}), [0.0], 12)
	x = j["noches"][0]
	_igual("cera: con 25 prestada y ninguna propia, los cuatro", [x["despiertos"], x["traia"]], [TODO_DESPIERTO, 0])
	_comprobar("cera: y también actúan", _actuaron(j["noches"]) and x["acabada"], str(x))
	_igual("cera: la noche con la prestada, repetida: diferencias", _repite(rep, c), 0)
	# LA VELA QUE CRECE, en dos noches seguidas de la misma sesión: 10 s por hora cumplida, que entran
	# todos, y la segunda empieza con el tope de siempre (repetida, cada una se juega con reglas nuevas).
	c = _limpiar("cera")
	j = _juega(rep, c, "20261221-010000", "IÑAKI", _nums_cera({"libro.cera_prestada": 25.0}), [0.0, 0.0], 19)
	for i in 2:
		x = j["noches"][i]
		var regalos: Array = (x["actuan"] as Array).filter(func(a: Array) -> bool: return a[0] == "regalo")
		_comprobar("cera: noche %d: cada hora hace crecer la vela 10 s y entran todos" % (i + 1), int(x["horas"]) >= 1
			and x["crece"] == 10.0 * int(x["horas"]) and regalos.all(func(a: Array) -> bool: return is_equal_approx(a[1], a[2])), str(x))
		_igual("cera: noche %d: empieza con el tope de los números" % (i + 1), x["tope"], 250.0)
	_igual("cera: y la cabecera lleva ese", Repetir.leer(j["ruta"])["meta"]["n.vela.tope"].to_float(), 250.0)
	_igual("cera: las dos noches de la vela que crece, repetidas: diferencias", _repite(rep, c), 0)
	# DOS NOCHES EN UN FICHERO: la primera, de cero; la segunda, con lo que ganó la primera. El
	# umbral del ánima se pone en lo que ha ganado la primera: justo en él, despierta.
	c = _limpiar("cera")
	j = _juega(rep, c, "20261221-010000", "IÑAKI", _nums_cera(), [0.0], 13)
	var gana: int = j["noches"][0]["gana"]
	_comprobar("cera: la primera noche gana cera (y no despierta nada)", gana >= 2 and j["noches"][0]["despiertos"].is_empty(), str(j["noches"][0]))
	for caso: Array in [[gana, ["campana", "anima"]], [gana + 1, ["campana"]]]:
		c = _limpiar("cera")
		j = _juega(rep, c, "20261221-010000", "IÑAKI", _nums_cera({"libro.despierta_anima": float(caso[0]),
			"libro.despierta_doble": 900.0, "libro.despierta_regalo": 900.0}), [0.0, 0.0], 13)
		_igual("cera: ganados %d, con el umbral del ánima en %d, la segunda noche despierta" % [gana, caso[0]],
			[j["noches"][0]["gana"], j["noches"][0]["despiertos"].size(), Array(j["noches"][1]["despiertos"])], [gana, 0, caso[1]])
		_igual("cera: esas dos noches del mismo fichero, repetidas: diferencias", _repite(rep, c), 0)
	# OTRA PERSONA, con las mismas grabaciones delante, no hereda nada.
	j = _juega(rep, c, "20261221-020000", "FÁTIMA", _nums_cera(), [1.0], 14)
	_igual("cera: otra persona no hereda", [j["noches"][0]["despiertos"].size(), j["noches"][0]["carga"], j["noches"][0]["traia"]], [0, 0.0, 0])
	# LA PRESTADA NO ES TUYA: con 20 prestada y 5 propia, lo apuntado y lo que se dice son 5.
	c = _limpiar("cera")
	_graba(c, "20261220-010000", [[["n_libro", "a", "", 0], ["n_cera", 5, "hora", 5], FIN]])
	j = _juega(rep, c, "20261221-010000", "IÑAKI", _nums_cera({"libro.cera_prestada": 20.0}), [0.0], 15)
	x = j["noches"][0]
	var g := Repetir.leer(j["ruta"])
	var apuntado := (g["eventos"] as Array).filter(func(ev: Array) -> bool: return ev[2] == "n_libro").map(func(ev: Array) -> String: return ev[5])
	var ceras := (g["eventos"] as Array).filter(func(ev: Array) -> bool: return ev[2] == "n_cera").map(func(ev: Array) -> int: return int(ev[3]))
	_igual("cera: con 20 prestada y 5 propia despierta con 25, y `n_libro` dice 5", [x["cera"], x["despiertos"], apuntado], [25, TODO_DESPIERTO, ["5"]])
	_igual("cera: lo que suman sus `n_cera` y lo que queda después no llevan la prestada", [ceras.reduce(func(a: int, b: int) -> int: return a + b, 0),
		Progreso.de(Progreso.leer(c), "IÑAKI")["cera"], x["dice"]], [x["gana"], 5 + int(x["gana"]),
		"Cera de esta noche: %d. De todas tus noches: %d." % [x["gana"], 5 + int(x["gana"])]])
	# LA NOCHE DEJADA A MEDIAS con una hora cumplida: con `dejar_cobra`, su cera despierta la
	# campana de la siguiente; sin él, no.
	for cobra: bool in [true, false]:
		c = _limpiar("cera")
		j = _juega(rep, c, "20261221-010000", "IÑAKI", _nums_cera({"libro.dejar_cobra": cobra}), [150.0, 1.0], 16)
		var una: Dictionary = j["noches"][0]
		_comprobar("cera: la noche dejada (dejar_cobra = %s) tenía hora y no se había apagado" % cobra,
			int(una["horas"]) >= 1 and not una["acabada"] and int(una["gana"]) >= 1, str(una))
		_igual("cera: tras dejarla con dejar_cobra = %s, la siguiente empieza con" % cobra,
			[j["noches"][1]["carga"], j["noches"][1]["despiertos"].has("campana")], [0.5, true] if cobra else [0.0, false])
		_igual("cera: y las dos, repetidas: diferencias", _repite(rep, c), 0)
	# UNA NOCHE SIN LIBRO (su lista estaba mal) y con cera prestada: no despertó nada, y repetida
	# tampoco, aunque quien la repita sí tenga una lista buena.
	c = _limpiar("cera")
	j = _juega(rep, c, "20261221-010000", "IÑAKI", _nums_cera({"libro.cera_prestada": 25.0}), [0.0], 17, "hola\n")
	_igual("cera: sin libro no despierta nada, ni con prestada", [j["noches"][0]["despiertos"].size(), j["noches"][0]["carga"], j["noches"][0]["actuan"]], [0, 0.0, []])
	_igual("cera: la noche sin libro, repetida: diferencias", _repite(rep, c), 0)
	rep.free()

# ------------------------------------------- el ÁBSIDE encendido, grabado y repetido

## [segundo de la noche, suceso]: dos subidas por la ESCALINATA (a los 2 y a los 16,5), un
## sumidero (a los 8) y una bola perdida (a los 19). Golpes arriba antes, durante y después, y dos
## campanadas: por el TOBOGÁN, con lo de la primera subida dentro, y por el ALTAR, ya apagado.
const NOCHE_DE_SUBIR := [[1.0, ["r_out", "lanzadera", "", ""]], [1.5, ["bumper", 200, 262, ""]],
	[2.0, ["r_out", "escalinata", "", ""]], [3.0, ["bumper", 200, 262, ""]], [3.5, ["diana", 2, 100, 400]],
	[4.0, ["banco", 2, "", ""]], [4.5, ["torno", 2, "", ""]], [5.0, ["plat_in", 1, "", ""]],
	[6.0, ["r_in", "altar", 1200, "0.900000"]], [6.5, ["r_out", "altar", "", ""]],
	[7.0, ["r_in", "sumidero_izq", 650, "0.100000"]], [8.0, ["r_out", "sumidero_izq", "", ""]],
	[9.0, ["bumper", 160, 742, ""]], [9.5, ["bumper", 200, 262, ""]],
	[10.0, ["r_in", "orbita", 1200, "1.200000"]], [10.5, ["r_out", "orbita", "", ""]], [11.0, ["r_out", "cometa", "", ""]],
	[16.0, ["r_in", "escalinata", 1200, "0.700000"]], [16.5, ["r_out", "escalinata", "", ""]],
	[17.0, ["bumper", 200, 262, ""]], [18.0, ["diana", 2, 100, 400]],
	[19.0, ["drena", "centro", "", ""]], [19.1, ["saque", "", "", ""]],
	[21.0, ["r_out", "lanzadera", "", ""]], [22.0, ["bumper", 200, 262, ""]],
	[23.0, ["r_in", "gusano", 1200, "1.500000"]], [23.5, ["r_out", "gusano", "", ""]], [25.0, ["r_out", "altar", "", ""]]]

## Las diferencias de una grabación con los números de SU cabecera, renglón a renglón. Exige que
## la cabecera cuadre con su huella: si no, `repetir.gd` ni la cruzaría, y eso no es una diferencia.
func _diferencias(rep: Object, ruta: String) -> PackedStringArray:
	var g := Repetir.leer(ruta)
	var n := Repetir.numeros_de_cabecera(g["meta"])
	_comprobar("ábside: la grabación trae sus números y su huella", n != null and n.huella() == g["meta"].get("huella", ""), str(g["meta"].get("huella", "")))
	var todas := PackedStringArray()
	for tr: Dictionary in Repetir.tramos(g["eventos"]):
		todas.append_array(rep._cruzar_tramo(rep._reglas(n, g["meta"]), n, tr, 120.0, -1.0, ruta.get_file()))
	return todas

func _abside() -> void:
	var rep: Object = Repetir.new()
	var guion := {}
	for x: Array in NOCHE_DE_SUBIR:
		guion[int(round(float(x[0]) * 120.0))] = [x[1]]
	var con := {"libro.despertares": false, "sala.subir_vale": 3.0, "tocan.altar": true}
	var c := _limpiar("abside")
	var j := _juega(rep, c, "20261223-010000", "IÑAKI", _nums_cera(con), [0.0], 1, M_RAILES + M_HORA, guion)
	var x: Dictionary = j["noches"][0]
	_igual("ábside: dos subidas, un sumidero y una bola perdida, hasta que se apaga la vela", [x["abside"], x["acabada"]],
		[[[2.0, true], [8.0, false], [16.5, true], [19.0, false]], true])
	_igual("ábside: esa noche, repetida: diferencias", [_repite(rep, c), Array(_diferencias(rep, j["ruta"]))], [0, []])
	# LA MISMA con la cabecera diciendo 1.0 (y su huella, para que se cruce): TIENE que dar otra cosa.
	var uno := con.duplicate()
	uno["sala.subir_vale"] = 1.0
	var texto := PackedStringArray()
	var cambiados := 0
	for linea in FileAccess.get_file_as_string(j["ruta"]).split("\n"):
		if linea.begins_with("# n.sala.subir_vale="):
			linea = "# n.sala.subir_vale=1"
			cambiados += 1
		elif linea.begins_with("# huella="):
			linea = "# huella=" + _nums_cera(uno).huella()
			cambiados += 1
		texto.append(linea)
	var fa := FileAccess.open(j["ruta"], FileAccess.WRITE)
	fa.store_string("\n".join(texto))
	fa.close()
	var difs := _diferencias(rep, j["ruta"])
	_comprobar("ábside: la misma con la cabecera a 1.0 DA diferencias, y la primera campanada es una", cambiados == 2
		and Array(difs).any(func(d: String) -> bool: return d.begins_with("toque 1: ")), "%d renglones cambiados · %s" % [cambiados, difs])
	# UNA NOCHE AL AZAR, con las siete mejoras y todo lo que cae, encendiéndose y apagándose.
	c = _limpiar("abside")
	j = _juega(rep, c, "20261223-020000", "IÑAKI", _nums_cera({"sala.subir_vale": 2.5, "libro.cera_prestada": 25.0}), [0.0], 18)
	x = j["noches"][0]
	_comprobar("ábside: una noche al azar lo enciende varias veces y se acaba", (x["abside"] as Array).size() >= 4 and x["acabada"], str(x))
	_igual("ábside: la noche al azar, repetida: diferencias", _repite(rep, c), 0)
	rep.free()

# =================================================================== 5. el fichero

func _ficheros() -> void:
	var bien := M_FILAS
	var casos := [
		["vacío", "", "no hay ninguna misión. Cada una empieza por su nombre entre corchetes: [dos_filas]."],
		["solo comentarios", "; nada\n\n", "no hay ninguna misión. Cada una empieza por su nombre entre corchetes: [dos_filas]."],
		["línea rara", bien + "hola\n", "la línea 7, «hola», no se entiende. Cada línea tiene que ser «nombre = valor», un comentario que empieza por «;» o el nombre de una misión entre corchetes."],
		["antes de la primera", "cera = 2\n" + bien, "la línea 1, «cera = 2», está antes de la primera misión. Ponla debajo del nombre de la suya, entre corchetes."],
		["nombre con mayúsculas", bien.replace("[filas]", "[Filas]"), "la línea 1, «[Filas]», no se entiende. El nombre de una misión va entre corchetes, en minúsculas y sin espacios ni tildes: [dos_filas]."],
		["misión repetida", bien + bien, "la línea 7, «[filas]», repite una misión que ya está en la línea 1. Ponle otro nombre."],
		["línea repetida", bien + "cera = 3\n", "la línea 7, «cera = 3», repite «cera» en la misma misión. Deja solo una."],
		["clase que no hay", bien.replace("filas_en", "filas"), "en [filas] (línea 1), no hay ninguna clase «filas». Las que valen: campanadas_en, campanadas_sin_perder, filas_en, braseros_seguidos, hora_antes, horas, railes_en, mejoras."],
		["sin clase", bien.replace("clase = filas_en\n", ""), "en [filas] (línea 1), falta la línea «clase». Las que valen: campanadas_en, campanadas_sin_perder, filas_en, braseros_seguidos, hora_antes, horas, railes_en, mejoras."],
		["falta un número", bien.replace("cuantas = 2\n", ""), "en [filas] (línea 1), falta la línea «cuantas»."],
		["sobra una línea", bien + "hora = 1\n", "en [filas] (línea 1), la línea «hora» sobra. Las que valen aquí: clase, mejora, cera, cuantas, facil_cuantas, segundos, facil_segundos."],
		["número con decimales", bien.replace("cuantas = 2", "cuantas = 2.5"), "en [filas] (línea 1), cuantas tiene que ser un número entero de 2 a 99, y pone «2.5»."],
		["una sola fila en un rato", bien.replace("cuantas = 2", "cuantas = 1"), "en [filas] (línea 1), cuantas tiene que ser un número entero de 2 a 99, y pone «1»."],
		["segundos de más", bien.replace("segundos = 60", "segundos = 9999"), "en [filas] (línea 1), facil_segundos tiene que ser un número entero de 5 a 3600, y pone «9999»."],
		["fácil más difícil", bien.replace("facil_segundos = 60", "facil_segundos = 20"), "en [filas] (línea 1), facil_segundos (20) pide más que segundos (30): la versión fácil tiene que ser más fácil."],
		["fácil igual", bien.replace("facil_segundos = 60", "facil_segundos = 30"), "en [filas] (línea 1), la versión fácil pide lo mismo que la normal. Tiene que ser más fácil."],
		["sin fácil", bien.replace("facil_segundos = 60\n", ""), "en [filas] (línea 1), falta su versión fácil: facil_cuantas o facil_segundos."],
		["dos premios", bien + "mejora = cuenco\n", "en [filas] (línea 1), el premio es uno solo: una línea «mejora» o una línea «cera», y están las dos."],
		["sin premio", bien.replace("cera = 2\n", ""), "en [filas] (línea 1), el premio es uno solo: una línea «mejora» o una línea «cera», y no hay ninguna."],
		["mejora que no hay", bien.replace("cera = 2", "mejora = vela"), "en [filas] (línea 1), no hay ninguna mejora «vela» que se gane con una misión. Las que valen: cuenco, fuelle, pabilo, tres_golpes."],
		["cera de más", bien.replace("cera = 2", "cera = 0"), "en [filas] (línea 1), cera tiene que ser un número entero de 1 a 99, y pone «0»."],
		["la misma mejora dos veces", M_RAILES + M_RAILES.replace("[railes]", "[otra]"), "[railes] y [otra] dan la misma mejora. Cada mejora la da una sola misión."],
	]
	for caso: Array in casos:
		var l := Libro.new()
		var sale := l.leer_misiones(_escribe("mal.cfg", caso[1]))
		_igual("misiones mal, %s: no hay libro" % caso[0], [sale, l.hay_libro()], [false, false])
		_igual("misiones mal, %s: el error, y uno solo" % caso[0], Array(l.errores), ["mal.cfg: " + str(caso[2])])
	# Que falte el fichero; y que sin lista el libro calla del todo.
	var l := Libro.new()
	_igual("sin fichero", [l.leer_misiones(_carpeta.path_join("no_esta.cfg")), l.error], [false,
		"no_esta.cfg: no se puede leer. Mira que exista y que no esté abierto en otro programa."])
	var ceras: Array = []
	l.cera_ganada.connect(func(n: int, _d: String) -> void: ceras.append(n))
	l.empezar({})
	l.al_toque(2)
	l.avanzar(1.0)
	l.cerrar()
	_igual("sin lista no hay cera ni renglones", [ceras, l.renglones().size(), l.renglones_fin(true).size()], [[], 0, 0])
	# No se puede pedir coger más mejoras de las que caben en una noche.
	l.leer_misiones(_escribe("mal.cfg", "[coge]\nclase = mejoras\ncuantas = 5\nfacil_cuantas = 3\ncera = 1\n"))
	_igual("coger más mejoras de las que caben", l.error,
		"mal.cfg: en [coge] (línea 1), cuantas tiene que ser un número entero de 1 a 4, y pone «5».")
	# Una lista buena y luego una mala: no se queda con la de antes.
	l.leer_misiones(_escribe("buena.cfg", bien))
	_igual("la buena", l.hay_libro(), true)
	l.leer_misiones(_escribe("mal.cfg", bien + "hola\nadiós\n"))
	_igual("después, la mala", [l.hay_libro(), l.error.ends_with("(y 1 error más)")], [false, true])
	# Con la marca del Bloc de notas, finales de línea de Windows y comillas.
	_igual("con lo que pone el Bloc de notas", l.leer_misiones(_escribe("bloc.cfg",
		char(0xFEFF) + M_RAILES.replace("tres_golpes", "\"tres_golpes\"").replace("\n", "\r\n"))), true)
	_igual("y el premio, sin las comillas", l.misiones[0]["premio"] if l.hay_libro() else l.error, "mejora:tres_golpes")

## El `misiones.cfg` de verdad, y los números de verdad.
func _de_verdad(ruta: String) -> void:
	var l := Libro.new()
	_comprobar("el misiones.cfg de verdad se lee", l.leer_misiones(ruta), "\n        ".join(l.errores))
	var todas := {"libro.a_la_vista": 1.0, "mejoras.encendidas": true}
	for m: String in Libro.MEJORAS_DE_PREMIO:
		todas["mejoras." + m] = true
	print("  misiones de %s:" % ruta)
	for m: Dictionary in l.misiones:
		var otras: Array = l.misiones.filter(func(x: Dictionary) -> bool: return x["id"] != m["id"]) \
			.map(func(x: Dictionary) -> String: return x["id"])
		var textos := PackedStringArray()
		var largo := ""
		for facil in [false, true]:
			for falta in [0, 1]:
				var x := Libro.new()
				x.aplicar(Nums.new(todas))
				x.leer_misiones(ruta)
				x.empezar({"cumplidas": otras, "fallos": {m["id"]: 9 if facil else 0},
					"abiertas": Libro.MEJORAS_DE_PREMIO.filter(func(q: String) -> bool: return m["premio"] != "mejora:" + q)})
				_igual("de verdad, [%s]: sale ella sola" % m["id"], Array(x.ids_a_la_vista()), [m["id"]])
				if x.ids_a_la_vista().size() != 1:
					continue
				var v := x.a_la_vista()[0]
				# El renglón tal como se enseña: recién empezada, con cada avance, y cobrada.
				var ensena: Array = [x.renglones()[0]]
				for i in int(v["pide"]) - int(falta):
					_suceso(x, m["clase"], i + 1)
					ensena.append(x.renglones()[0])
				x.avanzar(0.5)
				ensena.append(x.renglones()[0])
				_igual("de verdad, [%s] %s: %s" % [m["id"], "fácil" if facil else "normal",
					"con uno menos no se cumple" if falta else "se cumple"], x.cobrada, "" if falta else m["id"])
				if falta == 0:
					textos.append(v["texto"])
				if falta == 1:
					x.avanzar(3599.0)
					ensena.append(x.renglones()[0])
				for r: String in ensena:
					if r.length() > largo.length():
						largo = r
		_comprobar("de verdad, [%s]: su renglón entero, con el avance, cabe (%d letras)" % [m["id"], Libro.RENGLON_MAX],
			largo != "" and largo.length() <= Libro.RENGLON_MAX, "«%s»: %d" % [largo, largo.length()])
		print("    %s  ·  %s  ·  %s  ·  el más largo, %d letras" % [textos[0] if textos.size() > 0 else m["id"],
			textos[1] if textos.size() > 1 else "", Libro.texto_premio(m["premio"]), largo.length()])
	# Los números de `[libro]`, si el fichero ya los tiene: lo que llega es lo que pone.
	var n := Numeros.new()
	if not Numeros.CERRADAS.has("libro"):
		print("  (numeros.gd aún no tiene [libro]: no se mira que casen)")
		return
	_comprobar("numeros.cfg se lee", n.leer(Numeros.RUTA_POR_DEFECTO), n.error)
	for k: String in ["encendido", "a_la_vista", "dejar_cobra", "facil_tras", "linea", "despertares",
			"cera_prestada", "despierta_campana", "despierta_anima", "despierta_doble", "despierta_regalo"]:
		_comprobar("[libro] tiene «%s»" % k, n.valores.has("libro." + k))
	var y := Libro.new()
	y.cuantas_a_la_vista = -1
	y.facil_tras = -1
	y.dejar_cobra = not bool(n.dame("libro", "dejar_cobra", true))
	y.aplicar(n)
	_igual("[libro] llega al libro", [float(y.cuantas_a_la_vista), y.dejar_cobra, float(y.facil_tras)],
		[n.dame("libro", "a_la_vista", 0.0), n.dame("libro", "dejar_cobra", null), n.dame("libro", "facil_tras", 0.0)])

func _suceso(l: Libro, clase: String, i: int) -> void:
	match clase:
		"campanadas_en", "campanadas_sin_perder":
			l.al_toque(0)
		"filas_en":
			l.al_fila(0)
		"braseros_seguidos":
			l.al_brasero()
		"hora_antes", "horas":
			l.al_toque(i)
		"railes_en":
			l.al_rail("orbita")
		"mejoras":
			l.al_mejora("")

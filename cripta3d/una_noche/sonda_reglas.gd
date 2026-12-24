extends SceneTree

## LA SONDA DE LAS REGLAS DE «UNA NOCHE». Dos partes:
##
##   1. IDENTIDAD: `reglas_noche.gd` SIN `aplicar()` da EXACTAMENTE lo mismo que
##      `noche.gd`. Secuencias de sucesos al azar (semilla fija) sobre las dos a la
##      vez; después de CADA suceso, el mismo estado, el mismo `resumen()` y las
##      mismas señales, en el mismo orden y con los mismos valores.
##   2. CASOS. Cada regla nueva aislada y `numeros.gd` (errores y huella), con los
##      VALORES DE PARTIDA del contrato (apartado 7) CONGELADOS aquí, en `PARTIDA`,
##      y escritos en un cfg temporal fuera del repo. Así ningún caso cambia de
##      resultado porque alguien calibre o juegue con `numeros.cfg`. Entre ellos:
##        · lo mal escrito, con el texto EXACTO de su error y que es el único:
##          líneas y apartados repetidos, «#», «.5» y «+5» (también en las líneas
##          de sí/no y de número entero), mayúsculas, una línea antes del primer
##          apartado, un comentario detrás de un apartado; y que tras el error se
##          sigue con los buenos;
##        · que la línea que copia un error va recortada a 40 caracteres y «…»
##          (el borde, 40 y 41, y dos líneas largas: el comentario de subida con
##          «#» y uno sin «;»), y que el error entero no se pasa de largo;
##        · un fichero «TODO DISTINTO» (`TODO_DISTINTO`: cada número distinto del
##          de serie y del de `numeros.cfg`), y tras `aplicar()`, campo a campo,
##          que la noche tiene esos números: si `aplicar()` deja de pasar uno, la
##          noche se queda con el de serie y se ve;
##        · un toque de CUENTA EXACTA que cruza dos horas, con la vela, el regalo,
##          las ánimas que sobran y el precio de la hora siguiente hechos a mano;
##        · el tope de horas por toque: que es 100 (el número escrito), con horas
##          que no encarecen y con subida 1.35 (la hora 101 cuesta 1.35^100).
##      Y dos cosas que miran `numeros.cfg` del repo aunque se pase `--numeros=`:
##      que cada ejemplo de los errores (`Numeros.EJEMPLOS`) es el valor que trae
##      (si se calibra un número, hay que cambiar su ejemplo: el renglón del fallo
##      lo dice), y que el máximo de `horas_alba` son las velitas que tiene el
##      candelero (`MAX_HORAS` + 1).
##   3. EL FICHERO DE VERDAD (por defecto `Numeros.RUTA_POR_DEFECTO`; con
##      `--numeros=RUTA`, otro): solo lo que tiene que ser verdad SIEMPRE, valga
##      lo que valga cada número. Que se lee sin error; que tiene exactamente las
##      claves del contrato (ni una más ni una menos, cada una de su tipo); que sus
##      raíles son de la mesa; que su huella son 8 hex y no cambia con comentarios,
##      espacios, orden ni «4 / 4.0» (y sí con un valor); que `aplicar()` pasa
##      CADA clave a su variable o a su tabla (comparado con lo leído); y que
##      `cabecera()` dice lo mismo que el fichero.
##
## Los cfg de prueba se escriben FUERA del repo, en `CARPETA`.
##
##     python cripta3d/herramientas/godot3d.py guion res://cripta3d/una_noche/sonda_reglas.gd --tiempo 600 --lineas 0
##     ... -- --secuencias=200      (menos secuencias, para ir rápido)
##     ... -- --numeros=C:/ruta/candidato.cfg   (otro fichero hace de «el de verdad»)
##
## Imprime una línea por fallo y, al final, «sonda_reglas: N comprobaciones, F fallos».

const Noche := preload("res://cripta3d/prueba/noche.gd")
const ReglasNoche := preload("res://cripta3d/una_noche/reglas_noche.gd")
const Numeros := preload("res://cripta3d/una_noche/numeros.gd")
const MesaGrande := preload("res://cripta3d/grande/mesa_grande.gd")
const MesaCripta := preload("res://cripta3d/mesa_cripta.gd")
const SondaNoches := preload("res://cripta3d/una_noche/sonda_noches.gd")

const CARPETA := "C:/dev/cascabel-rumbo/una_noche/sonda"
const SECUENCIAS := 2000
const SUCESOS := 400
const SEMILLA := 20261206
## Como mucho estas líneas de fallo de la identidad (se cuentan todos).
const TOPE_LINEAS := 40

const TIPOS := ["bumper", "sling", "diana", "banco", "torno", "sarcofago", "pala", "poste"]
## Las señales de `reglas_noche.gd` que no son de `noche.gd`. Solo salen con lo suyo encendido.
const SENALES_NUEVAS := ["despertar_actua", "abside_cambiado"]
const PIEZAS_NUEVAS := ["incensario", "exvoto", "banco_exvotos", "torno_abside", "relicario"]

## Los valores de partida del contrato (apartado 7), tal cual y CONGELADOS: son los
## números con los que se calculan a mano los resultados de los casos. NO se
## cambian al calibrar `numeros.cfg`. Sus claves son también las que el fichero de
## verdad tiene que traer, ni una más ni una menos.
const PARTIDA := {
	"vela.inicial": 170.0, "vela.tope": 200.0, "vela.por_drenaje": 4.0,
	"vela.encendido_solo": 30.0, "vela.regalo_hora": 20.0, "vela.baja": 20.0,
	"horas.precio_hora_1": 180.0, "horas.animas_por_hora": 180.0, "horas.subida": 1.5,
	"horas.horas_alba": 4.0, "horas.alba_termina": false,
	"campana.carga_entradas": 1.6, "campana.sonando": 4.0, "campana.derrame": 0.5,
	"carga.altar": 1.0,
	"pagan.orbita": 1500.0, "pagan.cometa": 1200.0, "pagan.estacion": 1500.0,
	"pagan.gusano": 800.0, "pagan.escalinata": 1500.0, "pagan.altar": 0.0,
	"tocan.orbita": true, "tocan.cometa": true, "tocan.estacion": true, "tocan.gusano": true,
	"tocan.escalinata": true, "tocan.altar": false, "tocan.bajada": false,
	"piezas.bumper": 100.0, "piezas.incensario": 50.0, "piezas.sling": 30.0,
	"piezas.diana": 250.0, "piezas.exvoto": 125.0, "piezas.banco": 2500.0,
	"piezas.banco_exvotos": 1250.0, "piezas.torno": 80.0, "piezas.torno_abside": 80.0,
	"piezas.sarcofago": 5000.0, "piezas.relicario": 2500.0, "piezas.relicario_aparte": true,
	"sonido.toque_mediano_s": 8.0, "sonido.toque_grande_s": 20.0, "sonido.campanas_db": 0.0,
	"sonido.esquila_db": 0.0, "sonido.vela_db": 0.0,
	"sonido.cripta": true, "sonido.llamada_cada_s": 8.0, "sonido.llamada_db": -6.0,
	"sonido.llamada_arriba": true, "sonido.latido_en_saque": true, "sonido.ensena_db": 0.0,
	"sonido.agache_db": -8.0,
	"sonido.mesa_cripta": true, "sonido.braseros_afinados": false, "sonido.mesa_db": 0.0,
	"sonido.pala_db": 0.0, "sonido.sala_db": 0.0, "sonido.tope_rafaga": 3.0,
	"sonido.agache_hora": false, "sonido.aire_calla_al_final": false,
	"sonido.primera_bola_suena": false, "sonido.dianas_sueltas": false,
	"sonido.campanada_por_valor": false, "sonido.mejoras": false, "sonido.mejoras_db": 0.0,
	"fin.apagado": 1.0, "fin.espera": 0.5, "fin.cuenta_mejoras": false,
	"ayuda.pistas_noches": 3.0, "ayuda.pistas_campana": false, "ayuda.vela_2d": false,
	"ayuda.espera_portada": 0.0, "ayuda.mejores_de_ahora": false,
	"ayuda.pausa_explica": false, "ayuda.pistas_guia": false, "ayuda.mas_claro": false,
	"pantalla.letrero_campana": false, "pantalla.segundos_vela": false,
	"sala.disco": true, "sala.bocas_arden": true, "sala.campanilla": false,
	"sala.campana_grande": 2.0, "sala.rotulo_campana": false,
	"sala.derrame_visible": false, "sala.subir_vale": 1.0,
	"mejoras.encendidas": false, "mejoras.braseros": true, "mejoras.lapidas": true,
	"mejoras.vela": true, "mejoras.mas_brasero": 100.0, "mejoras.tope_brasero": 1000.0,
	"mejoras.paso_lapida": 1.0, "mejoras.fila_doble": 2.0, "mejoras.vela_fila": 12.0,
	"mejoras.letrero": 0.0, "mejoras.se_nota": false, "mejoras.cuenco": false,
	"mejoras.fuelle": false, "mejoras.pabilo": false, "mejoras.tres_golpes": false,
	"mejoras.fuelle_menos": 1.0, "mejoras.tercera_vale": 3.0,
	"libro.encendido": false, "libro.a_la_vista": 3.0, "libro.dejar_cobra": true,
	"libro.facil_tras": 2.0, "libro.linea": true,
	"libro.despertares": false, "libro.cera_prestada": 0.0, "libro.despierta_campana": 1.0,
	"libro.despierta_anima": 5.0, "libro.despierta_doble": 12.0, "libro.despierta_regalo": 25.0,
}

var _n := 0
var _f := 0
var _railes := PackedStringArray()
## El fichero que hace de «el de verdad» (`--numeros=`; por defecto el del repo).
var _real := ""
## La copia de `PARTIDA` escrita en disco, fuera del repo.
var _partida := ""

func _init() -> void:
	var secuencias := SECUENCIAS
	_real = Numeros.RUTA_POR_DEFECTO
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--secuencias="):
			secuencias = maxi(int(arg.trim_prefix("--secuencias=")), 1)
		elif arg.begins_with("--numeros="):
			_real = arg.trim_prefix("--numeros=")
	var t0 := Time.get_ticks_msec()
	DirAccess.make_dir_recursive_absolute(CARPETA)
	_partida = _escribir("partida", _texto_partida())
	print("el fichero de verdad: ", _real, " · los casos, con los números de partida en ", _partida)
	var mesa := MesaGrande.new()
	for r in mesa.rampas:
		_railes.append(r.nombre)
	var lista := PackedStringArray()
	for i in _railes.size():
		lista.append("%d %s (%s)" % [i, _railes[i], _rotulo(_railes[i])])
	print("raíles de la mesa grande: ", ", ".join(lista))
	_identidad(secuencias)
	print("identidad: %d comprobaciones, %d fallos (%.0f s)" % [_n, _f,
		(Time.get_ticks_msec() - t0) / 1000.0])
	_casos(mesa)
	print("sonda_reglas: %d comprobaciones, %d fallos" % [_n, _f])
	quit(1 if _f > 0 else 0)

func _rotulo(nombre: String) -> String:
	return str(MesaGrande.ROTULOS_GRANDE.get(nombre, MesaCripta.ROTULOS.get(nombre, nombre)))

func _comprobar(nombre: String, bien: bool, detalle: String = "") -> void:
	_n += 1
	if not bien:
		_f += 1
		print("FALLA  ", nombre, ("   → " + detalle) if detalle != "" else "")

func _cerca(a: float, b: float, tol: float = 1e-6) -> bool:
	return absf(a - b) <= tol

# ================================================================== identidad

## Cada señal de la noche, apuntada en `reg` con sus valores.
func _grabar(n: Noche, reg: Array) -> void:
	n.repique_cambiado.connect(func(v: float) -> void: reg.append(["repique_cambiado", v]))
	n.campana_cambiada.connect(func(c: float, ll: bool, a: bool) -> void:
		reg.append(["campana_cambiada", c, ll, a]))
	n.campana_tocada.connect(func(r: String, s: float, g: float) -> void:
		reg.append(["campana_tocada", r, s, g]))
	n.derramado.connect(func(p: float) -> void: reg.append(["derramado", p]))
	n.vela_encendida.connect(func() -> void: reg.append(["vela_encendida"]))
	n.vela_golpe.connect(func(c: float) -> void: reg.append(["vela_golpe", c]))
	n.hora_cumplida.connect(func(x: int) -> void: reg.append(["hora_cumplida", x]))
	n.amanece.connect(func() -> void: reg.append(["amanece"]))
	n.vela_apagada.connect(func() -> void: reg.append(["vela_apagada"]))

func _foto(n: Noche) -> Array:
	return [n.vela, n.repique, n.carga, n.armada, n.sonando, n.hora, n.animas, n.precio,
		n.horas_cumplidas, n.alba, n.terminada, n.encendida, n.toques, n.drenajes,
		n.llena_por, n.en_saque, n.visitas_sarcofago, n.reloj, n.reloj_juego,
		n.estado_campana(), n.segundos_de(n.repique), n.resumen()]

const NOMBRES_FOTO := ["vela", "repique", "carga", "armada", "sonando", "hora", "animas",
	"precio", "horas_cumplidas", "alba", "terminada", "encendida", "toques", "drenajes",
	"llena_por", "en_saque", "visitas_sarcofago", "reloj", "reloj_juego", "estado_campana",
	"segundos_de", "resumen"]

func _diferencia(fa: Array, fb: Array) -> String:
	var t := PackedStringArray()
	for i in fa.size():
		if fa[i] != fb[i]:
			t.append("%s: noche %s / reglas %s" % [NOMBRES_FOTO[i], _linea(fa[i]),
				_linea(fb[i])])
	return "; ".join(t)

## Un valor en una sola línea, para que cada fallo sea un renglón.
func _linea(v: Variant) -> String:
	return var_to_str(v).replace("\n", " ").replace("\t", "")

func _identidad(secuencias: int) -> void:
	var a_sig: Array = []
	var b_sig: Array = []
	var lineas := 0
	var vistas := {}          # pieza nueva -> cuántas veces la dio clave_de
	var cuenta := {"toques": 0, "horas": 0, "albas": 0, "apagadas": 0, "sin_vela": 0}
	# Las señales de noche.gd, todas, más las nuevas, escritas aquí a mano: ni una más.
	var sa := PackedStringArray()
	var sb := PackedStringArray()
	for s in Noche.new().get_signal_list():
		sa.append(str(s["name"]))
	sa.append_array(PackedStringArray(SENALES_NUEVAS))
	for s in ReglasNoche.new().get_signal_list():
		sb.append(str(s["name"]))
	sa.sort()
	sb.sort()
	_comprobar("ReglasNoche tiene las mismas señales que noche.gd, más las nuevas (%s)" % ", ".join(PackedStringArray(SENALES_NUEVAS)),
		sa == sb, "tendrían que ser %s · son %s" % [sa, sb])
	for sec in secuencias:
		var rng := RandomNumberGenerator.new()
		rng.seed = SEMILLA + sec
		var a: Noche = Noche.new()
		var b: ReglasNoche = ReglasNoche.new()
		a_sig.clear()
		b_sig.clear()
		_grabar(a, a_sig)
		_grabar(b, b_sig)
		# La mitad de las noches, con los números de noche.gd cambiados (los mismos
		# en las dos), para que salgan horas, albas y apagones sin esperar siglos.
		if rng.randf() < 0.5:
			var d := {"precio_hora_1": rng.randf_range(2.0, 250.0),
				"animas_por_hora": rng.randf_range(5.0, 180.0),
				"subida_precio": rng.randf_range(1.0, 2.0),
				"regalo_hora": rng.randf_range(0.0, 30.0), "horas_alba": rng.randi_range(1, 5),
				"vela_inicial": rng.randf_range(10.0, 250.0),
				"vela_tope": rng.randf_range(50.0, 300.0),
				"vela_por_drenaje": rng.randf_range(0.0, 20.0),
				"encendido_solo": rng.randf_range(0.0, 40.0),
				"carga_entradas": rng.randf_range(0.5, 3.0),
				"sonando_tiempo": rng.randf_range(0.0, 6.0),
				"derrame": rng.randf_range(0.0, 1.0), "con_vela": rng.randf() < 0.9}
			for k: String in d:
				a.set(k, d[k])
				b.set(k, d[k])
			if not bool(d["con_vela"]):
				cuenta["sin_vela"] += 1
			a.reiniciar()
			b.reiniciar()
		var fallos_sec := 0
		for paso in SUCESOS:
			var que := ""
			var r := rng.randf()
			if r < 0.28:
				var dt := rng.randf_range(1.0 / 120.0, 0.5)
				que = "avanzar(%s)" % dt
				a.avanzar(dt)
				b.avanzar(dt)
			elif r < 0.55:
				var tipo: String = TIPOS[rng.randi() % TIPOS.size()]
				var dato: Variant = ["", 0, 1, 2, 3, "2", 2.0][rng.randi() % 7]
				var donde := Vector2.INF
				if rng.randf() < 0.8:
					donde = Vector2(rng.randf_range(20.0, 380.0), rng.randf_range(140.0, 1300.0))
				b.pieza = ReglasNoche.clave_de(tipo, dato, donde)
				if b.pieza in PIEZAS_NUEVAS:
					vistas[b.pieza] = int(vistas.get(b.pieza, 0)) + 1
				que = "golpe(%s) pieza %s" % [tipo, b.pieza]
				var suma_a := a.golpe(tipo)
				var suma_b := b.golpe(tipo)
				b.pieza = ""
				if suma_a != suma_b:
					que += " devuelve noche %s / reglas %s" % [suma_a, suma_b]
					b_sig.append(["DEVUELVE DISTINTO"])
			elif r < 0.68:
				var nombre := _railes[rng.randi() % _railes.size()]
				var ratio2 := rng.randf_range(0.0, 2.5)
				que = "entra_rail(%s, %s)" % [nombre, ratio2]
				a.entra_rail(nombre, ratio2)
				b.entra_rail(nombre, ratio2)
			elif r < 0.80:
				var nombre := _railes[rng.randi() % _railes.size()]
				if a.llena_por != "" and rng.randf() < 0.5:
					nombre = a.llena_por
				que = "completa_rail(%s)" % nombre
				a.completa_rail(nombre)
				b.completa_rail(nombre)
			elif r < 0.85:
				var nombre := _railes[rng.randi() % _railes.size()]
				if a.llena_por != "" and rng.randf() < 0.3:
					nombre = a.llena_por
				que = "falla_rail(%s)" % nombre
				a.falla_rail(nombre)
				b.falla_rail(nombre)
			elif r < 0.90:
				que = "drena()"
				a.drena()
				b.drena()
			elif r < 0.93:
				que = "saque()"
				a.saque()
				b.saque()
			else:
				var v := rng.randf() < 0.3
				que = "poner_en_saque(%s)" % v
				a.poner_en_saque(v)
				b.poner_en_saque(v)
			for x: Array in a_sig:
				match str(x[0]):
					"campana_tocada":
						cuenta["toques"] += 1
					"hora_cumplida":
						cuenta["horas"] += 1
					"amanece":
						cuenta["albas"] += 1
					"vela_apagada":
						cuenta["apagadas"] += 1
			var fa := _foto(a)
			var fb := _foto(b)
			var bien := fa == fb and a_sig == b_sig
			_n += 1
			if not bien:
				_f += 1
				fallos_sec += 1
				if lineas < TOPE_LINEAS:
					lineas += 1
					var det := _diferencia(fa, fb)
					if a_sig != b_sig:
						det += " · señales noche %s / reglas %s" % [_linea(a_sig),
							_linea(b_sig)]
					print("FALLA  identidad, secuencia %d, suceso %d, %s → %s" % [sec, paso,
						que, det])
			a_sig.clear()
			b_sig.clear()
			if fallos_sec >= 5:
				break   # esta secuencia ya se ha separado: lo de después no dice nada
	if lineas >= TOPE_LINEAS:
		print("  (la identidad tiene más fallos de los que se imprimen)")
	print("identidad: %d secuencias de %d sucesos · %d toques, %d horas, %d albas, %d velas apagadas, %d noches sin vela · piezas nuevas: %s" % [
		secuencias, SUCESOS, cuenta["toques"], cuenta["horas"], cuenta["albas"],
		cuenta["apagadas"], cuenta["sin_vela"], vistas])
	# Que la identidad haya pasado de verdad por todo lo que importa.
	_comprobar("la identidad ha visto toques, horas, albas y velas apagadas",
		cuenta["toques"] > 0 and cuenta["horas"] > 0 and cuenta["albas"] > 0
		and cuenta["apagadas"] > 0, str(cuenta))
	for p: String in PIEZAS_NUEVAS:
		_comprobar("la identidad ha golpeado con pieza «%s»" % p, int(vistas.get(p, 0)) > 0,
			str(vistas))

# ====================================================================== casos

## Unas reglas con los números de `ruta`, reiniciadas, con la vela encendida y
## fuera del saque.
func _reglas(ruta: String) -> ReglasNoche:
	var n := Numeros.new()
	var bien := n.leer(ruta)
	_comprobar("se lee «%s»" % ruta.get_file(), bien, n.error)
	var r: ReglasNoche = ReglasNoche.new()
	r.aplicar(n)
	r.reiniciar()
	r.encendida = true
	r.poner_en_saque(false)
	return r

## Una copia de los números de PARTIDA con cambios: [seccion, clave, valor], y
## valor null la quita. Se escribe fuera del repo.
func _variante(nombre: String, cambios: Array) -> String:
	var cfg := ConfigFile.new()
	cfg.load(_partida)
	for c: Array in cambios:
		if c[2] == null:
			cfg.erase_section_key(str(c[0]), str(c[1]))
		else:
			cfg.set_value(str(c[0]), str(c[1]), c[2])
	var ruta := CARPETA + "/" + nombre + ".cfg"
	cfg.save(ruta)
	return ruta

func _escribir(nombre: String, texto: String) -> String:
	var ruta := CARPETA + "/" + nombre + ".cfg"
	var f := FileAccess.open(ruta, FileAccess.WRITE)
	f.store_string(texto)
	f.close()
	return ruta

## `PARTIDA` escrito como un numeros.cfg: secciones en el orden de `Numeros`, un
## comentario y una línea en blanco encima de cada clave, decimales con punto
## («170.0», «1.6») y enteros sin él («horas_alba = 4», «orbita = 1500»).
func _texto_partida() -> String:
	return _texto_de(PARTIDA,
		"; LOS NÚMEROS DE PARTIDA del contrato (apartado 7), congelados en sonda_reglas.gd.\n")

## Unos números («seccion.clave» -> valor) escritos como un numeros.cfg, como
## `_texto_partida`.
func _texto_de(valores: Dictionary, titulo: String) -> String:
	var t := titulo
	t += "; Se escribe solo en cada pasada: no se edita a mano.\n"
	for s: String in Numeros.ORDEN:
		t += "\n[%s]\n" % s
		for k: String in valores:
			if k.get_slice(".", 0) != s:
				continue
			t += "\n; %s\n%s = %s\n" % [k, k.get_slice(".", 1), _escrito(k, valores[k])]
	return t

func _escrito(k: String, v: Variant) -> String:
	if typeof(v) == TYPE_BOOL:
		return "true" if v else "false"
	var x := float(v)
	var entero := k in ["horas.horas_alba", "ayuda.pistas_noches"] \
		or (k.get_slice(".", 0) in ["pagan", "piezas"] and x == floorf(x))
	return str(int(x)) if entero else var_to_str(x)

## La deja ARMADA por `por` (entrando con lo justo para llenarla y completándolo).
func _armar(r: ReglasNoche, por: String = "orbita") -> void:
	if r.sonando > 0.0:
		r.avanzar(r.sonando + 0.01)
	r.entra_rail(por, r.carga_entradas)
	r.completa_rail(por)

## Arma por `por` y toca con `con`. Devuelve los segundos que dio el toque (o -1).
func _tocar(r: ReglasNoche, por: String = "orbita", con: String = "cometa") -> float:
	var dio := [-1.0]
	var c := func(_rail: String, _s: float, g: float) -> void: dio[0] = g
	r.campana_tocada.connect(c)
	_armar(r, por)
	r.completa_rail(con)
	r.campana_tocada.disconnect(c)
	return dio[0]

func _golpe(r: ReglasNoche, tipo: String, dato: Variant, donde: Vector2 = Vector2.INF) -> float:
	r.pieza = ReglasNoche.clave_de(tipo, dato, donde)
	var suma := r.golpe(tipo)
	r.pieza = ""
	return suma

func _casos(mesa: MesaGrande) -> void:
	_casos_partida()
	_casos_de_verdad()
	_casos_altar_y_railes()
	_casos_piezas(mesa)
	_casos_relicario()
	_casos_clave_de(mesa)
	_casos_alba()
	_casos_apuntes()
	_casos_sustituye()
	_casos_errores()
	_casos_escritura()
	_casos_ejemplos_y_maximos()
	_casos_todo_distinto()
	_casos_cuenta_exacta()
	_casos_huella(_partida, "h", "partida")
	_casos_mejores_de_ahora()
	_casos_mejoras()
	_casos_lineas_22dic()
	_casos_lineas_23dic()
	_casos_contratos_mejoras()
	_casos_cuatro_mejoras()
	_casos_libro()
	_casos_despertares()
	_casos_abside()
	_casos_medidor()

# --- (17-dic) [ayuda] espera_portada y mejores_de_ahora: lo de serie y las mejores noches

const Records := preload("res://cripta3d/una_noche/records.gd")
## Las grabaciones fabricadas de `records.gd`, en su propia carpeta (nunca las de verdad).
const CARPETA_MEJORES := "C:/dev/cascabel-rumbo/una_noche/sonda/mejores_de_ahora"

## Una grabación inventada de UNA NOCHE, con su `# huella=` ("" = sin esa línea) y una
## noche acabada (`horas` cumplidas en `segundos`).
func _grabacion(nombre: String, persona: String, huella: String, segundos: float, horas: int) -> void:
	var lineas := PackedStringArray(["# cascabel-cripta-prueba 1", "# sesion=%s" % nombre.substr(0, 15),
		"# persona=%s" % persona, "# modo=noche", "# mesa=grande", "# automatico=0", "# juego=una_noche"])
	if huella != "":
		lineas.append("# huella=%s" % huella)
	lineas.append("t;tramo;tipo;a;b;c;campana")
	lineas.append("%.1f;noche1;n_fin;%.1f;%d;0;0" % [segundos, segundos, horas])
	var f := FileAccess.open(CARPETA_MEJORES.path_join(nombre), FileAccess.WRITE)
	f.store_string("\n".join(lineas) + "\n")
	f.close()

## Lo que dicen las mejores de `personas` de una persona: «2 h, 300 s, 1 noches» o «—».
func _mejor_de(personas: Dictionary, quien: String) -> String:
	if not personas.has(quien):
		return "—"
	var p: Dictionary = personas[quien]
	return "%d h, %.0f s, %d noches" % [int(p["mejor_horas"]), float(p["mejor_segundos"]), int(p["noches"])]

func _casos_mejores_de_ahora() -> void:
	# De serie, las dos apagadas: el numeros.cfg de verdad (el del repo) las trae así.
	var real := Numeros.new()
	real.leer(Numeros.RUTA_POR_DEFECTO)
	_comprobar("(17-dic) numeros.cfg trae espera_portada = 0 y mejores_de_ahora = false (de serie, como hoy)",
		real.valores.get("ayuda.espera_portada", -1.0) == 0.0 and real.valores.get("ayuda.mejores_de_ahora", true) == false,
		"espera_portada %s, mejores_de_ahora %s" % [real.valores.get("ayuda.espera_portada", "falta"),
		real.valores.get("ayuda.mejores_de_ahora", "falta")])
	# Y las cinco del sonido, en false (revisión del 17-dic: solo las sujetaba EJEMPLOS, que se
	# calla si se cambian a la vez el fichero y su ejemplo).
	var sonido_mal := PackedStringArray()
	for k in ["agache_hora", "aire_calla_al_final", "primera_bola_suena", "dianas_sueltas", "campanada_por_valor"]:
		var v: Variant = real.valores.get("sonido." + k, "falta")
		if not (v is bool and v == false):
			sonido_mal.append("%s = %s" % [k, str(v)])
	_comprobar("(17-dic) numeros.cfg trae las cinco opciones del sonido en false (de serie, como hoy)",
		sonido_mal.is_empty(), ", ".join(sonido_mal))
	# La huella con una clave puesta encima: sin cambios, la misma; con mejores_de_ahora
	# al revés, otra; y apagada y encendida son justo las de los dos ficheros.
	var n := Numeros.new()
	n.leer(_partida)
	var h_off := n.huella_con({"ayuda.mejores_de_ahora": false})
	var h_on := n.huella_con({"ayuda.mejores_de_ahora": true})
	var n_on := Numeros.new()
	n_on.leer(_variante("mda_on", [["ayuda", "mejores_de_ahora", true]]))
	_comprobar("(17-dic) huella_con: sin cambios es la huella; con mejores_de_ahora en false, la de partida (que la trae en false); en true, la del fichero con true, y distinta",
		n.huella_con({}) == n.huella() and h_off == n.huella() and h_on == n_on.huella() and h_on != h_off
		and n_on.huella_con({"ayuda.mejores_de_ahora": false}) == h_off,
		"huella %s, con {} %s, off %s, on %s, la del fichero con true %s" % [n.huella(), n.huella_con({}), h_off, h_on, n_on.huella()])
	# Las grabaciones fabricadas (la más nueva, la de LUCÍA: el sello del nombre desempata).
	DirAccess.make_dir_recursive_absolute(CARPETA_MEJORES)
	for f in DirAccess.get_files_at(CARPETA_MEJORES):
		DirAccess.remove_absolute(CARPETA_MEJORES.path_join(f))
	_grabacion("20991201-100000_DANIEL_noche.csv", "DANIEL", h_off, 300.0, 2)
	_grabacion("20991202-100000_DANIEL_noche.csv", "DANIEL", "deadbeef", 900.0, 4)
	_grabacion("20991203-100000_FATIMA_noche.csv", "FÁTIMA", h_on, 100.0, 1)
	_grabacion("20991204-100000_FATIMA_noche.csv", "FÁTIMA", "", 1200.0, 3)
	_grabacion("20991205-100000_LUCIA_noche.csv", "LUCÍA", "", 50.0, 0)
	var sin := Records.leer(CARPETA_MEJORES)
	var vacia := Records.leer(CARPETA_MEJORES, PackedStringArray())
	var con := Records.leer(CARPETA_MEJORES, PackedStringArray([h_off, h_on]))
	var ps: Dictionary = sin["personas"]
	var pa: Dictionary = con.get("personas_ahora", {})
	# Apagada: lo de siempre, sin «personas_ahora», y con todas las noches.
	_comprobar("(17-dic) Records.leer sin huellas: como siempre (sin «personas_ahora», mezcla todas: DANIEL 4 h, FÁTIMA 3 h, LUCÍA 0 h; la última, LUCÍA)",
		not sin.has("personas_ahora") and sin == vacia and _mejor_de(ps, "DANIEL") == "4 h, 900 s, 2 noches"
		and _mejor_de(ps, "FÁTIMA") == "3 h, 1200 s, 2 noches" and _mejor_de(ps, "LUCÍA") == "0 h, 50 s, 1 noches"
		and str(sin["ultima"]) == "LUCÍA",
		"%s · DANIEL %s · FÁTIMA %s · LUCÍA %s · última %s" % [str(sin.keys()), _mejor_de(ps, "DANIEL"),
		_mejor_de(ps, "FÁTIMA"), _mejor_de(ps, "LUCÍA"), sin["ultima"]])
	# Encendida: «personas_ahora» solo con las dos huellas de ahora (la de DANIEL con
	# otros números fuera; las de FÁTIMA y LUCÍA sin huella, fuera); lo demás, igual.
	_comprobar("(17-dic) Records.leer con las huellas de ahora: «personas_ahora» solo con las noches de esas dos huellas (DANIEL 2 h, FÁTIMA 1 h, sin LUCÍA); sin huella o con otra, no cuentan",
		_mejor_de(pa, "DANIEL") == "2 h, 300 s, 1 noches" and _mejor_de(pa, "FÁTIMA") == "1 h, 100 s, 1 noches"
		and not pa.has("LUCÍA") and pa.size() == 2,
		"DANIEL %s · FÁTIMA %s · LUCÍA %s · %d personas" % [_mejor_de(pa, "DANIEL"), _mejor_de(pa, "FÁTIMA"),
		_mejor_de(pa, "LUCÍA"), pa.size()])
	var con_sin := con.duplicate()
	con_sin.erase("personas_ahora")
	_comprobar("(17-dic) Records.leer con huellas: «personas», «ultima» y «tres_horas» salen como sin ellas (la ENTER y las pistas no cambian)",
		con_sin == sin, "%s / %s" % [str(con_sin), str(sin)])
	for f in DirAccess.get_files_at(CARPETA_MEJORES):
		DirAccess.remove_absolute(CARPETA_MEJORES.path_join(f))
	DirAccess.remove_absolute(CARPETA_MEJORES)

# --- lo que vale para cualquier fichero que se lea bien: aplicar y cabecera

## `aplicar()` pasa CADA clave del fichero a su variable o a su tabla, y nada más:
## se compara con lo leído, no con números escritos a mano.
func _comprobar_aplicar(n: Numeros, r: ReglasNoche, cual: String) -> void:
	var efectivo := {
		"vela.inicial": r.vela_inicial, "vela.tope": r.vela_tope,
		"vela.por_drenaje": r.vela_por_drenaje, "vela.encendido_solo": r.encendido_solo,
		"vela.regalo_hora": r.regalo_hora, "horas.precio_hora_1": r.precio_hora_1,
		"horas.animas_por_hora": r.animas_por_hora, "horas.subida": r.subida_precio,
		"horas.horas_alba": float(r.horas_alba), "horas.alba_termina": r.alba_termina,
		"campana.carga_entradas": r.carga_entradas, "campana.sonando": r.sonando_tiempo,
		"campana.derrame": r.derrame, "piezas.relicario_aparte": r.relicario_aparte,
	}
	for k: String in r.carga_x:
		efectivo["carga." + k] = r.carga_x[k]
	for k: String in r.pagan:
		efectivo["pagan." + k] = r.pagan[k]
	for k: String in r.tocan:
		efectivo["tocan." + k] = r.tocan[k]
	for k: String in r.valor:
		efectivo["piezas." + k] = r.valor[k]
	# [vela] baja, [sonido], [fin], [ayuda], [pantalla], [sala] y [libro] no son reglas: se guardan para la cabecera.
	for k: String in r._otros:
		efectivo[k] = r._otros[k]
	var mal := PackedStringArray()
	for k: String in n.valores:
		var v: Variant = n.valores[k]
		if not efectivo.has(k):
			mal.append("%s no llega a ningún sitio" % k)
		elif typeof(v) == TYPE_BOOL:
			if typeof(efectivo[k]) != TYPE_BOOL or bool(efectivo[k]) != bool(v):
				mal.append("%s=%s (fichero %s)" % [k, efectivo[k], v])
		elif typeof(efectivo[k]) == TYPE_BOOL or float(efectivo[k]) != float(v):
			mal.append("%s=%s (fichero %s)" % [k, efectivo[k], v])
	for k: String in efectivo:
		if not n.valores.has(k):
			mal.append("%s=%s no viene del fichero (la tabla no se sustituyó)" % [k, efectivo[k]])
	_comprobar("%s: aplicar() pasa CADA clave a su variable o a su tabla, y nada más" % cual,
		mal.is_empty(), str(mal))
	var x: ReglasNoche = ReglasNoche.new()
	x.aplicar(n)
	x.reiniciar()
	var vela := minf(float(n.valores.get("vela.inicial", -1.0)), float(n.valores.get("vela.tope", -1.0)))
	var precio := float(n.valores.get("horas.precio_hora_1", -1.0))
	_comprobar("%s: reiniciar() tras aplicar: vela = min(inicial, tope) y precio = precio_hora_1" % cual,
		x.vela == vela and x.precio == precio,
		"vela %s (quiere %s) precio %s (quiere %s)" % [x.vela, vela, x.precio, precio])

## `cabecera()`: una por clave del fichero, con el valor efectivo, ni una más.
func _comprobar_cabecera(n: Numeros, r: ReglasNoche, cual: String) -> void:
	var cab := r.cabecera()
	var mal := PackedStringArray()
	for k: String in n.valores:
		var v: Variant = n.valores[k]
		var quiere: float = (1.0 if v else 0.0) if typeof(v) == TYPE_BOOL else float(v)
		if not cab.has("n." + k):
			mal.append("falta n.%s" % k)
		elif typeof(cab["n." + k]) == TYPE_BOOL or float(cab["n." + k]) != quiere:
			mal.append("n.%s=%s (fichero %s)" % [k, cab["n." + k], v])
	for k: String in cab:
		if not n.valores.has(k.trim_prefix("n.")):
			mal.append("sobra %s" % k)
	_comprobar("%s: cabecera() trae todos los valores efectivos, uno por clave" % cual, mal.is_empty(),
		str(mal))

# --- los números de PARTIDA, congelados

func _casos_partida() -> void:
	var n := Numeros.new()
	var bien := n.leer(_partida)
	_comprobar("los números de partida (congelados en la sonda) se leen sin error",
		bien and n.error == "", n.error)
	# Lo que se escribió es lo que se lee: ni una clave más ni una menos, mismo tipo y valor.
	var distintos := PackedStringArray()
	for k: String in n.valores:
		if not PARTIDA.has(k):
			distintos.append("sobra %s" % k)
	for k: String in PARTIDA:
		if not n.valores.has(k):
			distintos.append("falta %s" % k)
		elif typeof(n.valores[k]) != typeof(PARTIDA[k]) or n.valores[k] != PARTIDA[k]:
			distintos.append("%s=%s (partida %s)" % [k, n.valores[k], PARTIDA[k]])
	_comprobar("la copia de partida se lee EXACTAMENTE como PARTIDA", distintos.is_empty(),
		str(distintos))
	var r: ReglasNoche = ReglasNoche.new()
	r.aplicar(n)
	_comprobar_cabecera(n, r, "partida")
	_comprobar_aplicar(n, r, "partida")
	_comprobar("aplicar pasa los números de partida a las variables de noche.gd",
		r.vela_inicial == 170.0 and r.vela_tope == 200.0 and r.vela_por_drenaje == 4.0
		and r.encendido_solo == 30.0 and r.regalo_hora == 20.0 and r.precio_hora_1 == 180.0
		and r.animas_por_hora == 180.0 and r.subida_precio == 1.5 and r.horas_alba == 4
		and not r.alba_termina and r.carga_entradas == 1.6 and r.sonando_tiempo == 4.0
		and r.derrame == 0.5 and r.relicario_aparte,
		"vela %s tope %s drenaje %s solo %s regalo %s precio %s animas %s subida %s alba %s carga %s sonando %s derrame %s" % [
			r.vela_inicial, r.vela_tope, r.vela_por_drenaje, r.encendido_solo, r.regalo_hora,
			r.precio_hora_1, r.animas_por_hora, r.subida_precio, r.horas_alba,
			r.carga_entradas, r.sonando_tiempo, r.derrame])
	r.reiniciar()
	_comprobar("reiniciar() tras aplicar: vela 170 y precio 180", r.vela == 170.0 and r.precio == 180.0,
		"vela %s precio %s" % [r.vela, r.precio])
	# Perder bola con la vela encendida: quema [vela] por_drenaje y derrama [campana] derrame.
	var d := _reglas(_partida)
	_golpe(d, "banco", 0)
	d.drena()
	_comprobar("perder bola con la vela encendida quema 4 s y derrama la mitad del repique",
		d.vela == 166.0 and d.repique == 1250.0 and d.drenajes == 1,
		"vela %s repique %s drenajes %d" % [d.vela, d.repique, d.drenajes])

# --- el fichero de verdad: solo lo que es verdad SIEMPRE

func _casos_de_verdad() -> void:
	var n := Numeros.new()
	var bien := n.leer(_real)
	_comprobar("el fichero de números de verdad («%s») se lee sin error" % _real,
		bien and n.error == "", n.error)
	if not bien:
		print("  (lo demás del fichero de verdad no se mira: no se ha podido leer)")
		return
	print("el fichero de verdad se lee bien · huella %s" % n.huella())
	var sobran := PackedStringArray()
	var faltan := PackedStringArray()
	var tipo := PackedStringArray()
	for k: String in n.valores:
		if not PARTIDA.has(k):
			sobran.append(k)
	for k: String in PARTIDA:
		if not n.valores.has(k):
			faltan.append(k)
		elif (typeof(n.valores[k]) == TYPE_BOOL) != (typeof(PARTIDA[k]) == TYPE_BOOL):
			tipo.append("%s=%s" % [k, n.valores[k]])
	_comprobar("el fichero de verdad tiene EXACTAMENTE las claves del contrato, cada una de su tipo",
		sobran.is_empty() and faltan.is_empty() and tipo.is_empty(),
		"sobran %s · faltan %s · de otro tipo %s" % [sobran, faltan, tipo])
	var malos := PackedStringArray()
	for s: String in ["carga", "pagan", "tocan"]:
		for k: String in n.tabla(s):
			if k not in _railes:
				malos.append("[%s] %s" % [s, k])
	_comprobar("los raíles del fichero de verdad son nombres de MesaGrande.new().rampas",
		malos.is_empty(), str(malos))
	_comprobar("Numeros.railes_de_la_mesa() es la lista de la mesa",
		Numeros.railes_de_la_mesa() == _railes, str(Numeros.railes_de_la_mesa()))
	_comprobar("la huella son 8 hex", RegEx.create_from_string("^[0-9a-f]{8}$").search(n.huella()) != null,
		n.huella())
	var r: ReglasNoche = ReglasNoche.new()
	r.aplicar(n)
	_comprobar_cabecera(n, r, "fichero de verdad")
	_comprobar_aplicar(n, r, "fichero de verdad")
	# Las rutas de disco también valen: el mismo fichero, por su ruta de disco.
	var disco := Numeros.new()
	var en_disco := ProjectSettings.globalize_path(_real)
	_comprobar("el fichero de verdad por su ruta de disco (%s) se lee igual" % en_disco,
		disco.leer(en_disco) and disco.huella() == n.huella(), disco.error)
	_casos_huella(_real, "real_h", "fichero de verdad")

# --- el ALTAR, la ESCALINATA, la ESCALERA y el CAMPANARIO

func _casos_altar_y_railes() -> void:
	var r := _reglas(_partida)
	var o := _reglas(_partida)
	r.entra_rail("altar", 0.8)
	o.entra_rail("orbita", 0.8)
	_comprobar("el ALTAR carga lo normal (lo mismo que la GALERÍA)",
		_cerca(r.carga, 0.5) and r.carga == o.carga, "altar %s galería %s" % [r.carga, o.carga])
	r.entra_rail("altar", 0.8)
	_comprobar("el ALTAR puede llenarla", _cerca(r.carga, 1.0) and r.llena_por == "altar",
		"carga %s llena_por «%s»" % [r.carga, r.llena_por])
	r.completa_rail("altar")
	_comprobar("completar el ALTAR que la llenó la ARMA y no paga",
		r.armada and r.repique == 0.0 and r.toques == 0,
		"armada %s repique %s toques %d" % [r.armada, r.repique, r.toques])
	var tocadas := [0]
	r.campana_tocada.connect(func(_a: String, _b: float, _c: float) -> void: tocadas[0] += 1)
	r.completa_rail("altar")
	_comprobar("armada, completar el ALTAR NO la toca", r.armada and r.toques == 0 and tocadas[0] == 0,
		"armada %s toques %d" % [r.armada, r.toques])

	var t := _reglas(_variante("altar_toca", [["tocan", "altar", true]]))
	t.entra_rail("altar", 1.6)
	t.completa_rail("altar")
	t.completa_rail("altar")
	_comprobar("con [tocan] altar = true, el ALTAR la toca", t.toques == 1 and not t.armada,
		"toques %d armada %s" % [t.toques, t.armada])
	_comprobar("con [tocan] altar = true, el toque del ALTAR que la armó cuenta como mismo raíl",
		t.toques_mismo_rail == 1 and int(t.toques_por_rail.get("altar", 0)) == 1,
		"mismo %d por_rail %s" % [t.toques_mismo_rail, t.toques_por_rail])

	var e := _reglas(_partida)
	e.completa_rail("escalinata")
	_comprobar("la ESCALINATA paga 1500 al completarla", e.repique == 1500.0, "repique %s" % e.repique)
	var e2 := _reglas(_partida)
	var soltado := [-1.0, ""]
	e2.campana_tocada.connect(func(rail: String, s: float, _g: float) -> void:
		soltado[0] = s
		soltado[1] = rail)
	_armar(e2, "orbita")
	e2.completa_rail("escalinata")
	_comprobar("armada, la ESCALINATA la toca (y paga antes: suelta 1500 + 1500)",
		e2.toques == 1 and soltado[1] == "escalinata" and soltado[0] == 3000.0,
		"toques %d rail «%s» soltado %s" % [e2.toques, soltado[1], soltado[0]])

	var b := _reglas(_partida)
	_armar(b, "orbita")
	var antes := b.repique
	b.completa_rail("bajada")
	_comprobar("armada, la ESCALERA (bajada) no la toca ni paga",
		b.armada and b.toques == 0 and b.repique == antes,
		"armada %s toques %d repique %s" % [b.armada, b.toques, b.repique])

	var l := _reglas(_partida)
	l.entra_rail("lanzadera", 5.0)
	l.completa_rail("lanzadera")
	_comprobar("el CAMPANARIO (lanzadera) ni carga ni paga",
		l.carga == 0.0 and l.llena_por == "" and l.repique == 0.0,
		"carga %s repique %s" % [l.carga, l.repique])

# --- lo que vale cada pieza

func _casos_piezas(mesa: MesaGrande) -> void:
	var r := _reglas(_partida)
	var nave: Vector2 = mesa.bumpers[0]
	var abside: Vector2 = mesa.incensarios[0]
	var casos := [
		["bumper", "", nave, 100.0, "BRASERO"],
		["bumper", "", abside, 50.0, "INCENSARIO"],
		["bumper", "", Vector2.INF, 100.0, "bumper sin sitio"],
		["sling", "", Vector2(80, 950), 30.0, "goma"],
		["diana", MesaCripta.BANCO_LAPIDAS, Vector2(150, 900), 250.0, "LÁPIDA"],
		["diana", MesaCripta.BANCO_ESCUDOS, Vector2(350, 850), 250.0, "ESCUDO"],
		["diana", MesaGrande.BANCO_EXVOTOS, Vector2(33, 300), 125.0, "EXVOTO"],
		["banco", MesaCripta.BANCO_LAPIDAS, Vector2.INF, 2500.0, "banco de LÁPIDAS"],
		["banco", MesaGrande.BANCO_EXVOTOS, Vector2.INF, 1250.0, "banco de EXVOTOS"],
		["torno", MesaCripta.TORNO_GALERIA, Vector2.INF, 80.0, "TORNO"],
		["torno", MesaCripta.TORNO_CORO, Vector2.INF, 80.0, "TORNO DEL CORO"],
		["torno", MesaGrande.TORNO_ABSIDE, Vector2.INF, 80.0, "TORNO DEL ÁBSIDE"],
		["sarcofago", 0, Vector2.INF, 5000.0, "SARCÓFAGO"],
		["pala", 0, Vector2.INF, 0.0, "pala (no suma)"],
	]
	for c: Array in casos:
		var suma := _golpe(r, str(c[0]), c[1], c[2])
		_comprobar("%s suma %s" % [c[4], c[3]], suma == float(c[3]), "suma %s" % suma)

# --- el RELICARIO

func _casos_relicario() -> void:
	var r := _reglas(_partida)
	var rel := MesaGrande.PLATILLO_RELICARIO
	var a := _golpe(r, "sarcofago", rel)
	var b := _golpe(r, "sarcofago", rel)
	_comprobar("RELICARIO aparte: 2500 y luego 1250", a == 2500.0 and b == 1250.0,
		"%s y %s" % [a, b])
	_comprobar("RELICARIO aparte: no toca la cuenta del SARCÓFAGO", r.visitas_sarcofago == 0
		and r.visitas_relicario == 2, "sarcófago %d relicario %d" % [r.visitas_sarcofago,
		r.visitas_relicario])
	var s := _golpe(r, "sarcofago", 0)
	_comprobar("RELICARIO aparte: el SARCÓFAGO sigue dando 5000", s == 5000.0, str(s))
	_tocar(r)
	var c := _golpe(r, "sarcofago", rel)
	_comprobar("RELICARIO aparte: tras un toque vuelve a 2500", c == 2500.0, str(c))

	var v := _reglas(_variante("relicario_junto", [["piezas", "relicario_aparte", false]]))
	var x1 := _golpe(v, "sarcofago", rel)
	var x2 := _golpe(v, "sarcofago", 0)
	var x3 := _golpe(v, "sarcofago", rel)
	_comprobar("relicario_aparte = false: comparte la cuenta y suma como el SARCÓFAGO (5000, 2500, 1250)",
		x1 == 5000.0 and x2 == 2500.0 and x3 == 1250.0 and v.visitas_sarcofago == 3,
		"%s, %s, %s · visitas %d" % [x1, x2, x3, v.visitas_sarcofago])
	_tocar(v)
	var x4 := _golpe(v, "sarcofago", rel)
	_comprobar("relicario_aparte = false: tras un toque vuelve a 5000", x4 == 5000.0, str(x4))

# --- clave_de con cada pieza de las dos plantas

func _casos_clave_de(mesa: MesaGrande) -> void:
	var incensarios := 0
	var braseros := 0
	for i in mesa.bumpers.size():
		var q: Vector2 = mesa.bumpers[i]
		var arriba := q in mesa.incensarios
		var clave := ReglasNoche.clave_de("bumper", "", q)
		if arriba:
			incensarios += 1
		else:
			braseros += 1
		_comprobar("bumper %d en %s es %s" % [i, q, "incensario" if arriba else "bumper"],
			clave == ("incensario" if arriba else "bumper")
			and (mesa.zona_de(q) == "abside") == arriba, "clave %s zona %s" % [clave,
			mesa.zona_de(q)])
	_comprobar("3 INCENSARIOS arriba y 3 BRASEROS abajo", incensarios == 3 and braseros == 3,
		"%d y %d" % [incensarios, braseros])
	for i in mesa.bancos.size():
		var centro := mesa.centro_banco(i)
		var arriba := i == MesaGrande.BANCO_EXVOTOS
		_comprobar("diana del banco %d (%s) es %s" % [i, centro, "exvoto" if arriba else "diana"],
			ReglasNoche.clave_de("diana", i, centro) == ("exvoto" if arriba else "diana")
			and (mesa.zona_de(centro) == "abside") == arriba,
			"clave %s zona %s" % [ReglasNoche.clave_de("diana", i, centro), mesa.zona_de(centro)])
		_comprobar("banco %d es %s" % [i, "banco_exvotos" if arriba else "banco"],
			ReglasNoche.clave_de("banco", i, Vector2.INF) == ("banco_exvotos" if arriba else "banco"),
			ReglasNoche.clave_de("banco", i, Vector2.INF))
	for i in mesa.giradores.size():
		var q: Vector2 = mesa.giradores[i]
		var arriba := i == MesaGrande.TORNO_ABSIDE
		_comprobar("torno %d (%s) es %s" % [i, q, "torno_abside" if arriba else "torno"],
			ReglasNoche.clave_de("torno", i, Vector2.INF) == ("torno_abside" if arriba else "torno")
			and (mesa.zona_de(q) == "abside") == arriba,
			"clave %s zona %s" % [ReglasNoche.clave_de("torno", i, Vector2.INF), mesa.zona_de(q)])
	for i in mesa.platillos.size():
		var q: Vector2 = mesa.platillos[i].centro
		var arriba := i == MesaGrande.PLATILLO_RELICARIO
		_comprobar("platillo %d (%s) es %s" % [i, q, "relicario" if arriba else "sarcofago"],
			ReglasNoche.clave_de("sarcofago", i, Vector2.INF) == ("relicario" if arriba else "sarcofago")
			and (mesa.zona_de(q) == "abside") == arriba,
			"clave %s zona %s" % [ReglasNoche.clave_de("sarcofago", i, Vector2.INF), mesa.zona_de(q)])
	_comprobar("una goma es una goma, esté donde esté",
		ReglasNoche.clave_de("sling", "", Vector2(80, 950)) == "sling"
		and ReglasNoche.clave_de("sling", "", Vector2(200, 300)) == "sling")
	_comprobar("Vector2.INF cuenta como NAVE", ReglasNoche.clave_de("bumper", "", Vector2.INF) == "bumper")
	_comprobar("el dato vale también escrito como texto o con decimales",
		ReglasNoche.clave_de("diana", "2", Vector2.INF) == "exvoto"
		and ReglasNoche.clave_de("torno", 2.0, Vector2.INF) == "torno_abside"
		and ReglasNoche.clave_de("diana", "", Vector2.INF) == "diana")
	_comprobar("lo que no es pieza nueva sale tal cual",
		ReglasNoche.clave_de("pala", 3, Vector2(150, 480)) == "pala")

# --- el alba que acaba la noche

## Golpes al banco hasta que haya `cuanto` de repique.
func _llenar(r: ReglasNoche, cuanto: float) -> void:
	var vueltas := 0
	while r.repique < cuanto and vueltas < 10000:
		vueltas += 1
		_golpe(r, "banco", 0)

func _casos_alba() -> void:
	for termina in [true, false]:
		var ruta := _variante("alba_termina", [["horas", "alba_termina", true]]) if termina \
			else _partida
		var r := _reglas(ruta)
		var apagadas := [0]
		r.vela_apagada.connect(func() -> void: apagadas[0] += 1)
		# Tres horas en un toque: 180 · 180 · (1 + 1,5 + 2,25).
		_llenar(r, 32400.0 * 4.75)
		_tocar(r)
		var tres := r.horas_cumplidas
		var antes := r.terminada
		# La cuarta: 180 · 180 · 3,375.
		r.avanzar(r.sonando + 0.01)
		_llenar(r, 32400.0 * 3.375)
		_tocar(r)
		if termina:
			_comprobar("alba_termina = true: terminada justo después del toque que cumple la cuarta hora",
				tres == 3 and not antes and r.horas_cumplidas == 4 and r.alba and r.terminada
				and r.vela == 0.0 and apagadas[0] == 1,
				"horas %d→%d terminada antes %s después %s alba %s vela %s apagadas %d" % [tres,
				r.horas_cumplidas, antes, r.terminada, r.alba, r.vela, apagadas[0]])
		else:
			_comprobar("alba_termina = false: con el alba la noche sigue",
				tres == 3 and r.horas_cumplidas == 4 and r.alba and not r.terminada
				and r.vela > 0.0 and apagadas[0] == 0,
				"horas %d→%d terminada %s alba %s vela %s" % [tres, r.horas_cumplidas,
				r.terminada, r.alba, r.vela])

# --- apagar_ya y lo que se apunta de los toques

func _casos_apuntes() -> void:
	var r := _reglas(_partida)
	var apagadas := [0]
	r.vela_apagada.connect(func() -> void: apagadas[0] += 1)
	r.apagar_ya()
	_comprobar("apagar_ya: vela 0, terminada y una señal vela_apagada",
		r.vela == 0.0 and r.terminada and apagadas[0] == 1,
		"vela %s terminada %s señales %d" % [r.vela, r.terminada, apagadas[0]])
	r.apagar_ya()
	_comprobar("apagar_ya otra vez no hace nada", apagadas[0] == 1, str(apagadas[0]))
	_comprobar("con la noche terminada un golpe no suma", _golpe(r, "banco", 0) == 0.0)

	var t := _reglas(_partida)
	_llenar(t, 10000.0)
	var s1 := _tocar(t, "orbita", "cometa")
	_llenar(t, 30000.0)
	var s2 := _tocar(t, "orbita", "orbita")
	_comprobar("mayor_toque_s es el toque que más vela dio", s1 > 0.0 and s2 > 0.0
		and t.mayor_toque_s == maxf(s1, s2), "toques %s y %s · mayor %s" % [s1, s2, t.mayor_toque_s])
	_comprobar("toques_por_rail cuenta quién tocó",
		t.toques_por_rail == {"cometa": 1, "orbita": 1}, str(t.toques_por_rail))
	_comprobar("toques_mismo_rail cuenta los toques del raíl que la armó", t.toques_mismo_rail == 1,
		str(t.toques_mismo_rail))
	_armar(t, "cometa")
	t.drena()
	t.completa_rail("cometa")
	_comprobar("armada sigue armada al perder bola, y el mismo raíl cuenta igual",
		t.toques == 3 and t.toques_mismo_rail == 2, "toques %d mismo %d" % [t.toques,
		t.toques_mismo_rail])
	t.reiniciar()
	_comprobar("reiniciar pone a cero lo apuntado", t.mayor_toque_s == 0.0
		and t.toques_por_rail.is_empty() and t.toques_mismo_rail == 0 and t.visitas_relicario == 0
		and t.armada_por == "")

# --- aplicar SUSTITUYE las tablas

func _casos_sustituye() -> void:
	var r := _reglas(_variante("sin_orbita", [["pagan", "orbita", null]]))
	r.completa_rail("orbita")
	_comprobar("sin [pagan] orbita, la GALERÍA no paga", r.repique == 0.0, str(r.repique))
	r.completa_rail("cometa")
	_comprobar("sin [pagan] orbita, el TOBOGÁN sigue pagando 1200", r.repique == 1200.0,
		str(r.repique))
	var g := _reglas(_variante("sin_gusano", [["pagan", "gusano", null]]))
	g.completa_rail("gusano")
	_comprobar("la tabla no se mezcla con la de por defecto: sin [pagan] gusano, la CATACUMBA no paga (por defecto pagaba 800)",
		g.repique == 0.0 and not g.pagan.has("gusano"), "repique %s pagan %s" % [g.repique, g.pagan])
	var t := _reglas(_variante("sin_tocar_orbita", [["tocan", "orbita", null]]))
	_armar(t, "cometa")
	t.completa_rail("orbita")
	_comprobar("sin [tocan] orbita, la GALERÍA no la toca", t.armada and t.toques == 0,
		"armada %s toques %d" % [t.armada, t.toques])
	var c := _reglas(_variante("altar_doble", [["carga", "altar", 2.0]]))
	c.entra_rail("altar", 0.4)
	_comprobar("[carga] altar = 2: cada entrada carga el doble", _cerca(c.carga, 0.5),
		str(c.carga))
	var sin := _reglas(_variante("sin_carga", [["carga", "altar", null]]))
	_comprobar("sin [carga], carga_x vacío", sin.carga_x.is_empty(), str(sin.carga_x))
	# Con un Numeros que nunca se leyó, aplicar no toca nada.
	var d: ReglasNoche = ReglasNoche.new()
	d.aplicar(Numeros.new())
	_comprobar("aplicar con unos números sin leer no cambia nada",
		d.pagan.size() == 4 and d.valor["incensario"] == 100.0 and d.precio_hora_1 == 250.0)

# --- numeros.gd: los errores

## Todos los errores que han salido en los casos, para mirar que ninguno habla
## en jerga.
var _dichos := PackedStringArray()

## Que `ruta` NO se lee y que su error empieza por el nombre del fichero y dice
## cada uno de los `trozos`.
func _error_es(nombre: String, ruta: String, trozos: Array) -> void:
	var n := Numeros.new()
	var bien := n.leer(ruta)
	var dice := n.error.begins_with(ruta.get_file() + ": ")
	for t: String in trozos:
		if t not in n.error:
			dice = false
	for e: String in n.errores:
		_dichos.append(e)
	_comprobar("%s → error que lo dice" % nombre, not bien and n.error != "" and dice,
		"leer %s · error «%s» · tenía que empezar por «%s: » y decir %s" % [bien, n.error,
		ruta.get_file(), trozos])

## Que `ruta` se lee bien.
func _admite(nombre: String, ruta: String) -> Numeros:
	var n := Numeros.new()
	_comprobar("%s → se admite" % nombre, n.leer(ruta), n.error)
	return n

func _casos_errores() -> void:
	_error_es("clave que falta en sección cerrada",
		_variante("falta", [["vela", "por_drenaje", null]]),
		["falta la línea «por_drenaje» en [vela]. Añádela, por ejemplo: por_drenaje = 4.0."])
	_error_es("clave que sobra en sección cerrada",
		_variante("sobra", [["vela", "sobrante", 1.0]]),
		["en [vela], la línea «sobrante» sobra", "Las que valen: inicial, tope,"])
	_error_es("tipo equivocado (texto donde va un número)",
		_variante("tipo_numero", [["vela", "inicial", "ciento"]]),
		["en [vela], inicial tiene que ser un número, y pone «ciento». Por ejemplo: inicial = 170.0."])
	_error_es("tipo equivocado (número donde va true o false)",
		_variante("tipo_si_no", [["horas", "alba_termina", 1]]),
		["en [horas], alba_termina tiene que ser true (sí) o false (no)"])
	_error_es("tipo equivocado en una sección de raíles",
		_variante("tipo_rail", [["tocan", "orbita", 1]]),
		["en [tocan], orbita tiene que ser true (sí) o false (no)"])
	_error_es("nombre de raíl que no existe",
		_variante("altra", [["tocan", "altra", true]]),
		["altra.cfg: en [tocan], «altra» no es un raíl. Los que valen: orbita (GALERÍA), cometa (TOBOGÁN), estacion (CORO), gusano (CATACUMBA), escalinata (ESCALINATA), altar (ALTAR), bajada (ESCALERA), lanzadera, sumidero_izq, sumidero_der."])
	_error_es("sección desconocida",
		_variante("seccion", [["velas", "inicial", 170.0]]), ["no hay ningún apartado [velas]"])
	_error_es("sección cerrada que falta entera",
		_escribir("sin_fin", FileAccess.get_file_as_string(_partida).replace("[fin]\n", "")
			.replace("apagado = 1.0\n", "").replace("espera = 0.5\n", "").replace("cuenta_mejoras = false\n", "")),
		["falta el apartado [fin] entero", "apagado, espera, cuenta_mejoras"])
	_error_es("fichero que no existe", CARPETA + "/no_existe.cfg",
		["no_existe.cfg: no se puede leer. Mira que exista y que no esté abierto en otro programa."])
	_error_es("línea mal escrita (coma en los decimales)", _escribir("mal_escrito",
		FileAccess.get_file_as_string(_partida).replace("tope = 200.0\n",
		"tope = 200,0\n")), ["mal_escrito.cfg: la línea ",
		", «tope = 200,0», no se entiende. Los decimales van con punto: tope = 200.0."])
	_error_es("comentario detrás de un valor", _escribir("comentario_detras",
		FileAccess.get_file_as_string(_partida).replace("tope = 200.0\n",
		"tope = 200.0 ; lo más que cabe\n")), ["la línea ", "«tope = 200.0 ; lo más que cabe»",
		"Los comentarios van en su propia línea: deja «tope = 200.0»"])
	_error_es("una palabra donde va un número", _escribir("palabra",
		FileAccess.get_file_as_string(_partida).replace("tope = 200.0\n",
		"tope = doscientos\n")), ["«tope = doscientos», no se entiende",
		"Por ejemplo: tope = 200.0."])
	_error_es("[piezas] sin relicario_aparte",
		_variante("sin_aparte", [["piezas", "relicario_aparte", null]]),
		["falta la línea «relicario_aparte» en [piezas]. Añádela, por ejemplo: relicario_aparte = true."])
	_error_es("[piezas] sin una pieza",
		_variante("sin_incensario", [["piezas", "incensario", null]]),
		["falta la línea «incensario» en [piezas]"])
	_error_es("una hora que no es entera",
		_variante("alba_partida", [["horas", "horas_alba", 3.5]]),
		["en [horas], horas_alba tiene que ser un número entero (sin decimales), y pone 3.5."])
	_error_es("un precio de cero (colgaría la cuenta de la vela)",
		_variante("precio_cero", [["horas", "precio_hora_1", 0]]),
		["en [horas], precio_hora_1 tiene que ser 1 o más, y pone 0."])
	# Lo que colgaba el juego o dejaba la noche sin fin.
	_error_es("subida 0.15 (una errata de 1.5: colgaba el juego en el segundo o tercer toque)",
		_variante("subida_015", [["horas", "subida", 0.15]]),
		["subida_015.cfg: en [horas], subida tiene que ser 1 o más, y pone 0.15."])
	_error_es("subida 0.99",
		_variante("subida_099", [["horas", "subida", 0.99]]), ["subida tiene que ser 1 o más"])
	_admite("subida 1 justo", _variante("subida_1", [["horas", "subida", 1.0]]))
	_error_es("precio_hora_1 por debajo de 1",
		_variante("precio_bajo", [["horas", "precio_hora_1", 0.001]]),
		["en [horas], precio_hora_1 tiene que ser 1 o más, y pone 0.001."])
	_error_es("animas_por_hora por debajo de 1",
		_variante("animas_bajo", [["horas", "animas_por_hora", 0.5]]),
		["en [horas], animas_por_hora tiene que ser 1 o más, y pone 0.5."])
	_admite("precio y ánimas de 1 justo", _variante("hora_de_1",
		[["horas", "precio_hora_1", 1.0], ["horas", "animas_por_hora", 1.0]]))
	_error_es("toque_mediano_s igual que toque_grande_s",
		_variante("mediano_igual", [["sonido", "toque_mediano_s", 20.0]]),
		["en [sonido], toque_mediano_s tiene que ser menor que toque_grande_s",
		"y pone 20 y 20."])
	_error_es("toque_mediano_s mayor que toque_grande_s",
		_variante("mediano_mayor", [["sonido", "toque_mediano_s", 30.0]]),
		["toque_mediano_s tiene que ser menor que toque_grande_s", "y pone 30 y 20."])
	_error_es("carga_entradas 0 (dividiría por cero)",
		_variante("carga_cero", [["campana", "carga_entradas", 0.0]]),
		["en [campana], carga_entradas tiene que ser mayor que 0"])
	_error_es("tope 0",
		_variante("tope_cero", [["vela", "tope", 0.0]]), ["en [vela], tope tiene que ser mayor que 0"])
	_error_es("tope de más de una hora (la vela no se apagaría jugando)",
		_variante("tope_largo", [["vela", "tope", 3601.0]]),
		["en [vela], tope no puede pasar de 3600, y pone 3601"])
	_error_es("encendido_solo de más de una hora (la vela no arde si nadie toca)",
		_variante("solo_largo", [["vela", "encendido_solo", 3601.0]]),
		["en [vela], encendido_solo no puede pasar de 3600"])
	_error_es("apagado de más de 10 s (el cartel de fin no saldría)",
		_variante("apagado_largo", [["fin", "apagado", 11.0]]), ["en [fin], apagado no puede pasar de 10"])
	_error_es("espera de más de 10 s (el cartel no respondería)",
		_variante("espera_larga", [["fin", "espera", 11.0]]), ["en [fin], espera no puede pasar de 10"])
	_error_es("horas_alba de más de 6 (el candelero no tiene velita para la séptima)",
		_variante("alba_lejos", [["horas", "horas_alba", 7]]),
		["alba_lejos.cfg: en [horas], horas_alba no puede pasar de 6, y pone 7: el candelero solo tiene cinco velitas de hora y la del alba."])
	_error_es("horas_alba 0",
		_variante("alba_cero", [["horas", "horas_alba", 0]]), ["en [horas], horas_alba tiene que ser 1 o más"])
	_error_es("decibelios de más",
		_variante("db_alto", [["sonido", "campanas_db", 12.5]]),
		["en [sonido], campanas_db no puede pasar de 12, y pone 12.5: más fuerte, el sonido se rompe."])
	_error_es("decibelios de menos",
		_variante("db_bajo", [["sonido", "vela_db", -61.0]]), ["en [sonido], vela_db no puede bajar de -60"])
	_error_es("un repique de errata (más de un millón)",
		_variante("pagan_enorme", [["pagan", "orbita", 1e300]]), ["en [pagan], orbita no puede pasar de 1000000"])
	_error_es("un número negativo",
		_variante("negativo", [["vela", "por_drenaje", -4.0]]), ["en [vela], por_drenaje no puede ser negativo, y pone -4"])
	_error_es("derrame de más de 1",
		_variante("derrame_alto", [["campana", "derrame", 1.5]]), ["en [campana], derrame va de 0 a 1, y pone 1.5."])
	_error_es("pistas_noches con decimales",
		_variante("pistas_partidas", [["ayuda", "pistas_noches", 2.5]]),
		["en [ayuda], pistas_noches tiene que ser un número entero"])
	# Los interruptores nuevos: cada uno es un sí/no, y si falta se dice con su ejemplo.
	_error_es("pistas_campana con un número en vez de true o false",
		_variante("pistas_campana_1", [["ayuda", "pistas_campana", 1]]),
		["en [ayuda], pistas_campana tiene que ser true (sí) o false (no), y pone «1». Por ejemplo: pistas_campana = false."])
	_error_es("segundos_vela con una palabra",
		_variante("segundos_vela_si", [["pantalla", "segundos_vela", "si"]]),
		["en [pantalla], segundos_vela tiene que ser true (sí) o false (no)"])
	_error_es("letrero_campana que falta",
		_variante("sin_letrero", [["pantalla", "letrero_campana", null]]),
		["falta la línea «letrero_campana» en [pantalla]. Añádela, por ejemplo: letrero_campana = false."])
	_error_es("disco que falta",
		_variante("sin_disco", [["sala", "disco", null]]),
		["falta la línea «disco» en [sala]. Añádela, por ejemplo: disco = true."])
	_error_es("bocas_arden con un número",
		_variante("bocas_1", [["sala", "bocas_arden", 0]]),
		["en [sala], bocas_arden tiene que ser true (sí) o false (no)"])
	_error_es("campanilla que sobra con otro nombre",
		_variante("campanilla_sobra", [["sala", "campanillas", true]]),
		["en [sala], la línea «campanillas» sobra", "Las que valen: disco, bocas_arden, campanilla, campana_grande, rotulo_campana, derrame_visible, subir_vale."])
	# El sonido de cripta (11-dic): tres sí/no y cuatro números, de ellos tres en decibelios.
	_error_es("cripta con un número",
		_variante("cripta_1", [["sonido", "cripta", 1]]),
		["en [sonido], cripta tiene que ser true (sí) o false (no), y pone «1». Por ejemplo: cripta = true."])
	_error_es("llamada_arriba que falta",
		_variante("sin_llamada_arriba", [["sonido", "llamada_arriba", null]]),
		["falta la línea «llamada_arriba» en [sonido]. Añádela, por ejemplo: llamada_arriba = true."])
	_error_es("latido_en_saque con una palabra",
		_variante("latido_si", [["sonido", "latido_en_saque", "si"]]),
		["en [sonido], latido_en_saque tiene que ser true (sí) o false (no)"])
	_error_es("llamada_cada_s negativo",
		_variante("llamada_negativa", [["sonido", "llamada_cada_s", -1.0]]),
		["en [sonido], llamada_cada_s no puede ser negativo"])
	_error_es("llamada_db de más",
		_variante("llamada_alta", [["sonido", "llamada_db", 13.0]]), ["en [sonido], llamada_db no puede pasar de 12"])
	_error_es("ensena_db de menos",
		_variante("ensena_baja", [["sonido", "ensena_db", -61.0]]), ["en [sonido], ensena_db no puede bajar de -60"])
	_error_es("agache_db de menos",
		_variante("agache_bajo", [["sonido", "agache_db", -61.0]]), ["en [sonido], agache_db no puede bajar de -60"])
	_error_es("agache_db que falta",
		_variante("sin_agache", [["sonido", "agache_db", null]]),
		["falta la línea «agache_db» en [sonido]. Añádela, por ejemplo: agache_db = -8.0."])
	# El agache solo baja (con más de 0 subiría la mesa), y la llamada, o 0 o desde 1 s
	# (con menos, el tintín de 0,8 s se pisa y les quita la voz a las campanadas).
	_error_es("agache_db que sube",
		_variante("agache_sube", [["sonido", "agache_db", 0.5]]),
		["en [sonido], agache_db no puede pasar de 0, y pone 0.5: el agache solo baja la mesa (0 = no baja)."])
	_error_es("llamada_cada_s entre 0 y 1",
		_variante("llamada_pisada", [["sonido", "llamada_cada_s", 0.5]]),
		["en [sonido], llamada_cada_s tiene que ser 0 o 1 o más, y pone 0.5."])
	_admite("el sonido de cripta en sus bordes (llamada 0, decibelios a -60 y a 12)",
		_variante("cripta_bordes", [["sonido", "llamada_cada_s", 0.0], ["sonido", "llamada_db", -60.0],
		["sonido", "ensena_db", 12.0], ["sonido", "agache_db", 0.0], ["sonido", "cripta", false]]))
	_admite("la llamada a 1 s justo y el agache a -60", _variante("cripta_bordes_2",
		[["sonido", "llamada_cada_s", 1.0], ["sonido", "agache_db", -60.0]]))
	# La mesa de cripta (11-dic, paso 4): dos sí/no, tres decibelios y un entero desde 0.
	_error_es("mesa_cripta con un número",
		_variante("mesa_cripta_1", [["sonido", "mesa_cripta", 1]]),
		["en [sonido], mesa_cripta tiene que ser true (sí) o false (no), y pone «1». Por ejemplo: mesa_cripta = true."])
	_error_es("braseros_afinados que falta",
		_variante("sin_afinados", [["sonido", "braseros_afinados", null]]),
		["falta la línea «braseros_afinados» en [sonido]. Añádela, por ejemplo: braseros_afinados = false."])
	_error_es("mesa_db de más",
		_variante("mesa_alta", [["sonido", "mesa_db", 24.0]]), ["en [sonido], mesa_db no puede pasar de 12"])
	_error_es("pala_db de menos",
		_variante("pala_baja", [["sonido", "pala_db", -61.0]]), ["en [sonido], pala_db no puede bajar de -60"])
	_error_es("sala_db de más",
		_variante("sala_alta", [["sonido", "sala_db", 12.5]]), ["en [sonido], sala_db no puede pasar de 12"])
	_error_es("pala_db de más",
		_variante("pala_alta", [["sonido", "pala_db", 13]]), ["en [sonido], pala_db no puede pasar de 12"])
	_error_es("ensena_db de más (antes valía hasta 24)",
		_variante("ensena_alta", [["sonido", "ensena_db", 24.0]]), ["en [sonido], ensena_db no puede pasar de 12"])
	_error_es("tope_rafaga = 1 (el banco completo no sonaría nunca)",
		_variante("tope_uno", [["sonido", "tope_rafaga", 1]]),
		["en [sonido], tope_rafaga tiene que ser 0 o 2 o más, y pone 1: con 1, el banco completo no sonaría nunca (0 = sin tope)."])
	_admite("tope_rafaga = 2 (el primero que vale después de 0)", _variante("tope_dos", [["sonido", "tope_rafaga", 2]]))
	_error_es("tope_rafaga con decimales",
		_variante("tope_medio", [["sonido", "tope_rafaga", 2.5]]), ["en [sonido], tope_rafaga"])
	_error_es("tope_rafaga negativo",
		_variante("tope_negativo", [["sonido", "tope_rafaga", -1]]), ["en [sonido], tope_rafaga"])
	_admite("la mesa de cripta en sus bordes (tope 0, decibelios a -60 y a 12)",
		_variante("mesa_bordes", [["sonido", "tope_rafaga", 0], ["sonido", "mesa_db", -60.0],
		["sonido", "pala_db", 12.0], ["sonido", "sala_db", -60.0], ["sonido", "mesa_cripta", false],
		["sonido", "braseros_afinados", true]]))
	# La campana grande y el rótulo (12-dic): un entero de 0 a 2 y un sí/no.
	_error_es("campana_grande de más",
		_variante("campana_3", [["sala", "campana_grande", 3]]),
		["en [sala], campana_grande no puede pasar de 2, y pone 3: 2 es la campana entera, 1 apagada y 0 fuera."])
	_error_es("campana_grande con decimales",
		_variante("campana_medio", [["sala", "campana_grande", 1.5]]),
		["en [sala], campana_grande tiene que ser un número entero"])
	_error_es("campana_grande negativa",
		_variante("campana_negativa", [["sala", "campana_grande", -1]]), ["en [sala], campana_grande no puede ser negativo"])
	_error_es("campana_grande que falta",
		_variante("sin_campana_grande", [["sala", "campana_grande", null]]),
		["falta la línea «campana_grande» en [sala]. Añádela, por ejemplo: campana_grande = 2."])
	_error_es("rotulo_campana con un número",
		_variante("rotulo_1", [["sala", "rotulo_campana", 1]]),
		["en [sala], rotulo_campana tiene que ser true (sí) o false (no), y pone «1». Por ejemplo: rotulo_campana = false."])
	_admite("la campana grande en sus tres valores y el rótulo puesto",
		_variante("campana_0", [["sala", "campana_grande", 0], ["sala", "rotulo_campana", true]]))
	_admite("la campana grande apagada (1)", _variante("campana_1", [["sala", "campana_grande", 1]]))
	# (17-dic) EL AVISO DE campana_grande DICE QUÉ VALE. Con -1, 1.5, «si» o «true» decía
	# qué estaba mal, pero no qué valía (y con «si» proponía «true / false»). Ahora lleva
	# detrás «Vale 0, 1 o 2…». Mensajes enteros, escritos a mano; con 3, el de antes, sin
	# repetirlo. Y una línea de número cualquiera con «si» sigue diciendo lo de siempre.
	var p_cg := FileAccess.get_file_as_string(_partida)
	var vale_cg := "Vale 0, 1 o 2: 2, la campana grande entera; 1, apagada; 0, fuera."
	# (Si la copia de partida no trajera «campana_grande = 2.0», el texto no cambiaría,
	# se leería sin error y los cuatro de abajo saldrían en rojo.)
	_error_exacto("(17-dic) «campana_grande = -1»", "cg_negativa", p_cg.replace("campana_grande = 2.0\n", "campana_grande = -1\n"),
		"en [sala], campana_grande no puede ser negativo, y pone -1. " + vale_cg)
	_error_exacto("(17-dic) «campana_grande = 1.5»", "cg_medio", p_cg.replace("campana_grande = 2.0\n", "campana_grande = 1.5\n"),
		"en [sala], campana_grande tiene que ser un número entero (sin decimales), y pone 1.5. " + vale_cg)
	var t_si := p_cg.replace("campana_grande = 2.0\n", "campana_grande = si\n")
	_error_exacto("(17-dic) «campana_grande = si»", "cg_si", t_si,
		"la línea %d, «campana_grande = si», no se entiende. %s Por ejemplo: campana_grande = 2." % [
		_linea_de(t_si, "campana_grande = si"), vale_cg])
	_error_exacto("(17-dic) «campana_grande = true»", "cg_true", p_cg.replace("campana_grande = 2.0\n", "campana_grande = true\n"),
		"en [sala], campana_grande tiene que ser un número, y pone «true». Por ejemplo: campana_grande = 2. " + vale_cg)
	_error_exacto("(17-dic) «campana_grande = 3» (el de antes, sin repetir lo que vale)", "cg_tres",
		p_cg.replace("campana_grande = 2.0\n", "campana_grande = 3\n"),
		"en [sala], campana_grande no puede pasar de 2, y pone 3: 2 es la campana entera, 1 apagada y 0 fuera.")
	var t_alba_si := p_cg.replace("horas_alba = 4\n", "horas_alba = si\n")
	# (Tarde del 17-dic) Una línea que no se entiende dice lo que va según la línea: en una de
	# número, un número (ya no «o true / false»); en una de sí o no, true o false. Una vieja
	# y una nueva de cada tipo.
	_error_exacto("(17-dic) «horas_alba = si» (número, vieja): ahí va un número", "alba_si", t_alba_si,
		"la línea %d, «horas_alba = si», no se entiende. Ahí va un número (con punto en los decimales). Por ejemplo: horas_alba = 4." % _linea_de(t_alba_si, "horas_alba = si"))
	var t_ep_si := p_cg.replace("espera_portada = 0.0\n", "espera_portada = si\n")
	_error_exacto("(17-dic) «espera_portada = si» (número, nueva): ahí va un número, sin «true»", "ep_si", t_ep_si,
		"la línea %d, «espera_portada = si», no se entiende. Ahí va un número (con punto en los decimales). Por ejemplo: espera_portada = 0.0." % _linea_de(t_ep_si, "espera_portada = si"))
	var t_ah_si := p_cg.replace("agache_hora = false\n", "agache_hora = si\n")
	_error_exacto("(17-dic) «agache_hora = si» (sí o no, nueva): ahí va true o false, sin «número»", "ah_si", t_ah_si,
		"la línea %d, «agache_hora = si», no se entiende. Ahí va true o false. Por ejemplo: agache_hora = false." % _linea_de(t_ah_si, "agache_hora = si"))
	var t_vela2d_si := p_cg.replace("vela_2d = false\n", "vela_2d = si\n")
	_error_exacto("(17-dic) «vela_2d = si» (sí o no, vieja): ahí va true o false", "vela2d_si", t_vela2d_si,
		"la línea %d, «vela_2d = si», no se entiende. Ahí va true o false. Por ejemplo: vela_2d = false." % _linea_de(t_vela2d_si, "vela_2d = si"))
	var avisos_tipo := PackedStringArray()
	for par: Array in [["ep_si", t_ep_si, "true"], ["ah_si", t_ah_si, "número"], ["alba_si", t_alba_si, "true"], ["vela2d_si", t_vela2d_si, "número"]]:
		var nt := Numeros.new()
		nt.leer(_escribir(str(par[0]) + "_tipo", str(par[1])))
		if nt.error.contains(str(par[2])) or nt.error == "":
			avisos_tipo.append("%s: «%s»" % [par[0], nt.error])
	_comprobar("(17-dic) el aviso de una línea que no se entiende no dice «número» en las de sí o no, ni «true» en las de número",
		avisos_tipo.is_empty(), "; ".join(avisos_tipo))
	# (17-dic) Las dos claves de la portada en [ayuda]: espera_portada, un número de 0 a 5;
	# mejores_de_ahora, un sí/no.
	_error_exacto("(17-dic) «espera_portada = 6» (más de 5)", "ep_seis",
		p_cg.replace("espera_portada = 0.0\n", "espera_portada = 6\n"),
		"en [ayuda], espera_portada no puede pasar de 5, y pone 6: más, la portada tardaría demasiado en dejar empezar.")
	_error_es("(17-dic) espera_portada negativa",
		_variante("ep_negativa", [["ayuda", "espera_portada", -0.5]]), ["en [ayuda], espera_portada no puede ser negativo, y pone -0.5."])
	_error_es("(17-dic) espera_portada que falta",
		_variante("sin_ep", [["ayuda", "espera_portada", null]]),
		["falta la línea «espera_portada» en [ayuda]. Añádela, por ejemplo: espera_portada = 0.0."])
	_error_es("(17-dic) mejores_de_ahora con un número",
		_variante("mda_1", [["ayuda", "mejores_de_ahora", 1]]),
		["en [ayuda], mejores_de_ahora tiene que ser true (sí) o false (no), y pone «1». Por ejemplo: mejores_de_ahora = false."])
	_error_es("(17-dic) mejores_de_ahora que falta",
		_variante("sin_mda", [["ayuda", "mejores_de_ahora", null]]),
		["falta la línea «mejores_de_ahora» en [ayuda]. Añádela, por ejemplo: mejores_de_ahora = false."])
	var n_ep := _admite("(17-dic) espera_portada = 5 y mejores_de_ahora = true",
		_variante("ep_cinco", [["ayuda", "espera_portada", 5.0], ["ayuda", "mejores_de_ahora", true]]))
	_comprobar("(17-dic) espera_portada = 5 y mejores_de_ahora = true se leen tal cual",
		float(n_ep.dame("ayuda", "espera_portada", -1.0)) == 5.0 and n_ep.dame("ayuda", "mejores_de_ahora", false) == true,
		"%s, %s" % [n_ep.dame("ayuda", "espera_portada", -1.0), n_ep.dame("ayuda", "mejores_de_ahora", false)])
	# Los bordes que sí valen.
	_admite("los máximos justos", _variante("maximos", [["vela", "tope", 3600.0],
		["vela", "inicial", 3600.0], ["vela", "encendido_solo", 3600.0], ["fin", "apagado", 10.0],
		["fin", "espera", 10.0], ["horas", "horas_alba", 6], ["sonido", "campanas_db", 12.0],
		["sonido", "esquila_db", -60.0], ["pagan", "orbita", 1000000.0]]))
	# Los ocho volúmenes que el 11-dic bajaron de +24 a +12, uno a uno: 12 vale, y 12,5
	# no vale y dice por qué. El 12 va escrito aquí a mano, no leído de `MAXIMOS`: si
	# alguien sube el máximo de uno, esto lo avisa. (agache_db, que no pasa de 0, tiene
	# lo suyo más arriba: «agache_db que sube».)
	for c: String in ["campanas_db", "esquila_db", "vela_db", "llamada_db", "ensena_db",
			"mesa_db", "pala_db", "sala_db"]:
		_admite("%s a 12 justos" % c, _variante("doce_" + c, [["sonido", c, 12.0]]))
		_error_es("%s a 12,5" % c, _variante("doce_y_medio_" + c, [["sonido", c, 12.5]]),
			["en [sonido], %s no puede pasar de 12, y pone 12.5: más fuerte, el sonido se rompe." % c])
	_admite("los ceros que valen", _variante("ceros", [["vela", "inicial", 0.0],
		["vela", "por_drenaje", 0.0], ["vela", "encendido_solo", 0.0], ["vela", "regalo_hora", 0.0],
		["vela", "baja", 0.0], ["campana", "sonando", 0.0], ["campana", "derrame", 0.0],
		["fin", "apagado", 0.0], ["fin", "espera", 0.0], ["ayuda", "pistas_noches", 0],
		["sonido", "toque_mediano_s", 0.0], ["piezas", "bumper", 0]]))
	# inicial por encima de tope: se admite, y al empezar se recorta al tope.
	var alta := _admite("inicial por encima de tope", _variante("inicial_alta",
		[["vela", "inicial", 250.0]]))
	var ra: ReglasNoche = ReglasNoche.new()
	ra.aplicar(alta)
	ra.reiniciar()
	_comprobar("inicial 250 con tope 200: la noche empieza con 200", ra.vela == 200.0, str(ra.vela))
	var dos := Numeros.new()
	dos.leer(_variante("dos_errores", [["vela", "por_drenaje", null], ["fin", "espera", "x"]]))
	_comprobar("con dos errores, los dice los dos", dos.errores.size() == 2 and "y 1 error más" in dos.error,
		"%s · «%s»" % [dos.errores, dos.error])
	for e: String in dos.errores:
		_dichos.append(e)
	# Ningún error habla en jerga ni con códigos.
	var jerga := PackedStringArray()
	for e: String in _dichos:
		for palabra in ["clave", "sección", "(error", "error ", "Falta [", "Valen:"]:
			if str(palabra) in e:
				jerga.append("«%s» en «%s»" % [palabra, e])
	_comprobar("ningún error habla de claves, secciones ni códigos de error (%d errores mirados)" % _dichos.size(),
		jerga.is_empty() and _dichos.size() >= 30, str(jerga))
	# Todo o nada: un error al releer deja los últimos números buenos.
	var n := Numeros.new()
	n.leer(_partida)
	var h := n.huella()
	var cuantos := n.valores.size()
	var bien := n.leer(_variante("falta", [["vela", "por_drenaje", null]]))
	_comprobar("un error al releer deja los últimos números buenos",
		not bien and n.valores.size() == cuantos and n.huella() == h
		and n.ruta == _partida and n.error != "",
		"valores %d ruta %s huella %s" % [n.valores.size(), n.ruta, n.huella()])
	# Y con el que colgaba: el fichero rechazado no llega a las reglas.
	var bien_015 := n.leer(_variante("subida_015", [["horas", "subida", 0.15]]))
	var r15: ReglasNoche = ReglasNoche.new()
	r15.aplicar(n)
	_comprobar("con subida 0.15 rechazada, se sigue jugando con los últimos buenos (subida 1.5)",
		not bien_015 and n.huella() == h and n.ruta == _partida
		and float(n.dame("horas", "subida", -1.0)) == 1.5 and r15.subida_precio == 1.5,
		"leer %s huella %s subida %s reglas %s" % [bien_015, n.huella(),
		n.dame("horas", "subida", -1.0), r15.subida_precio])
	# Y con negativos donde valen (decibelios), bien.
	var db := Numeros.new()
	_comprobar("los decibelios pueden ser negativos",
		db.leer(_variante("db", [["sonido", "campanas_db", -6.0]])), db.error)
	# Las rutas de disco también valen.
	var disco := Numeros.new()
	_comprobar("una ruta de disco (C:/…) también se lee", disco.leer(_partida), disco.error)
	_casos_tope_horas()

## El tope de horas por toque de `reglas_noche.gd`: con horas casi gratis (lo
## más barato que admite el fichero), un toque enorme acaba en un instante.
func _casos_tope_horas() -> void:
	# El número escrito, no la constante: si alguien la cambia, que se vea aquí.
	_comprobar("el tope de horas por toque es 100 (TOPE_HORAS_TOQUE)",
		ReglasNoche.TOPE_HORAS_TOQUE == 100, str(ReglasNoche.TOPE_HORAS_TOQUE))
	_comprobar("sin aplicar() no hay tope de horas (da lo mismo que noche.gd)",
		ReglasNoche.new().tope_horas_toque == 0)
	var ruta := _variante("horas_gratis", [["horas", "precio_hora_1", 1.0],
		["horas", "animas_por_hora", 1.0], ["horas", "subida", 1.0]])
	var r := _reglas(ruta)
	_comprobar("con números del fichero, el tope de horas por toque está puesto (100)",
		r.tope_horas_toque == 100, str(r.tope_horas_toque))
	var horas := [0]
	r.hora_cumplida.connect(func(_x: int) -> void: horas[0] += 1)
	_llenar(r, 1000000.0)
	var t0 := Time.get_ticks_msec()
	_tocar(r)
	var ms := Time.get_ticks_msec() - t0
	_comprobar("horas de 1 de repique y un toque de más de un millón: cumple 100 horas y no más, en %d ms" % ms,
		r.toques == 1 and r.horas_cumplidas == 100 and horas[0] == 100 and r.repique == 0.0
		and ms < 1000,
		"toques %d horas %d señales %d repique %s" % [r.toques, r.horas_cumplidas, horas[0], r.repique])
	# El mismo tope con horas que ENCARECEN (subida 1.35, la de numeros.cfg): el
	# toque cumple 100 horas justas, y la hora siguiente cuesta 1 · 1.35^100. Si
	# el tope contara las horas sin encarecer, el repique que deja pasar no
	# llegaría ni a 15 horas.
	var ruta_135 := _variante("horas_gratis_135", [["horas", "precio_hora_1", 1.0],
		["horas", "animas_por_hora", 1.0], ["horas", "subida", 1.35]])
	var e := _reglas(ruta_135)
	e.repique = 1e15
	_tocar(e)
	var encarecido := 1.0
	for i in 100:
		encarecido *= 1.35
	_comprobar("con subida 1.35, un toque enorme cumple 100 horas y no más, y la hora 101 cuesta 1.35^100 (%s)" % encarecido,
		e.toques == 1 and e.horas_cumplidas == 100 and e.hora == 101 and e.repique == 0.0
		and absf(e.precio - encarecido) <= encarecido * 1e-9 and e.animas < 1e-6,
		"toques %d horas %d hora %d repique %s precio %s ánimas %s" % [e.toques, e.horas_cumplidas,
		e.hora, e.repique, e.precio, e.animas])
	var desb := _reglas(ruta)
	desb.repique = INF
	var t1 := Time.get_ticks_msec()
	_tocar(desb)
	_comprobar("un repique desbordado (infinito) también acaba: %d horas" % desb.horas_cumplidas,
		desb.toques == 1 and desb.horas_cumplidas <= ReglasNoche.TOPE_HORAS_TOQUE + 1
		and Time.get_ticks_msec() - t1 < 1000, "horas %d" % desb.horas_cumplidas)
	# Con los números de partida, un toque de tres horas da lo mismo con tope que sin él.
	var con := _reglas(_partida)
	var sin := _reglas(_partida)
	sin.tope_horas_toque = 0
	_llenar(con, 32400.0 * 4.75)
	_llenar(sin, 32400.0 * 4.75)
	_tocar(con)
	_tocar(sin)
	_comprobar("con números de verdad el tope no cambia nada (tres horas de un toque)",
		con.horas_cumplidas == 3 and con.horas_cumplidas == sin.horas_cumplidas
		and con.vela == sin.vela and con.animas == sin.animas and con.precio == sin.precio,
		"con %d/%s · sin %d/%s" % [con.horas_cumplidas, con.vela, sin.horas_cumplidas, sin.vela])

# --- numeros.gd: cómo está escrito (repetidas, «#», «.5», mayúsculas, antes del primer apartado)

## El número (desde 1) de la línea `n`-ésima del texto que, sin espacios a los
## lados, es `linea`; -1 si no está.
func _linea_de(texto: String, linea: String, n: int = 1) -> int:
	var vistas := 0
	var lineas := texto.split("\n")
	for i in lineas.size():
		if lineas[i].strip_edges() == linea:
			vistas += 1
			if vistas == n:
				return i + 1
	return -1

## Que `texto`, escrito en `nombre`.cfg, NO se lee, que da UN solo error y que es
## EXACTAMENTE `esperado` (con el nombre del fichero delante); y que después se
## sigue con los últimos buenos (los de partida, leídos justo antes).
func _error_exacto(caso: String, nombre: String, texto: String, esperado: String) -> void:
	var ruta := _escribir(nombre, texto)
	var quiere := "%s.cfg: %s" % [nombre, esperado]
	var n := Numeros.new()
	n.leer(_partida)
	var h := n.huella()
	var bien := n.leer(ruta)
	for e: String in n.errores:
		_dichos.append(e)
	_comprobar("%s → un solo error, que dice «%s»" % [caso, quiere],
		not bien and n.errores.size() == 1 and n.error == quiere,
		"leer %s · %d errores · «%s»" % [bien, n.errores.size(), "» / «".join(n.errores)])
	_comprobar("%s → se sigue con los últimos buenos" % caso,
		n.huella() == h and n.ruta == _partida and float(n.dame("vela", "tope", -1.0)) == 200.0,
		"huella %s (antes %s) ruta %s tope %s" % [n.huella(), h, n.ruta, n.dame("vela", "tope", -1.0)])

## Que el error de `nombre`.cfg (escrito por `_error_exacto`) no pasa de
## `maximo` caracteres, con el nombre del fichero delante.
func _error_cabe(caso: String, nombre: String, maximo: int) -> void:
	var n := Numeros.new()
	n.leer(CARPETA + "/" + nombre + ".cfg")
	_comprobar("%s → el error entero mide %d, no más de %d" % [caso, n.error.length(), maximo],
		n.error != "" and n.error.length() <= maximo, "«%s»" % n.error)

## El comentario de `[horas] subida` de numeros.cfg tal como estaba el 7-dic-2026,
## CONGELADO aquí (397 caracteres, la línea más larga del fichero). Con «#» en vez
## de «;» delante, el error lo copiaba entero (unos 470) y el cartel de la portada
## se salía de la pantalla.
const COMENTARIO_LARGO := "; Por cuánto se multiplica el precio en cada hora cumplida (1.5 = cada hora cuesta la mitad más). Con 1.35, el jugador automático que juega bien ve el alba en 1 de cada 7 u 8 noches; con 1.4, casi nunca. Tiene que ser 1 o más: con menos, las horas saldrían cada vez más baratas y el juego se colgaría. Con 1.0 las horas no encarecen y una noche buena puede no acabar nunca. Probar entre 1.2 y 1.7."
## El comentario de `[vela] tope`, al que se le ha olvidado el «;».
const SIN_PUNTO_Y_COMA := "Lo más que cabe en la vela, en segundos. Lo que pase de aquí se pierde. Como mucho 3600. Probar entre 150 y 300."

func _casos_escritura() -> void:
	var p := FileAccess.get_file_as_string(_partida)
	var tope := _linea_de(p, "tope = 200.0")
	_comprobar("la línea «tope = 200.0» está en la copia de partida", tope > 0, str(tope))
	# Una línea repetida, con el mismo valor y con otro (ConfigFile se quedaría con
	# el último: 150).
	var t := p.replace("tope = 200.0\n", "tope = 200.0\ntope = 200.0\n")
	_error_exacto("«tope» dos veces, con el mismo valor", "repetida_igual", t,
		"la línea %d repite «tope» de [vela], que ya está en la línea %d. Deja solo una." % [
		tope + 1, tope])
	t = p.replace("tope = 200.0\n", "tope = 200.0\ntope = 150.0\n")
	_error_exacto("«tope» dos veces, con otro valor", "repetida_otra", t,
		"la línea %d repite «tope» de [vela], que ya está en la línea %d. Deja solo una." % [
		tope + 1, tope])
	# Un apartado dos veces: con líneas (la «baja» de [vela] pasa a un [vela] del
	# final) y vacío.
	# El mismo texto en los dos casos: el vacío no tiene líneas que juntar.
	t = p.replace("baja = 20.0\n", "") + "\n[vela]\nbaja = 20.0\n"
	_error_exacto("[vela] dos veces, la segunda con líneas", "apartado_con_lineas", t,
		"el apartado [vela] sale más de una vez (líneas %d y %d). Junta sus líneas en uno solo, o quita el que sobra." % [
		_linea_de(t, "[vela]"), _linea_de(t, "[vela]", 2)])
	t = p + "\n[vela]\n"
	_error_exacto("[vela] dos veces, la segunda vacía", "apartado_vacio", t,
		"el apartado [vela] sale más de una vez (líneas %d y %d). Junta sus líneas en uno solo, o quita el que sobra." % [
		_linea_de(t, "[vela]"), _linea_de(t, "[vela]", 2)])
	# «[ vela ]» es el mismo apartado (ConfigFile los junta): repetido, no otro.
	t = p + "\n[ vela ]\n"
	_error_exacto("«[ vela ]» (con espacios dentro) después de [vela]", "vela_con_espacios", t,
		"el apartado [vela] sale más de una vez (líneas %d y %d). Junta sus líneas en uno solo, o quita el que sobra." % [
		_linea_de(t, "[vela]"), _linea_de(t, "[ vela ]")])
	# «tope» y «TOPE» a la vez: TOPE sobra (no es «tope en mayúsculas», que ya está).
	t = p.replace("tope = 200.0\n", "tope = 200.0\nTOPE = 150.0\n")
	_error_exacto("«tope = 200.0» con «TOPE = 150.0» debajo", "tope_y_TOPE", t,
		"en [vela], la línea «TOPE» sobra: ahí no vale. Las que valen: inicial, tope, por_drenaje, encendido_solo, regalo_hora, baja. Quítala, o mira si está bien escrita.")
	# Una línea que empieza por «#»: ese error y ningún otro (antes, «falta tope»).
	t = p.replace("tope = 200.0\n", "# lo más que cabe\ntope = 200.0\n")
	_error_exacto("una línea que empieza por #", "almohadilla", t,
		"la línea %d, «# lo más que cabe», empieza por #. Los comentarios empiezan por punto y coma (;)." % tope)
	t = p.replace("tope = 200.0\n", "#tope = 150.0\ntope = 200.0\n")
	_error_exacto("«#tope = 150.0» (sin espacio detrás de la #)", "almohadilla_pegada", t,
		"la línea %d, «#tope = 150.0», empieza por #. Los comentarios empiezan por punto y coma (;)." % tope)
	# La línea que copia un error va recortada: sus 40 primeros caracteres y «…».
	# Entera, el comentario de subida con # sacaba el cartel de la pantalla.
	t = p.replace("tope = 200.0\n", "# 12345678901234567890123456789012345678\ntope = 200.0\n")
	_error_exacto("una línea de 40 caracteres justos sale entera", "cita_40", t,
		"la línea %d, «# 12345678901234567890123456789012345678», empieza por #. Los comentarios empiezan por punto y coma (;)." % tope)
	t = p.replace("tope = 200.0\n", "# 123456789012345678901234567890123456789\ntope = 200.0\n")
	_error_exacto("una línea de 41 caracteres sale recortada", "cita_41", t,
		"la línea %d, «# 12345678901234567890123456789012345678…», empieza por #. Los comentarios empiezan por punto y coma (;)." % tope)
	var larga := "#" + COMENTARIO_LARGO.substr(1)
	t = p.replace("subida = 1.5\n", larga + "\nsubida = 1.5\n")
	_error_exacto("el comentario de subida con # en vez de ;", "larga", t,
		"la línea %d, «# Por cuánto se multiplica el precio en …», empieza por #. Los comentarios empiezan por punto y coma (;)." % _linea_de(t, larga))
	_error_cabe("el comentario de subida con # en vez de ;", "larga", 160)
	t = p.replace("tope = 200.0\n", SIN_PUNTO_Y_COMA + "\ntope = 200.0\n")
	_error_exacto("un comentario largo sin ;", "sin_pyc", t,
		"la línea %d, «Lo más que cabe en la vela, en segundos.…», no se entiende. Cada línea tiene que ser «nombre = valor», un comentario que empieza por «;» o un apartado entre corchetes, como [vela]." % tope)
	# Esta rama ya trae 118 caracteres de explicación: aquí se vigila que la línea
	# no entre entera (con ella, el error medía 290).
	_error_cabe("un comentario largo sin ;", "sin_pyc", 220)
	# Un comentario detrás de un apartado: el apartado ya lleva sus dos corchetes.
	t = p.replace("[vela]\n", "[vela] ; la vela\n")
	_error_exacto("«[vela] ; la vela»", "apartado_comentario", t,
		"la línea %d, «[vela] ; la vela», no se entiende. Detrás del corchete no va nada: deja «[vela]» y pon el comentario en su propia línea, empezando por «;»." % _linea_de(t,
		"[vela] ; la vela"))
	# Números que ConfigFile no entiende: con su línea y cómo se escriben.
	t = p.replace("derrame = 0.5\n", "derrame = .5\n")
	_error_exacto("«derrame = .5»", "punto_delante", t,
		"la línea %d, «derrame = .5», no se entiende. Escríbelo así: derrame = 0.5." % _linea_de(t,
		"derrame = .5"))
	t = p.replace("tope = 200.0\n", "tope = +5\n")
	_error_exacto("«tope = +5»", "mas_delante", t,
		"la línea %d, «tope = +5», no se entiende. Escríbelo así: tope = 5." % tope)
	t = p.replace("vela_db = 0.0\n", "vela_db = -.5\n")
	_error_exacto("«vela_db = -.5»", "menos_punto", t,
		"la línea %d, «vela_db = -.5», no se entiende. Escríbelo así: vela_db = -0.5." % _linea_de(t,
		"vela_db = -.5"))
	t = p.replace("orbita = 1500\n", "orbita = +1500\n")
	_error_exacto("«orbita = +1500» en [pagan]", "pagan_mas", t,
		"la línea %d, «orbita = +1500», no se entiende. Escríbelo así: orbita = 1500." % _linea_de(t,
		"orbita = +1500"))
	# En una línea de sí/no, o en una de número entero cuando el número arreglado
	# lleva decimales («.5» → «0.5»), ese número sería el error siguiente: se dice
	# qué va ahí, con su ejemplo.
	t = p.replace("vela_2d = false\n", "vela_2d = .5\n")
	_error_exacto("«vela_2d = .5» (sí/no)", "si_no_punto", t,
		"la línea %d, «vela_2d = .5», no se entiende. vela_2d tiene que ser true (sí) o false (no). Por ejemplo: vela_2d = false." % _linea_de(t,
		"vela_2d = .5"))
	t = p.replace("orbita = true\n", "orbita = +1\n")
	_error_exacto("«orbita = +1» en [tocan] (sí/no)", "tocan_mas", t,
		"la línea %d, «orbita = +1», no se entiende. orbita tiene que ser true (sí) o false (no). Por ejemplo: orbita = true." % _linea_de(t,
		"orbita = +1"))
	t = p.replace("horas_alba = 4\n", "horas_alba = .5\n")
	_error_exacto("«horas_alba = .5» (número entero)", "entero_punto", t,
		"la línea %d, «horas_alba = .5», no se entiende. horas_alba tiene que ser un número entero (sin decimales). Por ejemplo: horas_alba = 4." % _linea_de(t,
		"horas_alba = .5"))
	# «+3» y «+5» en una línea de número entero SÍ tienen arreglo, y el arreglo es
	# un entero: se propone ese, no el ejemplo. Decirle «tiene que ser un número
	# entero» a quien ya ha escrito uno no le dice que lo que sobra es el «+».
	t = p.replace("pistas_noches = 3\n", "pistas_noches = +3\n")
	_error_exacto("«pistas_noches = +3» (número entero: se propone el 3)", "entero_mas", t,
		"la línea %d, «pistas_noches = +3», no se entiende. Escríbelo así: pistas_noches = 3." % _linea_de(t,
		"pistas_noches = +3"))
	t = p.replace("horas_alba = 4\n", "horas_alba = +5\n")
	_error_exacto("«horas_alba = +5» (número entero: se propone el 5, no el ejemplo)", "entero_mas_alba", t,
		"la línea %d, «horas_alba = +5», no se entiende. Escríbelo así: horas_alba = 5." % _linea_de(t,
		"horas_alba = +5"))
	# Si el número arreglado se sale de lo que admite su línea, proponerlo sería el
	# error siguiente: se dice el ejemplo de la línea.
	t = p.replace("llamada_cada_s = 8.0\n", "llamada_cada_s = .5\n")
	_error_exacto("«llamada_cada_s = .5» (0,5 no vale: 0 o desde 1)", "llamada_punto", t,
		"la línea %d, «llamada_cada_s = .5», no se entiende. Escrito bien sería «llamada_cada_s = 0.5», y tampoco vale ahí. Por ejemplo: llamada_cada_s = 8.0." % _linea_de(t,
		"llamada_cada_s = .5"))
	t = p.replace("agache_db = -8.0\n", "agache_db = +3\n")
	_error_exacto("«agache_db = +3» (no puede pasar de 0)", "agache_mas", t,
		"la línea %d, «agache_db = +3», no se entiende. Escrito bien sería «agache_db = 3», y tampoco vale ahí. Por ejemplo: agache_db = -8.0." % _linea_de(t,
		"agache_db = +3"))
	t = p.replace("horas_alba = 4\n", "horas_alba = +7\n")
	_error_exacto("«horas_alba = +7» (no puede pasar de 6)", "entero_mas_siete", t,
		"la línea %d, «horas_alba = +7», no se entiende. Escrito bien sería «horas_alba = 7», y tampoco vale ahí. Por ejemplo: horas_alba = 4." % _linea_de(t,
		"horas_alba = +7"))
	# En [tocan] (sí/no), una línea mal escrita o sin valor propone un sí/no, no «1.0».
	t = p.replace("orbita = true\n", "orbita = True\n")
	_error_exacto("«orbita = True» en [tocan]", "tocan_mayuscula", t,
		"la línea %d, «orbita = True», no se entiende. Ahí va true o false. Por ejemplo: orbita = true." % _linea_de(t,
		"orbita = True"))
	t = p.replace("orbita = true\n", "orbita =\n")
	_error_exacto("«orbita =» en [tocan]", "tocan_sin_valor", t,
		"la línea %d, «orbita =», no se entiende. Le falta el valor detrás del «=». Por ejemplo: orbita = true." % _linea_de(t,
		"orbita ="))
	# Mayúsculas: un solo error que lo dice (antes, «falta tope» y «TOPE sobra»).
	t = p.replace("tope = 200.0\n", "TOPE = 200.0\n")
	_error_exacto("«TOPE» en mayúsculas", "tope_mayusculas", t,
		"en [vela], la línea «TOPE» va en minúsculas: tope.")
	t = p.replace("[vela]\n", "[VELA]\n")
	_error_exacto("«[VELA]» en mayúsculas", "vela_mayusculas", t,
		"el apartado [VELA] va en minúsculas: [vela].")
	t = p.replace("orbita = true\n", "ORBITA = true\n")
	_error_exacto("«ORBITA» en mayúsculas en [tocan]", "rail_mayusculas", t,
		"en [tocan], la línea «ORBITA» va en minúsculas: orbita.")
	# Una línea antes del primer apartado: con su número y debajo de cuál va.
	t = "tope = 200.0\n" + p.replace("tope = 200.0\n", "")
	_error_exacto("«tope» antes del primer apartado", "antes_de_todo", t,
		"la línea 1, «tope = 200.0», está antes del primer apartado. Ponla debajo del suyo, [vela].")
	t = "orbita = 1500\n" + p
	_error_exacto("un raíl antes del primer apartado", "rail_antes_de_todo", t,
		"la línea 1, «orbita = 1500», está antes del primer apartado. Ponla debajo del suyo ([carga], [pagan] o [tocan]).")

# --- numeros.gd: los ejemplos de los errores y el máximo de horas_alba

const Candelero := preload("res://cripta3d/una_noche/mundo/candelero.gd")

func _casos_ejemplos_y_maximos() -> void:
	# Cada ejemplo de los errores es el valor que trae numeros.cfg (el del repo,
	# no el de --numeros): quien lo copie del cartel no cambia la noche sin saberlo.
	var n := Numeros.new()
	var bien := n.leer(Numeros.RUTA_POR_DEFECTO)
	_comprobar("numeros.cfg del repo se lee (para los ejemplos)", bien, n.error)
	var mal := PackedStringArray()
	for k: String in Numeros.EJEMPLOS:
		var ejemplo: Variant = str_to_var(str(Numeros.EJEMPLOS[k]))
		if typeof(ejemplo) not in [TYPE_INT, TYPE_FLOAT, TYPE_BOOL]:
			mal.append("%s: «%s» no es un número ni true / false" % [k, Numeros.EJEMPLOS[k]])
			continue
		var dicho := Numeros.canonico(ejemplo)
		if "." in k:
			if not n.valores.has(k):
				mal.append("%s: no está en numeros.cfg" % k)
			elif Numeros.canonico(n.valores[k]) != dicho:
				mal.append("%s: el ejemplo dice %s y numeros.cfg trae %s. Si el número nuevo es el que se queda, cambia su ejemplo en EJEMPLOS de numeros.gd." % [
					k, Numeros.EJEMPLOS[k], Numeros.canonico(n.valores[k])])
			continue
		# [carga], [pagan], [tocan]: vale para cualquier raíl; tiene que ser el de alguno.
		var alguno := false
		var tabla := n.tabla(k)
		for r: String in tabla:
			alguno = alguno or Numeros.canonico(tabla[r]) == dicho
		if not alguno:
			mal.append("[%s]: el ejemplo dice %s y ningún raíl de numeros.cfg lo trae (%s). Si los números nuevos son los que se quedan, cambia su ejemplo en EJEMPLOS de numeros.gd (vale el de cualquier raíl)." % [
				k, Numeros.EJEMPLOS[k], tabla])
	for k: String in n.valores:
		var s := k.get_slice(".", 0)
		if Numeros.CERRADAS.has(s) and not Numeros.EJEMPLOS.has(k):
			mal.append("%s: no tiene ejemplo" % k)
	_comprobar("cada ejemplo de los errores (EJEMPLOS) es el valor que trae numeros.cfg",
		mal.is_empty(), "; ".join(mal))
	# horas_alba: hasta las velitas que tiene el candelero, ni una más (con 6 se
	# pisan un poco: lo dicen el error y el comentario de numeros.cfg).
	_comprobar("el máximo de horas_alba son las velitas del candelero: %d de hora y la del alba" % Candelero.MAX_HORAS,
		float(Numeros.MAXIMOS["horas.horas_alba"]) == float(Candelero.MAX_HORAS + 1),
		"MAXIMOS %s · MAX_HORAS %d" % [Numeros.MAXIMOS["horas.horas_alba"], Candelero.MAX_HORAS])
	_admite("horas_alba = 6 (cinco velitas y la del alba)", _variante("alba_6",
		[["horas", "horas_alba", 6]]))

# --- aplicar() con un fichero en el que TODO es distinto

## Cada número distinto del de serie de `noche.gd` / `reglas_noche.gd` y del que
## trae `numeros.cfg`: si `aplicar()` deja de pasar uno, la noche se queda con el
## de serie y aquí se ve. Los sí/no solo pueden ser distintos del de serie
## (`relicario_aparte` es false de serie y true en numeros.cfg; `[tocan] escalinata`
## es false de serie y desde el 11-dic también en numeros.cfg; los seis interruptores
## nuevos de [ayuda], [pantalla] y [sala], y los tres sí/no del sonido de cripta, van
## al REVÉS del valor que trae numeros.cfg).
const TODO_DISTINTO := {
	"vela.inicial": 150.5, "vela.tope": 230.0, "vela.por_drenaje": 5.5,
	"vela.encendido_solo": 25.0, "vela.regalo_hora": 17.0, "vela.baja": 15.0,
	"horas.precio_hora_1": 190.0, "horas.animas_por_hora": 150.0, "horas.subida": 1.7,
	"horas.horas_alba": 3.0, "horas.alba_termina": true,
	"campana.carga_entradas": 1.3, "campana.sonando": 2.5, "campana.derrame": 0.3,
	"carga.altar": 1.5, "carga.orbita": 0.7,
	"pagan.orbita": 1100.0, "pagan.cometa": 900.0, "pagan.estacion": 1300.0,
	"pagan.gusano": 600.0, "pagan.escalinata": 1700.0, "pagan.altar": 250.0,
	"tocan.orbita": false, "tocan.cometa": false, "tocan.estacion": false, "tocan.gusano": false,
	"tocan.escalinata": true, "tocan.altar": true, "tocan.bajada": true,
	"piezas.bumper": 110.0, "piezas.incensario": 60.0, "piezas.sling": 35.0,
	"piezas.diana": 260.0, "piezas.exvoto": 130.0, "piezas.banco": 2600.0,
	"piezas.banco_exvotos": 1300.0, "piezas.torno": 90.0, "piezas.torno_abside": 70.0,
	"piezas.sarcofago": 4500.0, "piezas.relicario": 2200.0, "piezas.relicario_aparte": true,
	"sonido.toque_mediano_s": 12.0, "sonido.toque_grande_s": 26.0, "sonido.campanas_db": -3.0,
	"sonido.esquila_db": 2.0, "sonido.vela_db": -1.5,
	"sonido.cripta": false, "sonido.llamada_cada_s": 5.0, "sonido.llamada_db": -4.0,
	"sonido.llamada_arriba": false, "sonido.latido_en_saque": false, "sonido.ensena_db": 1.5,
	"sonido.agache_db": -5.0,
	"sonido.mesa_cripta": false, "sonido.braseros_afinados": true, "sonido.mesa_db": -2.0,
	"sonido.pala_db": -4.5, "sonido.sala_db": 3.0, "sonido.tope_rafaga": 5.0,
	"sonido.agache_hora": true, "sonido.aire_calla_al_final": true,
	"sonido.primera_bola_suena": true, "sonido.dianas_sueltas": true,
	"sonido.campanada_por_valor": true, "sonido.mejoras": true, "sonido.mejoras_db": -2.5,
	"fin.apagado": 2.0, "fin.espera": 0.8, "fin.cuenta_mejoras": true,
	"ayuda.pistas_noches": 2.0, "ayuda.pistas_campana": true, "ayuda.vela_2d": true,
	"ayuda.espera_portada": 1.5, "ayuda.mejores_de_ahora": true,
	"ayuda.pausa_explica": true, "ayuda.pistas_guia": true, "ayuda.mas_claro": true,
	"pantalla.letrero_campana": true, "pantalla.segundos_vela": true,
	"sala.disco": false, "sala.bocas_arden": false, "sala.campanilla": true,
	"sala.campana_grande": 0.0, "sala.rotulo_campana": true,
	"sala.derrame_visible": true, "sala.subir_vale": 2.0,
	"mejoras.encendidas": true, "mejoras.braseros": false, "mejoras.lapidas": false,
	"mejoras.vela": false, "mejoras.mas_brasero": 150.0, "mejoras.tope_brasero": 1500.0,
	"mejoras.paso_lapida": 0.5, "mejoras.fila_doble": 3.0, "mejoras.vela_fila": 9.0,
	"mejoras.letrero": 2.0, "mejoras.se_nota": true, "mejoras.cuenco": true,
	"mejoras.fuelle": true, "mejoras.pabilo": true, "mejoras.tres_golpes": true,
	"mejoras.fuelle_menos": 0.5, "mejoras.tercera_vale": 2.0,
	"libro.encendido": true, "libro.a_la_vista": 1.0, "libro.dejar_cobra": false,
	"libro.facil_tras": 4.0, "libro.linea": false,
	"libro.despertares": true, "libro.cera_prestada": 7.0, "libro.despierta_campana": 2.0,
	"libro.despierta_anima": 6.0, "libro.despierta_doble": 13.0, "libro.despierta_regalo": 26.0,
}

## Lo que tiene la noche de serie (sin aplicar), con las mismas claves que el
## fichero; lo que no está en una tabla de serie vale como «no está»: carga 1, no
## paga, no toca.
func _de_serie(r: ReglasNoche, k: String) -> Variant:
	var s := k.get_slice(".", 0)
	var c := k.get_slice(".", 1)
	match s:
		"carga":
			return float(r.carga_x.get(c, 1.0))
		"pagan":
			return float(r.pagan.get(c, 0.0))
		"tocan":
			return bool(r.tocan.get(c, false))
		"piezas":
			return r.relicario_aparte if c == "relicario_aparte" else float(r.valor.get(c, -1.0))
	var de_serie := {"vela.inicial": r.vela_inicial, "vela.tope": r.vela_tope,
		"vela.por_drenaje": r.vela_por_drenaje, "vela.encendido_solo": r.encendido_solo,
		"vela.regalo_hora": r.regalo_hora, "horas.precio_hora_1": r.precio_hora_1,
		"horas.animas_por_hora": r.animas_por_hora, "horas.subida": r.subida_precio,
		"horas.horas_alba": float(r.horas_alba), "horas.alba_termina": r.alba_termina,
		"campana.carga_entradas": r.carga_entradas, "campana.sonando": r.sonando_tiempo,
		"campana.derrame": r.derrame}
	return de_serie.get(k, null)

func _casos_todo_distinto() -> void:
	# Que de verdad sea todo distinto: de serie y de numeros.cfg.
	var serie: ReglasNoche = ReglasNoche.new()
	var cfg := Numeros.new()
	cfg.leer(Numeros.RUTA_POR_DEFECTO)
	var iguales := PackedStringArray()
	for k: String in TODO_DISTINTO:
		var v: Variant = TODO_DISTINTO[k]
		var de_serie: Variant = _de_serie(serie, k)
		if de_serie != null and str(de_serie) == str(v):
			iguales.append("%s = %s, como de serie" % [k, v])
		if typeof(v) != TYPE_BOOL and cfg.valores.has(k) and float(cfg.valores[k]) == float(v):
			iguales.append("%s = %s, como en numeros.cfg" % [k, v])
	for k: String in PARTIDA:
		if not TODO_DISTINTO.has(k):
			iguales.append("%s: falta en el fichero «todo distinto»" % k)
	_comprobar("el fichero «todo distinto» no repite ningún valor de serie ni de numeros.cfg",
		iguales.is_empty(), "; ".join(iguales))
	var ruta := _escribir("todo_distinto", _texto_de(TODO_DISTINTO,
		"; TODO DISTINTO: cada número distinto del de serie y del de numeros.cfg (sonda_reglas.gd).\n"))
	var n := Numeros.new()
	_comprobar("el fichero «todo distinto» se lee", n.leer(ruta), n.error)
	var r: ReglasNoche = ReglasNoche.new()
	r.ruta_misiones = _escribir("b5a_misiones", MISIONES_DE_PRUEBA)
	r.aplicar(n)
	# Campo a campo, contra los números escritos arriba (no contra lo leído).
	var mal := PackedStringArray()
	var campos := {"vela.inicial": r.vela_inicial, "vela.tope": r.vela_tope,
		"vela.por_drenaje": r.vela_por_drenaje, "vela.encendido_solo": r.encendido_solo,
		"vela.regalo_hora": r.regalo_hora, "horas.precio_hora_1": r.precio_hora_1,
		"horas.animas_por_hora": r.animas_por_hora, "horas.subida": r.subida_precio,
		"horas.horas_alba": float(r.horas_alba), "horas.alba_termina": r.alba_termina,
		"campana.carga_entradas": r.carga_entradas, "campana.sonando": r.sonando_tiempo,
		"campana.derrame": r.derrame, "piezas.relicario_aparte": r.relicario_aparte}
	for k: String in campos:
		if str(campos[k]) != str(TODO_DISTINTO[k]):
			mal.append("%s = %s (el fichero dice %s)" % [k, campos[k], TODO_DISTINTO[k]])
	var tablas := {"carga": r.carga_x, "pagan": r.pagan, "tocan": r.tocan}
	for s: String in tablas:
		var quiere := {}
		for k: String in TODO_DISTINTO:
			if k.get_slice(".", 0) == s:
				quiere[k.get_slice(".", 1)] = TODO_DISTINTO[k]
		if tablas[s] != quiere:
			mal.append("[%s] = %s (el fichero dice %s)" % [s, tablas[s], quiere])
	var piezas := {}
	for k: String in TODO_DISTINTO:
		if k.begins_with("piezas.") and k != "piezas.relicario_aparte":
			piezas[k.get_slice(".", 1)] = TODO_DISTINTO[k]
	if r.valor != piezas:
		mal.append("[piezas] = %s (el fichero dice %s)" % [r.valor, piezas])
	var otros := {}
	for k: String in TODO_DISTINTO:
		if k.get_slice(".", 0) in ["sonido", "fin", "ayuda", "pantalla", "sala", "mejoras", "libro"] or k == "vela.baja":
			otros[k] = TODO_DISTINTO[k]
	if r._otros != otros:
		mal.append("lo que no son reglas = %s (el fichero dice %s)" % [r._otros, otros])
	if r.tope_horas_toque != 100:
		mal.append("tope de horas por toque = %d" % r.tope_horas_toque)
	# (18-dic) Las mejoras: encendidas, y cada número en su sitio.
	if r.mejoras == null:
		mal.append("[mejoras] encendidas = true y no hay mejoras")
	else:
		var m = r.mejoras
		var mm := {"mejoras.braseros": m.ofrecer["braseros"], "mejoras.lapidas": m.ofrecer["lapidas"],
			"mejoras.vela": m.ofrecer["vela"], "mejoras.mas_brasero": m.mas_brasero,
			"mejoras.tope_brasero": m.tope_brasero, "mejoras.paso_lapida": m.paso_lapida,
			"mejoras.fila_doble": m.fila_doble, "mejoras.vela_fila": m.vela_fila,
			"mejoras.fuelle_menos": m.fuelle_menos, "mejoras.tercera_vale": m.tercera_vale,
			"mejoras.cuenco": m.ofrecer["cuenco"], "mejoras.fuelle": m.ofrecer["fuelle"],
			"mejoras.pabilo": m.ofrecer["pabilo"], "mejoras.tres_golpes": m.ofrecer["tres_golpes"]}
		for k: String in mm:
			if str(mm[k]) != str(TODO_DISTINTO[k]):
				mal.append("%s = %s (el fichero dice %s)" % [k, mm[k], TODO_DISTINTO[k]])
	# (22-dic) El libro: encendido, y sus tres números en su sitio (`linea` es de la escena).
	if r.libro == null:
		mal.append("[libro] encendido = true y no hay libro: %s" % r.libro_error)
	elif [float(r.libro.cuantas_a_la_vista), r.libro.dejar_cobra, float(r.libro.facil_tras)] != [
			TODO_DISTINTO["libro.a_la_vista"], TODO_DISTINTO["libro.dejar_cobra"], TODO_DISTINTO["libro.facil_tras"]]:
		mal.append("[libro] = %s · %s · %s" % [r.libro.cuantas_a_la_vista, r.libro.dejar_cobra, r.libro.facil_tras])
	# (23-dic) Lo que despierta la cera: el interruptor, la prestada y los cuatro umbrales.
	var cera := {"libro.despertares": r.con_despertares, "libro.cera_prestada": float(r.cera_prestada),
		"libro.despierta_campana": float(r.umbral["campana"]), "libro.despierta_anima": float(r.umbral["anima"]),
		"libro.despierta_doble": float(r.umbral["doble"]), "libro.despierta_regalo": float(r.umbral["regalo"])}
	for k: String in cera:
		if str(cera[k]) != str(TODO_DISTINTO[k]):
			mal.append("%s = %s (el fichero dice %s)" % [k, cera[k], TODO_DISTINTO[k]])
	if r.subir_vale != TODO_DISTINTO["sala.subir_vale"]:
		mal.append("sala.subir_vale = %s (el fichero dice %s)" % [r.subir_vale, TODO_DISTINTO["sala.subir_vale"]])
	_comprobar("«todo distinto»: aplicar() deja en la noche CADA número del fichero",
		mal.is_empty(), "; ".join(mal))
	r.reiniciar()
	_comprobar("«todo distinto»: al empezar, vela 150.5 y la hora a 190",
		r.vela == 150.5 and r.precio == 190.0, "vela %s precio %s" % [r.vela, r.precio])

# --- un toque de cuenta exacta que cruza dos horas

## Hecho a mano, sin el código que se prueba. Hora 1 a 10 de repique por segundo,
## 60 s por hora, subida 1.5, regalo 7, vela 100 (tope de sobra), la campana
## suena 0 s y la GALERÍA y el TOBOGÁN no pagan (así el repique es solo el que se
## pone). Sin avanzar el reloj, la vela no arde.
##   1.º toque, 300: 300 / 10 = 30 s de ánimas de la hora 1. Vela 130.
##   2.º toque, 1762.5: faltan 30 s de la hora 1 (300) → cumple la 1 (+30, +7 de
##       regalo); la hora 2 entera, 60 s a 15 (900) → cumple la 2 (+60, +7); y
##       sobran 562.5 a 22.5 = 25 s de ánimas de la hora 3.
##       El toque da 30 + 7 + 60 + 7 + 25 = 129 s. Vela 259. La hora 3 cuesta 22.5.
func _casos_cuenta_exacta() -> void:
	var r := _reglas(_variante("cuenta_exacta", [["vela", "inicial", 100.0],
		["vela", "tope", 3600.0], ["horas", "precio_hora_1", 10.0], ["horas", "animas_por_hora", 60.0],
		["horas", "subida", 1.5], ["vela", "regalo_hora", 7.0], ["campana", "sonando", 0.0],
		["pagan", "orbita", 0.0], ["pagan", "cometa", 0.0]]))
	var horas: Array = []
	r.hora_cumplida.connect(func(x: int) -> void: horas.append(x))
	r.repique = 300.0
	var s1 := _tocar(r)
	_comprobar("cuenta exacta, 1.er toque de 300: 30 s, vela 130, 30 ánimas, ninguna hora, la hora 1 a 10",
		s1 == 30.0 and r.vela == 130.0 and r.animas == 30.0 and r.horas_cumplidas == 0
		and r.precio == 10.0, "da %s vela %s ánimas %s horas %d precio %s" % [s1, r.vela, r.animas,
		r.horas_cumplidas, r.precio])
	r.repique = 1762.5
	var s2 := _tocar(r)
	_comprobar("cuenta exacta, 2.º toque de 1762.5: 129 s (con 7 + 7 de regalo), vela 259, horas 1 y 2 cumplidas, sobran 25 ánimas, la hora 3 a 22.5",
		s2 == 129.0 and r.vela == 259.0 and r.horas_cumplidas == 2 and r.hora == 3
		and horas == [1, 2] and r.animas == 25.0 and r.precio == 22.5 and r.repique == 0.0,
		"da %s vela %s horas %d (señales %s) hora %d ánimas %s precio %s repique %s" % [s2, r.vela,
		r.horas_cumplidas, horas, r.hora, r.animas, r.precio, r.repique])

# --- numeros.gd: la huella

## Sin comentarios, sin espacios, con las secciones y las claves del revés.
func _del_reves(texto: String) -> String:
	var bloques: Array = []
	for l in texto.split("\n"):
		var t := l.strip_edges()
		if t == "" or t.begins_with(";") or t.begins_with("#"):
			continue
		if t.begins_with("[") or bloques.is_empty():
			bloques.append([t, []] if t.begins_with("[") else ["", [t.replace(" ", "")]])
			continue
		(bloques[bloques.size() - 1][1] as Array).append(t.replace(" ", ""))
	bloques.reverse()
	var salida := PackedStringArray()
	for b: Array in bloques:
		if str(b[0]) != "":
			salida.append(str(b[0]))
		var claves: Array = b[1]
		claves.reverse()
		for c: String in claves:
			salida.append(c)
	return "\n".join(salida) + "\n"

func _huella(ruta: String) -> String:
	var n := Numeros.new()
	if not n.leer(ruta):
		return "ERROR: " + n.error
	return n.huella()

## Las líneas «clave = valor» del texto: [clave, valor], con la línea limpia.
const FORMA_CLAVE := "^([A-Za-z0-9_]+)\\s*=\\s*(.*?)\\s*$"
const FORMA_ENTERO := "^[-+]?[0-9]+$"
const FORMA_PUNTO_CERO := "^([-+]?[0-9]+)\\.0+$"

## Cada línea «clave = valor» pasada por `cambio(clave, valor) -> String` (la
## línea nueva, o "" para dejarla); el resto, tal cual. Devuelve el texto nuevo.
func _cambiar_lineas(texto: String, cambio: Callable) -> String:
	var forma := RegEx.create_from_string(FORMA_CLAVE)
	var salida := PackedStringArray()
	for l in texto.split("\n"):
		var t := l.strip_edges()
		var m := forma.search(t)
		if m == null or t.begins_with(";") or t.begins_with("#"):
			salida.append(t)
			continue
		var nueva: String = cambio.call(m.get_string(1), m.get_string(2))
		salida.append(nueva if nueva != "" else t)
	return "\n".join(salida)

## Un valor cambiado: [vela] inicial, un segundo más (vale lo que valga).
func _otro_valor(texto: String) -> String:
	var hecho := [false]
	return _cambiar_lineas(texto, func(k: String, v: String) -> String:
		if hecho[0] or k != "inicial" or not v.is_valid_float():
			return ""
		hecho[0] = true
		return "%s = %s" % [k, var_to_str(v.to_float() + 1.0)])

## Un sí/no dado la vuelta: el primero que haya.
func _otro_si_no(texto: String) -> String:
	var hecho := [false]
	return _cambiar_lineas(texto, func(k: String, v: String) -> String:
		if hecho[0] or (v != "true" and v != "false"):
			return ""
		hecho[0] = true
		return "%s = %s" % [k, "false" if v == "true" else "true"])

## Un comentario arriba y otro debajo de cada sección.
func _con_comentarios(texto: String) -> String:
	var salida := PackedStringArray(["; un comentario nuevo arriba"])
	for l in texto.split("\n"):
		salida.append(l)
		var t := l.strip_edges()
		if t.begins_with("[") and t.ends_with("]"):
			salida.append("; y otro aquí")
	return "\n".join(salida)

## Espacios cambiados: una línea sin ninguno, la siguiente con muchos, y las
## líneas en blanco, dobles.
func _con_espacios(texto: String) -> String:
	var par := [false]
	var t := _cambiar_lineas(texto, func(k: String, v: String) -> String:
		par[0] = not par[0]
		return ("%s=%s" % [k, v]) if par[0] else ("%s     =     %s   " % [k, v]))
	return t.replace("\n\n", "\n\n\n")

## Los enteros escritos con «.0» y los «N.0» escritos sin él.
func _cuatro_y_cuatro_cero(texto: String) -> String:
	var entero := RegEx.create_from_string(FORMA_ENTERO)
	var punto_cero := RegEx.create_from_string(FORMA_PUNTO_CERO)
	return _cambiar_lineas(texto, func(k: String, v: String) -> String:
		if entero.search(v) != null:
			return "%s = %s.0" % [k, v]
		var m := punto_cero.search(v)
		if m != null:
			return "%s = %s" % [k, m.get_string(1)]
		return "")

## La huella de `ruta` con cambios que no son de valor (comentarios, espacios,
## orden, «4 / 4.0», guardado por ConfigFile, marca UTF-8) y con cambios que sí.
## No depende de qué números traiga el fichero: cada cambio se hace sobre lo que
## haya, y se comprueba que de verdad ha cambiado el texto.
func _casos_huella(ruta: String, prefijo: String, cual: String) -> void:
	var texto := FileAccess.get_file_as_string(ruta).trim_prefix(char(0xFEFF))
	var h0 := _huella(ruta)
	_comprobar("%s: la huella es la misma leída dos veces" % cual,
		not h0.begins_with("ERROR") and h0 == _huella(ruta), h0)
	var valor := _otro_valor(texto)
	var si_no := _otro_si_no(texto)
	var coment := _con_comentarios(texto)
	var espacios := _con_espacios(texto)
	var reves := _del_reves(texto)
	var cuatro := _cuatro_y_cuatro_cero(texto)
	var iguales := PackedStringArray()
	var cambios := {"un valor": valor, "un sí/no": si_no, "comentarios": coment,
		"espacios": espacios, "orden": reves, "4 / 4.0": cuatro}
	for c: String in cambios:
		if str(cambios[c]).strip_edges() == texto.strip_edges():
			iguales.append(c)
	_comprobar("%s: cada cambio de la huella cambia de verdad el texto" % cual, iguales.is_empty(),
		"no cambian: %s" % iguales)
	var h_valor := _huella(_escribir(prefijo + "_valor", valor))
	_comprobar("%s: la huella CAMBIA al cambiar un valor" % cual,
		h_valor != h0 and not h_valor.begins_with("ERROR"), "%s / %s" % [h0, h_valor])
	var h_si_no := _huella(_escribir(prefijo + "_si_no", si_no))
	_comprobar("%s: la huella CAMBIA al cambiar un sí/no" % cual,
		h_si_no != h0 and not h_si_no.begins_with("ERROR"), "%s / %s" % [h0, h_si_no])
	var h_coment := _huella(_escribir(prefijo + "_comentario", coment))
	_comprobar("%s: la huella NO cambia al añadir un comentario" % cual, h_coment == h0,
		"%s / %s" % [h0, h_coment])
	var h_esp := _huella(_escribir(prefijo + "_espacios", espacios))
	_comprobar("%s: la huella NO cambia al cambiar espacios" % cual, h_esp == h0,
		"%s / %s" % [h0, h_esp])
	var h_orden := _huella(_escribir(prefijo + "_orden", reves))
	_comprobar("%s: la huella NO cambia al cambiar el orden (y sin comentarios)" % cual,
		h_orden == h0, "%s / %s" % [h0, h_orden])
	var h_cuatro := _huella(_escribir(prefijo + "_cuatro", cuatro))
	_comprobar("%s: la huella NO cambia entre 4 y 4.0" % cual, h_cuatro == h0,
		"%s / %s" % [h0, h_cuatro])
	var cfg := ConfigFile.new()
	cfg.parse(texto)
	var ruta_guardada := CARPETA + "/" + prefijo + "_guardado.cfg"
	cfg.save(ruta_guardada)
	var h_guardado := _huella(ruta_guardada)
	_comprobar("%s: la huella NO cambia guardado por ConfigFile (otro formato)" % cual,
		h_guardado == h0, "%s / %s" % [h0, h_guardado])
	var bom := Numeros.new()
	_comprobar("%s: guardado con la marca UTF-8 del Bloc de notas se lee, con la misma huella" % cual,
		bom.leer(_escribir(prefijo + "_bom", char(0xFEFF) + texto)) and bom.huella() == h0, bom.error)

# --- (18-dic) LAS MEJORAS: con el interruptor apagado, nada; encendido, sus reglas

const BRASERO := Vector2(160.0, 742.0)
const INCENSARIO := Vector2(200.0, 262.0)

## Un golpe como lo da quien llama con las mejoras: la pieza y el banco.
func _golpe_m(r: ReglasNoche, tipo: String, dato: Variant, donde: Vector2 = Vector2.INF) -> float:
	r.pieza = ReglasNoche.clave_de(tipo, dato, donde)
	r.banco_golpe = ReglasNoche.banco_de(tipo, dato)
	var suma := r.golpe(tipo)
	r.pieza = ""
	r.banco_golpe = -1
	return suma

## Unas reglas con los números de partida y las mejoras encendidas (más `cambios`).
func _con_mejoras(nombre: String, cambios: Array = []) -> ReglasNoche:
	var c: Array = [["mejoras", "encendidas", true]]
	c.append_array(cambios)
	return _reglas(_variante(nombre, c))

## Las mejoras de `r` en una línea, para los detalles.
func _estado_m(r: ReglasNoche) -> String:
	var m = r.mejoras
	if m == null:
		return "sin mejoras"
	return "encendidos %s · cogidas %s · ofertas %d · en cola %d · racha %d · tumbadas %s · velas %d" % [
		str(m.encendidos), str(m.cogidas), m.ofertas_hechas, m.ofertas_en_cola, m.racha_braseros,
		str(m.tumbadas), m.velas_dadas]

## Unas reglas con la primera oferta ya abierta (armada por la GALERÍA, tocada por el TOBOGÁN).
func _con_oferta(nombre: String, cambios: Array = []) -> ReglasNoche:
	var r := _con_mejoras(nombre, cambios)
	_tocar(r)
	return r

func _casos_mejoras() -> void:
	_casos_mejoras_apagadas()
	_casos_referencia_congelada()
	# --- 2. La primera oferta llega con el primer toque, y no antes.
	var r := _con_mejoras("mej_primera")
	var antes := r.mejoras.encendidos.duplicate()
	_armar(r)
	var armada := r.mejoras.encendidos.duplicate()
	var ofertas: Array = []
	r.mejoras.oferta_abierta.connect(func(x: int) -> void: ofertas.append(x))
	r.completa_rail("cometa")
	_comprobar("(mejoras) la primera oferta se abre con el primer toque, y no antes: tres sitios (coro, catacumba, lápidas)",
		antes.is_empty() and armada.is_empty() and r.toques == 1 and ofertas == [1]
		and r.mejoras.encendidos == {"coro": "braseros", "catacumba": "vela", "lapidas": "lapidas"},
		"antes %s · armada %s · señales %s · %s" % [antes, armada, ofertas, _estado_m(r)])
	# --- 3. El raíl que da el toque (el CORO) no coge la oferta que abre.
	r = _con_mejoras("mej_toca_coro")
	_armar(r)
	r.completa_rail("estacion")
	_comprobar("(mejoras) el CORO que da el primer toque abre la oferta y NO la coge",
		r.toques == 1 and r.mejoras.encendidos.size() == 3 and r.mejoras.cogidas.is_empty(), _estado_m(r))
	# --- 4. Coger: el CORO, la CATACUMBA, la fila de LÁPIDAS; los ESCUDOS no.
	for caso: Array in [["estacion", "braseros", "coro"], ["gusano", "vela", "catacumba"]]:
		r = _con_oferta("mej_coger_" + str(caso[0]))
		var cogidas: Array = []
		r.mejoras.mejora_cogida.connect(func(m: String, sitio: String) -> void: cogidas.append([m, sitio]))
		r.completa_rail(str(caso[0]))
		_comprobar("(mejoras) completar %s con la oferta abierta coge la de %s y apaga los otros dos sitios" % [caso[0], caso[1]],
			r.mejoras.cogidas == [str(caso[1])] and r.mejoras.encendidos.is_empty()
			and cogidas == [[str(caso[1]), str(caso[2])]] and r.mejoras.tiene(str(caso[1])),
			"señales %s · %s" % [cogidas, _estado_m(r)])
	r = _con_oferta("mej_coger_banco")
	var cog_b: Array = []
	r.mejoras.mejora_cogida.connect(func(m: String, sitio: String) -> void: cog_b.append([m, sitio]))
	for i in 3:
		_golpe_m(r, "diana", 1, Vector2(345.0, 800.0))
	_golpe_m(r, "banco", 1)
	var tras_escudos: Array = r.mejoras.cogidas.duplicate()
	for i in 3:
		_golpe_m(r, "diana", 2, Vector2(200.0, 300.0))
	_golpe_m(r, "banco", 2)
	var tras_exvotos: Array = r.mejoras.cogidas.duplicate()
	_golpe_m(r, "diana", 0, Vector2(150.0, 830.0))
	_golpe_m(r, "diana", 0, Vector2(160.0, 832.0))
	_golpe_m(r, "diana", 0, Vector2(170.0, 834.0))
	var pagada := _golpe_m(r, "banco", 0)
	_comprobar("(mejoras) la fila de ESCUDOS y la de EXVOTOS no cogen; la de LÁPIDAS coge la de las lápidas (y se paga como siempre, 2.500)",
		tras_escudos.is_empty() and tras_exvotos.is_empty() and r.mejoras.cogidas == ["lapidas"]
		and cog_b == [["lapidas", "lapidas"]] and r.mejoras.encendidos.is_empty() and pagada == 2500.0,
		"tras escudos %s · tras exvotos %s · señales %s · la fila pagó %s · %s" % [tras_escudos, tras_exvotos, cog_b, pagada, _estado_m(r)])
	# Una fila a medias cuando se abre la oferta: faltan menos.
	r = _con_mejoras("mej_medias")
	_golpe_m(r, "diana", 0, BRASERO)
	_golpe_m(r, "diana", 0, BRASERO)
	_tocar(r)
	_golpe_m(r, "diana", 0, BRASERO)
	_golpe_m(r, "banco", 0)
	_comprobar("(mejoras) la fila de lápidas empezada antes de la oferta cuenta: con una lápida más se coge",
		r.mejoras.cogidas == ["lapidas"], _estado_m(r))
	# --- 5. Con la campana armada, el raíl que coge también toca.
	r = _con_oferta("mej_armada")
	_armar(r)
	var t0 := r.toques
	r.completa_rail("estacion")
	_comprobar("(mejoras) con la campana armada, el CORO coge la mejora Y toca la campana",
		r.mejoras.cogidas == ["braseros"] and r.toques == t0 + 1 and not r.armada,
		"toques %d → %d · armada %s · %s" % [t0, r.toques, r.armada, _estado_m(r)])
	# --- 6. Una hora con la oferta abierta espera en cola; 3, 2, 1 y ninguna más.
	r = _con_oferta("mej_cola")
	var vistas: Array = []
	r.mejoras.oferta_abierta.connect(func(x: int) -> void: vistas.append([x, r.mejoras.encendidos.size()]))
	r.repique = 40000.0
	var h0 := r.horas_cumplidas
	_tocar(r)
	var cola_1 := "horas %d→%d · %s" % [h0, r.horas_cumplidas, _estado_m(r)]
	var bien_1 := r.horas_cumplidas == h0 + 1 and r.mejoras.ofertas_hechas == 1 \
		and r.mejoras.ofertas_en_cola == 1 and r.mejoras.encendidos.size() == 3
	r.completa_rail("estacion")
	var bien_2: bool = r.mejoras.ofertas_hechas == 2 and r.mejoras.ofertas_en_cola == 0 \
		and r.mejoras.encendidos == {"catacumba": "vela", "lapidas": "lapidas"}
	var cola_2 := _estado_m(r)
	r.completa_rail("gusano")
	var bien_3: bool = r.mejoras.encendidos.is_empty() and r.mejoras.cogidas == ["braseros", "vela"]
	r.repique = 1000000.0
	_tocar(r)
	var bien_4: bool = r.mejoras.ofertas_hechas == 3 and r.mejoras.encendidos == {"lapidas": "lapidas"}
	var cola_4 := _estado_m(r)
	for i in 3:
		_golpe_m(r, "diana", 0, BRASERO)
	_golpe_m(r, "banco", 0)
	r.repique = 10000000.0
	_tocar(r)
	var bien_5: bool = r.mejoras.cogidas == ["braseros", "vela", "lapidas"] and r.mejoras.ofertas_hechas == 3 \
		and r.mejoras.encendidos.is_empty() and r.mejoras.ofertas_en_cola == 0
	_comprobar("(mejoras) una hora con oferta abierta espera en cola y se abre al coger; ofertas de 3, 2 y 1 sitios, y después ninguna",
		bien_1 and bien_2 and bien_3 and bien_4 and bien_5 and vistas == [[2, 2], [3, 1]],
		"1 %s [%s] · 2 %s [%s] · 3 %s · 4 %s [%s] · 5 %s [%s] · señales %s" % [bien_1, cola_1, bien_2, cola_2, bien_3,
		bien_4, cola_4, bien_5, _estado_m(r), vistas])
	r = _con_mejoras("mej_dos_horas")
	r.repique = 90000.0
	_tocar(r)
	_comprobar("(mejoras) un primer toque que cumple dos horas abre una oferta y deja dos en cola",
		r.horas_cumplidas == 2 and r.mejoras.ofertas_hechas == 1 and r.mejoras.ofertas_en_cola == 2,
		"horas %d · %s" % [r.horas_cumplidas, _estado_m(r)])
	# --- 7. Bola perdida: la oferta espera; la cuenta de braseros, a cero.
	r = _con_oferta("mej_drena")
	_golpe_m(r, "bumper", "", BRASERO)
	_golpe_m(r, "bumper", "", BRASERO)
	var racha := r.mejoras.racha_braseros
	r.drena()
	_comprobar("(mejoras) perder la bola: la oferta sigue encendida y los braseros seguidos vuelven a cero",
		racha == 2 and r.mejoras.encendidos.size() == 3 and r.mejoras.racha_braseros == 0, "racha antes %d · %s" % [racha, _estado_m(r)])
	# --- 8. Los braseros: 100, 200, … hasta 1.000; la pala corta; el incensario ni cuenta ni corta.
	r = _con_oferta("mej_braseros")
	r.completa_rail("estacion")
	r.toca_pala()
	var pagos: Array = []
	for i in 12:
		pagos.append(_golpe_m(r, "bumper", "", BRASERO))
	r.toca_pala()
	pagos.append(_golpe_m(r, "bumper", "", BRASERO))
	pagos.append(_golpe_m(r, "bumper", "", INCENSARIO))
	pagos.append(_golpe_m(r, "bumper", "", BRASERO))
	var quiere := [100.0, 200.0, 300.0, 400.0, 500.0, 600.0, 700.0, 800.0, 900.0, 1000.0, 1000.0, 1000.0,
		100.0, 50.0, 200.0]
	_comprobar("(mejoras) con la de los braseros: 100, 200 … 1.000 y tope; la pala vuelve a 100; el incensario paga 50 y no corta",
		pagos == quiere, "paga %s (quiere %s)" % [pagos, quiere])
	r = _con_oferta("mej_sin_braseros")
	var sin: Array = []
	for i in 3:
		sin.append(_golpe_m(r, "bumper", "", BRASERO))
	_comprobar("(mejoras) sin la de los braseros, cada brasero paga 100", sin == [100.0, 100.0, 100.0], str(sin))
	# --- 9. Las lápidas: 250, 500, 750 y la fila ×2.
	r = _con_oferta("mej_lapidas")
	for i in 3:
		_golpe_m(r, "diana", 0, BRASERO)
	_golpe_m(r, "banco", 0)
	var lap: Array = []
	for i in 3:
		lap.append(_golpe_m(r, "diana", 0, BRASERO))
	lap.append(_golpe_m(r, "banco", 0))
	for i in 3:
		lap.append(_golpe_m(r, "diana", 1, BRASERO))
	lap.append(_golpe_m(r, "banco", 1))
	var quiere_l := [250.0, 500.0, 750.0, 5000.0, 250.0, 250.0, 250.0, 2500.0]
	_comprobar("(mejoras) con la de las lápidas: 250, 500, 750 y la fila 5.000; los escudos, como siempre",
		lap == quiere_l, "paga %s (quiere %s)" % [lap, quiere_l])
	r = _con_oferta("mej_sin_lapidas")
	var lap_sin: Array = []
	for i in 3:
		lap_sin.append(_golpe_m(r, "diana", 0, BRASERO))
	lap_sin.append(_golpe_m(r, "banco", 0))
	_comprobar("(mejoras) sin la de las lápidas (la fila que la coge), 250, 250, 250 y 2.500",
		lap_sin == [250.0, 250.0, 250.0, 2500.0], str(lap_sin))
	# --- 10. La vela: cada fila de lápidas o de escudos da 12 s, hasta el tope; no cuenta para la hora.
	r = _con_oferta("mej_vela")
	r.completa_rail("gusano")
	var golpes_vela: Array = []
	r.vela_golpe.connect(func(c: float) -> void: golpes_vela.append(c))
	r.vela = 100.0
	var animas0 := r.animas
	var horas0 := r.horas_cumplidas
	_golpe_m(r, "banco", 0)
	var v1 := r.vela
	_golpe_m(r, "banco", 1)
	var v2 := r.vela
	_golpe_m(r, "banco", 2)
	var v3 := r.vela
	r.vela = 195.0
	_golpe_m(r, "banco", 0)
	var v4 := r.vela
	_comprobar("(mejoras) con la de la vela: fila de lápidas +12 s, de escudos +12 s, de exvotos nada; a 195 con tope 200, +5; las ánimas y las horas no se mueven",
		v1 == 112.0 and v2 == 124.0 and v3 == 124.0 and v4 == 200.0 and golpes_vela == [12.0, 12.0, 5.0]
		and r.animas == animas0 and r.horas_cumplidas == horas0 and r.mejoras.velas_dadas == 3,
		"vela %s %s %s %s · golpes %s · ánimas %s→%s · %s" % [v1, v2, v3, v4, golpes_vela, animas0, r.animas, _estado_m(r)])
	r.apagar_ya()
	golpes_vela.clear()
	_golpe_m(r, "banco", 0)
	_comprobar("(mejoras) con la vela apagada (noche terminada), la fila no da vela", golpes_vela.is_empty() and r.vela == 0.0,
		"golpes %s vela %s" % [golpes_vela, r.vela])
	r = _con_oferta("mej_sin_vela")
	r.vela = 100.0
	_golpe_m(r, "banco", 1)
	_comprobar("(mejoras) sin la de la vela, una fila no da vela", r.vela == 100.0, "vela %s" % r.vela)
	# La de la lápidas no vale en la fila que la da; la de la vela tampoco (no hay fila que la dé).
	# --- Las líneas de quitar una mejora de las ofertas.
	r = _con_oferta("mej_sin_coro", [["mejoras", "braseros", false]])
	_comprobar("(mejoras) con braseros = false, la primera oferta es de dos sitios (sin el CORO)",
		r.mejoras.encendidos == {"catacumba": "vela", "lapidas": "lapidas"}, _estado_m(r))
	r = _con_oferta("mej_ninguna", [["mejoras", "braseros", false], ["mejoras", "lapidas", false], ["mejoras", "vela", false]])
	_comprobar("(mejoras) con las tres quitadas, no se abre ninguna oferta",
		r.mejoras.encendidos.is_empty() and r.mejoras.ofertas_hechas == 0, _estado_m(r))
	# --- Reutiliza la instancia al aplicar otra vez (la escena sigue conectada).
	var n_on := Numeros.new()
	n_on.leer(_variante("mej_reuso", [["mejoras", "encendidas", true]]))
	var x: ReglasNoche = ReglasNoche.new()
	x.aplicar(n_on)
	var primera = x.mejoras
	x.aplicar(n_on)
	var n_off := Numeros.new()
	n_off.leer(_partida)
	var y: ReglasNoche = ReglasNoche.new()
	y.aplicar(n_on)
	y.aplicar(n_off)
	_comprobar("(mejoras) aplicar otra vez reutiliza las mismas mejoras; con encendidas = false, null",
		primera != null and x.mejoras == primera and y.mejoras == null, "")
	# --- 11. Errores de escritura de las líneas nuevas.
	var texto := FileAccess.get_file_as_string(_partida)
	_error_es("(mejoras) vela_fila escrito «.5»", _escribir("mej_punto",
		texto.replace("vela_fila = 12.0\n", "vela_fila = .5\n")), ["vela_fila"])
	_error_es("(mejoras) true donde va un número (mas_brasero)", _variante("mej_true",
		[["mejoras", "mas_brasero", true]]), ["mas_brasero"])
	_error_es("(mejoras) un número donde va true o false (encendidas)", _variante("mej_uno",
		[["mejoras", "encendidas", 1]]), ["encendidas", "true (sí) o false (no)"])
	_error_es("(mejoras) falta la línea encendidas", _variante("mej_falta",
		[["mejoras", "encendidas", null]]), ["falta la línea «encendidas» en [mejoras]"])
	_error_es("(mejoras) mas_brasero por encima de 1000", _variante("mej_mas",
		[["mejoras", "mas_brasero", 1001.0]]), ["mas_brasero"])
	_error_es("(mejoras) tope_brasero por debajo de 100", _variante("mej_tope",
		[["mejoras", "tope_brasero", 99.0]]), ["tope_brasero"])
	_error_es("(mejoras) fila_doble por debajo de 1", _variante("mej_doble",
		[["mejoras", "fila_doble", 0.5]]), ["fila_doble"])
	_error_es("(mejoras) vela_fila por encima de 60", _variante("mej_vela60",
		[["mejoras", "vela_fila", 61.0]]), ["vela_fila"])
	_admite("(mejoras) los extremos: 0, 100, 0, 1 y 0", _variante("mej_extremos_bajos",
		[["mejoras", "mas_brasero", 0.0], ["mejoras", "tope_brasero", 100.0], ["mejoras", "paso_lapida", 0.0],
		["mejoras", "fila_doble", 1.0], ["mejoras", "vela_fila", 0.0]]))
	_admite("(mejoras) los extremos: 1000, 10000, 5, 5 y 60", _variante("mej_extremos_altos",
		[["mejoras", "mas_brasero", 1000.0], ["mejoras", "tope_brasero", 10000.0], ["mejoras", "paso_lapida", 5.0],
		["mejoras", "fila_doble", 5.0], ["mejoras", "vela_fila", 60.0]]))
	# El fichero de verdad: apagadas de serie.
	var real := Numeros.new()
	real.leer(Numeros.RUTA_POR_DEFECTO)
	_comprobar("(mejoras) numeros.cfg trae las mejoras APAGADAS (de serie, como hoy)",
		real.valores.get("mejoras.encendidas", true) is bool and real.valores.get("mejoras.encendidas", true) == false,
		str(real.valores.get("mejoras.encendidas", "falta")))
	_casos_mejoras_tanda3()

## Unos sucesos fijos para comparar dos reglas (A6): braseros, lápidas, fila, toques y
## una bola perdida. Devuelve las señales que dieron.
func _sucesos_fijos(r: ReglasNoche) -> Array:
	var reg: Array = []
	_grabar(r, reg)
	_tocar(r)
	for i in 4:
		_golpe_m(r, "bumper", "", BRASERO)
	r.toca_pala()
	r.completa_rail("estacion")
	for i in 3:
		_golpe_m(r, "diana", 0, BRASERO)
	_golpe_m(r, "banco", 0)
	r.completa_rail("gusano")
	_golpe_m(r, "diana", 1, BRASERO)
	r.repique += 40000.0
	_tocar(r)
	r.drena()
	_golpe_m(r, "bumper", "", BRASERO)
	r.avanzar(3.0)
	return reg

# --- (22-dic) las líneas nuevas y lo que las mejoras dicen de sí mismas

## Las trece líneas nuevas y las cinco de [libro]: sus errores, dichos como los demás, y sus bordes.
func _casos_lineas_22dic() -> void:
	var real := Numeros.new()
	real.leer(Numeros.RUTA_POR_DEFECTO)
	var apagadas := {"mejoras.letrero": 0.0, "mejoras.se_nota": false, "mejoras.cuenco": false,
		"mejoras.fuelle": false, "mejoras.pabilo": false, "mejoras.tres_golpes": false,
		"sonido.mejoras": false, "ayuda.pausa_explica": false, "fin.cuenta_mejoras": false,
		"sala.derrame_visible": false, "libro.encendido": false}
	var mal := PackedStringArray()
	for k: String in apagadas:
		if not real.valores.has(k) or str(real.valores[k]) != str(apagadas[k]):
			mal.append("%s = %s" % [k, real.valores.get(k, "falta")])
	_comprobar("(22-dic) numeros.cfg trae lo nuevo APAGADO (once interruptores)", mal.is_empty(), "; ".join(mal))
	var p := FileAccess.get_file_as_string(_partida)
	var vale_l := "Vale 0, 1 o 2: 0, no sale; 1, al coger una mejora; 2, además en el suelo."
	_error_exacto("(22-dic) «letrero = 3»", "lin_letrero3", p.replace("letrero = 0.0\n", "letrero = 3\n"),
		"en [mejoras], letrero no puede pasar de 2, y pone 3. " + vale_l)
	_error_exacto("(22-dic) «letrero = 1.5»", "lin_letrero_medio", p.replace("letrero = 0.0\n", "letrero = 1.5\n"),
		"en [mejoras], letrero tiene que ser un número entero (sin decimales), y pone 1.5. " + vale_l)
	_error_exacto("(22-dic) «letrero = true»", "lin_letrero_si", p.replace("letrero = 0.0\n", "letrero = true\n"),
		"en [mejoras], letrero tiene que ser un número, y pone «true». Por ejemplo: letrero = 0. " + vale_l)
	var vale_v := "Con 1 se ve una misión; con 3, tres."
	_error_exacto("(22-dic) «a_la_vista = 2»", "lin_vista2", p.replace("a_la_vista = 3.0\n", "a_la_vista = 2\n"),
		"en [libro], a_la_vista tiene que ser 1 o 3, y pone 2. " + vale_v)
	_error_exacto("(22-dic) «a_la_vista = 0»", "lin_vista0", p.replace("a_la_vista = 3.0\n", "a_la_vista = 0\n"),
		"en [libro], a_la_vista tiene que ser 1 o más, y pone 0. " + vale_v)
	_error_exacto("(22-dic) «a_la_vista = 4»", "lin_vista4", p.replace("a_la_vista = 3.0\n", "a_la_vista = 4\n"),
		"en [libro], a_la_vista no puede pasar de 3, y pone 4. " + vale_v)
	_error_es("(22-dic) facil_tras con decimales", _variante("lin_facil", [["libro", "facil_tras", 1.5]]),
		["en [libro], facil_tras tiene que ser un número entero"])
	_error_es("(22-dic) facil_tras negativo", _variante("lin_facil_neg", [["libro", "facil_tras", -1]]),
		["en [libro], facil_tras no puede ser negativo"])
	_error_es("(22-dic) fuelle_menos de más", _variante("lin_fuelle", [["mejoras", "fuelle_menos", 2.1]]),
		["en [mejoras], fuelle_menos no puede pasar de 2"])
	_error_es("(22-dic) fuelle_menos negativo", _variante("lin_fuelle_neg", [["mejoras", "fuelle_menos", -0.5]]),
		["en [mejoras], fuelle_menos no puede ser negativo"])
	_error_es("(22-dic) tercera_vale por debajo de 1", _variante("lin_tercera", [["mejoras", "tercera_vale", 0.9]]),
		["en [mejoras], tercera_vale tiene que ser 1 o más"])
	_error_es("(22-dic) tercera_vale de más", _variante("lin_tercera6", [["mejoras", "tercera_vale", 5.5]]),
		["en [mejoras], tercera_vale no puede pasar de 5"])
	_error_es("(22-dic) mejoras_db de más", _variante("lin_db", [["sonido", "mejoras_db", 12.5]]),
		["en [sonido], mejoras_db no puede pasar de 12, y pone 12.5: más fuerte, el sonido se rompe."])
	_error_es("(22-dic) mejoras_db de menos", _variante("lin_db_bajo", [["sonido", "mejoras_db", -61.0]]),
		["en [sonido], mejoras_db no puede bajar de -60"])
	# Los sí/no: con un número, y si faltan, cada uno con su ejemplo.
	for t: Array in [["mejoras", "se_nota"], ["mejoras", "cuenco"], ["mejoras", "fuelle"],
			["mejoras", "pabilo"], ["mejoras", "tres_golpes"], ["sonido", "mejoras"],
			["ayuda", "pausa_explica"], ["fin", "cuenta_mejoras"], ["sala", "derrame_visible"],
			["libro", "encendido"], ["libro", "dejar_cobra"], ["libro", "linea"]]:
		var bueno := str(Numeros.EJEMPLOS["%s.%s" % [t[0], t[1]]])
		_error_es("(22-dic) %s.%s con un número" % t, _variante("lin_sino", [[t[0], t[1], 1]]),
			["en [%s], %s tiene que ser true (sí) o false (no), y pone «1». Por ejemplo: %s = %s." % [t[0], t[1], t[1], bueno]])
		_error_es("(22-dic) %s.%s que falta" % t, _variante("lin_falta", [[t[0], t[1], null]]),
			["falta la línea «%s» en [%s]. Añádela, por ejemplo: %s = %s." % [t[1], t[0], t[1], bueno]])
	_error_es("(22-dic) falta el apartado [libro] entero (un numeros.cfg de antes)",
		_escribir("lin_sin_libro", p.substr(0, p.find("\n[libro]\n") + 1)),
		["falta el apartado [libro] entero. Añádelo, con sus líneas: encendido, a_la_vista, dejar_cobra, facil_tras, linea, despertares, cera_prestada, despierta_campana, despierta_anima, despierta_doble, despierta_regalo."])
	_admite("(22-dic) los bordes de abajo: letrero 1, a_la_vista 1, facil_tras 0, fuelle 0, tercera 1, -60 dB",
		_variante("lin_abajo", [["mejoras", "letrero", 1], ["libro", "a_la_vista", 1], ["libro", "facil_tras", 0],
		["mejoras", "fuelle_menos", 0.0], ["mejoras", "tercera_vale", 1.0], ["sonido", "mejoras_db", -60.0]]))
	_admite("(22-dic) los bordes de arriba: letrero 2, a_la_vista 3, fuelle 2, tercera 5, 12 dB",
		_variante("lin_arriba", [["mejoras", "letrero", 2], ["libro", "a_la_vista", 3],
		["mejoras", "fuelle_menos", 2.0], ["mejoras", "tercera_vale", 5.0], ["sonido", "mejoras_db", 12.0]]))

# --- (23-dic) las nueve líneas de la tanda: la cera que despierta, el ábside, la guía y lo más claro

## Las nueve, con su valor de serie y su ejemplo ESCRITOS A MANO (no leídos de `EJEMPLOS`):
## el fichero de verdad las trae apagadas, sus errores se dicen como los demás, y sus bordes.
func _casos_lineas_23dic() -> void:
	var real := Numeros.new()
	real.leer(Numeros.RUTA_POR_DEFECTO)
	var nueve := {"ayuda.pistas_guia": [false, "false"], "ayuda.mas_claro": [false, "false"],
		"sala.subir_vale": [1.0, "1.0"], "libro.despertares": [false, "false"],
		"libro.cera_prestada": [0.0, "0"], "libro.despierta_campana": [1.0, "1"],
		"libro.despierta_anima": [5.0, "5"], "libro.despierta_doble": [12.0, "12"],
		"libro.despierta_regalo": [25.0, "25"]}
	for k: String in nueve:
		var v: Variant = real.valores.get(k)
		_comprobar("(23-dic) numeros.cfg trae %s con su valor de serie (%s), que es apagado" % [k, nueve[k][1]],
			typeof(v) == typeof(nueve[k][0]) and v == nueve[k][0], "pone %s" % str(v))
	_error_es("(23-dic) subir_vale por debajo de 1", _variante("lin23_subir_poco", [["sala", "subir_vale", 0.9]]),
		["en [sala], subir_vale tiene que ser 1 o más, y pone 0.9."])
	_error_es("(23-dic) subir_vale de más", _variante("lin23_subir_mucho", [["sala", "subir_vale", 5.5]]),
		["en [sala], subir_vale no puede pasar de 5, y pone 5.5."])
	# Las cinco enteras de [libro]: con decimales, de más y de menos.
	for c: String in ["cera_prestada", "despierta_campana", "despierta_anima", "despierta_doble", "despierta_regalo"]:
		_error_es("(23-dic) %s con decimales" % c, _variante("lin23_medio", [["libro", c, 1.5]]),
			["en [libro], %s tiene que ser un número entero (sin decimales), y pone 1.5." % c])
		_error_es("(23-dic) %s de más" % c, _variante("lin23_mucho", [["libro", c, 1001]]),
			["en [libro], %s no puede pasar de 1000, y pone 1001." % c])
		_error_es("(23-dic) %s negativo" % c, _variante("lin23_neg", [["libro", c, -1]]),
			["en [libro], %s no puede ser negativo, y pone -1." % c])
		if c != "cera_prestada":
			_error_es("(23-dic) %s = 0" % c, _variante("lin23_cero", [["libro", c, 0]]),
				["en [libro], %s tiene que ser 1 o más, y pone 0." % c])
	# Los tres sí/no con un número, y las nueve si faltan, cada una con su ejemplo.
	for k: String in nueve:
		var s := k.get_slice(".", 0)
		var c := k.get_slice(".", 1)
		var bueno := str(nueve[k][1])
		if typeof(nueve[k][0]) == TYPE_BOOL:
			_error_es("(23-dic) %s con un número" % k, _variante("lin23_sino", [[s, c, 1]]),
				["en [%s], %s tiene que ser true (sí) o false (no), y pone «1». Por ejemplo: %s = %s." % [s, c, c, bueno]])
		_error_es("(23-dic) %s que falta" % k, _variante("lin23_falta", [[s, c, null]]),
			["falta la línea «%s» en [%s]. Añádela, por ejemplo: %s = %s." % [c, s, c, bueno]])
	_admite("(23-dic) los bordes de abajo: subir_vale 1, cera_prestada 0, los cuatro umbrales a 1",
		_variante("lin23_abajo", [["sala", "subir_vale", 1], ["libro", "cera_prestada", 0],
		["libro", "despierta_campana", 1], ["libro", "despierta_anima", 1],
		["libro", "despierta_doble", 1], ["libro", "despierta_regalo", 1]]))
	_admite("(23-dic) los bordes de arriba: subir_vale 5, cera_prestada 1000, los cuatro umbrales a 1000",
		_variante("lin23_arriba", [["sala", "subir_vale", 5], ["libro", "cera_prestada", 1000],
		["libro", "despierta_campana", 1000], ["libro", "despierta_anima", 1000],
		["libro", "despierta_doble", 1000], ["libro", "despierta_regalo", 1000]]))
	_admite("(23-dic) los umbrales no tienen que ir en orden",
		_variante("lin23_orden", [["libro", "despierta_campana", 25], ["libro", "despierta_anima", 12],
		["libro", "despierta_doble", 5], ["libro", "despierta_regalo", 1]]))

const MejorasNoche := preload("res://cripta3d/una_noche/mejoras_noche.gd")

## `nombre_de`, `frase_de`, `color_de`, y lo que se apunta y se avisa cuando una fila da
## vela (12, 3,3 y 0 s). Las frases y los colores, escritos a mano.
func _casos_contratos_mejoras() -> void:
	var siete := ["braseros", "lapidas", "vela", "cuenco", "fuelle", "pabilo", "tres_golpes"]
	var nombres := PackedStringArray()
	for m: String in siete:
		nombres.append(MejorasNoche.nombre_de(m))
	_comprobar("(22-dic) nombre_de conoce las siete, y de otra cosa no dice nada",
		nombres == PackedStringArray(["BRASEROS", "LÁPIDAS", "VELA", "CUENCO", "FUELLE", "PABILO", "TRES GOLPES"])
		and MejorasNoche.nombre_de("nada") == "", str(nombres))
	# Las frases con los números de serie, palabra por palabra.
	var r := _con_mejoras("con_frases")
	_frases_son("con los números de serie", r, {"braseros": "CADA BRASERO SEGUIDO VALE 100 MÁS",
		"lapidas": "CADA LÁPIDA VALE MÁS Y LA FILA ×2", "vela": "FILA DE LÁPIDAS O ESCUDOS: +12 S",
		"cuenco": "PERDER 1 BOLA NO TE QUITA REPIQUE", "fuelle": "CAMPANA LLENA CON 1 RAÍL MENOS",
		"pabilo": "BOLA EN UN RAÍL: NO SE GASTA VELA", "tres_golpes": "CADA 3 CAMPANADAS, REPIQUE TRIPLE",
		"nada": ""})
	# Con otros números, los otros números (no están escritos a mano en la frase).
	r = _con_mejoras("con_frases2", [["mejoras", "mas_brasero", 150.0], ["mejoras", "fila_doble", 2.5],
		["mejoras", "vela_fila", 7.5], ["mejoras", "fuelle_menos", 0.5], ["mejoras", "tercera_vale", 2.0]])
	_frases_son("con otros números", r, {"braseros": "CADA BRASERO SEGUIDO VALE 150 MÁS",
		"lapidas": "CADA LÁPIDA VALE MÁS; FILA ×2,5", "vela": "FILA DE LÁPIDAS O ESCUDOS: +7,5 S",
		"fuelle": "CAMPANA LLENA CON 0,5 RAÍLES MENOS", "tres_golpes": "CADA 3 CAMPANADAS, REPIQUE DOBLE"})
	# Con el número que no cabe en 34 letras, sin número.
	r = _con_mejoras("con_frases3", [["mejoras", "vela_fila", 12.25], ["mejoras", "fuelle_menos", 0.75]])
	_frases_son("con números que no caben", r, {"vela": "FILA DE LÁPIDAS O ESCUDOS DA VELA",
		"fuelle": "LA CAMPANA SE LLENA ANTES"})
	# Con los números que no dan nada, la frase no promete nada.
	r = _con_mejoras("con_frases0", [["mejoras", "mas_brasero", 0.0], ["mejoras", "paso_lapida", 0.0],
		["mejoras", "fila_doble", 1.0], ["mejoras", "vela_fila", 0.0], ["mejoras", "fuelle_menos", 0.0],
		["mejoras", "tercera_vale", 1.0]])
	_frases_son("con los números a nada", r, {"braseros": "LOS BRASEROS SEGUIDOS VALEN IGUAL",
		"lapidas": "LAS LÁPIDAS VALEN IGUAL", "vela": "LAS FILAS NO DAN VELA", "fuelle": "LA CAMPANA SE LLENA IGUAL",
		"tres_golpes": "CADA 3 CAMPANADAS, REPIQUE IGUAL"})
	_casos_frases_verdad()
	_casos_frases_claras()
	# Ninguna pasa de 34 letras ni sale vacía, con los bordes y con números raros.
	var largas := PackedStringArray()
	var ma := MejorasNoche.new()
	for mb: float in [0.0, 0.25, 12.25, 100.0, 333.33, 999.99, 1000.0]:
		for otro: float in [0.0, 0.25, 1.0, 1.25, 2.0, 3.0, 4.75, 5.0]:
			ma.mas_brasero = mb
			ma.paso_lapida = otro
			ma.fila_doble = maxf(1.0, 5.0 - otro)
			ma.vela_fila = otro * 12.03
			ma.fuelle_menos = minf(otro, 2.0)
			ma.tercera_vale = maxf(otro, 1.0)
			for m: String in siete:
				var fr: String = ma.frase_de(m)
				if fr.length() > 34 or fr == "":
					largas.append("«%s» (%d)" % [fr, fr.length()])
	_comprobar("(22-dic) ninguna frase pasa de 34 letras ni sale vacía, con ningún número que valga",
		largas.is_empty(), ", ".join(largas))
	# Los colores: los tres del 18-dic exactos, y todos lejos entre sí y de los dorados. Del
	# naranja, solo los cuatro nuevos: el carmesí ya le quedaba a 0,42 y no se toca.
	_comprobar("(22-dic) color_de: los tres de hoy, exactos; de otra cosa, blanco",
		MejorasNoche.color_de("braseros") == Color(1.0, 0.10, 0.22)
		and MejorasNoche.color_de("lapidas") == Color(0.20, 1.0, 0.52)
		and MejorasNoche.color_de("vela") == Color(0.62, 0.42, 1.0)
		and MejorasNoche.color_de("nada") == Color.WHITE, "")
	var cerca := PackedStringArray()
	var contra := {"ORO": Paleta.ORO, "ORO_CLARO": Paleta.ORO_CLARO, "NARANJA": Paleta.NARANJA}
	for m: String in siete:
		contra[m] = MejorasNoche.color_de(m)
	for m: String in siete:
		for otro: String in contra:
			var a: Color = contra[m]
			var b: Color = contra[otro]
			var lejos := Vector3(a.r, a.g, a.b).distance_to(Vector3(b.r, b.g, b.b))
			if otro == "NARANJA" and m == "braseros":
				continue
			if otro != m and lejos < 0.45:
				cerca.append("%s y %s (%.2f)" % [m, otro, lejos])
	_comprobar("(22-dic) los siete colores se distinguen entre sí y de los dorados de la campana",
		cerca.is_empty(), ", ".join(cerca))
	# La fila que da vela: entra entera (12), entra lo que cabe (3,3) y no cabe nada (0).
	r = _con_oferta("con_vela")
	var dadas: Array = []
	r.mejoras.vela_de_fila_dada.connect(func(e: float, v: float) -> void: dadas.append([e, v]))
	r.vela = 100.0
	_golpe_m(r, "banco", 1)
	_comprobar("(22-dic) sin la mejora de la vela, una fila no avisa ni apunta nada",
		dadas.is_empty() and r.mejoras.ultima_vela_s == 0.0 and r.mejoras.ultima_vela_valia == 0.0, str(dadas))
	r.completa_rail("gusano")
	var apuntes: Array = []
	for v: float in [100.0, r.vela_tope - 3.3, r.vela_tope]:
		r.vela = v
		_golpe_m(r, "banco", 1)
		apuntes.append([r.mejoras.ultima_vela_s, r.mejoras.ultima_vela_valia, r.mejoras.velas_dadas])
	var bien := dadas.size() == 3
	var quiere := [[12.0, 1], [3.3, 2], [0.0, 2]]
	for i in 3:
		bien = bien and _cerca(float(apuntes[i][0]), float(quiere[i][0])) and float(apuntes[i][1]) == 12.0 \
			and int(apuntes[i][2]) == int(quiere[i][1])
		bien = bien and dadas.size() > i and _cerca(float(dadas[i][0]), float(quiere[i][0])) \
			and float(dadas[i][1]) == 12.0
	_comprobar("(22-dic) una fila con la mejora de la vela apunta y avisa lo que entró y lo que valía: 12 de 12, 3,3 de 12 y 0 de 12 (la gota solo cuenta las dos primeras)",
		bien, "apuntes %s · avisos %s" % [apuntes, dadas])
	_golpe_m(r, "banco", 2)
	_comprobar("(22-dic) la fila de EXVOTOS no da vela: ni avisa ni borra lo último apuntado",
		dadas.size() == 3 and r.mejoras.ultima_vela_valia == 12.0, str(dadas))
	r.mejoras.vela_entro(12.0, 12.0)
	r.reiniciar()
	_comprobar("(22-dic) otra noche empieza sin nada apuntado de la vela",
		r.mejoras.ultima_vela_s == 0.0 and r.mejoras.ultima_vela_valia == 0.0 and r.mejoras.velas_dadas == 0,
		"%s de %s" % [r.mejoras.ultima_vela_s, r.mejoras.ultima_vela_valia])
	r = _con_oferta("con_vela0", [["mejoras", "vela_fila", 0.0]])
	r.completa_rail("gusano")
	var nada: Array = []
	r.mejoras.vela_de_fila_dada.connect(func(e: float, v: float) -> void: nada.append([e, v]))
	_golpe_m(r, "banco", 1)
	_comprobar("(22-dic) con vela_fila = 0 la fila no avisa (la mejora no da nada)", nada.is_empty(), str(nada))

## Que la frase no prometa lo que la mesa no da: se juega lo que dice y se compara.
func _casos_frases_verdad() -> void:
	# LA VELA: la fila que da vela sale nombrada en la frase; la que no da, no.
	for s: float in [12.0, 12.25, 0.0]:
		var r := _con_mejoras("ver_vela", [["mejoras", "vela_fila", s]])
		r.mejoras.poner("vela")
		var frase := r.mejoras.frase_de("vela")
		var mal := PackedStringArray()
		for t: Array in [[0, "LÁPIDAS"], [1, "ESCUDOS"], [2, "EXVOTOS"]]:
			r.vela = 100.0
			_golpe_m(r, "banco", t[0])
			var da := r.vela > 100.0
			if da != frase.contains(t[1]) or (frase.contains("CADA FILA") and not da):
				mal.append("la fila de %s %s vela" % [t[1], "da" if da else "no da"])
		_comprobar("(23-dic) la frase de la VELA nombra las filas que dan vela y solo esas, con vela_fila = %s" % s,
			mal.is_empty(), "«%s»: %s" % [frase, "; ".join(mal)])
	# LOS BRASEROS: lo que sube el segundo, con el tope por medio y con el brasero a otro precio.
	var sube := "CADA BRASERO SEGUIDO VALE 100 MÁS"
	var algo := "CADA BRASERO SEGUIDO VALE MÁS"
	var igual := "LOS BRASEROS SEGUIDOS VALEN IGUAL"
	for t: Array in [[1000.0, 100, 100.0, sube], [200.0, 100, 100.0, sube], [150.0, 100, 50.0, algo],
			[100.0, 100, 0.0, igual], [250.0, 200, 50.0, algo], [200.0, 200, 0.0, igual], [150.0, 200, 0.0, igual]]:
		var r := _con_mejoras("ver_braseros", [["mejoras", "tope_brasero", t[0]], ["piezas", "bumper", t[1]]])
		r.mejoras.poner("braseros")
		var uno := _golpe_m(r, "bumper", "", BRASERO)
		var dos := _golpe_m(r, "bumper", "", BRASERO)
		var frase := r.mejoras.frase_de("braseros")
		_comprobar("(23-dic) la frase de los BRASEROS con tope %s y el brasero a %s: el segundo sube %s y dice «%s»" % t,
			uno == float(t[1]) and dos - uno == t[2] and frase == t[3], "paga %s y %s · «%s»" % [uno, dos, frase])
	# LOS TRES GOLPES: por cuánto sale el repique de la tercera campanada, y solo el de la tercera.
	for t: Array in [[1.0, 1000.0, "IGUAL"], [2.0, 2000.0, "DOBLE"], [2.5, 2500.0, "×2,5"], [3.0, 3000.0, "TRIPLE"],
			[4.75, 4750.0, "×4,75"], [5.0, 5000.0, "×5"]]:
		var r := _con_mejoras("ver_tres", [["mejoras", "tercera_vale", t[0]]])
		r.mejoras.poner("tres_golpes")
		var salen: Array = []
		for _k in 3:
			salen.append(1000.0 + r.mejoras.al_campanada(1000.0))
		var frase := r.mejoras.frase_de("tres_golpes")
		_comprobar("(23-dic) la frase de los TRES GOLPES con tercera_vale = %s dice lo que hace la tercera campanada con el repique" % t[0],
			salen == [1000.0, 1000.0, t[1]] and frase == "CADA 3 CAMPANADAS, REPIQUE %s" % t[2], "%s · «%s»" % [salen, frase])
	# Con un número que no cabe en 34 letras (ninguno de los que valen, de 1 a 5, llega), sin él.
	var suelta := MejorasNoche.new()
	suelta.tercera_vale = 1234.25
	_comprobar("(23-dic) la frase de los TRES GOLPES, si el número no cabe, sale sin él",
		suelta.frase_de("tres_golpes") == "CADA 3 CAMPANADAS, MÁS REPIQUE", suelta.frase_de("tres_golpes"))

## `[ayuda] mas_claro` (23-dic): las gemelas encendidas de las frases de BRASEROS y VELA. Palabra por
## palabra, sin pasar de 34 letras, y verdad con lo que paga la mesa.
func _casos_frases_claras() -> void:
	var claro := ["ayuda", "mas_claro", true]
	# Las cuatro tandas de `_casos_contratos_mejoras`. Las otras cinco mejoras no cambian.
	_frases_son("mas_claro, con los números de serie", _con_mejoras("cla_1", [claro]), {
		"braseros": "SIN TOCAR PALA, CADA BRASERO +100", "vela": "CADA FILA ENTERA DE ABAJO: +12 S",
		"lapidas": "CADA LÁPIDA VALE MÁS Y LA FILA ×2", "cuenco": "PERDER 1 BOLA NO TE QUITA REPIQUE",
		"fuelle": "CAMPANA LLENA CON 1 RAÍL MENOS", "pabilo": "BOLA EN UN RAÍL: NO SE GASTA VELA",
		"tres_golpes": "CADA 3 CAMPANADAS, REPIQUE TRIPLE", "nada": ""})
	_frases_son("mas_claro, con otros números", _con_mejoras("cla_2", [claro, ["mejoras", "mas_brasero", 150.0],
		["mejoras", "vela_fila", 7.5]]), {"braseros": "SIN TOCAR PALA, CADA BRASERO +150",
		"vela": "CADA FILA ENTERA DE ABAJO: +7,5 S"})
	# Los que caben justos, 34 letras; y los que ya no caben, sin número.
	_frases_son("mas_claro, con los números que caben justos", _con_mejoras("cla_3", [claro, ["mejoras", "mas_brasero", 1000.0],
		["mejoras", "tope_brasero", 5000.0], ["mejoras", "vela_fila", 12.5]]), {"braseros": "SIN TOCAR PALA, CADA BRASERO +1000",
		"vela": "CADA FILA ENTERA DE ABAJO: +12,5 S"})
	_frases_son("mas_claro, con números que no caben", _con_mejoras("cla_4", [claro, ["mejoras", "mas_brasero", 100.5],
		["mejoras", "vela_fila", 12.25]]), {"braseros": "SIN TOCAR PALA, BRASEROS A MÁS",
		"vela": "CADA FILA ENTERA DE ABAJO DA VELA"})
	_frases_son("mas_claro, con los números a nada", _con_mejoras("cla_5", [claro, ["mejoras", "mas_brasero", 0.0],
		["mejoras", "vela_fila", 0.0]]), {"braseros": "LOS BRASEROS SEGUIDOS VALEN IGUAL", "vela": "LAS FILAS NO DAN VELA"})
	# Los números de una grabación de antes no traen la línea: las de siempre, aunque estuviera encendida.
	var viejos := _leidos("cla_viejos", [["mejoras", "encendidas", true]])
	viejos.valores.erase("ayuda.mas_claro")
	var r := _con_mejoras("cla_nuevos", [claro])
	r.aplicar(viejos)
	_frases_son("sin la línea mas_claro en los números, las de siempre", r,
		{"braseros": "CADA BRASERO SEGUIDO VALE 100 MÁS", "vela": "FILA DE LÁPIDAS O ESCUDOS: +12 S"})
	# El barrido, con el tope por medio y sin él.
	var largas := PackedStringArray()
	var vistas := {}
	var ma := MejorasNoche.new()
	ma.mas_claro = true
	for mb: float in [0.0, 0.25, 12.25, 12.5, 100.0, 333.33, 999.99, 1000.0]:
		for tope: float in [100.0, 150.0, 1000.0, 10000.0]:
			for vf: float in [0.0, 0.25, 0.4, 1.0, 7.5, 12.0, 12.03, 36.09, 59.99, 60.0]:
				ma.mas_brasero = mb
				ma.tope_brasero = tope
				ma.vela_fila = vf
				for m: String in ["braseros", "vela"]:
					var fr: String = ma.frase_de(m)
					vistas[fr] = true
					if fr.length() > 34 or fr == "":
						largas.append("«%s» (%d)" % [fr, fr.length()])
	_comprobar("(23-dic) con mas_claro, ninguna frase pasa de 34 letras ni sale vacía, y en el barrido salen las dos cortas",
		largas.is_empty() and vistas.has("SIN TOCAR PALA, BRASEROS A MÁS") and vistas.has("CADA FILA ENTERA DE ABAJO DA VELA"),
		"%s · %s" % [", ".join(largas), str(vistas.keys())])
	# LA VELA: si dice «DE ABAJO», dan los bancos 0 y 1 (los dos de la nave) y no el 2 (el del ábside); y
	# «ENTERA» es entera: una diana suelta no da.
	var donde := []
	var mesa := MesaGrande.new()
	for b in mesa.bancos.size():
		donde.append(mesa.centro_banco(b).y > MesaGrande.ZONA_ABSIDE.end.y)
	_comprobar("(23-dic) mas_claro: «de abajo» son las filas 0 y 1, y la 2 está arriba", donde == [true, true, false], str(donde))
	for s: float in [12.0, 12.25, 0.0]:
		r = _con_mejoras("cla_ver_vela", [claro, ["mejoras", "vela_fila", s]])
		r.mejoras.poner("vela")
		var frase := r.mejoras.frase_de("vela")
		var dan := []
		for b in 3:
			r.vela = 100.0
			_golpe_m(r, "diana", b)
			dan.append(snappedf(r.vela - 100.0, 0.001))
			r.vela = 100.0
			_golpe_m(r, "banco", b)
			dan.append(snappedf(r.vela - 100.0, 0.001))
		var deben := [0.0, s, 0.0, s, 0.0, 0.0] if frase.contains("DE ABAJO") else [0.0, 0.0, 0.0, 0.0, 0.0, 0.0]
		_comprobar("(23-dic) mas_claro: la frase de la VELA dice lo que dan las filas, con vela_fila = %s" % s,
			dan == deben and frase.contains("DE ABAJO") == (s > 0.0), "«%s»: diana suelta y fila de cada banco %s" % [frase, str(dan)])
	# LOS BRASEROS: las siete filas de `_casos_frases_verdad`; y con la pala por medio, el siguiente vale la base.
	var sube := "SIN TOCAR PALA, CADA BRASERO +100"
	var algo := "SIN TOCAR PALA, BRASEROS A MÁS"
	var igual := "LOS BRASEROS SEGUIDOS VALEN IGUAL"
	for t: Array in [[1000.0, 100, 100.0, sube], [200.0, 100, 100.0, sube], [150.0, 100, 50.0, algo],
			[100.0, 100, 0.0, igual], [250.0, 200, 50.0, algo], [200.0, 200, 0.0, igual], [150.0, 200, 0.0, igual]]:
		r = _con_mejoras("cla_ver_braseros", [claro, ["mejoras", "tope_brasero", t[0]], ["piezas", "bumper", t[1]]])
		r.mejoras.poner("braseros")
		var uno := _golpe_m(r, "bumper", "", BRASERO)
		var dos := _golpe_m(r, "bumper", "", BRASERO)
		r.toca_pala()
		var tras_pala := _golpe_m(r, "bumper", "", BRASERO)
		var frase := r.mejoras.frase_de("braseros")
		_comprobar("(23-dic) mas_claro: los BRASEROS con tope %s y el brasero a %s: el segundo sube %s y dice «%s»; tras la pala, la base" % t,
			uno == float(t[1]) and dos - uno == t[2] and tras_pala == uno and frase == t[3],
			"paga %s, %s y tras la pala %s · «%s»" % [uno, dos, tras_pala, frase])

## Que `frase_de` diga justo eso, mejora a mejora.
func _frases_son(cuando: String, r: ReglasNoche, quiere: Dictionary) -> void:
	var mal := PackedStringArray()
	for m: String in quiere:
		var dice: String = r.mejoras.frase_de(m)
		if dice != str(quiere[m]):
			mal.append("%s: «%s» (se esperaba «%s»)" % [m, dice, quiere[m]])
	_comprobar("(22-dic) frase_de, %s" % cuando, mal.is_empty(), "; ".join(mal))

## La tanda 3 (18-dic): A3 (la cuenta de braseros empieza al coger), A4 (la gota solo
## sube si entró vela), A5 (el fin de la noche apaga la oferta y vacía la cola; el alba
## pide oferta si la noche sigue) y A6 (otra noche no hereda nada; cambiar `encendidas`
## entre noches vale en los dos sentidos).
func _casos_mejoras_tanda3() -> void:
	# --- A3. Tres braseros ANTES de coger la de los braseros: el primero de después vale 100.
	var r := _con_oferta("mej_a3")
	for i in 3:
		_golpe_m(r, "bumper", "", BRASERO)
	var racha_antes := r.mejoras.racha_braseros
	r.completa_rail("estacion")
	var tras := [_golpe_m(r, "bumper", "", BRASERO), _golpe_m(r, "bumper", "", BRASERO)]
	_comprobar("(mejoras A3) la cuenta de braseros empieza al COGER la mejora: con 3 seguidos antes, los dos siguientes pagan 100 y 200",
		racha_antes == 3 and r.mejoras.tiene("braseros") and tras == [100.0, 200.0],
		"racha antes %d · pagan %s · %s" % [racha_antes, tras, _estado_m(r)])
	# Y con los braseros ANTES de abrirse la oferta (el toque no los corta), sin pala de
	# por medio: coger con el CORO y el brasero siguiente vale 100.
	r = _con_mejoras("mej_a3b")
	for i in 3:
		_golpe_m(r, "bumper", "", BRASERO)
	_tocar(r)
	var racha_b := r.mejoras.racha_braseros
	var oferta_b := r.mejoras.encendidos.has("coro")
	r.completa_rail("estacion")
	var tras_b := _golpe_m(r, "bumper", "", BRASERO)
	_comprobar("(mejoras A3) con 3 braseros seguidos ANTES de abrirse la oferta y sin pala, coger con el CORO: el brasero siguiente vale 100",
		racha_b == 3 and oferta_b and r.mejoras.tiene("braseros") and tras_b == 100.0,
		"racha al abrirse %d · coro encendido %s · paga %s · %s" % [racha_b, oferta_b, tras_b, _estado_m(r)])
	# --- A4. Con la vela en su tope una fila no da nada y la gota no sube; por debajo, sí.
	r = _con_oferta("mej_a4")
	r.completa_rail("gusano")
	r.vela = r.vela_tope
	var d0 := r.mejoras.velas_dadas
	_golpe_m(r, "banco", 0)
	var d_tope := r.mejoras.velas_dadas
	var v_tope := r.vela
	r.vela = r.vela_tope - 20.0
	_golpe_m(r, "banco", 1)
	_comprobar("(mejoras A4) con la vela en su tope una fila no da segundos y la gota no sube; por debajo del tope, sí",
		r.mejoras.tiene("vela") and d0 == 0 and d_tope == 0 and v_tope == r.vela_tope
		and r.mejoras.velas_dadas == 1 and r.vela == r.vela_tope - 8.0,
		"velas %d → %d (en el tope) → %d · vela en el tope %s · después %s · tope %s" % [d0, d_tope,
		r.mejoras.velas_dadas, v_tope, r.vela, r.vela_tope])
	# --- A5. La vela que se apaga con una oferta abierta y otra en cola.
	r = _con_oferta("mej_a5_vela")
	r.repique = 40000.0
	_tocar(r)
	var antes_a5 := _estado_m(r)
	var habia := r.mejoras.encendidos.size() == 3 and r.mejoras.ofertas_en_cola == 1
	r.apagar_ya()
	var apagada_bien: bool = r.terminada and r.mejoras.encendidos.is_empty() and r.mejoras.ofertas_en_cola == 0
	r.completa_rail("estacion")
	_comprobar("(mejoras A5) la vela que se apaga con una oferta abierta y otra en cola: ni un sitio encendido ni nada en cola, y ya no se coge",
		habia and apagada_bien and r.mejoras.cogidas.is_empty() and r.mejoras.encendidos.is_empty(),
		"antes %s · después %s" % [antes_a5, _estado_m(r)])
	# La vela que se apaga por perder la bola.
	r = _con_oferta("mej_a5_drena")
	r.vela = 0.5
	r.drena()
	_comprobar("(mejoras A5) la vela que se apaga al perder la bola apaga también la oferta",
		r.terminada and r.mejoras.encendidos.is_empty() and r.mejoras.ofertas_en_cola == 0, _estado_m(r))
	# El alba que termina la noche, con una oferta abierta de antes.
	r = _con_oferta("mej_a5_alba", [["horas", "alba_termina", true], ["horas", "horas_alba", 2]])
	var abierta_alba := r.mejoras.encendidos.size()
	r.repique = 1000000.0
	_tocar(r)
	_comprobar("(mejoras A5) con alba_termina = true, el alba acaba la noche con la oferta abierta: ni sitios encendidos ni cola, y no se abre otra",
		abierta_alba == 3 and r.alba and r.terminada and r.mejoras.encendidos.is_empty()
		and r.mejoras.ofertas_en_cola == 0 and r.mejoras.ofertas_hechas == 1,
		"abierta antes %d · alba %s · terminada %s · %s" % [abierta_alba, r.alba, r.terminada, _estado_m(r)])
	# El primer toque que es además el alba (alba_termina = true): no abre nada.
	r = _con_mejoras("mej_a5_alba_primero", [["horas", "alba_termina", true], ["horas", "horas_alba", 1]])
	r.repique = 90000.0
	_tocar(r)
	_comprobar("(mejoras A5) con alba_termina = true, un primer toque que trae el alba no abre oferta",
		r.alba and r.terminada and r.mejoras.encendidos.is_empty() and r.mejoras.ofertas_hechas == 0
		and r.mejoras.ofertas_en_cola == 0, _estado_m(r))
	# Con alba_termina = false, la hora del alba pide oferta como cualquier otra.
	r = _con_oferta("mej_a5_alba_sigue", [["horas", "alba_termina", false], ["horas", "horas_alba", 2]])
	r.completa_rail("estacion")
	var h_antes := r.horas_cumplidas
	r.repique = 1000000.0
	_tocar(r)
	var hechas := r.mejoras.ofertas_hechas
	_comprobar("(mejoras A5) con alba_termina = false, la hora del alba abre oferta como cualquier otra y la noche sigue",
		h_antes == 0 and r.horas_cumplidas >= 2 and r.alba and not r.terminada and hechas == 2
		and r.mejoras.encendidos == {"catacumba": "vela", "lapidas": "lapidas"},
		"horas %d → %d · alba %s · terminada %s · %s" % [h_antes, r.horas_cumplidas, r.alba, r.terminada, _estado_m(r)])
	# --- A6. Otra noche seguida no hereda nada.
	r = _con_oferta("mej_a6")
	r.completa_rail("estacion")
	_golpe_m(r, "bumper", "", BRASERO)
	_golpe_m(r, "bumper", "", BRASERO)
	_golpe_m(r, "diana", 0, BRASERO)
	_golpe_m(r, "diana", 1, BRASERO)
	r.repique = 1000000.0
	_tocar(r)
	r.completa_rail("gusano")
	r.vela = 50.0
	_golpe_m(r, "diana", 1, BRASERO)
	_golpe_m(r, "diana", 1, BRASERO)
	_golpe_m(r, "banco", 1)
	var lleno := _estado_m(r)
	var mismo = r.mejoras
	r.reiniciar()
	var m = r.mejoras
	var vacio: bool = m == mismo and m.encendidos.is_empty() and m.cogidas.is_empty() and m.racha_braseros == 0 \
		and m.tumbadas == [0, 0, 0] and m.velas_dadas == 0 and m.ofertas_hechas == 0 and m.ofertas_en_cola == 0
	r.encendida = true
	r.poner_en_saque(false)
	_tocar(r)
	_comprobar("(mejoras A6) otra noche seguida no hereda nada (ni cogidas, ni oferta, ni cola, ni braseros, ni lápidas, ni gota) y su primer toque abre otra vez tres sitios",
		vacio and m.encendidos.size() == 3 and m.ofertas_hechas == 1,
		"antes %s · tras reiniciar y tocar %s" % [lleno, _estado_m(r)])
	# Cambiar `encendidas` entre dos noches, de true a false: como unas reglas que nunca las tuvieron.
	var n_on := Numeros.new()
	n_on.leer(_variante("mej_a6_on", [["mejoras", "encendidas", true]]))
	var n_off := Numeros.new()
	n_off.leer(_partida)
	var x: ReglasNoche = ReglasNoche.new()
	x.aplicar(n_on)
	x.reiniciar()
	x.encendida = true
	x.poner_en_saque(false)
	_sucesos_fijos(x)
	x.aplicar(n_off)
	x.reiniciar()
	x.encendida = true
	x.poner_en_saque(false)
	var sx := _sucesos_fijos(x)
	var y: ReglasNoche = ReglasNoche.new()
	y.aplicar(n_off)
	y.reiniciar()
	y.encendida = true
	y.poner_en_saque(false)
	var sy := _sucesos_fijos(y)
	var dif := _diferencia(_foto(y), _foto(x))
	_comprobar("(mejoras A6) de encendidas a apagadas entre dos noches: la segunda da lo mismo (estado y señales) que unas reglas que nunca las tuvieron, y sin mejoras",
		x.mejoras == null and dif == "" and sx == sy and x.repique_sumado == y.repique_sumado,
		"mejoras %s · %s · señales iguales %s · sumado %s / %s" % [x.mejoras, dif, sx == sy, x.repique_sumado, y.repique_sumado])
	# Y de false a true: la noche siguiente las tiene y funcionan (oferta, coger, braseros).
	var z: ReglasNoche = ReglasNoche.new()
	z.aplicar(n_off)
	z.reiniciar()
	z.encendida = true
	z.poner_en_saque(false)
	_sucesos_fijos(z)
	z.aplicar(n_on)
	z.reiniciar()
	z.encendida = true
	z.poner_en_saque(false)
	var sz := _sucesos_fijos(z)
	_comprobar("(mejoras A6) de apagadas a encendidas entre dos noches: la segunda abre ofertas y coge la de los braseros con el CORO",
		z.mejoras != null and z.mejoras.ofertas_hechas >= 1 and z.mejoras.cogidas == ["braseros"],
		"%s · sumado %s (apagadas %s) · %d señales" % [_estado_m(z), z.repique_sumado, y.repique_sumado, sz.size()])
	# --- B2. Un primer toque que cumple hora deja la segunda en cola, y al coger se abre al momento.
	r = _con_mejoras("mej_b2")
	r.repique = 40000.0
	_tocar(r)
	var b2_antes := _estado_m(r)
	var b2_cola := r.mejoras.ofertas_hechas == 1 and r.mejoras.ofertas_en_cola >= 1
	r.completa_rail("gusano")
	_comprobar("(mejoras B2) un primer toque que cumple hora abre una oferta y deja otra en cola; al coger, la de la cola se abre al momento",
		b2_cola and r.horas_cumplidas >= 1 and r.mejoras.cogidas == ["vela"] and r.mejoras.ofertas_hechas == 2
		and r.mejoras.encendidos == {"coro": "braseros", "lapidas": "lapidas"},
		"antes %s · después %s" % [b2_antes, _estado_m(r)])
	# --- B3. Encendidas pero con las tres líneas en false: lo mismo que apagadas.
	var n_tres := Numeros.new()
	n_tres.leer(_variante("mej_b3", [["mejoras", "encendidas", true], ["mejoras", "braseros", false],
		["mejoras", "lapidas", false], ["mejoras", "vela", false]]))
	var w: ReglasNoche = ReglasNoche.new()
	w.aplicar(n_tres)
	w.reiniciar()
	w.encendida = true
	w.poner_en_saque(false)
	var sw := _sucesos_fijos(w)
	var dif_b3 := _diferencia(_foto(y), _foto(w))
	_comprobar("(mejoras B3) encendidas con braseros, lapidas y vela en false: ninguna oferta y las reglas dan lo mismo (estado y señales) que apagadas",
		w.mejoras != null and w.mejoras.ofertas_hechas == 0 and w.mejoras.cogidas.is_empty() and dif_b3 == "" and sw == sy,
		"%s · %s · señales iguales %s" % [_estado_m(w), dif_b3, sw == sy])
	# --- B5. El raíl que coge y además ARMA (era el que la llenaba).
	r = _con_oferta("mej_b5_arma")
	if r.sonando > 0.0:
		r.avanzar(r.sonando + 0.01)
	r.entra_rail("estacion", r.carga_entradas)
	var llena_por_b5 := r.llena_por
	r.completa_rail("estacion")
	_comprobar("(mejoras B5) el CORO que llenó la campana coge la de los braseros Y la arma",
		llena_por_b5 == "estacion" and r.mejoras.cogidas == ["braseros"] and r.armada and r.armada_por == "estacion",
		"llena por %s · armada %s · %s" % [llena_por_b5, r.armada, _estado_m(r)])
	# El raíl que coge y además TOCA con un toque que cumple hora: la oferta nueva se abre al momento.
	r = _con_oferta("mej_b5_toca")
	_armar(r)
	r.repique = 40000.0
	var h_b5 := r.horas_cumplidas
	r.completa_rail("estacion")
	_comprobar("(mejoras B5) el CORO coge y toca con un toque que cumple hora: la oferta nueva (sin el CORO) se abre al momento",
		r.horas_cumplidas > h_b5 and r.mejoras.cogidas == ["braseros"] and r.mejoras.ofertas_hechas == 2
		and r.mejoras.encendidos == {"catacumba": "vela", "lapidas": "lapidas"},
		"horas %d → %d · %s" % [h_b5, r.horas_cumplidas, _estado_m(r)])

## 1. APAGADAS = IDÉNTICO. Tres reglas con los números de partida y los mismos sucesos al
## azar: A como llamaban antes (sin banco ni pala), B con [mejoras] encendidas = false y
## TODOS los demás números de [mejoras] cambiados, y C con ellas encendidas; B y C reciben
## el banco de cada golpe y la pala, como ahora. A y B tienen que dar lo mismo suceso a
## suceso (estado y señales) y B no tener mejoras; C tiene que dar distinto alguna vez
## (si no, los sucesos no tocan las mejoras y la comprobación no prueba nada).
func _casos_mejoras_apagadas() -> void:
	var na := Numeros.new()
	na.leer(_partida)
	var nb := Numeros.new()
	var bien_b := nb.leer(_variante("mej_apagadas", [["mejoras", "braseros", false], ["mejoras", "lapidas", false],
		["mejoras", "mas_brasero", 300.0], ["mejoras", "tope_brasero", 5000.0], ["mejoras", "paso_lapida", 3.0],
		["mejoras", "fila_doble", 4.0], ["mejoras", "vela_fila", 40.0]]))
	var nc := Numeros.new()
	var bien_c := nc.leer(_variante("mej_encendidas", [["mejoras", "encendidas", true]]))
	_comprobar("(mejoras) los ficheros de la comprobación de apagadas se leen", bien_b and bien_c, nb.error + nc.error)
	var fallos := 0
	var primero := ""
	var difiere_c := 0
	var nulas := true
	var cogidas_c := 0
	var a_sig: Array = []
	var b_sig: Array = []
	var c_sig: Array = []
	var sitios := ["estacion", "gusano", "estacion", "gusano", "orbita", "cometa", "escalinata", "altar"]
	for sec in 300:
		var rng := RandomNumberGenerator.new()
		rng.seed = SEMILLA + 77 + sec
		var a: ReglasNoche = ReglasNoche.new()
		var b: ReglasNoche = ReglasNoche.new()
		var c: ReglasNoche = ReglasNoche.new()
		a.aplicar(na)
		b.aplicar(nb)
		c.aplicar(nc)
		nulas = nulas and b.mejoras == null and a.mejoras == null and c.mejoras != null
		a_sig.clear()
		b_sig.clear()
		c_sig.clear()
		_grabar(a, a_sig)
		_grabar(b, b_sig)
		_grabar(c, c_sig)
		# Horas baratas para que haya ofertas, colas y albas.
		for x: ReglasNoche in [a, b, c]:
			x.precio_hora_1 = 20.0
			x.reiniciar()
		var difiere_aqui := false
		for paso in 400:
			var que := ""
			var r := rng.randf()
			var lista: Array = [a, b, c]
			if r < 0.25:
				var dt := rng.randf_range(1.0 / 120.0, 0.5)
				que = "avanzar"
				for x: ReglasNoche in lista:
					x.avanzar(dt)
			elif r < 0.55:
				var tipo: String = ["bumper", "bumper", "sling", "diana", "diana", "banco", "torno", "sarcofago"][rng.randi() % 8]
				var dato: Variant = ["", 0, 1, 2, 0, 0][rng.randi() % 6]
				var donde := BRASERO if rng.randf() < 0.7 else INCENSARIO
				que = "golpe(%s, %s)" % [tipo, str(dato)]
				var pieza := ReglasNoche.clave_de(tipo, dato, donde)
				a.pieza = pieza
				a.golpe(tipo)
				a.pieza = ""
				for x: ReglasNoche in [b, c]:
					x.pieza = pieza
					x.banco_golpe = ReglasNoche.banco_de(tipo, dato)
					x.golpe(tipo)
					x.pieza = ""
					x.banco_golpe = -1
			elif r < 0.65:
				var nombre: String = sitios[rng.randi() % sitios.size()]
				que = "entra_rail(%s)" % nombre
				for x: ReglasNoche in lista:
					x.entra_rail(nombre, 2.0)
			elif r < 0.82:
				var nombre: String = sitios[rng.randi() % sitios.size()]
				if a.llena_por != "" and rng.randf() < 0.5:
					nombre = a.llena_por
				que = "completa_rail(%s)" % nombre
				for x: ReglasNoche in lista:
					x.completa_rail(nombre)
			elif r < 0.90:
				que = "pala"
				b.toca_pala()
				c.toca_pala()
			elif r < 0.95:
				que = "drena"
				for x: ReglasNoche in lista:
					x.drena()
			else:
				que = "saque"
				for x: ReglasNoche in lista:
					x.saque()
			var fa := _foto(a)
			var fb := _foto(b)
			if fa != fb or a_sig != b_sig:
				fallos += 1
				if primero == "":
					primero = "secuencia %d paso %d %s: %s · señales %d / %d" % [sec, paso, que, _diferencia(fa, fb),
						a_sig.size(), b_sig.size()]
			if not difiere_aqui and (_foto(c) != fa or c_sig != a_sig):
				difiere_aqui = true
		if difiere_aqui:
			difiere_c += 1
		if c.mejoras != null:
			cogidas_c += c.mejoras.cogidas.size()
	print("mejoras apagadas: 300 noches · %d pasos distintos de la de antes · encendidas: %d noches distintas, %d mejoras cogidas" % [
		fallos, difiere_c, cogidas_c])
	_comprobar("(mejoras) APAGADAS = IDÉNTICO: con encendidas = false (y los demás números de [mejoras] cambiados), el banco y la pala, 300 noches de 400 sucesos dan el mismo estado y las mismas señales que sin ellos",
		fallos == 0, "%d pasos distintos; el primero: %s" % [fallos, primero])
	_comprobar("(mejoras) con encendidas = false no hay mejoras (null); con true, sí",
		nulas, "")
	_comprobar("(mejoras) los mismos sucesos con las mejoras ENCENDIDAS sí cambian la noche (la comprobación de arriba prueba algo)",
		difiere_c > 150 and cogidas_c > 300, "noches distintas %d de 300 · mejoras cogidas %d" % [difiere_c, cogidas_c])

# --- (22-dic, B3) CUENCO, FUELLE, PABILO y TRES GOLPES; el reparto, las que caben y el libro

## Lo que había antes de estas cuatro, con las mejoras ENCENDIDAS: el resumen de
## `_recorrido_encendidas` sacado con el código de antes (el de la tanda A0, que a su vez da
## lo mismo que `3b825e5`), con los números de `PARTIDA` y `encendidas = true`. Con las
## cuatro apagadas tiene que salir el MISMO. Solo se cambia si alguien cambia las reglas A
## PROPÓSITO, y entonces se dice.
const REFERENCIA_ENCENDIDAS := "c2be3f017db168b7350e586fcead62e467b0bf0e9dcabc3c251fd467cc417c97"
## Y con `encendidas = false`, el mismo recorrido.
const REFERENCIA_APAGADAS := "4320b48e8ce3019add068aedf42f152f0e8b5c62925c1dbe95cd71d1670179b8"

const LAS_CUATRO := [["mejoras", "cuenco", true], ["mejoras", "fuelle", true],
	["mejoras", "pabilo", true], ["mejoras", "tres_golpes", true]]

## Unas reglas con las siete en las ofertas (más `cambios`) y cada `mejora_actua` apuntada en `av`.
func _con_siete(nombre: String, av: Array, cambios: Array = []) -> ReglasNoche:
	var c := LAS_CUATRO.duplicate()
	c.append_array(cambios)
	var r := _con_mejoras(nombre, c)
	r.mejoras.mejora_actua.connect(func(m: String, cuanto: float) -> void: av.append([m, cuanto]))
	return r

## La que ofrece cada sitio, con la primera oferta recién abierta.
func _primera_oferta(nombre: String, cambios: Array) -> Dictionary:
	var r := _con_siete(nombre, [], cambios)
	_tocar(r)
	return r.mejoras.encendidos

## Una campanada que cumple hora (`_tocar` con mucho repique).
func _dar_hora(r: ReglasNoche) -> void:
	r.repique = (r.animas_por_hora - r.animas) * r.precio + 1.0
	_tocar(r)

## Un aviso, comparado con holgura en el número.
func _avisos_son(av: Array, quiere: Array) -> bool:
	if av.size() != quiere.size():
		return false
	for i in av.size():
		if av[i][0] != quiere[i][0] or not _cerca(float(av[i][1]), float(quiere[i][1]), 1e-6):
			return false
	return true

func _casos_cuatro_mejoras() -> void:
	_casos_reparto()
	_casos_libro_reparto()
	_casos_cuenco()
	_casos_fuelle()
	_casos_pabilo()
	_casos_tres_golpes()
	_casos_avisos()
	_casos_cuatro_al_azar()

func _casos_reparto() -> void:
	# --- Con las cuatro apagadas, lo de antes suceso a suceso, encendidas y apagadas.
	for on: bool in [true, false]:
		var n := Numeros.new()
		var bien := n.leer(_variante("b3_ref", [["mejoras", "encendidas", on],
			["mejoras", "fuelle_menos", 0.7], ["mejoras", "tercera_vale", 2.0]]))
		var res := _recorrido_encendidas(n)
		print("con las cuatro apagadas y encendidas = %s: %s · %s" % [on, res[0], res[1]])
		_comprobar("(B3) con las cuatro de aparte apagadas y encendidas = %s, 300 noches de 400 sucesos dan lo MISMO que el código de antes, suceso a suceso" % on,
			bien and res[0] == (REFERENCIA_ENCENDIDAS if on else REFERENCIA_APAGADAS), "%s · %s %s" % [n.error, res[0], res[1]])
		if on:
			_comprobar("(B3) ese recorrido coge mejoras, abre ofertas, cumple horas y apaga velas (prueba algo)",
				int(res[1]["cogidas"]) > 300 and int(res[1]["ofertas"]) > 300 and int(res[1]["horas"]) > 300
				and int(res[1]["apagadas"]) > 20, str(res[1]))
	# --- Las siete: cada sitio, la primera de su lista que no lleves; con cuatro, ninguna más.
	var r := _con_siete("b3_reparto", [])
	_tocar(r)
	var vistas: Array = [r.mejoras.encendidos.duplicate()]
	for con: String in ["estacion", "gusano", "lapidas", "estacion"]:
		if con == "lapidas":
			_golpe_m(r, "banco", 0)
		else:
			r.completa_rail(con)
		_dar_hora(r)
		vistas.append(r.mejoras.encendidos.duplicate())
	var quiere: Array = [{"coro": "braseros", "catacumba": "vela", "lapidas": "lapidas"},
		{"coro": "fuelle", "catacumba": "vela", "lapidas": "lapidas"},
		{"coro": "fuelle", "catacumba": "pabilo", "lapidas": "lapidas"},
		{"coro": "fuelle", "catacumba": "pabilo", "lapidas": "cuenco"}, {}]
	_comprobar("(B3) el reparto: el CORO da braseros y luego fuelle; la CATACUMBA vela y luego pabilo; las LÁPIDAS lápidas y luego cuenco",
		vistas == quiere, str(vistas))
	_comprobar("(B3) caben cuatro: con cuatro cogidas (y tres sin coger), una hora más no abre oferta ni deja nada en cola",
		MejorasNoche.CABEN == 4 and r.mejoras.cogidas == ["braseros", "vela", "lapidas", "fuelle"]
		and r.mejoras.ofertas_hechas == 4 and r.mejoras.ofertas_en_cola == 0 and r.mejoras.quedan().is_empty()
		and r.mejoras.encendidos.is_empty(), _estado_m(r))
	# --- Las que se quedaron sin coger, para el cartel del final: también con cuatro cogidas.
	var faltan: Array = r.mejoras.sin_coger()
	r.apagar_ya()
	_comprobar("(23-dic) sin_coger, con las siete y cuatro cogidas: las tres que faltan, en su orden, y al acabar la noche también",
		faltan == ["cuenco", "pabilo", "tres_golpes"] and Array(r.mejoras.sin_coger()) == faltan,
		"%s · acabada %s" % [faltan, r.mejoras.sin_coger()])
	r.reiniciar()
	r.mejoras.cerradas.assign(["fuelle", "vela"])
	r.mejoras.poner("lapidas")
	_comprobar("(23-dic) sin_coger no nombra las que esta noche no podían salir por el libro",
		Array(r.mejoras.sin_coger()) == ["braseros", "cuenco", "pabilo", "tres_golpes"], str(r.mejoras.sin_coger()))
	r = _con_mejoras("b3_sin_coger", [["mejoras", "lapidas", false]])
	var de_serie := Array(r.mejoras.sin_coger())
	r.mejoras.poner("vela")
	_comprobar("(23-dic) sin_coger no nombra las de línea en false, ni la que llevas",
		de_serie == ["braseros", "vela"] and Array(r.mejoras.sin_coger()) == ["braseros"], "%s · %s" % [de_serie, r.mejoras.sin_coger()])
	# --- Las quitadas dejan paso a la siguiente; sin ninguna, el sitio no se enciende.
	for t: Array in [
			["sin braseros", ["braseros"], {"coro": "fuelle", "catacumba": "vela", "lapidas": "lapidas"}],
			["sin braseros ni fuelle", ["braseros", "fuelle"], {"coro": "tres_golpes", "catacumba": "vela", "lapidas": "lapidas"}],
			["sin vela", ["vela"], {"coro": "braseros", "catacumba": "pabilo", "lapidas": "lapidas"}],
			["sin lápidas", ["lapidas"], {"coro": "braseros", "catacumba": "vela", "lapidas": "cuenco"}],
			["sin vela ni pabilo", ["vela", "pabilo"], {"coro": "braseros", "lapidas": "lapidas"}],
			["sin ninguna de las lápidas ni del coro", ["lapidas", "cuenco", "braseros", "fuelle", "tres_golpes"], {"catacumba": "vela"}]]:
		var c: Array = []
		for m: String in t[1]:
			c.append(["mejoras", m, false])
		var sale := _primera_oferta("b3_quitadas", c)
		_comprobar("(B3) la primera oferta %s" % t[0], sale == t[2], "%s (se esperaba %s)" % [sale, t[2]])
	# --- La cola: un primer toque que cumple muchas horas deja tres esperando (caben cuatro).
	r = _con_siete("b3_cola", [])
	r.repique = 1.0e7
	_tocar(r)
	var en_cola: Array = [r.mejoras.ofertas_en_cola]
	r.completa_rail("estacion")
	en_cola.append(r.mejoras.ofertas_en_cola)
	r.completa_rail("estacion")
	en_cola.append(r.mejoras.ofertas_en_cola)
	r.completa_rail("estacion")
	en_cola.append(r.mejoras.ofertas_en_cola)
	var sin_coro := r.mejoras.encendidos.duplicate()
	r.completa_rail("gusano")
	_comprobar("(B3) un toque con muchas horas deja tres ofertas en cola; se abren una tras otra y a la cuarta mejora se acaba",
		r.horas_cumplidas > 5 and en_cola == [3, 2, 1, 0] and sin_coro == {"catacumba": "vela", "lapidas": "lapidas"}
		and r.mejoras.cogidas == ["braseros", "fuelle", "tres_golpes", "vela"] and r.mejoras.encendidos.is_empty()
		and r.mejoras.ofertas_hechas == 4, "en cola %s · sin coro %s · %s" % [en_cola, sin_coro, _estado_m(r)])

func _casos_libro_reparto() -> void:
	var r := _con_siete("b3_libro", [])
	var m = r.mejoras
	_comprobar("(B3) sin libro no hay nada que apuntar del reparto", not m.hay_reparto() and Array(m.reparto()) == ["", ""], str(m.reparto()))
	m.cerradas.assign(["braseros", "fuelle", "tres_golpes", "lapidas"])
	r.reiniciar()
	_tocar(r)
	_comprobar("(B3) las cerradas no salen (el CORO, con las tres cerradas, no se enciende) y otra noche no las olvida",
		m.encendidos == {"catacumba": "vela", "lapidas": "cuenco"}, _estado_m(r))
	m.cerradas.assign([])
	m.primero.assign(["tres_golpes", "cuenco"])
	r.reiniciar()
	r.poner_en_saque(false)
	_tocar(r)
	var con_primero: Dictionary = m.encendidos.duplicate()
	r.completa_rail("estacion")
	_dar_hora(r)
	_comprobar("(B3) las de `primero` van delante en su sitio, y cogida una, su sitio sigue con su lista",
		con_primero == {"coro": "tres_golpes", "catacumba": "vela", "lapidas": "cuenco"}
		and m.encendidos == {"coro": "braseros", "catacumba": "vela", "lapidas": "cuenco"}, "%s · %s" % [con_primero, _estado_m(r)])
	m.cerradas.assign(["tres_golpes"])
	r.reiniciar()
	_tocar(r)
	_comprobar("(B3) si una está cerrada y la primera a la vez, no sale", m.encendidos.get("coro", "") == "braseros", _estado_m(r))
	_comprobar("(B3) lo que se apunta del reparto", m.hay_reparto() and Array(m.reparto()) == ["tres_golpes", "tres_golpes+cuenco"],
		str(m.reparto()))
	var otra := _con_siete("b3_libro2", [])
	otra.mejoras.poner_reparto(m.reparto()[0], m.reparto()[1])
	var vacia := _con_siete("b3_libro3", [])
	vacia.mejoras.poner_reparto("", "")
	_comprobar("(B3) y se vuelve a leer igual", otra.mejoras.cerradas == m.cerradas and otra.mejoras.primero == m.primero
		and vacia.mejoras.cerradas.is_empty() and vacia.mejoras.primero.is_empty(), "%s %s" % [otra.mejoras.cerradas, otra.mejoras.primero])
	r = _con_mejoras("b3_libro4")
	r.mejoras.primero.assign(["fuelle"])
	_tocar(r)
	_comprobar("(B3) `primero` no hace salir una mejora con su línea en false", r.mejoras.encendidos.get("coro", "") == "braseros", _estado_m(r))

func _casos_cuenco() -> void:
	var av: Array = []
	var r := _con_siete("b3_cuenco", av, [["mejoras", "lapidas", false]])
	_tocar(r)
	r.repique = 10000.0
	r.drena()
	var sin := r.repique
	_golpe_m(r, "banco", 0)
	var lleno_al_coger: bool = r.mejoras.tiene("cuenco") and r.mejoras.cuenco_lleno
	var avisos_coger := av.size()
	var der: Array = []
	r.derramado.connect(func(p: float) -> void: der.append(p))
	r.repique = 10000.0
	r.vela = 100.0
	var derramado0 := r.repique_derramado
	r.drena()
	_comprobar("(B3 cuenco) se llena al cogerlo; la primera bola perdida no le quita nada a la campana y la vela paga lo suyo",
		sin == 5000.0 and lleno_al_coger and avisos_coger == 0 and r.repique == 10000.0 and r.vela == 96.0
		and der == [0.0] and r.repique_derramado == derramado0 and not r.mejoras.cuenco_lleno and r.drenajes == 2
		and _avisos_son(av, [["cuenco", 5000.0]]),
		"sin él %s · al cogerlo %s · repique %s · vela %s · derramado %s · avisos %s" % [sin, lleno_al_coger, r.repique, r.vela, der, av])
	r.drena()
	_comprobar("(B3 cuenco) la segunda bola perdida derrama lo de siempre (el derrame vuelve a su número)",
		r.repique == 5000.0 and r.derrame == 0.5 and der == [0.0, 5000.0] and av.size() == 1,
		"repique %s · derrame %s · %s" % [r.repique, r.derrame, der])
	av.clear()
	_tocar(r)
	var lleno := r.mejoras.cuenco_lleno
	_tocar(r)
	var avisos_toque := av.duplicate(true)
	r.repique = 0.0
	r.drena()
	_comprobar("(B3 cuenco) cada campanada lo llena (y si ya estaba lleno no avisa otra vez); perder la bola lo gasta aunque la campana esté vacía",
		lleno and _avisos_son(avisos_toque, [["cuenco", 0.0]]) and not r.mejoras.cuenco_lleno
		and _avisos_son(av, [["cuenco", 0.0], ["cuenco", 0.0]]), "%s · %s" % [avisos_toque, av])
	# Lo que estaba a medias se pierde igual, y armada se queda armada.
	_tocar(r)
	r.avanzar(5.0)
	r.entra_rail("orbita", 9.0)
	r.drena()
	var media := r.llena_por == ""
	_tocar(r)
	r.avanzar(5.0)
	_armar(r)
	r.drena()
	_comprobar("(B3 cuenco) con él, perder la bola corta la carga a medias y deja la campana armada, como siempre", media and r.armada, "")
	_tocar(r)
	var lleno_antes := r.mejoras.cuenco_lleno
	r.reiniciar()
	_comprobar("(B3 cuenco) otra noche empieza sin él, aunque esta acabara con él lleno",
		lleno_antes and not r.mejoras.cuenco_lleno and not r.mejoras.tiene("cuenco"), "lleno antes %s · %s" % [lleno_antes, _estado_m(r)])
	# La bola que apaga la vela: el cuenco se gasta, pero no hay noche que salvar y no avisa.
	av = []
	r = _con_siete("b3_cuenco_fin", av)
	r.mejoras.poner("cuenco")
	r.repique = 9000.0
	r.vela = 2.0
	r.vela_apagada.connect(func() -> void: av.append(["vela apagada", 0.0]))
	r.drena()
	_comprobar("(23-dic cuenco) si esa bola apaga la vela, no avisa de que ha salvado nada con la noche acabada",
		r.terminada and not r.mejoras.cuenco_lleno and _avisos_son(av, [["vela apagada", 0.0]]), str(av))
	r = _con_mejoras("b3_cuenco_sin")
	r.repique = 10000.0
	_tocar(r)
	r.repique = 10000.0
	r.drena()
	_comprobar("(B3 cuenco) sin cogerlo, se derrama lo de siempre y no se llena", r.repique == 5000.0 and not r.mejoras.cuenco_lleno, "%s" % r.repique)

## Lo que carga una entrada de cociente 0,3 con el fuelle puesto; y los avisos.
func _carga_con_fuelle(menos: float, pide: float, limpio: float = 0.3) -> Array:
	var av: Array = []
	var r := _con_siete("b3_fuelle_n", av, [["mejoras", "fuelle_menos", menos], ["campana", "carga_entradas", pide]])
	r.mejoras.poner("fuelle")
	r.entra_rail("orbita", limpio)
	return [r.carga, av]

func _casos_fuelle() -> void:
	# De verdad: lo da el CORO, y vale desde la entrada siguiente.
	var av: Array = []
	var r := _con_siete("b3_fuelle", av, [["mejoras", "braseros", false]])
	_tocar(r)
	r.avanzar(5.0)
	r.entra_rail("estacion", 0.16)
	var antes := r.carga
	r.completa_rail("estacion")
	var al_coger := r.carga
	r.entra_rail("orbita", 0.3)
	_comprobar("(B3 fuelle) la entrada del CORO que lo da carga lo de siempre (0,16 de 1,6); la siguiente, como si pidiera 0,6",
		_cerca(antes, 0.1) and al_coger == antes and r.mejoras.tiene("fuelle") and _cerca(r.carga, 0.6)
		and _avisos_son(av, [["fuelle", 0.5 - 0.1875]]), "%s · %s · %s · %s" % [antes, al_coger, r.carga, av])
	r.entra_rail("orbita", 0.3)
	av.clear()
	r.completa_rail("orbita")
	r.entra_rail("cometa", 0.3)
	_comprobar("(B3 fuelle) llena y armada, la campana no carga más y el fuelle no avisa", r.armada and r.carga == 1.0 and av.is_empty(), str(av))
	for t: Array in [[1.0, 1.6, 0.6], [0.5, 1.6, 1.1], [2.0, 1.6, 0.5], [1.5, 2.1, 0.6], [2.0, 0.8, 0.5], [1.0, 0.4, 0.4], [0.0, 1.6, 1.6]]:
		var x := _carga_con_fuelle(t[0], t[1], 0.1)
		var de_mas: float = 0.1 / float(t[2]) - 0.1 / float(t[1])
		_comprobar("(B3 fuelle) con carga_entradas %s y fuelle_menos %s, la campana pide %s (nunca menos de 0,5 por el fuelle)" % [t[1], t[0], t[2]],
			_cerca(float(x[0]), 0.1 / float(t[2])) and (_avisos_son(x[1], [["fuelle", de_mas]]) if de_mas > 0.0 else (x[1] as Array).is_empty()),
			"carga %s · avisos %s" % [x[0], x[1]])
	# Lo que multiplica cada raíl en [carga] vale también con el fuelle.
	r = _con_siete("b3_fuelle_altar", [], [["carga", "altar", 2.0]])
	r.mejoras.poner("fuelle")
	r.entra_rail("altar", 0.1)
	_comprobar("(23-dic fuelle) con «altar = 2» en [carga], el ALTAR carga el doble también con el fuelle: 0,2 de 0,6",
		_cerca(r.carga, 0.2 / 0.6), "%s" % r.carga)
	# Con 0, ni un bit de diferencia.
	var igual := true
	for i in 10:
		var c := 0.013 + 0.0713 * float(i)
		igual = igual and float(_carga_con_fuelle(0.0, 1.6, c)[0]) == c / 1.6
	_comprobar("(B3 fuelle) con fuelle_menos = 0 la carga es exactamente la de siempre", igual, "")
	# La frase dice lo que de verdad quita.
	r = _con_siete("b3_fuelle_frase", [], [["mejoras", "fuelle_menos", 2.0]])
	var f1: String = r.mejoras.frase_de("fuelle")
	r = _con_siete("b3_fuelle_frase0", [], [["campana", "carga_entradas", 0.4]])
	var f2: String = r.mejoras.frase_de("fuelle")
	_comprobar("(B3 fuelle) la frase dice lo que de verdad quita, con el suelo: 1,1 con «2»; igual si ya pedía menos de media",
		f1 == "CAMPANA LLENA CON 1,1 RAÍLES MENOS" and f2 == "LA CAMPANA SE LLENA IGUAL", "%s · %s" % [f1, f2])

func _casos_pabilo() -> void:
	var av: Array = []
	var r := _con_siete("b3_pabilo", av, [["mejoras", "vela", false]])
	_tocar(r)
	r.avanzar(5.0)
	r.entra_rail("gusano", 1.0)
	r.vela = 100.0
	r.avanzar(1.0)
	var sin := r.vela
	r.completa_rail("gusano")
	r.avanzar(1.0)
	_comprobar("(B3 pabilo) sin él la vela arde en el raíl; en el que lo da, también; y fuera de un raíl, siempre",
		sin == 99.0 and r.mejoras.tiene("pabilo") and r.vela == 98.0 and av.is_empty(), "%s · %s · %s" % [sin, r.vela, av])
	var reloj0 := r.reloj
	var juego0 := r.reloj_juego
	r.entra_rail("orbita", 1.0)
	var guarda := r.mejoras.pabilo_guarda
	r.avanzar(0.75)
	r.avanzar(0.75)
	_comprobar("(B3 pabilo) de que entra en un raíl a que lo completa la vela no arde, y el tiempo sigue contando",
		guarda and r.vela == 98.0 and _cerca(r.reloj - reloj0, 1.5) and _cerca(r.reloj_juego - juego0, 1.5)
		and not r.en_saque and _avisos_son(av, [["pabilo", 0.0]]) and _cerca(r.mejoras.pabilo_ahorrado, 1.5),
		"vela %s · reloj +%s · juego +%s · en el saque %s · %s" % [r.vela, r.reloj - reloj0, r.reloj_juego - juego0, r.en_saque, av])
	r.completa_rail("orbita")
	r.avanzar(1.0)
	var v_out := r.vela
	r.entra_rail("escalinata", 0.2)
	r.avanzar(1.0)
	r.falla_rail("escalinata")
	r.avanzar(1.0)
	var v_fail := r.vela
	r.entra_rail("orbita", 1.0)
	r.avanzar(1.0)
	r.drena()
	r.avanzar(1.0)
	_comprobar("(B3 pabilo) completarlo, fallarlo o perder la bola: la vela vuelve a arder",
		v_out == 97.0 and v_fail == 96.0 and r.vela == 91.0 and not r.mejoras.pabilo_guarda, "%s · %s · %s" % [v_out, v_fail, r.vela])
	r.entra_rail("lanzadera", 1.0)
	var saque_no := not r.mejoras.pabilo_guarda
	r.entra_rail("orbita", 1.0)
	r.saque()
	_comprobar("(B3 pabilo) el saque no es un raíl, y sacar bola nueva lo corta", saque_no and not r.mejoras.pabilo_guarda, "")
	# El tope, de golpe y a tics, y una entrada nueva lo vuelve a contar.
	r.poner_en_saque(false)
	r.vela = 100.0
	r.entra_rail("orbita", 1.0)
	r.avanzar(10.0)
	var de_golpe := r.vela
	r.vela = 100.0
	r.entra_rail("orbita", 1.0)
	for i in 1200:
		r.avanzar(1.0 / 120.0)
	var a_tics := r.vela
	var topes := r.mejoras.pabilo_topes
	r.vela = 100.0
	r.entra_rail("orbita", 1.0)
	r.avanzar(6.0)
	r.entra_rail("cometa", 1.0)
	r.avanzar(6.0)
	_comprobar("(B3 pabilo) si un raíl no avisa de su final, a los 8 s la vela vuelve a arder (de golpe y a tics); otra entrada cuenta desde cero",
		_cerca(de_golpe, 98.0) and _cerca(a_tics, 98.0, 0.02) and topes == 2 and r.vela == 100.0 and r.mejoras.pabilo_guarda,
		"de golpe %s · a tics %s · topes %d · dos entradas %s" % [de_golpe, a_tics, topes, r.vela])
	# Con la bola en el saque no arde ni gasta el tope; la campana suena y se calla igual.
	r.poner_en_saque(true)
	r.avanzar(3.0)
	r.poner_en_saque(false)
	r.avanzar(2.0)
	_comprobar("(B3 pabilo) el tiempo en el saque no gasta el tope", r.vela == 100.0, "%s" % r.vela)
	_tocar(r)
	r.entra_rail("orbita", 1.0)
	r.avanzar(4.0)
	_comprobar("(B3 pabilo) guardando la vela, la campana deja de sonar a su hora", r.sonando == 0.0 and r.mejoras.pabilo_guarda, "%s" % r.sonando)
	r.mejoras.cerrar()
	_comprobar("(B3 pabilo) al acabar la noche deja de guardar", not r.mejoras.pabilo_guarda, "")
	r.entra_rail("orbita", 1.0)
	var con_cuentas: Array = [r.mejoras.pabilo_guarda, r.mejoras.pabilo_ahorrado > 0.0, r.mejoras.pabilo_topes > 0]
	r.reiniciar()
	_comprobar("(23-dic pabilo) otra noche empieza sin guardar la vela y con sus cuentas a cero, aunque esta acabara guardándola",
		con_cuentas == [true, true, true] and not r.mejoras.pabilo_guarda and r.mejoras.pabilo_ahorrado == 0.0
		and r.mejoras.pabilo_topes == 0, "antes %s · ahora %s %s %s" % [con_cuentas, r.mejoras.pabilo_guarda,
		r.mejoras.pabilo_ahorrado, r.mejoras.pabilo_topes])
	# La vela sin encender: nada que guardar, y se enciende sola a su hora.
	r = _con_siete("b3_pabilo_apagada", [])
	r.encendida = false
	r.mejoras.poner("pabilo")
	r.entra_rail("orbita", 1.0)
	var nada := r.mejoras.pabilo_guarda
	r.avanzar(31.0)
	_comprobar("(B3 pabilo) con la vela sin encender no guarda nada y la vela se enciende sola a los 30 s",
		not nada and r.encendida and r.vela == 169.0, "%s · %s · %s" % [nada, r.encendida, r.vela])

func _casos_tres_golpes() -> void:
	var av: Array = []
	var r := _con_siete("b3_tres", av, [["mejoras", "braseros", false], ["mejoras", "fuelle", false]])
	_tocar(r)
	_armar(r)
	r.completa_rail("estacion")
	var cuenta: Array = [r.mejoras.golpes_tres]
	var coge_y_toca := r.toques == 2 and r.mejoras.tiene("tres_golpes")
	var soltados: Array = []
	r.campana_tocada.connect(func(_c: String, s: float, _g: float) -> void: soltados.append([s, r.mejoras.golpes_tres]))
	for i in 7:
		r.repique = 0.0
		_tocar(r)
		cuenta.append(r.mejoras.golpes_tres)
	# Cada campanada suelta lo que pagan los dos raíles (GALERÍA 1500 y TOBOGÁN 1200).
	var s: Array = []
	for x: Array in soltados:
		s.append(x[0])
	_comprobar("(B3 tres golpes) la campanada del CORO que los da no cuenta; de las siguientes, la tercera y la sexta valen el triple; la cuenta va 1, 2, 0",
		coge_y_toca and cuenta == [0, 1, 2, 0, 1, 2, 0, 1] and s == [2700.0, 2700.0, 8100.0, 2700.0, 2700.0, 8100.0, 2700.0]
		and _avisos_son(av, [["tres_golpes", 5400.0], ["tres_golpes", 5400.0]]), "cuenta %s · soltados %s · avisos %s" % [cuenta, s, av])
	# Las cuentas cuadran, y la vela recibe el triple.
	r = _con_siete("b3_tres_cuentas", [])
	r.mejoras.poner("tres_golpes")
	r.mejoras.golpes_tres = 2
	_golpe_m(r, "banco", 1)
	r.drena()
	r.vela = 10.0
	r.encendida = true
	var dio := _tocar(r)
	_comprobar("(B3 tres golpes) la tercera da el triple de vela, y lo sumado sigue siendo lo soltado más lo derramado más lo que queda",
		_cerca(dio, 3.0 * (1250.0 + 2700.0) / 180.0) and _cerca(r.repique_sumado, r.repique_soltado + r.repique_derramado + r.repique)
		and _cerca(r.repique_soltado, 11850.0), "dio %s · sumado %s · soltado %s · derramado %s" % [dio, r.repique_sumado, r.repique_soltado, r.repique_derramado])
	av = []
	r = _con_siete("b3_tres_uno", av, [["mejoras", "tercera_vale", 1.0]])
	r.mejoras.poner("tres_golpes")
	r.mejoras.golpes_tres = 2
	_tocar(r)
	_comprobar("(B3 tres golpes) con tercera_vale = 1 la tercera vale lo de siempre y no avisa",
		r.repique_soltado == 2700.0 and av.is_empty() and r.mejoras.golpes_tres == 0, "%s · %s" % [r.repique_soltado, av])
	var h := _con_siete("b3_tres_tope", [], [["horas", "precio_hora_1", 1.0], ["horas", "animas_por_hora", 1.0], ["horas", "subida", 1.0]])
	h.mejoras.poner("tres_golpes")
	h.mejoras.golpes_tres = 2
	_tocar(h)
	_comprobar("(23-dic tres golpes) con horas casi gratis, la tercera campanada tampoco cumple más de 100 de una vez",
		h.horas_cumplidas == 100, "%d horas" % h.horas_cumplidas)
	r.mejoras.golpes_tres = 2
	r.reiniciar()
	_comprobar("(B3 tres golpes) otra noche empieza la cuenta a cero", r.mejoras.golpes_tres == 0, "")

## Lo que avisan las tres de siempre al hacer lo suyo, y que sin ellas no avisa nadie.
func _casos_avisos() -> void:
	var av: Array = []
	var r := _con_siete("b3_avisos", av)
	r.encendida = true
	for i in 3:
		_golpe_m(r, "bumper", "", BRASERO)
		_golpe_m(r, "diana", 0, BRASERO)
	_golpe_m(r, "banco", 0)
	r.entra_rail("orbita", 0.3)
	r.drena()
	_comprobar("(B3) sin llevar ninguna, `mejora_actua` no sale nunca", av.is_empty(), str(av))
	for m: String in ["braseros", "lapidas", "vela"]:
		r.mejoras.poner(m)
	r.vela = 100.0
	for i in 3:
		_golpe_m(r, "bumper", "", BRASERO)
	for i in 3:
		_golpe_m(r, "diana", 0, BRASERO)
	_golpe_m(r, "banco", 0)
	r.vela = r.vela_tope
	_golpe_m(r, "banco", 1)
	_comprobar("(B3) `mejora_actua` de las de siempre: cada brasero de más, cada lápida de más, la fila doble y la vela que entra (en su tope, no)",
		_avisos_son(av, [["braseros", 100.0], ["braseros", 200.0], ["lapidas", 250.0], ["lapidas", 500.0],
			["lapidas", 2500.0], ["vela", 12.0]]), str(av))

## Con las siete, 300 noches al azar: lo que tiene que ser verdad siempre, y que la misma
## noche dos veces da lo mismo (lo que hace falta para repetir una grabación).
func _casos_cuatro_al_azar() -> void:
	var n := Numeros.new()
	n.leer(_variante("b3_siete", [["mejoras", "encendidas", true]] + LAS_CUATRO))
	var a := _recorrido_encendidas(n, 60)
	var b := _recorrido_encendidas(n, 60)
	_comprobar("(B3) con las siete, el mismo recorrido (60 noches) dos veces da lo mismo: no hay azar en las reglas",
		a[0] == b[0] and int(a[1]["cogidas"]) > 60, "%s · %s · %s" % [a[0], b[0], a[1]])
	var mal := PackedStringArray()
	var vistas := {}
	var llenas := 0
	for noche in 300:
		var rng := RandomNumberGenerator.new()
		rng.seed = SEMILLA + 9000 + noche
		var r: ReglasNoche = ReglasNoche.new()
		r.aplicar(n)
		r.precio_hora_1 = 40.0
		r.vela_inicial = 200.0
		r.reiniciar()
		r.poner_en_saque(false)
		r.mejoras.mejora_actua.connect(func(m: String, cuanto: float) -> void:
			vistas[m] = int(vistas.get(m, 0)) + 1
			if not r.mejoras.tiene(m) or cuanto < 0.0:
				mal.append("noche %d: avisa %s (%s) sin llevarla" % [noche, m, cuanto]))
		var dentro := false
		for paso in 400:
			var que := rng.randf()
			var vela0 := r.vela
			var guarda: bool = r.mejoras.pabilo_guarda
			if que < 0.25:
				r.avanzar(rng.randf_range(0.01, 1.0))
				if guarda and r.vela != vela0 and r.mejoras.pabilo_topes == 0:
					mal.append("noche %d paso %d: arde guardada (%s → %s)" % [noche, paso, vela0, r.vela])
			elif que < 0.5:
				var tipo: String = ["bumper", "diana", "banco", "bumper"][rng.randi() % 4]
				_golpe_m(r, tipo, rng.randi() % 2, BRASERO)
			elif que < 0.72:
				r.entra_rail(["estacion", "gusano", "orbita", "cometa"][rng.randi() % 4], rng.randf_range(0.3, 1.6))
				dentro = true
			elif que < 0.95:
				var nombre: String = ["estacion", "gusano", "orbita", "cometa"][rng.randi() % 4]
				if r.llena_por != "":
					nombre = r.llena_por
				if rng.randf() < 0.85:
					r.completa_rail(nombre)
				else:
					r.falla_rail(nombre)
				dentro = false
			else:
				r.drena()
				dentro = false
			if r.mejoras.pabilo_guarda and not dentro:
				mal.append("noche %d paso %d: el pabilo guarda fuera de un raíl" % [noche, paso])
			if r.derrame != 0.5 or r.en_saque:
				mal.append("noche %d paso %d: derrame %s · en el saque %s" % [noche, paso, r.derrame, r.en_saque])
			if r.mejoras.cogidas.size() > 4 or r.mejoras.golpes_tres > 2:
				mal.append("noche %d paso %d: %s" % [noche, paso, _estado_m(r)])
			var falta := absf(r.repique_sumado - r.repique_soltado - r.repique_derramado - r.repique)
			if falta > 1.0e-6 * maxf(r.repique_sumado, 1.0):
				mal.append("noche %d paso %d: las cuentas del repique no cuadran por %s" % [noche, paso, falta])
			if r.terminada:
				break
		llenas += 1 if r.mejoras.cogidas.size() == 4 else 0
	print("con las siete: 300 noches al azar · con cuatro cogidas %d · avisos %s" % [llenas, vistas])
	_comprobar("(B3) con las siete, 300 noches al azar: las cuentas del repique cuadran, el derrame y el saque vuelven a su sitio, nunca más de cuatro, el pabilo solo dentro de un raíl",
		mal.is_empty(), "%d; los primeros: %s" % [mal.size(), "; ".join(mal.slice(0, 4))])
	_comprobar("(B3) y en esas noches han hecho algo las siete, y se han llenado las cuatro alguna vez",
		vistas.size() == 7 and llenas > 30, "%d · %s" % [llenas, vistas])

## El recorrido de la comprobación de arriba: 300 noches de 400 sucesos, de todos los que
## llegan a las reglas (también fallar un raíl y entrar y salir del saque), con el estado,
## las señales y las mejoras después de CADA suceso. Solo usa lo que ya tenía el código de
## antes, para poder lanzarlo sobre él. No se toca sin volver a sacar la referencia.
## (`misiones` y la cuenta del libro son de después y no entran en el resumen. `cera`, tampoco:
## con 0 o más, cada noche empieza además con `empezar_con`, como en el juego.)
func _recorrido_encendidas(n: Numeros, noches: int = 300, misiones: String = "", cera: int = -1) -> Array:
	var h := HashingContext.new()
	h.start(HashingContext.HASH_SHA256)
	var cuenta := {"cogidas": 0, "ofertas": 0, "toques": 0, "horas": 0, "apagadas": 0}
	var libro := {"misiones": 0, "cera": 0, "noches": 0}
	for noche in noches:
		var rng := RandomNumberGenerator.new()
		rng.seed = 22122026 + noche
		var x: ReglasNoche = ReglasNoche.new()
		if misiones != "":
			x.ruta_misiones = misiones
		x.aplicar(n)
		if noche % 2 == 1:
			x.precio_hora_1 = 20.0
		x.alba_termina = noche % 4 >= 2
		x.reiniciar()
		if cera >= 0:
			x.empezar_con({"cera": cera})
		x.poner_en_saque(false)
		var sig: Array = []
		_grabar(x, sig)
		if x.mejoras != null:
			x.mejoras.oferta_abierta.connect(func(num: int) -> void: sig.append(["oferta", num]))
			x.mejoras.mejora_cogida.connect(func(m: String, s: String) -> void: sig.append(["cogida", m, s]))
			x.mejoras.vela_de_fila_dada.connect(func(e: float, v: float) -> void: sig.append(["fila", e, v]))
		var tope_dt := 1.5 if noche % 3 == 2 else 0.4
		for paso in 400:
			var r := rng.randf()
			var suma := 0.0
			if r < 0.25:
				x.avanzar(rng.randf_range(1.0 / 120.0, tope_dt))
			elif r < 0.55:
				var tipo: String = ["bumper", "bumper", "sling", "diana", "diana", "banco", "torno", "sarcofago"][rng.randi() % 8]
				var dato: Variant = ["", 0, 1, 2, 0, 0][rng.randi() % 6]
				var donde := Vector2(160.0, 742.0) if rng.randf() < 0.7 else Vector2(200.0, 262.0)
				x.pieza = ReglasNoche.clave_de(tipo, dato, donde)
				x.banco_golpe = ReglasNoche.banco_de(tipo, dato)
				suma = x.golpe(tipo)
				x.pieza = ""
				x.banco_golpe = -1
			elif r < 0.86:
				var nombre: String = ["estacion", "gusano", "orbita", "cometa", "escalinata", "altar", "bajada",
					"lanzadera"][rng.randi() % 8]
				if x.llena_por != "" and rng.randf() < 0.5:
					nombre = x.llena_por
				if r < 0.67:
					x.entra_rail(nombre, rng.randf_range(0.2, 1.8))
				elif r < 0.81:
					x.completa_rail(nombre)
				else:
					x.falla_rail(nombre)
			elif r < 0.91:
				x.toca_pala()
			elif r < 0.94:
				x.drena()
			elif r < 0.96:
				x.saque()
			else:
				x.poner_en_saque(rng.randf() < 0.2)
			var m: Array = []
			if x.mejoras != null:
				m = [x.mejoras.encendidos, x.mejoras.cogidas, x.mejoras.velas_dadas, x.mejoras.racha_braseros,
					x.mejoras.tumbadas, x.mejoras.ofertas_hechas, x.mejoras.ofertas_en_cola]
			h.update(var_to_str([suma, x.vela, x.repique, x.carga, x.armada, x.sonando, x.animas, x.precio,
				x.horas_cumplidas, x.alba, x.terminada, x.encendida, x.toques, x.drenajes, x.llena_por, x.en_saque,
				x.reloj, x.reloj_juego, x.repique_sumado, x.repique_soltado, x.repique_derramado, x.mayor_toque,
				x.mayor_toque_s, x.toques_mismo_rail, sig, m]).to_utf8_buffer())
			sig.clear()
		if x.mejoras != null:
			cuenta["cogidas"] += x.mejoras.cogidas.size()
			cuenta["ofertas"] += x.mejoras.ofertas_hechas
		cuenta["toques"] += x.toques
		cuenta["horas"] += x.horas_cumplidas
		cuenta["apagadas"] += 1 if x.terminada else 0
		if x.libro != null:
			libro["noches"] += 1
			libro["misiones"] += 1 if x.libro.cobrada != "" else 0
			libro["cera"] += x.libro.cera_noche
	return [h.finish().hex_encode(), cuenta, libro]

# --- (22-dic, B5a) EL LIBRO dentro de las reglas: no cambia la noche

## Unas misiones de prueba (las de `misiones.cfg` cambian de números). Lo demás del libro lo
## mira `sonda_libro.gd`.
const MISIONES_DE_PRUEBA := "[campanas]\nclase = campanadas_en\ncuantas = 3\nsegundos = 90\nfacil_cuantas = 2\nmejora = tres_golpes\n" \
	+ "[filas]\nclase = filas_en\ncuantas = 2\nsegundos = 30\nfacil_segundos = 60\ncera = 2\n" \
	+ "[braseros]\nclase = braseros_seguidos\ncuantas = 6\nfacil_cuantas = 3\ncera = 1\n"

func _casos_libro() -> void:
	var misiones := _escribir("b5a_misiones", MISIONES_DE_PRUEBA)
	# Con el libro ENCENDIDO, la noche es la de antes del libro, suceso a suceso: las MISMAS
	# referencias fijas. (Aquí nadie llama a `empezar_con`: qué mejoras salen es aparte.)
	for on: bool in [true, false]:
		var n := Numeros.new()
		var bien := n.leer(_variante("b5a_libro", [["mejoras", "encendidas", on], ["libro", "encendido", true]]))
		var res := _recorrido_encendidas(n, 300, misiones)
		print("con el libro encendido y las mejoras %s: %s · %s · libro %s" % ["encendidas" if on else "apagadas", res[0], res[1], res[2]])
		_comprobar("(B5a) con el libro encendido y mejoras = %s, 300 noches de 400 sucesos dan la MISMA noche que el código de antes" % on,
			bien and res[0] == (REFERENCIA_ENCENDIDAS if on else REFERENCIA_APAGADAS), "%s · %s %s" % [n.error, res[0], res[1]])
		_comprobar("(B5a) y en ellas hay libro, se cumplen misiones y entra cera (prueba algo)", int(res[2]["noches"]) == 300
			and int(res[2]["misiones"]) > 100 and int(res[2]["cera"]) > 300, str(res[2]))
	# Apagado, con los demás números de [libro] cambiados: no hay libro, y la misma noche.
	var na := Numeros.new()
	na.leer(_variante("b5a_apagado", [["mejoras", "encendidas", true], ["libro", "a_la_vista", 1], ["libro", "facil_tras", 5],
		["libro", "dejar_cobra", false], ["libro", "linea", false]]))
	var ra := _recorrido_encendidas(na, 300, misiones)
	_comprobar("(B5a) con el libro apagado no hay libro, y sus otros números no cambian nada",
		ra[0] == REFERENCIA_ENCENDIDAS and int(ra[2]["noches"]) == 0, "%s · %s" % [ra[0], ra[2]])
	# `empezar_con` sin libro: la primera oferta es la de siempre, traiga lo que traiga la persona.
	var r := _con_siete("b5a_sin", [])
	r.mejoras.cerradas.assign(["vela"])
	r.empezar_con({"cera": 9, "por_estrenar": ["pabilo"]})
	_tocar(r)
	_comprobar("(B5a) sin libro, `empezar_con` deja las dos listas vacías y no hay nada que apuntar", r.libro == null
		and r.renglones_ini().is_empty() and r.mejoras.encendidos == {"coro": "braseros", "catacumba": "vela", "lapidas": "lapidas"},
		_estado_m(r))

# --- (23-dic, P1) LO QUE DESPIERTA LA CERA

## Unas reglas con libro (el de `MISIONES_DE_PRUEBA`) y los despertares encendidos, con la noche
## empezada como la empieza el juego por alguien con esa cera. Cada `despertar_actua`, en `av`.
func _con_cera(nombre: String, cera: int, cambios: Array = [], av: Array = []) -> ReglasNoche:
	var c: Array = [["libro", "encendido", true], ["libro", "despertares", true]]
	c.append_array(cambios)
	var n := Numeros.new()
	_comprobar("se lee «%s»" % nombre, n.leer(_variante(nombre, c)), n.error)
	var r: ReglasNoche = ReglasNoche.new()
	r.ruta_misiones = _escribir("b5a_misiones", MISIONES_DE_PRUEBA)
	r.aplicar(n)
	r.despertar_actua.connect(func(cual: String, entraron: float, valia: float) -> void:
		av.append([cual, entraron, valia]))
	r.reiniciar()
	r.empezar_con({"cera": cera})
	r.encendida = true
	r.poner_en_saque(false)
	return r

## Lo que los despertares dejan puesto al empezar.
func _como_empieza(r: ReglasNoche) -> Array:
	return [r.carga, r.animas, r.despiertos, r.cera_inicio]

## Solo ese despertar, con 1 de cera; los otros tres, lejos.
func _solo(cual: String) -> Array:
	var c: Array = []
	for d: String in ["campana", "anima", "doble", "regalo"]:
		c.append(["libro", "despierta_" + d, 1 if d == cual else 1000])
	return c

func _despertar_es(nombre: String, sale: Variant, debe: Variant) -> void:
	_comprobar("(P1 cera) " + nombre, sale == debe, "sale %s, debe %s" % [sale, debe])

func _casos_despertares() -> void:
	var nada: Array[String] = []
	var todos: Array[String] = ["campana", "anima", "doble", "regalo"]
	_despertar_a_quien(nada, todos)
	_despertar_empezar(nada, todos)
	_despertar_doble()
	_despertar_regalo()
	_despertar_vela_crece()
	_despertar_y_la_hora()
	# 9. APAGADO, llamando a `empezar_con` en cada noche con 99 de cera: las MISMAS referencias
	# fijas que sin llamarlo. Y con la línea encendida pero sin libro, también.
	var misiones := _escribir("b5a_misiones", MISIONES_DE_PRUEBA)
	for on: bool in [true, false]:
		var ref := REFERENCIA_ENCENDIDAS if on else REFERENCIA_APAGADAS
		for caso: Array in [["apagado y con libro", [["libro", "encendido", true], ["libro", "cera_prestada", 25]]],
				["encendido y sin libro", [["libro", "despertares", true], ["libro", "cera_prestada", 25]]]]:
			var c: Array = [["mejoras", "encendidas", on]]
			c.append_array(caso[1])
			var n := Numeros.new()
			var bien := n.leer(_variante("p1_recorrido", c))
			var res := _recorrido_encendidas(n, 300, misiones, 99)
			_comprobar("(P1 cera) %s, mejoras = %s: 300 noches empezadas con 99 de cera dan la MISMA noche que el código de antes" % [caso[0], on],
				bien and res[0] == ref, "%s · %s %s" % [n.error, res[0], res[1]])
	var ne := Numeros.new()
	ne.leer(_variante("p1_recorrido", [["mejoras", "encendidas", true], ["libro", "encendido", true], ["libro", "despertares", true]]))
	_comprobar("(P1 cera) y encendido y con libro, no (la comprobación de arriba prueba algo)",
		_recorrido_encendidas(ne, 300, misiones, 99)[0] != REFERENCIA_ENCENDIDAS)

## Casos 1, 2, 7 y 10: qué está despierto, y para quién.
func _despertar_a_quien(nada: Array[String], todos: Array[String]) -> void:
	# 1. APAGADO: ni con la prestada. Y no escribe: lo que hubiera en la noche se queda.
	var r := _con_cera("p1_apagado", 99, [["libro", "despertares", false], ["libro", "cera_prestada", 25]])
	_despertar_es("apagado, con 99 de cera y 25 prestada no despierta nada", _como_empieza(r), [0.0, 0.0, nada, 0])
	r.carga = 0.3
	r.animas = 7.0
	r.empezar_con({"cera": 99})
	r.dormir()
	_despertar_es("apagado, no se escribe ni la carga ni las ánimas", [r.carga, r.animas], [0.3, 7.0])
	# 2. CADA UMBRAL: justo, despierta; con uno menos, no.
	r = _con_cera("p1_serie", 0)
	_despertar_es("los umbrales de serie", r.umbral, {"campana": 1, "anima": 5, "doble": 12, "regalo": 25})
	for caso: Array in [["campana", 1], ["anima", 5], ["doble", 12], ["regalo", 25]]:
		_comprobar("(P1 cera) «%s» justo en el umbral: con %d despierta y con %d no" % [caso[0], caso[1], caso[1] - 1],
			r.despiertos_con(caso[1]).has(caso[0]) and not r.despiertos_con(caso[1] - 1).has(caso[0]),
			"%s · %s" % [r.despiertos_con(caso[1]), r.despiertos_con(caso[1] - 1)])
	_despertar_es("con 25, los cuatro y en su orden", r.despiertos_con(25), todos)
	_despertar_es("el siguiente, con 0, 1, 4, 5, 12, 24 y 25", [0, 1, 4, 5, 12, 24, 25].map(
		func(x: int) -> String: return r.siguiente_con(x)), ["campana", "anima", "anima", "doble", "regalo", "regalo", ""])
	_despertar_es("el último de los cuatro, de los dos primeros y de ninguno", [r.ultimo_de(todos),
		r.ultimo_de(["campana", "anima"] as Array[String]), r.ultimo_de(nada)], ["regalo", "anima", ""])
	r.umbral = {"campana": 25, "anima": 12, "doble": 5, "regalo": 1}
	_despertar_es("umbrales del revés: el siguiente es el de umbral más bajo", [0, 1, 5, 12, 25].map(
		func(x: int) -> String: return r.siguiente_con(x)), ["regalo", "doble", "anima", "campana", ""])
	_despertar_es("umbrales del revés: el último es el de umbral más alto", [r.ultimo_de(todos),
		r.ultimo_de(["doble", "regalo"] as Array[String])], ["campana", "doble"])
	r.umbral = {"campana": 9, "anima": 3, "doble": 3, "regalo": 9}
	_despertar_es("dos umbrales iguales: el siguiente, el primero del orden fijo; el último, el último",
		[r.siguiente_con(0), r.siguiente_con(3), r.ultimo_de(["anima", "doble"] as Array[String]), r.ultimo_de(todos)],
		["anima", "campana", "doble", "regalo"])
	# Los números de una grabación de antes no traen las líneas: apagado, aunque estuviera encendido.
	var viejos := Numeros.new()
	viejos.leer(_variante("p1_viejos", [["libro", "encendido", true]]))
	for k: String in viejos.valores.keys():
		if k in ["libro.despertares", "libro.cera_prestada"] or k.begins_with("libro.despierta_"):
			viejos.valores.erase(k)
	r = _con_cera("p1_nuevos", 0, [["libro", "cera_prestada", 25], ["libro", "despierta_anima", 2]])
	r.aplicar(viejos)
	_despertar_es("con los números de una grabación de antes, sin estas líneas, queda apagado",
		[r.con_despertares, r.cera_prestada, r.umbral], [false, 0, {"campana": 1, "anima": 5, "doble": 12, "regalo": 25}])
	# 7. SIN LIBRO, nada (apagado, o con la lista mal escrita). Con libro y sin mejoras, sí; y con ellas.
	r = _con_cera("p1_sin_libro", 25, [["libro", "encendido", false], ["libro", "cera_prestada", 25]])
	_despertar_es("sin libro no despierta nada", [r.libro, _como_empieza(r)], [null, [0.0, 0.0, nada, 0]])
	var con_todo := _leidos("p1_lista_mal", [["libro", "encendido", true], ["libro", "despertares", true], ["libro", "cera_prestada", 25]])
	r.aplicar(con_todo)
	r.ruta_misiones = _escribir("p1_misiones_mal", "hola\n")
	r.aplicar(con_todo)
	r.reiniciar()
	r.empezar_con({"cera": 25})
	_despertar_es("con las misiones mal escritas tampoco", [r.libro, r.libro_error != "", _como_empieza(r)],
		[null, true, [0.0, 0.0, nada, 0]])
	for on: bool in [false, true]:
		r = _con_cera("p1_mejoras", 25, [["mejoras", "encendidas", on]])
		_despertar_es("con libro y mejoras = %s, los cuatro: media campana y 30 de las 180 ánimas" % on,
			[r.mejoras != null, _como_empieza(r)], [on, [0.5, 30.0, todos, 25]])
	# 10. LA PRESTADA se suma para decidir, y no sale en ningún otro sitio.
	r = _con_cera("p1_prestada", 5, [["libro", "cera_prestada", 20]])
	_despertar_es("con 20 prestada y 5 propia despierta el de 25", [r.despiertos, r.cera_inicio], [todos, 25])
	_despertar_es("y lo que se apunta es la propia", r.renglones_ini()[0][3], 5)
	_despertar_es("con 20 prestada y 4 propia, el de 25 no", _con_cera("p1_prestada", 4, [["libro", "cera_prestada", 20]]).despiertos,
		["campana", "anima", "doble"] as Array[String])

func _leidos(nombre: String, cambios: Array) -> Numeros:
	var n := Numeros.new()
	_comprobar("se lee «%s»" % nombre, n.leer(_variante(nombre, cambios)), n.error)
	return n

## Casos 3 y 4: empezar dos veces, otra persona detrás, dormir, reiniciar y la cabecera.
func _despertar_empezar(nada: Array[String], todos: Array[String]) -> void:
	var r := _con_cera("p1_empezar", 25)
	var una := _como_empieza(r)
	r.empezar_con({"cera": 25})
	_despertar_es("empezar dos veces es lo mismo que una", _como_empieza(r), una)
	_despertar_es("y una es esto", una, [0.5, 30.0, todos, 25])
	r.empezar_con({})
	_despertar_es("empezada con 25 y luego con {} (otra persona, sin cera), todo a cero", _como_empieza(r), [0.0, 0.0, nada, 0])
	r.empezar_con({"cera": 5})
	r.empezar_con({"cera": 1})
	_despertar_es("con 5 y luego con 1, la media campana y ningún ánima", _como_empieza(r), [0.5, 0.0, ["campana"] as Array[String], 1])
	# DORMIR (la portada): quita lo puesto, no olvida quién está despierto, y otra vez no hace nada.
	r.empezar_con({"cera": 25})
	r.dormir()
	_despertar_es("dormir deja la campana y las ánimas a cero, y sabe lo que hay despierto", _como_empieza(r), [0.0, 0.0, todos, 25])
	r.carga = 0.7
	r.dormir()
	_despertar_es("dormir otra vez no toca nada", r.carga, 0.7)
	# REINICIAR lo limpia todo, sin vaciar la lista que otro tenga guardada.
	r.empezar_con({"cera": 25})
	var guardada := r.despiertos
	r.reiniciar()
	_despertar_es("reiniciar lo limpia todo", _como_empieza(r), [0.0, 0.0, nada, 0])
	_despertar_es("y no vacía la lista de antes", guardada, todos)
	r.carga = 0.7
	r.dormir()
	_despertar_es("y no deja nada por dormir", r.carga, 0.7)
	# 4. LA CABECERA de la grabación no cambia: los números de la noche son los del fichero.
	var antes := r.cabecera()
	r.empezar_con({"cera": 25})
	_comprobar("(P1 cera) la cabecera es la misma antes y después de despertar los cuatro", r.cabecera() == antes,
		"antes %s · después %s" % [antes, r.cabecera()])
	# Media campana y un ánima son de verdad eso: la mitad de lo que pide, y una llama de seis.
	r.entra_rail("orbita", r.carga_entradas * 0.49)
	var casi := r.llena_por
	r.entra_rail("cometa", r.carga_entradas * 0.02)
	_despertar_es("medio llena, la llena la otra mitad", [casi, r.llena_por], ["", "cometa"])
	_comprobar("(P1 cera) lo que se lee es lo que hace: los cuatro tienen sus dos textos, y «10 S» son 10 segundos",
		ReglasNoche.DESPIERTA_QUE.keys() == Array(todos) and ReglasNoche.DESPIERTA_PARA.keys() == Array(todos)
		and str(ReglasNoche.DESPIERTA_QUE["regalo"]).contains(" %d S " % int(ReglasNoche.REGALO_DE_MAS))
		and str(ReglasNoche.DESPIERTA_PARA["regalo"]).begins_with("%d S " % int(ReglasNoche.REGALO_DE_MAS)),
		"%s · %s" % [ReglasNoche.DESPIERTA_QUE, ReglasNoche.DESPIERTA_PARA])

## Caso 5: la primera campanada vale doble. Cada una suelta lo que pagan los dos raíles de
## `_tocar`: GALERÍA 1500 y TOBOGÁN 1200, 2700.
func _despertar_doble() -> void:
	var av: Array = []
	var r := _con_cera("p1_doble", 1, _solo("doble"), av)
	var soltados: Array = []
	r.campana_tocada.connect(func(_c: String, s: float, _g: float) -> void: soltados.append(s))
	var dio := _tocar(r)
	for i in 2:
		_tocar(r)
	_despertar_es("doble: la 1.ª campanada suelta el doble; la 2.ª y la 3.ª, lo suyo; y avisa una vez",
		[soltados, av], [[5400.0, 2700.0, 2700.0], [["doble", 2700.0, 2700.0]]])
	_comprobar("(P1 cera) doble: la vela recibe el doble, y lo sumado sigue siendo lo soltado más lo que queda",
		_cerca(dio, 5400.0 / 180.0) and _cerca(r.repique_sumado, r.repique_soltado + r.repique),
		"dio %s · sumado %s · soltado %s · queda %s" % [dio, r.repique_sumado, r.repique_soltado, r.repique])
	r.reiniciar()
	r.empezar_con({"cera": 1})
	soltados.clear()
	_tocar(r)
	_despertar_es("doble: otra noche, otra vez la primera", soltados, [5400.0])
	# HABER PERDIDO UNA BOLA antes de tocar no quita el doble: la primera es la primera campanada.
	var perdida: Array = []
	r = _con_cera("p1_doble_perdida", 1, _solo("doble"), perdida)
	r.drena()
	r.saque()
	r.poner_en_saque(false)
	_tocar(r)
	_despertar_es("doble: tras perder una bola sin haber tocado, la primera campanada sigue valiendo doble",
		[r.drenajes, r.repique_soltado, perdida], [1, 5400.0, [["doble", 2700.0, 2700.0]]])
	# EL ORDEN DE LOS AVISOS de una campanada, con los cuatro despiertos: la hora, la campanada, el
	# doble y los segundos. (El medidor, `sonda_noches.gd`, cuenta con que la campanada va antes.)
	var orden: Array = []
	r = _con_cera("p1_orden", 25, [["pagan", "orbita", 0.0], ["pagan", "cometa", 0.0], ["vela", "tope", 3600.0]], orden)
	r.hora_cumplida.connect(func(h: int) -> void: orden.append(["hora", h]))
	r.campana_tocada.connect(func(_c: String, s: float, _g: float) -> void: orden.append(["campanada", s]))
	r.repique = 16200.0
	_tocar(r)
	_despertar_es("el orden de los avisos: la hora, la campanada, el doble y los segundos", orden,
		[["hora", 1], ["campanada", 32400.0], ["doble", 16200.0, 16200.0], ["regalo", 10.0, 10.0]])
	# Con repique 0 no suma ni avisa, y esa YA ha sido la primera.
	av = []
	var mudos := _solo("doble")
	mudos.append_array([["pagan", "orbita", 0.0], ["pagan", "cometa", 0.0]])
	r = _con_cera("p1_doble_cero", 1, mudos, av)
	_tocar(r)
	r.repique = 1000.0
	_tocar(r)
	_despertar_es("doble: con la campana vacía no avisa, y la siguiente ya no es la primera",
		[r.toques, r.repique_soltado, av], [2, 1000.0, []])
	# Con TRES GOLPES a la vez se SUMAN los extras (jugando no puede pasar: la tercera de una
	# mejora nunca es la primera de la noche; aquí se pone a mano): 2700 + 5400 + 2700.
	av = []
	var con_tres := _solo("doble")
	con_tres.append_array([["mejoras", "encendidas", true], ["mejoras", "tres_golpes", true]])
	r = _con_cera("p1_doble_tres", 1, con_tres, av)
	r.mejoras.poner("tres_golpes")
	r.mejoras.golpes_tres = 2
	_tocar(r)
	_despertar_es("doble y TRES GOLPES a la vez (puesto a mano): los extras se suman, no se multiplican",
		[r.repique_soltado, av], [10800.0, [["doble", 2700.0, 2700.0]]])
	# Y el tope de horas por toque sigue siendo el tope.
	var gratis := _solo("doble")
	gratis.append_array([["horas", "precio_hora_1", 1.0], ["horas", "animas_por_hora", 1.0], ["horas", "subida", 1.0]])
	r = _con_cera("p1_doble_tope", 1, gratis)
	_tocar(r)
	_despertar_es("doble: con horas casi gratis tampoco cumple más de 100 de una vez", r.horas_cumplidas, 100)

## Caso 6: 10 s más por hora. Los raíles no pagan, así el repique es solo el que se pone: la hora
## 1 cuesta 180 × 180 = 32400 y la 2, 180 × 270 = 48600; cada una da 180 + 20 s y los 10 de más.
func _despertar_regalo() -> void:
	var av: Array = []
	var c := _solo("regalo")
	c.append_array([["pagan", "orbita", 0.0], ["pagan", "cometa", 0.0], ["vela", "inicial", 100.0], ["vela", "tope", 3600.0],
		["campana", "sonando", 0.0]])
	var r := _con_cera("p1_regalo", 1, c, av)
	r.repique = 1800.0
	_tocar(r)
	_despertar_es("regalo: una campanada sin hora no da nada de más", [r.vela, av], [110.0, []])
	r.repique = 32400.0 - 1800.0
	_tocar(r)
	_despertar_es("regalo: con una hora, 10 s más, y en el toque que más dio",
		[r.vela, r.mayor_toque_s, r.horas_cumplidas, r.animas, av], [310.0, 200.0, 1, 0.0, [["regalo", 10.0, 10.0]]])
	_despertar_es("regalo: el regalo de la hora sigue en 20", r.regalo_hora, 20.0)
	av.clear()
	r.reiniciar()
	r.empezar_con({"cera": 1})
	r.encendida = true
	r.repique = 81000.0
	_tocar(r)
	_despertar_es("regalo: dos horas en un toque, 20 s y un solo aviso",
		[r.vela, r.mayor_toque_s, r.horas_cumplidas, av], [520.0, 420.0, 2, [["regalo", 20.0, 20.0]]])
	# LA VELA EN SU TOPE, o casi: la vela crece y los segundos entran enteros. La campanada, sola, la
	# dejaría en 100 + 200 s y topa antes. [tope, repique, vela después, tope después, segundos]
	for caso: Array in [[200.0, 32400.0, 210.0, 210.0, 10.0], [304.0, 32400.0, 310.0, 314.0, 10.0],
			[200.0, 81000.0, 220.0, 220.0, 20.0]]:
		av = []
		var con_tope := c.duplicate()
		con_tope.append(["vela", "tope", caso[0]])
		r = _con_cera("p1_regalo_tope", 1, con_tope, av)
		r.repique = caso[1]
		_tocar(r)
		_despertar_es("regalo: con el tope en %s y %s de repique, la vela crece y entran los %s s" % [caso[0], caso[1], caso[4]],
			[r.vela, r.vela_tope, av], [caso[2], caso[3], [["regalo", caso[4], caso[4]]]])
	# EN LA HORA DEL ALBA que acaba la noche, también, y antes de que se apague.
	av = []
	var alba := c.duplicate()
	alba.append_array([["horas", "horas_alba", 1], ["horas", "alba_termina", true]])
	r = _con_cera("p1_regalo_alba", 1, alba, av)
	r.vela_apagada.connect(func() -> void: av.append("apagada"))
	r.repique = 32400.0
	_tocar(r)
	_despertar_es("regalo: en la hora del alba también, antes de que se apague la vela",
		[r.terminada, r.mayor_toque_s, av], [true, 210.0, [["regalo", 10.0, 10.0], "apagada"]])
	# Los dos en el mismo toque: el doble primero. 16200 y otro tanto son la hora 1.
	av = []
	r = _con_cera("p1_los_dos", 25, [["pagan", "orbita", 0.0], ["pagan", "cometa", 0.0], ["vela", "tope", 3600.0]], av)
	r.repique = 16200.0
	_tocar(r)
	_despertar_es("los cuatro: 16200 de repique, dobladas, y el ánima de salida: cumple la hora 1 y sobran 20 ánimas",
		[r.horas_cumplidas, _cerca(r.animas, 20.0), av], [1, true, [["doble", 16200.0, 16200.0], ["regalo", 10.0, 10.0]]])

## LA VELA CRECE (24-dic): cuánto, hasta cuándo, y quién no la hace crecer. Los raíles no pagan, la
## vela empieza en 100 y su tope es 200; la hora 1 cuesta 32400 y desde ella un segundo, 270.
func _despertar_vela_crece() -> void:
	var c := _solo("regalo")
	c.append_array([["pagan", "orbita", 0.0], ["pagan", "cometa", 0.0], ["vela", "inicial", 100.0], ["campana", "sonando", 0.0]])
	var av: Array = []
	var r := _con_cera("p1_crece", 1, c, av)
	var cabecera := r.cabecera()
	_despertar_es("crece: antes de la primera hora, el tope de siempre", [r.vela_tope, r.vela_crecida], [200.0, 0.0])
	r.repique = 32400.0
	_tocar(r)
	# El tope crecido es un tope: una campanada sin hora no lo pasa, y no lo hace crecer.
	r.avanzar(3.0)
	r.repique = 2700.0
	_tocar(r)
	_despertar_es("crece: una campanada de 10 s con 3 de sitio llena la vela hasta el tope crecido, y no más",
		[r.vela, r.vela_tope, r.vela_crecida, av.size()], [210.0, 210.0, 10.0, 1])
	r.repique = 170.0 * 270.0
	_tocar(r)
	_despertar_es("crece: con la segunda hora, otros 10", [r.horas_cumplidas, r.vela, r.vela_tope, r.vela_crecida],
		[2, 220.0, 220.0, 20.0])
	_comprobar("(P1 cera) crece: la cabecera de la grabación lleva el tope de los números, no el crecido",
		r.cabecera() == cabecera and cabecera["n.vela.tope"] == 200.0 and r.tope_sin_crecer() == 200.0,
		"antes %s · con la vela crecida %s" % [cabecera["n.vela.tope"], r.cabecera()["n.vela.tope"]])
	# LA NOCHE SIGUIENTE empieza con su tope. Con «inicial» mayor que el tope, la vela inicial lo dice:
	# si el tope se repusiera tarde, empezaría en 205.
	r.vela_inicial = 205.0
	r.reiniciar()
	r.empezar_con({"cera": 1})
	_despertar_es("crece: la noche siguiente empieza con el tope de siempre", [r.vela, r.vela_tope, r.vela_crecida], [200.0, 200.0, 0.0])
	r.encendida = true
	r.poner_en_saque(false)
	r.repique = 32400.0
	_tocar(r)
	_despertar_es("crece: y en ella vuelve a crecer lo mismo", [r.vela, r.vela_tope, r.vela_crecida], [210.0, 210.0, 10.0])
	# DEJARLA a medias con la vela crecida, y volver a leer los números (la escena lo hace antes de
	# `reiniciar`): el tope es el del fichero, sin restarle nada.
	r.dejar()
	r.aplicar(_leidos("p1_crece", _con_despertares(c)))
	var al_leer := [r.vela_tope, r.vela_crecida]
	r.reiniciar()
	_despertar_es("crece: tras dejar la noche y leer otra vez los números, el del fichero", [al_leer, r.vela_tope], [[200.0, 0.0], 200.0])
	# UN TOPE PUESTO A MANO sigue siendo el de esa persona que lo pone: vuelve exacto (120,3 + 10 − 10 no lo es).
	r.vela_tope = 120.3
	r.reiniciar()
	r.empezar_con({"cera": 1})
	r.repique = 32400.0
	_tocar(r)
	var crecido := r.vela_crecida
	r.reiniciar()
	_despertar_es("crece: un tope puesto a mano vuelve tal cual", [crecido, r.vela_tope], [10.0, 120.3])
	# LA MEJORA DE LA VELA topa en el tope crecido y no lo sube.
	var con_mejora := c.duplicate()
	con_mejora.append(["mejoras", "encendidas", true])
	r = _con_cera("p1_crece_mejora", 1, con_mejora)
	r.mejoras.poner("vela")
	r.vela = 200.0
	_golpe_m(r, "banco", 1)
	var sin_hora := [r.vela, r.vela_tope]
	r.repique = 32400.0
	_tocar(r)
	r.vela = 205.0
	_golpe_m(r, "banco", 1)
	_despertar_es("crece: la mejora de la vela llena hasta el tope que haya (200, y 210 tras la hora) y no lo sube",
		[sin_hora, r.vela, r.vela_tope, r.vela_crecida], [[200.0, 200.0], 210.0, 210.0, 10.0])
	# SIN DESPERTAR, y con todo apagado: ni entra ni crece.
	for caso: Array in [["con otra cosa despierta", _solo("anima")], ["con despertares = false", _solo("regalo") + [["libro", "despertares", false]]]]:
		av = []
		var sin: Array = c.duplicate()
		sin.append_array(caso[1])
		r = _con_cera("p1_no_crece", 1, sin, av)
		r.repique = 32400.0
		_tocar(r)
		_despertar_es("crece: %s, la hora deja la vela en su tope de siempre" % caso[0],
			[r.horas_cumplidas, r.vela, r.vela_tope, r.vela_crecida, av], [1, 200.0, 200.0, 0.0, []])
	# SIN VELA (`con_vela` en false) y con la NOCHE TERMINADA, tampoco.
	av = []
	r = _con_cera("p1_crece_terminada", 1, c, av)
	r.apagar_ya()
	r.repique = 32400.0
	_tocar(r)
	r._crecer(10.0)
	_despertar_es("crece: con la noche terminada, nada", [r._dar_vela(10.0), r.vela, r.vela_tope, r.vela_crecida, av], [0.0, 0.0, 200.0, 0.0, []])
	r = _con_cera("p1_crece_sin_vela", 1, c)
	r.con_vela = false
	r._crecer(10.0)
	_despertar_es("crece: sin vela, nada", [r._dar_vela(10.0), r.vela, r.vela_tope, r.vela_crecida], [0.0, 100.0, 200.0, 0.0])

## Los cambios de `_con_cera`, para leer otra vez los mismos números.
func _con_despertares(cambios: Array) -> Array:
	return [["libro", "encendido", true], ["libro", "despertares", true]] + cambios

## LO QUE CUELGA DE LA HORA, con los 10 s despiertos: abre su oferta de mejora (dos horas de golpe,
## dos: una se enciende y la otra espera), da su cera y encarece la siguiente. Los 10 s se dan justo
## antes de todo eso, con la misma cuenta de horas.
func _despertar_y_la_hora() -> void:
	var c := _solo("regalo")
	c.append_array([["pagan", "orbita", 0.0], ["pagan", "cometa", 0.0], ["pagan", "estacion", 0.0], ["vela", "tope", 3600.0],
		["campana", "sonando", 0.0], ["mejoras", "encendidas", true]])
	# [repique, horas, ofertas abiertas, en cola, precio de la siguiente, cera, segundos de más]
	for caso: Array in [[32400.0, 1, 2, 0, 270.0, 1, 10.0], [81000.0, 2, 2, 1, 405.0, 3, 20.0]]:
		var av: Array = []
		var r := _con_cera("p1_regalo_ofertas", 1, c, av)
		_tocar(r)
		r.completa_rail("estacion")
		_despertar_es("la hora: la primera campanada abre la 1.ª oferta, y se coge",
			[r.mejoras.ofertas_hechas, r.mejoras.cogidas.size(), r.mejoras.encendidos.is_empty()], [1, 1, true])
		r.repique = caso[0]
		_tocar(r)
		_despertar_es("la hora: con los 10 s despiertos, %d de golpe siguen abriendo su oferta y dando su cera" % caso[1],
			[r.horas_cumplidas, r.mejoras.ofertas_hechas, r.mejoras.ofertas_en_cola, r.mejoras.encendidos.is_empty(), r.precio,
				r.libro.cera_noche, av],
			[caso[1], caso[2], caso[3], false, caso[4], caso[5], [["regalo", caso[6], caso[6]]]])

# --- (24-dic) LO QUE APUNTA Y RESUME EL MEDIDOR (`sonda_noches.gd`) de lo del 23-dic

## Dos noches escritas a mano, con las señales dadas una a una, y el resumen letra a letra. Lo que
## «entra» se da distinto de lo que «vale» a propósito (jugando ya no pasa): así se ve si se cruzan.
func _casos_medidor() -> void:
	var r := _con_cera("medidor", 25, [["sala", "subir_vale", 3.0]])
	var mesa := MesaGrande.new()
	var apunte := {"subidas": {}}
	SondaNoches._apuntar_primera(r, apunte)
	SondaNoches._apuntar_despertares(r, apunte)
	SondaNoches._apuntar_subidas(mesa, r, ["orbita", "escalinata"] as Array[String], apunte["subidas"])
	var p := Vector2.ZERO
	# [segundo, lo que pasa]: una subida de 20 s, dos fallos (uno pierde la bola a los 3 s de volver y
	# otro a los 8), otra subida de 10 s, y cuatro horas (la 2 y la 3, en una sola campanada).
	for paso: Array in [
			[30.0, func() -> void:
				r.campana_tocada.emit("orbita", 5400.0, 20.0)
				r.despertar_actua.emit("doble", 2700.0, 2700.0)],
			[39.0, func() -> void: mesa.rail_entrado.emit(0, 1.0)],
			[40.0, func() -> void: mesa.rail_entrado.emit(1, 1.0)],
			[41.0, func() -> void:
				mesa.rampa_salida.emit(p, 1)
				r.abside_cambiado.emit(true)
				apunte["subidas"]["veces"][-1][2] = 3000.0],
			[61.0, func() -> void: r.abside_cambiado.emit(false)],
			[70.0, func() -> void: mesa.rail_entrado.emit(1, 1.0)],
			[71.0, func() -> void: mesa.rampa_fallada.emit(p, 1, 0.5)],
			[72.0, func() -> void: mesa.rampa_devuelta.emit(p, 1)],
			[75.0, func() -> void: mesa.bola_drenada.emit()],
			[80.0, func() -> void: mesa.rail_entrado.emit(1, 1.0)],
			[81.0, func() -> void: mesa.rampa_fallada.emit(p, 1, 0.5)],
			[82.0, func() -> void: mesa.rampa_devuelta.emit(p, 1)],
			[90.0, func() -> void: mesa.bola_drenada.emit()],
			[100.0, func() -> void:
				r.horas_cumplidas = 1
				r.campana_tocada.emit("orbita", 32400.0, 20.0)
				r.despertar_actua.emit("regalo", 4.0, 10.0)],
			[119.0, func() -> void: mesa.rail_entrado.emit(1, 1.0)],
			[120.0, func() -> void:
				mesa.rampa_salida.emit(p, 1)
				r.abside_cambiado.emit(true)
				apunte["subidas"]["veces"][-1][2] = 1000.0],
			[130.0, func() -> void: r.abside_cambiado.emit(false)],
			[160.0, func() -> void:
				r.horas_cumplidas = 3
				r.despertar_actua.emit("regalo", 20.0, 20.0)],
			[200.0, func() -> void:
				r.horas_cumplidas = 4
				r.despertar_actua.emit("regalo", 0.0, 10.0)]]:
		r.reloj = paso[0]
		(paso[1] as Callable).call()
	r.drenajes = 5
	r.repique_sumado = 40000.0
	var una := SondaNoches.resultado(0, r, 100.0, 20.0, false, 45.0, [], [], apunte)
	_medidor_es("lo que apunta de la primera campanada", una["primera"], {"t": 30.0, "repique": 5400.0, "doble": true, "de_mas": 2700.0})
	_medidor_es("lo que apunta de lo despierto: [segundo, cual, los que entraron, los que valía, horas]", una["despertares"]["actua"],
		[[30.0, "doble", 2700.0, 2700.0, 0], [100.0, "regalo", 4.0, 10.0, 1], [160.0, "regalo", 20.0, 20.0, 3], [200.0, "regalo", 0.0, 10.0, 4]])
	_medidor_es("lo que apunta de las subidas", una["subidas"], {"veces": [[41.0, 20.0, 3000.0], [120.0, 10.0, 1000.0]],
		"entradas": 4, "completas": 2, "fallos": [[70.0, 72.0, 75.0], [80.0, 82.0, 90.0]]})
	_medidor_es("la cuenta de las subidas", SondaNoches._cuenta_subidas(una["subidas"]),
		{"veces": 2, "s": 30.0, "de_mas": 4000.0, "entradas": 4, "completas": 2, "fallos": 2, "pierde": 1})
	# La otra: ni una campanada ni una subida, y casi todo el rato en el ÁBSIDE.
	var otra := {"despertares": {"actua": []}, "subidas": {"veces": [], "entradas": 0, "completas": 0, "fallos": []},
		"sumado": 10000.0, "t_fuera": 60.0, "t_abside": 40.0, "drenajes": 2}
	# Perder la bola en un momento cualquiera: 7 veces en (100 − 20) + (60 − 40) = 100 s de NAVE, 4 s: 28 %.
	_medidor_es("el resumen de las dos noches", SondaNoches._resumen_nuevo([una, otra]), PackedStringArray([
		"  1.ª CAMPANADA (1 de 2 noches la dan; medianas): a los 30.0 s · 5400 de repique · doble en 1, que pone 2700 de más",
		"  LOS 10 s DE MÁS POR HORA (2 noches con `despertares`): entran 24.0 de 40 s (60 %) · hora 1: 4.0 de 10 s (40 %; 1 avisos, 0 sin entrar nada) · hora 3: 20.0 de 20 s (100 %; 1 avisos, 0 sin entrar nada) · hora 4: 0.0 de 10 s (0 %; 1 avisos, 1 sin entrar nada)",
		"  EL ÁBSIDE ENCENDIDO (2 noches): 1.0 veces por noche, 15.0 s por noche · cada vez (medianas) 15.0 s y 2000 de repique de más · de más en total, el 8.0 % de lo que suma la noche",
		"  LA ESCALINATA: 4 entradas, 2 completas, 2 falladas · tras fallar se pierde la bola en 4 s: 1 (50 %; en un momento cualquiera en la NAVE, el 28 % como mucho)"]))
	_medidor_es("sin una sola campanada lo dice, y no «a los 0 s»", SondaNoches._resumen_nuevo([otra])[0],
		"  1.ª CAMPANADA (0 de 1 noches la dan): ninguna")

func _medidor_es(que: String, sale: Variant, debe: Variant) -> void:
	_comprobar("(medidor) " + que, var_to_str(sale) == var_to_str(debe), "sale %s, debe %s" % [str(sale), str(debe)])

# --- (23-dic, P2) EL ÁBSIDE SE ENCIENDE AL SUBIR POR LA ESCALINATA

## Lo que vale cada pieza con los números de PARTIDA, y cómo se golpea: [tipo, dato, sitio, vale].
const ABSIDE_ARRIBA := {
	"incensario": ["bumper", "", INCENSARIO, 50.0], "exvoto": ["diana", 2, Vector2.INF, 125.0],
	"banco_exvotos": ["banco", 2, Vector2.INF, 1250.0], "torno_abside": ["torno", 2, Vector2.INF, 80.0],
	"relicario": ["sarcofago", 1, Vector2.INF, 2500.0],
}
const ABSIDE_ABAJO := {
	"bumper": ["bumper", "", BRASERO, 100.0], "diana": ["diana", 0, Vector2.INF, 250.0],
	"banco": ["banco", 1, Vector2.INF, 2500.0], "torno": ["torno", 0, Vector2.INF, 80.0],
	"sarcofago": ["sarcofago", 0, Vector2.INF, 5000.0], "sling": ["sling", "", Vector2(80.0, 950.0), 30.0],
	"sling de arriba": ["sling", "", INCENSARIO, 30.0],
}

## Unas reglas con `subir_vale` y cada `abside_cambiado` en `av`. El ALTAR paga 100 (en PARTIDA, 0).
func _con_abside(nombre: String, vale: float, cambios: Array = [], av: Array = []) -> ReglasNoche:
	var c: Array = [["sala", "subir_vale", vale], ["pagan", "altar", 100.0]]
	c.append_array(cambios)
	var r := _reglas(_variante(nombre, c))
	r.abside_cambiado.connect(func(si: bool) -> void: av.append(si))
	return r

func _abside_es(nombre: String, sale: Variant, debe: Variant) -> void:
	_comprobar("(P2 ábside) " + nombre, sale == debe, "sale %s, debe %s" % [sale, debe])

## Un golpe por pieza, cada uno el primero de su cuenta: {pieza: [lo que devuelve, lo que entra
## en la campana]}.
func _golpes_de(r: ReglasNoche, piezas: Dictionary) -> Dictionary:
	var sale := {}
	for k: String in piezas:
		r.visitas_relicario = 0
		r.visitas_sarcofago = 0
		var antes := r.repique
		var suma := _golpe_m(r, piezas[k][0], piezas[k][1], piezas[k][2])
		sale[k] = [suma, r.repique - antes]
	return sale

func _golpes_deben(piezas: Dictionary, por: float) -> Dictionary:
	var debe := {}
	for k: String in piezas:
		debe[k] = [piezas[k][3] * por, piezas[k][3] * por]
	return debe

## Lo que entra en la campana al completar ese raíl.
func _paga_de(r: ReglasNoche, rail: String) -> float:
	var antes := r.repique
	r.completa_rail(rail)
	return r.repique - antes

func _casos_abside() -> void:
	_abside_apagado()
	_abside_cuanto_vale()
	_abside_relicario()
	_abside_se_apaga()
	_abside_toca()
	# 6. LA CABECERA: la misma encendido que apagado, con la línea, y las tablas sin tocar.
	var r := _con_abside("p2_cabecera", 3.0)
	var antes := r.cabecera()
	r.completa_rail("escalinata")
	_golpes_de(r, ABSIDE_ARRIBA)
	r.completa_rail("altar")
	_comprobar("(P2 ábside) la cabecera es la misma con el ÁBSIDE encendido, y lleva n.sala.subir_vale",
		r.abside_encendido and r.cabecera() == antes and antes.get("n.sala.subir_vale") == 3.0,
		"encendido %s · antes %s · ahora %s" % [r.abside_encendido, antes, r.cabecera()])

## Caso 1: con 1.0 no existe.
func _abside_apagado() -> void:
	var av: Array = []
	var r := _con_abside("p2_apagado", 1.0, [], av)
	_abside_es("con 1.0, la ESCALINATA paga lo suyo", _paga_de(r, "escalinata"), 1500.0)
	_abside_es("con 1.0, lo de arriba vale lo de siempre tras subir", _golpes_de(r, ABSIDE_ARRIBA), _golpes_deben(ABSIDE_ARRIBA, 1.0))
	_abside_es("con 1.0, el ALTAR también", _paga_de(r, "altar"), 100.0)
	for apaga: Callable in [r.completa_rail.bind("sumidero_izq"), r.completa_rail.bind("escalinata"), r.drena, r.saque, r.apagar_ya, r.reiniciar]:
		apaga.call()
	_abside_es("con 1.0 no se enciende ni avisa nunca", [r.abside_encendido, av], [false, []])
	# Los números de una grabación de antes no traen la línea: apagado, aunque estuviera a 3.
	var viejos := _leidos("p2_viejos", [])
	viejos.valores.erase("sala.subir_vale")
	r = _con_abside("p2_nuevos", 3.0)
	_abside_es("con 3.0 en el fichero, 3.0 en las reglas", r.subir_vale, 3.0)
	r.aplicar(viejos)
	_abside_es("con los números de una grabación de antes, sin la línea, 1.0", r.subir_vale, 1.0)
	# Las referencias fijas (las de los casos de las mejoras y del libro) pasan por la
	# ESCALINATA y por arriba: con 3.0 la noche es otra. Si no, no probarían esto.
	for on: bool in [true, false]:
		var ref := REFERENCIA_ENCENDIDAS if on else REFERENCIA_APAGADAS
		var salen: Array = []
		for vale: float in [1.0, 3.0]:
			var n := _leidos("p2_recorrido", [["mejoras", "encendidas", on], ["sala", "subir_vale", vale]])
			salen.append(_recorrido_encendidas(n)[0] == ref)
		_abside_es("mejoras = %s: 300 noches con 1.0 son las del código de antes, y con 3.0 no" % on, salen, [true, false])

## Caso 2: qué se multiplica y qué no.
func _abside_cuanto_vale() -> void:
	var av: Array = []
	var r := _con_abside("p2_vale", 3.0, [], av)
	_comprobar("(P2 ábside) las piezas de arriba son las cinco de siempre",
		Array(ReglasNoche.ARRIBA) == PIEZAS_NUEVAS and ABSIDE_ARRIBA.keys() == PIEZAS_NUEVAS, str(ReglasNoche.ARRIBA))
	_abside_es("arriba por el saque, sin subir: × 1", _golpes_de(r, ABSIDE_ARRIBA), _golpes_deben(ABSIDE_ARRIBA, 1.0))
	_abside_es("sin subir, el ALTAR: × 1", _paga_de(r, "altar"), 100.0)
	_abside_es("la ESCALINATA que lo enciende cobra lo de siempre", [_paga_de(r, "escalinata"), r.abside_encendido], [1500.0, true])
	_abside_es("encendido, las cinco de arriba × 3 (lo que devuelve y lo que entra en la campana)",
		_golpes_de(r, ABSIDE_ARRIBA), _golpes_deben(ABSIDE_ARRIBA, 3.0))
	_abside_es("encendido, lo de abajo y las gomas, × 1", _golpes_de(r, ABSIDE_ABAJO), _golpes_deben(ABSIDE_ABAJO, 1.0))
	_abside_es("encendido, el ALTAR × 3, y sigue encendido", [_paga_de(r, "altar"), r.abside_encendido], [300.0, true])
	var pagado := {}
	var debe := {}
	for rail in _railes:
		if rail != "altar" and not rail.begins_with("sumidero"):
			pagado[rail] = _paga_de(r, rail)
			debe[rail] = float(PARTIDA.get("pagan." + rail, 0.0))
	_abside_es("encendido, los demás raíles y la ESCALINATA otra vez, × 1", pagado, debe)
	_abside_es("y sigue encendido, con un solo aviso", [r.abside_encendido, av], [true, [true]])
	_abside_es("la cuenta cuadra: lo sumado es lo que hay", r.repique_sumado, r.repique)
	r.completa_rail("sumidero_izq")
	_abside_es("al bajar, lo de arriba vuelve a × 1", _golpes_de(r, ABSIDE_ARRIBA), _golpes_deben(ABSIDE_ARRIBA, 1.0))
	_abside_es("y el ALTAR también", _paga_de(r, "altar"), 100.0)
	# CON LAS MEJORAS: la fila de arriba × 3, y la vela que da una fila NO se multiplica.
	r = _con_abside("p2_mejoras", 3.0, [["mejoras", "encendidas", true]])
	r.mejoras.poner("lapidas")
	r.mejoras.poner("braseros")
	r.mejoras.poner("vela")
	r.completa_rail("escalinata")
	_abside_es("con LÁPIDAS y BRASEROS cogidas, arriba × 3", _golpes_de(r, ABSIDE_ARRIBA), _golpes_deben(ABSIDE_ARRIBA, 3.0))
	_abside_es("con mejoras, el ALTAR también × 3", _paga_de(r, "altar"), 300.0)
	_abside_es("y abajo, lo de la mejora sin multiplicar: 100, 200 y la fila 5000",
		[_golpe_m(r, "bumper", "", BRASERO), _golpe_m(r, "bumper", "", BRASERO), _golpe_m(r, "banco", 0)], [100.0, 200.0, 5000.0])
	r.vela = 100.0
	_golpe_m(r, "banco", 1)
	_abside_es("la vela de una fila son sus 12 s, no 36", r.vela, 112.0)

## Caso 3: dos visitas seguidas al RELICARIO, con su cuenta y con la del SARCÓFAGO.
func _abside_relicario() -> void:
	for caso: Array in [[true, [7500.0, 3750.0, 5000.0]], [false, [15000.0, 7500.0, 1250.0]]]:
		var r := _con_abside("p2_relicario", 3.0, [["piezas", "relicario_aparte", caso[0]]])
		r.completa_rail("escalinata")
		_abside_es("RELICARIO dos veces y el SARCÓFAGO, relicario_aparte = %s" % caso[0],
			[_golpe_m(r, "sarcofago", 1), _golpe_m(r, "sarcofago", 1), _golpe_m(r, "sarcofago", 0)], caso[1])

## Caso 4: qué lo apaga y qué no, con un aviso por cambio.
func _abside_se_apaga() -> void:
	for cual: String in ["sumidero_izq", "sumidero_der", "drena", "saque", "apagar_ya"]:
		var av: Array = []
		var r := _con_abside("p2_apaga", 3.0, [], av)
		for vez in 2:
			r.completa_rail("escalinata")
		_abside_es("subir dos veces: encendido y un solo aviso", [r.abside_encendido, av], [true, [true]])
		for vez in 2:
			if cual.begins_with("sumidero"):
				r.completa_rail(cual)
			else:
				r.call(cual)
		_abside_es("%s lo apaga, con un solo aviso" % cual, [r.abside_encendido, av], [false, [true, false]])
		r.completa_rail("escalinata")
		var otra: bool = cual != "apagar_ya"
		_abside_es("y tras %s, subir otra vez %s" % [cual, "lo enciende" if otra else "no (la noche se acabó)"],
			[r.abside_encendido, av.size()], [otra, 3 if otra else 2])
	# REINICIAR lo apaga SIN aviso, y la noche siguiente se enciende como la primera.
	var av: Array = []
	var r := _con_abside("p2_reiniciar", 3.0, [], av)
	r.completa_rail("escalinata")
	r.reiniciar()
	_abside_es("reiniciar lo apaga sin avisar", [r.abside_encendido, av, r.subir_vale], [false, [true], 3.0])
	_abside_es("y lo de arriba empieza a × 1", _golpes_de(r, ABSIDE_ARRIBA), _golpes_deben(ABSIDE_ARRIBA, 1.0))
	r.completa_rail("escalinata")
	_abside_es("y se vuelve a encender", [r.abside_encendido, av], [true, [true, true]])
	# NO LO ENCIENDE: entrar en la ESCALINATA y fallarla, ni ningún otro raíl.
	av = []
	r = _con_abside("p2_no_apaga", 3.0, [], av)
	r.entra_rail("escalinata", 0.3)
	r.falla_rail("escalinata")
	for rail in _railes:
		if rail != "escalinata":
			r.completa_rail(rail)
	_abside_es("ni fallar la ESCALINATA ni los demás raíles lo encienden", [r.abside_encendido, av], [false, []])
	# NO LO APAGAN: los demás raíles, entrar o fallar en cualquiera (también en un sumidero: hasta
	# que no sale, sigue), los golpes, la pala, el tiempo y «en el saque».
	r.completa_rail("escalinata")
	for rail in _railes:
		r.entra_rail(rail, 0.1)
		r.falla_rail(rail)
		if not rail.begins_with("sumidero"):
			r.completa_rail(rail)
	_golpes_de(r, ABSIDE_ARRIBA)
	_golpes_de(r, ABSIDE_ABAJO)
	r.toca_pala()
	r.poner_en_saque(true)
	r.avanzar(1.0)
	r.poner_en_saque(false)
	r.avanzar(1.0)
	_abside_es("nada de lo demás lo apaga", [r.abside_encendido, av], [true, [true]])
	# LA BOLA PERDIDA QUE APAGA LA VELA, y la vela que se consume sola: un solo aviso de apagado.
	for cual: String in ["drena", "arde"]:
		av = []
		r = _con_abside("p2_vela", 3.0, [], av)
		r.vela_apagada.connect(func() -> void: av.append("vela"))
		r.completa_rail("escalinata")
		r.vela = 1.0
		if cual == "drena":
			r.drena()
		else:
			r.avanzar(2.0)
		_abside_es("la vela se apaga (%s): un solo aviso, detrás del de la vela" % cual, [r.terminada, r.abside_encendido, av],
			[true, false, [true, "vela", false]])
	# EL CUENCO va por otro camino al perder la bola: también lo apaga.
	av = []
	r = _con_abside("p2_cuenco", 3.0, [["mejoras", "encendidas", true], ["mejoras", "cuenco", true]], av)
	r.mejoras.poner("cuenco")
	r.completa_rail("escalinata")
	r.drena()
	_abside_es("con el CUENCO lleno, perder la bola también lo apaga (y no derrama)", [r.abside_encendido, av, r.repique], [false, [true, false], 1500.0])
	# LA SUBIDA QUE DA EL TOQUE DEL ALBA acaba la noche: no enciende nada.
	av = []
	r = _con_abside("p2_alba", 3.0, [["horas", "horas_alba", 1], ["horas", "alba_termina", true]], av)
	r.repique = 40000.0
	_armar(r)
	r.completa_rail("escalinata")
	_abside_es("la ESCALINATA que toca y trae el alba no lo enciende", [r.alba, r.terminada, r.abside_encendido, av], [true, true, false, []])

## Caso 5: el ALTAR que toca, encendido: su paga × 3 entra en ese toque. La GALERÍA arma (1500).
func _abside_toca() -> void:
	for caso: Array in [[false, 1600.0], [true, 1800.0]]:
		var r := _con_abside("p2_toca", 3.0, [["tocan", "altar", true]])
		var soltado: Array = []
		r.campana_tocada.connect(func(c: String, s: float, _g: float) -> void: soltado.append([c, s]))
		if caso[0]:
			r.completa_rail("escalinata")
			r.repique = 0.0
		_armar(r)
		r.completa_rail("altar")
		_abside_es("el ALTAR toca, encendido = %s" % caso[0], [soltado, r.repique, r.abside_encendido], [[["altar", caso[1]]], 0.0, caso[0]])
	# Con la primera campanada doble, el doble es de todo: también de lo × 3.
	var av: Array = []
	var c := _solo("doble")
	c.append_array([["sala", "subir_vale", 3.0], ["pagan", "altar", 100.0], ["tocan", "altar", true]])
	var r := _con_cera("p2_doble", 1, c, av)
	r.completa_rail("escalinata")
	r.repique = 0.0
	_armar(r)
	r.completa_rail("altar")
	_abside_es("con la primera campanada doble: (1500 + 100 × 3) × 2", [r.repique_soltado, av], [3600.0, [["doble", 1800.0, 1800.0]]])

# --- (18-dic, tanda 4) APAGADAS = LO DE ANTES, contra una referencia CONGELADA

## El resumen del recorrido de `_recorrido_congelado` sacado con el código de ANTES de
## las mejoras: commit e9359a6 del git de la copia de trabajo (en GitHub, cf86918), con
## los números de `PARTIDA` sin el apartado [mejoras] y la forma de llamar de entonces
## (sin `banco_golpe` ni `toca_pala()`). Se volvió a sacar con
## `mejoras_18dic/arreglos2/ref_antes.gd` lanzado sobre los ficheros de
## cripta3d/una_noche/ de e9359a6 (`romper_a2.py REF`). Es independiente del código de
## ahora: si alguien rompe la parte común (`golpe`, `drena`, `_tocar`, `aplicar`), la
## comprobación de `_casos_mejoras_apagadas` no lo ve (compara el código consigo mismo)
## y esta sí (vista fallar el 18-dic con una rotura de `golpe`, el modo G de
## `mejoras_18dic/arreglos2/romper_a2.py`; los modos D y T rompen `drena` y `_tocar`).
## SOLO se cambia si alguien cambia las reglas de la noche A PROPÓSITO, y
## entonces se vuelve a sacar con el código nuevo y se dice en el commit.
const REFERENCIA_ANTES := "17781d3200cbbcd5b72cedbbd886f47a5ea8eaebe2e134bf50d3dda5e094993b"

const NOCHES_CONGELADAS := 240
const PASOS_CONGELADOS := 400
const RAILES_CONGELADOS := ["estacion", "gusano", "estacion", "gusano", "orbita", "cometa",
	"escalinata", "altar", "bajada"]
const TIPOS_CONGELADOS := ["bumper", "bumper", "sling", "diana", "diana", "banco", "torno", "sarcofago"]

func _casos_referencia_congelada() -> void:
	# Los números de PARTIDA (escritos en esta sonda, no los del repo) con las mejoras
	# apagadas; y otra vez con los demás números de [mejoras] cambiados.
	var na := Numeros.new()
	var bien_a := na.leer(_partida)
	var nb := Numeros.new()
	var bien_b := nb.leer(_variante("congelada_b", [["mejoras", "braseros", false],
		["mejoras", "mas_brasero", 300.0], ["mejoras", "tope_brasero", 5000.0], ["mejoras", "paso_lapida", 3.0],
		["mejoras", "fila_doble", 4.0], ["mejoras", "vela_fila", 40.0]]))
	var ta := _recorrido_congelado(na)
	var tb := _recorrido_congelado(nb)
	var ha := ta.sha256_text()
	var hb := tb.sha256_text()
	print("referencia congelada: %d noches · ahora %s · con otros números de [mejoras] %s · la de antes (e9359a6) %s" % [
		NOCHES_CONGELADAS, ha, hb, REFERENCIA_ANTES])
	if ha != REFERENCIA_ANTES:
		_escribir("congelada_ahora_texto", ta)
	_comprobar("(mejoras) APAGADAS = LO DE ANTES: el recorrido congelado da el MISMO resumen que el código de antes de las mejoras (e9359a6), llamando como el juego de ahora (banco y pala)",
		bien_a and ha == REFERENCIA_ANTES,
		"leído %s %s · ahora %s · antes %s (el texto de ahora, en %s/congelada_ahora_texto.cfg)" % [
			bien_a, na.error, ha, REFERENCIA_ANTES, CARPETA])
	_comprobar("(mejoras) APAGADAS = LO DE ANTES también con los demás números de [mejoras] cambiados",
		bien_b and hb == REFERENCIA_ANTES, "leído %s %s · %s" % [bien_b, nb.error, hb])

## Un valor como texto fijo: decimales con 4 cifras, sí/no como 1/0.
func _congelado(v: Variant) -> String:
	match typeof(v):
		TYPE_FLOAT:
			return "%.4f" % v
		TYPE_BOOL:
			return "1" if v else "0"
		TYPE_ARRAY:
			var t := PackedStringArray()
			for x: Variant in v:
				t.append(_congelado(x))
			return "[" + ",".join(t) + "]"
		TYPE_DICTIONARY:
			var claves: Array = (v as Dictionary).keys()
			claves.sort()
			var t := PackedStringArray()
			for k: Variant in claves:
				t.append("%s:%s" % [str(k), _congelado(v[k])])
			return "{" + ",".join(t) + "}"
	return str(v)

## El MISMO recorrido que `ref_antes.gd` (que lo lleva copiado tal cual), con las dos
## líneas que el juego de ahora añade (marcadas «ahora»). No se toca sin volver a
## sacar la referencia. Lo único distinto es cómo se junta el texto (marcado «junta»):
## aquí los renglones se guardan en una lista y se unen al final, que da el MISMO texto
## (sumándolos uno a uno a un texto de 88.000 renglones, la sonda entera pasó de medio
## minuto a cinco o seis).
func _recorrido_congelado(n: Numeros) -> String:
	var texto := PackedStringArray()   # junta
	for noche in NOCHES_CONGELADAS:
		var rng := RandomNumberGenerator.new()
		rng.seed = SEMILLA + 555 + noche
		var x: ReglasNoche = ReglasNoche.new()
		x.aplicar(n)
		var sig: Array = []
		_grabar(x, sig)
		if noche % 2 == 1:
			x.precio_hora_1 = 20.0
		x.alba_termina = noche % 4 >= 2
		x.reiniciar()
		var tope_dt := 3.0 if noche % 3 == 2 else 0.5
		for paso in PASOS_CONGELADOS:
			if noche % 7 == 6 and paso == 300:
				x.apagar_ya()
			var r := rng.randf()
			if r < 0.25:
				x.avanzar(rng.randf_range(1.0 / 120.0, tope_dt))
			elif r < 0.55:
				var tipo: String = TIPOS_CONGELADOS[rng.randi() % TIPOS_CONGELADOS.size()]
				var dato: Variant = ["", 0, 1, 2, 0, 0][rng.randi() % 6]
				var donde := BRASERO if rng.randf() < 0.7 else INCENSARIO
				x.pieza = ReglasNoche.clave_de(tipo, dato, donde)
				x.banco_golpe = ReglasNoche.banco_de(tipo, dato)   # ahora
				var suma := x.golpe(tipo)
				x.pieza = ""
				x.banco_golpe = -1   # ahora
				sig.append(["golpe", tipo, suma])
			elif r < 0.65:
				x.entra_rail(RAILES_CONGELADOS[rng.randi() % RAILES_CONGELADOS.size()], rng.randf_range(0.5, 3.0))
			elif r < 0.82:
				var nombre: String = RAILES_CONGELADOS[rng.randi() % RAILES_CONGELADOS.size()]
				if x.llena_por != "" and rng.randf() < 0.5:
					nombre = x.llena_por
				x.completa_rail(nombre)
			elif r < 0.90:
				x.toca_pala()   # ahora
			elif r < 0.95:
				x.drena()
			else:
				x.saque()
		texto.append("noche %d: %s\n" % [noche, _congelado([x.vela, x.repique, x.carga, x.armada, x.sonando,
			x.hora, x.animas, x.precio, x.horas_cumplidas, x.alba, x.terminada, x.encendida, x.toques,
			x.drenajes, x.llena_por, x.en_saque, x.visitas_sarcofago, x.reloj, x.mayor_toque_s,
			x.visitas_relicario, x.toques_mismo_rail, x.toques_por_rail])])   # junta
		for s: Array in sig:
			texto.append("  " + _congelado(s) + "\n")   # junta
	return "".join(texto)   # junta

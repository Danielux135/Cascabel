extends SceneTree

## SONDA DE LA MESA GRANDE («CRIPTA MAYOR»). No es una prueba: no falla, imprime.
##
##     python cripta3d/herramientas/godot3d.py guion res://cripta3d/grande/sonda_grande.gd --tiempo 300 --lineas 120
##     ... -- --bolas=60 --semilla=0          (una serie; semillas 7+100·k y 11+100·k)
##     ... -- --semillas=5 --desde=0          (cinco series, cada una en su hilo)
##     ... -- --mesa=res://cripta3d/mesa_cripta.gd   (la misma sonda sobre otra mesa)
##
## El jugador de mentira es el de `cripta3d/sonda_cripta.gd` palabra por palabra:
## mismo lanzamiento, mismas condiciones para el palazo, mismas llamadas al azar.
## Con las mismas semillas, la partida es la misma que con aquella sonda.
##
## Lo que mide de más, porque es lo que la mesa grande añade (DISENO.md §7):
##   · cuánto vive la bola y cuánto de eso pasa en EL ÁBSIDE y en LA NAVE;
##   · usos por bola de cada pieza nueva;
##   · entradas, coronadas y falladas de cada raíl;
##   · por qué sumidero baja cada bola;
##   · qué fracción drena antes de 4 s tras cada salida (sumideros, ESCALINATA
##     devuelta, RELICARIO, saque);
##   · paradas: las del ball search (menos de 60 px/s durante 2 s), con su píxel,
##     y las ENCERRADAS: una bola que lleva más de 20 s sin tocar una pala ni
##     cambiar de planta, que el ball search no ve si rebota deprisa.

const MESA_POR_DEFECTO := "res://cripta3d/grande/mesa_grande.gd"
const DT := 1.0 / 120.0
const BOLAS := 60
const TOPE_BOLA := 90.0
const HILOS := 5
## La altura a la que se mira por dónde sube la bola en la nave (boca de la
## ESCALINATA).
const Y_CRUCE := 866.0
## «Drena justo después» de una salida: antes de esto.
const VENTANA_DRENA := 4.0
## Encerrada: tanto tiempo sin tocar una pala ni cambiar de planta.
const ENCERRADA := 20.0
## Lo que se vigila tras cada salida, en este orden en el informe.
const SALIDAS := ["sumidero_izq", "sumidero_der", "escalinata_devuelta", "relicario", "saque"]

func _init() -> void:
	var ruta := MESA_POR_DEFECTO
	var semillas := 1
	var desde := 0
	var bolas := BOLAS
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--mesa="):
			ruta = arg.trim_prefix("--mesa=")
		elif arg.begins_with("--semillas="):
			semillas = maxi(int(arg.trim_prefix("--semillas=")), 1)
		elif arg.begins_with("--semilla="):
			desde = maxi(int(arg.trim_prefix("--semilla=")), 0)
		elif arg.begins_with("--desde="):
			desde = maxi(int(arg.trim_prefix("--desde=")), 0)
		elif arg.begins_with("--bolas="):
			bolas = maxi(int(arg.trim_prefix("--bolas=")), 1)
	var guion := load(ruta) as GDScript
	if guion == null:
		print("no encuentro la mesa: ", ruta)
		quit()
		return
	var series: Array = []
	var k := 0
	while k < semillas:
		var hilos: Array[Thread] = []
		for j in mini(HILOS, semillas - k):
			var hilo := Thread.new()
			hilo.start(_serie.bind(guion, desde + k + j, bolas))
			hilos.append(hilo)
		for hilo in hilos:
			series.append(hilo.wait_to_finish())
		k += hilos.size()
	print("== MESA GRANDE · %d serie(s) de %d bolas · %s ==" % [semillas, bolas, ruta])
	var medias: Array = []
	for s in series.size():
		var r: Dictionary = series[s]
		var d: Array = r["duraciones"]
		medias.append(_media(d))
		print("  serie %d: media %.1f s · mediana %.1f s · paradas %d · encerradas %d · entradas a raíl por bola %.2f · ábside %.0f %%" % [
			desde + s, _media(d), _mediana(d), _total(r["paradas"]), _total(r["encerradas"]),
			float(_total(r["entradas"])) / float(r["bolas"]),
			100.0 * float(r["t_abside"]) / maxf(float(r["t_abside"]) + float(r["t_nave"]), 0.001)])
	if series.size() > 1:
		var m := _media(medias)
		var var_ := 0.0
		for x in medias:
			var_ += (float(x) - m) * (float(x) - m)
		print("  media de las medias %.1f s · desviación entre series %.1f s" % [
			m, sqrt(var_ / float(maxi(medias.size() - 1, 1)))])
	_informe(_juntar(series))
	quit()

# ------------------------------------------------------------------- una serie

func _serie(guion: GDScript, k: int, bolas: int) -> Dictionary:
	var mesa: Mesa = guion.new()
	mesa.rng.seed = 7 + 100 * k
	var rng := RandomNumberGenerator.new()
	rng.seed = 11 + 100 * k
	var tiene_zonas := mesa.has_method("zona_de")

	var entradas := {}
	var salidas := {}
	var falladas := {}
	var devueltas := {}
	var paradas := {}
	var paradas_xy := {}
	var encerradas := {}
	var encerradas_xy := {}
	var usos := {"incensarios": 0, "bumpers_nave": 0, "exvotos": 0, "exvotos_completo": 0,
		"torno_abside": 0, "relicario": 0, "palas_abside": 0, "palas_nave": 0,
		"sarcofago": 0}
	var velocidades := {}
	var cruces := {}
	var y_antes := [0.0]
	var reloj := [0.0]
	var nombres: Array = []
	for r in mesa.rampas:
		nombres.append(r.nombre)
	var i_altar := nombres.find("altar")
	var i_escalinata := nombres.find("escalinata")
	var i_sum_izq := nombres.find("sumidero_izq")
	var i_sum_der := nombres.find("sumidero_der")
	var i_lanzadera := nombres.find("lanzadera")
	var pendientes: Array = []        # [tipo, t] de las salidas de esta bola
	var salidas_tipo := {}
	var drena_tras := {}
	for s: String in SALIDAS:
		salidas_tipo[s] = 0
		drena_tras[s] = 0
	var ultimo_toque := [0.0]

	mesa.rampa_entrada.connect(func(_p: Vector2, i: int) -> void:
		var n: String = mesa.rampas[i].nombre
		entradas[n] = int(entradas.get(n, 0)) + 1
		var cubo := "%s %04d" % [n, mini(int(mesa.bolas[0].rampa_velocidad / 100.0) * 100, 1500)]
		velocidades[cubo] = int(velocidades.get(cubo, 0)) + 1)
	mesa.rampa_salida.connect(func(_p: Vector2, i: int) -> void:
		var n: String = mesa.rampas[i].nombre
		salidas[n] = int(salidas.get(n, 0)) + 1
		var tipo := ""
		if i == i_sum_izq:
			tipo = "sumidero_izq"
		elif i == i_sum_der:
			tipo = "sumidero_der"
		elif i == i_lanzadera:
			tipo = "saque"
		if tipo != "":
			salidas_tipo[tipo] += 1
			pendientes.append([tipo, reloj[0]]))
	mesa.rampa_fallada.connect(func(_p: Vector2, i: int, _r: float) -> void:
		var n: String = mesa.rampas[i].nombre
		falladas[n] = int(falladas.get(n, 0)) + 1)
	mesa.rampa_devuelta.connect(func(_p: Vector2, i: int) -> void:
		var n: String = mesa.rampas[i].nombre
		devueltas[n] = int(devueltas.get(n, 0)) + 1
		if i == i_escalinata:
			salidas_tipo["escalinata_devuelta"] += 1
			pendientes.append(["escalinata_devuelta", reloj[0]]))
	mesa.platillo_capturado.connect(func(_p: Vector2, i: int) -> void:
		if i == 1:
			usos["relicario"] += 1
		else:
			usos["sarcofago"] += 1)
	mesa.platillo_expulsado.connect(func(_p: Vector2, i: int) -> void:
		if i == 1:
			salidas_tipo["relicario"] += 1
			pendientes.append(["relicario", reloj[0]]))
	mesa.busqueda_bola.connect(func(pt: Vector2) -> void:
		var clave := "%d,%d" % [int(pt.x / 10.0) * 10, int(pt.y / 10.0) * 10]
		paradas[clave] = int(paradas.get(clave, 0)) + 1
		paradas_xy[clave] = (paradas_xy.get(clave, Vector2.ZERO) as Vector2) + pt)
	mesa.bumper_golpeado.connect(func(pt: Vector2, _f: float) -> void:
		if pt.y < 570.0:
			usos["incensarios"] += 1
		else:
			usos["bumpers_nave"] += 1)
	mesa.flipper_golpeado.connect(func(pt: Vector2, _f: float) -> void:
		ultimo_toque[0] = reloj[0]
		if pt.y < 570.0:
			usos["palas_abside"] += 1
		else:
			usos["palas_nave"] += 1)
	mesa.target_abatido.connect(func(_p: Vector2, b: int) -> void:
		if b == 2:
			usos["exvotos"] += 1)
	mesa.banco_completado.connect(func(_p: Vector2, b: int) -> void:
		if b == 2:
			usos["exvotos_completo"] += 1)
	mesa.girador_girado.connect(func(_p: Vector2, i: int, _f: float) -> void:
		if i == 2:
			usos["torno_abside"] += 1)

	var drenada := [false]
	var drenajes := {"izq": 0, "centro": 0, "der": 0}
	mesa.bola_drenada.connect(func() -> void:
		drenada[0] = true
		var x: float = mesa.bolas[0].pos.x
		drenajes["izq" if x < 110.0 else ("der" if x > 290.0 else "centro")] += 1
		var vistos := {}
		for ev: Array in pendientes:
			var tipo: String = ev[0]
			if reloj[0] - float(ev[1]) < VENTANA_DRENA and not vistos.has(tipo):
				vistos[tipo] = true
				drena_tras[tipo] += 1)

	var dt := DT
	var cortadas := 0
	var t_abside := 0.0
	var t_nave := 0.0
	var t_rail := 0.0
	var t_alta := 0.0
	var duraciones: Array = []
	var bajadas_por_bola: Array = []
	for _n in bolas:
		mesa.nueva_bola()
		mesa.reiniciar_targets()
		drenada[0] = false
		pendientes.clear()
		ultimo_toque[0] = reloj[0]
		var zona_antes := ""
		var avisada := false
		var t := 0.0
		var carga := 0.0
		var pulso_i := 0.0
		var pulso_d := 0.0
		var descanso_i := 0.0
		var descanso_d := 0.0
		while not drenada[0] and t < TOPE_BOLA:
			var b: Bola = mesa.bolas[0]
			var lanzar := false
			if b.en_carril and b.libre():
				carga += dt
				lanzar = carga < 1.0
				if carga > 1.2:
					carga = 0.0
			else:
				carga = 0.0
			if lanzar:
				mesa.cargar_lanzador(dt)
			elif mesa.cargando:
				mesa.soltar_lanzador()
			pulso_i = maxf(pulso_i - dt, 0.0)
			pulso_d = maxf(pulso_d - dt, 0.0)
			descanso_i = maxf(descanso_i - dt, 0.0)
			descanso_d = maxf(descanso_d - dt, 0.0)
			# EL FIGURANTE de `sonda_cripta.gd`, sin tocarle una coma.
			if b.libre() and b.vel.y > -20.0:
				for k2 in mesa.flippers.size():
					var f: Flipper = mesa.flippers[k2]
					if not f.en_capa(b.capa):
						continue
					var d := b.pos - f.eje
					var lado: int = mesa.get("lado_pala")[k2]
					var ocupada := (pulso_i > 0.0 or descanso_i > 0.0) if lado < 0 \
						else (pulso_d > 0.0 or descanso_d > 0.0)
					if ocupada:
						continue
					if absf(d.y + 12.0) < 18.0 and d.x * float(-lado) > f.longitud * 0.25 \
							and absf(d.x) < f.longitud + 8.0 \
							and rng.randf() < 0.5:
						var pulso := rng.randf_range(0.08, 0.2)
						if lado < 0:
							pulso_i = pulso
							descanso_i = pulso + 0.35
						else:
							pulso_d = pulso
							descanso_d = pulso + 0.35
			for k2 in mesa.flippers.size():
				var lado: int = mesa.get("lado_pala")[k2]
				mesa.flippers[k2].pulsado = (pulso_i if lado < 0 else pulso_d) > 0.0
			mesa.avanzar(dt)
			t += dt
			reloj[0] += dt
			if drenada[0]:
				break
			b = mesa.bolas[0]
			# Por dónde cruza la línea de la boca de la ESCALINATA una bola del
			# tablero que sube deprisa y casi recta: es dónde tiene que estar la boca.
			if b.libre() and b.capa == Mesa.CAPA_TABLERO and y_antes[0] > Y_CRUCE 					and b.pos.y <= Y_CRUCE and b.vel.length() >= 500.0 					and -b.vel.normalized().y > 0.45:
				var cx := "%03d" % (int(b.pos.x / 10.0) * 10)
				cruces[cx] = int(cruces.get(cx, 0)) + 1
			y_antes[0] = b.pos.y if b.libre() else 0.0
			if b.capa == Mesa.CAPA_ALTA:
				t_alta += dt
			if not b.libre():
				t_rail += dt
			elif tiene_zonas:
				var z: String = mesa.call("zona_de", b.pos)
				if z == "abside":
					t_abside += dt
				elif z == "nave":
					t_nave += dt
				if z != zona_antes:
					zona_antes = z
					ultimo_toque[0] = reloj[0]
			if b.tocando_flipper or b.en_carril or b.platillo >= 0:
				ultimo_toque[0] = reloj[0]
			if not avisada and reloj[0] - ultimo_toque[0] > ENCERRADA:
				avisada = true
				var pt := b.pos
				var clave := "%d,%d" % [int(pt.x / 10.0) * 10, int(pt.y / 10.0) * 10]
				encerradas[clave] = int(encerradas.get(clave, 0)) + 1
				encerradas_xy[clave] = (encerradas_xy.get(clave, Vector2.ZERO) as Vector2) + pt
		if t >= TOPE_BOLA:
			cortadas += 1
		duraciones.append(t)
	return {"bolas": bolas, "duraciones": duraciones, "cortadas": cortadas,
		"t_abside": t_abside, "t_nave": t_nave, "t_rail": t_rail, "t_alta": t_alta,
		"nombres": nombres, "entradas": entradas, "salidas": salidas,
		"falladas": falladas, "devueltas": devueltas, "usos": usos,
		"paradas": paradas, "paradas_xy": paradas_xy,
		"encerradas": encerradas, "encerradas_xy": encerradas_xy,
		"salidas_tipo": salidas_tipo, "drena_tras": drena_tras, "drenajes": drenajes,
		"velocidades": velocidades, "cruces": cruces}

# --------------------------------------------------------------------- informe

func _informe(r: Dictionary) -> void:
	var bolas := int(r["bolas"])
	var fb := float(bolas)
	var d: Array = r["duraciones"]
	var orden := d.duplicate()
	orden.sort()
	print("TOTAL %d bolas · media %.1f s · mediana %.1f s · la más corta %.1f · la más larga %.1f · cortadas a 90 s %d" % [
		bolas, _media(d), _mediana(d), orden[0], orden[orden.size() - 1], r["cortadas"]])
	var ta := float(r["t_abside"])
	var tn := float(r["t_nave"])
	var tr := float(r["t_rail"])
	print("tiempo por bola: ÁBSIDE %.1f s · NAVE %.1f s · en raíl/platillo %.1f s · en capa alta %.1f s" % [
		ta / fb, tn / fb, tr / fb, float(r["t_alta"]) / fb])
	var dr: Dictionary = r["drenajes"]
	print("por dónde drena: izquierda %d · centro %d · derecha %d" % [dr["izq"], dr["centro"], dr["der"]])
	var entradas: Dictionary = r["entradas"]
	var salidas: Dictionary = r["salidas"]
	var falladas: Dictionary = r["falladas"]
	var devueltas: Dictionary = r["devueltas"]
	print("raíles (por bola entre paréntesis):")
	var total := 0
	for n: String in r["nombres"]:
		var e := int(entradas.get(n, 0))
		if n != "sumidero_izq" and n != "sumidero_der" and n != "lanzadera":
			total += e
		print("  %-13s entradas %4d (%.2f) · coronadas %4d · falladas %4d · devueltas %4d" % [
			n, e, float(e) / fb, int(salidas.get(n, 0)), int(falladas.get(n, 0)),
			int(devueltas.get(n, 0))])
	print("  entradas a raíl por bola, sin saque ni sumideros: %.2f · con todo: %.2f" % [
		float(total) / fb, float(_total(entradas)) / fb])
	var usos: Dictionary = r["usos"]
	var texto := ""
	for clave: String in usos:
		texto += "%s %.2f · " % [clave, float(usos[clave]) / fb]
	print("usos por bola: ", texto)
	var vel: Dictionary = r["velocidades"]
	var cubos := vel.keys()
	cubos.sort()
	var linea := ""
	var previo := ""
	for c: String in cubos:
		var n := c.get_slice(" ", 0)
		if n == "sumidero_izq" or n == "sumidero_der":
			continue
		if n != previo:
			if linea != "":
				print(linea)
			linea = "  velocidad de entrada %-11s" % n
			previo = n
		linea += " %s:%d" % [c.get_slice(" ", 1), vel[c]]
	if linea != "":
		print(linea)
	var cr: Dictionary = r["cruces"]
	var ks := cr.keys()
	ks.sort()
	var tx := ""
	for c: String in ks:
		tx += " %s:%d" % [c, cr[c]]
	print("cruzan y=%.0f subiendo a ≥500 px/s, por x:%s" % [Y_CRUCE, tx])
	print("drena antes de %.0f s tras cada salida:" % VENTANA_DRENA)
	var st: Dictionary = r["salidas_tipo"]
	var dt_: Dictionary = r["drena_tras"]
	for s: String in SALIDAS:
		print("  %-20s %4d de %4d (%3.0f %%)" % [s, int(dt_[s]), int(st[s]),
			100.0 * float(dt_[s]) / float(maxi(int(st[s]), 1))])
	_celdas("paradas (ball search)", r["paradas"], r["paradas_xy"])
	_celdas("encerradas (más de %.0f s sin pala ni cambio de planta)" % ENCERRADA,
		r["encerradas"], r["encerradas_xy"])

func _celdas(titulo: String, cuenta: Dictionary, xy: Dictionary) -> void:
	var claves := cuenta.keys()
	claves.sort_custom(func(a: String, b: String) -> bool:
		return cuenta[a] > cuenta[b] if cuenta[a] != cuenta[b] else a < b)
	print("%s: %d en total. Por celda de 10 px, con el píxel medio:" % [titulo, _total(cuenta)])
	for clave: String in claves.slice(0, 16):
		var pt: Vector2 = (xy[clave] as Vector2) / float(cuenta[clave])
		print("  %s × %d   (%.0f, %.0f)" % [clave, cuenta[clave], pt.x, pt.y])

# ------------------------------------------------------------------ utilidades

func _media(lista: Array) -> float:
	var s := 0.0
	for x in lista:
		s += float(x)
	return s / float(maxi(lista.size(), 1))

func _mediana(lista: Array) -> float:
	var orden := lista.duplicate()
	orden.sort()
	return float(orden[orden.size() / 2]) if not orden.is_empty() else 0.0

func _total(d: Dictionary) -> int:
	var s := 0
	for clave in d:
		s += int(d[clave])
	return s

func _sumar_claves(a: Dictionary, b: Dictionary) -> void:
	for clave in b:
		var v: Variant = b[clave]
		if v is Vector2:
			a[clave] = (a.get(clave, Vector2.ZERO) as Vector2) + (v as Vector2)
		elif v is float:
			a[clave] = float(a.get(clave, 0.0)) + float(v)
		else:
			a[clave] = int(a.get(clave, 0)) + int(v)

func _juntar(series: Array) -> Dictionary:
	var t: Dictionary = (series[0] as Dictionary).duplicate(true)
	for k in range(1, series.size()):
		var r: Dictionary = series[k]
		t["bolas"] = int(t["bolas"]) + int(r["bolas"])
		(t["duraciones"] as Array).append_array(r["duraciones"])
		t["cortadas"] = int(t["cortadas"]) + int(r["cortadas"])
		for clave: String in ["t_abside", "t_nave", "t_rail", "t_alta"]:
			t[clave] = float(t[clave]) + float(r[clave])
		for clave: String in ["entradas", "salidas", "falladas", "devueltas", "usos",
				"paradas", "paradas_xy", "encerradas", "encerradas_xy", "salidas_tipo",
				"drena_tras", "drenajes", "velocidades", "cruces"]:
			_sumar_claves(t[clave], r[clave])
	return t

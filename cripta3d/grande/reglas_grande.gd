extends RefCounted

## LAS REGLAS Y LOS RÓTULOS DE LO NUEVO de la mesa grande. Los comparten las dos
## escenas (`cripta_grande.gd` y `prueba_grande.gd`), igual que la cámara.
##
## La escena de siempre no sabe de las piezas nuevas: un raíl de nombre nuevo no
## da ni puntos ni aviso, el platillo nuevo se anunciaba «SARCÓFAGO», el banco
## nuevo contaba como LÁPIDAS y los bumpers de arriba como BRASEROS. Aquí se
## arregla DETRÁS de lo de siempre, sin quitarle nada:
##
##   · ESCALINATA y ALTAR pagan, cuentan en el combo (el ocho) y avisan con su
##     rótulo, igual que GALERÍA, TOBOGÁN, CORO o CATACUMBA (`al_completar`).
##   · El RELICARIO se anuncia RELICARIO y cuenta aparte del SARCÓFAGO.
##   · Los EXVOTOS tienen cuenta propia y avisan con su nombre.
##   · Los INCENSARIOS cuentan aparte de los BRASEROS.
##   · Bajar por un SUMIDERO avisa a dónde: «AL CORO» o «A LA PALA IZQUIERDA».
##
## Los rótulos salen de `MesaGrande.ROTULOS_GRANDE` y de `MesaCripta.ROTULOS`.

const Escena := preload("res://cripta3d/cripta_3d.gd")
const MesaGrande := preload("res://cripta3d/grande/mesa_grande.gd")
const MesaCripta := preload("res://cripta3d/mesa_cripta.gd")

## Lo que paga completar cada raíl nuevo (como `TIROS` de la escena). SIN
## DECIDIR: la ESCALINATA vale lo que la GALERÍA y el CORO (sube a la otra
## planta), y el ALTAR lo que el TOBOGÁN (y además lleva al RELICARIO).
const TIROS_GRANDE := {"escalinata": 1500, "altar": 1200}
## Las cuentas nuevas del panel de ayuda (H), y detrás de cuál de siempre van.
const CUENTAS_GRANDE := [
	["incensarios", "bumpers"], ["exvotos", "escudos"], ["relicario", "platillo"],
	["escalinata", "gusano"], ["altar", "escalinata"],
]

## Detrás de `super._preparar_cuentas()`: abre las cuentas nuevas.
func preparar_cuentas(escena: Escena) -> void:
	for par: Array in CUENTAS_GRANDE:
		var clave: String = par[0]
		if escena.cuentas.has(clave):
			continue
		escena.cuentas[clave] = 0
		var donde := escena._orden_cuentas.find(str(par[1]))
		if donde < 0:
			escena._orden_cuentas.append(clave)
		else:
			escena._orden_cuentas.insert(donde + 1, clave)

## El rótulo de una clave de cuenta o de raíl: el de la mesa grande si lo hay, si
## no el de siempre.
func rotulo(clave: String) -> String:
	return str(MesaGrande.ROTULOS_GRANDE.get(clave, MesaCripta.ROTULOS.get(clave, clave)))

## Detrás de `super._refrescar_marcador()`: el panel de ayuda con los rótulos de
## las cuentas nuevas (la escena de siempre solo mira `MesaCripta.ROTULOS` y las
## escribía tal cual, en minúsculas y sin tildes).
func refrescar_marcador(escena: Escena) -> void:
	if escena.marcador == null:
		return
	var lista: Array = []
	for clave: String in escena._orden_cuentas:
		lista.append([rotulo(clave), escena.cuentas[clave]])
	escena.marcador.cuentas = lista

## Detrás de `super._conectar_reglas()`: cada suceso habla primero la escena de
## siempre y después esto, que corrige su cuenta y pisa su aviso.
func conectar(escena: Escena) -> void:
	var mesa := escena.mesa as MesaGrande
	if mesa == null:
		return
	mesa.bumper_golpeado.connect(func(q: Vector2, _f: float) -> void:
		if mesa.zona_de(q) == "abside":
			escena.cuentas["bumpers"] -= 1
			escena.cuentas["incensarios"] += 1)
	mesa.platillo_capturado.connect(func(_p: Vector2, i: int) -> void:
		if i != MesaGrande.PLATILLO_RELICARIO:
			return
		escena.cuentas["platillo"] -= 1
		escena.cuentas["relicario"] += 1
		escena._avisar("%s +%d" % [rotulo("relicario"), 5000 * escena.multiplicador],
			Escena.ORO)
		escena._refrescar_marcador())
	mesa.banco_completado.connect(func(_p: Vector2, banco: int) -> void:
		var clave := escena._clave_banco(banco)
		if MesaGrande.ROTULOS_GRANDE.has(clave):
			escena._avisar("%s · BANCO COMPLETO" % rotulo(clave), Escena.ORO))
	mesa.rampa_entrada.connect(func(_p: Vector2, i: int) -> void:
		var destino := ""
		if i == MesaGrande.RAIL_SUMIDERO_IZQ:
			destino = "A LA PALA IZQUIERDA"
		elif i == MesaGrande.RAIL_SUMIDERO_DER:
			destino = "AL " + MesaCripta.ROTULOS["estacion"]
		if destino != "":
			escena._avisar("%s · %s" % [rotulo(mesa.rampas[i].nombre), destino],
				Escena.TENUE))

## Lo que paga un raíl nuevo al completarlo. Devuelve si lo ha hecho: si no, la
## escena hace lo de siempre (`super._al_completar`). Es la misma regla que la de
## siempre (`cripta_3d.gd:_al_completar`) con la tabla de aquí.
func al_completar(escena: Escena, indice: int) -> bool:
	var nombre := escena.mesa.rampas[indice].nombre
	if not TIROS_GRANDE.has(nombre):
		return false
	var toca := escena._campana_recien
	escena._campana_recien = false
	escena.sonido.reproducir("rampa_salida")
	if escena._combo > 0.0:
		escena.multiplicador = mini(escena.multiplicador + 1, 5)
	escena._combo = Escena.DURACION_COMBO
	escena.cuentas[nombre] += 1
	escena._sumar(int(TIROS_GRANDE[nombre]))
	var texto := rotulo(nombre)
	if escena.multiplicador > 1:
		texto += " ×%d" % escena.multiplicador
	if toca:
		texto += " · TOCA LA %s · TODO VALE DOBLE" % escena._rotulo_campana()
	escena._avisar(texto, Escena.ORO)
	escena._refrescar_marcador()
	return true

# ------------------------------------------------------------ los nombres de la hoja

## El nombre con que la hoja de la prueba enseña cada pieza (`prueba.gd:
## _rotulo_de_pieza`), para que las nuevas salgan aparte de las viejas. "" es «el
## de siempre».
func rotulo_de_pieza(mesa: MesaGrande, tipo: String, i: int, donde: Vector2) -> String:
	match tipo:
		"bumper":
			return rotulo("incensarios") if mesa.zona_de(donde) == "abside" \
				else rotulo("bumpers")
		"diana":
			if i >= 0 and i < mesa.info_bancos.size():
				return str(mesa.info_bancos[i].get("rotulo", ""))
		"torno":
			if i >= 0 and i < mesa.info_tornos.size():
				return str(mesa.info_tornos[i].get("rotulo", ""))
		"platillo":
			return rotulo("relicario") if i == MesaGrande.PLATILLO_RELICARIO \
				else rotulo("platillo")
		"pala":
			if i == MesaGrande.PALA_ABSIDE_IZQ or i == MesaGrande.PALA_ABSIDE_DER:
				return "PALAS DEL %s" % rotulo("abside").trim_prefix("EL ")
			if i >= 0 and i < mesa.flippers.size() and mesa.flippers[i] == mesa.flipper_estacion:
				return "PALA DEL %s" % rotulo("estacion")
			return "PALAS DE %s" % rotulo("nave")
		"rail":
			if i < 0 or i >= mesa.rampas.size():
				return ""
			var texto := rotulo(mesa.rampas[i].nombre)
			if i == MesaGrande.RAIL_SUMIDERO_IZQ:
				texto += " IZQUIERDO"
			elif i == MesaGrande.RAIL_SUMIDERO_DER:
				texto += " DERECHO"
			return texto
		"cubierta":
			if i >= 0 and i < mesa.plataformas.size():
				return rotulo("altar") if mesa.plataformas[i] == mesa.altar \
					else rotulo("estacion")
	return ""

## Las zonas de la mesa para la hoja: «nombre;x0;y0;x1;y1».
func zonas_de_mesa() -> PackedStringArray:
	var lineas := PackedStringArray()
	for par: Array in [["abside", MesaGrande.ZONA_ABSIDE], ["nave", MesaGrande.ZONA_NAVE]]:
		var z: Rect2 = par[1]
		lineas.append("%s;%d;%d;%d;%d" % [rotulo(str(par[0])), int(round(z.position.x)),
			int(round(z.position.y)), int(round(z.end.x)), int(round(z.end.y))])
	return lineas

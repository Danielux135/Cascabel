extends "res://render/nodo_sonido.gd"

## EL SONIDO DE «UNA NOCHE», encima del de siempre.
##
## Hereda del nodo de sonido de la mesa y le suma los once sonidos nuevos de
## `sonido/` (generados por `herramientas/sonidos_noche.py`, sin ninguna voz).
## Lo que ya sonaba sigue sonando igual, salvo:
##   * CALLADOS: lo que en la prueba decía otra cosa y aquí sobra.
##   * CAMBIOS: lo que la mesa pide con un nombre y aquí suena con otro
##     (la base pide «atrasar» al armarse la campana: aquí es la esquila).
##
## Voces: «alba» y «hora» tienen su reproductor propio (no se cortan por nada);
## campanadas y esquilas van en una rueda de ocho, y lo de la vela en una de dos.
## Una hora (golpe y hasta tres campanadas de 2,5 s cada 0,9 s) más un tintín de
## carga caben a la vez sin pisarse.
##
## NIVELES. El volumen final de cada sonido es su `db` de aquí + el interruptor
## de su grupo (`campanas_db`, `esquila_db`, `vela_db`, que salen de numeros.cfg).
## Los wav nuevos salen a pico -3 dBFS; el `db` de aquí los deja en la liga de los
## de la mesa (pico de cada uno, ya con su `db`): bumper -9,4 · banco -8,1 ·
## rampa_fuerte -5,6 · atrasar -7,3 · combo -3,2. La tabla entera está en la
## respuesta del paquete y en `AJUSTES_NOCHE`.
##
## EL SONIDO DE CRIPTA, «LA CAMPANA» (paso 2 de la propuesta de sonido, 11-dic). Con
## `cripta` (`[sonido] cripta` de numeros.cfg) suena lo que enseña la campana:
##   * el golpe de carga («carga») en vez del tintín de carga, que se retira;
##   * la LLAMADA: la campana lista repite el tintín de armarse, más flojo
##     (`llamada_db`), cada `llamada_cada_s`; calla con la bola en el saque y, con
##     `llamada_arriba` en false, con la bola arriba. Se pregunta cada fotograma
##     (`mirar_campana`): no se enciende y se olvida;
##   * la soga que se tensa, el raíl fallado, el chorro de cascabeles medio segundo
##     después de la campanada (`chorro`), los granos del repique que crece
##     (`repique`), el pozo en vez del «drenaje» de la mesa y el derrame en su talla
##     (`derrame`);
##   * EL AGACHE: mientras arranca una campanada, los golpes de la mesa bajan
##     `agache_db` (por volumen, sin efectos).
## Los niveles de estos son los de la mezcla del borrador (`AJUSTES_CRIPTA`), más
## `ensena_db` en lo que enseña. Lo aprendido (carga, tintín, soga, campanadas) y lo
## que informa por su talla (chorro, pozo, derrame, raíl fallado) suena igual cada
## vez; solo los granos del repique varían de tono. Con `cripta` en false TODO suena
## como el 7-dic: ninguno de estos suena y los demás interruptores de cripta no hacen
## nada. Los wav salen de `herramientas/sonidos_cripta.py`.
##
## EL SONIDO DE CRIPTA, «LA MESA» (paso 4, 11-dic). Con `cripta` y `mesa_cripta` a la vez:
##   * los golpes de la mesa que venían del 2D (`CALLADOS_MESA`) se callan, y cada pieza
##     suena con lo suyo (`MESA_CRIPTA`). Los pide la demo desde el sitio que sabe qué
##     pieza es (`golpe_mesa`); la pala, la caída y el banco completo los convierte aquí
##     (`CAMBIOS_MESA`). Completar un raíl que da puntos queda MUDO (decidido el 10-dic);
##   * EL TOPE DE RÁFAGAS: una pieza no repite antes de `PIEZA_HUECO_S` y, como mucho,
##     `tope_rafaga` golpes de mesa nuevos en cada `RAFAGA_S`. Los raíles no cuentan ni se
##     saltan (tampoco la campana ni la vela, que van por otro sitio); la pala no cuenta
##     en el tope, pero sí guarda sus 70 ms;
##   * EL AIRE de la sala, siempre, y LA LLAMA, con la vela encendida: dos bucles que se
##     preguntan cada fotograma (`mirar_sala`). Callan en la portada (`mudo`), se paran
##     con la pausa y `callar_todo` los alcanza;
##   * los golpes de la mesa nuevos también bajan con el agache de la campanada.
## Volumen: `db` de `AJUSTES_MESA` (el pico del borrador + 3) más `mesa_db` (golpes y
## raíles), `pala_db` (la pala) o `sala_db` (aire y llama). Con `mesa_cripta` en false
## los golpes de la mesa suenan como el 7-dic y nada de esto suena.
##
## LAS MEJORAS (22-dic). Con `mejoras_suena` (`[sonido] mejoras` de numeros.cfg) suenan los
## sitios que se encienden, la mejora que se coge, los braseros seguidos, los huesos de la fila
## de lápidas y la gota de cera que sube; y, para el libro y las mejoras que vengan, la misión,
## la cera ganada, la tercera campanada, el cuenco, el fuelle y el pabilo. No dependen de
## `cripta`.
##   * De serie (false) no hacen NADA: ni cargan sus wav ni crean reproductores. Se preparan la
##     primera vez que `mejoras_suena` se pone en true (`_preparar_mejoras`).
##   * Van por ruedas suyas: no le quitan la voz a nada de lo de antes.
##   * Los pide la escena con un método cada uno (de `oferta_abierta` a `cuenco`), no por su
##     nombre: `reproducir("mejora_cogida")` no suena. Los de las cuatro que se añaden
##     (cuenco, fuelle, pabilo, tres golpes) los reparte `mejora_actua`, que la escena llama
##     con la señal del mismo nombre de `mejoras_noche.gd`.
##   * TRES ESPERAN SU SITIO en vez de sonar encima de lo que los provoca: la oferta (llega con
##     una campanada, y con la hora espera a que se den las suyas), la cera ganada (igual) y la
##     gota (la fila acaba con una losa que cae). `mejoras_esperando()` dice los que esperan.
##   * Volumen: `db` de `AJUSTES_MEJORAS` más `mejoras_db`, sin pasar de `MEJORAS_TECHO_DB`. Los
##     niveles se han puesto MIDIENDO (la fuerza de cada uno contra la de los de hoy), sin oírlos.
## Los wav salen también de `herramientas/sonidos_cripta.py` (su paso 5).

const RUTA_NOCHE := "res://cripta3d/una_noche/sonido/%s.wav"
const NUEVOS: Array[String] = ["campanada_chica", "campanada_mediana", "campanada_grande",
	"hora", "alba", "esquila_carga", "esquila_armada", "cera_cae", "vela_enciende",
	"vela_baja", "vela_apagada"]
const CALLADOS: Array[String] = ["rampa_fuerte", "combo", "salvaguarda", "reloj"]
const CAMBIOS := {"atrasar": "esquila_armada"}

## `db`: volumen base del sonido. `tono`: cuánto se desafina al azar cada vez
## (cero en lo que se cuenta o se aprende: las campanadas y la hora van clavadas).
## `grupo`: qué interruptor de volumen le suma.
const AJUSTES_NOCHE := {
	"campanada_chica":   {"db":  0.0, "tono": 0.0,  "grupo": "campanas"},
	"campanada_mediana": {"db":  0.0, "tono": 0.0,  "grupo": "campanas"},
	"campanada_grande":  {"db":  0.0, "tono": 0.0,  "grupo": "campanas"},
	"hora":              {"db":  1.0, "tono": 0.0,  "grupo": "campanas"},
	"alba":              {"db": -1.0, "tono": 0.0,  "grupo": "campanas"},
	"esquila_carga":     {"db": -7.0, "tono": 0.02, "grupo": "esquila"},
	"esquila_armada":    {"db": -3.0, "tono": 0.0,  "grupo": "esquila"},
	"cera_cae":          {"db": -6.0, "tono": 0.03, "grupo": "vela"},
	"vela_enciende":     {"db": -6.0, "tono": 0.0,  "grupo": "vela"},
	"vela_baja":         {"db": -8.0, "tono": 0.02, "grupo": "vela"},
	"vela_apagada":      {"db": -3.0, "tono": 0.0,  "grupo": "vela"},
}
## LOS DE CRIPTA (paso 2, la campana). Solo suenan con `cripta`.
const CRIPTA: Array[String] = ["carga", "soga_tensa", "rail_fallado", "chorro_chico",
	"chorro_mediano", "chorro_grande", "repique_1", "repique_2", "repique_3", "repique_4",
	"repique_5", "pozo", "derrame_chico", "derrame_mediano", "derrame_grande"]
## Con `cripta`, lo que la mesa pide con un nombre y aquí suena con otro: perder la
## bola es el pozo (la mesa lo pide al drenar, como «drenaje»).
const CAMBIOS_CRIPTA := {"drenaje": "pozo"}
## `db`: el pico que el borrador le daba en su mezcla, más 3 (los wav van a -3 dBFS):
## así suena en el juego como sonaba en el borrador (la tabla de
## `noche_11dic/sonido/prep/tabla_sonidos.md`, columna «pico del borrador»).
## `tono`: lo que se desafina al azar (cero en lo que se aprende o informa; el
## repique, ±5 %, lo que le ponía el borrador C). `grupo`: «ensena» suma `ensena_db`;
## «repique», nada.
const AJUSTES_CRIPTA := {
	"carga":           {"db":  -8.7, "tono": 0.0,  "grupo": "ensena"},
	"soga_tensa":      {"db": -10.0, "tono": 0.0,  "grupo": "ensena"},
	"rail_fallado":    {"db": -10.2, "tono": 0.0,  "grupo": "ensena"},
	"chorro_chico":    {"db":  -7.5, "tono": 0.0,  "grupo": "ensena"},
	"chorro_mediano":  {"db":  -7.5, "tono": 0.0,  "grupo": "ensena"},
	"chorro_grande":   {"db":  -7.5, "tono": 0.0,  "grupo": "ensena"},
	"pozo":            {"db":  -4.5, "tono": 0.0,  "grupo": "ensena"},
	"derrame_chico":   {"db": -11.0, "tono": 0.0,  "grupo": "ensena"},
	"derrame_mediano": {"db": -11.0, "tono": 0.0,  "grupo": "ensena"},
	"derrame_grande":  {"db": -11.0, "tono": 0.0,  "grupo": "ensena"},
	"repique_1":       {"db": -24.0, "tono": 0.05, "grupo": "repique"},
	"repique_2":       {"db": -22.0, "tono": 0.05, "grupo": "repique"},
	"repique_3":       {"db": -21.0, "tono": 0.05, "grupo": "repique"},
	"repique_4":       {"db": -20.0, "tono": 0.05, "grupo": "repique"},
	"repique_5":       {"db": -19.0, "tono": 0.05, "grupo": "repique"},
}
## EL REPIQUE QUE CRECE: cada golpe que suma lleva encima 1 grano, y uno más al pasar
## de cada corte del repique que se lleva (los del borrador A, `campana_manda.py`,
## `granos()`): 1 hasta 1500, 2 hasta 3000, 3 hasta 5000, 4 hasta 8000 y 5 desde ahí.
const REPIQUE_CORTES: Array[float] = [1500.0, 3000.0, 5000.0, 8000.0]
## Lo que pasa, como poco, entre dos tandas de granos (s): el borrador A no ponía
## granos encima de un golpe si los anteriores sonaron hace menos de esto.
const REPIQUE_HUECO_S := 0.25
## EL DERRAME, en su talla. El borrador A le daba `clip(round(perdido / 600), 2, 8)`
## granos; aquí hay tres ficheros (3, 6 y 8 granos) y cada uno se lleva los que le
## caen más cerca: chico por debajo de 2700 de repique perdido (hasta 4 granos),
## mediano por debajo de 4500 (5 a 7) y grande desde ahí (8). Por debajo de 300 no
## suena: el borrador tampoco lo ponía.
const DERRAME_MIN := 300.0
const DERRAME_MEDIANO := 2700.0
const DERRAME_GRANDE := 4500.0
## El chorro de cascabeles va este rato después de la campanada (s).
const CHORRO_TRAS_S := 0.5
## EL AGACHE de los golpes de la mesa al arrancar una campanada: `agache_db` entero
## durante `AGACHE_S` y, en `AGACHE_VUELTA_S` más, de vuelta a cero en línea recta.
## Elegidos aquí, sin oírlos.
const AGACHE_S := 0.4
const AGACHE_VUELTA_S := 0.4
const CAMPANADAS: Array[String] = ["campanada_chica", "campanada_mediana", "campanada_grande"]
## Con `agache_hora` (17-dic), estos también agachan, con el mismo agache y los mismos tiempos.
const AGACHAN_CON_HORA: Array[String] = ["hora", "alba"]
## Con `aire_calla_al_final` (17-dic): lo que tarda el aire en callar del todo (s), bajando
## en línea recta de su volumen a nada. Elegido aquí, sin oírlo.
const FUNDIDO_AIRE_S := 1.0
## LOS DE LA MESA (paso 4). Solo suenan con `cripta` y `mesa_cripta`.
const MESA_CRIPTA: Array[String] = ["rail_entrar", "saque", "sumidero", "brasero_sin_nota",
	"incensario_sin_nota", "brasero_afinado_re4", "brasero_afinado_la4", "brasero_afinado_fa4",
	"incensario_afinado_sol5", "incensario_afinado_re6", "incensario_afinado_do6", "lapida",
	"escudo", "exvoto", "banco_completo", "sarcofago", "relicario", "goma", "poste", "torno",
	"lanzador", "bola_nueva", "caida_rail", "pala_pulsar", "aire_sala_bucle", "llama_bucle"]
## Con la mesa de cripta, los golpes del 2D que la mesa pide sin decir qué pieza es se
## callan: los pide la demo con su nombre. «rampa_salida» (completar un raíl que da puntos)
## y «rampa_fallada» quedan mudos (fallar con la soga tensa suena a `rail_fallado`).
const CALLADOS_MESA: Array[String] = ["bumper", "target", "rampa_entrada", "rampa_fallada",
	"platillo", "rampa_salida"]
## Y los que sí se saben por el nombre: pulsar una pala, caerse de un raíl y el banco completo.
const CAMBIOS_MESA := {"flipper": "pala_pulsar", "caida": "caida_rail", "banco": "banco_completo"}
## `db`: el pico que el borrador le daba en su mezcla, más 3 (en los dos bucles, lo que baja
## el fichero para quedar al nivel medio del borrador). `tono`: lo que se desafina al azar:
## la cifra del borrador; donde el borrador no la daba, la del sonido de hoy al que
## sustituye (diana 0,08 · banco y platillo 0 · caída 0,05 · entrada de rampa 0,02), y 0 en
## lo que hoy no suena (lanzador, bola nueva) y en los afinados (cada uno es una nota).
## `grupo`: «mesa» (cuenta en el tope y suma `mesa_db`), «rail» (suma `mesa_db`, no cuenta ni
## se salta), «pala» (suma `pala_db`, no cuenta en el tope) y «sala» (los bucles, `sala_db`).
const AJUSTES_MESA := {
	"rail_entrar":             {"db": -11.0, "tono": 0.07, "grupo": "rail"},
	"saque":                   {"db": -11.0, "tono": 0.02, "grupo": "rail"},
	"sumidero":                {"db": -10.2, "tono": 0.02, "grupo": "rail"},
	"brasero_sin_nota":        {"db":  -8.0, "tono": 0.07, "grupo": "mesa"},
	"incensario_sin_nota":     {"db": -12.0, "tono": 0.07, "grupo": "mesa"},
	"brasero_afinado_re4":     {"db":  -7.5, "tono": 0.0,  "grupo": "mesa"},
	"brasero_afinado_la4":     {"db":  -7.5, "tono": 0.0,  "grupo": "mesa"},
	"brasero_afinado_fa4":     {"db":  -7.5, "tono": 0.0,  "grupo": "mesa"},
	"incensario_afinado_sol5": {"db": -10.2, "tono": 0.0,  "grupo": "mesa"},
	"incensario_afinado_re6":  {"db": -10.2, "tono": 0.0,  "grupo": "mesa"},
	"incensario_afinado_do6":  {"db": -10.2, "tono": 0.0,  "grupo": "mesa"},
	"lapida":                  {"db":  -6.9, "tono": 0.08, "grupo": "mesa"},
	"escudo":                  {"db":  -8.7, "tono": 0.08, "grupo": "mesa"},
	"exvoto":                  {"db": -11.9, "tono": 0.08, "grupo": "mesa"},
	"banco_completo":          {"db":  -5.0, "tono": 0.0,  "grupo": "mesa"},
	"sarcofago":               {"db":  -3.0, "tono": 0.0,  "grupo": "mesa"},
	"relicario":               {"db":  -9.4, "tono": 0.0,  "grupo": "mesa"},
	"goma":                    {"db": -12.0, "tono": 0.07, "grupo": "mesa"},
	"poste":                   {"db": -20.0, "tono": 0.07, "grupo": "mesa"},
	"torno":                   {"db": -13.0, "tono": 0.07, "grupo": "mesa"},
	"lanzador":                {"db": -10.2, "tono": 0.0,  "grupo": "mesa"},
	"bola_nueva":              {"db": -16.0, "tono": 0.0,  "grupo": "mesa"},
	"caida_rail":              {"db":  -7.0, "tono": 0.05, "grupo": "mesa"},
	"pala_pulsar":             {"db": -20.1, "tono": 0.06, "grupo": "pala"},
	"aire_sala_bucle":         {"db": -22.9, "tono": 0.0,  "grupo": "sala"},
	"llama_bucle":             {"db": -22.6, "tono": 0.0,  "grupo": "sala"},
}
## Los afinados de cada brasero y cada incensario, por su número (0, 1, 2), con
## `braseros_afinados`. Las notas del borrador A.
const BRASEROS_AFINADOS: Array[String] = ["brasero_afinado_re4", "brasero_afinado_la4",
	"brasero_afinado_fa4"]
const INCENSARIOS_AFINADOS: Array[String] = ["incensario_afinado_sol5", "incensario_afinado_re6",
	"incensario_afinado_do6"]
## EL TOPE DE RÁFAGAS (D2, «Contra el barullo», regla 2): una pieza no repite antes de esto (s)…
const PIEZA_HUECO_S := 0.07
## …y en cada tramo de este largo (s) caben como mucho `tope_rafaga` golpes de mesa nuevos.
const RAFAGA_S := 0.1
const RUEDA_MESA := 14
## LOS DE LAS MEJORAS (22-dic). Solo suenan con `mejoras_suena`.
const SONIDOS_MEJORAS: Array[String] = ["oferta_abierta", "mejora_cogida", "brasero_seguido",
	"fila_de_huesos", "gota_sube", "gota_no_cabe", "mision_cumplida", "cera_ganada",
	"tercera_campanada", "cuenco_lleno", "cuenco_gastado", "fuelle_sopla", "pabilo_guarda"]
## Su `db`. Entre paréntesis, la fuerza que queda en el juego (lo más fuerte que suena en 50 ms,
## como lo pesa el oído). Los de hoy, para comparar: campanada mediana -13 · tintín de armarse
## -15 · relicario -19 · chorro -22 · cera que cae -24 · brasero y banco completo -28.
const AJUSTES_MEJORAS := {
	"oferta_abierta":    {"db":  -6.0},   # (-17)
	"mejora_cogida":     {"db":  -4.0},   # (-15)
	"brasero_seguido":   {"db": -10.0},   # (-23) va encima del golpe del brasero
	"fila_de_huesos":    {"db":  -4.0},   # (-25) va con la losa del banco completo
	"gota_sube":         {"db":  -8.0},   # (-19) y hasta GOTA_FLOJA_DB menos si entra poco
	"gota_no_cabe":      {"db":  -9.0},   # (-27)
	"mision_cumplida":   {"db":  -3.0},   # (-15)
	"cera_ganada":       {"db":  -6.0},   # (-21)
	"tercera_campanada": {"db":  -3.0},   # (-15) va encima de su campanada
	"cuenco_lleno":      {"db":  -9.5},   # (-19)
	"cuenco_gastado":    {"db": -10.0},   # (-23)
	"fuelle_sopla":      {"db": -12.0},   # (-25) sale en muchas entradas: flojo
	"pabilo_guarda":     {"db": -13.0},   # (-27) sale en cada raíl: más flojo aún
}
## Ninguno pasa de este volumen, diga lo que diga `mejoras_db`: los wav van a pico -3 dBFS y con
## más de 3 dB el sonido, él solo, ya se rompería.
const MEJORAS_TECHO_DB := 3.0
const RUEDA_MEJORAS := 6
const RUEDA_SEGUIDOS := 3
## Lo que espera la oferta tras la campanada que la abre (o tras la última de la hora), en s.
const OFERTA_TRAS_S := 1.2
## Lo que espera la primera cera (o tras la última campanada de la hora) y lo que va de una a otra.
const CERA_TRAS_S := 0.5
const CERA_CADA_S := 0.14
## Como mucho suenan estas ceras seguidas, aunque se ganen más.
const CERA_MAX := 6
## La gota, después de que caiga la losa de la fila (s).
const GOTA_TRAS_S := 0.35
## La gota suena entera desde estos segundos de vela y, si entra casi nada, así de más floja (dB).
const GOTA_ENTERA_S := 12.0
const GOTA_FLOJA_DB := -6.0
## La tercera campanada espera esto (s): la señal llega ANTES de que el juego sepa si ese
## toque cumple una hora, y si la cumple no suena (`_dando_la_hora`).
const TERCERA_TRAS_S := 0.03
## El fuelle y el pabilo no repiten antes de esto (s): dos raíles pegados suenan una vez.
const SOPLO_HUECO_S := 0.6
## Los braseros seguidos: cuánto sube cada uno (en semitonos) y hasta cuál (el décimo).
const SEGUIDO_SUBE := 1.0
const SEGUIDO_ULTIMO := 10
## Voces propias de lo de cripta: lo que enseña no le quita la voz a una campanada, ni
## los granos del repique a lo que enseña.
const RUEDA_ENSENA := 4
const RUEDA_REPIQUE := 4
## Sonidos de reproductor propio.
const PROPIOS_NOCHE: Array[String] = ["alba", "hora"]
## Los de la rueda de campanas y esquilas, y los de la rueda de la vela.
const RUEDA_CAMPANAS := 8
const RUEDA_VELA := 2
const TONO_MIN := 0.2
const TONO_MAX := 4.0
const OIDOS_MAX := 32

## Con true, reproducir no hace nada (la portada: la mesa juega sola y en silencio).
var mudo := false
var toque_mediano_s := 8.0
var toque_grande_s := 20.0
## Se suman al volumen de su grupo (dB; 0 = como salen).
var campanas_db := 0.0
var esquila_db := 0.0
var vela_db := 0.0
## Los 32 últimos nombres que SONARON de verdad (ya cambiados).
var oidos: PackedStringArray = []
## `[sonido]` de numeros.cfg, lo de cripta. De serie, como el 7-dic (`cripta` en
## false); el juego los pone desde el fichero.
var cripta := false
var llamada_cada_s := 8.0
var llamada_db := -6.0
var llamada_arriba := true
var latido_en_saque := true
var ensena_db := 0.0
var agache_db := -8.0
## Cuántas llamadas ha dado (las repeticiones del tintín, no el primero). Para las sondas.
var llamadas := 0
## `[sonido]` de numeros.cfg, lo de la mesa (paso 4). De serie, como el 7-dic.
var mesa_cripta := false
var braseros_afinados := false
var mesa_db := 0.0
var pala_db := 0.0
var sala_db := 0.0
var tope_rafaga := 3
## Los golpes de mesa que se ha saltado el tope (los 70 ms o la ráfaga), en total y por
## nombre. Para las sondas.
var saltados := 0
var saltados_por: Dictionary = {}
## `[sonido]` de numeros.cfg, las opciones del 17-dic. Todas en false de serie, que deja
## el sonido como estaba; el juego las pone desde el fichero.
## `agache_hora`: el golpe de la hora y el alba también agachan la mesa (como una campanada).
var agache_hora := false
## `aire_calla_al_final`: la escena pide el aire en false con el cartel del final, y aquí se
## funde en `FUNDIDO_AIRE_S` en vez de cortarse.
var aire_calla_al_final := false
## `primera_bola_suena`, `dianas_sueltas` y `campanada_por_valor`: los mira la escena
## (`una_noche.gd`), que es quien sabe cuándo sale la primera bola, qué diana es y lo que
## vale el toque. Aquí solo se guardan.
var primera_bola_suena := false
var dianas_sueltas := false
var campanada_por_valor := false
## `[sonido] mejoras` y `mejoras_db` de numeros.cfg (22-dic): los sonidos de las mejoras. De
## serie en false: no se carga ni se crea nada.
var mejoras_suena := false:
	set(v):
		mejoras_suena = v
		if v and is_node_ready():
			_preparar_mejoras()
		elif not v:
			_mejoras_esperan.clear()
var mejoras_db := 0.0

var _nuevos: Dictionary = {}
var _propios_noche: Dictionary = {}
var _rueda_campanas: Array[AudioStreamPlayer] = []
var _rueda_vela: Array[AudioStreamPlayer] = []
var _sig_campana := 0
var _sig_vela := 0
## La cola de campanadas de la hora que suena: cuántas faltan, cada cuánto y
## cuánto falta para la siguiente. Va con un contador en _process, sin nodos Timer.
var _cola_pendientes := 0
var _cola_separacion := 0.9
var _cola_espera := 0.0
## En pausa: ni cola ni sonidos nuevos, y lo que sonaba, parado donde iba.
var _pausado := false
# --- lo de cripta
var _cripta: Dictionary = {}
var _rueda_ensena: Array[AudioStreamPlayer] = []
var _rueda_repique: Array[AudioStreamPlayer] = []
var _sig_ensena := 0
var _sig_repique := 0
## Cuándo acaba (en `_reloj`) lo que suena en cada voz de la rueda de lo que enseña:
## cuando empezó más lo que dura, corregido por su tono. Va con el reloj de este nodo
## y no con `get_playback_position()`, que avanza a saltos de casi una décima y va
## por detrás; como `_reloj`, se para con la pausa, igual que el sonido.
var _fin_ensena: Array[float] = []
## El nombre de cada sonido de la mesa, por su flujo (para el agache).
var _nombre_de_flujo: Dictionary = {}
## El reloj de este nodo (s, sin contar la pausa): lo usa el hueco del repique.
var _reloj := 0.0
## Cuándo sonaron los últimos granos (−1: nunca).
var _t_granos := -1.0
## La llamada: lo que lleva la campana lista sin callar desde el último tintín.
var _t_llamada := 0.0
## El chorro que espera su medio segundo ("" ninguno) y lo que le falta.
var _chorro_pendiente := ""
var _chorro_espera := 0.0
## Lo que lleva el agache (s); −1 si no hay.
var _t_agache := -1.0
# --- lo de la mesa
var _mesa: Dictionary = {}
var _rueda_mesa: Array[AudioStreamPlayer] = []
var _sig_mesa := 0
## El nombre de cada sonido de la mesa nueva, por su flujo (para el agache).
var _nombre_mesa_de_flujo: Dictionary = {}
## Cuándo sonó por última vez cada pieza (por su clave), y cuándo empezaron los golpes de
## mesa de la última décima (para el tope).
var _t_pieza: Dictionary = {}
var _rafaga: Array[float] = []
var _v_aire: AudioStreamPlayer = null
var _v_llama: AudioStreamPlayer = null
## Lo que lleva fundiéndose el aire (s); −1 si no se funde (`aire_calla_al_final`).
var _t_fundido_aire := -1.0
# --- lo de las mejoras (vacío hasta que `mejoras_suena` se pone en true)
var _mejoras: Dictionary = {}
var _rueda_mejoras: Array[AudioStreamPlayer] = []
var _rueda_seguidos: Array[AudioStreamPlayer] = []
var _sig_mejora := 0
var _sig_seguido := 0
## Los que esperan su sitio: {nombre, tras (lo que espera), falta, mas_db, hora (si además
## espera a que acaben las campanadas de la hora)}.
var _mejoras_esperan: Array[Dictionary] = []
## Cuándo sonó el último brasero seguido (en `_reloj`; −1, nunca).
var _t_seguido := -1.0
## La vela se ha apagado (`callar_chorro`) y todavía no ha empezado otra noche (`callar_todo`).
var _sin_vela := false
## Cuándo sonó la última vez cada soplo («fuelle_sopla», «pabilo_guarda»), en `_reloj`.
var _t_soplo: Dictionary = {}

func _ready() -> void:
	super()
	for nombre in NUEVOS:
		var ruta := RUTA_NOCHE % nombre
		if ResourceLoader.exists(ruta):
			_nuevos[nombre] = load(ruta)
		else:
			push_warning("Falta %s. Se genera con: python cripta3d/una_noche/herramientas/sonidos_noche.py" % ruta)
	for nombre in CRIPTA:
		var ruta := RUTA_NOCHE % nombre
		if ResourceLoader.exists(ruta):
			_cripta[nombre] = load(ruta)
		else:
			push_warning("Falta %s. Se genera con: python cripta3d/una_noche/herramientas/sonidos_cripta.py" % ruta)
	for nombre: String in _streams:
		_nombre_de_flujo[_streams[nombre]] = nombre
	for nombre in PROPIOS_NOCHE:
		_propios_noche[nombre] = _nuevo_reproductor()
	for _i in RUEDA_CAMPANAS:
		_rueda_campanas.append(_nuevo_reproductor())
	for _i in RUEDA_VELA:
		_rueda_vela.append(_nuevo_reproductor())
	for _i in RUEDA_ENSENA:
		_rueda_ensena.append(_nuevo_reproductor())
		_fin_ensena.append(0.0)
	for _i in RUEDA_REPIQUE:
		_rueda_repique.append(_nuevo_reproductor())
	# Lo de la mesa (paso 4), detrás de todo lo de antes: los reproductores de antes
	# siguen siendo los mismos y en el mismo orden.
	for nombre in MESA_CRIPTA:
		var ruta := RUTA_NOCHE % nombre
		if ResourceLoader.exists(ruta):
			_mesa[nombre] = load(ruta)
			_nombre_mesa_de_flujo[_mesa[nombre]] = nombre
		else:
			push_warning("Falta %s. Se genera con: python cripta3d/una_noche/herramientas/sonidos_cripta.py" % ruta)
	for _i in RUEDA_MESA:
		_rueda_mesa.append(_nuevo_reproductor())
	_v_aire = _nuevo_reproductor()
	_v_llama = _nuevo_reproductor()
	if mejoras_suena:
		_preparar_mejoras()

## Carga los wav de las mejoras y crea sus reproductores, una sola vez.
func _preparar_mejoras() -> void:
	if not _rueda_mejoras.is_empty():
		return
	for nombre in SONIDOS_MEJORAS:
		var ruta := RUTA_NOCHE % nombre
		if ResourceLoader.exists(ruta):
			_mejoras[nombre] = load(ruta)
		else:
			push_warning("Falta %s. Se genera con: python cripta3d/una_noche/herramientas/sonidos_cripta.py" % ruta)
	for _i in RUEDA_MEJORAS:
		_rueda_mejoras.append(_nuevo_reproductor())
	for _i in RUEDA_SEGUIDOS:
		_rueda_seguidos.append(_nuevo_reproductor())

func _nuevo_reproductor() -> AudioStreamPlayer:
	var v := AudioStreamPlayer.new()
	v.bus = BUS
	add_child(v)
	return v

## MISMA firma que el padre.
func reproducir(nombre: String, tono_extra: float = 1.0) -> void:
	if mudo or _pausado:
		return
	if nombre in CALLADOS:
		return
	var real: String = CAMBIOS.get(nombre, nombre)
	if cripta:
		real = CAMBIOS_CRIPTA.get(real, real)
	if cripta and mesa_cripta:
		if real in CALLADOS_MESA:
			return
		real = CAMBIOS_MESA.get(real, real)
	if real in MESA_CRIPTA:
		# Sin `cripta` y `mesa_cripta`, nada de la mesa nueva suena.
		if cripta and mesa_cripta:
			_sonar_mesa(real, real)
		return
	if real in NUEVOS:
		_sonar_nuevo(real, tono_extra)
		return
	if real in CRIPTA:
		# Sin `cripta`, nada de lo nuevo suena. Con él, lo de cripta no lleva
		# `tono_extra`: lo que se aprende suena igual cada vez.
		if cripta:
			_sonar_cripta(real)
		return
	# Lo de siempre: solo se apunta si el padre tiene el sonido y va a sonar.
	if not _streams.has(real):
		return
	super(real, tono_extra)
	_apuntar(real)
	# Un golpe de la mesa que empieza mientras arranca una campanada, también agachado.
	if _t_agache >= 0.0:
		_agachar_mesa()

func _sonar_cripta(nombre: String) -> void:
	var stream: AudioStream = _cripta.get(nombre)
	if stream == null:
		return
	var ajuste: Dictionary = AJUSTES_CRIPTA[nombre]
	var v: AudioStreamPlayer = null
	var extra := 0.0
	var i_ensena := -1
	if String(ajuste["grupo"]) == "repique":
		v = _rueda_repique[_sig_repique]
		_sig_repique = (_sig_repique + 1) % _rueda_repique.size()
	else:
		# Primero una voz libre de la rueda, empezando por la que toca. Si suenan
		# todas, la que MENOS le queda por sonar (`_fin_ensena`); si empatan, la
		# primera en orden desde la que toca. Así lo que enseña no corta un chorro
		# largo mientras otra voz esté a punto de acabar.
		var n_rueda := _rueda_ensena.size()
		var elegida := -1
		for k in n_rueda:
			var i := (_sig_ensena + k) % n_rueda
			if not _rueda_ensena[i].playing:
				elegida = i
				break
		if elegida < 0:
			elegida = _sig_ensena
			for k in range(1, n_rueda):
				var i := (_sig_ensena + k) % n_rueda
				if _fin_ensena[i] < _fin_ensena[elegida] - 1.0e-6:
					elegida = i
		v = _rueda_ensena[elegida]
		_sig_ensena = (elegida + 1) % n_rueda
		extra = ensena_db
		i_ensena = elegida
	var tono := float(ajuste["tono"])
	v.stream = stream
	v.volume_db = float(ajuste["db"]) + extra
	v.pitch_scale = 1.0 if tono <= 0.0 else _rng.randf_range(1.0 - tono, 1.0 + tono)
	v.play()
	if i_ensena >= 0:
		_fin_ensena[i_ensena] = _reloj + stream.get_length() / v.pitch_scale
	_apuntar(nombre)

## CRIPTA · LA MESA: el golpe de una pieza, pedido por quien sabe qué pieza es. `pieza`
## es la clave de los 70 ms: lo que lleva la misma clave no repite antes; con claves
## distintas, sí. Un brasero, un poste o un incensario tienen la suya; las dianas NO:
## la escena les pone la de su BANCO («banco@N», `una_noche.gd`), así que dos dianas
## distintas del mismo banco en menos de 70 ms suenan una sola vez. Vacía, la clave es
## el nombre del sonido.
func golpe_mesa(nombre: String, pieza: String = "") -> void:
	if mudo or _pausado or not (cripta and mesa_cripta) or not (nombre in MESA_CRIPTA):
		return
	_sonar_mesa(nombre, pieza if pieza != "" else nombre)

## El brasero (0, 1 o 2) que ha recibido un golpe: sin nota o, con `braseros_afinados`,
## con la suya.
func nombre_brasero(indice: int) -> String:
	if braseros_afinados and indice >= 0 and indice < BRASEROS_AFINADOS.size():
		return BRASEROS_AFINADOS[indice]
	return "brasero_sin_nota"

func nombre_incensario(indice: int) -> String:
	if braseros_afinados and indice >= 0 and indice < INCENSARIOS_AFINADOS.size():
		return INCENSARIOS_AFINADOS[indice]
	return "incensario_sin_nota"

## El volumen de un sonido de la mesa nueva sin el agache: su `db` y el de su grupo.
func _db_mesa(nombre: String) -> float:
	var ajuste: Dictionary = AJUSTES_MESA.get(nombre, {})
	var base := float(ajuste.get("db", 0.0))
	match String(ajuste.get("grupo", "")):
		"pala":
			return base + pala_db
		"sala":
			return base + sala_db
	return base + mesa_db

## ¿Lo deja sonar el tope? Los raíles, siempre (no cuentan). Lo demás, si su pieza no ha
## sonado hace menos de `PIEZA_HUECO_S`; y los golpes de mesa, además, si en la última
## `RAFAGA_S` no han empezado ya `tope_rafaga` (con 0, sin tope de ráfaga).
func _pasa_el_tope(nombre: String, pieza: String) -> bool:
	var grupo := String((AJUSTES_MESA[nombre] as Dictionary)["grupo"])
	if grupo == "rail":
		return true
	if _t_pieza.has(pieza) and _reloj - float(_t_pieza[pieza]) < PIEZA_HUECO_S - 1.0e-6:
		return false
	if grupo == "mesa" and tope_rafaga > 0:
		while not _rafaga.is_empty() and _reloj - _rafaga[0] >= RAFAGA_S - 1.0e-6:
			_rafaga.remove_at(0)
		if _rafaga.size() >= tope_rafaga:
			return false
		_rafaga.append(_reloj)
	_t_pieza[pieza] = _reloj
	return true

func _sonar_mesa(nombre: String, pieza: String) -> void:
	var stream: AudioStream = _mesa.get(nombre)
	if stream == null or String((AJUSTES_MESA[nombre] as Dictionary)["grupo"]) == "sala":
		return
	if not _pasa_el_tope(nombre, pieza):
		saltados += 1
		saltados_por[nombre] = int(saltados_por.get(nombre, 0)) + 1
		return
	var v := _rueda_mesa[_sig_mesa]
	_sig_mesa = (_sig_mesa + 1) % _rueda_mesa.size()
	var tono := float((AJUSTES_MESA[nombre] as Dictionary)["tono"])
	v.stream = stream
	v.volume_db = _db_mesa(nombre) + agache_ahora()
	v.pitch_scale = 1.0 if tono <= 0.0 else _rng.randf_range(1.0 - tono, 1.0 + tono)
	v.play()
	_apuntar(nombre)

## CRIPTA · LA SALA. Se pregunta CADA FOTOGRAMA: `aire`, si toca el aire de la sala;
## `llama`, si toca la llama (la vela encendida). Suenan solo con `cripta` y `mesa_cripta`
## y fuera de la portada (`mudo`); lo que no toca, se para. En pausa no se mira (la pausa
## ya los tiene parados donde iban).
##
## El aire, pedido en false con el sonido activo (solo pasa con `aire_calla_al_final`, en el
## cartel del final: de serie la escena lo pide siempre en true), no se corta: se funde en
## `FUNDIDO_AIRE_S` (`_process`) y luego se para. Pedido otra vez en true, vuelve entero.
func mirar_sala(aire: bool, llama: bool) -> void:
	if _pausado:
		return
	var activo := cripta and mesa_cripta and not mudo
	if activo and not aire and _v_aire != null and _v_aire.playing:
		if _t_fundido_aire < 0.0:
			_t_fundido_aire = 0.0
	else:
		_t_fundido_aire = -1.0
		_bucle(_v_aire, "aire_sala_bucle", activo and aire)
	_bucle(_v_llama, "llama_bucle", activo and llama)

## ¿Se está fundiendo el aire? Para las sondas.
func aire_fundiendo() -> bool:
	return _t_fundido_aire >= 0.0

func _bucle(v: AudioStreamPlayer, nombre: String, quiere: bool) -> void:
	if v == null:
		return
	if not quiere:
		if v.playing:
			v.stop()
		return
	var stream: AudioStream = _mesa.get(nombre)
	if stream == null:
		return
	v.volume_db = _db_mesa(nombre)
	if not v.playing:
		v.stream = stream
		v.pitch_scale = 1.0
		v.play()
		_apuntar(nombre)

## ¿Suena ahora el bucle `nombre` («aire_sala_bucle» o «llama_bucle»)? Para las sondas.
func bucle_suena(nombre: String) -> bool:
	var v := _v_aire if nombre == "aire_sala_bucle" else _v_llama
	return v != null and v.playing and not v.stream_paused

func _sonar_nuevo(nombre: String, tono_extra: float, mas_db: float = 0.0) -> void:
	var stream: AudioStream = _nuevos.get(nombre)
	if stream == null:
		return
	var ajuste: Dictionary = AJUSTES_NOCHE[nombre]
	var v: AudioStreamPlayer = _propios_noche.get(nombre)
	if v == null:
		if String(ajuste["grupo"]) == "vela":
			v = _rueda_vela[_sig_vela]
			_sig_vela = (_sig_vela + 1) % _rueda_vela.size()
		else:
			v = _rueda_campanas[_sig_campana]
			_sig_campana = (_sig_campana + 1) % _rueda_campanas.size()
	var extra := 0.0
	match String(ajuste["grupo"]):
		"campanas":
			extra = campanas_db
		"esquila":
			extra = esquila_db
		_:
			extra = vela_db
	if is_nan(tono_extra) or is_inf(tono_extra):
		tono_extra = 1.0
	var tono := float(ajuste["tono"])
	var base := 1.0 if tono <= 0.0 else _rng.randf_range(1.0 - tono, 1.0 + tono)
	v.stream = stream
	v.volume_db = float(ajuste["db"]) + extra + mas_db
	v.pitch_scale = clampf(base * clampf(tono_extra, TONO_MIN, TONO_MAX), TONO_MIN, TONO_MAX)
	v.play()
	_apuntar(nombre)
	# Con `cripta`, una campanada que arranca agacha los golpes de la mesa; con
	# `agache_hora`, también el golpe de la hora y el alba.
	if cripta and (nombre in CAMPANADAS or (agache_hora and nombre in AGACHAN_CON_HORA)):
		_t_agache = 0.0
		_agachar_mesa()

func _apuntar(nombre: String) -> void:
	oidos.append(nombre)
	while oidos.size() > OIDOS_MAX:
		oidos.remove_at(0)

## Chica por debajo de `toque_mediano_s`, mediana por debajo de `toque_grande_s`,
## grande desde ahí.
func campanada(segundos: float) -> void:
	if segundos < toque_mediano_s:
		reproducir("campanada_chica")
	elif segundos < toque_grande_s:
		reproducir("campanada_mediana")
	else:
		reproducir("campanada_grande")

## La talla de un toque por los segundos de vela que da: los mismos cortes que la
## campanada («chico», «mediano», «grande»).
func talla(segundos: float) -> String:
	if segundos < toque_mediano_s:
		return "chico"
	if segundos < toque_grande_s:
		return "mediano"
	return "grande"

## CRIPTA · LA VELA GANA: el chorro de cascabeles de la talla del toque, `CHORRO_TRAS_S`
## después (de la campanada que lo acompaña). Sin segundos ganados, nada. Otro chorro
## antes de que suene este lo sustituye.
func chorro(segundos: float) -> void:
	if not cripta or mudo or _pausado or not (segundos > 0.0):
		return
	_chorro_pendiente = "chorro_" + talla(segundos)
	_chorro_espera = CHORRO_TRAS_S

## El chorro que espera su medio segundo ("" ninguno).
func chorro_pendiente() -> String:
	return _chorro_pendiente

## Quita el chorro que esperaba su medio segundo (lo que ya suena, se queda). Lo
## llama la escena al apagarse la vela: «la vela gana» no suena con la vela apagada.
## No va dentro de `callar_campanadas()`, que también la llama la hora.
## Y se lleva también lo de las mejoras que esperaba y ya no viene a cuento con la vela
## apagada: la oferta y la gota (la cera ganada y la misión, no: esas ya son tuyas).
func callar_chorro() -> void:
	_sin_vela = true
	_chorro_pendiente = ""
	for nombre: String in ["oferta_abierta", "gota_sube", "gota_no_cabe"]:
		_quitar_mejora(nombre)

## CRIPTA · EL REPIQUE CRECE: los granos que lleva encima un golpe que suma, por el
## repique que se lleva ahora (`REPIQUE_CORTES`). Si los anteriores sonaron hace menos
## de `REPIQUE_HUECO_S`, este golpe va sin granos.
func repique(llevado: float) -> void:
	if not cripta or mudo or _pausado:
		return
	if _t_granos >= 0.0 and _reloj - _t_granos < REPIQUE_HUECO_S - 1.0e-6:
		return
	_t_granos = _reloj
	reproducir("repique_%d" % granos_de(llevado))

## Los granos (1 a 5) que lleva encima un golpe con `llevado` de repique.
static func granos_de(llevado: float) -> int:
	var n := 1
	for c in REPIQUE_CORTES:
		if llevado > c:
			n += 1
	return n

## CRIPTA · EL REPIQUE SE DERRAMA: el derrame de la talla de lo perdido.
func derrame(perdido: float) -> void:
	if not cripta or not (perdido >= DERRAME_MIN):
		return
	reproducir("derrame_" + talla_derrame(perdido))

static func talla_derrame(perdido: float) -> String:
	if perdido < DERRAME_MEDIANO:
		return "chico"
	if perdido < DERRAME_GRANDE:
		return "mediano"
	return "grande"

## MEJORAS · SE ENCIENDEN LOS SITIOS: tres llamas que prenden. Suena `OFERTA_TRAS_S` después,
## porque la oferta se abre dentro de un toque y encima tiene la campanada; si ese toque ha
## cumplido una hora, espera además a que se den sus campanadas.
func oferta_abierta() -> void:
	_quitar_mejora("oferta_abierta")
	_pedir_mejora("oferta_abierta", OFERTA_TRAS_S, true)

## MEJORAS · SE COGE UNA. La misma para todas (`_mejora` no cambia nada, de momento). Si la
## oferta aún no había sonado, ya no suena.
func mejora_cogida(_mejora: String) -> void:
	_quitar_mejora("oferta_abierta")
	_pedir_mejora("mejora_cogida")

## MEJORAS · EL k-ÉSIMO BRASERO SEGUIDO, encima del golpe del brasero: el mismo golpe,
## `SEGUIDO_SUBE` semitonos más agudo con cada uno, hasta el décimo. El primero no suena (es
## un brasero cualquiera). Guarda los 70 ms de una pieza y baja con el agache, como la mesa.
func brasero_seguido(k: int) -> void:
	if k < 2 or not _pueden_mejoras():
		return
	if _t_seguido >= 0.0 and _reloj - _t_seguido < PIEZA_HUECO_S - 1.0e-6:
		return
	_t_seguido = _reloj
	_sonar_mejora("brasero_seguido", agache_ahora(), tono_seguido(k))

## El tono del k-ésimo brasero seguido (1, el del wav).
static func tono_seguido(k: int) -> float:
	return pow(2.0, SEGUIDO_SUBE * float(clampi(k, 1, SEGUIDO_ULTIMO) - 1) / 12.0)

## MEJORAS · LA FILA DE LÁPIDAS ENTERA, con su mejora: caen huesos.
func fila_de_huesos() -> void:
	_pedir_mejora("fila_de_huesos")

## MEJORAS · UNA FILA HA DADO VELA: la gota que sube, más floja cuanto menos entró; con 0, el
## «no cabe», apagado. Espera `GOTA_TRAS_S`: la fila acaba con una losa que cae.
func gota_de_cera(segundos: float) -> void:
	if segundos > 0.0:
		_pedir_mejora("gota_sube", GOTA_TRAS_S, false,
			lerpf(GOTA_FLOJA_DB, 0.0, clampf(segundos / GOTA_ENTERA_S, 0.0, 1.0)))
	else:
		_pedir_mejora("gota_no_cabe", GOTA_TRAS_S)

## EL LIBRO · MISIÓN CUMPLIDA: la hoja, el sello y dos campanillas.
func mision_cumplida() -> void:
	_pedir_mejora("mision_cumplida")

## EL LIBRO · CERA GANADA: una gota en el platillo por cada cera, para poder contarlas (como
## mucho `CERA_MAX`). Si se gana con una hora, después de sus campanadas.
func cera_ganada(n: int) -> void:
	for i in mini(n, CERA_MAX):
		_pedir_mejora("cera_ganada", CERA_TRAS_S + CERA_CADA_S * float(i), true)

## MEJORAS · LA TERCERA CAMPANADA: tres golpes de badajo encima de la suya.
func tercera_campanada() -> void:
	_pedir_mejora("tercera_campanada")

## MEJORAS · EL CUENCO: se llena (canta) o se gasta (se apaga y se vacía).
func cuenco(lleno: bool) -> void:
	_pedir_mejora("cuenco_lleno" if lleno else "cuenco_gastado")

## MEJORAS · UNA MEJORA ACABA DE ACTUAR (la señal `mejora_actua` de las reglas, que la escena
## pasa tal cual, con cómo está el cuenco en ese momento). Reparte a cada sonido:
##   cuenco        se llena o se gasta, según `cuenco_lleno`
##   tres_golpes   los tres golpes de badajo, encima de su campanada. Si ese toque ha cumplido
##                 una hora (o el alba), NO suenan: se liarían con las campanadas que se cuentan
##   fuelle        un soplo corto con la entrada que carga de más
##   pabilo        la llama que se calla, al entrar en un raíl
## `braseros`, `lapidas` y `vela` no suenan aquí: ya los pide la escena por su lado
## (`brasero_seguido`, `fila_de_huesos`, `gota_de_cera`). Con la vela ya apagada no suena
## ninguna: la bola que acaba la noche gasta el cuenco, pero no hay noche que salvar.
func mejora_actua(mejora: String, _cuanto: float, cuenco_lleno: bool = false) -> void:
	if _sin_vela:
		return
	match mejora:
		"cuenco":
			cuenco(cuenco_lleno)
		"tres_golpes":
			_quitar_mejora("tercera_campanada")
			_pedir_mejora("tercera_campanada", TERCERA_TRAS_S)
		"fuelle":
			_soplo("fuelle_sopla")
		"pabilo":
			_soplo("pabilo_guarda")

## ¿Se está dando una hora (quedan campanadas suyas por sonar) o suena el alba?
func _dando_la_hora() -> bool:
	var alba: AudioStreamPlayer = _propios_noche.get("alba")
	return _cola_pendientes > 0 or (alba != null and alba.playing)

## Uno de los dos soplos, si no ha sonado hace menos de `SOPLO_HUECO_S`.
func _soplo(nombre: String) -> void:
	if not _pueden_mejoras():
		return
	if _t_soplo.has(nombre) and _reloj - float(_t_soplo[nombre]) < SOPLO_HUECO_S - 1.0e-6:
		return
	_t_soplo[nombre] = _reloj
	_sonar_mejora(nombre)

## Los sonidos de las mejoras que esperan su sitio, en orden. Para las sondas.
func mejoras_esperando() -> PackedStringArray:
	var n := PackedStringArray()
	for e in _mejoras_esperan:
		n.append(String(e["nombre"]))
	return n

func _pueden_mejoras() -> bool:
	return mejoras_suena and not mudo and not _pausado

## Pide un sonido de las mejoras: ya o dentro de `tras` segundos; con `hora`, contados desde la
## última campanada de la hora que se esté dando.
func _pedir_mejora(nombre: String, tras: float = 0.0, hora: bool = false, mas_db: float = 0.0) -> void:
	if not _pueden_mejoras():
		return
	if tras <= 0.0:
		_sonar_mejora(nombre, mas_db)
	else:
		_mejoras_esperan.append({"nombre": nombre, "tras": tras, "falta": tras, "hora": hora, "mas_db": mas_db})

## Quita de los que esperan los que se llamen así (lo que ya suena, se queda).
func _quitar_mejora(nombre: String) -> void:
	for i in range(_mejoras_esperan.size() - 1, -1, -1):
		if String(_mejoras_esperan[i]["nombre"]) == nombre:
			_mejoras_esperan.remove_at(i)

func _sonar_mejora(nombre: String, mas_db: float = 0.0, tono: float = 1.0) -> void:
	var stream: AudioStream = _mejoras.get(nombre)
	if stream == null:
		return
	var v: AudioStreamPlayer
	if nombre == "brasero_seguido":
		v = _rueda_seguidos[_sig_seguido]
		_sig_seguido = (_sig_seguido + 1) % _rueda_seguidos.size()
	else:
		# Una voz libre, empezando por la que toca; si suenan todas, la que toca.
		var elegida := _sig_mejora
		for k in _rueda_mejoras.size():
			var i := (_sig_mejora + k) % _rueda_mejoras.size()
			if not _rueda_mejoras[i].playing:
				elegida = i
				break
		v = _rueda_mejoras[elegida]
		_sig_mejora = (elegida + 1) % _rueda_mejoras.size()
	v.stream = stream
	v.volume_db = minf(float((AJUSTES_MEJORAS[nombre] as Dictionary)["db"]) + mejoras_db + mas_db, MEJORAS_TECHO_DB)
	v.pitch_scale = tono
	v.play()
	_apuntar(nombre)

## Los que esperan, un fotograma más. Los que miran la hora no cuentan mientras le queden
## campanadas por dar.
func _correr_mejoras(delta: float) -> void:
	var quedan: Array[Dictionary] = []
	var tocan: Array[Dictionary] = []
	for e in _mejoras_esperan:
		if bool(e["hora"]) and _cola_pendientes > 0:
			e["falta"] = e["tras"]
		else:
			e["falta"] = float(e["falta"]) - delta
		if float(e["falta"]) <= 1.0e-6:
			tocan.append(e)
		else:
			quedan.append(e)
	_mejoras_esperan = quedan
	for e in tocan:
		if String(e["nombre"]) == "tercera_campanada" and _dando_la_hora():
			continue
		_sonar_mejora(String(e["nombre"]), float(e["mas_db"]))

## CRIPTA · LA LLAMADA. Se pregunta CADA FOTOGRAMA con cómo está la noche: `lista`, la
## campana armada esperando un toque; `en_saque`, la bola esperando en el carril o
## subiendo por el CAMPANARIO; `arriba`, la bola en el piso de arriba. Mientras está
## lista y no calla, cada `llamada_cada_s` suena el tintín de armarse, `llamada_db` más
## flojo. Lo que calla la pone a cero: tras callar, la siguiente llega `llamada_cada_s`
## después. En pausa no cuenta.
func mirar_campana(lista: bool, en_saque: bool, arriba: bool, delta: float) -> void:
	if _pausado:
		return
	if not cripta or mudo or llamada_cada_s <= 0.0 or not lista or en_saque \
			or (arriba and not llamada_arriba):
		_t_llamada = 0.0
		return
	_t_llamada += delta
	if _t_llamada >= llamada_cada_s - 1.0e-6:
		_t_llamada = 0.0
		llamadas += 1
		_sonar_nuevo("esquila_armada", 1.0, llamada_db)

## CRIPTA · ¿Calla el latido de la vela baja? Con `latido_en_saque` en false, mientras
## la bola está en el saque (ahí la vela no arde). Sin `cripta`, nunca.
func latido_calla(en_saque: bool) -> bool:
	return cripta and not latido_en_saque and en_saque

## Lo que se le suma ahora a los golpes de la mesa por el agache (dB, 0 o menos).
func agache_ahora() -> float:
	if _t_agache < 0.0:
		return 0.0
	if _t_agache <= AGACHE_S:
		return agache_db
	return lerpf(agache_db, 0.0, clampf((_t_agache - AGACHE_S) / AGACHE_VUELTA_S, 0.0, 1.0))

## Pone a cada voz de la mesa que suena su volumen de siempre más el agache de ahora:
## las del 2D y las de la mesa nueva (no los bucles de la sala).
func _agachar_mesa() -> void:
	var a := agache_ahora()
	var de_la_mesa: Array[AudioStreamPlayer] = []
	de_la_mesa.append_array(_voces)
	for p: AudioStreamPlayer in _propias.values():
		de_la_mesa.append(p)
	for v in de_la_mesa:
		if v.stream == null:
			continue
		var nombre: String = _nombre_de_flujo.get(v.stream, "")
		if nombre == "":
			continue
		v.volume_db = float((AJUSTES.get(nombre, {}) as Dictionary).get("db", 0.0)) + a
	# Y los golpes de la mesa nueva (paso 4), con su volumen y el de su grupo.
	for v in _rueda_mesa:
		if v.stream == null:
			continue
		var nombre: String = _nombre_mesa_de_flujo.get(v.stream, "")
		if nombre != "":
			v.volume_db = _db_mesa(nombre) + a

## El golpe grave de la hora y después `n` campanadas medianas, una cada
## `separacion` segundos (la primera, pasada la primera separación). Una llamada
## nueva corta la cola de la anterior.
func dar_hora(n: int, separacion: float = 0.9) -> void:
	callar_campanadas()
	reproducir("hora")
	if n <= 0:
		return
	_cola_pendientes = n
	_cola_separacion = maxf(separacion, 0.05)
	_cola_espera = _cola_separacion

## Corta la cola de campanadas por sonar (lo que ya suena, se queda).
func callar_campanadas() -> void:
	_cola_pendientes = 0

## Corta la hora que se está dando: su cola y su golpe, que puede seguir
## sonando. Es lo que hace el alba con la hora de antes.
func callar_hora() -> void:
	callar_campanadas()
	var v: AudioStreamPlayer = _propios_noche.get("hora")
	if v != null:
		v.stop()

## Calla TODO: la cola y lo que está sonando, de aquí y de la mesa. Es lo que
## pasa al volver a la portada. Si estaba en pausa, la quita.
func callar_todo() -> void:
	_sin_vela = false
	_cola_pendientes = 0
	_pausado = false
	set_process(true)
	for v in _reproductores():
		v.stream_paused = false
		v.stop()
	# Y lo de cripta que esperaba: el chorro, la cuenta de la llamada y el agache.
	_chorro_pendiente = ""
	_t_llamada = 0.0
	_t_granos = -1.0
	_t_pieza.clear()
	_rafaga.clear()
	_t_fundido_aire = -1.0
	_mejoras_esperan.clear()
	_t_seguido = -1.0
	_t_soplo.clear()
	if _t_agache >= 0.0:
		_t_agache = -1.0
		_agachar_mesa()

## La pausa: la cola se queda donde está y lo que suena se para donde va; al
## quitarla, sigue todo desde ahí. En pausa, `reproducir` no hace nada.
func pausar(si: bool) -> void:
	if si == _pausado:
		return
	_pausado = si
	set_process(not si)
	for v in _reproductores():
		v.stream_paused = si

func en_pausa() -> bool:
	return _pausado

## Las campanadas que faltan por dar de la hora que suena.
func campanadas_por_dar() -> int:
	return _cola_pendientes

## Cuántos reproductores están sonando ahora mismo (sin contar los pausados).
func sonando() -> int:
	var n := 0
	for v in _reproductores():
		if v.playing and not v.stream_paused:
			n += 1
	return n

func _reproductores() -> Array[AudioStreamPlayer]:
	var lista: Array[AudioStreamPlayer] = []
	for hijo in get_children():
		var v := hijo as AudioStreamPlayer
		if v != null:
			lista.append(v)
	return lista

func _process(delta: float) -> void:
	if _pausado:
		return
	_reloj += delta
	# El agache corre y, al acabar, devuelve los golpes de la mesa a su volumen.
	if _t_agache >= 0.0:
		_t_agache += delta
		if _t_agache > AGACHE_S + AGACHE_VUELTA_S:
			_t_agache = -1.0
		_agachar_mesa()
	# El aire que se funde (`aire_calla_al_final`): de su volumen a nada, y se para.
	if _t_fundido_aire >= 0.0:
		_t_fundido_aire += delta
		if _v_aire == null or not _v_aire.playing or _t_fundido_aire >= FUNDIDO_AIRE_S - 1.0e-6:
			if _v_aire != null:
				_v_aire.stop()
			_t_fundido_aire = -1.0
		else:
			_v_aire.volume_db = _db_mesa("aire_sala_bucle") \
				+ linear_to_db(1.0 - _t_fundido_aire / FUNDIDO_AIRE_S)
	# El chorro, a su medio segundo.
	if _chorro_pendiente != "":
		_chorro_espera -= delta
		if _chorro_espera <= 1.0e-6:
			var c := _chorro_pendiente
			_chorro_pendiente = ""
			reproducir(c)
	if not _mejoras_esperan.is_empty():
		_correr_mejoras(delta)
	if _cola_pendientes <= 0:
		return
	_cola_espera -= delta
	while _cola_espera <= 0.0 and _cola_pendientes > 0:
		reproducir("campanada_mediana")
		_cola_pendientes -= 1
		_cola_espera += _cola_separacion

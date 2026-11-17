---
name: gdscript-bateria
description: "Trampas de Cascabel sobre GDScript y la batería (tests/prueba_sim.gd): lambdas que capturan por valor, ternarios que dejan un Array sin tipar, errores dentro del mensaje de una comprobación, números escritos a mano y patrones con agujero en las pruebas, señales sin oyente, guardado atómico, editar .gd desde PowerShell. Cárgala antes de escribir o arreglar una prueba, ante un rojo que no se reproduce a mano o un total de pruebas que cambia solo, antes de añadir una señal a sim/mesa.gd y antes de tocar sim/guardado.gd."
---

# GDScript y batería de pruebas

Texto movido LITERAL desde `CLAUDE.md` el 17-nov-2026: cada entrada conserva sus
medidas y las citas de Daniel y Fátima, que es lo que vale. Aquí no se resume.

- **Una trampa nueva de este tema se escribe AQUÍ**, con su medida y su cita, y
  no en `CLAUDE.md`. Si es un invariante nuevo, además lleva su línea allí.
- Donde un texto diga "está en `CLAUDE.md`" o "ver Trampas", ahora es una de
  estas skills: el índice está en `CLAUDE.md`.

Los comandos de la batería están en `CLAUDE.md`. Vecinas: `balance-run-medidas` (medidores) y `musica-sonido` (candado de wav).

## Trampas

### Una señal que nadie escucha es un evento mudo, y no da error (ago-2026)

`bola_cayo` y `rampa_fallada` se construyeron con el sistema de capas, se
emitían perfectamente y **no las escuchaba nadie**. Cero errores, batería en
verde, y dos eventos de la mesa que para el jugador no existían: es la avería
del platillo con otra cara.

Y no eran dos: la prueba que se escribió para cerrarlo —leer las señales de
`sim/mesa.gd` y comprobar que `vista_mesa.gd` conecta todas— destapó una
tercera, **`flipper_golpeado`**, que sigue muda. Lo que suena al dar a la pala es
el solenoide al pulsar la tecla, así que fallar un tiro suena igual que clavarlo.

**La regla: una señal sin oyente se comprueba en la batería, no se recuerda.**
Vale igual para los assets — un wav generado y no enganchado es el mismo fallo—,
y las dos comprobaciones se escriben **leyendo el fichero**, nunca con una lista
a mano: una lista copiada se queda vieja en cuanto alguien añada una señal, y
entonces la prueba da falsos negativos y se acaba desactivando.

## Más trampas, una por viñeta

- **Un lambda de GDScript captura las locales POR VALOR.** Una prueba contaba
  los críticos con `var criticos := 0` y un `connect(func(): criticos += 1)`:
  el `+= 1` sube la copia de dentro del lambda y el de fuera se queda a 0 para
  siempre. La prueba llevaba en rojo desde la Fase 4 **y el juego no tenía
  nada**: el daño que ella misma imprimía ya era 36 sobre un `dano_target` de
  18, o sea que el crítico salía y doblaba. Todos los demás contadores del
  fichero usan `[0]` porque un Array es referencia; ese era el único `int`
  suelto. **Un rojo que no se reproduce a mano es la prueba, no el juego.**

- **Un ternario deja el `Array` sin tipar, y eso falla EN EJECUCIÓN.**
  `bolsa.base = [casc] if casc != null else []` compila sin decir nada y revienta
  al correr con "Invalid assignment... value of type 'Array'": las dos ramas
  juntas no infieren `Array[Reliquia]`. El juego seguía corriendo **como si no
  existiera la capa de preparación**, que es lo peor: no se cae, solo deja de
  hacer una cosa. Para una propiedad tipada, la lista se construye a mano con su
  tipo declarado.

- **Un error dentro del MENSAJE de una comprobación revienta la batería sin que
  ninguna prueba salga en rojo.** `prueba_sim.gd` construía un mensaje con
  `reliquia.nombre_rareza()`, que no existía en `Reliquia`; GDScript evalúa el
  argumento siempre, aunque la comprobación pase, así que abortaba el bloque
  entero. Se veían 312 pruebas donde hay 321: **nueve pruebas no se estaban
  ejecutando y el contador no lo decía.** Si el número total de pruebas cambia
  sin que hayas añadido ninguna, mira los `SCRIPT ERROR` antes que los FALLO.

- **Un número escrito a mano en una prueba mide la escala, no lo que dice.**
  Al triplicar la escala de daño fallaron tres pruebas que no tenían nada roto:
  un enemigo con `vida: 5` dejó de necesitar tres bumpers, y un `ganado > 4.0`
  segundos venía de cuando el reloj cargaba en 18. Igual pasó con el criterio
  del barrido, escrito en puntos sobre una vida de 60: al pasar a 180 dejó de
  marcar ni una fila buena. **Las pruebas y los criterios se escriben contra
  los parámetros, no contra constantes.**

- **Un patrón de prueba con un agujero deja pasar exactamente lo que buscaba.**
  La prueba que impide tamaños de fuente sueltos buscaba `, 11, C_ALGO` o
  `, 11, Color(`, así que un `draw_string(..., 11, col)` con el color en una
  variable en minúsculas pasaba de largo: el nombre de la reliquia en la tele
  llevaba toda la Fase 5 escalado por 1,375, con filas de píxeles comidas, y la
  prueba decía que no había ninguno. **Un patrón que enumera las formas buenas
  se salta las que no se te ocurrieron**; si la regla es "todos los tamaños",
  el patrón tiene que cazar todas las llamadas y filtrar después.

- **Un guardado se escribe a un temporal y se renombra encima, nunca directo.**
  Escribir sobre el bueno abre una ventana en la que un cierre a destiempo deja
  medio JSON en disco, y medio JSON es un guardado ilegible, o sea la partida
  entera. Y al leer, cualquier cosa que no cuadre —sin fichero, JSON roto,
  versión del futuro— tiene que dejar un guardado VACÍO Y VÁLIDO y decirlo
  (`Guardado.ilegible`): un juego que no arranca por el guardado es peor que uno
  que empieza de cero, y un progreso que desaparece sin explicación se
  diagnostica como "el juego no guarda".

- **No edites `.gd` con `Set-Content -Encoding utf8` desde PowerShell**:
  corrompe los acentos por doble codificación (`restitución` →
  `restituciÃ³n`). Usa herramientas de fichero, no `-replace` en consola.

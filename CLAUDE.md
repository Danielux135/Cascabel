# CASCABEL

Pinball roguelike en Godot 4.7, GDScript. La mesa vive dentro de un sistema
operativo falso con estética de Windows XP, que es la **cáscara**: el marco
visual, no el nombre del juego. El juego se llama **Cascabel**.

Las carpetas del repo siguen llamándose `tilt-os` a propósito: el nombre de
la ruta no se toca. Y **TILT sigue siendo la pantalla de derrota**, que es
término de pinball real.

## Lo primero de cada sesión

**Lee `ESTADO.md`.** Dice en qué fase estamos, qué está hecho, qué queda y
qué toca ahora. No empieces nada sin leerlo.

Cabe en una pantalla. El detalle de cada tanda, las preguntas enteras y las
medidas están en `HISTORIAL.md`, que **no hay que leer**: se abre para buscar
una tanda concreta, y `ESTADO.md` dice en qué apartado está cada cosa.

`PLAN.md` tiene las fases con sus criterios de salida.
`DISEÑO.md` tiene el diseño de la capa roguelike: el pilar, los ejes de
build, los ganchos de reliquia. **Ábrelo antes de tocar reliquias, enemigos
o estructura de run.**
`PROPÓSITO.md` tiene la capa que falta: por qué alguien vuelve a abrir el juego.
Preparación (cascabeles y palas), selector de dificultad, rampas fallables con
su barra de carga, y la cáscara como metajuego. **Ábrelo antes de tocar
desbloqueos, dificultad o la capa de Preparación.**
`WEB.md` tiene el juego en el navegador: cómo se exporta, qué se arregló para
la web, el menú de versiones de `danielux.es/Cascabel/` y qué falta. **Ábrelo
antes de tocar la entrada, el audio, la pantalla o la forma de salir del
juego**, que en web se comportan distinto.
`CONTEXTO.md` tiene la referencia densa: paleta, assets, proporciones,
estética. **Ábrelo solo para buscar un dato concreto**, no por costumbre, y
no es fuente de verdad para parámetros ni geometría: esos viven en el
código. Si contradice a este archivo, manda este archivo.

## Lo último de cada sesión

**Actualiza `ESTADO.md`** antes de terminar: qué has cerrado, qué queda
abierto, qué es lo siguiente y qué necesitas que Daniel pruebe. Si no lo
haces, la siguiente sesión empieza a ciegas.

**Y que siga cabiendo en una pantalla.** Lo que desplaces de `ESTADO.md` va,
tal cual, al principio de `HISTORIAL.md`. Una trampa nueva va a la skill de su
tema, con su medida y su cita; un invariante nuevo, además, deja aquí su línea.

## Consola de Daniel

**Ojo con `&&` al copiar comandos**: la consola de Daniel es Windows PowerShell
5.1 y ahí `&&` es un error de sintaxis. Se encadena con `;` o con
`A; if ($?) { B }`.

## Godot

No está en el PATH. El ejecutable de consola (el que devuelve la salida) es:

`C:\Users\Daniel\Desktop\Godot\Godot_v4.7.1-stable_win64_console.exe`

Batería de pruebas, sin abrir ventana:

    & "C:\Users\Daniel\Desktop\Godot\Godot_v4.7.1-stable_win64_console.exe" --headless --path C:\dev\tilt-os --script tests/prueba_sim.gd

Medidas (no son pruebas: no fallan, imprimen tablas):

    & "C:\Users\Daniel\Desktop\Godot\Godot_v4.7.1-stable_win64_console.exe" --headless --path C:\dev\tilt-os --script tests/medir_balance.gd
    & "C:\Users\Daniel\Desktop\Godot\Godot_v4.7.1-stable_win64_console.exe" --headless --path C:\dev\tilt-os --script tests/medir_reliquias.gd
    & "C:\Users\Daniel\Desktop\Godot\Godot_v4.7.1-stable_win64_console.exe" --headless --path C:\dev\tilt-os --script tests/medir_capas.gd

## Las capas de dibujo

De atrás a delante. Saber esto de memoria ahorra la avería de dibujar algo
donde no se ve.

| Capa | Nodo | Qué |
|---|---|---|
| −10 | `NodoCascara` | fondo del escritorio, iconos de las dos bandas, paneles de la derecha |
| −2 | `NodoSuelo` | **rectángulo negro OPACO de 400×1300**, suelo y adornos |
| −1 | (libre) | era el enemigo; ya no |
| 0 | `VistaMesa` | paredes, rampas, bumpers, bola, números, velo |
| 5 | `NodoCascaraFrente` | marco de la ventana de la mesa + su reloj, barra de tareas, tooltip |
| 8 | `NodoPanelEnemigo` | el enemigo y sus partículas, dentro de su panel |
| 10 | `NodoHud` | lo que se escribe dentro de los paneles, y el cartel del centro |
| 20 | `NodoPantallaMapa` | el explorador de carpetas, maximizado |
| 30 | `NodoSistema` | el menú de Inicio y las ventanas del sistema |
| 40 | `NodoTilt` | la pantalla azul |
| 50 | `NodoEncendido` | la máquina apagada y la pausa al perder el foco — **solo en web** |
| 100 | `NodoCursor` | el puntero |

La regla que sale de la tabla: **la capa −2 tapa todo lo que haya detrás dentro
de la columna de 400 px de la mesa.** Lo que caiga ahí va en la 5.

## Invariantes

Decisiones cerradas. No las reabras sin que Daniel o Fátima lo pidan.

Aquí va la regla de cada uno. **El porqué, la medida y la cita están enteros en
la skill de su grupo: cárgala antes de tocar nada que lo roce**, porque casi
ninguno da error cuando se rompe.

**Mesa: geometría, plantas y caza** — skill `mesa-geometria`
- **Mesas diseñadas a mano, nunca procedurales.** El mapa del run sí se genera; la geometría no.
- **El racimo tiene DOS bumpers en la cara por la que ENTRA la bola.**
- **LA MESA TIENE DOS PLANTAS Y LAS DOS SON MESAS, con sus palas**, y la de arriba no se parece a la de abajo.
- **UNA REJILLA DE PINES ES UN COMEDOR DE ENERGÍA PASIVO.** Lo que hace que una zona de pinball se juegue son palas.
- **LA PLANTA ALTA FUE UNA RÉPLICA Y ESO NO VALÍA.** Si hace falta una pieza arriba, no se copia de abajo: se decide.
- **LAS CAPAS DE ALTURA YA NO ESTÁN APAGADAS, y solo las usa la planta alta.** La de abajo sigue entera en `TODAS` y sin cuesta.
- **LA MESA TIENE CAPAS DE ALTURA, Y ENTRARON APAGADAS.** Una máscara puesta sin querer deja a la bola atravesando una pared.
- **Caerse de una plataforma y caerse de una rampa son EL MISMO evento** (`Mesa.bola_cayo`).
- **El ALTO de la mesa no es invariante; el ANCHO sí** (400 px).
- **Las dos franjas de 20 px de fuera de las bandas son CARRIL, no margen.**
- **Todo lo que se cuente sobre `bumpers`, `bancos`, `giradores` o `rampas` cuenta LAS DOS PLANTAS.**
- **LAS DOS PLANTAS no se comunican por gravedad.** Se sube por el umbral y se baja por el regreso, y las dos son curvas.
- **LA CAZA ES UN BONUS, Y UN BONUS NO SE PIERDE.** Drenar en la planta alta no te echa.
- **El regreso NO TIENE BOCA, y el umbral no traga con multibola.**
- **Los enemigos normales viven fuera del campo de juego.**

**Mesa: bola, palas y rampas** — skill `mesa-fisica`
- **Mantener el flipper sigue siendo mantener el flipper.** No se le asigna ninguna habilidad a ese gesto.
- **Las rampas son curvas, no física simulada.**
- **Una rampa se cobra al COMPLETARLA, no al salir de ella**: `rampa_salida` y `rampa_devuelta` no se juntan.
- **LA CUESTA COBRA ALTURA, NO LONGITUD DE CURVA.**
- **TODAS las rampas que suben se pueden fallar.**
- **Una rampa con cuesta es ENERGÍA, no tres casos**, y la velocidad se CALCULA desde la distancia, nunca se acumula.
- **Con multibola, drenar es que caiga LA ÚLTIMA.**
- **La bola es el bloque de stats del jugador. NUNCA el radio.** Y toda configuración pasa las tres pruebas de jugabilidad.

**Cámara** — skill `camara`
- **La cámara sigue a la BOLA MÁS BAJA, y no hay zoom.**

**Combate, run y recompensas** — skill `balance-run-medidas`
- **El daño se aplica al golpear, no al drenar.** No hay cuenta de bolas: hay vida, y drenar cuesta vida.
- **Un modificador NO es una mecánica.** Para que pasen cosas hacen falta EVENTOS (`sim/estados.gd`).
- **La recompensa no saca de la mesa.** Se juega en la TELE, que no tiene colisionador y no puede tenerlo.
- **Nada de menús para elegir mejora.**
- **Las reliquias se ganan JUGANDO, no por ganar el combate.**
- **La tele dice siempre qué toca ahora.**

**Cáscara, HUD y dibujo** — skill `cascara-texto-dibujo`
- **La cáscara va en PIXELART, con marcos de nueve trozos.**
- **No hay gestor de ventanas.**
- **El HUD no va encima de la mesa.** La única excepción es el reloj del enemigo, en la barra de título de la mesa.
- **Los marcos se REPITEN, no se estiran.**
- **Escalado por enteros siempre.**

**Animación, audio y web** — skills `animacion-sprites`, `musica-sonido` y `export-web`
- **LA CRIATURA VA DELANTE DE LA CÁSCARA, y eso NO es indiferente.**
- **Una hoja de fotogramas se pide por CATÁLOGO y la batería sujeta el candado.**
- **NINGUNA pieza de audio del juego lleva voz.**
- **LA MÚSICA SE PREGUNTA CADA FOTOGRAMA, NO SE ENCIENDE AL CAMBIAR DE PANTALLA.**
- **SOLO `VistaMesa.salir()` SALE DEL JUEGO, y en web no sale: apaga la máquina.** Lo solo de web va detrás de `OS.has_feature("web")`.

## Trampas que ya nos han costado tiempo

Viven en skills, una por tema, en `.claude/skills/<tema>/SKILL.md`, con el texto
entero de cada una. **Antes de tocar lo de la izquierda, carga la skill de la
derecha.** No es un trámite: casi todas son averías que no dan error.

| Antes de… | Skill |
|---|---|
| generar, recortar, limpiar o juzgar un sprite; escribir un prompt de imagen; abrir o cerrar una tanda de arte | `arte-sprites-ia` |
| cortar una tira con `anim.py`; tocar `HojaAnimada` o `Reproductor`; una animación que hierve o cojea | `animacion-sprites` |
| tocar `NodoMusica`, `NodoSonido`, `musica.py`, `sonidos.py` o el banco; escribir un prompt de Suno | `musica-sonido` |
| tocar `CamaraMesa`, `parametros_camara.gd` o cualquier encuadre | `camara` |
| mover una pared, un bumper, una boca o una planta; añadir un rincón; tocar capas de altura o la caza | `mesa-geometria` |
| tocar la bola, las palas, el rozamiento, las rampas y su cuesta, o la multibola | `mesa-fisica` |
| tocar la cáscara, un marco, `fuente.py`, un `draw_string`, una región de clic o el HUD | `cascara-texto-dibujo` |
| tocar vidas, ataques, el reloj, reliquias, misiones o fases del run; lanzar o escribir un medidor | `balance-run-medidas` |
| tocar la entrada, el audio, la pantalla o la forma de salir; exportar (con `WEB.md`) | `export-web` |
| subir, publicar o deshacer una publicación en danielux.es (el juego o las pruebas 3D); comprobar qué hay publicado; tocar `web/pagina.html` (el menú de versiones); tocar la redirección que hace valer `danielux.es/cascabel` con cualquier mayúscula, o cualquier otra cosa de la web personal de Daniel; lanzar una receta de GitHub Actions | `publicar-danielux` |
| escribir o arreglar una prueba; un rojo raro en la batería; señales, lambdas, arrays tipados, guardado | `gdscript-bateria` |
| trabajar desde una caja remota o el bridge; lanzar el juego con ventana; subir el repo | `sesion-remota` |

## Cómo trabajar

- **Una fase por sesión**, commit al cerrarla. Si en mitad aparece una idea
  buena de otra fase, se anota en `ESTADO.md` y se sigue.
- **`ESTADO.md` no es un registro de cambios.** Al cerrar sesión, resume lo
  tuyo en dos o tres líneas y pasa el detalle de la sesión anterior a
  `HISTORIAL.md`. Lo que merezca sobrevivir para siempre —una trampa, un
  invariante— va a su skill, no allí.
- **Los criterios de salida se comprueban jugando, no leyendo el código.**
  Cuando algo dependa del tacto, exponlo como parámetro y pregunta. No
  decidas desde el código lo que solo se sabe con las manos.
- **Prueban y juzgan LOS DOS, Daniel y Fátima.** El apartado "Que pruebe Daniel"
  de `ESTADO.md` se llama así por costumbre, no porque el juicio sea de uno
  solo: las preguntas de tacto, de arte y de si algo se lee van a los dos, y
  cualquiera de los dos puede cerrar una. **Y está demostrado que hace falta:**
  los textos cortados de la cáscara y las dos averías de la cámara —45 px de
  mesa sin verse nunca y el 57 % de fotogramas sin flipper en plano— los cazó
  Fátima jugando, encima de una batería en verde. Al escribir una pregunta, di
  a quién le toca **solo si de verdad le toca a uno** (el tacto de la pala es de
  quien juega más), y si vale cualquiera de los dos, no pongas nombre.
- **Di siempre qué modelo y qué nivel de razonamiento usas para cada tarea**,
  antes de empezarla, para que Daniel pueda ver dónde se va el presupuesto.
  Guía por tipo de trabajo:

  | Tarea | Modelo / razonamiento |
  |---|---|
  | Auditar assets, correr scripts, renombrar, mover ficheros | Haiku, razonamiento bajo |
  | Escribir un script de proceso, editar `.md`, conectar un asset ya recortado | Sonnet, razonamiento medio |
  | Balance, física, geometría de mesa, diagnosticar un bug de tacto | Opus, razonamiento alto |
  | Decidir diseño, reabrir un invariante | Opus + preguntar a Daniel o Fátima |

- **Lo que sale de un script se genera, no se dibuja ni se edita a mano**:
  `fuente.py`, `sonidos.py`, `sonidos_pruebas.py`, `procesar.py`, `limpiar.py`,
  `anim.py`, `musica.py`. Cada uno está explicado en la skill de su tema.
- **No te incluyas como colaborador, contribuidor ni autor** en el
  repositorio ni en ningún archivo: ni README, ni CONTRIBUTORS, ni
  cabeceras, ni mensajes de commit.

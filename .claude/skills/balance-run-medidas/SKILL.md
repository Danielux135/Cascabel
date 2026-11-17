---
name: balance-run-medidas
description: "Invariantes y trampas de Cascabel sobre balance, combate, run y CÓMO MEDIR: vida y ataque de enemigos, el reloj, daño por bola, reliquias como bolsa de modificadores, misiones, ruleta y tele, fases del run, y los medidores tests/medir_*.gd. Cárgala antes de tocar sim/combate.gd, sim/run.gd, sim/parametros_combate.gd, sim/reliquia.gd, sim/estados.gd o un JSON de data/, antes de lanzar o interpretar una medida o fijar un objetivo numérico, y cuando se pida algo que quizá ya existe y no se ve."
---

# Balance, combate, run y medidas

Texto movido LITERAL desde `CLAUDE.md` el 17-nov-2026: cada entrada conserva sus
medidas y las citas de Daniel y Fátima, que es lo que vale. Aquí no se resume.

- **Los invariantes son decisiones cerradas.** No se reabren sin que Daniel o
  Fátima lo pidan.
- **Una trampa nueva de este tema se escribe AQUÍ**, con su medida y su cita, y
  no en `CLAUDE.md`. Si es un invariante nuevo, además lleva su línea allí.
- Donde un texto diga "está en `CLAUDE.md`" o "ver Trampas", ahora es una de
  estas skills: el índice está en `CLAUDE.md`.

Vecinas: `mesa-fisica` (`Mesa.new()` copia los parámetros: un barrido mal escrito mide seis veces lo mismo) y `gdscript-bateria`. El diseño está en `DISEÑO.md` y `PROPÓSITO.md`.

## Invariantes

- **El daño se aplica al golpear, no al drenar.** No hay cuenta de bolas:
  hay vida, y drenar cuesta vida.

- **Un modificador NO es una mecánica.** Los nueve cascabeles se montaron como
  bolsa de modificadores —reutilizando el sistema de reliquias— y salieron
  medidos, equilibrados y **completamente invisibles**: un ×1,19 al daño no se ve
  jugando. **Una bolsa de modificadores solo sabe producir porcentajes; para que
  pasen cosas hacen falta EVENTOS** (`sim/estados.gd`). Cuando algo "no se nota"
  y los números dicen que está bien, mira la forma antes que el número.

- **La recompensa no saca de la mesa.** Se juega en la TELE, que es una pantalla
  empotrada en el tablero encima de los flippers, donde ya vivía el
  multiplicador. La cámara baja, el resto se apaga, la ruleta gira y sigue el
  juego. **La tele no tiene colisionador y no puede tenerlo:** sería cambiar la
  geometría y crear un rincón donde se acuña la bola, justo entre las palas.

- **Nada de menús para elegir mejora.** La ruleta da una y las palas dan derecho
  a UNA repetición. Ni tres tarjetas, ni pantalla aparte, ni pausa larga.

- **Las reliquias se ganan JUGANDO, no por ganar el combate.** Se completan
  misiones de mesa —el display del pinball del XP, la caza de Pokémon Pinball— y
  cada misión paga una reliquia de su rareza. Ganar el combate no da objeto: te
  deja pasar. Cada combate trae una escalera de tres misiones (común, rara,
  arcana), así que quien aguanta la bola sale con tres reliquias y quien no, con
  una: **el margen por habilidad se paga en objetos**.

- **La tele dice siempre qué toca ahora.** Ese es su trabajo principal; el
  multiplicador es lo secundario. Un combate largo sin objetivo escrito es el
  mismo minuto repetido.

## Trampas

### Perseguir el objetivo escrito en vez de la sensación (ago-2026)

`CAZA.md` §6 pedía un número muy concreto para cerrar la planta alta: *"un
jugador que solo aporrea drena arriba en 3-4 s"*. Se construyó contra él, se
barrieron las palas, se eligió la fila que más se acercaba (7,6 s) y se anotó
como decisión pendiente lo que faltaba para llegar.

**Y el objetivo estaba mal.** Daniel la jugó y lo dijo en una frase: *"esta fase
debería sentirse como un bonus, algo especial, no algo tan fácil de perder"*.
Buscar que el jugador malo pierda rápido es diseñar un CASTIGO; el modo era un
premio que se gana con un tiro de 3 entre 100. Los dos números —el que se
perseguía y el que salió— eran correctos y ninguno de los dos medía lo que
importaba.

**La regla: un objetivo numérico escrito antes de jugar nada es una hipótesis,
no un criterio.** Cuando la medida se acerca al objetivo y aun así algo no
convence, lo primero que hay que poner en duda es el objetivo, no la geometría.
Y el aviso de que iba a pasar estaba escrito en la propia nota: el criterio de
salida decía *"no se lee, se juega"*.

*(Y su corolario, que ya está más abajo con otras palabras: cuando el maniquí y
la persona dicen cosas distintas, gana la persona. El maniquí no notó que la
planta alta era más blanda que la de abajo; Daniel lo notó en dos bolas.)*

## Medir el balance

- **El balance no se toca sin medir: hay una herramienta.**
  `tests/medir_balance.gd` monta combates con el `Combate` de verdad y tres
  perfiles de jugador, y barre configuraciones enteras. La tabla de enemigos se
  rehízo dos veces a ojo antes de existir, y las dos se llevó por delante el
  run. **Antes de tocar vidas, ataques o el reloj, lánzala.**

- **Calibrar contra un jugador inventado sale mal dos de dos.** Los perfiles de
  `medir_balance.gd` son un modelo, y el de en medio hace 312 de daño por bola:
  ESE NO ES DANIEL. Con la vida de los enemigos escrita para ese perfil, él no
  pasaba del segundo combate. La aritmética estaba bien y medía a otro. Por eso
  el juego mide ahora al jugador de verdad —`Run.dano_por_bola()` y
  `segundos_por_combate()`, en la pantalla de fin de run— y **la tabla se
  escribe con esos dos números, no con los del modelo.**

- **Cobrar por tiempo no escala: al alargar los combates, el coste se dispara.**
  El coste es `tiempo/reloj × ataque + bolas × drenaje`, así que multiplicar por
  catorce la duración multiplica por catorce lo que cuesta, y ninguna tabla de
  ataques cuadra —o el primer enemigo te mata o el último no hace nada—. Por eso
  **el reloj es de cada enemigo, no global**: la vida dice cuánto DURA y el
  reloj dice cuánto APRIETA, y son dos mandos separados.

- **Un castigo que cobra por tiempo se paga al cuadrado si juegas mal.** El
  coste de un combate resultó ser `bolas × drenaje + relojes × ataque`, y las
  bolas son `vida del enemigo ÷ daño por bola`. O sea que jugar peor pega
  menos, y por eso tarda más, y por eso le cobran más veces. Está medido que el
  daño por bola varía 19 veces entre jugar mal y jugar bien, y que de esas 19
  solo 2,6 son el multiplicador de combo: las otras 8,4 son cuánto aguantas la
  bola viva, que ES la habilidad y no se puede tocar sin quitar el juego.

- **Un umbral más grueso que lo que pretende medir reparte por redondeo, no
  por habilidad.** Con el reloj cargando en 18 s, un combate de jugador bueno
  duraba 9-19 s y NO comía ningún golpe; uno normal duraba 22-29 s y comía uno.
  La diferencia de castigo entre los dos era de cero a uno —una razón
  infinita— por un escalón demasiado gordo. Eso hacía además que bajar la vida
  de los enemigos SEPARARA a los perfiles: metía los combates del bueno por
  debajo del umbral y se los regalaba enteros. **Si un mando no responde como
  debería, mira si hay un escalón antes de mirar los números.** Ojo, que la
  tensión sigue viva: aflojar acorta los combates, y acortarlos vuelve a
  esconder al jugador bueno bajo el umbral.

- **Más daño hace el juego MÁS FÁCIL, y esto ya no es una sospecha.** El coste de
  un combate es `tiempo/reloj × ataque + bolas × drenaje`, así que subir el daño
  acorta el combate y un combate corto come menos relojes. Medido en los
  cascabeles: Vidrio pega un 46 % más que Acero y **acaba el run con más vida**
  (80 % contra 71 %), aunque drenar le cueste dos veces y media. **Un efecto que
  suba el daño tiene que pagarse en RELOJ, no en drenaje ni en vida**, o lo que
  parece un riesgo es un descuento.

- **Comparar perfiles de jugador en crudo no mide nada: hay que dividir por el
  neutro.** Los tres perfiles del cruce de tiros hacen 265, 1551 y 1999 de daño
  por bola, porque los recorridos son el tiro difícil y pagan concentrado. En
  números crudos gana SIEMPRE la misma columna y la tabla no dice nada del
  cascabel. Lo que informa es cuánto sube cada uno sobre Acero **dentro de su
  propia columna**.

- **Una clave de COMBO no da identidad de tiro: el multiplicador paga todo.**
  Óxido decía empujar a los recorridos y llevaba `suma_golpes_por_recorrido`,
  que no es una recompensa de recorrido —es un empujón al MULTIPLICADOR que
  dispara un recorrido, y el multiplicador cobra en todo lo que golpees después,
  bumpers incluidos—. Medido: subía más al jugador de racimo (x1,36) que al de
  recorridos (x1,31), justo lo contrario de lo que prometía su texto. **Para dar
  identidad de tiro hay que usar `factor_dano_<tiro>`, que solo toca ese tiro.**

## Reliquias, datos y fases del run

- **Una reliquia no es código.** Es una bolsa de modificadores con nombre, y el
  combate pregunta por esas claves donde ya tomaba decisiones. Si una reliquia
  nueva pide un `if` nuevo en `Combate`, es que falta un gancho: se añade el
  gancho, no el caso. Y una bolsa vacía tiene que ser EXACTAMENTE neutra, o todo
  el balance medido deja de valer sin avisar.

- **Un dato escrito en un fichero de datos no da error cuando está mal.** Una
  clave de reliquia mal escrita en `data/reliquias.json` no rompe nada: deja una
  reliquia que no hace absolutamente nada, el jugador la coge, no la nota, y el
  fallo se diagnostica como balance. Es la misma avería del platillo con otra
  cara. **Todo lo que se configure por datos necesita una prueba que compruebe
  que alguien LEE esa clave**, no solo que el fichero se parsea.

- **Una fase que no se cierra deja la pantalla muerta, sin dar error.** El golpe
  que completaba la última misión podía ser el mismo que mataba al enemigo: el
  run entraba en RULETA, el combate intentaba cerrarse, `resolver_combate` se
  iba de puntillas por estar en otra fase, y el run se quedaba en RULETA para
  siempre. El mapa salía sin ninguna rama viva y no respondía a nada. **Todo
  `if fase != X: return` es un cuelgue esperando**: o se contempla la otra fase o
  se deja constancia de por qué es imposible llegar ahí.

## Lo que el jugador no ve

- **Un sistema que el jugador no ve no existe, y se diagnostica como si
  faltara.** El platillo devolvía 6 s de reloj, con sonido, onda y un "+6 s"
  flotante, y Daniel jugó un run entero pidiendo "algo para parar el tiempo".
  El fallo era que la causa salía ABAJO, en el platillo, y el contador estaba
  ARRIBA y sin etiquetar: nada ataba una cosa a la otra. **Antes de construir
  lo que el jugador pide, comprueba si ya está y no se ve** —si lo construyes,
  acabas con el sistema duplicado y sigues sin que se entienda. Y la regla que
  sale de ahí: **un efecto se muestra donde se MIDE, no solo donde se
  produce.**

- **Una pregunta sobre un sistema invisible no tiene respuesta válida.** "¿El
  platillo compensa?" se contestó "prefiero el cañón" cuando en realidad era
  "no sabía que hacía nada". Si una pregunta de la lista depende de que el
  jugador haya entendido algo, verifica primero que lo entendió.

#!/usr/bin/env python3
"""Monta los prompts de música enteros y reescribe §12 de prompts_musica.md.

Existe porque un prompt de estos son varios bloques pegados —timbre, cuerpo,
forma, fronteras y cola— y montarlos a mano veinte veces son veinte
oportunidades de que a uno le falte una línea. Y una línea que falta en un
prompt no da error: da una toma que no sirve, y no se sabe por qué hasta
medirla.

    python prompts_musica_gen.py            # dice lo que haría
    python prompts_musica_gen.py --aplicar  # reescribe assets/prompts_musica.md

DESDE EL 23-AGO LA MÚSICA NO SE CORTA EN BUCLES: SE ENCADENAN CANCIONES.
Por eso ya no hay bloque R (repetir la sección idéntica) ni bloque L (que no
haya intro ni final): los dos existían para poder recortar un bucle de una
toma que no lo tenía. Lo que ha entrado en su sitio es el bloque F —una
canción que se encadena tiene que ENTRAR y SALIR limpia— y el bloque P, que
solo llevan las piezas que suenan con la bola encima.
"""

import argparse
import re
import sys
from pathlib import Path

RAIZ = Path(__file__).resolve().parent
DOC = RAIZ / "assets" / "prompts_musica.md"

# EL CAMPO DE ESTILO DE SUNO CORTA A 1000 CARACTERES, y no avisa: se queda con
# los primeros mil y tira el resto. Antes eso era grave porque el bloque que se
# perdia era el ultimo y era el que pedia que no hubiera final; hoy sobra
# sitio —el R y el L juntos ocupaban 480 caracteres— y lo que se pierde es la
# cola, o sea `instrumental, no vocals`, que es INVARIANTE. Sigue comprobado
# aqui y el script falla en vez de escribir.
LIMITE = 1000

# BLOQUE T — el timbre común. Va al principio de TODOS, y desde que hay listas
# trabaja el doble: es lo único que impide que seis canciones de combate suenen
# a compilación de seis juegos distintos.
T = ("1990s PC dungeon crawler soundtrack, OPL3 FM synthesis, Adlib and Sound "
     "Blaster timbres, tracker module music, cheap General MIDI patches, "
     "Roland SC-55, detuned, hollow metallic tones, dry and close, lo-fi "
     "22 kHz, dark and cold")

# BLOQUE F — las dos fronteras. Es lo que sustituye al bloque L, y pide lo
# contrario que él en la mitad de las cosas: una canción que se encadena TIENE
# que acabar, porque su final es la costura. Lo que se conserva del L es lo
# único que era estética y no mecánica: que no resuelva.
F = ("starts immediately with the arrangement already playing, no fade in, no "
     "long intro, ends within two bars of the last phrase, short natural "
     "decay, no long fade out, no final cadence, the ending is unresolved")

# BLOQUE P — plana. SOLO para las piezas que suenan con la bola encima, y por
# la regla de mezcla de §3, no por la costura: una pieza que sube de intensidad
# le roba el sitio al golpe de un bumper justo cuando más falta hace. Las que
# suenan con la mesa parada no lo llevan, y por eso pueden ser canciones.
P = ("flat and even dynamics from start to finish, no build, no climax, no "
     "drop, single key, no modulation")

# BLOQUE V — con forma. El permiso explícito, para que no se quede a medio
# camino: si una pieza no lleva P, se le dice que SÍ desarrolle.
V = ("one clear musical idea that develops over the piece and then stops")

COLA = "instrumental, no vocals"


def tempo(bpm: int, palabras: str = "") -> str:
    """`around` y no `exactly`.

    Cinco de las siete primeras piezas salieron a un tempo que no es el que se
    pidió, así que `exactly` pretende una precisión que Suno no da. Y ya no
    hace falta: el número servía para tener rejilla de compases donde cortar, y
    desde que no se corta nada solo orienta. Lo que de verdad fija el tempo son
    las PALABRAS —`double-time`, `sixteenth-note hi-hat`—, que es lo que se
    aprendió con `caza`: pidió 120 dos veces y dio 83 y 81.
    """
    p = f", {palabras}" if palabras else ""
    return f"around {bpm} BPM{p}"


# ---------------------------------------------------------------------------
# LAS LISTAS. Cada momento del juego ya no tiene UNA pieza: tiene una lista,
# y el reproductor va encadenando. Por eso cada hueco lleva su propio cuerpo:
# seis tomas del mismo prompt son seis canciones iguales, y entonces la lista
# no se nota. Lo que las hermana es el bloque T, no el cuerpo.
#
# Cada entrada: (bpm, palabras de tempo, plana, cuerpo).
# ---------------------------------------------------------------------------
LISTAS = {
    "combate": [
        # La neutra. Es la que suena siempre y la que se oye más veces en toda
        # la partida, así que es la que MENOS puede llamar la atención.
        #
        # LLEVABA DENTRO UNA CONTRADICCIÓN DE TEMPO Y GANÓ LA MITAD LENTA. El
        # cuerpo decía `driving` y `relentless` a la vez que `patient menace`,
        # `sustained low drone` e `hypnotic`, y la toma salió a medio tiempo y
        # con cara de jefe. `patient menace` se ha ido a `jefe_peso`, que es
        # donde describe lo que se quiere, y el pulso se pide con palabras.
        ("combate_maquina", 96, ("steady mid-tempo groove, constant eighth "
                                 "note pulse, never slows down"), True, (
            "driving dungeon crawler groove, low FM bass ostinato repeating "
            "every two bars, tight dry tracker drums, dark minor mode, one "
            "sustained low drone underneath, no lead melody at all, melodic "
            "movement only in the deep bass and in occasional high metallic "
            "bells, relentless, mechanical, insistent, always moving "
            "forward")),
        # Casi sin nota tenida: percusión y bajo. Deja la mesa más despejada
        # que ninguna, así que es la que mejor aguanta un multibola.
        ("combate_taller", 92, ("steady mid-tempo groove, constant eighth "
                                "note pulse, never slows down"), True, (
            "almost no sustained notes, dry tracker percussion and a short "
            "muted FM bass playing a two bar pattern, metal hits and anvil "
            "sounds used as drums, industrial workshop, machinery running "
            "unattended at a constant speed, sparse, spacious, room for "
            "something else to happen on top")),
        # La aguda. Existe para que la lista se note: cuando entra, la mesa
        # suena a otra cosa sin dejar de ser el mismo juego. Es la que más
        # riesgo tiene de caerse a medio tiempo: no lleva batería.
        ("combate_campanas", 100, ("steady mid-tempo groove, constant eighth "
                                   "note pulse, never slows down"), True, (
            "high detuned FM bells and metallic plucks playing a cold "
            "repeating figure over a very deep sub bass, wide space between "
            "the low and the high with nothing in the middle, glassy, "
            "brittle, cold, no drums except a dry insistent ticking pulse")),
        # LA QUE VA ROTA, y ya no es un stem: es una canción más de la lista.
        # Era `combate_corrupto` de §4.8, que se montaba quitándole capas a
        # combate. Como miembro de la lista no cuesta ningún stem, y encima se
        # puede reservar para los actos II y III.
        ("combate_averia", 96, ("steady mid-tempo groove, constant eighth "
                                "note pulse, never slows down"), True, (
            "the same dungeon groove but the machine is failing, pitch "
            "drifting slightly flat and back, stuttering repeated notes, bit "
            "crushed, channels dropping out and coming back, tape wobble, "
            "digital dropouts, the music itself is breaking down while it "
            "plays")),
    ],
    "caza": [
        # LAS TRES VAN RÁPIDAS DE VERDAD, y el número no basta para
        # conseguirlo: se pide con subdivisión y con género.
        ("caza_robo", 130, ("double-time feel, fast driving sixteenth note "
                            "pulse, urgent chase tempo"), False, (
            "nervous fast ostinato on high plucked FM, an audible ticking "
            "clock underneath getting slightly ahead of the beat, thin and "
            "exposed arrangement, greedy, unsafe, the feeling of stealing "
            "time, it should have stopped by now")),
        ("caza_persecucion", 140, ("fast breakbeat, busy sixteenth note hi "
                                   "hats, frantic tempo"), False, (
            "frantic tracker chase music, busy dry breakbeat drums, a short "
            "FM arpeggio running up and down without stopping, one alarm-like "
            "high tone repeating, breathless, no room to think")),
        ("caza_cepo", 126, ("fast and insistent, driving eighth note pulse"),
         False, (
            "a fast mechanical pulse like a mechanism winding tighter, "
            "detuned FM stabs on the offbeat, a low tone rising very slowly "
            "underneath the whole piece, closing in, the trap is being set "
            "and it is not on you")),
    ],
    "jefe": [
        ("jefe_proceso", 108, "", True, (
            "boss theme, heavy detuned FM brass stabs, tritone interval, "
            "relentless sixteenth note bass, dry mechanical drums, one "
            "distant choir pad far back in the mix, oppressive and "
            "inevitable, no heroism, no triumph, no victory, the feeling of a "
            "process that cannot be killed")),
        # ESTA ES LA TOMA QUE SALIÓ DE UN PROMPT DE COMBATE (Daniel, 23-ago:
        # "ha salido como si fuese un boss, muy chill de tempo, pero bastante
        # badass"). No se tira: se le escribe el hueco donde sí vale, y se le
        # devuelve `patient menace`, que es la palabra que la produjo.
        ("jefe_peso", 76, ("slow, heavy, half-time feel, unhurried"), True, (
            "slow and heavy, enormous detuned FM bass hits landing far apart, "
            "a long low drone between them, dry cavernous drums played "
            "sparingly, confident and unhurried, something far bigger than "
            "you taking its time, patient menace, menacing swagger, no "
            "heroism, no triumph")),
        ("jefe_bucle_roto", 112, "", True, (
            "a boss theme assembled from a pattern that keeps restarting one "
            "beat too early, detuned FM brass and metal, dry hard drums, "
            "the phrase never completes before it begins again, claustrophobic, "
            "wrong, no heroism, no triumph")),
    ],
    "mapa": [
        ("mapa_calculo", 84, "", True, (
            "cold minimal arpeggio on a hollow FM patch, mechanical ticking "
            "pulse, one low cheap MIDI string pad, no melody, calculating, "
            "waiting, faint dread, nothing threatening yet")),
        ("mapa_espera", 72, "", True, (
            "almost ambient, one cheap MIDI string pad holding an unresolved "
            "chord, a slow mechanical tick, faint disk activity in the "
            "background, no arpeggio, no melody, the machine is idle and "
            "thinking about something")),
        ("mapa_ramas", 88, "", True, (
            "two cold FM arpeggios in different registers that never line up "
            "with each other, dry ticking pulse underneath, no melody, "
            "indecision, two paths, neither is good")),
    ],
    "escritorio": [
        ("escritorio_reposo", 60, "", True, (
            "sparse dark ambient, almost silent, a single slow detuned FM "
            "bell every four bars, deep sub drone, distant hard drive seek "
            "noise and fan hum used as percussion, one unresolved minor "
            "second held too long, vast empty room, patient, waiting, nothing "
            "is happening and that is wrong")),
        ("escritorio_ventilador", 56, "", True, (
            "the sound of a machine left on overnight, deep sub drone, fan "
            "hum, occasional distant relay click, one very faint detuned FM "
            "tone appearing and disappearing, almost no music at all, empty, "
            "cold, nobody is here")),
    ],
    "tienda": [
        ("tienda_refugio", 70, "", False, (
            "warm but wrong, slow detuned music box, one cheap MIDI harp, "
            "major key that keeps sliding flat, comforting and not quite "
            "right, very sparse, too much reverb for such a small room, safe "
            "for now")),
        ("tienda_trato", 66, "", False, (
            "a slow lopsided waltz on a cheap MIDI harpsichord, one warm pad "
            "underneath, friendly on the surface and slightly off underneath, "
            "the tuning drifts flat every few bars, small room, low ceiling, "
            "someone is being nice to you for a reason")),
    ],
    # LA ÚNICA QUE NO ES UNA LISTA, y es una decisión: si `recuperado` se
    # baraja con otras deja de ser LA pieza. Suena entera, con la mesa parada,
    # y es la única del juego a la que se le permite ser bonita.
    "recuperado": [
        ("recuperado", 56, "", False, (
            "fragile and beautiful, a single unfinished melody on a detuned "
            "music box, one distant detuned choir pad, long silences between "
            "phrases, the melody stops mid-phrase and starts over from the "
            "beginning, never reaching its final note, melancholy, tender, "
            "something was here and is not here now")),
    ],
}

# LAS DOS QUE TERMINAN Y NUNCA FUERON BUCLE. No llevan F —su final ES la
# pieza— ni P ni V, y la duración va al mínimo.
CORTAS = {
    "arranque": (
        "a short startup chime for a fake operating system, four notes on a "
        "warm detuned FM pad, rising, the last note is slightly out of tune "
        "and held a beat too long, then silence, 4 seconds, instrumental, no "
        "vocals"),
    "tilt": (
        "abrupt system failure sting, descending detuned FM tones collapsing "
        "into each other, one low hit, hard digital cut to absolute silence, "
        "dead air after, 5 seconds, no music, no resolution, instrumental, no "
        "vocals"),
}

# Orden de importancia, no de aparición: `combate` suena el 80 % de la partida.
ORDEN = ["combate", "caza", "jefe", "mapa", "escritorio", "tienda",
         "recuperado"]

# Cuántas canciones quiere cada lista y cuántas entran de salida. El resto se
# desbloquean (§14). No lo lee nadie más: está aquí para que la tabla del
# documento y esta tabla no puedan discrepar.
CUPO = {
    "combate": (4, 2), "caza": (3, 1), "jefe": (3, 1), "mapa": (3, 1),
    "escritorio": (2, 1), "tienda": (2, 1), "recuperado": (1, 1),
}

NOTAS = {
    "combate": (
        "**La lista que más se oye, con diferencia.** Suena el 80 % de la "
        "partida, así que es donde una lista de una sola canción se nota "
        "antes. Las cuatro llevan el bloque P: son las únicas que suenan con "
        "la bola encima durante minutos.\n\n"
        "**EL PROMPT VIEJO LLEVABA DENTRO UNA CONTRADICCIÓN DE TEMPO, "
        "Y GANÓ LA MITAD LENTA.** Lo destapó una toma que Daniel "
        "describió así: *\"ha salido como si fuese un boss, muy chill "
        "de tempo, pero bastante badass\"*, siendo las anteriores de "
        "combate más movidas. El cuerpo pedía `driving` y `relentless` "
        "a la vez que `patient menace`, `one sustained low drone` e "
        "`hypnotic` — y de esas dos mitades, la lenta es la que "
        "describe un jefe. **`patient menace` se ha ido a `jefe_peso`**, "
        "que es donde dice lo que se quiere.\n\n"
        "**Y de ahí sale que las cuatro lleven palabras de tempo**, no "
        "solo el número: `around 96 BPM` no impide que salga a medio "
        "tiempo. Hasta hoy eso solo se hacía en `caza`, porque era la "
        "única que se sabía que fallaba — **y fallaba igual en la que "
        "suena el 80 % de la partida.**\n\n"
        "**Y `combate_averia` ya no es un stem.** Era `combate_corrupto` "
        "de §4.8, que se montaba quitándole capas a la de combate; como "
        "miembro de la lista no cuesta ningún stem y además se puede "
        "reservar para los actos II y III, que es donde estaba "
        "pensada."),
    "caza": (
        "**Las tres van rápidas, y el número de BPM no lo consigue.** Las dos "
        "tomas anteriores pidieron `exactly 120` y salieron a 83,4 y 80,7. "
        "Por eso el tempo va pedido con subdivisión y con género —"
        "`double-time feel`, `sixteenth note hi hats`, `chase`— y el número "
        "solo orienta. **Se mide antes de aceptar una toma**: por debajo de "
        "110 no sirve para la caza aunque suene bien.\n\n"
        "**Ojo, que el problema de tempo de `caza` es SUYO y es viejo**: "
        "sale de sus dos tomas medidas, no de la toma lenta que abrió "
        "esta tanda —esa era de `combate`, §12.1—. Que las dos piezas "
        "fallen por lo mismo es justamente lo que dice que el número de "
        "BPM no basta en ninguna."),
    "jefe": (
        "**`jefe_peso` es la toma de COMBATE que salió lenta**, con su "
        "prompt escrito a posteriori para poder repetirla — y lleva "
        "dentro `patient menace`, que es la palabra que la produjo "
        "cuando estaba donde no tocaba. Es el caso al derecho de la "
        "regla de `CLAUDE.md` sobre no iterar generaciones: si sale "
        "algo bueno que no era lo que pedías, el trabajo es "
        "encontrarle su sitio, no volver a tirar."),
    "recuperado": (
        "**La única que no es una lista, y es una decisión.** Si se baraja "
        "con otras deja de ser LA pieza. Suena entera, con la mesa parada, "
        "detrás de la carpeta `RECUPERADO/`, y es la única del juego a la que "
        "se le permite ser bonita.\n\n"
        "**Y es la que menos falta hace regenerar:** la toma que hay funciona "
        "a 68 s. No se tira hasta que algo la supere de verdad, que es la "
        "regla de `CLAUDE.md`: si una tanda no supera a lo que ya está, no "
        "entra."),
}


def prompt_de(clave: str) -> str:
    """Monta el prompt de un hueco de lista: T, cuerpo, P o V, F, tempo, cola."""
    for piezas in LISTAS.values():
        for nombre, bpm, palabras, plana, cuerpo in piezas:
            if nombre == clave:
                return ", ".join([T, cuerpo, P if plana else V, F,
                                  tempo(bpm, palabras), COLA])
    raise KeyError(clave)


def prompt_corta(nombre: str) -> str:
    return ", ".join([T, CORTAS[nombre]])


def _todos() -> list:
    fuera = [(n, prompt_de(n)) for ps in LISTAS.values() for n, *_ in ps]
    return fuera + [(n, prompt_corta(n)) for n in CORTAS]


def seccion_12() -> str:
    out = ["## 12. Los prompts, ENTEROS", "",
           "Cada uno es UN bloque para copiar y pegar entero. Llevan dentro el",
           "bloque T, el cuerpo, el P o el V, el F y la cola: no hay que",
           "componer nada ni pegar nada delante.", "",
           "**Los genera `prompts_musica_gen.py`**, y por eso esta sección no",
           "se edita a mano: montar cinco bloques veinte veces son veinte",
           "ocasiones de que a uno le falte una línea, y una línea que falta no",
           "da error — da una toma que no sirve y no se sabe por qué hasta",
           "medirla.", "",
           "**Y ninguno pasa de 1000 caracteres, que es lo que acepta el campo",
           "de estilo de Suno.** No avisa cuando te pasas: se queda con los",
           "primeros mil y tira el resto. Ahora sobra sitio —el bloque R y el L",
           "juntos ocupaban 480 caracteres— y por eso los cuerpos son más",
           "largos que antes: una canción con forma necesita más dicho que un",
           "bucle de ocho compases. El generador comprueba el límite y falla en",
           "vez de escribir.", "",
           "### Los ajustes de la interfaz de Suno, que no van en el texto", "",
           "| mando | valor | por qué |",
           "|---|---|---|",
           "| **Letra** | `Instrumental` | `no vocals` en el texto no basta: "
           "se cuela un \"ah\" de fondo. Es invariante — ninguna pieza del "
           "juego lleva voz. |",
           "| **Duración** | **2 minutos, y nunca más de 3** | **Al revés que "
           "en la tanda anterior, y lo cambió Daniel oyéndolas:** *\"se "
           "vuelven locas a partir de X minutos: cambia el estilo, se pone a "
           "cantar\"*. El deslizador al máximo era para que cupieran "
           "dieciséis repeticiones de la sección, y ya no hay sección que "
           "repetir. |",
           "| **Influencia del estilo** | alta | El prompt son cinco bloques "
           "de restricciones; bajarla es pedirle que las ignore. |",
           "| **Rareza** | media-baja | Antes iba baja porque se buscaba que "
           "repitiera. Ahora se busca una canción, así que un poco de "
           "carácter ayuda — pero no tanto como para que se salga del "
           "bloque T. |", "",
           "**Y se generan VARIAS TOMAS DE GOLPE con el mismo prompt**, sin",
           "ajustar entre tirada y tirada. Es la lección de `CLAUDE.md` sobre",
           "las hojas de animación y vale igual aquí: cada generación es una",
           "tirada nueva, no una edición de la anterior. **Con intentos",
           "infinitos, lo que cambia no es el prompt: es cuántas tiras antes de",
           "elegir.**", ""]
    for i, momento in enumerate(ORDEN, start=1):
        cupo, salida = CUPO[momento]
        plural = "canción" if cupo == 1 else "canciones"
        cab = f"### 12.{i} `{momento}` — {cupo} {plural}"
        if cupo > 1:
            cab += f", {salida} de salida"
        out += [cab, ""]
        if momento in NOTAS:
            out += [NOTAS[momento], ""]
        for nombre, bpm, palabras, plana, _cuerpo in LISTAS[momento]:
            forma = "plana" if plana else "con forma"
            extra = f" · {palabras}" if palabras else ""
            out += [f"**`{nombre}`** — {bpm} BPM · {forma}{extra}", "",
                    "```", prompt_de(nombre), "```", ""]
    out += ["### 12.8 Las dos que terminan y nunca fueron bucle", "",
            "No llevan F —su final ES la pieza—, ni P ni V, y aquí la",
            "duración va al MÍNIMO. Son las mismas de siempre: no las toca el",
            "cambio de bucles a listas porque nunca fueron un bucle.", ""]
    for nombre in ("arranque", "tilt"):
        out += [f"**`{nombre}`**", "", "```", prompt_corta(nombre), "```", ""]
    return "\n".join(out)


def main() -> int:
    ap = argparse.ArgumentParser(description=__doc__)
    ap.add_argument("--aplicar", action="store_true")
    args = ap.parse_args()
    s = DOC.read_text(encoding="utf-8")

    largos = _todos()
    pasados = [(n, len(p)) for n, p in largos if len(p) > LIMITE]
    if pasados:
        for n, c in pasados:
            print(f"{n}: {c} caracteres, {c - LIMITE} de más "
                  f"(límite {LIMITE})", file=sys.stderr)
        return 1

    nueva12 = seccion_12()
    s2, n12 = re.subn(r"## 12\. Los prompts.*?(?=\n---\n\n## 13\.)",
                      lambda _m: nueva12, s, flags=re.S)
    if not n12:
        print("No se ha encontrado la sección: ¿han cambiado los "
              "encabezados?", file=sys.stderr)
        return 1
    print("§12: %d prompts en %d listas + %d que terminan"
          % (len(largos) - len(CORTAS), len(LISTAS), len(CORTAS)))
    for nombre, p in largos:
        print(f"  {nombre:<20} {len(p):4d} caracteres")
    if s2 == s:
        print("\n(el documento ya estaba al día: nada que cambiar)")
        return 0
    if args.aplicar:
        DOC.write_text(s2, encoding="utf-8")
        print(f"\nEscrito en {DOC}")
    else:
        print("\n(simulacro: nada escrito. Añade --aplicar)")
    return 0


if __name__ == "__main__":
    sys.exit(main())

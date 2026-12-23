#!/usr/bin/env python3
"""
Los sonidos nuevos de la cripta, pasos 2 y 4 de la propuesta de sonido, por síntesis, y los de las
mejoras (paso 5, 22-dic).
(Hermano de `sonidos_noche.py`: misma forma y mismas opciones. NADIE HA OÍDO ESTO.)

Uso (desde C:\\dev\\tilt-os-3d):
    python -X utf8 cripta3d/una_noche/herramientas/sonidos_cripta.py            # los que usa el juego, a sonido/
    python -X utf8 cripta3d/una_noche/herramientas/sonidos_cripta.py --listar   # solo dice qué hay y cuánto dura
    ... sonidos_cripta.py --alternativas=RUTA   # además, el otro borrador de cada uno, a RUTA (FUERA del repo)
    ... sonidos_cripta.py --pasos=2,4           # otros pasos que los del juego (con --salida fuera del repo)
    ... sonidos_cripta.py --salida=RUTA         # otra carpeta de wav
    ... sonidos_cripta.py --tabla=RUTA.md       # además, la tabla de sonidos en markdown
    ... sonidos_cripta.py --escuchar=RUTA.wav   # además, todos seguidos para oírlos
    ... sonidos_cripta.py --cascabel-2=RUTA     # el cascabel de la bola nueva (ver abajo)

Tras generar: `python -X utf8 cripta3d/herramientas/godot3d.py importar` (Godot sirve la copia
importada: sin importar, el juego sigue oyendo el sonido viejo).

QUÉ GENERA. En `cripta3d/una_noche/sonido/` SOLO lo que el juego usa: los sonidos de los pasos
de `PASOS_EN_EL_JUEGO` (el 2: la campana y la vela; y, desde el paso 4 del 11-dic, el 4: la mesa
y la sala, que suenan con `[sonido] mesa_cripta`; y, desde el 22-dic, el 5: las mejoras, que suenan
con `[sonido] mejoras`). Las alternativas (el otro borrador de los «A y C») solo salen
con `--alternativas=RUTA`, y a una carpeta fuera del repo.

Salida: <salida>/*.wav, 44100 Hz, mono, 16 bits, pico a -3 dBFS (como los once de la demo:
el volumen de cada uno lo pone el juego, `sonido_noche.gd`, `AJUSTES_CRIPTA`).

QUÉ BORRADOR VA EN CADA UNO. La regla del encargo del 11-dic: va el borrador que describen las
palabras de la tabla de D2, y si no las distinguen, el C. Leída la síntesis:
  * el pozo («tres golpes de piedra que se alejan») es el A (`sa_foso`); el C (`sc_pozo`) es
    aire que cae y un solo golpe lejano;
  * el derrame («más cuantos más se pierden») es el A, por tallas (`sa_cascabel(n, cae=True)`);
    el C (`sc_derrame`) tiene un solo tamaño;
  * el raíl fallado («la soga que resbala y un golpe de piedra») es el A (`sa_cuerda_floja`:
    una soga que roza y `sa_lapida`); el C (`sc_rail_falla`) es piedra que rueda, una cadenilla
    y un golpe con los modos de madera de `sc_bola_nueva`;
  * el repique («de 1 a 5 granos») lo dicen igual los dos: el C.
  Y en el paso 4 (la mesa), con la misma regla:
  * el banco completo («una losa que se arrastra y cae») es el A: `sa_losa` lleva en su propia
    explicación «o un banco de lápidas completo», y es la receta de su `banco_lapidas`, que aquí
    suena en los tres bancos (los otros dos del A, la reja y el carillón de los exvotos, no son una
    losa, y el carillón lleva nota); el C (`sc_losa`) queda de alternativa;
  * la pala («una palanca de madera, muy floja») es el A (`sa_palanca`); el C (`sc_pala`), de
    alternativa;
  * goma, poste, torno y caída: las palabras no distinguen, va el C.
El prep de la noche del 11-dic (`C:/dev/cascabel-rumbo/noche_11dic/sonido/prep/`) usaba el C en
los tres primeros; aquí van al revés (el C queda de alternativa), con las mismas fórmulas: cada
fichero sale byte a byte igual que su gemelo del prep.

QUÉ ES: el código de síntesis está COPIADO, función a función, de los dos
borradores que Daniel oyó en «La cripta, de oído»:
  * borrador A (la página lo llama «Borrador 2»): C:/dev/cascabel-rumbo/sonido/muestras/propuesta_a/campana_manda.py
  * borrador C (la página lo llama «Borrador 1»): C:/dev/cascabel-rumbo/sonido/muestras/propuesta_c/muestra_cripta.py
Mismas fórmulas, mismos números, mismas semillas: no se ha mejorado nada de oído.
Las copias llevan su nombre con -a (borrador A) o -c (borrador C) detrás, porque
los dos borradores usan los mismos nombres para cosas distintas. Cada función dice
en un comentario de qué fichero y de qué líneas sale.

Lo que SÍ cambia respecto a los borradores (todo declarado):
  1. Mono. El borrador C era estéreo (la sala se «hornea» distinta en cada oído): aquí es la
     media de los dos canales, que es lo que ya hacía el propio borrador al leer ficheros.
  2. Pico a -3 dBFS. Los borradores llevaban su volumen de mezcla puesto en el fichero;
     aquí se normalizan como los once de la demo y el nivel original va en la tabla
     (columna «pico del borrador»): al juego le toca bajarlos a ese nivel.
  3. Final en cero. Los sonidos con sala del borrador A se cortaban en seco al acabar la
     cola de eco (a un nivel de unas milésimas del fondo de escala): se les pone un fundido
     en coseno de 25 ms al final SOLO si acaban por encima de 1,5 escalones de 16 bits, y la
     última muestra vale 0. Es lo único que se toca de la onda, y la comprobación lo sabe.
  4. El saque (campanario) va sin el tintín de bronce que el borrador le ponía al final:
     lo pide la propuesta (D2, «sin el tintín de bronce»). Es la única diferencia de
     fórmula; lo demás de ese sonido es idéntico.
  5. Los dos bucles (el aire y la llama) se generan a 16 s y 10 s. En el borrador eran un
     trozo seguido de 45 s dentro de otra mezcla. La fórmula es la misma y el ruido que se
     filtra por transformada de Fourier es periódico por construcción: el final enlaza con el
     principio sin cortar nada (la comprobación lo mide).
  6. Los tres tamaños del chorro de cascabeles (12, 24 y 48 s ganados) y del derrame del
     borrador A (3, 6 y 8 granos): el borrador oído tenía 12 y 48, y 6. Los otros tamaños salen
     de la misma función con otro número y su propia semilla.

LOS DE LAS MEJORAS (paso 5, 22-dic). Son la excepción a lo de arriba: NO salen de ningún
borrador, porque ninguno los tenía. Están compuestos aquí con las piezas de los dos borradores
(la piedra, el hierro, el bronce, el cascabel, la soga, la sala de cripta) y nadie los ha oído
todavía. Suenan solo con `[sonido] mejoras = true`. Qué dice cada uno está en su función
(`sm_…`), y su volumen, en `AJUSTES_MEJORAS` de `sonido_noche.gd`.

La campanilla de «lista» (la esquila de hoy) NO se genera aquí: la propuesta la reutiliza.
Lo que no tiene borrador (el sonido de «tapado» para túneles, el de rodar…) no se inventa.

La bola nueva (borrador A) no es síntesis: el borrador usaba el cascabel_2.wav de
assets/sonido_pruebas de la 3D, que viene del banco de prototipos del 2D. Aquí se LEE ese
fichero (solo lectura) y se normaliza. Si no existe, se avisa y se salta ese sonido.

Reglas (las de sonidos_noche.py): ninguna voz; semilla fija por sonido (dos lanzadas dan
los mismos bytes); cada sonido empieza y acaba en silencio (salvo los dos bucles).
Necesita numpy y scipy (fftconvolve, igual que los borradores).
"""

import argparse
import sys
import wave
import zlib
from dataclasses import dataclass
from functools import lru_cache, partial
from pathlib import Path
from typing import Callable, Optional

import numpy as np
from scipy.signal import fftconvolve

sys.dont_write_bytecode = True

FS = 44100
AQUI = Path(__file__).resolve().parent
REPO = AQUI.parents[2]
SALIDA = AQUI.parent / "sonido"
## Los pasos cuyos sonidos usa el juego hoy: solo esos se generan en `sonido/` (un wav que el
## juego no pide no va al repo). El 4 (la mesa y la sala) entró el 11-dic, con `mesa_cripta`; el 5
## (las mejoras), el 22-dic, con `[sonido] mejoras`.
PASOS_EN_EL_JUEGO = (2, 4, 5)
CASCABEL_2 = Path("C:/dev/tilt-os-3d/assets/sonido_pruebas/cascabel_2.wav")

PICO_ENTERO = 23190          # un entero por debajo de 10^(-3/20) · 32767: el pico queda a -3 dBFS o menos
FUNDIDO_FINAL = 0.025        # s, ver el punto 3 de arriba
UMBRAL_FINAL = 1.5           # escalones de 16 bits

# ======================================================================================
# COPIA TAL CUAL, común a los dos borradores
# ======================================================================================

# (idéntica en los dos borradores; aquí la de muestra_cripta.py, líneas 38-39)
def rng_de(nombre):
    return np.random.default_rng(zlib.crc32(nombre.encode("utf-8")))


# (idéntica en los dos borradores; aquí la de muestra_cripta.py, líneas 42-43)
def tt(dur):
    return np.arange(int(round(dur * FS))) / FS


# (idéntica en los dos borradores; aquí la de muestra_cripta.py, líneas 50-59)
def banda(x, lo, hi):
    X = np.fft.rfft(x)
    f = np.fft.rfftfreq(len(x), 1.0 / FS)
    m = np.ones_like(f)
    if lo > 0.0:
        m *= 1.0 / (1.0 + (lo / np.maximum(f, 1e-9)) ** 4)
    if hi < FS / 2:
        m *= 1.0 / (1.0 + (f / hi) ** 4)
    m[0] = 0.0
    return np.fft.irfft(X * m, len(x))


# (muestra_cripta.py, líneas 46-47)
def db(x):
    return 10.0 ** (x / 20.0)


# (campana_manda.py, líneas 114-119)
def tono(x, factor):
    """Lo que hace pitch_scale en Godot: mas agudo y mas corto."""
    if abs(factor - 1.0) < 1e-6:
        return x
    n = int(len(x) / factor)
    return np.interp(np.arange(n) * factor, np.arange(len(x)), x)


# (campana_manda.py, líneas 95-102)
def poner(dest, x, inicio, g=1.0):
    i = int(round(inicio * FS))
    if i < 0:
        x = x[-i:]
        i = 0
    n = min(len(x), len(dest) - i)
    if n > 0:
        dest[i:i + n] += x[:n] * g


# (muestra_cripta.py, líneas 84-91)
def sumar(dest, x, inicio, g=1.0):
    i = int(round(inicio * FS))
    if i < 0:
        x = x[-i:]
        i = 0
    n = min(len(x), len(dest) - i)
    if n > 0:
        dest[i:i + n] += x[:n] * g

# ======================================================================================
# COPIA TAL CUAL del BORRADOR A: C:/dev/cascabel-rumbo/sonido/muestras/propuesta_a/campana_manda.py
# (funciones renombradas: s_xxx -> sa_xxx, ruido -> ruido_a, acabar -> acabar_a; entre paréntesis, sus líneas)
# ======================================================================================

# (campana_manda.py: las notas, líneas 41-43)
RE4, FA4, LA4 = 293.66, 349.23, 440.00
RE5, FA5, SOL5, LA5 = 587.33, 698.46, 783.99, 880.00
DO6, RE6, SOL6 = 1046.50, 1174.66, 1567.98


# (campana_manda.py: dónde estaban los braseros y los incensarios (solo importan las notas), líneas 45-46)
BRASEROS = [((129, 760), RE4), ((160, 706), LA4), ((191, 760), FA4)]
INCENSARIOS = [((169, 280), SOL5), ((200, 226), RE6), ((231, 280), DO6)]


# (campana_manda.py: los parciales, líneas 123-125)
CAMPANA = [(0.5, 0.55), (1.0, 1.0), (1.2, 0.60), (1.5, 0.50), (2.0, 0.35), (2.5, 0.22), (2.67, 0.20), (3.0, 0.12)]
ESQUILA = [(1.0, 1.0), (2.41, 0.5), (3.93, 0.28), (5.6, 0.12)]
CASCABEL = [(1.0, 1.0), (1.37, 0.7), (1.84, 0.6), (2.43, 0.4), (3.17, 0.25)]


# (campana_manda.py, líneas 71-73)
def ruido_a(rng, n, lo, hi):
    r = banda(rng.standard_normal(max(n, 256)), lo, hi)[:n]
    return r / max(1e-9, float(np.sqrt(np.mean(r * r))))


# (campana_manda.py, líneas 76-78)
def barrido(t, f0, f1, tau):
    f = f1 + (f0 - f1) * np.exp(-t / tau)
    return np.sin(2 * np.pi * np.cumsum(f) / FS)


# (campana_manda.py, líneas 81-92)
def parciales(f0, lista, dur, tau, rng, bate=0.003, pot=0.5):
    """Suma de senos que se apagan cada uno a su ritmo (los agudos antes)."""
    t = tt(dur)
    y = np.zeros_like(t)
    for r, a in lista:
        f = f0 * r
        if f >= FS * 0.45:
            continue
        env = np.exp(-t / (tau * (1.3 if r < 1.0 else r ** -pot)))
        y += a * env * np.sin(2 * np.pi * f * t + rng.uniform(0, 6.283))
        y += 0.45 * a * env * np.sin(2 * np.pi * f * (1 + bate) * t + rng.uniform(0, 6.283))
    return y


# (campana_manda.py, líneas 105-111)
def acabar_a(x, pico, fundido=0.02):
    x = x - float(np.mean(x))
    ni = max(2, int(0.001 * FS))
    x[:ni] *= np.linspace(0.0, 1.0, ni, endpoint=False)
    nf = min(len(x) // 2, int(fundido * FS))
    x[len(x) - nf:] *= 0.5 * (1.0 + np.cos(np.pi * np.arange(nf) / nf))
    return x / float(np.max(np.abs(x))) * pico


# (campana_manda.py, líneas 128-133)
def sa_lapida(rng, grave=1.0):
    t = tt(0.20)
    y = ruido_a(rng, len(t), 180 * grave, 1400 * grave) * np.exp(-t / 0.020)
    y += 0.8 * barrido(t, 196.0 * grave, 146.83 * grave, 0.03) * np.exp(-t / 0.038)
    y += 0.35 * ruido_a(rng, len(t), 2000, 5500) * np.exp(-t / 0.004)
    return y


# (campana_manda.py, líneas 136-146)
def sa_brasero(f, rng):
    """Cuenco de hierro con ascuas: nota corta, sucia, y una chispa."""
    hierro = [(0.5, 0.25), (1.0, 1.0), (1.51, 0.5), (2.02, 0.42), (2.67, 0.28), (3.4, 0.18), (4.6, 0.10)]
    y = parciales(f, hierro, 0.45, 0.11, rng, bate=0.007, pot=0.75)
    t = tt(0.45)
    y += 0.7 * ruido_a(rng, len(t), 300, 2500) * np.exp(-t / 0.006)
    for _ in range(4):                                   # las ascuas que saltan
        i = int(rng.uniform(0.012, 0.13) * FS)
        k = int(rng.uniform(0.001, 0.003) * FS)
        y[i:i + k] += 0.22 * rng.uniform(0.4, 1.0) * ruido_a(rng, k, 4000, 9000) * np.exp(-np.arange(k) / (k * 0.4))
    return y


# (campana_manda.py, líneas 149-158)
def sa_incensario(f, rng):
    """Bronce pequeno colgado de una cadena: mas agudo, mas fino, con su cadena."""
    y = parciales(f, ESQUILA, 0.40, 0.10, rng, bate=0.004, pot=0.4)
    t = tt(0.40)
    y += 0.3 * ruido_a(rng, len(t), 1500, 6000) * np.exp(-t / 0.003)
    for _ in range(4):
        i = int(rng.uniform(0.01, 0.10) * FS)
        k = int(0.002 * FS)
        y[i:i + k] += 0.16 * rng.uniform(0.4, 1.0) * ruido_a(rng, k, 3500, 9000) * np.exp(-np.arange(k) / (k * 0.4))
    return y


# (campana_manda.py, líneas 161-165)
def sa_escudo(rng):
    chapa = [(1.0, 1.0), (1.58, 0.7), (2.31, 0.55), (3.07, 0.4), (4.2, 0.25), (5.43, 0.15)]
    y = parciales(470.0, chapa, 0.35, 0.06, rng, bate=0.008, pot=0.5)
    t = tt(0.35)
    return y + 0.7 * ruido_a(rng, len(t), 800, 5000) * np.exp(-t / 0.004)


# (campana_manda.py, líneas 168-171)
def sa_exvoto(rng):
    y = parciales(SOL6, [(1.0, 1.0), (2.76, 0.5), (5.4, 0.22)], 0.25, 0.05, rng)
    t = tt(0.25)
    return y + 0.4 * ruido_a(rng, len(t), 2500, 8000) * np.exp(-t / 0.002)


# (campana_manda.py, líneas 174-179)
def sa_goma(rng):
    """Soga tensa que da un latigazo."""
    t = tt(0.18)
    y = barrido(t, 230, 150, 0.03) * np.exp(-t / 0.05)
    y += 0.7 * ruido_a(rng, len(t), 400, 3000) * np.exp(-t / 0.008)
    return y


# (campana_manda.py, líneas 182-185)
def sa_poste(rng):
    y = parciales(2100.0, [(1.0, 1.0), (1.83, 0.6), (2.9, 0.3)], 0.08, 0.012, rng)
    t = tt(0.08)
    return y + 0.5 * ruido_a(rng, len(t), 1500, 6000) * np.exp(-t / 0.002)


# (campana_manda.py, líneas 188-195)
def sa_matraca(rng):
    """El torno: carraca de madera, cuatro dientes que se van frenando."""
    y = np.zeros(int(0.40 * FS))
    for inicio, g in ((0.0, 1.0), (0.045, 0.85), (0.10, 0.7), (0.17, 0.55), (0.26, 0.4)):
        t = tt(0.05)
        c = ruido_a(rng, len(t), 700, 2600) * np.exp(-t / 0.004) + 0.5 * np.sin(2 * np.pi * 520 * t) * np.exp(-t / 0.006)
        poner(y, c, inicio, g)
    return y


# (campana_manda.py, líneas 198-200)
def sa_palanca(rng):
    t = tt(0.07)
    return 0.8 * ruido_a(rng, len(t), 250, 1400) * np.exp(-t / 0.006) + 0.6 * barrido(t, 140, 95, 0.01) * np.exp(-t / 0.02)


# (campana_manda.py, líneas 203-205)
def sa_grano(f, rng):
    """Un grano de cascabel: 25 ms de bronce fino."""
    return parciales(f, CASCABEL, 0.09, 0.022, rng, bate=0.0025, pot=0.3)


# (campana_manda.py, líneas 208-217)
def sa_cascabel(n, rng, cae=False):
    """n granos seguidos. Mas repique = mas granos: densidad, no una nota que sube."""
    dur = 0.12 + 0.03 * n + (0.05 * n if cae else 0.0)
    y = np.zeros(int(dur * FS))
    inicio = 0.0
    for i in range(n):
        f = rng.uniform(2600, 3500) * ((1.0 - 0.05 * i) if cae else 1.0)
        poner(y, sa_grano(f, rng), inicio, (0.85 ** i) if cae else rng.uniform(0.6, 1.0))
        inicio += rng.uniform(0.045, 0.085) if cae else rng.uniform(0.014, 0.030)
    return y


# (campana_manda.py, líneas 274-282)
def sa_cuerda_floja(rng):
    """Rail fallado: la soga que resbala y la bola que vuelve."""
    t = tt(0.45)
    f = 300 - 130 * np.clip(t / 0.38, 0, 1)
    sierra = 2 * ((np.cumsum(f) / FS) % 1.0) - 1
    roce = 0.5 + 0.5 * np.sign(np.sin(2 * np.pi * np.cumsum(28 + 12 * np.sin(2 * np.pi * 3 * t)) / FS))
    y = banda(sierra, 150, 2200) * roce * np.exp(-np.maximum(t - 0.3, 0) / 0.04) * 0.6
    poner(y, sa_lapida(rng, 0.8), 0.37, 0.8)
    return y


# (campana_manda.py, líneas 285-293)
def sa_badajo_sordo(nivel, rng):
    """La campana GRANDE golpeada con la mano encima. nivel 0..3: cada vez suena
    mas rato. Siempre la misma nota (sol4): crece el bronce, no sube la nota."""
    tau = (0.05, 0.10, 0.20, 0.38)[nivel]
    dur = (0.35, 0.55, 0.9, 1.5)[nivel]
    y = parciales(392.0, CAMPANA, dur, tau, rng, bate=0.0025, pot=0.55)
    t = tt(dur)
    y += 0.45 * ruido_a(rng, len(t), 400, 3000) * np.exp(-t / 0.007)
    return y


# (campana_manda.py, líneas 307-318)
def sa_chorro(segundos, rng):
    """La vela GANA: cascabeles que caen de la campana a la vela, y la llama que
    crece. Mas segundos ganados = mas largo."""
    dur = float(np.clip(0.30 + 0.022 * segundos, 0.35, 1.5))
    t = tt(dur + 0.45)
    y = np.zeros_like(t)
    n = int(np.clip(round(segundos / 2.5), 3, 22))
    for i in range(n):
        poner(y, sa_grano(rng.uniform(2500, 3400), rng), dur * (i / n) ** 0.8, rng.uniform(0.35, 0.8))
    ts = np.maximum(t - dur * 0.5, 0)
    llama = ruido_a(rng, len(t), 400, 2400) * (1 - np.exp(-ts / 0.08)) * np.exp(-ts / 0.22) * (t >= dur * 0.5)
    return y + 0.9 * llama


# (campana_manda.py, líneas 321-329)
def sa_foso(rng):
    """Bola perdida: tres golpes de piedra que se alejan pozo abajo."""
    y = np.zeros(int(0.85 * FS))
    for inicio, grave, g in ((0.0, 1.0, 1.0), (0.13, 0.75, 0.7), (0.30, 0.55, 0.45)):
        poner(y, sa_lapida(rng, grave), inicio, g)
    t = tt(0.40)
    fondo = (barrido(t, 115, 62, 0.05) + 0.6 * np.sin(2 * np.pi * 205 * t)) * np.exp(-t / 0.10)
    poner(y, fondo, 0.44, 0.9)
    return y


# (campana_manda.py, líneas 332-343)
def sa_losa(rng, largo=0.26, grande=True):
    """Losa que se arrastra y cae: el sarcofago, o un banco de lapidas completo."""
    dur = largo + (0.85 if grande else 0.5)
    t = tt(dur)
    arrastre = ruido_a(rng, len(t), 120, 700) * np.clip(t / largo, 0, 1) * (t < largo)
    arrastre *= 0.55 + 0.45 * np.abs(np.sin(2 * np.pi * 27 * t))
    y = 0.7 * arrastre
    tg = np.maximum(t - largo, 0)
    golpe = (barrido(tg, 100, 58, 0.06) + 0.7 * np.sin(2 * np.pi * 190 * tg)) * np.exp(-tg / (0.22 if grande else 0.12))
    y += golpe * (t >= largo)
    poner(y, sa_lapida(rng, 0.7), largo, 0.9)
    return y


# (campana_manda.py, líneas 346-352)
def sa_relicario(rng):
    y = np.zeros(int(0.6 * FS))
    poner(y, parciales(2093.0, [(1.0, 1.0), (1.5, 0.5), (2.76, 0.4), (4.07, 0.2)], 0.5, 0.12, rng), 0.0, 1.0)
    poner(y, parciales(3135.96, [(1.0, 1.0), (2.76, 0.3)], 0.4, 0.10, rng), 0.07, 0.6)
    t = tt(0.05)
    poner(y, ruido_a(rng, len(t), 1500, 6000) * np.exp(-t / 0.003), 0.0, 0.4)
    return y


# (campana_manda.py, líneas 355-359)
def sa_carillon_exvotos(rng):
    y = np.zeros(int(0.7 * FS))
    for inicio, f in ((0.0, SOL6), (0.08, 2093.0), (0.16, 2349.32)):
        poner(y, parciales(f, ESQUILA[:3], 0.5, 0.11, rng), inicio, 0.8)
    return y


# (campana_manda.py, líneas 362-366)
def sa_reja(rng):
    y = np.zeros(int(0.6 * FS))
    poner(y, sa_escudo(rng), 0.0, 1.0)
    poner(y, tono(sa_escudo(rng), 0.8), 0.07, 0.8)
    return y


# (campana_manda.py, líneas 369-371)
def sa_lanzador(rng):
    t = tt(0.12)
    return barrido(t, 165, 108, 0.015) * np.exp(-t / 0.04) + 0.6 * ruido_a(rng, len(t), 300, 1500) * np.exp(-t / 0.01)


# (campana_manda.py, líneas 374-379)
def sa_caida(rng):
    t = tt(0.16)
    y = np.zeros(int(0.5 * FS))
    poner(y, ruido_a(rng, len(t), 500, 1500) * (t / 0.16) ** 2, 0.0, 0.35)
    poner(y, sa_lapida(rng, 0.8), 0.15, 1.0)
    return y


# (campana_manda.py, líneas 265-271)
def sa_sumidero(rng):
    """Bajar del piso alto: un trago por un cano de piedra."""
    t = tt(0.45)
    env = (1 - np.exp(-t / 0.03)) * np.exp(-t / 0.14)
    y = barrido(t, 420, 140, 0.12) * env
    y += 0.6 * ruido_a(rng, len(t), 150, 500) * env
    return y


# (campana_manda.py, CON LA LÍNEA DEL TINTÍN QUITADA, líneas 256-262)
def sa_campanario(rng):
    """El saque: la soga que sube. (El borrador añadía arriba un tintin del piso alto: quitado.)"""
    t = tt(0.60)
    sube = np.clip(t / 0.28, 0, 1) * np.exp(-np.maximum(t - 0.28, 0) / 0.05)
    y = ruido_a(rng, len(t), 400, 2200) * sube * (0.6 + 0.4 * np.abs(np.sin(2 * np.pi * 35 * t)))
    # (aquí el borrador ponía un tintín de incensario; la propuesta lo quita: D2, «sin el tintín de bronce»)
    return y


# (campana_manda.py, líneas 413-423)
def ir_cripta(rng, rt=2.4):
    """La sala: una caida de 2,4 s y cuatro rebotes cortos entre muros."""
    n = int(rt * 1.2 * FS)
    t = np.arange(n) / FS
    cola = banda(rng.standard_normal(n) * np.exp(-6.91 * t / rt), 120, 3800)
    cola /= float(np.sqrt(np.sum(cola * cola)))
    ir = np.zeros(n + int(0.05 * FS))
    poner(ir, cola, 0.022, 1.0)
    for ms, g in ((11, 0.5), (17, 0.4), (29, 0.3), (41, 0.25)):
        ir[int(ms * FS / 1000)] += g * 0.5
    return ir


# (campana_manda.py, líneas 426-428)
def con_sala(x, ir, mojado, cola=2.0):
    y = np.concatenate([x, np.zeros(int(cola * FS))])
    return y + mojado * fftconvolve(x, ir)[:len(y)]

# ======================================================================================
# COPIA TAL CUAL del BORRADOR C: C:/dev/cascabel-rumbo/sonido/muestras/propuesta_c/muestra_cripta.py
# (funciones renombradas: s_xxx -> sc_xxx, ruido -> ruido_c, pico -> pico_c; entre paréntesis, sus líneas)
# ======================================================================================

# (muestra_cripta.py, líneas 62-65)
def ruido_c(rng, dur, lo, hi):
    n = max(256, int(round(dur * FS)))
    r = banda(rng.standard_normal(n), lo, hi)
    return r / max(1e-9, float(np.sqrt(np.mean(r * r))))


# (muestra_cripta.py, líneas 68-74)
def modos(dur, lista):
    """Suma de senos que se apagan: (frecuencia, caida en s, amplitud)."""
    t = tt(dur)
    y = np.zeros_like(t)
    for f, tau, a in lista:
        y += a * np.exp(-t / tau) * np.sin(2 * np.pi * f * t)
    return y


# (muestra_cripta.py, líneas 77-81)
def _chasq(rng, tau, lo, hi):
    dur = max(tau * 9, 0.012)
    r = ruido_c(rng, dur, lo, hi)
    t = np.arange(len(r)) / FS
    return r * np.exp(-t / tau)


# (muestra_cripta.py, líneas 103-104)
def pico_c(x, a_db):
    return x / max(1e-9, float(np.max(np.abs(x)))) * db(a_db)


# (muestra_cripta.py, líneas 107-119)
def bordes(x, subida=0.001, bajada=0.02):
    x = x.copy()
    ni = max(2, int(subida * FS))
    nf = max(2, min(len(x) // 2, int(bajada * FS)))
    ri = np.linspace(0.0, 1.0, ni, endpoint=False)
    rf = 0.5 * (1.0 + np.cos(np.pi * np.arange(nf) / nf))
    if x.ndim == 1:
        x[:ni] *= ri
        x[-nf:] *= rf
    else:
        x[:ni] *= ri[:, None]
        x[-nf:] *= rf[:, None]
    return x


# (muestra_cripta.py, líneas 122-126)
def estereo(x, pan=0.5):
    """pan 0 = izquierda, 1 = derecha (ley de potencia constante)."""
    a = np.cos(pan * np.pi / 2) * np.sqrt(2) / 1.0
    b = np.sin(pan * np.pi / 2) * np.sqrt(2) / 1.0
    return np.stack([x * a * 0.7071, x * b * 0.7071], axis=1)


# (muestra_cripta.py, líneas 139-167)
def sala(rt_g, rt_m, rt_a, dur, nombre, reflejos=9, aleteo=0.0):
    """La respuesta de una sala de piedra, inventada: unos rebotes tempranos y una
    cola de ruido que se apaga a distinto ritmo en graves, medios y agudos (rt =
    segundos para caer 60 dB). `aleteo`: rebotes rapidos entre dos paredes."""
    rng = rng_de("sala_" + nombre)
    n = int(dur * FS)
    t = np.arange(n) / FS
    ir = np.zeros((n, 2))
    for c in (0, 1):
        r = rng.standard_normal(n)
        cola = (0.9 * banda(r, 0.0, 250.0) * np.exp(-6.91 * t / rt_g)
                + 1.0 * banda(r, 250.0, 2000.0) * np.exp(-6.91 * t / rt_m)
                + 0.5 * banda(r, 2000.0, 9000.0) * np.exp(-6.91 * t / rt_a))
        cola *= np.clip((t - 0.010) / 0.030, 0.0, 1.0)
        ir[:, c] = cola / np.sqrt(np.sum(cola * cola))
    for _ in range(reflejos):
        d = rng.uniform(0.006, 0.080)
        g = 0.45 * np.exp(-d / 0.045) * rng.choice([-1.0, 1.0])
        p = rng.uniform(0.2, 0.8)
        i = int(d * FS)
        if i < n:
            ir[i, 0] += g * (1.0 - p) * 2.0
            ir[i, 1] += g * p * 2.0
    if aleteo > 0.0:
        for k in range(1, 9):
            i = int(k * 0.023 * FS)
            if i < n:
                ir[i, :] += aleteo * (0.62 ** k) * (-1.0) ** k
    return ir


# (muestra_cripta.py: las tres salas inventadas, líneas 170-172)
SALA_CORTA = sala(0.40, 0.30, 0.18, 0.45, "corta", reflejos=7)
SALA_MEDIA = sala(1.10, 0.85, 0.45, 1.30, "media", reflejos=9, aleteo=0.15)
SALA_LARGA = sala(2.40, 1.70, 0.80, 2.80, "larga", reflejos=9, aleteo=0.25)


# (muestra_cripta.py, líneas 175-188)
def mojar(x, ir, seco=1.0, mojado=0.3, pan=0.5):
    """x mono -> estereo con la sala puesta («horneada»)."""
    n = len(x) + len(ir)
    out = np.zeros((n, 2))
    out[: len(x)] += estereo(x, pan) * seco
    for c in (0, 1):
        w = fftconvolve(x, ir[:, c])
        out[: len(w), c] += w * mojado
    # recorta la cola cuando ya no se oye (-66 dB del pico)
    env = np.max(np.abs(out), axis=1)
    umbral = np.max(env) * db(-66)
    ult = np.nonzero(env > umbral)[0]
    fin = min(n, (ult[-1] if len(ult) else n - 1) + int(0.02 * FS))
    return bordes(out[:fin], 0.001, 0.03)


# (muestra_cripta.py, líneas 196-201)
def sc_pala():
    rng = rng_de("pala")
    y = modos(0.06, [(310, 0.012, 1.0), (655, 0.008, 0.6), (1180, 0.005, 0.35)])
    c = _chasq(rng, 0.002, 1500, 6000)
    sumar(y, c, 0.0, 0.45)
    return mojar(y, SALA_CORTA, 1.0, 0.16)


# (muestra_cripta.py, líneas 219-232)
def sc_losa():
    rng = rng_de("losa")
    y = np.zeros(int(0.75 * FS))
    n = int(0.36 * FS)
    t = np.arange(n) / FS
    arrastre = ruido_c(rng, 0.36, 250, 1800)[:n]
    arrastre *= np.clip(t / 0.08, 0, 1) * np.clip((0.36 - t) / 0.05, 0, 1)
    arrastre *= 0.6 + 0.4 * np.sign(np.sin(2 * np.pi * 37 * t + 0.6 * np.sin(2 * np.pi * 5 * t)))
    sumar(y, arrastre, 0.0, 0.22)
    golpe = modos(0.35, [(98, 0.09, 0.35), (163, 0.08, 0.8), (241, 0.06, 1.0), (377, 0.04, 0.8),
                         (598, 0.02, 0.5), (910, 0.012, 0.3)])
    sumar(y, golpe, 0.38, 1.0)
    sumar(y, _chasq(rng, 0.004, 600, 5000), 0.38, 0.7)
    return mojar(y, SALA_LARGA, 1.0, 0.45)


# (muestra_cripta.py, líneas 235-240)
def _chispas(rng, dur, cuantas, lo=2500, hi=8500):
    y = np.zeros(int(dur * FS))
    for _ in range(cuantas):
        c = _chasq(rng, rng.uniform(0.0006, 0.002), lo, hi)
        sumar(y, c, rng.uniform(0.004, dur * 0.8), rng.uniform(0.3, 1.0))
    return y


# (muestra_cripta.py, líneas 243-249)
def sc_brasero():
    rng = rng_de("brasero")
    y = modos(0.20, [(247, 0.045, 1.0), (389, 0.035, 0.7), (566, 0.028, 0.5),
                     (843, 0.018, 0.35), (1263, 0.010, 0.2)])
    sumar(y, _chasq(rng, 0.003, 700, 4500), 0.0, 0.7)
    sumar(y, _chispas(rng, 0.16, 9), 0.0, 0.33)
    return mojar(y, SALA_CORTA, 1.0, 0.20)


# (muestra_cripta.py, líneas 252-256)
def _grano_cadena(rng):
    f = rng.uniform(2300, 5600)
    y = modos(0.03, [(f, 0.006, 1.0), (f * 1.47, 0.004, 0.5), (f * 2.13, 0.003, 0.3)])
    sumar(y, _chasq(rng, 0.001, 3000, 9000), 0.0, 0.5)
    return y


# (muestra_cripta.py, líneas 259-265)
def sc_incensario():
    rng = rng_de("incensario")
    y = modos(0.12, [(612, 0.020, 0.5), (947, 0.014, 0.35), (1420, 0.009, 0.25)])
    for k in range(5):
        sumar(y, _grano_cadena(rng), 0.004 + k * rng.uniform(0.008, 0.016), 0.55 * 0.8 ** k)
    sumar(y, ruido_c(rng, 0.08, 150, 600)[: int(0.08 * FS)] * np.exp(-tt(0.08)[: int(0.08 * FS)] / 0.02), 0.0, 0.25)
    return mojar(y, SALA_CORTA, 1.0, 0.15)


# (muestra_cripta.py, líneas 268-275)
def sc_soga():
    rng = rng_de("soga")
    t = tt(0.14)
    f = 260.0 * (130.0 / 260.0) ** np.clip(t / 0.08, 0, 1)
    y = np.sin(2 * np.pi * np.cumsum(f) / FS) * np.exp(-t / 0.035)
    r = ruido_c(rng, 0.14, 300, 1400)[: len(t)] * np.exp(-t / 0.02)
    y = y + 0.5 * r
    return mojar(y, SALA_CORTA, 1.0, 0.15)


# (muestra_cripta.py, líneas 278-282)
def sc_poste():
    rng = rng_de("poste")
    y = modos(0.04, [(1180, 0.006, 1.0), (1730, 0.004, 0.6), (2390, 0.003, 0.4)])
    sumar(y, _chasq(rng, 0.001, 2000, 8000), 0.0, 0.5)
    return mojar(y, SALA_CORTA, 1.0, 0.12)


# (muestra_cripta.py, líneas 285-293)
def sc_torno():
    rng = rng_de("torno")
    y = np.zeros(int(0.30 * FS))
    for k, t0 in enumerate((0.0, 0.05, 0.11, 0.185)):
        c = modos(0.035, [(520 * (1 + 0.04 * rng.standard_normal()), 0.007, 1.0), (980, 0.005, 0.5),
                          (1700, 0.003, 0.3)])
        sumar(c, _chasq(rng, 0.0015, 1500, 6000), 0.0, 0.4)
        sumar(y, c, t0, 0.85 ** k)
    return mojar(y, SALA_CORTA, 1.0, 0.16)


# (muestra_cripta.py, líneas 296-302)
def _rodar(rng, dur, f0=34.0, f1=20.0, subida=0.04, bajada=0.12):
    n = int(dur * FS)
    t = np.arange(n) / FS
    fm = f0 + (f1 - f0) * t / dur
    am = 0.6 + 0.4 * np.sin(2 * np.pi * np.cumsum(fm) / FS)
    y = (ruido_c(rng, dur, 130, 520)[:n] + 0.30 * ruido_c(rng, dur, 500, 1300)[:n]) * am
    return y * np.clip(t / subida, 0, 1) * np.clip((dur - t) / bajada, 0, 1)


# (muestra_cripta.py, líneas 305-307)
def sc_rail_piedra():
    rng = rng_de("rail_piedra")
    return mojar(_rodar(rng, 0.38), SALA_MEDIA, 1.0, 0.25)


# (muestra_cripta.py, líneas 339-352)
def sc_rail_falla(cadena=True):
    rng = rng_de("rail_falla")
    y = _rodar(rng, 0.50, 30.0, 8.0, 0.03, 0.30)
    y = y / np.max(np.abs(y))
    if cadena:
        t0 = 0.22
        hueco = 0.03
        for k in range(6):
            sumar(y, _grano_cadena(rng), t0, 0.45 * 0.8 ** k)
            t0 += hueco
            hueco *= 1.35
    y = np.concatenate([y, np.zeros(int(0.10 * FS))])
    sumar(y, modos(0.08, [(330, 0.016, 1.0), (512, 0.012, 0.6), (880, 0.008, 0.4)]), 0.50, 0.8)
    return mojar(y, SALA_MEDIA, 1.0, 0.25)


# (muestra_cripta.py, líneas 355-365)
def sc_soga_tensa(dur=0.55):
    """La soga de la campana que se tensa: crujidos cada vez mas juntos."""
    rng = rng_de("soga_tensa")
    y = np.zeros(int((dur + 0.05) * FS))
    t0 = 0.0
    while t0 < dur:
        ritmo = 16.0 + 30.0 * (t0 / dur)
        c = modos(0.016, [(690 * rng.uniform(0.93, 1.07), 0.004, 1.0), (1480 * rng.uniform(0.93, 1.07), 0.003, 0.6)])
        sumar(y, c, t0, (0.35 + 0.65 * t0 / dur) * rng.uniform(0.7, 1.0))
        t0 += (1.0 / ritmo) * rng.uniform(0.75, 1.25)
    return mojar(y, SALA_CORTA, 1.0, 0.18)


# (muestra_cripta.py, líneas 380-394)
def sc_pozo():
    """Perder la bola: cae a un pozo y NO llega a un suelo cercano."""
    rng = rng_de("pozo")
    n = int(0.42 * FS)
    t = np.arange(n) / FS
    mezcla = np.clip(t / 0.30, 0, 1)
    aire = (1 - mezcla) * ruido_c(rng, 0.42, 600, 1600)[:n] + mezcla * ruido_c(rng, 0.42, 150, 500)[:n]
    aire *= np.clip(t / 0.03, 0, 1) * np.exp(-t / 0.16)
    cerca = mojar(aire, SALA_LARGA, 1.0, 0.55)
    lejos = modos(0.25, [(172, 0.06, 1.0), (260, 0.04, 0.5), (415, 0.02, 0.3)])
    lejos = mojar(lejos, SALA_LARGA, 0.15, 0.9)
    out = np.zeros((int(0.62 * FS) + len(lejos), 2))
    out[: len(cerca)] += cerca / np.max(np.abs(cerca))
    sumar(out, lejos / np.max(np.abs(lejos)), 0.62, 0.30)
    return out


# (muestra_cripta.py, líneas 397-405)
def sc_caida():
    rng = rng_de("caida")
    y = np.zeros(int(0.40 * FS))
    n = int(0.13 * FS)
    t = np.arange(n) / FS
    sumar(y, ruido_c(rng, 0.13, 400, 1800)[:n] * np.clip(t / 0.05, 0, 1) * np.clip((0.13 - t) / 0.02, 0, 1), 0.0, 0.10)
    sumar(y, modos(0.25, [(120, 0.05, 0.4), (190, 0.045, 1.0), (305, 0.03, 0.9), (520, 0.015, 0.5), (830, 0.008, 0.3)]), 0.13)
    sumar(y, _chasq(rng, 0.003, 800, 5000), 0.13, 0.6)
    return mojar(y, SALA_MEDIA, 1.0, 0.30)


# (muestra_cripta.py, líneas 418-425)
def sc_bola_nueva():
    rng = rng_de("bola_nueva")
    y = np.zeros(int(0.25 * FS))
    c = modos(0.08, [(330, 0.016, 1.0), (512, 0.012, 0.6), (880, 0.008, 0.4)])
    sumar(c, _chasq(rng, 0.002, 1200, 6000), 0.0, 0.6)
    sumar(y, c, 0.0, 1.0)
    sumar(y, c, 0.11, 0.4)
    return mojar(y, SALA_CORTA, 1.0, 0.18)


# (muestra_cripta.py, líneas 429-429)
ARM_CASCABEL = [(1.0, 1.0), (1.37, 0.42), (1.84, 0.26), (2.43, 0.15), (3.17, 0.08)]


# (muestra_cripta.py, líneas 432-441)
def _grano_cascabel(rng, f=None):
    """Un grano del cascabel: la receta del banco del 2D (dos cascarones a 7 Hz)."""
    f = f or rng.uniform(2900, 3500)
    t = tt(0.16)
    y = np.zeros_like(t)
    for r, a in ARM_CASCABEL:
        y += a * 0.40 * np.sin(2 * np.pi * f * r * t)
        y += a * 0.34 * np.sin(2 * np.pi * (f + 7.0) * r * t)
    y *= np.clip(t / 0.004, 0, 1) * np.exp(-t / 0.030)
    return y


# (muestra_cripta.py, líneas 444-449)
def sc_cascabel(granos):
    rng = rng_de("cascabel_%d" % granos)
    y = np.zeros(int(0.30 * FS))
    for k in range(granos):
        sumar(y, _grano_cascabel(rng), 0.0 if k == 0 else rng.uniform(0.015, 0.11), rng.uniform(0.55, 1.0))
    return mojar(y, SALA_CORTA, 1.0, 0.15)


# (muestra_cripta.py, líneas 452-458)
def sc_derrame():
    rng = rng_de("derrame")
    y = np.zeros(int(0.80 * FS))
    for k in range(11):
        t0 = 0.60 * (k / 11.0) ** 1.4 + rng.uniform(0, 0.02)
        sumar(y, _grano_cascabel(rng, rng.uniform(2500, 3300) * (1 - 0.012 * k)), t0, 0.9 * 0.85 ** k)
    return mojar(y, SALA_MEDIA, 1.0, 0.30)


# (muestra_cripta.py, líneas 517-520)
def _lfo(rng, n, hz, fondo, hondo):
    r = banda(rng.standard_normal(n), 0.0, hz)
    r = r / max(1e-9, float(np.max(np.abs(r))))
    return fondo + hondo * r


# (muestra_cripta.py, líneas 523-534)
def aire(n, nombre="aire", lo=110.0, hi=900.0, rms_db=-36.0):
    rng = rng_de(nombre)
    out = np.zeros((n, 2))
    for c in (0, 1):
        X = np.fft.rfft(rng.standard_normal(n))
        f = np.fft.rfftfreq(n, 1.0 / FS)
        X *= 1.0 / np.maximum(f, 20.0) ** 0.5          # ruido rosa: ni sordo ni siseante
        r = banda(np.fft.irfft(X, n), lo, hi)
        r = r / np.sqrt(np.mean(r * r))
        corriente = ruido_c(rng, n / FS, 350, 900)[:n] * np.clip(_lfo(rng, n, 0.08, 0.05, 0.25), 0, 1)
        out[:, c] = (r + 0.35 * corriente) * _lfo(rng, n, 0.12, 1.0, 0.22)
    return out / np.sqrt(np.mean(out * out)) * db(rms_db)


# (muestra_cripta.py, líneas 537-553)
def llama(n, nombre="llama", por_s=5.0, rms_db=-38.0, temblor=0.0):
    """La llama del cirio: un soplo que aletea y chasquidos sueltos de mecha."""
    rng = rng_de(nombre)
    t = np.arange(n) / FS
    aleteo = np.abs(banda(rng.standard_normal(n), 0.0, 12.0))
    aleteo = aleteo / np.max(aleteo)
    y = ruido_c(rng, n / FS, 90, 380)[:n] * (0.35 + 0.65 * aleteo)
    if temblor > 0.0:
        y *= 1.0 - temblor * (0.5 + 0.5 * np.sign(np.sin(2 * np.pi * 3.1 * t + 2.0 * np.sin(2 * np.pi * 0.7 * t))))
    y = y / np.sqrt(np.mean(y * y))
    ch = np.zeros(n)
    for _ in range(int(n / FS * por_s)):
        c = _chasq(rng, rng.uniform(0.0006, 0.0025), 1500, 7000)
        sumar(ch, c, rng.uniform(0, n / FS - 0.05), rng.uniform(0.2, 1.0))
    y = y + 2.2 * ch
    y = y / np.sqrt(np.mean(y * y)) * db(rms_db)
    return estereo(y, 0.36)       # un poco a la izquierda: donde esta dibujado el candelero

# ======================================================================================
# PASO 5: LOS SONIDOS DE LAS MEJORAS (22-dic). Compuestos aquí con las piezas de los borradores.
# Cada uno recibe su generador de azar y devuelve la onda SIN sala (la sala la pone `_m`).
# ======================================================================================

FAS6 = 1479.98


def _golpe_modos(rng, dur, lista, chasq=0.4, lo=1500, hi=6000):
    """Un golpe seco: modos que se apagan y un chasquido encima."""
    y = modos(dur, lista)
    sumar(y, _chasq(rng, 0.0015, lo, hi), 0.0, chasq)
    return y


def sm_oferta(rng):
    """SE ENCIENDEN LOS SITIOS: avisa y llama. Tres llamas que prenden una tras otra, cada una con
    su nota de bronce blando (re, sol, la: se queda abierto, no acaba), y la última repetida, flojo."""
    y = np.zeros(int(1.35 * FS))
    for inicio, f, g in ((0.0, RE5, 0.8), (0.17, SOL5, 0.9), (0.34, LA5, 1.0), (0.72, LA5, 0.5)):
        nota = parciales(f, ESQUILA[:3], 0.60, 0.16, rng, bate=0.004, pot=0.6)
        nota *= np.clip(tt(0.60) / 0.010, 0, 1)                      # sin golpe: aparece
        poner(y, nota, inicio, g)
        t = tt(0.30)
        llama_ = ruido_a(rng, len(t), 500, 2600) * (1 - np.exp(-t / 0.025)) * np.exp(-t / 0.07)
        poner(y, llama_, inicio, 0.45 * g)
    return y


def sm_mejora(rng):
    """SE COGE UNA MEJORA: algo que se gana y se queda. Un cierre de hierro sobre piedra y, encima,
    un acorde mayor de bronce que se abre deprisa (re, la, re, fa sostenido), con cascabel arriba."""
    y = np.zeros(int(1.30 * FS))
    poner(y, sa_lapida(rng, 0.9), 0.0, 0.7)
    poner(y, sa_escudo(rng), 0.03, 0.35)
    for inicio, f, g in ((0.07, RE5, 0.9), (0.14, LA5, 0.9), (0.21, RE6, 1.0), (0.30, FAS6, 0.8)):
        poner(y, parciales(f, ESQUILA[:3], 0.95, 0.26, rng, bate=0.003, pot=0.5), inicio, g)
    for k in range(6):
        poner(y, sa_grano(rng.uniform(2700, 3500), rng), 0.34 + 0.055 * k, 0.30 * 0.85 ** k)
    return y


def sm_brasero(rng):
    """UN BRASERO SEGUIDO: el hierro del brasero, pero que canta (la4), para que se oiga que sube.
    Es UN golpe: el juego lo sube de tono con cada brasero seguido, hasta el décimo."""
    y = parciales(LA4, [(1.0, 1.0), (2.02, 0.45), (3.4, 0.20), (4.6, 0.10)], 0.45, 0.12, rng, bate=0.005, pot=0.6)
    t = tt(0.45)
    y += 0.35 * ruido_a(rng, len(t), 600, 3500) * np.exp(-t / 0.004)
    for _ in range(3):
        i = int(rng.uniform(0.015, 0.10) * FS)
        k = int(rng.uniform(0.001, 0.003) * FS)
        y[i:i + k] += 0.18 * ruido_a(rng, k, 4000, 9000) * np.exp(-np.arange(k) / (k * 0.4))
    return y


def sm_huesos(rng):
    """LA FILA DE LÁPIDAS ENTERA: huesos secos que caen sobre la losa, primero sueltos, luego a
    puñados, y uno que rueda al final. Hueco y sin nota: ni piedra ni bronce."""
    y = np.zeros(int(1.05 * FS))
    tiempos = [0.0, 0.09, 0.15, 0.19, 0.22, 0.26, 0.29, 0.34, 0.41, 0.50, 0.63, 0.70, 0.75, 0.785]
    for k, inicio in enumerate(tiempos):
        f = rng.uniform(620, 1350) * (1.0 if k < 10 else 1.15)
        hueso = _golpe_modos(rng, 0.07, [(f, 0.011, 1.0), (f * 1.62, 0.007, 0.65), (f * 2.74, 0.004, 0.4)], 0.5, 1200, 5000)
        g = rng.uniform(0.7, 1.0) if k < 10 else 0.50 * 0.75 ** (k - 10)
        poner(y, hueso, inicio + (rng.uniform(-0.008, 0.008) if k else 0.0), g)
    return y


def sm_gota_sube(rng):
    """LA FILA DA VELA: una gota de cera que SUBE (la de siempre cae: su tono baja; este sube) y la
    llama que se aviva cuando llega arriba."""
    t = tt(0.75)
    f = 240.0 + 620.0 * np.clip(t / 0.30, 0, 1) ** 1.5
    y = np.sin(2 * np.pi * np.cumsum(f) / FS) * (1 - np.exp(-t / 0.015)) * np.exp(-np.maximum(t - 0.24, 0) / 0.05)
    y += 0.25 * np.sin(4 * np.pi * np.cumsum(f) / FS) * (1 - np.exp(-t / 0.015)) * np.exp(-np.maximum(t - 0.20, 0) / 0.04)
    ts = np.maximum(t - 0.27, 0)
    y += 0.55 * ruido_a(rng, len(t), 450, 2600) * (1 - np.exp(-ts / 0.03)) * np.exp(-ts / 0.12) * (t >= 0.27)
    sumar(y, _chispas(rng, 0.35, 8), 0.30, 0.35)
    return y


def sm_no_cabe(rng):
    """LA VELA ESTÁ LLENA: la gota no cabe. Empieza a subir, se para y resbala: dos toques sordos,
    el segundo más grave. Sin llama y sin agudos."""
    y = np.zeros(int(0.42 * FS))
    for inicio, f0, f1, g in ((0.0, 210.0, 255.0, 1.0), (0.15, 230.0, 150.0, 0.7)):
        t = tt(0.24)
        poner(y, barrido(t, f0, f1, 0.05) * (1 - np.exp(-t / 0.006)) * np.exp(-t / 0.045), inicio, g)
        poner(y, ruido_a(rng, len(t), 200, 800) * np.exp(-t / 0.014), inicio, 0.35 * g)
    return banda(y, 90, 1100)


def sm_mision(rng):
    """MISIÓN CUMPLIDA: la hoja del libro que se pasa, el sello que cae sobre la cera, y dos
    campanillas que lo dan por hecho (la, re: esta vez sí acaba)."""
    y = np.zeros(int(1.75 * FS))
    t = tt(0.26)
    hoja = ruido_a(rng, len(t), 1800, 7000) * np.sin(np.pi * np.clip(t / 0.24, 0, 1)) ** 2
    hoja *= 0.45 + 0.55 * np.abs(np.sin(2 * np.pi * 23 * t + 3.0 * np.sin(2 * np.pi * 4 * t)))
    poner(y, hoja, 0.0, 0.35)
    ts = tt(0.35)
    poner(y, barrido(ts, 150, 72, 0.03) * np.exp(-ts / 0.08), 0.25, 1.1)
    poner(y, sa_lapida(rng, 0.8), 0.25, 0.8)
    poner(y, parciales(LA5, CAMPANA[1:6], 1.1, 0.28, rng, bate=0.003), 0.42, 0.55)
    poner(y, parciales(RE6, CAMPANA[1:6], 1.2, 0.34, rng, bate=0.003), 0.60, 0.75)
    return y


def sm_cera(rng):
    """UNA CERA GANADA: una gota ya dura que cae en un platillo de estaño. Es UNA: el juego la repite
    tantas veces como ceras se ganan, para que se puedan contar."""
    t = tt(0.22)
    y = 0.5 * barrido(t, 620, 330, 0.02) * np.exp(-t / 0.025)
    y += _golpe_modos(rng, 0.22, [(1720, 0.035, 0.9), (2790, 0.022, 0.55), (4310, 0.012, 0.3)], 0.35, 2500, 8000)
    return y


def sm_tercera(rng):
    """LA TERCERA CAMPANADA: tres golpes de badajo seguidos, cada uno más fuerte, en un bronce más
    agudo que el de las campanadas (re6), para que se oiga por encima de la suya."""
    y = np.zeros(int(1.30 * FS))
    for inicio, g, tau, dur in ((0.0, 0.65, 0.10, 0.40), (0.16, 0.80, 0.12, 0.45), (0.32, 1.0, 0.30, 0.98)):
        golpe = parciales(RE6, CAMPANA, dur, tau, rng, bate=0.0025, pot=0.55)
        t = tt(dur)
        golpe += 0.6 * ruido_a(rng, len(t), 700, 4500) * np.exp(-t / 0.006)
        poner(y, golpe, inicio, g)
    return y


CUENCO = [(1.0, 1.0), (2.71, 0.45), (5.15, 0.16)]


def sm_cuenco_lleno(rng):
    """EL CUENCO SE LLENA: cuatro gotas cada vez más agudas (el agua sube) y el cuenco de bronce que
    se queda cantando, despacio."""
    y = np.zeros(int(1.55 * FS))
    for k in range(4):
        t = tt(0.10)
        f = (380.0, 450.0, 540.0, 660.0)[k]
        poner(y, barrido(t, f * 0.8, f * 1.25, 0.03) * (1 - np.exp(-t / 0.003)) * np.exp(-t / 0.022), 0.085 * k, 0.6)
    canto = parciales(SOL5, CUENCO, 1.15, 0.42, rng, bate=0.005, pot=0.6)
    canto *= np.clip(tt(1.15) / 0.045, 0, 1)
    poner(y, canto, 0.36, 0.8)
    return y


def sm_cuenco_gastado(rng):
    """EL CUENCO SE GASTA: el mismo cuenco, pero con la mano encima (la nota se corta), y el agua que
    se va: tres gotas cada vez más graves."""
    y = np.zeros(int(0.85 * FS))
    poner(y, parciales(SOL5, CUENCO, 0.35, 0.055, rng, bate=0.005, pot=0.6), 0.0, 0.9)
    t = tt(0.40)
    alto = ruido_a(rng, len(t), 700, 1500)
    bajo = ruido_a(rng, len(t), 200, 600)
    m = np.clip(t / 0.30, 0, 1)
    poner(y, ((1 - m) * alto + m * bajo) * (1 - np.exp(-t / 0.03)) * np.exp(-t / 0.12), 0.05, 0.35)
    for k in range(3):
        t = tt(0.12)
        f = (430.0, 330.0, 250.0)[k]
        poner(y, barrido(t, f * 1.2, f * 0.8, 0.03) * (1 - np.exp(-t / 0.003)) * np.exp(-t / 0.028), 0.16 + 0.12 * k, 0.6)
    return y


def sm_fuelle(rng):
    """EL FUELLE SOPLA: un soplido de cuero que entra, empuja y se va, con un crujido flojo de madera
    al apretar. Sale en muchas entradas: corto, sin nota y sin golpe (que no canse)."""
    t = tt(0.42)
    empuje = (1 - np.exp(-t / 0.045)) * np.exp(-np.maximum(t - 0.11, 0) / 0.075)
    m = np.clip(t / 0.30, 0, 1)
    y = ((1 - m) * ruido_a(rng, len(t), 500, 1700) + m * ruido_a(rng, len(t), 220, 750)) * empuje
    y += 0.30 * ruido_a(rng, len(t), 90, 240) * empuje
    poner(y, _golpe_modos(rng, 0.09, [(310, 0.018, 0.7), (505, 0.011, 0.4)], 0.10, 700, 2200), 0.02, 0.5)
    return y


def sm_pabilo(rng):
    """EL PABILO SE GUARDA: la llama que se encoge y se calla (como tapada con la mano), y un hilo de
    vidrio muy lejos (la5) que se queda un momento. Sale en cada raíl: el más corto y el más flojo."""
    t = tt(0.50)
    f = 1500.0 * np.exp(-t / 0.10) + 300.0
    agudo, grave = ruido_a(rng, len(t), 900, 2400), ruido_a(rng, len(t), 250, 700)
    m = np.clip((f - 300.0) / 1500.0, 0, 1)
    y = (m * agudo + (1 - m) * grave) * np.clip(t / 0.012, 0, 1) * np.exp(-t / 0.060)
    hilo = np.sin(2 * np.pi * LA5 * t) + 0.25 * np.sin(2 * np.pi * LA5 * 2.76 * t)
    y += 0.55 * hilo * (1 - np.exp(-np.maximum(t - 0.05, 0) / 0.03)) * np.exp(-np.maximum(t - 0.05, 0) / 0.13)
    return y


# ======================================================================================
# El catálogo: qué borrador usa cada sonido, y cómo se monta
# ======================================================================================


@lru_cache(maxsize=None)
def ir_a() -> np.ndarray:
    """La sala del borrador A, tal como la usa su catálogo (campana_manda.py, main: `ir_cripta(rng_de("cripta"))`)."""
    return ir_cripta(rng_de("cripta"))


def _a(rng_nombre: str, onda: Callable, pico: float, sala_a: float, fundido: float = 0.02) -> np.ndarray:
    """Un sonido del banco del borrador A, como suena en su catálogo (campana_manda.py:439-441 y :851-874):
    `acabar(onda, pico, fundido)` y, si manda algo a la sala, `con_sala(x, ir, sala, 1.2)`."""
    x = acabar_a(onda(rng_de(rng_nombre)), pico, fundido)
    return con_sala(x, ir_a(), sala_a, 1.2) if sala_a > 0 else x


@lru_cache(maxsize=None)
def catalogo_a_azar() -> dict:
    """Los sonidos del catálogo del borrador A que gastan EL MISMO generador de azar (`rng_de("catalogo")`),
    en el orden en que el catálogo (campana_manda.py:860-880) los pidió: chorro de 12 s, chorro de 48 s,
    derrame de 6 granos. Si se pidieran en otro orden saldrían otros granos."""
    rng = rng_de("catalogo")
    ir = ir_a()
    return {
        "chorro_12": con_sala(acabar_a(sa_chorro(12, rng), 0.30, 0.05), ir, 0.15, 1.0),
        "chorro_48": con_sala(acabar_a(sa_chorro(48, rng), 0.30, 0.05), ir, 0.15, 1.0),
        "derrame_6": con_sala(acabar_a(sa_cascabel(6, rng, cae=True), 0.20, 0.04), ir, 0.25, 1.0),
    }


def _chorro_a(segundos: int) -> np.ndarray:
    if segundos in (12, 48):
        return catalogo_a_azar()["chorro_%d" % segundos]
    # Un tamaño que el catálogo no tenía: la misma receta, con su propia semilla.
    rng = rng_de("catalogo_chorro_%d" % segundos)
    return con_sala(acabar_a(sa_chorro(segundos, rng), 0.30, 0.05), ir_a(), 0.15, 1.0)


def _derrame_a(granos: int) -> np.ndarray:
    if granos == 6:
        return catalogo_a_azar()["derrame_6"]
    rng = rng_de("catalogo_derrame_%d" % granos)
    return con_sala(acabar_a(sa_cascabel(granos, rng, cae=True), 0.20, 0.04), ir_a(), 0.25, 1.0)


def _c(fn: Callable, nivel_db: float) -> np.ndarray:
    """Un sonido del banco del borrador C (muestra_cripta.py, `banco()`): `pico(onda, dB)`, y en mono."""
    return pico_c(fn(), nivel_db).mean(axis=1)


def _m(nombre: str, onda: Callable, sala_a: float, cola: float = 0.9) -> np.ndarray:
    """Un sonido de las mejoras (paso 5): su onda con su semilla («mejoras_<nombre>»), los bordes del
    borrador A y su misma sala de cripta."""
    return con_sala(acabar_a(onda(rng_de("mejoras_" + nombre)), 0.3, 0.05), ir_a(), sala_a, cola)


def _leer_mono(ruta: Path) -> np.ndarray:
    with wave.open(str(ruta), "rb") as w:
        assert w.getframerate() == FS and w.getnchannels() == 1 and w.getsampwidth() == 2, ruta
        return np.frombuffer(w.readframes(w.getnframes()), dtype="<i2").astype(np.float64) / 32768.0


def _bola_nueva_a(ruta: Path) -> np.ndarray:
    """El borrador A usaba el cascabel_2.wav del 2D tal cual (campana_manda.py:505 y :786-787)."""
    return _leer_mono(ruta)


def _bucle_aire() -> np.ndarray:
    """El aire de la sala (muestra_cripta.py `aire`, con sus números por defecto), 16 s, en mono."""
    return aire(int(16 * FS)).mean(axis=1)


def _bucle_llama() -> np.ndarray:
    """La llama del cirio (muestra_cripta.py `llama`, la de la vela encendida), 10 s, en mono.
    10 s: la llama floja del borrador (con temblor a 3,1 Hz) solo enlaza si el bucle es múltiplo de 10 s."""
    return llama(int(10 * FS), "llama", 5.0, -38.0).mean(axis=1)


@dataclass
class Sonido:
    nombre: str                    # el fichero, sin .wav
    paso: int                      # 2 (la campana), 4 (la mesa) o 5 (las mejoras)
    que: str
    borrador: str                  # «A», «C» o «nuevo» (paso 5: sin borrador)
    origen: str                    # fichero y función del borrador, con sus líneas
    hacer: Callable[[], np.ndarray]
    nivel_db: Optional[float]      # el pico (dBFS) que el borrador le daba en su mezcla; None si no hay dato
    nivel_nota: str = ""
    piso: str = "abajo"
    tono: str = ""
    bucle: bool = False
    alternativa: bool = False
    nota: str = ""


def _db(lineal: float) -> float:
    return round(20.0 * np.log10(lineal), 1)


NO_VARIA = "no: igual cada vez (regla 4)"
VARIA_7 = "sí, ±7 % (lo que le ponía el borrador C a este)"
VARIA_6 = "sí, ±6 % (lo que le ponía el borrador C a las palas)"
VARIA_5 = "sí, ±5 % (lo que le ponía el borrador C al cascabel)"
VARIA_SIN = "sí, sin cifra en el borrador (a decidir)"
ES_NOTA = "no: cada uno es una nota y variarlo la desafina"
ES_BUCLE = "no se aplica (bucle)"


def especificacion(ruta_cascabel_2: Path, con_alternativas: bool = True) -> list:
    A_ = "A"
    C_ = "C"
    L = []

    def s(**kw):
        L.append(Sonido(**kw))

    # ------------------------------------------------------------------ PASO 2: la campana y la vela
    s(nombre="carga", paso=2, borrador=A_, piso="en medio", tono=NO_VARIA,
      que="Golpe de carga: bronce apagado con la mano, 0,35 s de golpe y su sala, igual cada vez",
      origen="campana_manda.py · sa_badajo_sordo(0) (285-293) · banco `badajo_0` (436-480)",
      hacer=partial(_a, "badajo0", lambda rng: sa_badajo_sordo(0, rng), 0.26, 0.20, 0.05), nivel_db=_db(0.26))
    s(nombre="soga_tensa", paso=2, borrador=C_, piso="en medio", tono=NO_VARIA,
      que="La soga que se tensa (campana lista y se entra en un raíl que la toca), 0,9 s",
      origen="muestra_cripta.py · sc_soga_tensa (355-365) · banco (567-614)",
      hacer=partial(_c, sc_soga_tensa, -13.0), nivel_db=-13.0)
    s(nombre="rail_fallado", paso=2, borrador=A_, piso="en medio", tono=NO_VARIA,
      que="Raíl fallado con la campana lista: la soga que resbala y el golpe de piedra",
      origen="campana_manda.py · sa_cuerda_floja (274-282) · banco `cuerda_floja`",
      hacer=partial(_a, "cuerda", sa_cuerda_floja, 0.22, 0.12), nivel_db=_db(0.22),
      nota="D2 dice «borradores A y C»; sus palabras (una soga que resbala y un golpe de piedra) son las del A. El C, en alternativas.")
    for nombre, seg, talla in (("chorro_chico", 12, "chico: gana 12 s"), ("chorro_mediano", 24, "mediano: gana 24 s"),
                               ("chorro_grande", 48, "grande: gana 48 s")):
        s(nombre=nombre, paso=2, borrador=A_, piso="en medio", tono="no: la talla es lo que informa",
          que="Chorro de cascabeles que cae a la llama, %s" % talla,
          origen="campana_manda.py · sa_chorro(%d) (307-318) · catálogo (851-895)" % seg,
          hacer=partial(_chorro_a, seg), nivel_db=_db(0.30),
          nota=("El borrador oído tenía 12 y 48 s; 24 s es la misma función con otro número y su semilla." if seg == 24 else ""))
    for n in range(1, 6):
        niv = {1: -27.0, 2: -25.0, 4: -23.0}.get(n)
        s(nombre="repique_%d" % n, paso=2, borrador=C_, piso="abajo", tono=VARIA_5,
          que="Repique que crece: %d grano%s de cascabel" % (n, "" if n == 1 else "s"),
          origen="muestra_cripta.py · sc_cascabel(%d) (444-449) · banco (567-614)" % n,
          hacer=partial(_c, partial(sc_cascabel, n), niv if niv is not None else (-24.0 if n == 3 else -22.0)),
          nivel_db=niv if niv is not None else (-24.0 if n == 3 else -22.0),
          nivel_nota="" if niv is not None else ("el borrador C solo tenía 1, 2 y 4 granos: este nivel está interpolado entre vecinos" if n == 3
                                                  else "el borrador C solo tenía 1, 2 y 4 granos: este nivel está EXTRAPOLADO (el 5 queda fuera de ellos)"),
          nota="D2 dice «borradores A y C»: se usa el C por regla (misma función para cualquier número de granos)."
               + ("" if n in (1, 2, 4) else " Con %d granos el borrador no tenía fichero suelto ni nivel." % n))
    s(nombre="pozo", paso=2, borrador=A_, piso="en medio", tono=NO_VARIA,
      que="Perder la bola: tres golpes de piedra que se alejan pozo abajo",
      origen="campana_manda.py · sa_foso (321-329) · banco `foso`",
      hacer=partial(_a, "foso", sa_foso, 0.42, 0.40, 0.05), nivel_db=_db(0.42),
      nota="D2 dice «borradores A y C»; «tres golpes de piedra que se alejan» es el A. El C (aire que cae y un golpe lejano), en alternativas.")
    for nombre, g, talla in (("derrame_chico", 3, "chico: 3 granos"), ("derrame_mediano", 6, "mediano: 6 granos (el oído en la página)"),
                             ("derrame_grande", 8, "grande: 8 granos")):
        s(nombre=nombre, paso=2, borrador=A_, piso="en medio", tono=NO_VARIA,
          que="El repique que se derrama, %s" % talla,
          origen="campana_manda.py · sa_cascabel(%d, cae=True) (208-217) · catálogo (851-895)" % g,
          hacer=partial(_derrame_a, g), nivel_db=_db(0.20),
          nota=("El borrador calculaba los granos con `clip(round(cantidad/600), 2, 8)`; 3 y 8 son las tallas elegidas en el prep." if g != 6 else
                "D2 dice «borradores A y C»; «más cuantos más se pierden» es el A (el C tiene un solo tamaño, en alternativas)."))

    # ------------------------------------------------------------------ PASO 4: la mesa
    s(nombre="rail_entrar", paso=4, borrador=C_, piso="abajo", tono=VARIA_7,
      que="Entrar en un raíl: piedra, el mismo en los siete",
      origen="muestra_cripta.py · sc_rail_piedra (305-307) · banco (567-614)",
      hacer=partial(_c, sc_rail_piedra, -14.0), nivel_db=-14.0)
    s(nombre="saque", paso=4, borrador=A_, piso="abajo", tono=VARIA_SIN,
      que="El saque por el campanario: la soga que sube, SIN el tintín de bronce del borrador",
      origen="campana_manda.py · sa_campanario (256-262), con la línea del tintín quitada · banco `campanario`",
      hacer=partial(_a, "campanario", sa_campanario, 0.20, 0.14), nivel_db=_db(0.20),
      nota="Única diferencia de fórmula con el borrador: se quita `poner(y, s_incensario(SOL6, rng), 0.30, 0.5)`. Pedido por D2.")
    s(nombre="sumidero", paso=4, borrador=A_, piso="abajo", tono=VARIA_SIN,
      que="Bajar por un sumidero: un trago por un caño de piedra",
      origen="campana_manda.py · sa_sumidero (265-271) · banco (436-480)",
      hacer=partial(_a, "sumidero", sa_sumidero, 0.22, 0.25), nivel_db=_db(0.22))
    s(nombre="brasero_sin_nota", paso=4, borrador=C_, piso="abajo", tono=VARIA_7,
      que="Brasero sin nota: cuenco de hierro con chispas (la opción b de la pregunta 4)",
      origen="muestra_cripta.py · sc_brasero (243-249) · banco (567-614)",
      hacer=partial(_c, sc_brasero, -11.0), nivel_db=-11.0)
    s(nombre="incensario_sin_nota", paso=4, borrador=C_, piso="abajo", tono=VARIA_7,
      que="Incensario sin nota: cadenilla y cuenco pequeño (la opción b de la pregunta 4)",
      origen="muestra_cripta.py · sc_incensario (259-265) · banco (567-614)",
      hacer=partial(_c, sc_incensario, -15.0), nivel_db=-15.0)
    for nombre, nota_, f, idx, pos in (("brasero_afinado_re4", "re4", RE4, 0, "BRASEROS[0]"),
                                       ("brasero_afinado_la4", "la4", LA4, 1, "BRASEROS[1]"),
                                       ("brasero_afinado_fa4", "fa4", FA4, 2, "BRASEROS[2]")):
        s(nombre=nombre, paso=4, borrador=A_, piso="abajo", tono=ES_NOTA,
          que="Brasero afinado en %s (la opción a de la pregunta 4)" % nota_,
          origen="campana_manda.py · sa_brasero(%s) (136-146) · banco `brasero_%d_0` (436-480)" % (pos, idx),
          hacer=partial(_a, "brasero%d0" % idx, partial(sa_brasero, f), 0.30, 0.10), nivel_db=_db(0.30))
    for nombre, nota_, f, idx, pos in (("incensario_afinado_sol5", "sol5", SOL5, 0, "INCENSARIOS[0]"),
                                       ("incensario_afinado_re6", "re6", RE6, 1, "INCENSARIOS[1]"),
                                       ("incensario_afinado_do6", "do6", DO6, 2, "INCENSARIOS[2]")):
        s(nombre=nombre, paso=4, borrador=A_, piso="abajo", tono=ES_NOTA,
          que="Incensario afinado en %s (la opción a de la pregunta 4)" % nota_,
          origen="campana_manda.py · sa_incensario(%s) (149-158) · banco `incensario_%d_0` (436-480)" % (pos, idx),
          hacer=partial(_a, "incens%d0" % idx, partial(sa_incensario, f), 0.22, 0.14), nivel_db=_db(0.22))
    s(nombre="lapida", paso=4, borrador=A_, piso="abajo", tono=VARIA_SIN,
      que="Lápida: piedra, corto",
      origen="campana_manda.py · sa_lapida (128-133) · banco `lapida_0`",
      hacer=partial(_a, "lapida0", sa_lapida, 0.32, 0.12), nivel_db=_db(0.32))
    s(nombre="escudo", paso=4, borrador=A_, piso="abajo", tono=VARIA_SIN,
      que="Escudo: chapa, corto",
      origen="campana_manda.py · sa_escudo (161-165) · banco `escudo_0`",
      hacer=partial(_a, "escudo0", sa_escudo, 0.26, 0.12), nivel_db=_db(0.26))
    s(nombre="exvoto", paso=4, borrador=A_, piso="abajo", tono=VARIA_SIN,
      que="Exvoto: hojalata, corto",
      origen="campana_manda.py · sa_exvoto (168-171) · banco `exvoto_0`",
      hacer=partial(_a, "exvoto0", sa_exvoto, 0.18, 0.14), nivel_db=_db(0.18))
    s(nombre="banco_completo", paso=4, borrador=A_, piso="abajo", tono=VARIA_SIN,
      que="Banco completo: una losa que se arrastra y cae (la misma para los tres bancos)",
      origen="campana_manda.py · sa_losa(rng, largo=0.14, grande=False) (332-343) · banco `banco_lapidas`",
      hacer=partial(_a, "bancolap", partial(sa_losa, largo=0.14, grande=False), 0.40, 0.25, 0.05), nivel_db=_db(0.40),
      nota="D2 dice «borradores A y C»; «una losa que se arrastra y cae» es `sa_losa` del A (su banco de lápidas), aquí para los tres bancos. El C (`sc_losa`), en alternativas.")
    s(nombre="sarcofago", paso=4, borrador=A_, piso="abajo", tono=VARIA_SIN,
      que="Sarcófago: la losa grande, con toda la sala",
      origen="campana_manda.py · sa_losa(rng) grande (332-343) · banco `sarcofago`",
      hacer=partial(_a, "sarcofago", sa_losa, 0.50, 0.35, 0.08), nivel_db=_db(0.50))
    s(nombre="relicario", paso=4, borrador=A_, piso="abajo", tono=VARIA_SIN,
      que="Relicario: cristal y metal fino",
      origen="campana_manda.py · sa_relicario (346-352) · banco `relicario`",
      hacer=partial(_a, "relicario", sa_relicario, 0.24, 0.30), nivel_db=_db(0.24))
    s(nombre="goma", paso=4, borrador=C_, piso="abajo", tono=VARIA_7,
      que="Goma: soga tensa (hoy es muda)",
      origen="muestra_cripta.py · sc_soga (268-275) · banco `soga` (567-614)",
      hacer=partial(_c, sc_soga, -15.0), nivel_db=-15.0,
      nota="D2 dice «borradores A y C»: C por regla.")
    s(nombre="poste", paso=4, borrador=C_, piso="abajo", tono=VARIA_7,
      que="Poste: un «tic» mínimo (hoy es mudo)",
      origen="muestra_cripta.py · sc_poste (278-282) · banco (567-614)",
      hacer=partial(_c, sc_poste, -23.0), nivel_db=-23.0,
      nota="D2 dice «borradores A y C»: C por regla.")
    s(nombre="torno", paso=4, borrador=C_, piso="abajo", tono=VARIA_7,
      que="Torno: carraca de madera (hoy es mudo)",
      origen="muestra_cripta.py · sc_torno (285-293) · banco (567-614)",
      hacer=partial(_c, sc_torno, -16.0), nivel_db=-16.0,
      nota="D2 dice «borradores A y C»: C por regla.")
    s(nombre="lanzador", paso=4, borrador=A_, piso="abajo", tono=VARIA_SIN,
      que="Lanzador: golpe de madera (hoy es mudo)",
      origen="campana_manda.py · sa_lanzador (369-371) · banco `lanzador`",
      hacer=partial(_a, "lanzador", sa_lanzador, 0.22, 0.05), nivel_db=_db(0.22))
    if ruta_cascabel_2.exists():
        pico_fichero = float(np.max(np.abs(_leer_mono(ruta_cascabel_2))))
        s(nombre="bola_nueva", paso=4, borrador=A_, piso="abajo", tono=VARIA_SIN,
          que="Bola nueva: un cascabel flojo (el «cálido» elegido en agosto, del 2D)",
          origen="campana_manda.py:505 y :786-787 · NO es síntesis: lee assets/sonido_pruebas/cascabel_2.wav de la 3D",
          hacer=partial(_bola_nueva_a, ruta_cascabel_2), nivel_db=round(_db(pico_fichero) - 16.0, 1),
          nivel_nota="el borrador lo ponía a -16 dB sobre el fichero",
          nota="Fichero de la 3D, solo lectura. Si cambia, este sonido cambia con él.")
    else:
        print("AVISO: no existe %s: se salta `bola_nueva`" % ruta_cascabel_2)
    s(nombre="caida_rail", paso=4, borrador=C_, piso="abajo", tono=VARIA_SIN,
      que="Caída de un raíl: aire y golpe de piedra al final",
      origen="muestra_cripta.py · sc_caida (397-405) · banco (567-614)",
      hacer=partial(_c, sc_caida, -10.0), nivel_db=-10.0,
      nota="D2 dice «borradores A y C»: C por regla. El A, en alternativas/.")
    s(nombre="pala_pulsar", paso=4, borrador=A_, piso="abajo", tono=VARIA_6,
      que="Pulsar una pala: una palanca de madera, muy floja (70 por minuto)",
      origen="campana_manda.py · sa_palanca (198-200) · banco `palanca_0`",
      hacer=partial(_a, "palanca0", sa_palanca, 0.07, 0.0), nivel_db=_db(0.07),
      nota="D2 dice «borradores A y C»; «una palanca» es `sa_palanca` del A. El C (`sc_pala`), en alternativas. Lo decidido el 10-dic: suena al pulsar, como hoy.")
    s(nombre="aire_sala_bucle", paso=4, borrador=C_, piso="abajo (fondo, por debajo de todo)", tono=ES_BUCLE, bucle=True,
      que="El aire de la sala: rumor sin nota, muy flojo (BUCLE de 16 s)",
      origen="muestra_cripta.py · aire (523-534) con `_lfo` (517-520) · usado en `fondo` (683-708)",
      hacer=_bucle_aire, nivel_db=-36.0, nivel_nota="rms -36 por canal (no pico); en mono (media de los dos canales) sale -39,0, así que para sonar como el borrador el fichero baja 22,9 dB",
      nota="Enlaza solo: el ruido va filtrado por Fourier, que es periódico. Largo del bucle elegido aquí, no en el borrador.")
    s(nombre="llama_bucle", paso=4, borrador=C_, piso="abajo (fondo, por debajo de todo)", tono=ES_BUCLE, bucle=True,
      que="La llama del cirio: aleteo y chasquidos de mecha, solo con la vela encendida (BUCLE de 10 s)",
      origen="muestra_cripta.py · llama (537-553) · usado en `fondo` (683-708)",
      hacer=_bucle_llama, nivel_db=-38.0, nivel_nota="rms -38 antes de repartirla a la izquierda (no pico); en mono sale -41,2, así que para sonar como el borrador el fichero baja 22,6 dB",
      nota="La llama «floja» (vela baja, con temblor) del borrador no se genera: D2 pide una sola llama.")

    # ------------------------------------------------------------------ PASO 5: las mejoras (22-dic)
    for nombre, onda, sala_a, cola, que in (
            ("oferta_abierta", sm_oferta, 0.25, 0.9, "Se encienden los sitios: tres llamas con su nota (re, sol, la), que avisan y llaman"),
            ("mejora_cogida", sm_mejora, 0.22, 0.9, "Se coge una mejora: un cierre de hierro y piedra, y un acorde mayor que se abre"),
            ("brasero_seguido", sm_brasero, 0.10, 0.4, "Un brasero seguido: hierro que canta en la4 (el juego lo sube de tono con cada uno)"),
            ("fila_de_huesos", sm_huesos, 0.16, 0.8, "La fila de lápidas entera: huesos secos que caen sobre la losa"),
            ("gota_sube", sm_gota_sube, 0.12, 0.6, "Una fila da vela: una gota que sube y la llama que se aviva"),
            ("gota_no_cabe", sm_no_cabe, 0.08, 0.4, "La vela está llena: la gota no cabe, dos toques sordos"),
            ("mision_cumplida", sm_mision, 0.25, 1.0, "Misión cumplida: la hoja que se pasa, el sello y dos campanillas"),
            ("cera_ganada", sm_cera, 0.10, 0.4, "Una cera ganada: una gota dura en un platillo de estaño (el juego la repite una vez por cera)"),
            ("tercera_campanada", sm_tercera, 0.25, 1.0, "La tercera campanada: tres golpes de badajo, cada uno más fuerte"),
            ("cuenco_lleno", sm_cuenco_lleno, 0.20, 0.9, "El cuenco se llena: gotas que suben y el bronce que se queda cantando"),
            ("cuenco_gastado", sm_cuenco_gastado, 0.15, 0.6, "El cuenco se gasta: el mismo bronce, tapado, y el agua que se va"),
            ("fuelle_sopla", sm_fuelle, 0.10, 0.4, "El fuelle: una entrada carga de más; un soplido corto de cuero, sin nota"),
            ("pabilo_guarda", sm_pabilo, 0.12, 0.4, "El pabilo: la llama se encoge y se calla mientras la bola va por un raíl")):
        s(nombre=nombre, paso=5, borrador="nuevo", piso="en medio", tono=NO_VARIA, que=que,
          origen="`%s`, compuesto el 22-dic con las piezas de los dos borradores" % onda.__name__,
          hacer=partial(_m, nombre, onda, sala_a, cola), nivel_db=None,
          nota="Sin borrador y sin oír. Su volumen, en `AJUSTES_MEJORAS`.")

    if not con_alternativas:
        return L

    # ------------------------------------------------------------------ ALTERNATIVAS: el otro borrador de los «A y C»
    def alt(**kw):
        L.append(Sonido(alternativa=True, **kw))

    alt(nombre="rail_fallado__c", paso=2, borrador=C_, piso="en medio", tono=NO_VARIA,
        que="Raíl fallado, borrador C: piedra que rueda, cadenilla y un golpe",
        origen="muestra_cripta.py · sc_rail_falla (339-352) · banco (567-614)",
        hacer=partial(_c, sc_rail_falla, -12.0), nivel_db=-12.0)
    for n in range(1, 6):
        alt(nombre="repique_%d__a" % n, paso=2, borrador=A_, piso="abajo", tono=VARIA_5,
            que="Repique que crece, borrador A: %d grano%s" % (n, "" if n == 1 else "s"),
            origen="campana_manda.py · sa_cascabel(%d) (208-217) · banco `cascabel_%d_0`" % (n, n),
            hacer=partial(_a, "cascabel%d0" % n, partial(sa_cascabel, n), 0.07 + 0.012 * n, 0.10),
            nivel_db=_db(0.07 + 0.012 * n))
    alt(nombre="pozo__c", paso=2, borrador=C_, piso="en medio", tono=NO_VARIA,
        que="Pozo, borrador C: cae por un pozo y no llega a un suelo cercano",
        origen="muestra_cripta.py · sc_pozo (380-394) · banco (567-614)",
        hacer=partial(_c, sc_pozo, -9.0), nivel_db=-9.0)
    alt(nombre="derrame__c", paso=2, borrador=C_, piso="en medio", tono=NO_VARIA,
        que="Derrame, borrador C: cascabeles que caen y se apagan (11 granos, un solo tamaño)",
        origen="muestra_cripta.py · sc_derrame (452-458) · banco (567-614)",
        hacer=partial(_c, sc_derrame, -15.0), nivel_db=-15.0)
    alt(nombre="banco_completo__c", paso=4, borrador=C_, piso="abajo", tono=VARIA_SIN,
        que="Banco completo, borrador C: una losa que se arrastra y cae (una sola)",
        origen="muestra_cripta.py · sc_losa (219-232) · banco (567-614)",
        hacer=partial(_c, sc_losa, -8.0), nivel_db=-8.0)
    for nombre, rng_n, fn, pico_, sala_, fund in (("banco_completo__a_escudos", "reja", sa_reja, 0.34, 0.25, 0.02),
                                                  ("banco_completo__a_exvotos", "carillon", sa_carillon_exvotos, 0.22, 0.25, 0.02)):
        alt(nombre=nombre, paso=4, borrador=A_, piso="abajo", tono=VARIA_SIN,
            que="Banco completo, borrador A: %s" % nombre.split("_a_")[1],
            origen="campana_manda.py · banco `%s`" % ("banco_" + nombre.split("_a_")[1]),
            hacer=partial(_a, rng_n, fn, pico_, sala_, fund), nivel_db=_db(pico_))
    alt(nombre="goma__a", paso=4, borrador=A_, piso="abajo", tono=VARIA_SIN,
        que="Goma, borrador A: soga tensa que da un latigazo",
        origen="campana_manda.py · sa_goma (174-179) · banco `goma_0`",
        hacer=partial(_a, "goma0", sa_goma, 0.24, 0.08), nivel_db=_db(0.24))
    alt(nombre="poste__a", paso=4, borrador=A_, piso="abajo", tono=VARIA_SIN,
        que="Poste, borrador A",
        origen="campana_manda.py · sa_poste (182-185) · banco `poste_0`",
        hacer=partial(_a, "poste0", sa_poste, 0.10, 0.08), nivel_db=_db(0.10))
    alt(nombre="torno__a", paso=4, borrador=A_, piso="abajo", tono=VARIA_SIN,
        que="Torno, borrador A: la carraca de madera (`matraca`)",
        origen="campana_manda.py · sa_matraca (188-195) · banco `matraca`",
        hacer=partial(_a, "matraca", sa_matraca, 0.20, 0.10), nivel_db=_db(0.20))
    alt(nombre="bola_nueva__c", paso=4, borrador=C_, piso="abajo", tono=VARIA_SIN,
        que="Bola nueva, borrador C: dos golpes de madera (no es un cascabel)",
        origen="muestra_cripta.py · sc_bola_nueva (418-425) · banco (567-614)",
        hacer=partial(_c, sc_bola_nueva, -16.0), nivel_db=-16.0)
    alt(nombre="caida_rail__a", paso=4, borrador=A_, piso="abajo", tono=VARIA_SIN,
        que="Caída de un raíl, borrador A",
        origen="campana_manda.py · sa_caida (374-379) · banco `caida`",
        hacer=partial(_a, "caida", sa_caida, 0.34, 0.20), nivel_db=_db(0.34))
    alt(nombre="pala_pulsar__c", paso=4, borrador=C_, piso="abajo", tono=VARIA_6,
        que="Pulsar una pala, borrador C: golpe de madera con chasquido y su sala corta",
        origen="muestra_cripta.py · sc_pala (196-201) · banco `pala` (567-614)",
        hacer=partial(_c, sc_pala, -21.0), nivel_db=-21.0)
    return L


# ======================================================================================
# Acabar y escribir
# ======================================================================================


def acabar_final(x: np.ndarray, bucle: bool = False) -> np.ndarray:
    """Pico a -3 dBFS. Y, salvo en los bucles, final en cero (ver el punto 3 de la cabecera)."""
    y = x / float(np.max(np.abs(x))) * (PICO_ENTERO / 32768.0)
    if not bucle:
        if abs(y[-1]) * 32767.0 >= UMBRAL_FINAL:
            nf = min(len(y) // 2, int(FUNDIDO_FINAL * FS))
            y[len(y) - nf:] *= 0.5 * (1.0 + np.cos(np.pi * np.arange(nf) / nf))
        y[-1] = 0.0
    return y


def a_bytes(x: np.ndarray) -> bytes:
    return np.round(np.clip(x, -1.0, 1.0) * 32767.0).astype("<i2").tobytes()


def escribir(ruta: Path, x: np.ndarray) -> None:
    ruta.parent.mkdir(parents=True, exist_ok=True)
    with wave.open(str(ruta), "wb") as w:
        w.setnchannels(1)
        w.setsampwidth(2)
        w.setframerate(FS)
        w.writeframes(a_bytes(x))


def medidas(y: np.ndarray) -> tuple:
    q = np.round(y * 32767.0) / 32767.0
    pico = 20.0 * np.log10(max(1e-9, float(np.max(np.abs(q)))))
    rms = 20.0 * np.log10(max(1e-9, float(np.sqrt(np.mean(q * q)))))
    return len(y) / FS, pico, rms


def escuchar(sonidos: list, ruta: Path) -> float:
    """Los principales, 1 s de silencio entre ellos (sin bucles: esos duran más de 10 s)."""
    hueco = np.zeros(FS)
    trozos = []
    for sn, y in sonidos:
        if sn.alternativa or sn.bucle:
            continue
        trozos += [y, hueco]
    todo = np.concatenate(trozos)
    escribir(ruta, todo)
    return len(todo) / FS


# ======================================================================================
# La tabla en markdown
# ======================================================================================

TEXTO_TABLA_1 = """# Los sonidos nuevos de la cripta (pasos 2 y 4): tabla

Generada por `sonidos_cripta.py --tabla`. **Nadie ha oído nada de esto.** Cada sonido (salvo los de las
mejoras, el paso 5, que no tienen borrador) sale del borrador que
Daniel oyó en la página «La cripta, de oído»: el código de síntesis está copiado, no «mejorado».

- **Fichero:** `cripta3d/una_noche/sonido/<nombre>.wav`; las alternativas, en la carpeta de `--alternativas`, fuera del repo.
  44100 Hz, mono, 16 bits, pico a -3 dBFS.
- **Borrador:** A es lo que la página llama «Borrador 2» (`campana_manda.py`); C es el «Borrador 1» (`muestra_cripta.py`).
  La regla seguida (encargo del 11-dic): la columna «De dónde sale» de D2; si dice «A y C», el borrador que describen sus
  palabras (pozo, derrame, raíl fallado, banco completo y pala: el A), y si no las distinguen, el C. El otro va a las alternativas.
- **Pico del borrador:** el pico (dBFS) que el borrador le daba en su mezcla. El fichero va a -3 dBFS, así que, para que suene
  en el juego como en el borrador, hay que bajarlo (pico del borrador + 3) dB. En los dos bucles el dato es el nivel RMS.
- **RMS:** nivel medio del fichero entero, en dBFS (con el silencio y la cola incluidos).
- **Piso:** regla 1 de «Contra el barullo» (arriba: campanadas, hora y alba; en medio: lo que enseña; abajo: lo que acompaña).
  Lo he asignado yo por esa regla: D2 solo cita sonido a sonido los de en medio (carga, campanilla, soga, pozo, derrame).
  El chorro y el raíl fallado los pongo en medio porque informan.
- **Variar el tono:** regla 4 (lo que se aprende suena igual cada vez; lo que no informa varía un poco). Las cifras son
  las que usaban los borradores en su mezcla de ejemplo (`vario`), no una decisión.

## Los sonidos que usará el juego
"""

TEXTO_TABLA_2 = """
## Alternativas: el otro borrador de los «A y C»

D2 dice «borradores A y C» en estos y la página enseñó los dos: aquí está el que no se usa, para poder elegir de oído sin
volver a generar nada.
"""

TEXTO_TABLA_3 = """
## Lo que la propuesta pide y no tiene borrador (no se ha inventado nada)

- **El sonido «tapado» para la CATACUMBA y los túneles** (D2, «Los raíles»): «sin agudos y con más sala. Es idea nuestra». No hay
  borrador. (El borrador A solo tenía una versión con `banda(y, 0, 1800)` dentro de la voz de bronce del CATACUMBA, que ya no se propone.)
- **Un sonido de rodar para la bola** bajo tierra, que pide el rumbo: D2 dice que no se propone.
- **La campanilla de «lista», repetida:** no se genera; la reutiliza el juego (el `esquila_armada.wav` de la demo).
- **Completar un raíl que da puntos:** mudo, por decisión del 10-dic. No hay fichero.
- **El chasquido de la pala que le da a la bola:** no se genera, por decisión del 10-dic (las palas suenan al pulsar, como hoy).
- **La llama «floja» de la vela baja y la nota larga:** el borrador C las tenía, D2 no las pide.
- **El aire «de arriba» (más fino, para el piso alto):** el borrador C lo usaba en su noche de ejemplo; D2 pide un solo aire.

## Lo que cambia respecto a los borradores (todo lo demás es copia tal cual; `comprobar_salida.txt` lo demuestra)

- Mono (media de los dos canales) y pico a -3 dBFS, como los once de la demo.
- Fundido de 25 ms al final y última muestra a 0 en los sonidos que el borrador cortaba en seco al acabar su cola de sala
  (34 de los 58 ficheros; el peor, `sumidero`, acababa a unos -49 dBFS). Es lo único que se toca de la onda.
- `saque`: sin el tintín de bronce del borrador (lo pide D2).
- Los dos bucles, con el largo elegido aquí y no el de 45 s del borrador.

## Lo que se ha tenido que decidir al montarlo (apuntado en el informe, «Para preguntar»)

- Tallas del chorro: 12, 24 y 48 s ganados (el borrador solo oyó 12 y 48). Tallas del derrame del A: 3, 6 y 8 granos.
- Largos de los bucles: 16 s (aire) y 10 s (llama).
- Niveles de `repique_3` (-24) y `repique_5` (-22): el borrador C no tenía esos números.
- La bola nueva sale de un fichero de la 3D, no de síntesis.
"""


def escribir_tabla(ruta: Path, sonidos: list) -> None:
    def fila(sn: Sonido, y: np.ndarray) -> str:
        dur, pico, rms = medidas(y)
        if sn.nivel_db is None:
            nivel = "—"
        else:
            nivel = "%+.1f" % sn.nivel_db
        if sn.nivel_nota:
            nivel += " (%s)" % sn.nivel_nota
        origen = sn.origen
        return "| `%s` | %s | %s: %s | %.2f | %.1f | %.1f | %s | %s | %s | %s |" % (
            sn.nombre + ".wav", sn.que, sn.borrador, origen, dur, pico, rms, nivel, sn.piso, sn.tono, sn.nota or "—")

    cab = ("| Fichero | Qué es | Borrador: de dónde sale (fichero · función y líneas) | Dura (s) | Pico (dBFS) | RMS (dBFS) |"
           " Pico del borrador (dB) | Piso | ¿Variar el tono? | Nota |\n|---|---|---|---:|---:|---:|---|---|---|---|")
    partes = [TEXTO_TABLA_1, "### Paso 2: la campana y la vela", cab]
    partes += [fila(sn, y) for sn, y in sonidos if not sn.alternativa and sn.paso == 2]
    partes += ["", "### Paso 4: la mesa y la sala", cab]
    partes += [fila(sn, y) for sn, y in sonidos if not sn.alternativa and sn.paso == 4]
    partes += ["", "### Paso 5: las mejoras (22-dic, sin borrador)", cab]
    partes += [fila(sn, y) for sn, y in sonidos if not sn.alternativa and sn.paso == 5]
    alts = [(sn, y) for sn, y in sonidos if sn.alternativa]
    if alts:
        partes += [TEXTO_TABLA_2, cab]
        partes += [fila(sn, y) for sn, y in alts]
    partes += [TEXTO_TABLA_3]
    ruta.parent.mkdir(parents=True, exist_ok=True)
    ruta.write_text("\n".join(partes) + "\n", encoding="utf-8")


# ======================================================================================


def main() -> None:
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("--listar", action="store_true", help="solo dice qué hay y cuánto dura")
    ap.add_argument("--salida", default=str(SALIDA), help="carpeta de los wav (por defecto, la del juego)")
    ap.add_argument("--pasos", default=",".join(str(p) for p in PASOS_EN_EL_JUEGO),
                    help="qué pasos generar (por defecto, los que usa el juego)")
    ap.add_argument("--alternativas", default="", help="carpeta FUERA del repo para el otro borrador de los «A y C» ('' = no)")
    ap.add_argument("--tabla", default="", help="escribe la tabla de sonidos (markdown) en esta ruta")
    ap.add_argument("--escuchar", default="", help="dónde dejar el wav para oírlos de seguido ('' = no)")
    ap.add_argument("--cascabel-2", default=str(CASCABEL_2), help="el cascabel_2.wav de la 3D, para la bola nueva")
    a = ap.parse_args()

    pasos = tuple(int(p) for p in a.pasos.split(",") if p.strip() != "")
    carpeta = Path(a.salida).resolve()
    alternativas = Path(a.alternativas).resolve() if a.alternativas else None
    dentro = lambda r: r == REPO or REPO in r.parents
    # En el repo, solo lo que el juego usa: ni otros pasos ni alternativas.
    if dentro(carpeta) and pasos != PASOS_EN_EL_JUEGO:
        sys.exit("Los pasos %s no los usa el juego (usa %s): genéralos con --salida fuera del repo."
                 % (pasos, PASOS_EN_EL_JUEGO))
    if alternativas is not None and dentro(alternativas):
        sys.exit("Las alternativas van fuera del repo: %s está dentro." % alternativas)
    spec = [sn for sn in especificacion(Path(a.cascabel_2), alternativas is not None) if sn.paso in pasos]
    sonidos = []
    for sn in spec:
        sonidos.append((sn, acabar_final(sn.hacer(), sn.bucle)))
    for sn, y in sonidos:
        print("%-28s %7.3f s%s" % (sn.nombre, len(y) / FS, "  (alternativa)" if sn.alternativa else ""))
    if a.listar:
        return
    for sn, y in sonidos:
        escribir((alternativas if sn.alternativa else carpeta) / (sn.nombre + ".wav"), y)
    print("escritos %d wav en %s%s" % (len(sonidos), carpeta,
                                      (" y %s" % alternativas) if alternativas is not None else ""))
    if a.tabla:
        escribir_tabla(Path(a.tabla), sonidos)
        print("tabla: %s" % a.tabla)
    if a.escuchar:
        print("escuchar: %s (%.1f s)" % (a.escuchar, escuchar(sonidos, Path(a.escuchar))))


if __name__ == "__main__":
    main()

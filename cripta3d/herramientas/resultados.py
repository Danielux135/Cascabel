#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""LA HOJA DE RESULTADOS de la prueba de CRIPTA.

Lee lo que el juego ha apuntado mientras se jugaba (un fichero por sesión, en
`<repo>/../cascabel-prueba/`) y escribe una hoja en castellano llano que dice
qué ha salido y qué significa:

    python cripta3d/herramientas/resultados.py [carpeta] [--abrir] [--salida carpeta]

Escribe `RESULTADOS.html` (un fichero solo, con su estilo dentro) y
`RESULTADOS.md` en la carpeta de salida (por defecto, la misma que lee) e
imprime un resumen corto. Con `--abrir`, abre la hoja en el navegador.

Solo usa la biblioteca estándar de Python 3.

LAS REGLAS NUEVAS. Para saber «lo que saca» cada uno, los sucesos de cada tramo
se pasan por la campana nueva de `RUMBO.md` (3.2), escrita otra vez aquí, sin
la vela: es la misma cuenta que `cripta3d/prueba/noche.gd` y que la clase
`Motor` de la medida (variante «a», 2,1 entradas limpias, sin dones). La cuenta
empieza de cero en cada tramo, y lo que se queda en la campana al acabar el
tramo no cuenta como sacado.

CADA MESA VA APARTE. La cabecera `# mesa=` dice qué mesa se jugó (sin ella, la
de CRIPTA); las sesiones de mesas distintas no se juntan en ninguna cuenta. Con
las líneas `# pieza=` y `# campo=` y los sucesos `pos` (dónde está la bola cada
0,25 s) la hoja dice qué piezas usa la bola y dónde pasa el tiempo.

UNA NOCHE VA APARTE. Las grabaciones de la demo (`cripta3d/una_noche/`) llevan
`# juego=una_noche` en la cabecera y no entran en nada de lo anterior: salen en
su propio apartado, «UNA NOCHE», con lo que el juego apuntó y sin rehacer
ninguna regla. Sin grabaciones de la demo, la hoja sale como antes, letra a
letra.

Las palabras de la hoja están pensadas para quien no ha seguido la
investigación: nada de jerga sin explicar.
"""
import argparse
import datetime
import html
import math
import os
import statistics
import sys
from collections import Counter

# ----------------------------------------------------------------- los números

# Lo que suma cada golpe al repique (los puntos base de `cripta_3d.gd`).
GOLPES = {"bumper": 100, "sling": 30, "diana": 250, "banco": 2500, "torno": 80}
SARCOFAGO = 5000.0
# Los cuatro raíles que pagan, y lo que pagan al completarlos.
TIROS = {"orbita": 1500, "cometa": 1200, "estacion": 1500, "gusano": 800}
CUATRO = tuple(TIROS)
ROTULO = {"orbita": "GALERÍA", "cometa": "TOBOGÁN", "estacion": "CORO",
          "gusano": "CATACUMBA", "lanzadera": "CAMPANARIO", "bajada": "ESCALERA"}
ORDEN_RAILES = ("lanzadera", "orbita", "cometa", "estacion", "gusano", "bajada")
# La velocidad de escape de cada raíl (`prueba3d/mesa_orbita.gd`; los llanos
# usan `carga_escape_llano` = 900). Solo hace falta si un fichero viejo no trae
# el `ratio2` en la columna c.
ESCAPE = {"lanzadera": 900.0, "orbita": 950.0, "cometa": 1000.0, "estacion": 1000.0,
          "bajada": 900.0, "gusano": 900.0}

CARGA_ENTRADAS = 2.1    # entradas limpias que llenan la campana
SONANDO = 4.0           # s tras un toque en los que no carga
DERRAME = 0.5           # parte del repique que se pierde al perder la bola
PRECIO_HORA_1 = 250.0   # repique que vale un segundo de vela en la hora 1
ANIMAS_HORA = 180.0     # segundos de vela ganados que pide cada hora

# Con qué se compara (lo medido con los jugadores automáticos, RUMBO.md 2.1 y 6).
VIDA_MINIMA = 8.0
DRENAJES_PREVISTOS = 4.7
DRENAJES_POCOS = 3.7
REPIQUE_PREVISTO = 19661.0
REPIQUE_MUCHO = 24576.0
HUECO_CAMPANA_MAX = 30.0
CUNA_MAX = 20.0
HUECO_MUERTO = 10.0
DUELO_VERDE = 0.60
DUELO_ROJO = 0.80
DUELO_CORTE_VARIAS = 0.70
# Lo que baila sola la cifra del duelo con tres pares de tramos de 5 min: con el
# MISMO jugador automático en los seis tramos (que tendría que dar 100 %) salió
# 92 % (apuntando 99.685 · 111.505 · 92.552; aporreando 84.523 · 99.505 ·
# 94.738). Un resultado a menos de esto de un corte no se pinta de verde ni de
# rojo. El margen va con la raíz de lo jugado: 10 puntos con quince minutos de
# cada forma, menos con más, y MÁS con menos (un solo par de 5 min baila unos
# 17 puntos). Y por debajo de dos tramos completos de cada forma no se da color:
# el mismo jugador automático, con un par de 30 s, llegó a dar 26 % «en verde».
DUELO_MARGEN = 0.10
DUELO_PARES_MARGEN = 3
DUELO_MINUTOS_MARGEN = 15.0   # tres tramos de 5 min de cada forma: con eso se midió el 92 %
DUELO_MINUTOS_MINIMOS = 8.0   # dos tramos de 5 min, quitadas las esperas en el saque
DUELO_PARES_MINIMOS = 2
COMPLETO = 0.90          # un tramo con menos del 90 % de su tiempo no entra en el duelo
POCAS_BOLAS = 10
POCOS_TOQUES = 5
PAGAN = ("bumper", "sling", "diana", "banco", "torno", "plat_in")
MISMO_TIRO = 0.3         # s: los contactos con la pala separados por esto o menos son el mismo tiro

# Lo que usa la bola: menos de una vez por minuto es «casi no se usa».
CASI_NADA = 1.0
CELDA = 20.0             # px de mesa de cada celda del mapa de calor
PASO_POS = 0.25          # s de juego entre dos «pos»
MESA_POR_DEFECTO = "cripta"

VERDE, AMBAR, ROJO, GRIS = "verde", "ambar", "rojo", "gris"
NOMBRE_ESTADO = {VERDE: "BIEN", AMBAR: "OJO", ROJO: "MAL", GRIS: "SIN DATOS"}


# ----------------------------------------------------------------- utilidades

def num(x, d=0):
    """Un número a la española: 19.661 · 10,3."""
    if x is None or (isinstance(x, float) and (math.isnan(x) or math.isinf(x))):
        return "—"
    if d == 0:
        return f"{x:,.0f}".replace(",", ".")
    return f"{x:,.{d}f}".replace(",", "X").replace(".", ",").replace("X", ".")


def pct(x, d=0):
    if x is None:
        return "—"
    return num(100.0 * x, d) + " %"


def mmss(seg):
    seg = max(0, int(round(seg)))
    return f"{seg // 60}:{seg % 60:02d}"


def cuantos(n, sing, plur=None):
    """«1 bola», «2 bolas», «1 vez», «3 veces»."""
    return f"{num(n)} {sing if n == 1 else (plur or sing + 's')}"


def mediana(xs):
    return statistics.median(xs) if xs else None


def cuantil(xs, p):
    if not xs:
        return None
    xs = sorted(xs)
    k = (len(xs) - 1) * p
    i = int(math.floor(k))
    j = min(i + 1, len(xs) - 1)
    return xs[i] + (xs[j] - xs[i]) * (k - i)


def flotante(s, defecto=None):
    try:
        return float(s)
    except (TypeError, ValueError):
        return defecto


def tramos(n):
    return cuantos(n, "tramo")


def nombre_tramo(clave):
    """«tramo apuntando 2», «rato a mi aire», «noche 1»."""
    n = clave[len(clave.rstrip("0123456789")):]
    m = clave[:len(clave) - len(n)]
    if m == "aire":
        return ("rato a mi aire " + n).rstrip()
    if m == "noche":
        return ("noche " + n).rstrip()
    return ("tramo " + {"apuntar": "apuntando", "aporrear": "aporreando"}.get(m, m) + " " + n).rstrip()


def de_tramo(clave):
    t = nombre_tramo(clave)
    return ("de la " if t.startswith("noche") else "del ") + t


def en_tramo(clave):
    t = nombre_tramo(clave)
    return ("en la " if t.startswith("noche") else "en el ") + t


ES_AUTOMATICO = ("AUTOMATICO", "AUTOMÁTICO", "AUTO")


def nombre_persona(p, auto=False):
    """El nombre como se lee. Las sesiones sin manos son del «Jugador automático»."""
    p = p.strip()
    if auto or p.upper() in ES_AUTOMATICO:
        if not p or p.upper() in ES_AUTOMATICO:
            return "Jugador automático"
        return f"Jugador automático (con el nombre de {p.title()})"
    return p.title() if p else "Sin nombre"


def nombre_de(P):
    return nombre_persona(P["nombre"], P.get("auto", False))


def nombre_mesa(m):
    return (m or MESA_POR_DEFECTO).upper()


def rotulo_rail(n):
    """El nombre del raíl como se lee en el juego; uno que no se conoce, en mayúsculas."""
    return ROTULO.get(n, (n or "?").replace("_", " ").strip().upper() or "?")


def orden_rail(n):
    return (ORDEN_RAILES.index(n), n) if n in ORDEN_RAILES else (len(ORDEN_RAILES), n)


# ----------------------------------------------------------------- la campana nueva

class Campana:
    """La campana nueva de RUMBO.md 3.2, sin la vela. Se le pasan los sucesos de
    un tramo en orden; apunta los toques y lo que baja en cada uno."""

    def __init__(self, carga_entradas=CARGA_ENTRADAS, sonando=SONANDO, derrame=DERRAME):
        self.ce = carga_entradas
        self.sonando_tiempo = sonando
        self.derrame = derrame
        self.repique = 0.0
        self.carga = 0.0
        self.llena_por = ""
        self.armada = False
        self.fin_sonar = -1.0e9
        self.visitas = 0
        self.toques = []          # (t, raíl, soltado)
        self.sumado = 0.0
        self.derramado = 0.0
        self.drenajes = 0

    def golpe(self, tipo):
        if tipo == "sarcofago":
            v = SARCOFAGO / (2 ** self.visitas)
            self.visitas += 1
        else:
            v = float(GOLPES.get(tipo, 0))
        self.repique += v
        self.sumado += v
        return v

    def entra(self, t, nombre, ratio2):
        if nombre == "lanzadera":
            return
        if self.armada or self.llena_por != "" or t < self.fin_sonar:
            return
        self.carga = min(self.carga + ratio2 / self.ce, 1.0)
        if self.carga >= 1.0 - 1e-9:
            self.llena_por = nombre

    def completa(self, t, nombre):
        v = float(TIROS.get(nombre, 0))
        self.repique += v
        self.sumado += v
        if self.armada and nombre in CUATRO:
            self._tocar(t, nombre)
        elif self.llena_por != "" and self.llena_por == nombre:
            self.armada = True
            self.llena_por = ""
        return v

    def falla(self, nombre):
        if self.llena_por == nombre:
            self.llena_por = ""

    def drena(self, t):
        perdido = self.repique * self.derrame
        self.repique -= perdido
        self.derramado += perdido
        self.llena_por = ""
        self.fin_sonar = -1.0e9
        self.drenajes += 1
        return perdido

    def _tocar(self, t, nombre):
        self.toques.append((t, nombre, self.repique))
        self.repique = 0.0
        self.visitas = 0
        self.armada = False
        self.carga = 0.0
        self.fin_sonar = t + self.sonando_tiempo

    def suceso(self, t, tipo, a, b, c):
        """Procesa un suceso del fichero; devuelve lo que ha sumado al repique."""
        if tipo in GOLPES:
            return self.golpe(tipo)
        if tipo == "plat_in":
            return self.golpe("sarcofago")
        if tipo == "r_in":
            r2 = flotante(c)
            if r2 is None:
                v = flotante(b)
                r2 = (v / ESCAPE.get(a, 900.0)) ** 2 if v is not None else 0.0
            self.entra(t, a, r2)
            return 0.0
        if tipo == "r_out":
            return self.completa(t, a)
        if tipo in ("r_fail", "r_dev"):
            self.falla(a)
            return 0.0
        if tipo == "drena":
            self.drena(t)
            return 0.0
        return 0.0


def horas_de(soltados, subida):
    """Horas que cumplen esos toques, con la regla de «cada hora a su precio»."""
    animas, precio, horas = 0.0, PRECIO_HORA_1, 0
    for rep in soltados:
        while rep > 0:
            falta = (ANIMAS_HORA - animas) * precio
            if rep >= falta:
                rep -= falta
                animas = 0.0
                horas += 1
                precio *= subida
            else:
                animas += rep / precio
                rep = 0
    return horas


# ----------------------------------------------------------------- leer los ficheros

class Sesion:
    def __init__(self, ruta):
        self.ruta = ruta
        self.nombre = os.path.basename(ruta)
        self.meta = {}
        self.eventos = []       # (t, tramo, tipo, a, b, c)
        self.malas = 0          # renglones que no se pueden leer (cortados)
        self.cerrada = False
        self.valida = False
        self.tramos = []
        self.piezas = []        # (tipo, x1, y1, x2, y2, extra, rótulo), de las líneas «# pieza=»
        self.piezas_malas = 0
        self.campo = None       # (x0, y0, x1, y1), de «# campo=»
        self.zonas = []         # (nombre, x0, y0, x1, y1), de las líneas «# zona=»

    @property
    def persona(self):
        return self.meta.get("persona", "").strip() or "SIN NOMBRE"

    @property
    def modo(self):
        return self.meta.get("modo", "").strip()

    @property
    def mesa(self):
        return self.meta.get("mesa", "").strip().lower() or MESA_POR_DEFECTO

    @property
    def automatico(self):
        return self.meta.get("automatico", "0").strip() == "1"

    @property
    def etiqueta(self):
        """«la sesión de Carla del 4-12 a las 12:00», para que se lea sin nombres de fichero."""
        try:
            d = datetime.datetime.strptime(self.meta.get("sesion", ""), "%Y%m%d-%H%M%S")
            cuando = f"del {d.day}-{d.month} a las {d.hour}:{d.minute:02d}"
        except ValueError:
            cuando = f"«{self.nombre}»"
        if self.automatico:
            quien = nombre_persona(self.persona, True)
            return f"la sesión del {quien[0].lower() + quien[1:]} {cuando}"
        return f"la sesión de {nombre_persona(self.persona)} {cuando}"

    @property
    def Etiqueta(self):
        e = self.etiqueta
        return e[0].upper() + e[1:]

    @property
    def subida(self):
        return flotante(self.meta.get("subida_precio"), 1.2) or 1.2


def leer_pieza(v):
    """«tipo;x1;y1;x2;y2;extra[;rótulo]» → (tipo, x1, y1, x2, y2, extra, rótulo), o
    None si no se entiende. El séptimo campo es el nombre con que se enseña la
    pieza; sin él, la pieza se llama como siempre (rótulo vacío)."""
    p = v.split(";")
    if len(p) < 5:
        return None
    nums = [flotante(x) for x in p[1:5]]
    if any(x is None for x in nums) or not p[0].strip():
        return None
    extra = p[5].strip() if len(p) > 5 else ""
    rotulo = ",".join(p[6:]).strip() if len(p) > 6 else ""
    return (p[0].strip().lower(), nums[0], nums[1], nums[2], nums[3], extra, rotulo)


def leer_zona(v):
    """«nombre;x0;y0;x1;y1» → (nombre, x0, y0, x1, y1), o None si no se entiende."""
    p = v.split(";")
    if len(p) != 5 or not p[0].strip():
        return None
    c = [flotante(x) for x in p[1:]]
    if any(x is None for x in c):
        return None
    x0, x1 = sorted((c[0], c[2]))
    y0, y1 = sorted((c[1], c[3]))
    if x1 <= x0 or y1 <= y0:
        return None
    return (p[0].strip(), x0, y0, x1, y1)


def leer(ruta):
    s = Sesion(ruta)
    try:
        with open(ruta, encoding="utf-8", errors="replace") as fh:
            lineas = fh.read().splitlines()
    except OSError:
        return s
    columnas = False
    for i, linea in enumerate(lineas):
        linea = linea.strip("﻿").rstrip("\r")
        if not linea.strip():
            continue
        if linea.startswith("#"):
            cuerpo = linea[1:].strip()
            if cuerpo.startswith("cascabel-cripta-prueba"):
                s.valida = True
            elif "=" in cuerpo:
                k, v = cuerpo.split("=", 1)
                k = k.strip()
                if k == "cerrada":
                    s.cerrada = True
                if k == "pieza":
                    p = leer_pieza(v)
                    if p is None:
                        s.piezas_malas += 1
                    else:
                        s.piezas.append(p)
                    continue
                if k == "zona":
                    z = leer_zona(v)
                    if z is not None:
                        s.zonas.append(z)
                    continue
                if k == "campo":
                    c = [flotante(x) for x in v.split(";")]
                    if len(c) == 4 and all(x is not None for x in c) and c[2] > c[0] and c[3] > c[1]:
                        s.campo = tuple(c)
                    continue
                if not columnas:
                    s.meta[k] = v.strip()
            continue
        if linea.startswith("t;tramo;tipo"):
            columnas = True
            continue
        partes = linea.split(";")
        t = flotante(partes[0]) if partes else None
        if len(partes) != 7 or t is None or not partes[2]:
            s.malas += 1
            continue
        s.eventos.append((t, partes[1], partes[2], partes[3], partes[4], partes[5]))
    if not s.valida and s.eventos and "persona" in s.meta:
        s.valida = True
    return s


def modo_de_clave(clave):
    m = clave.rstrip("0123456789")
    return m if m in ("aire", "apuntar", "aporrear", "noche") else "aire"


def partir_tramos(s):
    """Parte los sucesos de una sesión en tramos, de `tramo_ini` a `tramo_fin`."""
    tramos = []
    cur = None
    for ev in s.eventos:
        t, clave, tipo, a, b, c = ev
        if tipo == "tramo_ini":
            if cur is not None:
                cur["cortado"] = True
                tramos.append(cur)
            cur = {"clave": clave, "modo": a or modo_de_clave(clave), "previsto": flotante(b, 0.0) or 0.0,
                   "t0": t, "eventos": [], "fin": None, "cortado": False}
            continue
        if cur is None or (clave and clave != cur["clave"]):
            if cur is not None:
                cur["cortado"] = True
                tramos.append(cur)
            cur = {"clave": clave, "modo": modo_de_clave(clave), "previsto": 0.0,
                   "t0": t, "eventos": [], "fin": None, "cortado": True}
        if tipo == "tramo_fin":
            cur["fin"] = (a, flotante(b, t - cur["t0"]), flotante(c, None), t)
            tramos.append(cur)
            cur = None
            continue
        cur["eventos"].append(ev)
    if cur is not None:
        cur["cortado"] = True
        tramos.append(cur)
    return tramos


# ----------------------------------------------------------------- un tramo

def analizar_tramo(s, tr):
    t0 = tr["t0"]
    evs = tr["eventos"]
    if tr["fin"] is not None:
        motivo, jugado, puntos, t_fin = tr["fin"]
    else:
        motivo, puntos = "cortado", None
        t_fin = evs[-1][0] if evs else t0
        jugado = t_fin - t0
    R = {"sesion": s.nombre, "sesion_txt": s.etiqueta, "clave": tr["clave"], "modo": tr["modo"], "previsto": tr["previsto"],
         "jugado": jugado, "motivo": motivo, "puntos": puntos, "t0": t0, "t_fin": t_fin,
         "automatico": s.automatico, "mesa": s.mesa}
    R["completo"] = tr["fin"] is not None and (tr["previsto"] <= 0 or jugado >= COMPLETO * tr["previsto"])

    cam = Campana()
    st = {"espera": 0.0, "saque": None, "lanza": None, "bola": None, "pagos": []}
    bolas = []
    lados = Counter()
    puls = Counter()
    cuna_ini = None
    cunas = []                 # (desde, hasta)
    huecos = []                # (dur, desde, hasta)
    tiros_cuna, tiros_otros = [], []
    tiro = None                # [tipo, inicio, valor]
    n_tiros = 0
    no_veo = []
    n_toca = []
    n_fin = None
    n_horas = 0
    n_alba = False
    ult_toque = -1.0e9
    relojes = []               # (t, ms)
    pausas = []
    drenajes = 0
    golpes = Counter()         # lo que golpea la bola, por pieza
    railes = {}                # raíl → Counter(r_in, r_out, r_fail, r_dev), una salida por entrada
    abierto = {}               # raíl → cómo va la última entrada: "dentro", "corta" o None
    pos = []                   # (x, y, dónde)
    sitios = []                # (tipo, a, b, c) de cada golpe, para saber a QUÉ pieza le dio
    tiros_pos = []             # (x, y) del primer toque de cada tiro, o None

    def cerrar_bola(fin, drenada):
        bola = st["bola"]
        if bola is None or bola["lanza"] is None:
            return
        marcas = [bola["lanza"]] + st["pagos"] + ([fin] if drenada else [])
        for x, y in zip(marcas, marcas[1:]):
            huecos.append((y - x, x, y))
        if drenada:
            bola["vida"] = fin - bola["lanza"] + 1.0
            bolas.append(bola)

    def fijar_lanza():
        """El lanzamiento que cuenta es el ÚLTIMO `lanza` antes de que la bola entre
        en el CAMPANARIO: un toque flojo que no la saca deja un `lanza` que no vale,
        y los de fuerza casi nula de después tampoco."""
        if st["saque"] is None or st["lanza"] is None:
            return
        st["espera"] += max(0.0, st["lanza"] - st["saque"] - 1.0)
        if st["bola"] is not None and st["bola"]["lanza"] is None:
            st["bola"]["lanza"] = st["lanza"]
        st["saque"] = None
        st["lanza"] = None

    def cerrar_tiro():
        if tiro is not None:
            (tiros_cuna if tiro[0] == "cuna" else tiros_otros).append(tiro[2])

    for (t, clave, tipo, a, b, c) in evs:
        if tipo == "pos":
            x, y = flotante(a), flotante(b)
            if x is not None and y is not None:
                pos.append((x, y, (c or "t").strip().lower()))
            continue
        # La bola ya está en juego: si el CAMPANARIO no lo ha dicho (ficheros sin él),
        # lo dice el primer golpe.
        if st["saque"] is not None and st["lanza"] is not None and (tipo == "r_in" or tipo in PAGAN
                                                                     or tipo == "toque"):
            fijar_lanza()
        v = cam.suceso(t, tipo, a, b, c)
        paga = tipo in PAGAN or (tipo == "r_out" and a in CUATRO)
        if tiro is not None and v:
            tiro[2] += v
        bola = st["bola"]
        if bola is not None:
            if v:
                bola["sumado"] += v
            if paga and bola["lanza"] is not None:
                st["pagos"].append(t)
        if tipo in ("bumper", "sling", "poste", "torno", "plat_in"):
            golpes[tipo] += 1
            sitios.append((tipo, a, b, c))
        elif tipo in ("diana", "banco"):
            golpes[f"{tipo}:{(a or '0').strip()}"] += 1
            sitios.append((tipo, a, b, c))
        elif tipo in ("r_in", "r_out", "r_fail", "r_dev"):
            # Cada entrada acaba de UNA forma. Al quedarse corta, el juego apunta
            # `r_fail` y, al salir rodando por la boca, también `r_dev`: es la misma
            # entrada, y cuenta como «se queda corta».
            n = a or "?"
            cu = railes.setdefault(n, Counter())
            if tipo == "r_in":
                cu["r_in"] += 1
                abierto[n] = "dentro"
            elif tipo == "r_out":
                cu["r_out"] += 1
                abierto[n] = None
            elif tipo == "r_fail":
                cu["r_fail"] += 1
                abierto[n] = "corta"
            else:
                if abierto.get(n) != "corta":
                    cu["r_dev"] += 1
                abierto[n] = None
        if tipo == "saque":
            if st["saque"] is not None:        # el saque anterior no llegó a entrar
                fijar_lanza()
            if bola is not None:       # una bola sin perder (no debería pasar)
                cerrar_bola(t, False)
            st["bola"] = {"saque": t, "lanza": None, "sumado": 0.0, "cuna": False}
            st["pagos"] = []
            st["saque"] = t
            st["lanza"] = None
        elif tipo == "lanza":
            if st["saque"] is not None:
                st["lanza"] = t
        elif tipo == "drena":
            fijar_lanza()
            drenajes += 1
            lados[a or "?"] += 1
            if st["bola"] is not None:
                st["bola"]["lado"] = a
                cerrar_bola(t, True)
            st["bola"] = None
            st["pagos"] = []
            cerrar_tiro()
            tiro = None
        elif tipo == "pala":
            if b == "1":
                puls[c or "h"] += 1
        elif tipo == "cuna":
            if a == "1" and cuna_ini is None:
                cuna_ini = t
                if st["bola"] is not None:
                    st["bola"]["cuna"] = True
            elif a == "0" and cuna_ini is not None:
                cunas.append((cuna_ini, t))
                cuna_ini = None
        elif tipo == "tiro_cuna":
            if tiro is not None and tiro[0] == "otro" and t - tiro[1] <= MISMO_TIRO:
                tiro[0] = "cuna"
            else:
                cerrar_tiro()
                tiro = ["cuna", t, 0.0]
                n_tiros += 1
                tiros_pos.append(None)      # el sitio lo pone el primer toque que llegue
        elif tipo == "toque":
            # El juego apunta cada contacto de la bola con una pala, y salen en
            # racimos. Los contactos separados por 0,3 s o menos son el mismo tiro,
            # y tampoco empieza uno nuevo en los 0,3 s que siguen a un tiro desde
            # la bola parada (es el mismo palazo).
            seguido = t - ult_toque <= MISMO_TIRO
            ult_toque = t
            xt, yt = flotante(b), flotante(c)
            sitio = (xt, yt) if xt is not None and yt is not None else None
            if seguido or (tiro is not None and tiro[0] == "cuna" and t - tiro[1] <= MISMO_TIRO):
                if tiro is not None and tiros_pos and tiros_pos[-1] is None:
                    tiros_pos[-1] = sitio
            else:
                cerrar_tiro()
                tiro = ["otro", t, 0.0]
                n_tiros += 1
                tiros_pos.append(sitio)
        elif tipo == "no_veo":
            no_veo.append((t, a, b, c))
        elif tipo == "n_toca":
            n_toca.append((t, a, flotante(b, 0.0)))
        elif tipo == "n_hora":
            n_horas += 1
        elif tipo == "n_alba":
            n_alba = True
        elif tipo == "n_fin":
            n_fin = (flotante(a, 0.0), int(flotante(b, 0.0) or 0), (c or "0").strip() == "1")
        elif tipo == "reloj":
            ms = flotante(a)
            if ms is not None:
                relojes.append((t, ms))
        elif tipo == "pausa":
            pausas.append(t)

    if st["saque"] is not None:
        if st["lanza"] is not None:
            fijar_lanza()
        else:
            st["espera"] += max(0.0, t_fin - st["saque"] - 1.0)
    if st["bola"] is not None:
        cerrar_bola(t_fin, False)
    if cuna_ini is not None:
        cunas.append((cuna_ini, t_fin))

    def cuna_en(x, y):
        return sum(max(0.0, min(y, b2) - max(x, a2)) for (a2, b2) in cunas)

    espera_extra = st["espera"]
    R["minutos"] = max(0.0, jugado - espera_extra) / 60.0
    R["espera_extra"] = espera_extra
    R["toques"] = cam.toques
    ts = [x[0] for x in cam.toques]
    R["huecos_toque"] = [y - x for x, y in zip(ts, ts[1:])]
    bordes = [t0] + ts + [t_fin]
    R["peor_hueco"] = (max(y - x for x, y in zip(bordes, bordes[1:])) if len(bordes) > 1 else None)
    R["soltado"] = sum(x[2] for x in cam.toques)
    R["derramado"] = cam.derramado
    R["sumado"] = cam.sumado
    R["quedo"] = cam.repique
    R["bolas"] = bolas
    R["drenajes"] = drenajes
    R["lados"] = lados
    R["puls"] = puls
    R["cuna_seg"] = sum(y - x for x, y in cunas)
    R["hay_cuna"] = bool(cunas)
    R["huecos_pago"] = [(d, x, y, cuna_en(x, y)) for (d, x, y) in huecos]
    R["tiros_cuna"] = tiros_cuna
    R["tiros_otros"] = tiros_otros
    R["n_tiros"] = n_tiros
    R["no_veo"] = no_veo
    R["n_toca"] = n_toca
    R["n_fin"] = n_fin
    R["n_horas"] = n_horas
    R["n_alba"] = n_alba
    R["horas_hoja"] = horas_de([x[2] for x in cam.toques], s.subida)
    R["relojes"] = relojes
    R["pausas"] = pausas
    R["golpes"] = golpes
    R["railes"] = railes
    R["pos"] = pos
    R["sitios"] = sitios
    R["tiros_pos"] = tiros_pos
    return R


def comprobar_cruzado(s, R):
    """El juego apunta cada toque de la campana nueva (`n_toca`); esta hoja la
    cuenta por su lado. Devuelve una lista de diferencias (vacía si cuadra)."""
    mal = []
    juego, hoja = R["n_toca"], R["toques"]
    if len(juego) != len(hoja):
        mal.append(f"{s.Etiqueta}, {en_tramo(R['clave'])}: el juego cuenta {cuantos(len(juego), 'toque')} "
                   f"y la hoja {len(hoja)}")
    for i, (j, h) in enumerate(zip(juego, hoja)):
        if abs(j[2] - h[2]) > 1.0 or (j[1] and j[1] != h[1]):
            mal.append(f"{s.Etiqueta}, {en_tramo(R['clave'])}, toque {i + 1} (a los {num(j[0] - R['t0'], 1)} s): "
                       f"el juego dice {num(j[2])} por {rotulo_rail(j[1])}, "
                       f"la hoja {num(h[2])} por {rotulo_rail(h[1])}")
            break
    # Las horas: las del final de la noche o, si se cerró antes, las que se fueron apuntando.
    horas_juego = R["n_fin"][1] if R["n_fin"] is not None else R["n_horas"]
    if R["modo"] == "noche" and horas_juego != R["horas_hoja"] and len(juego) == len(hoja):
        dice = "1 hora cumplida" if horas_juego == 1 else f"{horas_juego} horas cumplidas"
        mal.append(f"{s.Etiqueta}, {en_tramo(R['clave'])}: el juego dice {dice} y la hoja {R['horas_hoja']}")
    return mal


# ----------------------------------------------------------------- por persona

def juntar(tramos):
    """Suma de un grupo de tramos."""
    G = {"minutos": 0.0, "soltado": 0.0, "sumado": 0.0, "derramado": 0.0, "quedo": 0.0,
         "drenajes": 0, "toques": 0, "puls_h": 0, "puls_p": 0, "jugado": 0.0}
    for R in tramos:
        G["minutos"] += R["minutos"]
        G["soltado"] += R["soltado"]
        G["sumado"] += R["sumado"]
        G["derramado"] += R["derramado"]
        G["quedo"] += R["quedo"]
        G["drenajes"] += R["drenajes"]
        G["toques"] += len(R["toques"])
        G["puls_h"] += R["puls"].get("h", 0)
        G["puls_p"] += R["puls"].get("p", 0)
        G["jugado"] += R["jugado"]
    m = G["minutos"]
    G["soltado_min"] = G["soltado"] / m if m > 0 else None
    G["sumado_min"] = G["sumado"] / m if m > 0 else None
    G["puls_min"] = (G["puls_h"] + G["puls_p"]) / m if m > 0 else None
    return G


class Fila:
    """Una respuesta para una persona: el número, con qué se compara, el color y
    qué significa."""

    def __init__(self, valor, compara, estado, significa, detalle=""):
        self.valor, self.compara, self.estado = valor, compara, estado
        self.significa, self.detalle = significa, detalle


DUELO_COMPARA = ("menos del 60 %: bien · 60–80 %: dudoso · más del 80 %: mal · a menos de 10 puntos de un "
                 "corte, dudoso")


def margen_duelo(minutos):
    """Cuánto baila sola la cifra del duelo con `minutos` jugados de cada forma."""
    return DUELO_MARGEN * math.sqrt(DUELO_MINUTOS_MARGEN / max(minutos, 0.05))


def veredicto_duelo(r, varias, pares, minutos=None):
    """Color y frase del duelo. Devuelve (estado, frase, cerca_del_corte, margen).

    `pares` son los tramos completos de la forma que menos tiene y `minutos`, lo
    jugado de la forma que menos tiene (si no se dice, tramos de 5 min)."""
    if minutos is None:
        minutos = 5.0 * pares
    # El margen se decide en puntos enteros, los mismos que dice la frase: si pone
    # «a menos de 10 puntos», un resultado a 10,2 puntos del corte ya no está cerca.
    pm = int(round(100 * margen_duelo(minutos)))
    margen = pm / 100.0
    if pares < DUELO_PARES_MINIMOS or minutos < DUELO_MINUTOS_MINIMOS:
        falta = ("dos tramos completos de cada forma" if pares < DUELO_PARES_MINIMOS else
                 f"{num(DUELO_MINUTOS_MINIMOS, 0)} minutos de juego de cada forma, sin contar las esperas en el saque")
        return GRIS, (f"Todavía no dice nada: de la forma que menos se ha jugado hay "
                      f"{cuantos(pares, 'tramo completo', 'tramos completos')} ({num(minutos, 1)} min de juego), "
                      f"y con tan poco esta cifra baila sola unos {min(pm, 99)} puntos. Hacen falta al menos "
                      f"{falta}; lo bueno son seis tramos de 5 minutos."), False, margen
    ruido = (f"Está a menos de {pm} puntos del corte, y una diferencia de menos de {pm} puntos no significa "
             f"nada con tan pocos tramos: ")
    margen -= 1e-9                      # «a menos de 10 puntos»: justo 10 ya no es menos
    # Se decide con la cifra que se ENSEÑA (un tanto por ciento entero), no con sus decimales:
    # si no, un 89,96 % y un 90,04 % salen los dos como «90 %», uno en ámbar y otro en rojo.
    r = round(100.0 * r) / 100.0
    if varias:
        if abs(r - DUELO_CORTE_VARIAS) < margen:
            return AMBAR, ruido + "hay que jugar más tramos antes de decidir.", True, margen
        if r > DUELO_CORTE_VARIAS:
            return ROJO, ("En esta mesa aporrear da casi lo mismo que apuntar: el rumbo propuesto se para y hay "
                          "que rediseñar la mesa antes de construir nada encima."), False, margen
        return VERDE, ("Apuntar paga: aporreando se saca bastante menos. Juntando todas las sesiones queda por "
                       "debajo del corte del 70 %."), False, margen
    cerca = abs(r - DUELO_VERDE) < margen or abs(r - DUELO_ROJO) < margen
    if r < DUELO_VERDE and not cerca:
        return VERDE, "Apuntar paga: aporreando sin mirar se saca bastante menos.", False, margen
    if r > DUELO_ROJO and not cerca:
        return ROJO, ("Aporreando sin mirar se saca casi lo mismo que apuntando. Si se repite, el rumbo "
                      "propuesto se para y hay que rediseñar la mesa."), False, margen
    if cerca:
        return AMBAR, ruido + "repetidla otro día y se decide con las dos juntas.", True, margen
    return AMBAR, "No se decide con una sola prueba: repetidla otro día y se decide con las dos juntas.", False, margen


NOTA_REF_OTRA_MESA = (" (las cifras del jugador automático son de la mesa CRIPTA: en esta mesa no se han "
                      "medido)")


def analizar_persona(nombre, sesiones, auto=False):
    P = {"nombre": nombre, "sesiones": sesiones, "tramos": [], "auto": auto,
         "mesa": sesiones[0].mesa if sesiones else MESA_POR_DEFECTO}
    for s in sesiones:
        for R in s.tramos:
            P["tramos"].append(R)
    T = P["tramos"]
    normales = [R for R in T if R["modo"] in ("aire", "apuntar")]
    P["normales"] = normales
    P["aire"] = [R for R in T if R["modo"] == "aire"]
    P["noches"] = [R for R in T if R["modo"] == "noche"]
    duelo = [R for R in T if R["modo"] in ("apuntar", "aporrear")]
    P["incompletos"] = [R for R in duelo if not R["completo"]]
    P["apuntar"] = [R for R in duelo if R["modo"] == "apuntar" and R["completo"]]
    P["aporrear"] = [R for R in duelo if R["modo"] == "aporrear" and R["completo"]]
    P["sesiones_duelo"] = sorted({R["sesion"] for R in P["apuntar"] + P["aporrear"]})
    P["G"] = juntar(normales)
    P["filas"] = {}

    # --- ¿Sirve de algo apuntar?
    ap, po = juntar(P["apuntar"]), juntar(P["aporrear"])
    P["duelo_ap"], P["duelo_po"] = ap, po
    P["duelo_cerca"] = False
    if P["apuntar"] and P["aporrear"] and ap["soltado_min"]:
        r = po["soltado_min"] / ap["soltado_min"]
        r2 = po["sumado_min"] / ap["sumado_min"] if ap["sumado_min"] else None
        varias = len(P["sesiones_duelo"]) >= 2
        n = min(len(P["apuntar"]), len(P["aporrear"]))
        est, sig, cerca, margen = veredicto_duelo(r, varias, n, min(ap["minutos"], po["minutos"]))
        P["duelo_cerca"] = cerca
        P["duelo_margen"] = margen
        pm = int(round(100 * margen))
        if est == GRIS:
            # Sin color: el margen de ruido es enorme y no se usa; se dice la regla de siempre y por qué no hay color.
            compara = (DUELO_COMPARA + " · con menos de dos tramos completos de cada forma, o de 8 minutos de "
                       "juego, no se le pone color")
        elif varias:
            compara = ("con dos sesiones o más, se juntan todas: por encima del 70 %, mal · a menos de "
                       f"{pm} puntos del 70 %, dudoso")
        elif pm == 10:
            compara = DUELO_COMPARA
        else:
            compara = DUELO_COMPARA.replace("a menos de 10 puntos", f"a menos de {min(pm, 99)} puntos")
        det = (f"Apuntando: {num(ap['soltado_min'])} de repique por minuto en {tramos(len(P['apuntar']))}. "
               f"Aporreando: {num(po['soltado_min'])} de repique por minuto en {tramos(len(P['aporrear']))}. "
               f"Contando solo los puntos de cada golpe, sin la campana, sale el {pct(r2)}.")
        if auto:
            det += (" En esta comprobación juega el mismo jugador automático en los dos tipos de tramo: lo "
                    "esperado es el 100 %, y lo que se aparte de ahí es lo que baila la cifra sola.")
        P["filas"]["duelo"] = Fila(pct(r), compara, est, sig, det)
        P["duelo_r"] = r
    else:
        if not P["apuntar"] and not P["aporrear"]:
            falta = "Falta jugar el duelo: no hay ningún tramo completo, ni apuntando ni aporreando."
        elif not P["apuntar"]:
            falta = "Falta algún tramo completo apuntando."
        else:
            falta = "Falta algún tramo completo aporreando."
        P["filas"]["duelo"] = Fila("—", DUELO_COMPARA, GRIS, falta)
        P["duelo_r"] = None

    # --- ¿Cuánto dura la bola?
    bolas = [b for R in normales for b in R["bolas"]]
    P["bolas"] = bolas
    vidas = [b["vida"] for b in bolas]
    lados = Counter()
    for R in normales:
        lados.update(R["lados"])
    nd = sum(lados.values())
    P["lados"] = lados
    if vidas:
        med = mediana(vidas)
        donde = (f"Se va por el centro el {pct(lados.get('centro', 0) / nd)}, por la calle izquierda el "
                 f"{pct(lados.get('izq', 0) / nd)} y por la derecha el {pct(lados.get('der', 0) / nd)}."
                 if nd else "")
        if len(vidas) < POCAS_BOLAS:
            est, sig = GRIS, f"Pocos datos: solo {cuantos(len(vidas), 'bola')}."
        elif med < VIDA_MINIMA:
            est, sig = AMBAR, ("La vela está calculada para bolas más largas: habría que recalcularla "
                               "antes de construir la noche.")
        else:
            est, sig = VERDE, "Las bolas duran lo que se esperaba o más: la vela sirve como está."
        P["filas"]["vida"] = Fila(f"{num(med, 1)} s", "aviso si baja de 8 s · el jugador automático que no "
                                  "apunta: 10,3 s; el que apunta fino: 12,5 s", est, sig,
                                  f"{cuantos(len(vidas), 'bola')}; la media, {num(statistics.mean(vidas), 1)} s. "
                                  + donde)
    else:
        P["filas"]["vida"] = Fila("—", "aviso si baja de 8 s", GRIS, "No hay ninguna bola entera jugada a "
                                  "vuestro aire o apuntando.")

    # --- ¿Pierde bolas como estaba previsto?
    G = P["G"]
    if G["minutos"] > 0:
        dmin = G["drenajes"] / G["minutos"]
        rmin = G["soltado_min"]
        if len(vidas) < POCAS_BOLAS:
            est, sig = GRIS, f"Pocos datos: solo {cuantos(len(vidas), 'bola')}."
        elif dmin < DRENAJES_POCOS or rmin > REPIQUE_MUCHO:
            est, sig = AMBAR, ("Jugáis mejor que el jugador automático con el que se calculó la noche: se "
                               "recalcula con vuestros números y se sube el precio de las horas o lo que "
                               "cuesta perder una bola.")
        else:
            est, sig = VERDE, "Perdéis bolas y sacáis más o menos lo que se calculó: la noche sirve como está."
        P["filas"]["pierde"] = Fila(
            f"{num(dmin, 1)} bolas perdidas por minuto · {num(rmin)} de repique por minuto",
            "aviso con menos de 3,7 bolas por minuto o más de 24.576 de repique por minuto (el jugador automático "
            "que no apunta: 4,7 y 19.661)", est, sig,
            f"El segundo número es lo que baja de la campana a la vela por minuto. Se derrama al perder la bola "
            f"{num(G['derramado'] / G['minutos'])} de repique por minuto; al acabar los tramos se quedaron en la campana "
            f"{num(G['quedo'])} sin bajar, que no cuentan.")
    else:
        P["filas"]["pierde"] = Fila("—", "", GRIS, "No hay tiempo jugado a vuestro aire o apuntando.")

    # --- ¿Cada cuánto toca la campana?
    huecos_t = [h for R in normales for h in R["huecos_toque"]]
    peores = [(R["peor_hueco"], R) for R in normales if R["peor_hueco"] is not None]
    # Las noches, aparte: en ellas la campana nueva se ve y se puede ir a por ella;
    # en los demás tramos va por dentro, sin verse. Mezclarlas taparía la diferencia.
    hn = [h for R in P["noches"] for h in R["huecos_toque"]]
    tn = sum(len(R["toques"]) for R in P["noches"])
    if P["noches"]:
        if hn:
            de_noche = (f" En las noches, donde la campana se ve y se puede ir a por ella, toca cada "
                        f"{num(mediana(hn), 1)} s ({cuantos(tn, 'toque')} en {cuantos(len(P['noches']), 'noche')}); "
                        f"va aparte porque allí se juega distinto.")
        else:
            de_noche = (f" En {'la noche' if len(P['noches']) == 1 else 'las noches'} jugada"
                        f"{'' if len(P['noches']) == 1 else 's'} la campana tocó "
                        f"{cuantos(tn, 'vez', 'veces')}: no da para decir cada cuánto.")
    else:
        de_noche = ""
    if huecos_t:
        med = mediana(huecos_t)
        peor, Rp = max(peores, key=lambda x: x[0])
        if G["toques"] < POCOS_TOQUES:
            est, sig = GRIS, f"Pocos datos: solo {cuantos(G['toques'], 'toque')}."
        elif med > HUECO_CAMPANA_MAX:
            est, sig = ROJO, "La campana no sirve de unidad del juego: hay que revisar ese motor."
        else:
            est, sig = VERDE, "La campana toca a buen ritmo: sirve para marcar el compás del juego."
        P["filas"]["campana"] = Fila(f"cada {num(med, 1)} s", "mal si pasa de 30 s · los jugadores "
                                     "automáticos: cada 17 a 21 s", est, sig,
                                     f"{cuantos(G['toques'], 'toque')}. El rato más largo sin tocarla: "
                                     f"{num(peor, 0)} s ({de_tramo(Rp['clave'])}, en {Rp['sesion_txt']})."
                                     + de_noche)
    else:
        P["filas"]["campana"] = Fila("—", "mal si pasa de 30 s", GRIS if G["minutos"] < 2 else ROJO,
                                     ("No ha tocado ni dos veces." if G["minutos"] >= 2 else "Sin datos."),
                                     de_noche.strip())

    # --- ¿Se para la bola en la pala?
    cuna_seg = sum(R["cuna_seg"] for R in normales)
    t_juego = G["minutos"] * 60.0
    hay_cuna = any(R["hay_cuna"] for R in normales)
    if t_juego > 0:
        fr = cuna_seg / t_juego
        if fr * 100 > CUNA_MAX:
            est, sig = AMBAR, ("Una pregunta para vosotros: ¿la vela debería arder a la mitad mientras la bola "
                               "está parada en la pala?")
        else:
            est, sig = VERDE, "Paráis la bola poco rato: no hace falta cambiar nada por esto."
        P["filas"]["cuna"] = Fila(pct(fr, 1) + " del tiempo", "aviso si pasa del 20 %", est, sig,
                                  "Ni una vez se ha quedado la bola quieta en una pala levantada."
                                  if not hay_cuna else f"{num(cuna_seg, 1 if cuna_seg < 10 else 0)} s de "
                                                       f"{num(t_juego, 0)} s jugados.")
    else:
        P["filas"]["cuna"] = Fila("—", "aviso si pasa del 20 %", GRIS, "Sin datos.")

    # --- ¿Sirve de algo pararla?
    con = [b for b in bolas if b["cuna"]]
    sin = [b for b in bolas if not b["cuna"]]
    tc = [x for R in normales for x in R["tiros_cuna"]]
    to = [x for R in normales for x in R["tiros_otros"]]

    def rmin_de(bs):
        m = sum(b["vida"] for b in bs) / 60.0
        return sum(b["sumado"] for b in bs) / m if m > 0 else None

    if con and sin:
        vc, vs = mediana([b["vida"] for b in con]), mediana([b["vida"] for b in sin])
        rc, rs = rmin_de(con), rmin_de(sin)
        det = (f"Bolas que alguna vez se pararon: {len(con)}, duran {num(vc, 1)} s y suman {num(rc)} de repique "
               f"por minuto. Bolas que nunca se pararon: {len(sin)}, duran {num(vs, 1)} s y suman {num(rs)} de "
               f"repique por minuto.")
        if tc and to:
            if len(tc) == 1:
                det += f" El único tiro que sale de la bola parada suma {num(tc[0])} de repique"
            else:
                det += (f" Los {num(len(tc))} tiros que salen de la bola parada suman {num(statistics.mean(tc))} "
                        f"de repique de media cada uno")
            det += (f"; {'el otro tiro suma' if len(to) == 1 else 'los otros ' + num(len(to)) + ' tiros suman'} "
                    f"{num(statistics.mean(to))} de repique{'' if len(to) == 1 else ' de media'} (un tiro es cada "
                    f"palazo a la "
                    f"bola, desde que la pala la toca hasta el siguiente palazo).")
        det += (" Ojo: una bola larga tiene más ocasiones de pararse, así que este número favorece a parar "
                "aunque parar no sirva de nada.")
        if len(con) < POCAS_BOLAS or len(sin) < POCAS_BOLAS:
            est, sig = GRIS, "Pocos datos: hacen falta al menos 10 bolas de cada clase."
        elif vc <= vs and rc <= rs:
            est, sig = AMBAR, "La mesa no premia parar la bola; habrá que decidir si se le paga."
        else:
            est, sig = VERDE, "Parar la bola paga algo: la bola dura más o suma más."
        P["filas"]["parar"] = Fila(f"{num(vc, 1)} s contra {num(vs, 1)} s", "si parar no alarga la bola ni "
                                   "da más, aviso", est, sig, det)
    else:
        P["filas"]["parar"] = Fila("—", "si parar no alarga la bola ni da más, aviso", GRIS,
                                   "No hay bolas paradas y sin parar para comparar.")

    # --- ¿Hay ratos muertos?
    hp = [(d, x, y, cu, R) for R in normales for (d, x, y, cu) in R["huecos_pago"]]
    if hp:
        med = mediana([h[0] for h in hp])
        malos = sorted([h for h in hp if h[0] > HUECO_MUERTO and h[3] < 1.0], key=lambda h: -h[0])
        peor = max(hp, key=lambda h: h[0])
        if malos:
            est = AMBAR
            donde = "; ".join(f"{num(h[0], 1)} s a los {mmss(h[1] - h[4]['t0'])} {de_tramo(h[4]['clave'])} "
                              f"({h[4]['sesion_txt']})" for h in malos[:3])
            sig = f"Mirad dónde se para el juego: {donde}."
        else:
            est = VERDE
            sig = "No hay ratos de más de 10 s sin que pase nada (sin contar la bola parada en la pala)."
        P["filas"]["muertos"] = Fila(f"{num(med, 1)} s de mediana · {num(peor[0], 1)} s el más largo",
                                     "aviso con algún rato de más de 10 s sin la bola parada · los jugadores "
                                     "automáticos: medio segundo y 7 s como mucho", est, sig,
                                     f"En el rato más largo, la bola estuvo parada en la pala "
                                     f"{num(peor[3], 1)} s.")
    else:
        P["filas"]["muertos"] = Fila("—", "aviso con algún rato de más de 10 s", GRIS, "Sin datos.")

    # --- ¿Se perdió de vista la bola?
    nv = [(x, R) for R in T for x in R["no_veo"]]
    if not T:
        P["filas"]["noveo"] = Fila("—", "una sola vez ya es mal", GRIS, "Sin datos.")
    elif nv:
        donde = "; ".join(f"A los {mmss(x[0] - R['t0'])} {de_tramo(R['clave'])}, con la bola en "
                          f"x={x[1]}, y={x[2]} (cámara {x[3]})" for x, R in nv[:5])
        P["filas"]["noveo"] = Fila(cuantos(len(nv), "vez", "veces"), "una sola vez ya es mal",
                                   ROJO, "Antes de nada se arregla la luz.", donde + ".")
    else:
        P["filas"]["noveo"] = Fila("ninguna", "una sola vez ya es mal", VERDE,
                                   "Nadie ha pulsado B. Si alguna vez no se veía la bola, decidlo de palabra: "
                                   "también vale.")
    # Las cifras del jugador automático con que se compara están medidas en la mesa
    # CRIPTA. En otra mesa siguen sirviendo de referencia, pero se dice de dónde salen.
    if P["mesa"] != MESA_POR_DEFECTO:
        for f in P["filas"].values():
            if "automátic" in f.compara:
                f.compara += NOTA_REF_OTRA_MESA
    return P


# ----------------------------------------------------------------- qué usa la bola de la mesa

# Lo que golpea la bola, en el orden de la hoja: (suceso, pieza de la lista,
# cómo se dice en la tabla, frase por cada pieza, frase de todas juntas, frase
# de cuando no ha pasado nunca). Las frases son para «lo que casi no se usa».
FILAS_USO = [
    ("bumper", "bumper", "BRASEROS", "Cada BRASERO recibe un golpe",
     "Los BRASEROS, entre todos, reciben un golpe", "Los BRASEROS no han recibido ni un golpe"),
    ("sling", "sling", "Gomas de encima de las palas", "Cada goma recibe un golpe",
     "Las gomas, entre todas, reciben un golpe", "Las gomas no han recibido ni un golpe"),
    ("poste", "poste", "Postes", "Cada poste recibe un golpe",
     "Los postes, entre todos, reciben un golpe", "Los postes no han recibido ni un golpe"),
    ("diana:0", "diana:0", "LÁPIDAS", "Cada LÁPIDA cae una vez",
     "Las LÁPIDAS, entre todas, caen una vez", "Las LÁPIDAS no han caído ni una vez"),
    ("diana:1", "diana:1", "ESCUDOS", "Cada ESCUDO cae una vez",
     "Los ESCUDOS, entre todos, caen una vez", "Los ESCUDOS no han caído ni una vez"),
    ("banco:0", None, "LÁPIDAS tiradas todas", None, None, None),
    ("banco:1", None, "ESCUDOS tirados todos", None, None, None),
    ("torno", "torno", "TORNOS", "Cada TORNO gira una vez",
     "Los TORNOS, entre todos, giran una vez", "Los TORNOS no han girado ni una vez"),
    ("plat_in", "platillo", "SARCÓFAGO (veces que entra la bola)", "Cada SARCÓFAGO recibe una visita",
     "El SARCÓFAGO recibe una visita", "El SARCÓFAGO no ha recibido ni una visita"),
    ("tiros", "pala", "Palas (palazos a la bola)", None, None, None),
]

# La clase de pieza de la lista que corresponde a cada suceso.
PIEZA_DE = {"bumper": "bumper", "sling": "sling", "poste": "poste", "diana": "diana", "torno": "torno",
            "plat_in": "platillo", "tiros": "pala"}
# Las clases que se pueden partir en filas por su nombre (las dianas ya van por grupo).
SE_PARTEN = ("bumper", "sling", "poste", "torno", "platillo", "pala")
# Cómo se dice, pieza a pieza: (lo que hace una vez, lo que no ha hecho nunca, «casi no»
# de una, «casi no» de varias, la unidad de la cifra).
VERBO = {
    "bumper": ("recibe un golpe", "recibido ni un golpe", "casi no recibe golpes", "casi no reciben golpes", "golpes"),
    "sling": ("recibe un golpe", "recibido ni un golpe", "casi no recibe golpes", "casi no reciben golpes", "golpes"),
    "poste": ("recibe un golpe", "recibido ni un golpe", "casi no recibe golpes", "casi no reciben golpes", "golpes"),
    "diana": ("cae una vez", "caído ni una vez", "casi no cae", "casi no caen", "veces"),
    "torno": ("gira una vez", "girado ni una vez", "casi no gira", "casi no giran", "veces"),
    "platillo": ("recibe una visita", "recibido ni una visita", "casi no recibe visitas", "casi no reciben visitas",
                 "visitas"),
    "pala": ("da un palazo", "dado ni un palazo", "casi no da palazos", "casi no dan palazos", "palazos"),
}
# El nombre de siempre de cada fila, con su artículo, para hablar de sus piezas una a una.
ART_DEFECTO = {"bumper": "los BRASEROS", "sling": "las gomas", "poste": "los postes", "diana:0": "las LÁPIDAS",
               "diana:1": "los ESCUDOS", "torno": "los TORNOS", "plat_in": "los SARCÓFAGOS"}
ART_UNO = {"bumper": "el BRASERO", "sling": "la goma", "poste": "el poste", "torno": "el TORNO",
           "platillo": "el SARCÓFAGO"}
NUMEROS = {1: "uno", 2: "dos", 3: "tres", 4: "cuatro", 5: "cinco"}


def mayus(s):
    return s[:1].upper() + s[1:]


def articulo(nombre):
    """«los INCENSARIOS», «la ESCALINATA», «el TORNO DEL ÁBSIDE». El artículo se
    adivina por la primera palabra; si ya lo trae («EL ÁBSIDE»), se deja."""
    pal = (nombre.split() or [""])[0].lower()
    if pal in ("el", "la", "los", "las"):
        return nombre
    if pal.endswith("as"):
        a = "las"
    elif pal.endswith("s"):
        a = "los"
    elif pal.endswith("a"):
        a = "la"
    else:
        a = "el"
    return f"{a} {nombre}"


def de(con_art):
    """«de» + artículo, con «del» cuando toca."""
    return "del " + con_art[3:] if con_art.lower().startswith("el ") else "de " + con_art


def genero(con_art):
    return "una" if con_art.lower().split()[0] in ("la", "las") else "uno"


def inventario(piezas):
    """Cuántas piezas hay de cada clase."""
    inv = Counter()
    for p in piezas:
        tipo, extra = p[0], p[5]
        e = extra.strip().lower()
        if tipo == "pared":
            inv["pared:" + ("a" if e == "a" else "t")] += 1
        elif tipo == "pala":
            inv["pala"] += 1
            inv["pala:" + ("a" if e == "a" else "t")] += 1
        elif tipo == "diana":
            inv["diana:" + (e or "0")] += 1
        elif tipo == "rail":
            inv["rail:" + (extra.strip() or "?")] += 1
        else:
            inv[tipo] += 1
    return inv


def caja_de(puntos):
    xs = [p[0] for p in puntos]
    ys = [p[1] for p in puntos]
    return (min(xs), min(ys), max(xs), max(ys)) if xs else None


def punta_pala(p, arriba=False):
    """Dónde queda la punta de una pala: en reposo cae hacia dentro y hacia abajo."""
    tipo, x1, y1, largo, lado = p[:5]
    return (x1 + largo * 0.866 * (-1 if lado > 0 else 1), y1 + largo * 0.5 * (-1 if arriba else 1))


def puntos_pieza(p):
    tipo, x1, y1, x2, y2 = p[:5]
    if tipo in ("bumper", "poste", "platillo"):
        r = max(0.0, x2)
        return [(x1 - r, y1 - r), (x1 + r, y1 + r)]
    if tipo == "torno":
        return [(x1, y1)]
    if tipo == "pala":
        return [(x1, y1), (x1 - x2 if y2 > 0 else x1 + x2, y1 + x2 * 0.5)]
    return [(x1, y1), (x2, y2)]


def centro_pieza(p):
    if p[0] in ("bumper", "poste", "platillo", "torno", "pala"):
        return (p[1], p[2])
    return ((p[1] + p[3]) / 2.0, (p[2] + p[4]) / 2.0)


def dist_segmento(x, y, ax, ay, bx, by):
    dx, dy = bx - ax, by - ay
    L2 = dx * dx + dy * dy
    k = 0.0 if L2 <= 0 else max(0.0, min(1.0, ((x - ax) * dx + (y - ay) * dy) / L2))
    return math.hypot(x - (ax + k * dx), y - (ay + k * dy))


def dist_pieza(p, x, y):
    tipo = p[0]
    if tipo in ("bumper", "poste", "platillo", "torno"):
        return math.hypot(x - p[1], y - p[2])
    if tipo == "pala":      # la pala barre de abajo a arriba: vale lo más cerca de las dos
        return min(dist_segmento(x, y, p[1], p[2], *punta_pala(p)),
                   dist_segmento(x, y, p[1], p[2], *punta_pala(p, True)))
    return dist_segmento(x, y, p[1], p[2], p[3], p[4])


def mas_cercana(indices, piezas, punto):
    if not indices or punto is None:
        return None
    return min(indices, key=lambda i: (dist_pieza(piezas[i], punto[0], punto[1]), i))


def atribuir(tipo, a, b, c, piezas, por_tipo):
    """A qué pieza le dio un golpe. Devuelve (índice o None, sitio del golpe o de su
    pieza, si el suceso traía su sitio)."""
    if tipo in ("bumper", "sling", "poste"):
        x, y = flotante(a), flotante(b)
        if x is None or y is None:
            return None, None, False
        return mas_cercana(por_tipo.get(tipo, []), piezas, (x, y)), (x, y), True
    if tipo in ("diana", "banco"):
        banco = (a or "0").strip() or "0"
        cand = [i for i in por_tipo.get("diana", []) if (piezas[i][5].strip() or "0") == banco]
        if tipo == "banco":
            if not cand:
                return None, None, False
            cs = [centro_pieza(piezas[i]) for i in cand]
            return None, (sum(q[0] for q in cs) / len(cs), sum(q[1] for q in cs) / len(cs)), False
        x, y = flotante(b), flotante(c)
        if x is not None and y is not None:
            return mas_cercana(cand, piezas, (x, y)), (x, y), True
        if len(cand) == 1:
            return cand[0], centro_pieza(piezas[cand[0]]), False
        return None, None, False
    if tipo in ("torno", "plat_in"):
        lista = por_tipo.get(PIEZA_DE[tipo], [])
        k = flotante(a)
        if k is not None and k == int(k) and 0 <= int(k) < len(lista):
            i = lista[int(k)]
            return i, centro_pieza(piezas[i]), False
    return None, None, False


def en_caja(z, x, y):
    return z[1] <= x <= z[3] and z[2] <= y <= z[4]


def zona_de(zonas, x, y):
    for z in zonas:
        if en_caja(z, x, y):
            return z[0]
    return None


def vertices(extra):
    vs = []
    for par in extra.split():
        xy = [flotante(v) for v in par.split(",")]
        if len(xy) == 2 and None not in xy:
            vs.append((xy[0], xy[1]))
    return vs


def en_poligono(x, y, vs):
    dentro = False
    for (ax, ay), (bx, by) in zip(vs, vs[1:] + vs[:1]):
        if (ay > y) != (by > y) and x < ax + (y - ay) * (bx - ax) / (by - ay):
            dentro = not dentro
    return dentro


def analizar_uso(sesiones):
    """Lo que usa la bola en estas sesiones (todas de la misma mesa)."""
    if not sesiones:
        return None
    U = {"minutos": 0.0, "golpes": Counter(), "railes": {}, "pos": [], "sesiones": len(sesiones)}
    for s in sesiones:
        for R in s.tramos:
            U["minutos"] += R["minutos"]
            U["golpes"].update(R["golpes"])
            U["golpes"]["tiros"] += R["n_tiros"]
            for n, c in R["railes"].items():
                U["railes"].setdefault(n, Counter()).update(c)
            U["pos"].extend(R["pos"])
    con = sorted((s for s in sesiones if s.piezas), key=lambda s: s.nombre)
    U["piezas"] = con[-1].piezas if con else []
    U["mesa_cambia"] = len({tuple(s.piezas) for s in con}) > 1
    U["piezas_malas"] = sum(s.piezas_malas for s in sesiones)
    U["inv"] = inventario(U["piezas"])
    con_z = sorted((s for s in sesiones if s.zonas), key=lambda s: s.nombre)
    U["zonas"] = con_z[-1].zonas if con_z else []
    U["rot_rail"] = {p[5].strip(): p[6] for p in U["piezas"] if p[0] == "rail" and p[6]}
    campos = sorted((s for s in sesiones if s.campo), key=lambda s: s.nombre)
    campo = campos[-1].campo if campos else None
    if campo is None and U["piezas"]:
        campo = caja_de([q for p in U["piezas"] if p[0] != "rail" for q in puntos_pieza(p)])
    if campo is None and U["pos"]:
        campo = caja_de([(x, y) for x, y, c in U["pos"] if c in ("t", "a")])
    if campo is not None and (campo[2] <= campo[0] or campo[3] <= campo[1]):
        campo = None
    U["campo"] = campo
    piezas = U["piezas"]
    cubiertas = [(p[6], vertices(p[5])) for p in piezas if p[0] == "cubierta"]
    platillos = [(p[6] or "SARCÓFAGO", p[1], p[2]) for p in piezas if p[0] == "platillo"]
    U["reparto"] = reparto_pos(U["pos"], campo, U["zonas"],
                               cubiertas if any(r for r, _ in cubiertas) else None,
                               platillos if (len(platillos) > 1 or any(p[6] for p in piezas
                                                                       if p[0] == "platillo")) else None)
    # Sesiones de antes de que el juego apuntara dónde está la bola: cuentan en los
    # golpes, pero no en el mapa ni en los tercios.
    U["sin_pos"] = sum(1 for s in sesiones if not any(R["pos"] for R in s.tramos))
    # Pieza a pieza: cada golpe, a su pieza. Un tramo cuenta para una clase de pieza
    # si se ha podido decir a cuál le dio (o no le dio a ninguna); si no, se queda
    # fuera de esa cuenta, y sus minutos también.
    por_tipo = {}
    for i, p in enumerate(piezas):
        por_tipo.setdefault(p[0], []).append(i)
    U["por_tipo"] = por_tipo
    pg, den = Counter(), Counter()
    hay_sitio = False
    pts_pago, pts_palazo, palazo_alta = [], [], []
    for s in sesiones:
        for R in s.tramos:
            cuenta = {k: Counter() for k in VERBO}
            vistos, dados = Counter(), Counter()
            for (tipo, a, b, c) in R.get("sitios", []):
                i, pt, sit = atribuir(tipo, a, b, c, piezas, por_tipo)
                hay_sitio = hay_sitio or sit
                if pt is not None and tipo in PAGAN:
                    pts_pago.append(pt)
                if tipo == "banco":
                    continue
                k = PIEZA_DE[tipo]
                vistos[k] += 1
                if i is not None:
                    dados[k] += 1
                    cuenta[k][i] += 1
            for sp in R.get("tiros_pos", []):
                vistos["pala"] += 1
                if sp is None:
                    continue
                hay_sitio = True
                pts_palazo.append(sp)
                i = mas_cercana(por_tipo.get("pala", []), piezas, sp)
                palazo_alta.append(i is not None and piezas[i][5].strip().lower() == "a")
                if i is not None:
                    dados["pala"] += 1
                    cuenta["pala"][i] += 1
            for k in VERBO:
                if vistos[k] == 0 or dados[k] > 0:
                    den[k] += R["minutos"]
                    pg.update(cuenta[k])
    U["pg"], U["den"], U["hay_sitio"] = pg, den, hay_sitio
    U["pts_pago"], U["pts_palazo"], U["palazo_alta"] = pts_pago, pts_palazo, palazo_alta
    return U


def frase_sin_pos(U):
    n = U.get("sin_pos", 0)
    if not U["pos"] or not n:
        return ""
    donde = "las zonas" if U.get("zonas") else "los tercios"
    return (f"El mapa y {donde} salen solo de las partidas que apuntaban dónde estaba la bola: "
            f"{cuantos(n, 'sesión', 'sesiones')} de antes no lo apunta{'' if n == 1 else 'n'} y no entra"
            f"{'' if n == 1 else 'n'} aquí, aunque sí en los golpes y los raíles.")


def reparto_pos(pos, campo, zonas=None, cubiertas=None, platillos=None):
    """Qué parte del tiempo pasa la bola en cada sitio. La bola libre en el tablero
    va por zonas si la mesa las dice y, si no, por tercios de su altura dentro del
    campo. Las cubiertas y los platillos van por su nombre si lo traen."""
    if not pos:
        return None
    n = Counter()
    for x, y, c in pos:
        if c == "t":
            if zonas:
                z = zona_de(zonas, x, y)
                n["zona:" + z if z is not None else "fuera"] += 1
                continue
            if campo is None:
                n["tablero"] += 1
                continue
            y0, y1 = campo[1], campo[3]
            k = int(3 * (y - y0) / (y1 - y0)) if y1 > y0 else 1
            n[("arriba", "medio", "abajo")[min(2, max(0, k))]] += 1
        elif c == "a":
            k = "cubierta"
            for rot, vs in (cubiertas or []):
                if rot and len(vs) >= 3 and en_poligono(x, y, vs):
                    k = "cub:" + rot
                    break
            n[k] += 1
        elif c == "r":
            n["railes"] += 1
        elif c == "p":
            if platillos:
                rot = min(platillos, key=lambda q: math.hypot(x - q[1], y - q[2]))[0]
                n["plat:" + rot] += 1
            else:
                n["platillo"] += 1
        elif c == "s":
            n["carril"] += 1
        else:
            n["otro"] += 1
    tot = sum(n.values())
    rep = {k: v / tot for k, v in n.items()} | {"_n": tot}
    if zonas:
        rep["_zonas"] = [z[0] for z in zonas]
    if cubiertas:
        rep["_cubiertas"] = list(dict.fromkeys(r for r, _ in cubiertas if r))
    if platillos:
        rep["_platillos"] = list(dict.fromkeys(q[0] for q in platillos))
    return rep


def y_lista(xs):
    xs = list(xs)
    return xs[0] if len(xs) == 1 else ", ".join(xs[:-1]) + " y " + xs[-1]


def frase_reparto(rep):
    if rep is None:
        return ""
    p = lambda k: pct(rep.get(k, 0.0))
    if "_zonas" in rep:
        zs = [f"el {p('zona:' + z)} en {z}" for z in rep["_zonas"]]
        if rep.get("fuera", 0) > 0:
            zs.append(f"el {p('fuera')} fuera de las zonas")
        zs[0] = zs[0].replace(" en ", " del tiempo en ", 1)
        partes = ["La bola pasa, suelta por el tablero, " + y_lista(zs)]
    elif "tablero" in rep:
        partes = [f"La bola pasa el {p('tablero')} del tiempo suelta por el tablero"]
    else:
        partes = [f"La bola pasa el {p('arriba')} del tiempo en el tercio de arriba del tablero, el {p('medio')} "
                  f"en el del medio y el {p('abajo')} en el de abajo"]
    resto = [f"el {p('railes')} dentro de los raíles"]
    if "_cubiertas" in rep:
        resto += [f"el {p('cub:' + r)} en {articulo(r)}" for r in rep["_cubiertas"]]
        if rep.get("cubierta", 0) > 0:
            resto.append(f"el {p('cubierta')} en otra cubierta alta")
    else:
        resto.append(f"el {p('cubierta')} en la cubierta alta")
    if "_platillos" in rep:
        resto += [f"el {p('plat:' + r)} dentro {de(articulo(r))}" for r in rep["_platillos"]
                  if rep.get("plat:" + r, 0) > 0]
    elif rep.get("platillo", 0) > 0:
        resto.append(f"el {p('platillo')} dentro del SARCÓFAGO")
    resto.append(f"el {p('carril')} en el carril de saque")
    if rep.get("otro", 0) > 0:
        resto.append(f"y el {p('otro')} en sitios que la hoja no conoce")
    else:
        resto[-1] = "y " + resto[-1]
    minutos = rep["_n"] * PASO_POS / 60.0
    return (partes[0] + "; " + ", ".join(resto) + f". Cuenta solo el rato con la bola en juego "
            f"({num(minutos, 1)} min).")


def filas_tercios(rep):
    if rep is None:
        return []
    f = []
    if "_zonas" in rep:
        f += [(z, rep.get("zona:" + z, 0.0)) for z in rep["_zonas"]]
        if rep.get("fuera", 0) > 0:
            f.append(("Fuera de las zonas", rep["fuera"]))
    elif "tablero" in rep:
        f.append(("Suelta por el tablero", rep.get("tablero", 0.0)))
    else:
        f += [("Tercio de arriba del tablero", rep.get("arriba", 0.0)),
              ("Tercio del medio", rep.get("medio", 0.0)),
              ("Tercio de abajo", rep.get("abajo", 0.0))]
    f.append(("Dentro de los raíles", rep.get("railes", 0.0)))
    if "_cubiertas" in rep:
        f += [(f"{r} (cubierta alta)", rep.get("cub:" + r, 0.0)) for r in rep["_cubiertas"]]
        if rep.get("cubierta", 0) > 0:
            f.append(("Otra cubierta alta", rep["cubierta"]))
    else:
        f.append(("Cubierta alta", rep.get("cubierta", 0.0)))
    if "_platillos" in rep:
        f += [(mayus(f"dentro {de(articulo(r))}"), rep["plat:" + r]) for r in rep["_platillos"]
              if rep.get("plat:" + r, 0) > 0]
    elif rep.get("platillo", 0) > 0:
        f.append(("Dentro del SARCÓFAGO", rep["platillo"]))
    f.append(("Carril de saque", rep.get("carril", 0.0)))
    if rep.get("otro", 0) > 0:
        f.append(("Otros sitios", rep["otro"]))
    return f


COMO_ZONAS = ("La parte del tiempo es la de la bola suelta por el tablero. Los golpes que pagan (los que suman "
              "repique) y los palazos se cuentan por cada minuto que la bola pasa suelta en esa zona: una zona con "
              "mucho tiempo y pocos golpes es una zona de paso. Los palazos de una pala que está en una cubierta "
              "alta no entran aquí, porque el rato que la bola pasa en la cubierta tampoco.")


def filas_zonas(U):
    """«Qué pasa en cada zona»: parte del tiempo, y golpes que pagan y palazos por
    minuto que la bola pasa suelta en ella. Solo con zonas."""
    rep, zonas = U["reparto"], U.get("zonas") or []
    if not zonas or rep is None or "_zonas" not in rep:
        return []
    nombres = list(rep["_zonas"])
    fuera = rep.get("fuera", 0) > 0
    pagos, palazos = Counter(), Counter()
    for x, y in U.get("pts_pago", []):
        pagos[zona_de(zonas, x, y) or "fuera"] += 1
    altas = U.get("palazo_alta", [])
    for k, (x, y) in enumerate(U.get("pts_palazo", [])):
        # El palazo de una pala que está en una cubierta alta (la del CORO) no es de
        # ninguna zona: el rato que la bola pasa en la cubierta tampoco cuenta en ellas,
        # y contarlo doblaba los palazos por minuto de la zona que tiene debajo.
        if k < len(altas) and altas[k]:
            continue
        palazos[zona_de(zonas, x, y) or "fuera"] += 1
    if pagos.get("fuera") or palazos.get("fuera"):
        fuera = True
    filas = []
    for z in nombres + (["fuera"] if fuera else []):
        parte = rep.get("zona:" + z if z != "fuera" else "fuera", 0.0)
        tmin = parte * rep["_n"] * PASO_POS / 60.0
        sitio = U.get("hay_sitio") and tmin > 0
        filas.append({"zona": z if z != "fuera" else "Fuera de las zonas", "parte": parte, "min": tmin,
                      "pagos": pagos.get(z, 0) / tmin if sitio else None,
                      "palazos": palazos.get(z, 0) / tmin if sitio else None})
    return filas


def grupos_de(U, tipo, indices, rot, art):
    """Las piezas de una fila, juntas por su nombre: [(nombre, con artículo, índices)]."""
    piezas = U["piezas"]
    g = {}
    for i in indices:
        p = piezas[i]
        if p[6]:
            clave = (p[6], articulo(p[6]))
        elif tipo == "pala":
            clave = ("alta",) if p[5].strip().lower() == "a" else (("izq",) if p[4] < 0 else ("der",))
        else:
            clave = (rot, art)
        g.setdefault(clave, []).append(i)
    out = []
    for clave, idx in g.items():
        if len(clave) == 1:          # pala sin nombre: por su sitio
            lado = {"izq": "izquierda", "der": "derecha", "alta": "de la cubierta alta"}[clave[0]]
            if len(idx) == 1:
                out.append((f"Pala {lado}", f"la pala {lado}", idx))
            else:
                lado = {"izq": "de la izquierda", "der": "de la derecha"}.get(clave[0], lado)
                out.append((f"Palas {lado}", f"las palas {lado}", idx))
        elif clave == (rot, art) and len(idx) == 1 and tipo in ART_UNO:
            out.append((clave[0], ART_UNO[tipo], idx))      # una sola del nombre de siempre: «el SARCÓFAGO»
        else:
            out.append((clave[0], clave[1], idx))
    return out


def filas_uso(U):
    """Las filas de la tabla de golpes: (rótulo, cuántas hay, por minuto, por pieza),
    y, si los golpes traen su sitio, cuánto recibe cada pieza."""
    inv, g, m = U["inv"], U["golpes"], U["minutos"]
    piezas = U["piezas"]
    por_tipo = U.get("por_tipo", {})
    pg, den = U.get("pg", Counter()), U.get("den", Counter())
    hs = U.get("hay_sitio", False)
    filas = []
    claves = [f[0] for f in FILAS_USO]
    extra = sorted({k for k in list(g) + list(inv) if k.startswith("diana:") and k not in claves})
    lista = list(FILAS_USO)
    for k in extra:
        n = k.split(":", 1)[1]
        lista.insert(5, (k, k, f"Dianas del grupo {n}", f"Cada diana del grupo {n} cae una vez",
                         f"Las dianas del grupo {n}, entre todas, caen una vez",
                         f"Las dianas del grupo {n} no han caído ni una vez"))
    bancos = sorted({k for k in g if k.startswith("banco:") and k not in claves})
    for k in bancos:
        n = k.split(":", 1)[1]
        lista.insert(claves.index("torno") + len(extra) + bancos.index(k),
                     (k, None, f"Dianas del grupo {n} tiradas todas", None, None, None))

    def de_banco(n):
        return [i for i in por_tipo.get("diana", []) if (piezas[i][5].strip() or "0") == n]

    def nombre_banco(n):
        return next((piezas[i][6] for i in de_banco(n) if piezas[i][6]), "")

    for (ev, pieza, rot, una, todas, nunca) in lista:
        tipo = PIEZA_DE.get(ev.split(":")[0])
        if ev.startswith("diana:"):
            idx = de_banco(ev.split(":", 1)[1])
        elif tipo:
            idx = por_tipo.get(tipo, [])
        else:
            idx = []
        art = ART_DEFECTO.get(ev, f"las dianas del grupo {ev.split(':', 1)[-1]}" if ev.startswith("diana:") else "")
        if ev.startswith("diana:") or ev.startswith("banco:"):
            nb = nombre_banco(ev.split(":", 1)[1])
            if nb and ev.startswith("diana:"):
                rot, art = nb, articulo(nb)
                todos = "todas" if genero(art) == "una" else "todos"
                if len(idx) == 1:
                    una = todas = f"{mayus(art)} cae una vez"
                    nunca = f"{mayus(art)} no ha caído ni una vez"
                else:
                    una = f"Cada {genero(art)} {de(art)} cae una vez"
                    todas = f"{mayus(art)}, entre {todos}, caen una vez"
                    nunca = f"{mayus(art)} no han caído ni una vez"
            elif nb:
                rot = f"{nb}, el grupo entero tirado"
        hay = inv.get(pieza, 0) if pieza else None
        veces = g.get(ev, 0)
        if veces == 0 and not hay:
            continue
        d = den.get(tipo, 0.0) if tipo else 0.0
        partir = (tipo in SE_PARTEN and d > 0 and idx
                  and (any(piezas[i][6] for i in idx) or (tipo == "pala" and hs)))
        if partir and tipo != "pala":
            for (nombre, con_art, gi) in grupos_de(U, tipo, idx, rot, art):
                filas.append(fila_grupo(ev, tipo, nombre, con_art, gi, pg, d, hs))
            continue
        por_min = veces / m if m > 0 else None
        por_pieza = por_min / hay if (por_min is not None and hay) else None
        tasas = [pg[i] / d for i in idx] if (hs and d > 0 and idx and tipo != "pala") else None
        if tipo == "pala":
            por_pieza = None            # los palazos no se reparten entre las palas: cada una va en su fila
        filas.append({"ev": ev, "rotulo": rot, "hay": hay, "veces": veces, "min": por_min, "pieza": por_pieza,
                      "una": una, "todas": todas, "nunca": nunca, "tipo": tipo, "art": art, "tasas": tasas,
                      "den": m, "grupo": False})
        if partir:
            for (nombre, con_art, gi) in grupos_de(U, tipo, idx, rot, art):
                filas.append(fila_grupo(ev, tipo, nombre, con_art, gi, pg, d, hs))
    return filas


def fila_grupo(ev, tipo, nombre, con_art, idx, pg, d, hs):
    veces = sum(pg[i] for i in idx)
    por_min = veces / d
    return {"ev": ev, "rotulo": nombre, "hay": len(idx), "veces": veces, "min": por_min,
            "pieza": por_min / len(idx), "una": None, "todas": None, "nunca": None, "tipo": tipo, "art": con_art,
            "tasas": [pg[i] / d for i in idx] if hs else None, "den": d, "grupo": True}


def mas_menos(f):
    """«la que más 12,1 · la que menos 0,3», o «—» si no se sabe o hay una sola."""
    t = f.get("tasas")
    if not t or len(t) < 2 or max(t) == 0:
        return "—"
    return f"la que más {num(max(t), 1)} · la que menos {num(min(t), 1)}"


NOTA_CAE_SOLA = ("Donde pone «la bola cae sola» no se entra de un palazo: la bola cae ahí al rodar por encima, "
                 "y cada caída se cuenta como una entrada.")


def filas_railes(U):
    nombres = set(U["railes"]) | {k.split(":", 1)[1] for k in U["inv"] if k.startswith("rail:")}
    filas = []
    m = U["minutos"]
    rot = U.get("rot_rail", {})
    for n in sorted(nombres, key=orden_rail):
        c = U["railes"].get(n, Counter())
        e = c.get("r_in", 0)
        # Un túnel SIN BOCA (un SUMIDERO: la bola cae en él sola, al rodar por encima) trae
        # sus salidas y ninguna entrada. Cada salida es una caída: si no se cuenta, la hoja
        # dice «no se ha entrado ni una vez» de un túnel por el que pasa media partida.
        acaban = c.get("r_out", 0) + c.get("r_fail", 0) + c.get("r_dev", 0)
        sola = e == 0 and (acaban > 0 or n.startswith("sumidero"))
        if e == 0:
            e = acaban
        filas.append({"nombre": n, "rotulo": rot.get(n) or rotulo_rail(n), "entra": e, "sola": sola,
                      "min": e / m if m > 0 else None,
                      "sale": c.get("r_out", 0) / e if e else None, "falla": c.get("r_fail", 0) / e if e else None,
                      "vuelve": c.get("r_dev", 0) / e if e else None,
                      "resto": e - c.get("r_out", 0) - c.get("r_fail", 0) - c.get("r_dev", 0)})
    # Dos raíles con el mismo nombre: se dice cuál es cada uno.
    vistos = Counter(f["rotulo"] for f in filas)
    for f in filas:
        if vistos[f["rotulo"]] > 1:
            f["rotulo"] += f" ({rotulo_rail(f['nombre']).lower()})"
    return filas


def cada(minutos_por_vez):
    """«cada 2,5 minutos», «cada minuto y medio»…, sin decimales de más."""
    if minutos_por_vez < 1.95:
        return f"cada {num(minutos_por_vez * 60)} segundos"
    return f"cada {num(minutos_por_vez, 1 if minutos_por_vez < 10 else 0)} minutos"


def cuantos_de(k, gen):
    return (gen if k == 1 else NUMEROS.get(k, num(k))) + " de"


def frases_piezas(f, ya_dicho):
    """Las piezas de una fila que casi no se usan, una a una (solo si el golpe trae su sitio)."""
    t = f.get("tasas")
    if not t or len(t) < 2 or f["veces"] == 0:
        return []
    una, nunca, casi1, casin, unidad = VERBO[f["tipo"]]
    art = f["art"]
    gen = genero(art)
    ceros = [x for x in t if x == 0]
    bajos = sorted(x for x in t if 0 < x and round(x, 1) < CASI_NADA)   # «1,0» ya no es «casi no»
    fr = []
    if ceros:
        k = len(ceros)
        fr.append(f"{mayus(cuantos_de(k, gen))} {art} no {'ha' if k == 1 else 'han'} {nunca} en "
                  f"{num(f['den'], 1)} minutos de juego.")
    if bajos and not ya_dicho:
        k = len(bajos)
        fr.append(f"{mayus(cuantos_de(k, gen))} {art} {casi1 if k == 1 else casin}: "
                  f"{y_lista([num(x, 1) for x in bajos])} {unidad} por minuto.")
    return fr


def frases_grupo(f):
    """Lo que casi no se usa de una fila con nombre propio (INCENSARIOS, RELICARIO…)."""
    una, nunca, _, _, _ = VERBO[f["tipo"]]
    art, n = f["art"], f["hay"]
    if f["veces"] == 0:
        return [f"{mayus(art)} no {'ha' if n == 1 else 'han'} {nunca} en {num(f['den'], 1)} minutos de juego."]
    if f["pieza"] < CASI_NADA:
        quien = mayus(art) if n == 1 else f"Cada {genero(art)} {de(art)}"
        return [f"{quien} {una} {cada(1.0 / f['pieza'])}."] + frases_piezas(f, True)
    return frases_piezas(f, False)


def frases_poco_uso(U):
    """Lo que casi no se usa, en llano."""
    fr = []
    m = U["minutos"]
    if m <= 0:
        return fr
    for f in filas_uso(U):
        if f["grupo"]:
            fr.extend(frases_grupo(f))
            continue
        if f["todas"] is None:          # los palazos y los grupos enteros: no se esperan a menudo
            continue
        if f["veces"] == 0:
            fr.append(f"{f['nunca']} en {num(m, 1)} minutos de juego.")
            continue
        if f["pieza"] is not None:      # se sabe cuántas hay: la cuenta es por pieza
            tasa = f["pieza"]
            frase = f["todas"] if (f["ev"] == "plat_in" and f["hay"] == 1) else f["una"]
        else:                           # no se sabe: todas juntas
            tasa, frase = f["min"], f["todas"]
        bajo = tasa is not None and tasa < CASI_NADA
        if bajo:
            fr.append(f"{frase} {cada(1.0 / tasa)}.")
        fr.extend(frases_piezas(f, bajo))
    for r in filas_railes(U):
        if r["nombre"] == "lanzadera":
            continue
        if r["entra"] == 0:
            fr.append((f"Por {r['rotulo']} no ha caído ni una bola" if r["sola"] else
                       f"En {r['rotulo']} no se ha entrado ni una vez") + f" en {num(m, 1)} minutos de juego.")
        elif r["min"] < CASI_NADA:
            fr.append((f"Por {r['rotulo']} cae una bola" if r["sola"] else
                       f"En {r['rotulo']} se entra una vez") + f" {cada(1.0 / r['min'])}.")
    return fr


def frase_parte_sitio(U):
    """Con sesiones con y sin el sitio de cada golpe, lo pieza a pieza sale solo de las que lo traen."""
    if not U.get("hay_sitio"):
        return ""
    # La clase de pieza que menos minutos ha podido repartir manda: los tornos y los
    # platillos van por su número y se reparten siempre, también en las sesiones viejas,
    # así que con el máximo esta nota no salía nunca. Una clase sin ningún minuto no
    # tiene columna pieza a pieza, y no cuenta.
    den = U.get("den", {})
    d = min((den.get(k, 0.0) for k in VERBO if den.get(k, 0.0) > 0), default=0.0)
    if d <= 0 or d >= U["minutos"] - 0.05:
        return ""
    return (f"Lo de cada pieza por separado sale solo de las partidas que apuntaban dónde golpeaba la bola "
            f"({num(d, 1)} de {num(U['minutos'], 1)} min).")


def tabla_inventario(U):
    """Lo que hay en la mesa que la bola no «golpea»: paredes, cubierta."""
    inv = U["inv"]
    partes = []
    # Con más de una cubierta, «en la cubierta alta» no es verdad: son de varias.
    en_cub = "en las cubiertas altas" if inv.get("cubierta", 0) > 1 else "en la cubierta alta"
    if inv.get("pared:t"):
        partes.append(cuantos(inv["pared:t"], "pared", "paredes") + " en el tablero")
    if inv.get("pared:a"):
        partes.append(cuantos(inv["pared:a"], "pared", "paredes") + " " + en_cub)
    if inv.get("cubierta"):
        partes.append("una cubierta alta" if inv["cubierta"] == 1 else f"{inv['cubierta']} cubiertas altas")
    if inv.get("pala"):
        partes.append(f"{cuantos(inv['pala'], 'pala')} ({inv.get('pala:t', 0)} en el tablero, "
                      f"{inv.get('pala:a', 0)} {en_cub})")
    rails = sorted((k.split(":", 1)[1] for k in inv if k.startswith("rail:")), key=orden_rail)
    if rails:
        rot = U.get("rot_rail", {})
        partes.append(cuantos(len(rails), "raíl", "raíles") + ": "
                      + ", ".join(rot.get(n) or rotulo_rail(n) for n in rails))
    if U.get("zonas"):
        partes.append(cuantos(len(U["zonas"]), "zona") + ": " + y_lista([z[0] for z in U["zonas"]]))
    return partes


# --- el mapa de calor

CALOR = "#1d4f91"


def svg_mapa(U, titulo):
    campo = U["campo"]
    if campo is None or not U["pos"]:
        return ""
    x0, y0, x1, y1 = campo
    nx = max(1, int(math.ceil((x1 - x0) / CELDA)))
    ny = max(1, int(math.ceil((y1 - y0) / CELDA)))
    cw, ch = (x1 - x0) / nx, (y1 - y0) / ny
    rej = Counter()
    for x, y, c in U["pos"]:
        if c in ("t", "a") and x0 <= x <= x1 and y0 <= y <= y1:
            rej[(min(nx - 1, int((x - x0) / cw)), min(ny - 1, int((y - y0) / ch)))] += 1
    mx = max(rej.values(), default=0)
    pts = [(x0, y0), (x1, y1)] + [q for p in U["piezas"] for q in puntos_pieza(p)]
    pts += [(z[1], z[2]) for z in U.get("zonas", [])] + [(z[3], z[4]) for z in U.get("zonas", [])]
    bx0, by0, bx1, by1 = caja_de(pts)
    ancho = bx1 - bx0
    fs = round(max(9.0, min(20.0, ancho / 30.0)), 1)
    pad = 2.5 * fs
    vb = (bx0 - pad, by0 - pad, ancho + 2 * pad, (by1 - by0) + 2 * pad)
    s = [f'<svg class="mapa" viewBox="{vb[0]:.1f} {vb[1]:.1f} {vb[2]:.1f} {vb[3]:.1f}" '
         f'xmlns="http://www.w3.org/2000/svg" role="img" aria-label="{html.escape(titulo)}">',
         f'<rect x="{vb[0]:.1f}" y="{vb[1]:.1f}" width="{vb[2]:.1f}" height="{vb[3]:.1f}" fill="#f4efe4"/>',
         f'<rect x="{x0:.1f}" y="{y0:.1f}" width="{x1 - x0:.1f}" height="{y1 - y0:.1f}" fill="#fffdf8" '
         f'stroke="#b9b2a3" stroke-width="1" stroke-dasharray="4 3"/>']
    for (i, j), n in sorted(rej.items()):
        op = 0.06 + 0.9 * math.sqrt(n / mx)
        s.append(f'<rect x="{x0 + i * cw:.1f}" y="{y0 + j * ch:.1f}" width="{cw:.1f}" height="{ch:.1f}" '
                 f'fill="{CALOR}" fill-opacity="{op:.2f}"/>')
    # Las zonas: un contorno de puntos y su nombre al margen, para no tapar piezas.
    nombres_zona = []
    for (nom, zx0, zy0, zx1, zy1) in U.get("zonas", []):
        s.append(f'<rect x="{zx0:.1f}" y="{zy0:.1f}" width="{zx1 - zx0:.1f}" height="{zy1 - zy0:.1f}" fill="none" '
                 f'stroke="#7a705c" stroke-opacity="0.6" stroke-width="1.2" stroke-dasharray="2 5"/>')
        if zx1 - zx0 >= 0.7 * (x1 - x0):      # una franja de lado a lado: el nombre, de pie, a la izquierda
            cx, cy = bx0 - pad * 0.45, (zy0 + zy1) / 2.0
            nombres_zona.append(f'<text x="{cx:.1f}" y="{cy:.1f}" font-size="{fs * 0.9:.1f}" fill="#7a705c" '
                                f'text-anchor="middle" dominant-baseline="middle" letter-spacing="1" '
                                f'transform="rotate(-90 {cx:.1f} {cy:.1f})" '
                                f'font-family="system-ui,sans-serif">{html.escape(nom)}</text>')
        else:                                   # un rincón: el nombre en su esquina, pequeño
            nombres_zona.append(f'<text x="{zx0 + 3:.1f}" y="{zy0 + fs * 0.9:.1f}" font-size="{fs * 0.75:.1f}" '
                                f'fill="#7a705c" fill-opacity="0.8" font-family="system-ui,sans-serif">'
                                f'{html.escape(nom)}</text>')
    s.extend(nombres_zona)
    # Las piezas, encima.
    tinta, oro, rojo, verde, morado = "#2b2823", "#8a6a12", "#b3261e", "#2f7d4a", "#6b3fa0"
    rotulos = []
    for p in U["piezas"]:
        tipo, a1, b1, a2, b2, extra, nombre = p
        e = extra.strip().lower()
        if tipo == "cubierta":
            vs = [f"{vx:.1f},{vy:.1f}" for vx, vy in vertices(extra)]
            if len(vs) >= 3:
                s.append(f'<polygon points="{" ".join(vs)}" fill="{oro}" fill-opacity="0.08" stroke="{oro}" '
                         f'stroke-width="1.5" stroke-dasharray="6 4"/>')
            else:
                s.append(f'<rect x="{min(a1, a2):.1f}" y="{min(b1, b2):.1f}" width="{abs(a2 - a1):.1f}" '
                         f'height="{abs(b2 - b1):.1f}" fill="{oro}" fill-opacity="0.08" stroke="{oro}" '
                         f'stroke-width="1.5" stroke-dasharray="6 4"/>')
            if nombre:
                # Encima de su borde de arriba, para no pisar lo que lleva dentro (el platillo, la pala).
                rotulos.append(((a1 + a2) / 2.0, min(b1, b2) - fs * 0.35, nombre, oro, "middle"))
        elif tipo == "pared":
            if e == "a":
                s.append(f'<line x1="{a1:.1f}" y1="{b1:.1f}" x2="{a2:.1f}" y2="{b2:.1f}" stroke="{oro}" '
                         f'stroke-width="1.6" stroke-dasharray="5 3" stroke-linecap="round"/>')
            else:
                s.append(f'<line x1="{a1:.1f}" y1="{b1:.1f}" x2="{a2:.1f}" y2="{b2:.1f}" stroke="{tinta}" '
                         f'stroke-width="2" stroke-linecap="round"/>')
        elif tipo == "sling":
            s.append(f'<line x1="{a1:.1f}" y1="{b1:.1f}" x2="{a2:.1f}" y2="{b2:.1f}" stroke="{rojo}" '
                     f'stroke-width="3.5" stroke-linecap="round"/>')
        elif tipo == "diana":
            s.append(f'<line x1="{a1:.1f}" y1="{b1:.1f}" x2="{a2:.1f}" y2="{b2:.1f}" stroke="{verde}" '
                     f'stroke-width="4.5" stroke-linecap="round"/>')
        elif tipo == "bumper":
            s.append(f'<circle cx="{a1:.1f}" cy="{b1:.1f}" r="{max(2.0, a2):.1f}" fill="none" stroke="{rojo}" '
                     f'stroke-width="2.2"/>')
        elif tipo == "poste":
            s.append(f'<circle cx="{a1:.1f}" cy="{b1:.1f}" r="{max(2.0, a2):.1f}" fill="{tinta}"/>')
        elif tipo == "platillo":
            s.append(f'<circle cx="{a1:.1f}" cy="{b1:.1f}" r="{max(3.0, a2):.1f}" fill="none" stroke="{morado}" '
                     f'stroke-width="2.5" stroke-dasharray="4 2"/>')
            rotulos.append((a1, b1 - max(3.0, a2) - 0.4 * fs, nombre or "SARCÓFAGO", morado, "middle"))
        elif tipo == "torno":
            d = 0.45 * fs
            s.append(f'<path d="M{a1 - d:.1f} {b1:.1f}H{a1 + d:.1f}M{a1:.1f} {b1 - d:.1f}V{b1 + d:.1f}" '
                     f'stroke="{tinta}" stroke-width="2.2"/>')
        elif tipo == "pala":
            hx, hy = punta_pala(p)
            col = oro if e == "a" else "#55504a"
            s.append(f'<line x1="{a1:.1f}" y1="{b1:.1f}" x2="{hx:.1f}" y2="{hy:.1f}" stroke="{col}" '
                     f'stroke-width="6" stroke-linecap="round"/>')
        elif tipo == "rail":
            r = 0.45 * fs
            s.append(f'<circle cx="{a1:.1f}" cy="{b1:.1f}" r="{r:.1f}" fill="#fffdf8" stroke="{oro}" '
                     f'stroke-width="2"/>')
            s.append(f'<path d="M{a2:.1f} {b2 - r * 1.1:.1f}L{a2 + r:.1f} {b2 + r * 0.7:.1f}'
                     f'L{a2 - r:.1f} {b2 + r * 0.7:.1f}Z" fill="{oro}"/>')
            izq = a1 < (bx0 + bx1) / 2
            rotulos.append((a1 + (r + 3) * (1 if izq else -1), b1 + fs * 0.35, nombre or rotulo_rail(extra.strip()),
                            oro, "start" if izq else "end"))
    for (x, y, txt, col, anc) in rotulos:
        s.append(f'<text x="{x:.1f}" y="{y:.1f}" font-size="{fs}" font-weight="700" fill="{col}" '
                 f'text-anchor="{anc}" stroke="#fffdf8" stroke-width="{fs / 4:.1f}" paint-order="stroke" '
                 f'font-family="system-ui,sans-serif">{html.escape(txt)}</text>')
    s.append("</svg>")
    return "".join(s)


# ----------------------------------------------------------------- avisos de validez

def avisos_sesion(s):
    av = []
    if s.malas:
        av.append(f"{s.Etiqueta}: {s.malas} renglón{'es' if s.malas > 1 else ''} a medias (el fichero se cerró "
                  f"de golpe); se ha leído hasta el último renglón entero.")
    if s.piezas_malas:
        av.append(f"{s.Etiqueta}: {cuantos(s.piezas_malas, 'pieza')} de la lista de la mesa no se "
                  f"{'entiende; se ha dejado fuera' if s.piezas_malas == 1 else 'entienden; se han dejado fuera'}.")
    for R in s.tramos:
        if R["motivo"] == "cortado":
            av.append(f"{s.Etiqueta}: {en_tramo(R['clave'])} se cerró el juego a los "
                      f"{mmss(R['jugado'])}, sin acabar.")
        if not s.automatico and R["puls"].get("p", 0):
            av.append(f"{s.Etiqueta}, {en_tramo(R['clave'])}: el jugador automático pulsó las palas "
                      f"{cuantos(R['puls']['p'], 'vez', 'veces')} en un tramo de persona. Esas cifras no son "
                      f"solo vuestras.")
        rel, pau = R["relojes"], R["pausas"]
        pared = juego = 0.0
        for (t1, m1), (t2, m2) in zip(rel, rel[1:]):
            if any(t1 <= p <= t2 for p in pau) or t2 <= t1:
                continue
            pared += (m2 - m1) / 1000.0
            juego += t2 - t1
        if juego >= 20.0 and pared > juego * 1.05:
            av.append(f"{s.Etiqueta}, {en_tramo(R['clave'])}: el juego fue a cámara lenta (el reloj de la pared "
                      f"corrió un {pct(pared / juego - 1.0)} más que el del juego). El ordenador no daba "
                      f"abasto: las bolas duran más de lo que se ha sentido.")
    return av


# ----------------------------------------------------------------- la hoja

PREGUNTAS = [
    ("duelo", "¿Sirve de algo apuntar?",
     "Lo que se saca aporreando sin mirar, dividido entre lo que se saca apuntando. Cada uno consigo mismo, "
     "con los tramos completos de 5 minutos. «Lo que se saca» es lo que baja de la campana a la vela por "
     "minuto, con las reglas nuevas. Ojo: esta cifra baila sola. Con el mismo jugador automático en los seis "
     "tramos, que tendría que dar 100 %, salió 92 %: una diferencia de menos de 10 puntos no significa nada "
     "con tan pocos tramos. Por eso, cerca de un corte sale en ámbar, y con menos de dos tramos completos de "
     "cada forma no se le pone color."),
    ("vida", "¿Cuánto dura la bola?",
     "Desde que sale del lanzador hasta que se pierde, más un segundo. La mitad de las bolas duran menos que "
     "este número y la otra mitad, más. Cuenta lo jugado a vuestro aire y apuntando."),
    ("pierde", "¿Pierde bolas como estaba previsto?",
     "Bolas perdidas por minuto, y lo que baja de la campana a la vela por minuto. La noche está calculada con "
     "un jugador automático: si jugáis mucho mejor que él, la noche os quedará corta de dificultad."),
    ("campana", "¿Cada cuánto toca la campana?",
     "Con las reglas nuevas, calculadas desde lo que ha pasado en la mesa. La mitad de las veces tarda menos "
     "que este número. Cuenta lo jugado a vuestro aire y apuntando, donde la campana nueva va por dentro sin "
     "verse; las noches, donde se ve, van aparte al final de la línea."),
    ("cuna", "¿Se para la bola en la pala?",
     "Parte del tiempo de juego con la bola quieta encima de una pala levantada."),
    ("parar", "¿Sirve de algo pararla?",
     "Las bolas que alguna vez se pararon en la pala frente a las que no: cuánto duran (la mitad de ellas) y "
     "cuánto suman por minuto."),
    ("muertos", "¿Hay ratos muertos?",
     "El rato más largo sin que la bola golpee nada que dé puntos, dentro de una misma bola y sin contar el "
     "saque. La campana no entra en esta cuenta."),
    ("noveo", "¿Se perdió de vista la bola?",
     "Las veces que se pulsó B para decir «no veo la bola»."),
]


# Cómo se dice en el resumen de arriba que una pregunta ha dado aviso.
ALARMA = {"vida": "las bolas duran poco", "pierde": "jugáis mejor de lo calculado y la noche puede quedar fácil",
          "campana": "la campana tarda demasiado en tocar", "cuna": "mucho rato con la bola parada en la pala",
          "parar": "parar la bola no paga", "muertos": "hay ratos en los que no pasa nada",
          "noveo": "se perdió de vista la bola"}

NOTA_USO = ("La mesa de hoy es un banco de pruebas visual; lo que se mida en ella es la línea de base con la "
            "que comparar una mesa más rica, no un veredicto sobre el juego.")
NOTA_USO_OTRA = ("Esta mesa va aparte de la de hoy: sus cifras no se mezclan con las de ninguna otra mesa. "
                 "Lo que sale aquí describe cómo se usa, no es un veredicto sobre el juego.")


def nota_uso(mesa):
    """La nota del banco de pruebas es de la mesa de hoy; otra mesa lleva la suya."""
    return NOTA_USO if (mesa or MESA_POR_DEFECTO) == MESA_POR_DEFECTO else NOTA_USO_OTRA


NOTA_AUTO = ("«Jugador automático» es el ordenador jugando solo, sin manos: no es una persona. Las frases de "
             "debajo están escritas para personas («jugáis», «paráis»); aquí hablan de él.")


def resumen_jugado(P):
    aire = sum(R["jugado"] for R in P["aire"]) / 60.0
    duelo_ok = len(P["apuntar"]) + len(P["aporrear"])
    noches = tabla_noches(P)
    cortadas = sum(1 for f in noches if not f["acabada"])
    partes = [f"a mi aire, {num(aire, 0 if abs(aire - round(aire)) < 0.05 else 1)} de 20 min",
              f"apuntar contra aporrear, {duelo_ok} tramo{'s' if duelo_ok != 1 else ''} completo"
              f"{'s' if duelo_ok != 1 else ''} de 6"
              + (f" (en {len(P['sesiones_duelo'])} sesiones)" if len(P["sesiones_duelo"]) > 1 else ""),
              f"noches: {len(noches)}"
              + (f" ({cortadas} dejada{'s' if cortadas != 1 else ''} antes de que se apagara la vela)"
                 if cortadas else "")]
    return nombre_de(P) + ": " + "; ".join(partes) + "."


def frases_resumen(personas):
    fr = []
    for P in personas:
        f = P["filas"]["duelo"]
        n = nombre_de(P)
        if f.estado == GRIS and f.valor != "—":
            fr.append(f"{n} ha jugado muy poco duelo todavía: sale {f.valor}, pero con tan poco jugado esa "
                      f"cifra no dice nada, y la pregunta principal sigue sin respuesta.")
        elif f.estado == GRIS:
            fr.append(f"{n} aún no ha completado el duelo de apuntar contra aporrear, así que la pregunta "
                      f"principal sigue sin respuesta.")
        elif f.estado == VERDE:
            fr.append(f"{n}: aporreando saca el {f.valor} de lo que saca apuntando; apuntar paga.")
        elif f.estado == AMBAR and P.get("duelo_cerca"):
            fr.append(f"{n}: aporreando saca el {f.valor} de lo que saca apuntando; está demasiado cerca del "
                      f"corte para decidir con tan pocos tramos, y hay que jugar más.")
        elif f.estado == AMBAR:
            fr.append(f"{n}: aporreando saca el {f.valor} de lo que saca apuntando; está en la franja de "
                      f"duda y hay que repetir la prueba otro día.")
        else:
            fr.append(f"{n}: aporreando saca el {f.valor} de lo que saca apuntando; en esta mesa apuntar "
                      f"casi no paga.")
    malas = []
    grises = []
    for clave, titulo, _ in PREGUNTAS[1:]:
        quien = [nombre_de(P) for P in personas if P["filas"][clave].estado in (ROJO, AMBAR)]
        if quien:
            malas.append(f"{ALARMA[clave]} ({', '.join(quien)})")
        if all(P["filas"][clave].estado == GRIS for P in personas):
            grises.append(titulo[1:-1].lower())
    if malas:
        fr.append("Hay que mirar: " + "; ".join(malas) + ".")
    else:
        fr.append("Ninguna de las demás preguntas da un aviso.")
    if grises:
        fr.append("Aún no se puede decir: " + "; ".join(grises) + ".")
    return fr


def tabla_noches(P):
    """Cada noche. «Acabada» es que se apagó la vela; las demás se cortaron (se
    dejaron o se cerró el juego). En ficheros viejos puede haber `n_fin` en una
    noche abandonada: manda el motivo de `tramo_fin`."""
    filas = []
    for R in P["noches"]:
        nf = R["n_fin"]
        mayor = max((x[2] for x in R["toques"]), default=0.0)
        acabada = R["motivo"] == "vela" or (R["motivo"] == "cortado" and nf is not None)
        if nf is not None and acabada:
            dur, horas, alba = nf
        else:
            dur = R["jugado"]
            horas = nf[1] if nf is not None else R["n_horas"]
            alba = (nf[2] if nf is not None else False) or R["n_alba"] or horas >= 4
        filas.append({"clave": R["clave"], "sesion": R["sesion"], "dur": dur, "horas": horas, "alba": alba,
                      "toques": len(R["toques"]), "mayor": mayor, "acabada": acabada,
                      "sesion_txt": R["sesion_txt"]})
    # Con noches de varias sesiones, «noche 1» se repite: se dice de qué sesión es.
    varias = len({f["sesion"] for f in filas}) > 1
    for f in filas:
        f["rotulo"] = nombre_tramo(f["clave"]) + (f", {f['sesion_txt']}" if varias else "")
    return filas


def frase_noches(filas):
    ac = [f for f in filas if f["acabada"]]
    co = len(filas) - len(ac)
    if not filas:
        return ""
    if co == 0:
        t = ("La noche acabó con la vela apagada." if len(ac) == 1
             else f"Las {len(ac)} noches acabaron con la vela apagada.")
    elif not ac:
        t = ("La noche se dejó antes de que se apagara la vela" if co == 1 else
             f"Las {co} noches se dejaron antes de que se apagara la vela") + \
            ": su duración no dice cuánto aguanta una noche, y no se compara."
    else:
        t = (f"De {cuantos(len(filas), 'noche')}, {len(ac)} acab{'ó' if len(ac) == 1 else 'aron'} con la vela "
             f"apagada y {co} se dej{'ó' if co == 1 else 'aron'} antes: la duración de "
             f"{'esa' if co == 1 else 'esas'} no cuenta para comparar.")
    if ac:
        dm = mediana([f["dur"] for f in ac]) / 60.0
        hm = mediana([f["horas"] for f in ac])
        if len(ac) == 1:
            quien = "La que acabó duró" if co else "Duró"
        else:
            quien = "Las que acabaron duraron" if co else "Duraron"
        t += (f" {quien} {num(dm, 1)} min{'' if len(ac) == 1 else ' de mediana'} y "
              f"cumpli{'ó' if len(ac) == 1 else 'eron'} {num(hm, 0 if hm == int(hm) else 1)} "
              f"hora{'' if hm == 1 else 's'}.")
    return t


CSS = """
:root{--fondo:#f6f3ec;--papel:#fffdf8;--tinta:#22201c;--suave:#6b655b;--raya:#e2dccf;
--verde:#2f7d4a;--verde-f:#e3f2e7;--ambar:#9a6400;--ambar-f:#fbefd6;--rojo:#b3261e;--rojo-f:#fbe3e1;
--gris:#6f6a62;--gris-f:#ecebe7;--oro:#8a6a12}
@media (prefers-color-scheme: dark){:root:not([data-theme="light"]){--fondo:#17161a;--papel:#211f25;--tinta:#ece8df;
--suave:#a59f94;--raya:#38343d;--verde:#7fd39a;--verde-f:#1d3326;--ambar:#f0bd5c;--ambar-f:#3a2e15;
--rojo:#ff8f86;--rojo-f:#3d1d1c;--gris:#aaa59c;--gris-f:#2c2a2f;--oro:#e2c26b}}
:root[data-theme="dark"]{--fondo:#17161a;--papel:#211f25;--tinta:#ece8df;--suave:#a59f94;--raya:#38343d;
--verde:#7fd39a;--verde-f:#1d3326;--ambar:#f0bd5c;--ambar-f:#3a2e15;--rojo:#ff8f86;--rojo-f:#3d1d1c;
--gris:#aaa59c;--gris-f:#2c2a2f;--oro:#e2c26b}
*{box-sizing:border-box}
body{margin:0;background:var(--fondo);color:var(--tinta);font:16px/1.55 system-ui,-apple-system,"Segoe UI",
Roboto,sans-serif}
main{max-width:980px;margin:0 auto;padding:24px 16px 64px}
h1{font-size:1.7rem;margin:.2em 0 .1em;color:var(--oro);letter-spacing:.02em}
h2{font-size:1.25rem;margin:0 0 .3em}
h3{font-size:1.05rem;margin:1.2em 0 .4em}
p{margin:.4em 0}
.pie{color:var(--suave);font-size:.9rem}
.caja{background:var(--papel);border:1px solid var(--raya);border-radius:10px;padding:16px 18px;margin:18px 0}
.alarma{background:var(--rojo-f);border:2px solid var(--rojo);color:var(--rojo);font-weight:600}
.alarma li{font-weight:400;color:var(--tinta)}
.cuadra{color:var(--verde);font-size:.93rem;margin:.6em 0}
.como{color:var(--suave);font-size:.93rem;margin-bottom:.7em}
.fila{display:grid;grid-template-columns:150px 1fr;gap:4px 16px;padding:12px 0;border-top:1px solid var(--raya)}
.fila:first-of-type{border-top:0}
.quien{font-weight:600}
.valor{font-size:1.15rem;font-weight:650}
.compara{color:var(--suave);font-size:.88rem}
.sig{margin-top:4px}
.det{color:var(--suave);font-size:.9rem;margin-top:2px}
.chip{display:inline-block;font-size:.75rem;font-weight:700;letter-spacing:.05em;padding:2px 8px;
border-radius:99px;margin-right:8px;vertical-align:2px}
.verde{color:var(--verde);background:var(--verde-f)}.ambar{color:var(--ambar);background:var(--ambar-f)}
.rojo{color:var(--rojo);background:var(--rojo-f)}.gris{color:var(--gris);background:var(--gris-f)}
table{border-collapse:collapse;width:100%;font-size:.92rem;margin:.4em 0}
th,td{text-align:left;padding:5px 8px;border-bottom:1px solid var(--raya);vertical-align:top}
th{color:var(--suave);font-weight:600}
td.n,th.n{text-align:right;font-variant-numeric:tabular-nums}
.tabla{overflow-x:auto}
ul{margin:.3em 0;padding-left:1.2em}
.auto{border-style:dashed}
.nota{border-left:4px solid var(--oro);padding:6px 12px;margin:.6em 0;color:var(--suave);font-size:.93rem}
.chico{color:var(--suave);font-size:.85rem}
.mapa{display:block;width:100%;max-width:380px;height:auto;margin:.6em auto;border-radius:6px}
.leyenda{display:flex;align-items:center;gap:8px;justify-content:center;font-size:.85rem;color:var(--suave);
flex-wrap:wrap}
.barra{display:inline-block;width:120px;height:12px;border-radius:3px;border:1px solid var(--raya);
background:linear-gradient(90deg,#fffdf8,#1d4f91)}
code{word-break:break-all;font-size:.85em}
@media (max-width:620px){.fila{grid-template-columns:1fr}h1{font-size:1.4rem}}
"""


def etiqueta_estado(f):
    if f.estado == GRIS and f.valor != "—":
        return "POCOS DATOS"
    return NOMBRE_ESTADO[f.estado]


def esc(x):
    return html.escape(str(x))


def html_filas(personas, clave):
    out = []
    for P in personas:
        f = P["filas"][clave]
        out.append('<div class="fila"><div class="quien">' + esc(nombre_de(P)) + "</div><div>"
                   f'<div><span class="chip {f.estado}">{etiqueta_estado(f)}</span>'
                   f'<span class="valor">{esc(f.valor)}</span></div>'
                   + (f'<div class="compara">Se compara con: {esc(f.compara)}</div>' if f.compara else "")
                   + f'<div class="sig">{esc(f.significa)}</div>'
                   + (f'<div class="det">{esc(f.detalle)}</div>' if f.detalle else "") + "</div></div>")
    return "".join(out)


def html_duelo_detalle(P):
    pares = {}
    for R in P["tramos"]:
        if R["modo"] in ("apuntar", "aporrear"):
            n = R["clave"][len(R["clave"].rstrip("0123456789")):] or "?"
            pares.setdefault((R["sesion"], n), {})[R["modo"]] = R
    if not pares:
        return ""
    filas = []
    for (ses, n), d in sorted(pares.items(), key=lambda x: (x[0][0], int(x[0][1]) if x[0][1].isdigit() else 0)):
        a, p = d.get("apuntar"), d.get("aporrear")

        def celda(R):
            if R is None:
                return '<td class="n">—</td><td class="n">—</td>'
            m = R["minutos"]
            v = R["soltado"] / m if m > 0 else None
            pm = sum(R["puls"].values()) / m if m > 0 else None
            marca = "" if R["completo"] else " (incompleto)"
            return f'<td class="n">{num(v)}{marca}</td><td class="n">{num(pm)}</td>'

        r = ""
        if a and p and a["completo"] and p["completo"] and a["minutos"] > 0 and p["minutos"] > 0 and a["soltado"] > 0:
            r = pct((p["soltado"] / p["minutos"]) / (a["soltado"] / a["minutos"]))
        varias = len({k[0] for k in pares}) > 1
        cual = n
        if varias:
            R0 = a or p
            cual = f"{n} ({R0['sesion_txt'].split(' del ', 1)[-1]})"
        filas.append(f"<tr><td>{esc(cual)}</td>{celda(a)}{celda(p)}<td class=\"n\">{r}</td></tr>")
    ap, po = P["duelo_ap"], P["duelo_po"]
    return ('<div class="tabla"><table><tr><th>Par</th><th class="n">Apuntando: lo que baja por minuto</th>'
            '<th class="n">Pulsaciones por minuto</th><th class="n">Aporreando: lo que baja por minuto</th>'
            '<th class="n">Pulsaciones por minuto</th><th class="n">Aporrear ÷ apuntar</th></tr>'
            + "".join(filas) + "</table></div>"
            f'<p class="det">Pulsaciones de pala por minuto, en total: apuntando {num(ap["puls_min"])}, '
            f'aporreando {num(po["puls_min"])}. Si se parecen mucho, quizá no se jugó tan distinto.</p>')


REF_NOCHE = ("el jugador automático que no apunta (cada hora un 20 % más cara que la anterior): 8,6 min y 2 horas de "
             "mediana. El que apunta fino: 14,7 min y 6 horas.")


def html_noches(P, auto):
    filas = tabla_noches(P)
    if not filas:
        return ""
    t = "".join(f"<tr><td>{esc(f['rotulo'])}</td>"
                f"<td>{'se apagó la vela' if f['acabada'] else 'se dejó antes'}</td>"
                f"<td class=\"n\">{num(f['dur'] / 60.0, 1)} min</td><td class=\"n\">{f['horas']}</td>"
                f"<td>{'sí' if f['alba'] else 'no'}</td><td class=\"n\">{f['toques']}</td>"
                f"<td class=\"n\">{num(f['mayor'])}</td></tr>" for f in filas)
    hay_acabadas = any(f["acabada"] for f in filas)
    return (f"<h3>{esc(nombre_de(P))}</h3><p>{esc(frase_noches(filas))}</p><div class=\"tabla\"><table><tr>"
            "<th>Noche</th><th>Cómo acabó</th><th class=\"n\">Duró</th><th class=\"n\">Horas cumplidas</th>"
            "<th>Vio el alba</th><th class=\"n\">Toques de campana</th><th class=\"n\">El toque más grande</th></tr>"
            + t + "</table></div>"
            + (f"<p class=\"compara\">Se compara con (solo las que acabaron con la vela apagada): "
               f"{esc(REF_NOCHE + (NOTA_REF_OTRA_MESA if P.get('mesa', MESA_POR_DEFECTO) != MESA_POR_DEFECTO else ''))}</p>"
               if hay_acabadas else ""))


def bloque_personas(personas, auto):
    h = []
    for clave, titulo, como in PREGUNTAS:
        h.append(f'<section class="caja{" auto" if auto else ""}"><h2>{esc(titulo)}</h2>'
                 f'<p class="como">{esc(como)}</p>{html_filas(personas, clave)}')
        if clave == "duelo":
            for P in personas:
                d = html_duelo_detalle(P)
                if d:
                    h.append(f"<h3>{esc(nombre_de(P))}: los tramos uno por uno</h3>{d}")
            if auto:
                h.append('<p class="compara">Se compara con lo medido en la investigación: el que pega al azar '
                         'saca el 98 % de lo que saca el que apunta regular, y el 63 % de lo que saca el que '
                         'apunta fino.</p>')
        h.append("</section>")
    noches = "".join(html_noches(P, auto) for P in personas)
    h.append(f'<section class="caja{" auto" if auto else ""}"><h2>La noche</h2>'
             '<p class="como">Cada noche jugada: cómo acabó (con la vela apagada o dejándola antes), cuánto duró, '
             'cuántas horas se cumplieron, si se vio el alba (la hora 4), cuántas veces tocó la campana y lo más '
             'grande que bajó de la campana a la vela de una vez.</p>'
             + (noches or '<p><span class="chip gris">SIN DATOS</span>No se ha jugado ninguna noche.</p>')
             + "</section>")
    incom = [(P, R) for P in personas for R in P["incompletos"]]
    if incom:
        h.append('<section class="caja"><h2>Tramos que no entran en el duelo</h2><p class="como">Se jugó menos '
                 'del 90 % de su tiempo.</p><ul>'
                 + "".join(f"<li>{esc(nombre_de(P))}: {esc(nombre_tramo(R['clave']))}, "
                           f"{mmss(R['jugado'])} de {mmss(R['previsto'])} ({esc(R['sesion_txt'])})</li>"
                           for P, R in incom) + "</ul></section>")
    return "".join(h)


def nombres_leyenda(U, tipo, defecto):
    """Cómo se llaman en esta mesa las piezas de una clase, para la leyenda del mapa:
    «BRASEROS e INCENSARIOS». Sin nombres propios queda el de siempre."""
    ns = []
    for p in U.get("piezas", []):
        if p[0] != tipo:
            continue
        if tipo == "diana":
            b = p[5].strip() or "0"
            n = p[6] or {"0": "LÁPIDAS", "1": "ESCUDOS"}.get(b, f"dianas del grupo {b}")
        else:
            n = p[6] or defecto
        if n not in ns:
            ns.append(n)
    if not ns:
        return defecto
    if len(ns) == 1:
        return ns[0]
    ult = ns[-1]
    y = "e" if ult.lower().startswith(("i", "í", "hi")) and not ult.lower().startswith(("hie", "hia")) else "y"
    return ", ".join(ns[:-1]) + f" {y} " + ult


def html_uso(U, mesa, quien, auto):
    """La sección «Qué usa la bola de la mesa». Descriptiva: sin colores de veredicto."""
    if U is None:
        return ""
    h = [f'<section class="caja{" auto" if auto else ""}"><h2>Qué usa la bola de la mesa {esc(nombre_mesa(mesa))}'
         f'{" · " + esc(quien) if quien else ""}</h2>', f'<p class="nota">{esc(nota_uso(mesa))}</p>',
         f'<p class="como">Cuenta todo lo jugado ({num(U["minutos"], 1)} min sin las esperas en el saque): a '
         f'vuestro aire, el duelo y las noches.</p>']
    if not U["piezas"]:
        h.append('<p class="chico">Estos ficheros no traen la lista de piezas de la mesa (son de antes de que el '
                 'juego la apuntara): no se puede decir cuántas hay de cada una.</p>')
    else:
        inv = tabla_inventario(U)
        if inv:
            h.append(f"<p>La mesa tiene, además de lo de la tabla: {esc('; '.join(inv))}.</p>")
        if U["mesa_cambia"]:
            h.append('<p class="chico">La lista de piezas no es igual en todas las sesiones: se enseña la de la '
                     'última.</p>')
    fu = filas_uso(U)
    if fu:
        hs = U.get("hay_sitio", False)
        h.append('<h3>Cuántas veces la golpea por minuto</h3><div class="tabla"><table><tr><th>Pieza</th>'
                 '<th class="n">Cuántas hay</th><th class="n">Golpes por minuto, todas juntas</th>'
                 '<th class="n">Por minuto, cada una</th>'
                 + ('<th class="n">Por minuto, la pieza que más recibe y la que menos</th>' if hs else "")
                 + "</tr>"
                 + "".join(f"<tr><td>{'&nbsp;&nbsp;· ' if f['grupo'] and f['tipo'] == 'pala' else ''}"
                           f"{esc(f['rotulo'])}</td><td class=\"n\">{'—' if not f['hay'] else f['hay']}"
                           f"</td><td class=\"n\">{num(f['min'], 1)}</td><td class=\"n\">"
                           f"{num(f['pieza'], 1) if f['pieza'] is not None else '—'}</td>"
                           + (f"<td class=\"n\">{esc(mas_menos(f))}</td>" if hs else "") + "</tr>" for f in fu)
                 + "</table></div>")
        if hs:
            h.append('<p class="chico">Cada golpe se le apunta a la pieza más cercana al sitio donde dio la bola; '
                     'cada palazo, a la pala más cercana al primer toque. Una pieza que casi no recibe nada al lado '
                     'de otras de su fila que sí reciben es una pieza que no trabaja.</p>')
            if frase_parte_sitio(U):
                h.append(f'<p class="chico">{esc(frase_parte_sitio(U))}</p>')
    fr = filas_railes(U)
    if fr:
        resto = any(r["resto"] > 0 for r in fr)
        h.append('<h3>Los raíles</h3><p class="como">Cuántas veces entra la bola por minuto, y cómo acaba cada '
                 'entrada: llega al final, se queda corta (no sube y vuelve), o sale por donde entró sin haberse '
                 'quedado corta.</p><div class="tabla"><table><tr><th>Raíl</th><th class="n">Entradas por '
                 'minuto</th><th class="n">Llega al final</th><th class="n">Se queda corta</th>'
                 '<th class="n">Vuelve por donde entró</th></tr>'
                 + "".join(f"<tr><td>{esc(r['rotulo'])}{' (el saque)' if r['nombre'] == 'lanzadera' else ''}"
                           f"{' (la bola cae sola)' if r['sola'] else ''}</td>"
                           f"<td class=\"n\">{num(r['min'], 2)}</td><td class=\"n\">{pct(r['sale'])}</td>"
                           f"<td class=\"n\">{pct(r['falla'])}</td><td class=\"n\">{pct(r['vuelve'])}</td></tr>"
                           for r in fr) + "</table></div>"
                 + (f'<p class="chico">{esc(NOTA_CAE_SOLA)}</p>' if any(r["sola"] for r in fr) else "")
                 + ('<p class="chico">Lo que falta hasta el 100 % son entradas que no acabaron de ninguna de las '
                    'tres formas (por ejemplo, porque se acabó el tramo con la bola dentro).</p>' if resto else ""))
    poco = frases_poco_uso(U)
    if poco:
        h.append("<h3>Lo que casi no se usa</h3><ul>" + "".join(f"<li>{esc(x)}</li>" for x in poco) + "</ul>")
    h.append("<h3>Dónde pasa el tiempo la bola</h3>")
    if not U["pos"]:
        h.append('<p class="chico">Estos ficheros no traen dónde estaba la bola (son de antes de que el juego lo '
                 'apuntara): no hay mapa.</p>')
    else:
        rep = U["reparto"]
        h.append(f"<p>{esc(frase_reparto(rep))}</p>")
        if frase_sin_pos(U):
            h.append(f'<p class="chico">{esc(frase_sin_pos(U))}</p>')
        mapa = svg_mapa(U, f"Mapa de dónde pasa el tiempo la bola en la mesa {nombre_mesa(mesa)}")
        if mapa:
            h.append(mapa)
            h.append('<div class="leyenda"><span>poco tiempo</span><span class="barra"></span><span>mucho tiempo'
                     '</span></div><p class="chico" style="text-align:center">Más oscuro = la bola pasa más tiempo '
                     'ahí (cada cuadrito mide unos 20 puntos de la mesa; cuenta la bola suelta, en el tablero y en '
                     'la cubierta alta).</p>')
            if U["piezas"]:
                h.append('<p class="chico">Encima, las piezas: paredes (rayas negras; en dorado discontinuo, las de '
                         f'la cubierta alta, y su contorno), {esc(nombres_leyenda(U, "bumper", "BRASEROS"))} '
                         f'(círculos rojos), gomas (rojo grueso), {esc(nombres_leyenda(U, "diana", "LÁPIDAS y ESCUDOS"))} '
                         f'(verde), postes (puntos negros), palas (gris grueso), '
                         f'{esc(nombres_leyenda(U, "torno", "TORNOS"))} (cruces), '
                         f'{esc(nombres_leyenda(U, "platillo", "SARCÓFAGO"))} (círculo morado) y los raíles: el '
                         'círculo con su nombre es por donde se entra, y el triángulo, por donde se sale.'
                         + (' Las zonas van con un contorno de puntitos y su nombre al margen.'
                            if U.get("zonas") else "") + '</p>')
            else:
                h.append('<p class="chico">Sin la lista de piezas solo se dibuja el borde del campo.</p>')
        tabla = "".join(f'<tr><td>{esc(k)}</td><td class="n">{pct(v)}</td></tr>' for k, v in filas_tercios(rep))
        h.append(f'<div class="tabla"><table><tr><th>Dónde</th><th class="n">Parte del tiempo</th></tr>{tabla}'
                 '</table></div>')
        fz = filas_zonas(U)
        if fz:
            h.append('<h3>Qué pasa en cada zona</h3><p class="como">' + esc(COMO_ZONAS) + '</p>'
                     '<div class="tabla"><table><tr><th>Zona</th><th class="n">Parte del tiempo</th>'
                     '<th class="n">Golpes que pagan, por minuto en ella</th>'
                     '<th class="n">Palazos, por minuto en ella</th></tr>'
                     + "".join(f'<tr><td>{esc(z["zona"])}</td><td class="n">{pct(z["parte"])}</td>'
                               f'<td class="n">{num(z["pagos"], 1)}</td><td class="n">{num(z["palazos"], 1)}</td>'
                               f'</tr>' for z in fz) + "</table></div>")
    h.append("</section>")
    return "".join(h)


def html_mesa(M, varias):
    """Todo lo de una mesa: personas, lo que usa la bola y la comprobación con el jugador automático."""
    h = []
    personas, autos = M["personas"], M["autos"]
    if varias:
        h.append(f'<h1 style="margin-top:1.6em">Mesa {esc(nombre_mesa(M["mesa"]))}</h1>')
    if personas:
        h.append('<section class="caja"><h2>Qué se ha jugado y qué falta</h2><ul>'
                 + "".join(f"<li>{esc(resumen_jugado(P))}</li>" for P in personas) + "</ul>"
                 '<h3>En pocas palabras</h3>'
                 + "".join(f"<p>{esc(x)}</p>" for x in frases_resumen(personas)) + "</section>")
        h.append(bloque_personas(personas, False))
        h.append(html_uso(M["uso_p"], M["mesa"], "personas" if autos else "", False))
    elif varias:
        h.append("<p>En esta mesa solo ha jugado el jugador automático.</p>")
    if autos:
        h.append('<h1 style="margin-top:1.6em">Comprobación con el jugador automático'
                 + (f' · mesa {esc(nombre_mesa(M["mesa"]))}' if varias else "") + "</h1>"
                 '<p>Estas partidas las ha jugado el ordenador solo, sin manos. No dicen nada de cómo jugáis '
                 'vosotros: sirven para comprobar que la hoja cuenta bien, porque sus cifras tienen que parecerse '
                 f'a las que se midieron en la investigación.</p><p class="nota">{esc(NOTA_AUTO)}</p>'
                 '<section class="caja auto"><h2>Qué ha jugado</h2><ul>'
                 + "".join(f"<li>{esc(resumen_jugado(P))}</li>" for P in autos) + "</ul></section>")
        h.append(bloque_personas(autos, True))
        h.append(html_uso(M["uso_a"], M["mesa"], "jugador automático", True))
    return "".join(h)


def escribir_html(ruta, carpeta, mesas, cruzado, cruce_ok, avisos, sin_datos, fecha, demo=None):
    h = ['<!doctype html><html lang="es"><head><meta charset="utf-8">'
         '<meta name="viewport" content="width=device-width,initial-scale=1">'
         '<title>Resultados de CRIPTA</title><style>' + CSS + "</style></head><body><main>",
         "<h1>Resultados de la prueba de CRIPTA</h1>",
         f'<p class="pie">Hecha el {esc(fecha)} con lo que el juego apuntó en <code>{esc(carpeta)}</code>.</p>']
    varias = len(mesas) > 1
    if len(mesas) == 1:
        h.append(f'<p class="pie">Mesa jugada: {esc(nombre_mesa(mesas[0]["mesa"]))}.</p>')
    elif varias:
        h.append(f'<p class="pie">Se han jugado {len(mesas)} mesas: '
                 f'{esc(" y ".join(nombre_mesa(M["mesa"]) for M in mesas))}. Cada una va aparte: sus cifras no '
                 'se mezclan.</p>')
    if cruzado:
        h.append('<div class="caja alarma"><p>El juego y esta hoja no cuentan igual; no os fieis de las cifras '
                 'hasta arreglarlo.</p><ul>' + "".join(f"<li>{esc(x)}</li>" for x in cruzado[:12])
                 + (f"<li>… y {len(cruzado) - 12} más.</li>" if len(cruzado) > 12 else "") + "</ul></div>")
    elif cruce_ok:
        h.append(f'<p class="cuadra">{esc(cruce_ok)}</p>')
    if sin_datos:
        h.append(f'<div class="caja"><p>{esc(sin_datos)}</p></div>')
    for M in mesas:
        h.append(html_mesa(M, varias))
    h.append(html_una_noche(demo))
    if avisos:
        h.append('<section class="caja"><h2>Avisos sobre los datos</h2><ul>'
                 + "".join(f"<li>{esc(a)}</li>" for a in avisos) + "</ul></section>")
    if demo is not None and not mesas:
        # Solo hay noches de UNA NOCHE: las palabras de abajo son de la prueba y no salen.
        h.append("</main></body></html>")
        with open(ruta, "w", encoding="utf-8") as fh:
            fh.write("".join(h))
        return
    h.append('<section class="caja"><h2>Las palabras de esta hoja</h2><ul>'
             "<li><b>Repique</b>: lo que suma cada golpe de la bola (braseros, lápidas, torno, sarcófago, los "
             "raíles que pagan). Se va guardando en la campana.</li>"
             "<li><b>Lo que baja de la campana a la vela</b>: cuando la campana toca, todo el repique guardado "
             "baja a la vela. Es la medida de «lo que se saca». Con las reglas nuevas, perder la bola derrama "
             "la mitad de lo guardado.</li>"
             "<li><b>Las reglas nuevas</b>: las de la noche. En los tramos a vuestro aire y del duelo la campana "
             "que se ve es la de hoy, pero esta hoja cuenta lo que habría pasado con la nueva.</li>"
             "<li><b>Jugador automático</b>: el ordenador jugando solo, no una persona. «El que no apunta» pega "
             "cuando la bola llega; «el que apunta regular» y «el fino» eligen el momento; «el que pega al azar» "
             "aporrea.</li>"
             "<li><b>Tiro</b>: cada palazo a la bola. La bola puede tocar la pala varias veces seguidas en un "
             "mismo palazo; los toques separados por menos de un tercio de segundo cuentan como un tiro.</li>"
             "<li><b>Mediana</b>: el valor del medio. La mitad de los casos quedan por debajo y la otra mitad por "
             "encima.</li>"
             "<li><b>Colores</b>: BIEN (verde), OJO (ámbar: también cuando la cifra cae tan cerca de un corte que "
             "no se puede fiar), MAL (rojo), SIN DATOS (gris, o con pocos datos: menos de 10 bolas o de 5 "
             "toques). Lo que usa la bola de la mesa no lleva colores: solo describe.</li></ul></section>")
    h.append("</main></body></html>")
    with open(ruta, "w", encoding="utf-8") as fh:
        fh.write("".join(h))


def md_bloque(personas, auto):
    L = []
    for clave, titulo, como in PREGUNTAS:
        L.append(f"## {titulo}\n\n{como}\n")
        for P in personas:
            f = P["filas"][clave]
            L.append(f"- **{nombre_de(P)}** — {etiqueta_estado(f)}: **{f.valor}**. "
                     f"{f.significa}"
                     + (f"  \n  Se compara con: {f.compara}." if f.compara else "")
                     + (f"  \n  {f.detalle}" if f.detalle else ""))
        if clave == "duelo" and auto:
            L.append("\nLo medido en la investigación: el que pega al azar saca el 98 % de lo que saca el que "
                     "apunta regular, y el 63 % de lo que saca el que apunta fino.")
        L.append("")
    L.append("## La noche\n")
    alguna = acabada = False
    for P in personas:
        filas = tabla_noches(P)
        if filas:
            L.append(f"**{nombre_de(P)}.** {frase_noches(filas)}\n")
        for f in filas:
            alguna = True
            acabada = acabada or f["acabada"]
            L.append(f"- {nombre_de(P)}, {f['rotulo']} "
                     f"({'se apagó la vela' if f['acabada'] else 'se dejó antes'}): {num(f['dur'] / 60.0, 1)} min, "
                     f"{f['horas']} hora{'' if f['horas'] == 1 else 's'} cumplida{'' if f['horas'] == 1 else 's'}, "
                     f"alba: {'sí' if f['alba'] else 'no'}, {cuantos(f['toques'], 'toque')}, el más "
                     f"grande {num(f['mayor'])}.")
    if acabada:
        L.append("\nSe compara con (solo las que acabaron con la vela apagada): el jugador automático que no "
                 "apunta, 8,6 min y 2 horas; el fino, 14,7 min y 6 horas.")
    elif not alguna:
        L.append("No se ha jugado ninguna noche.")
    L.append("")
    incom = [(P, R) for P in personas for R in P["incompletos"]]
    if incom:
        L.append("## Tramos que no entran en el duelo\n")
        for P, R in incom:
            L.append(f"- {nombre_de(P)}: {nombre_tramo(R['clave'])}, {mmss(R['jugado'])} de "
                     f"{mmss(R['previsto'])} ({R['sesion_txt']})")
        L.append("")
    return L


def md_uso(U, mesa, quien):
    if U is None:
        return []
    L = [f"## Qué usa la bola de la mesa {nombre_mesa(mesa)}{' · ' + quien if quien else ''}\n",
         f"> {nota_uso(mesa)}\n",
         f"Cuenta todo lo jugado ({num(U['minutos'], 1)} min sin las esperas en el saque): a vuestro aire, el "
         f"duelo y las noches.\n"]
    if not U["piezas"]:
        L.append("_Estos ficheros no traen la lista de piezas de la mesa: no se puede decir cuántas hay._\n")
    else:
        inv = tabla_inventario(U)
        if inv:
            L.append(f"La mesa tiene, además de lo de la tabla: {'; '.join(inv)}.\n")
    fu = filas_uso(U)
    if fu:
        hs = U.get("hay_sitio", False)
        L.append("| Pieza | Cuántas hay | Golpes por minuto, todas juntas | Por minuto, cada una |"
                 + (" Por minuto, la pieza que más recibe y la que menos |" if hs else ""))
        L.append("|---|---:|---:|---:|" + ("---:|" if hs else ""))
        for f in fu:
            L.append(f"| {'· ' if f['grupo'] and f['tipo'] == 'pala' else ''}{f['rotulo']} | "
                     f"{'—' if not f['hay'] else f['hay']} | {num(f['min'], 1)} | "
                     f"{num(f['pieza'], 1) if f['pieza'] is not None else '—'} |"
                     + (f" {mas_menos(f)} |" if hs else ""))
        L.append("")
        if hs:
            L.append("_Cada golpe se le apunta a la pieza más cercana al sitio donde dio la bola; cada palazo, a la "
                     "pala más cercana al primer toque._\n")
            if frase_parte_sitio(U):
                L.append(f"_{frase_parte_sitio(U)}_\n")
    fr = filas_railes(U)
    if fr:
        L.append("| Raíl | Entradas por minuto | Llega al final | Se queda corta | Vuelve por donde entró |")
        L.append("|---|---:|---:|---:|---:|")
        for r in fr:
            L.append(f"| {r['rotulo']}{' (el saque)' if r['nombre'] == 'lanzadera' else ''}"
                     f"{' (la bola cae sola)' if r['sola'] else ''} | {num(r['min'], 2)} | "
                     f"{pct(r['sale'])} | {pct(r['falla'])} | {pct(r['vuelve'])} |")
        L.append("")
        if any(r["sola"] for r in fr):
            L.append(f"_{NOTA_CAE_SOLA}_\n")
        if any(r["resto"] > 0 for r in fr):
            L.append("_Lo que falta hasta el 100 % son entradas que no acabaron de ninguna de las tres formas (por "
                     "ejemplo, porque se acabó el tramo con la bola dentro)._\n")
    poco = frases_poco_uso(U)
    if poco:
        L.append("Lo que casi no se usa:\n")
        L.extend(f"- {x}" for x in poco)
        L.append("")
    if not U["pos"]:
        L.append("_Estos ficheros no traen dónde estaba la bola: no hay mapa._\n")
    else:
        L.append(frase_reparto(U["reparto"]) + "\n")
        if frase_sin_pos(U):
            L.append(f"_{frase_sin_pos(U)}_\n")
        L.append("| Dónde | Parte del tiempo |")
        L.append("|---|---:|")
        L.extend(f"| {k} | {pct(v)} |" for k, v in filas_tercios(U["reparto"]))
        L.append("")
        fz = filas_zonas(U)
        if fz:
            L.append("Qué pasa en cada zona. " + COMO_ZONAS + "\n")
            L.append("| Zona | Parte del tiempo | Golpes que pagan, por minuto en ella | Palazos, por minuto en ella |")
            L.append("|---|---:|---:|---:|")
            L.extend(f"| {z['zona']} | {pct(z['parte'])} | {num(z['pagos'], 1)} | {num(z['palazos'], 1)} |"
                     for z in fz)
            L.append("")
    return L


def escribir_md(ruta, carpeta, mesas, cruzado, cruce_ok, avisos, sin_datos, fecha, demo=None):
    L = ["# Resultados de la prueba de CRIPTA", "", f"Hecha el {fecha} con lo que el juego apuntó en `{carpeta}`.", ""]
    varias = len(mesas) > 1
    if len(mesas) == 1:
        L.append(f"Mesa jugada: {nombre_mesa(mesas[0]['mesa'])}.\n")
    elif varias:
        L.append(f"Se han jugado {len(mesas)} mesas: {' y '.join(nombre_mesa(M['mesa']) for M in mesas)}. Cada "
                 f"una va aparte: sus cifras no se mezclan.\n")
    if cruzado:
        L.append("**EL JUEGO Y ESTA HOJA NO CUENTAN IGUAL; NO OS FIEIS DE LAS CIFRAS HASTA ARREGLARLO.**\n")
        L.extend(f"- {x}" for x in cruzado[:12])
        L.append("")
    elif cruce_ok:
        L.append(cruce_ok + "\n")
    if sin_datos:
        L.append(sin_datos + "\n")
    for M in mesas:
        personas, autos = M["personas"], M["autos"]
        if varias:
            L.append(f"# Mesa {nombre_mesa(M['mesa'])}\n")
        if personas:
            L.append("## Qué se ha jugado y qué falta\n")
            L.extend(f"- {resumen_jugado(P)}" for P in personas)
            L.append("")
            L.extend(frases_resumen(personas))
            L.append("")
            L.extend(md_bloque(personas, False))
            L.extend(md_uso(M["uso_p"], M["mesa"], "personas" if autos else ""))
        if autos:
            L.append("# Comprobación con el jugador automático"
                     + (f" · mesa {nombre_mesa(M['mesa'])}" if varias else "") + "\n")
            L.append("Partidas jugadas por el ordenador solo. Sirven para comprobar que la hoja cuenta bien. "
                     + NOTA_AUTO + "\n")
            L.extend(f"- {resumen_jugado(P)}" for P in autos)
            L.append("")
            L.extend(md_bloque(autos, True))
            L.extend(md_uso(M["uso_a"], M["mesa"], "jugador automático"))
    L.extend(md_una_noche(demo))
    if avisos:
        L.append("## Avisos sobre los datos\n")
        L.extend(f"- {a}" for a in avisos)
        L.append("")
    with open(ruta, "w", encoding="utf-8") as fh:
        fh.write("\n".join(L) + "\n")


# ----------------------------------------------------------------- UNA NOCHE, aparte

# Las grabaciones de la demo UNA NOCHE (`cripta3d/una_noche/`) llevan en la
# cabecera `# juego=una_noche`. Se juegan con otras reglas y otros números
# (`numeros.cfg`, que la cabecera resume en `# huella=`), así que NO entran en
# nada de lo de arriba: ni en la prueba, ni en la mesa grande, ni en el cruce de
# la campana, ni en los avisos. Salen en su propio apartado, con lo que el juego
# apuntó (`tramo_ini`, `tramo_fin`, `n_fin`, `n_hora`, `n_alba`, `n_toca`,
# `drena`) y sin rehacer ninguna regla aquí.
JUEGO_DEMO = "una_noche"
COMO_ACABO = {"vela": "se apagó la vela", "abandono": "dejada a medias", "cierre": "ventana cerrada"}
SIN_FINAL = "ventana cerrada (el fichero se corta sin apuntar el final)"


def es_una_noche(s):
    return s.meta.get("juego", "").strip().lower() == JUEGO_DEMO


def cuando_sesion(s):
    """«6-12 a las 18:15», o el nombre del fichero si la cabecera no trae la sesión."""
    try:
        d = datetime.datetime.strptime(s.meta.get("sesion", ""), "%Y%m%d-%H%M%S")
        return f"{d.day}-{d.month} a las {d.hour}:{d.minute:02d}"
    except ValueError:
        return s.nombre


def noches_demo(s):
    """Las noches de una grabación de la demo, tal como las apuntó el juego."""
    trs = [tr for tr in partir_tramos(s) if tr["modo"] == "noche"]
    filas = []
    for i, tr in enumerate(trs):
        n_fin, horas_ap, alba, segs, drenas = None, 0, False, [], 0
        for (t, clave, tipo, a, b, c) in tr["eventos"]:
            if tipo == "n_fin":
                n_fin = (flotante(a), flotante(b), (c or "").strip() == "1")
            elif tipo == "n_hora":
                h = flotante(a)
                horas_ap = max(horas_ap, int(h)) if h is not None else horas_ap + 1
            elif tipo == "n_alba":
                alba = True
            elif tipo == "n_toca":
                segs.append(flotante(c))
            elif tipo == "drena":
                drenas += 1
        fin = tr["fin"]
        motivo = fin[0] if fin is not None else None
        acabada = motivo == "vela" or (fin is None and n_fin is not None)
        if n_fin is not None and n_fin[0] is not None:
            dur = n_fin[0]
        elif fin is not None:
            dur = fin[1]
        else:
            dur = (tr["eventos"][-1][0] if tr["eventos"] else tr["t0"]) - tr["t0"]
        horas = int(n_fin[1]) if n_fin is not None and n_fin[1] is not None else horas_ap
        alba = alba or (n_fin is not None and n_fin[2])
        if acabada:
            como = COMO_ACABO["vela"]
        elif motivo is None:
            como = SIN_FINAL
        else:
            como = COMO_ACABO.get(motivo, motivo)
        segs = [x for x in segs if x is not None]
        filas.append({
            "persona": s.persona.upper(), "nombre": nombre_persona(s.persona, s.automatico),
            "auto": s.automatico, "huella": s.meta.get("huella", "").strip() or "sin huella",
            "cuando": cuando_sesion(s) + (f", noche {i + 1}" if len(trs) > 1 else ""),
            "fichero": s.nombre, "t0": tr["t0"], "dur": max(0.0, dur), "horas": horas, "alba": alba,
            "toques": len(segs), "mayor": max(segs) if segs else None, "bolas": drenas,
            "bpm": drenas / (dur / 60.0) if dur > 0 else None, "como": como, "acabada": acabada})
    return filas


def analizar_una_noche(sesiones):
    """Todas las noches de la demo y su resumen por persona y huella (solo las
    acabadas con la vela apagada; las de manos y las del jugador automático, aparte)."""
    noches = [f for s in sesiones for f in noches_demo(s)]
    noches.sort(key=lambda f: (f["auto"], f["nombre"], f["fichero"], f["t0"]))
    grupos = {}
    for f in noches:
        grupos.setdefault((f["auto"], f["nombre"], f["huella"]), []).append(f)
    resumen = []
    for (auto, nombre, huella), fs in sorted(grupos.items()):
        ac = [f for f in fs if f["acabada"]]
        resumen.append({"auto": auto, "nombre": nombre, "huella": huella, "acabadas": len(ac),
                        "sin_acabar": len(fs) - len(ac),
                        "dur": mediana([f["dur"] for f in ac]), "horas": mediana([f["horas"] for f in ac]),
                        "albas": sum(1 for f in ac if f["alba"])})
    return {"ficheros": len(sesiones), "noches": noches, "resumen": resumen}


UN_COMO = ("Las noches jugadas en la demo UNA NOCHE. Van aparte: no se mezclan con nada de la prueba de CRIPTA, "
           "porque se juegan con otras reglas y con los números de su fichero. Todo sale de lo que el juego apuntó; "
           "la hoja no recalcula nada.")
UN_AUTO = ("«Jugador automático» es el ordenador jugando solo, sin manos: no es una persona. Sus noches van "
           "aparte de las jugadas a mano y no cuentan para las mejores noches de nadie.")
UN_TABLA = ("Cuánto duró: desde que empieza la noche hasta que se apaga la vela (o hasta que se dejó). Horas "
            "cumplidas y alba: las que el juego dio por cumplidas. El toque más grande: los segundos de vela que dio "
            "el toque de campana que más dio. Números: un código de 8 cifras y letras que cambia si cambias "
            "algún número de numeros.cfg (los comentarios no cuentan); dos noches con códigos distintos se "
            "jugaron con números distintos.")
UN_RESUMEN = ("Solo cuentan las noches que acabaron con la vela apagada: una dejada a medias o con la ventana "
              "cerrada no dice cuánto aguanta una noche. Las de números distintos van en filas distintas: no se "
              "juntan. La mediana es el valor del medio: la mitad de las noches quedan por debajo y la otra mitad, "
              "por encima.")


def horas_txt(h):
    if h is None:
        return "—"
    return num(h, 0 if h == int(h) else 1)


def mmss_o_raya(x):
    return "—" if x is None else mmss(x)


def un_celdas(f):
    return [f["cuando"], f["como"], mmss(f["dur"]), str(f["horas"]), "sí" if f["alba"] else "no", str(f["toques"]),
            "—" if f["mayor"] is None else f"{num(f['mayor'], 1)} s", str(f["bolas"]), num(f["bpm"], 1),
            f["huella"]]


UN_CABEZA = ["Cuándo", "Cómo acabó", "Cuánto duró", "Horas cumplidas", "Vio el alba", "Toques de campana",
             "El toque más grande", "Bolas perdidas", "Bolas perdidas por minuto", "Números"]
UN_NUMERICAS = (2, 3, 5, 6, 7, 8)
CN = ' class="n"'
UN_RES_CABEZA = ["Quién", "Números", "Noches acabadas", "Cuánto duran (mediana)", "Horas cumplidas (mediana)",
                 "Vieron el alba", "Sin acabar (no cuentan)"]


def un_res_celdas(r):
    return [r["nombre"], r["huella"], str(r["acabadas"]), mmss_o_raya(r["dur"]), horas_txt(r["horas"]),
            str(r["albas"]) if r["acabadas"] else "—", str(r["sin_acabar"])]


def un_partes(D):
    """[(título, filas de noches, filas de resumen, es del jugador automático)]: manos y automático, aparte."""
    out = []
    for auto, titulo in ((False, "Jugadas a mano"), (True, "Del jugador automático")):
        ns = [f for f in D["noches"] if f["auto"] == auto]
        rs = [r for r in D["resumen"] if r["auto"] == auto]
        if ns:
            out.append((titulo, ns, rs, auto))
    return out


def html_una_noche(D):
    if D is None:
        return ""
    h = ['<h1 style="margin-top:1.6em">UNA NOCHE</h1>', f"<p>{esc(UN_COMO)}</p>"]
    if not D["noches"]:
        h.append('<section class="caja"><p><span class="chip gris">SIN DATOS</span>Hay grabaciones de UNA NOCHE, '
                 'pero ninguna trae una noche entera ni empezada.</p></section>')
        return "".join(h)
    for titulo, ns, rs, auto in un_partes(D):
        h.append(f'<section class="caja{" auto" if auto else ""}"><h2>{esc(titulo)}</h2>')
        if auto:
            h.append(f'<p class="nota">{esc(UN_AUTO)}</p>')
        h.append('<h3>Por persona y números</h3>'
                 f'<p class="como">{esc(UN_RESUMEN)}</p><div class="tabla"><table><tr>'
                 + "".join(f"<th{CN if i >= 2 else ''}>{esc(c)}</th>" for i, c in enumerate(UN_RES_CABEZA))
                 + "</tr>"
                 + "".join("<tr>" + "".join(f"<td{CN if i >= 2 else ''}>{esc(c)}</td>"
                                            for i, c in enumerate(un_res_celdas(r))) + "</tr>" for r in rs)
                 + "</table></div>")
        h.append(f'<h3>Las noches, una a una</h3><p class="como">{esc(UN_TABLA)}</p>')
        for nombre in dict.fromkeys(f["nombre"] for f in ns):
            h.append(f'<p class="quien">{esc(nombre)}</p><div class="tabla"><table><tr>'
                     + "".join(f"<th{CN if i in UN_NUMERICAS else ''}>{esc(c)}</th>"
                               for i, c in enumerate(UN_CABEZA)) + "</tr>"
                     + "".join("<tr>" + "".join(f"<td{CN if i in UN_NUMERICAS else ''}>{esc(c)}</td>"
                                                for i, c in enumerate(un_celdas(f))) + "</tr>"
                               for f in ns if f["nombre"] == nombre)
                     + "</table></div>")
        h.append("</section>")
    return "".join(h)


def md_una_noche(D):
    if D is None:
        return []
    L = ["# UNA NOCHE\n", UN_COMO + "\n"]
    if not D["noches"]:
        L.append("Hay grabaciones de UNA NOCHE, pero ninguna trae una noche entera ni empezada.\n")
        return L
    for titulo, ns, rs, auto in un_partes(D):
        L.append(f"## {titulo}\n")
        if auto:
            L.append(UN_AUTO + "\n")
        L.append("Por persona y números. " + UN_RESUMEN + "\n")
        L.append("| " + " | ".join(UN_RES_CABEZA) + " |")
        L.append("|---|---|" + "---:|" * (len(UN_RES_CABEZA) - 2))
        L.extend("| " + " | ".join(un_res_celdas(r)) + " |" for r in rs)
        L.append("")
        L.append("Las noches, una a una. " + UN_TABLA + "\n")
        L.append("| Quién | " + " | ".join(UN_CABEZA) + " |")
        L.append("|---|" + "".join("---:|" if i in UN_NUMERICAS else "---|" for i in range(len(UN_CABEZA))))
        L.extend(f"| {f['nombre']} | " + " | ".join(un_celdas(f)) + " |" for f in ns)
        L.append("")
    return L


def consola_una_noche(D):
    if D is None:
        return []
    ac = sum(1 for f in D["noches"] if f["acabada"])
    lin = [f"UNA NOCHE (aparte): {cuantos(len(D['noches']), 'noche')}, "
           f"{ac} acabada{'' if ac == 1 else 's'} con la vela apagada."]
    for r in D["resumen"]:
        if r["acabadas"]:
            lin.append(f"UNA NOCHE · {r['nombre']} (números {r['huella']}): "
                       f"{cuantos(r['acabadas'], 'noche acabada', 'noches acabadas')}, {mmss(r['dur'])} y "
                       f"{horas_txt(r['horas'])} hora{'' if r['horas'] == 1 else 's'} de mediana, "
                       f"{r['albas']} con alba.")
    return lin


# ----------------------------------------------------------------- todo junto

def buscar_repo():
    d = os.path.dirname(os.path.abspath(__file__))
    while True:
        if os.path.isfile(os.path.join(d, "project.godot")):
            return d
        arriba = os.path.dirname(d)
        if arriba == d:
            return None
        d = arriba


def hacer_hoja(carpeta, salida=None):
    """Lee la carpeta y escribe la hoja. Devuelve (texto del resumen, datos)."""
    salida = salida or carpeta
    ficheros = sorted(f for f in os.listdir(carpeta) if f.lower().endswith(".csv")) \
        if os.path.isdir(carpeta) else []
    sesiones = []
    sesiones_demo = []          # las de UNA NOCHE: aparte, no entran en nada de lo demás
    for f in ficheros:
        s = leer(os.path.join(carpeta, f))
        if es_una_noche(s):
            sesiones_demo.append(s)
            continue
        if s.valida and s.eventos:
            s.tramos = [analizar_tramo(s, tr) for tr in partir_tramos(s)]
            sesiones.append(s)
    cruzado, avisos = [], []
    comparados = 0
    for s in sesiones:
        hay_n = any(ev[2] == "n_toca" for ev in s.eventos) or s.modo == "noche"
        for R in s.tramos:
            if hay_n:
                cruzado.extend(comprobar_cruzado(s, R))
                comparados += len(R["n_toca"])
        avisos.extend(avisos_sesion(s))
    cruce_ok = (f"El juego y la hoja cuentan lo mismo ({cuantos(comparados, 'toque')} de campana)."
                if comparados and not cruzado else "")
    # Cada mesa aparte: nada de una se junta con nada de otra.
    por_mesa = {}
    for s in sesiones:
        por_mesa.setdefault(s.mesa, []).append(s)
    mesas = []
    for mesa in sorted(por_mesa, key=lambda m: (m != MESA_POR_DEFECTO, m)):
        grupos, grupos_auto = {}, {}
        for s in por_mesa[mesa]:
            (grupos_auto if s.automatico else grupos).setdefault(s.persona, []).append(s)
        mesas.append({
            "mesa": mesa,
            "personas": [analizar_persona(n, ss) for n, ss in sorted(grupos.items())],
            "autos": [analizar_persona(n, ss, True) for n, ss in sorted(grupos_auto.items())],
            "uso_p": analizar_uso([s for s in por_mesa[mesa] if not s.automatico]),
            "uso_a": analizar_uso([s for s in por_mesa[mesa] if s.automatico]),
        })
    personas = [P for M in mesas for P in M["personas"]]
    autos = [P for M in mesas for P in M["autos"]]
    demo = analizar_una_noche(sesiones_demo) if sesiones_demo else None
    sin_datos = ""
    if not ficheros:
        sin_datos = "En esta carpeta no hay ninguna partida apuntada: primero hay que jugar la prueba."
    elif not sesiones:
        if demo is None:
            sin_datos = "Hay ficheros en la carpeta, pero ninguno tiene nada que se pueda medir."
    elif not personas:
        if demo is not None and any(not f["auto"] for f in demo["noches"]):
            sin_datos = ("En la prueba de CRIPTA solo hay partidas del jugador automático; las noches de UNA NOCHE "
                         "jugadas a mano van en su apartado.")
        else:
            sin_datos = "Solo hay partidas del jugador automático: todavía no ha jugado ninguna persona."
    fecha = datetime.datetime.now().strftime("%d-%m-%Y a las %H:%M")
    os.makedirs(salida, exist_ok=True)
    escribir_html(os.path.join(salida, "RESULTADOS.html"), carpeta, mesas, cruzado, cruce_ok, avisos,
                  sin_datos, fecha, demo)
    escribir_md(os.path.join(salida, "RESULTADOS.md"), carpeta, mesas, cruzado, cruce_ok, avisos,
                sin_datos, fecha, demo)
    lin = []
    if cruzado:
        lin.append("¡OJO! El juego y la hoja no cuentan igual: no os fieis de las cifras hasta arreglarlo.")
    elif cruce_ok:
        lin.append(cruce_ok)
    if sin_datos:
        lin.append(sin_datos)
    for M in mesas:
        pre = f"Mesa {nombre_mesa(M['mesa'])}: " if len(mesas) > 1 else ""
        for P in M["personas"]:
            lin.append(pre + resumen_jugado(P))
        if M["personas"]:
            # Detrás de «Mesa X:» va minúscula, salvo si la frase empieza por un nombre.
            nombres = tuple(nombre_de(P) for P in M["personas"])
            lin.extend(pre + (x if not pre or x.startswith(nombres) else x[0].lower() + x[1:])
                       for x in frases_resumen(M["personas"]))
        if M["autos"]:
            lin.append(pre + f"{'además' if pre else 'Además'}, {cuantos(len(M['autos']), 'grupo')} de partidas "
                       f"del jugador automático (van aparte, en la comprobación).")
    lin.extend(consola_una_noche(demo))
    lin.append("Hoja escrita en " + os.path.join(salida, "RESULTADOS.html"))
    return "\n".join(lin), {"sesiones": sesiones, "personas": personas, "autos": autos, "cruzado": cruzado,
                           "avisos": avisos, "mesas": mesas, "cruce_ok": cruce_ok, "comparados": comparados,
                           "una_noche": demo}


def main(argv=None):
    try:
        sys.stdout.reconfigure(encoding="utf-8")
    except Exception:
        pass
    ap = argparse.ArgumentParser(description="Escribe la hoja de resultados de la prueba de CRIPTA.")
    ap.add_argument("carpeta", nargs="?", help="dónde están los ficheros de las partidas")
    ap.add_argument("--abrir", action="store_true", help="abre la hoja en el navegador al acabar")
    ap.add_argument("--salida", help="dónde escribir la hoja (por defecto, la misma carpeta)")
    a = ap.parse_args(argv)
    carpeta = a.carpeta
    if not carpeta:
        repo = buscar_repo()
        if repo is None:
            print("No encuentro el proyecto (project.godot) subiendo desde este fichero. Dime la carpeta: "
                  "python resultados.py <carpeta>")
            return 0
        carpeta = os.path.normpath(os.path.join(repo, "..", "cascabel-prueba"))
    carpeta = os.path.abspath(carpeta)
    if not os.path.isdir(carpeta):
        print(f"No existe la carpeta {carpeta}: todavía no se ha jugado ninguna partida de la prueba.")
        return 0
    texto, _ = hacer_hoja(carpeta, os.path.abspath(a.salida) if a.salida else None)
    print(texto)
    if a.abrir:
        ruta = os.path.join(os.path.abspath(a.salida) if a.salida else carpeta, "RESULTADOS.html")
        try:
            os.startfile(ruta)  # type: ignore[attr-defined]
        except Exception:
            import webbrowser
            webbrowser.open("file:///" + ruta.replace("\\", "/"))
    return 0


if __name__ == "__main__":
    sys.exit(main())

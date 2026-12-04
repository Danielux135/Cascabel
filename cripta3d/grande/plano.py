"""Dibuja el plano de una mesa a partir del JSON de `volcar_mesa.gd`.

    python -I -B cripta3d/grande/plano.py <mesa.json> <plano.png>

Mesa entera a 2 px por px de mesa, fondo oscuro, cada tipo de pieza de un
color, los raíles como líneas con su rótulo (los túneles a trazos), los nombres
de las zonas y una leyenda a la derecha. Es para que Daniel y Fátima juzguen el
diseño mirándolo: lo primero es que se lea.
"""
import json
import math
import sys

from PIL import Image, ImageDraw, ImageFont

ESCALA = 2
MARGEN = 40
LEYENDA = 380

FONDO = (18, 17, 24)
SUELO_NAVE = (30, 30, 40)
SUELO_ABSIDE = (36, 30, 44)
PARED = (205, 205, 215)
FALDA = (190, 120, 60)       # solo existe para quien va por el tablero
BARANDA = (90, 200, 230)     # solo existe para quien va por arriba
CUBIERTA = (120, 95, 40)
BUMPER = (225, 70, 60)
SLING = (245, 150, 40)
POSTE = (240, 220, 80)
TARGET = (90, 210, 110)
PUERTA = (180, 120, 230)
PALA = (130, 170, 255)
TORNO = (235, 90, 200)
PLATILLO = (250, 200, 60)
TEXTO = (235, 232, 225)
TENUE = (150, 145, 160)

# Un color por raíl, en el orden de `mesa.rampas`.
COLORES_RAIL = [
    (255, 255, 255),   # lanzadera
    (120, 220, 255),   # orbita
    (255, 160, 220),   # cometa
    (255, 210, 90),    # estacion
    (170, 255, 170),   # bajada
    (200, 160, 255),   # gusano
    (255, 120, 90),    # escalinata
    (90, 255, 230),    # altar
    (190, 190, 190),   # sumidero_izq
    (190, 190, 190),   # sumidero_der
]


def fuente(tam, negrita=False):
    for nombre in (["arialbd.ttf", "segoeuib.ttf"] if negrita else ["arial.ttf", "segoeui.ttf"]):
        try:
            return ImageFont.truetype("C:/Windows/Fonts/" + nombre, tam)
        except OSError:
            continue
    return ImageFont.load_default()


def a_px(q):
    return (MARGEN + q[0] * ESCALA, MARGEN + q[1] * ESCALA)


def linea_trazos(d, pts, color, ancho, trazo=10, hueco=8):
    resto = 0.0
    dibujando = True
    for (x0, y0), (x1, y1) in zip(pts, pts[1:]):
        largo = math.hypot(x1 - x0, y1 - y0)
        if largo == 0:
            continue
        t = 0.0
        while t < largo:
            tramo = (trazo if dibujando else hueco) - resto
            fin = min(t + tramo, largo)
            if dibujando:
                d.line([(x0 + (x1 - x0) * t / largo, y0 + (y1 - y0) * t / largo),
                        (x0 + (x1 - x0) * fin / largo, y0 + (y1 - y0) * fin / largo)],
                       fill=color, width=ancho)
            if fin - t < tramo:
                resto += fin - t
            else:
                resto = 0.0
                dibujando = not dibujando
            t = fin


def flecha(d, desde, hacia, color, tam=12):
    ang = math.atan2(hacia[1] - desde[1], hacia[0] - desde[0])
    p1 = (hacia[0] - tam * math.cos(ang - 0.45), hacia[1] - tam * math.sin(ang - 0.45))
    p2 = (hacia[0] - tam * math.cos(ang + 0.45), hacia[1] - tam * math.sin(ang + 0.45))
    d.polygon([hacia, p1, p2], fill=color)


def texto_con_fondo(d, xy, texto, f, color, ancla="mm"):
    caja = d.textbbox(xy, texto, font=f, anchor=ancla)
    d.rectangle((caja[0] - 4, caja[1] - 2, caja[2] + 4, caja[3] + 2), fill=(10, 10, 14))
    d.text(xy, texto, font=f, fill=color, anchor=ancla)


def main():
    entrada, salida = sys.argv[1], sys.argv[2]
    with open(entrada, encoding="utf-8") as fh:
        m = json.load(fh)
    ancho_mesa, alto_mesa = int(m["ancho"]), int(m["alto"])
    W = MARGEN * 2 + ancho_mesa * ESCALA + LEYENDA
    H = MARGEN * 2 + alto_mesa * ESCALA
    img = Image.new("RGB", (W, H), FONDO)
    d = ImageDraw.Draw(img, "RGBA")
    bit_tab, bit_alta, todas = m["bit_tablero"], m["bit_alta"], m["todas"]
    rot = m.get("rotulos", {})
    f_peq = fuente(15)
    f_med = fuente(18, True)
    f_zona = fuente(40, True)

    # --- zonas ---------------------------------------------------------------
    zonas = m.get("zonas", {})
    if "ZONA_NAVE" in zonas:
        x, y, w, h = zonas["ZONA_NAVE"]
        d.rectangle((*a_px((x, y)), *a_px((x + w, y + h))), fill=SUELO_NAVE)
    if "ZONA_ABSIDE" in zonas:
        x, y, w, h = zonas["ZONA_ABSIDE"]
        d.rectangle((*a_px((x, y)), *a_px((x + w, y + h + 130))), fill=SUELO_ABSIDE)
        # El suelo de la nave tapa lo que queda dentro del arco viejo.
        arco = [a_px((200 + 180 * math.cos(math.pi * i / 64), 700 - 130 * math.sin(math.pi * i / 64)))
                for i in range(65)]
        d.polygon(arco + [a_px((20, 700)), a_px((380, 700))], fill=SUELO_NAVE)
        d.rectangle((*a_px((20, 700)), *a_px((380, 1300))), fill=SUELO_NAVE)

    # --- cubiertas ------------------------------------------------------------
    for c in m["cubiertas"]:
        d.polygon([a_px(q) for q in c["poligono"]], fill=CUBIERTA + (150,))

    # --- raíles (debajo de las piezas, para que se vea lo que choca) ----------
    railes = m["railes"]
    for r in railes:
        i = r["indice"]
        color = COLORES_RAIL[i % len(COLORES_RAIL)]
        pts = [a_px(q) for q in r["puntos"]]
        if r["subterranea"]:
            linea_trazos(d, pts, color + (230,), 4)
        else:
            d.line(pts, fill=color + (60,), width=12, joint="curve")
            d.line(pts, fill=color + (235,), width=4, joint="curve")
        # boca: círculo del radio con el que engancha
        bx, by = pts[0]
        rr = r["entrada_radio"] * ESCALA
        if r["velocidad_minima"] < 1e9:
            d.ellipse((bx - rr, by - rr, bx + rr, by + rr), outline=color + (255,), width=2)
        else:
            d.ellipse((bx - 6, by - 6, bx + 6, by + 6), fill=color + (255,))
        # salida: flecha
        if len(pts) >= 3:
            flecha(d, pts[-3], pts[-1], color + (255,), 16)

    # --- colisionadores --------------------------------------------------------
    for c in m["colisionadores"]:
        a, b = a_px(c["a"]), a_px(c["b"])
        t = c["tipo"]
        capas = c["capas"]
        if t == "bumper":
            r = (c["radio"]) * ESCALA
            d.ellipse((a[0] - r, a[1] - r, a[0] + r, a[1] + r), fill=BUMPER, outline=(255, 200, 190), width=2)
        elif t == "poste":
            r = c["radio"] * ESCALA
            d.ellipse((a[0] - r, a[1] - r, a[0] + r, a[1] + r), fill=POSTE)
        elif t == "target":
            d.line([a, b], fill=TARGET, width=max(int(c["radio"] * 2 * ESCALA), 4))
        elif t == "slingshot":
            d.line([a, b], fill=SLING, width=6)
        elif t == "puerta":
            d.line([a, b], fill=PUERTA, width=4)
        else:
            if capas == bit_tab:
                d.line([a, b], fill=FALDA, width=3)
            elif capas == bit_alta:
                linea_trazos(d, [a, b], BARANDA, 3, 8, 5)
            else:
                d.line([a, b], fill=PARED, width=3)

    # --- palas -----------------------------------------------------------------
    for p in m["palas"]:
        e, t, ta = a_px(p["eje"]), a_px(p["punta"]), a_px(p["punta_activa"])
        w = int(p["radio"] * 2 * ESCALA)
        d.line([e, ta], fill=PALA + (60,), width=w)
        d.line([e, t], fill=PALA, width=w)
        r = p["radio"] * ESCALA
        d.ellipse((e[0] - r, e[1] - r, e[0] + r, e[1] + r), fill=PALA)
        d.ellipse((e[0] - 4, e[1] - 4, e[0] + 4, e[1] + 4), fill=(20, 20, 30))

    # --- tornos y platillos ------------------------------------------------------
    for g in m["tornos"]:
        x, y = a_px(g)
        d.ellipse((x - 20, y - 20, x + 20, y + 20), outline=TORNO, width=3)
        d.line([(x - 14, y - 14), (x + 14, y + 14)], fill=TORNO, width=3)
        d.line([(x - 14, y + 14), (x + 14, y - 14)], fill=TORNO, width=3)
    for pl in m["platillos"]:
        x, y = a_px(pl["centro"])
        r = pl["radio"] * ESCALA
        d.ellipse((x - r, y - r, x + r, y + r), fill=(60, 45, 10), outline=PLATILLO, width=3)
        dx, dy = pl["direccion"]
        fin = (x + dx * 60, y + dy * 60)
        d.line([(x, y), fin], fill=PLATILLO, width=3)
        flecha(d, (x, y), fin, PLATILLO, 12)

    # --- rótulos de los raíles ----------------------------------------------------
    # Dónde va cada rótulo, como fracción del recorrido, y un desplazamiento en
    # px de mesa: puestos a mano para que no se pisen.
    sitio = {
        "lanzadera": (0.62, (-6, 0), "rm"),
        "orbita": (0.30, (14, 0), "lm"),
        "cometa": (0.50, (8, 0), "lm"),
        "estacion": (0.35, (10, 0), "lm"),
        "bajada": (0.45, (8, 0), "lm"),
        "gusano": (0.55, (0, 14), "mm"),
        "escalinata": (0.42, (10, 0), "lm"),
        "altar": (0.25, (-8, 8), "rm"),
        "sumidero_izq": (0.80, (0, 14), "mm"),
        "sumidero_der": (0.80, (0, 16), "mm"),
    }
    for r in railes:
        nombre = r["nombre"]
        frac, (ox, oy), ancla = sitio.get(nombre, (0.5, (8, 0), "lm"))
        pts = r["puntos"]
        q = pts[min(int(len(pts) * frac), len(pts) - 1)]
        x, y = a_px((q[0] + ox, q[1] + oy))
        x = min(max(x, 4), MARGEN * 2 + ancho_mesa * ESCALA - 4) if ancla != "lm" else x
        etiqueta = rot.get(nombre, nombre)
        if r["subterranea"]:
            etiqueta += " (túnel)"
        color = COLORES_RAIL[r["indice"] % len(COLORES_RAIL)]
        texto_con_fondo(d, (x, y), "%d %s" % (r["indice"], etiqueta), f_peq, color, ancla)

    # --- rótulos de piezas sueltas ---------------------------------------------------
    piezas = [
        ((200, 210), rot.get("incensarios", "")),
        ((160, 690), rot.get("bumpers", "")),
        ((46, 250), rot.get("exvotos", "")),
        ((84, 345), rot.get("girador_abside", "")),
        ((336, 392), rot.get("relicario", "")),
        ((330, 330), rot.get("altar", "") + " (cubierta)"),
        ((322, 630), rot.get("platillo", "")),
        ((300, 790), rot.get("estacion", "") + " (cubierta)"),
        ((160, 812), rot.get("targets", "")),
        ((345, 940), rot.get("escudos", "")),
        ((200, 548), "tejadillo"),
    ]
    for q, texto in piezas:
        if texto and not texto.startswith(" "):
            texto_con_fondo(d, a_px(q), texto, f_peq, TEXTO)

    # --- nombres de zona -----------------------------------------------------------------
    texto_con_fondo(d, a_px((200, 175)), rot.get("abside", "EL ÁBSIDE"), f_zona, (255, 225, 170))
    texto_con_fondo(d, a_px((200, 1272)), rot.get("nave", "LA NAVE"), f_zona, (255, 225, 170))

    # --- leyenda --------------------------------------------------------------------
    x0 = MARGEN * 2 + ancho_mesa * ESCALA + 10
    y = MARGEN
    d.text((x0, y), "CRIPTA MAYOR · plano", font=fuente(24, True), fill=TEXTO)
    y += 34
    d.text((x0, y), "1 px de mesa = 2 px · y hacia abajo", font=f_peq, fill=TENUE)
    y += 34

    def item(dibujo, texto):
        nonlocal y
        dibujo(x0, y + 10)
        d.text((x0 + 50, y + 10), texto, font=f_peq, fill=TEXTO, anchor="lm")
        y += 28

    item(lambda x, yy: d.line([(x, yy), (x + 36, yy)], fill=PARED, width=3), "pared (todas las capas)")
    item(lambda x, yy: d.line([(x, yy), (x + 36, yy)], fill=FALDA, width=3), "falda: solo para el tablero")
    item(lambda x, yy: linea_trazos(d, [(x, yy), (x + 36, yy)], BARANDA, 3, 8, 5), "baranda: solo para la capa alta")
    item(lambda x, yy: d.rectangle((x, yy - 8, x + 36, yy + 8), fill=CUBIERTA), "cubierta elevada (capa alta)")
    item(lambda x, yy: d.ellipse((x + 6, yy - 12, x + 30, yy + 12), fill=BUMPER), "bumper")
    item(lambda x, yy: d.line([(x, yy), (x + 36, yy)], fill=SLING, width=6), "slingshot")
    item(lambda x, yy: d.ellipse((x + 10, yy - 8, x + 26, yy + 8), fill=POSTE), "poste")
    item(lambda x, yy: d.line([(x, yy), (x + 36, yy)], fill=TARGET, width=8), "diana (banco)")
    item(lambda x, yy: d.line([(x, yy), (x + 36, yy)], fill=PALA, width=12), "pala (claro: pulsada)")
    item(lambda x, yy: d.ellipse((x + 6, yy - 12, x + 30, yy + 12), outline=TORNO, width=3), "torno (girador)")
    item(lambda x, yy: d.ellipse((x + 6, yy - 12, x + 30, yy + 12), outline=PLATILLO, width=3), "platillo → hacia dónde escupe")
    item(lambda x, yy: d.line([(x, yy), (x + 36, yy)], fill=(255, 255, 255), width=4), "raíl (círculo = boca)")
    item(lambda x, yy: linea_trazos(d, [(x, yy), (x + 36, yy)], (190, 190, 190), 4), "túnel, bajo el suelo")
    y += 14
    d.text((x0, y), "Raíles, en el orden de mesa.rampas:", font=f_med, fill=TEXTO)
    y += 28
    for r in railes:
        color = COLORES_RAIL[r["indice"] % len(COLORES_RAIL)]
        d.line([(x0, y + 10), (x0 + 36, y + 10)], fill=color, width=4)
        extra = ""
        if r["velocidad_escape"] > 0:
            extra = " · corona > %d px/s" % round(0.6 * r["velocidad_escape"])
        if r["velocidad_minima"] > 1e9:
            extra = " · sin boca"
        d.text((x0 + 50, y + 10), "%d %s%s" % (r["indice"], rot.get(r["nombre"], r["nombre"]), extra),
               font=f_peq, fill=TEXTO, anchor="lm")
        y += 24
    y += 20
    for linea in [
        "EL ÁBSIDE se sube por el CAMPANARIO",
        "(saque) y por la ESCALINATA.",
        "Se baja por los SUMIDEROS: lo que",
        "cae entre las palas de arriba rueda",
        "por el lomo del arco viejo a un rincón.",
        "Perder la bola es perderla en LA NAVE.",
    ]:
        d.text((x0, y), linea, font=f_peq, fill=TENUE)
        y += 22
    img.save(salida)
    print("plano:", salida, img.size)


if __name__ == "__main__":
    main()

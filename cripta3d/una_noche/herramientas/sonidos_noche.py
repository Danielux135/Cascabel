#!/usr/bin/env python3
"""
Los once sonidos nuevos de la demo «UNA NOCHE», por síntesis.

Uso (desde C:\\dev\\tilt-os-3d):
    python -X utf8 cripta3d/una_noche/herramientas/sonidos_noche.py
    python -X utf8 cripta3d/una_noche/herramientas/sonidos_noche.py --listar
    python -X utf8 cripta3d/una_noche/herramientas/sonidos_noche.py --escuchar RUTA.wav

Salida: cripta3d/una_noche/sonido/*.wav, 44100 Hz, mono, 16 bits, pico a -3 dBFS.
Y, fuera del repo, el fichero para oirlos de seguido (por defecto
C:/dev/cascabel-rumbo/una_noche/escuchar.wav).

Reglas:
  * Ninguna voz.
  * Semilla fija por sonido: lanzarlo dos veces da los mismos bytes.
  * Cada sonido empieza y acaba en silencio (subida de 1 ms, cola con fundido).
  * Las campanas son síntesis aditiva con parciales de campana
    (0,5 · 1 · 1,2 · 1,5 · 2 · 2,5 · 2,67 · 3 veces la fundamental), cada uno con
    su caída exponencial (los agudos caen antes), parejas desafinadas un poco para
    que la cera «bata» como el bronce viejo, y un golpe de badajo al principio.
  * Solo numpy y la biblioteca estándar.
"""

import argparse
import os
import wave
from pathlib import Path

import numpy as np

FS = 44100
RAIZ = Path(__file__).resolve().parent.parent          # cripta3d/una_noche
SALIDA = RAIZ / "sonido"
ESCUCHAR = Path("C:/dev/cascabel-rumbo/una_noche/escuchar.wav")

PICO_DBFS = -3.0
# Un entero por debajo de 10^(-3/20) · 32767 = 23197,6: el pico queda a -3 dBFS o menos.
PICO_ENTERO = 23190

RATIOS = (0.5, 1.0, 1.2, 1.5, 2.0, 2.5, 2.67, 3.0)
TAU_AGUDOS = 0.55          # cuánto más rápido caen los parciales agudos (r ** -0.55)

# Los nombres, en el orden del contrato (así suenan en escuchar.wav).
NOMBRES = ["campanada_chica", "campanada_mediana", "campanada_grande",
	"hora", "alba", "esquila_carga", "esquila_armada", "cera_cae", "vela_enciende",
	"vela_baja", "vela_apagada"]

# ------------------------------------------------------------------ utilidades


def _rng(nombre: str) -> np.random.Generator:
	# Semilla fija derivada del nombre (sin hash() de Python, que cambia entre lanzadas).
	semilla = 20261206
	for c in nombre:
		semilla = (semilla * 131 + ord(c)) % (2 ** 31)
	return np.random.default_rng(semilla)


def _t(dur: float) -> np.ndarray:
	return np.arange(int(round(dur * FS))) / FS


def banda(x: np.ndarray, lo: float, hi: float) -> np.ndarray:
	"""Paso de banda por FFT, de fase cero. lo = 0 o hi >= FS/2: sin ese corte."""
	X = np.fft.rfft(x)
	f = np.fft.rfftfreq(len(x), 1.0 / FS)
	m = np.ones_like(f)
	if lo > 0.0:
		m *= 1.0 / (1.0 + (lo / np.maximum(f, 1e-9)) ** 4)
	if hi < FS / 2:
		m *= 1.0 / (1.0 + (f / hi) ** 4)
	m[0] = 0.0                     # sin componente continua
	return np.fft.irfft(X * m, len(x))


def ruido_banda(rng: np.random.Generator, n: int, lo: float, hi: float) -> np.ndarray:
	r = banda(rng.standard_normal(n), lo, hi)
	return r / max(1e-9, float(np.sqrt(np.mean(r * r))))     # rms 1


def poner(destino: np.ndarray, x: np.ndarray, inicio: float, ganancia: float = 1.0) -> None:
	"""Suma x en destino desde `inicio` segundos (recorta lo que se pase)."""
	i = int(round(inicio * FS))
	n = min(len(x), len(destino) - i)
	if n > 0:
		destino[i:i + n] += x[:n] * ganancia


def campana(f0: float, dur: float, amps, tau: float, rng: np.random.Generator,
		desafine: float = 0.0025, badajo: float = 0.30) -> np.ndarray:
	"""Una campana: parciales de campana, cada uno con su caída, y el golpe de badajo."""
	t = _t(dur)
	y = np.zeros_like(t)
	for r, a in zip(RATIOS, amps):
		if a <= 0.0:
			continue
		f = f0 * r
		if f >= FS * 0.45:
			continue
		# El grave (el «hum») dura más; los agudos caen antes.
		tr = tau * (1.3 if r < 1.0 else r ** -TAU_AGUDOS)
		env = np.exp(-t / tr)
		y += a * env * np.sin(2 * np.pi * f * t + rng.uniform(0, 2 * np.pi))
		# La pareja desafinada: el bronce no es perfecto, y la cera bate despacio.
		y += 0.5 * a * env * np.sin(2 * np.pi * f * (1.0 + desafine * (1 + r * 0.3)) * t
			+ rng.uniform(0, 2 * np.pi))
	if badajo > 0.0:
		n = len(t)
		golpe = ruido_banda(rng, n, 500.0, 4200.0) * np.exp(-t / 0.007)
		y += badajo * golpe
	return y


def campana_chica(f0: float, dur: float, tau: float, rng: np.random.Generator,
		amp: float = 1.0) -> np.ndarray:
	"""Esquila: bronce pequeño, parciales inarmónicos y muy agudos."""
	t = _t(dur)
	y = np.zeros_like(t)
	for r, a in ((1.0, 1.0), (2.41, 0.55), (3.93, 0.32), (5.6, 0.16)):
		f = f0 * r
		if f >= FS * 0.45:
			continue
		env = np.exp(-t / (tau * r ** -0.4))
		y += a * env * np.sin(2 * np.pi * f * t + rng.uniform(0, 2 * np.pi))
		y += 0.4 * a * env * np.sin(2 * np.pi * f * 1.004 * t + rng.uniform(0, 2 * np.pi))
	return amp * y


def crepitar(rng: np.random.Generator, dur: float, t0: float, t1: float,
		por_segundo: float, amp: float, lo: float = 1500.0) -> np.ndarray:
	"""Chasquidos sueltos de la cera y la mecha, en [t0, t1]."""
	y = np.zeros(int(round(dur * FS)))
	n_ev = int(round((t1 - t0) * por_segundo))
	for _ in range(n_ev):
		inicio = rng.uniform(t0, t1)
		largo = int(rng.uniform(0.0008, 0.004) * FS)
		a = amp * rng.uniform(0.3, 1.0)
		burst = banda(rng.standard_normal(max(largo, 64)), lo, 9000.0)[:largo]
		burst = burst / max(1e-9, float(np.max(np.abs(burst)))) * np.exp(-np.arange(largo) / (largo * 0.35))
		i = int(inicio * FS)
		n = min(largo, len(y) - i)
		if n > 0:
			y[i:i + n] += a * burst[:n]
	return y


def acabar(x: np.ndarray, fundido: float = 0.04) -> np.ndarray:
	"""Empieza y acaba en silencio, sin componente continua, y pico a -3 dBFS."""
	x = x - float(np.mean(x))
	n = len(x)
	# Subida de 1 ms (la primera muestra vale cero exactamente).
	ni = max(2, int(0.001 * FS))
	x[:ni] *= np.linspace(0.0, 1.0, ni, endpoint=False)
	# Cola: fundido en coseno hasta cero, que no deja chasquido.
	nf = min(n // 2, int(fundido * FS))
	x[n - nf:] *= 0.5 * (1.0 + np.cos(np.pi * np.arange(nf) / nf))
	x[-1] = 0.0
	return x / float(np.max(np.abs(x))) * (PICO_ENTERO / 32768.0)


# ------------------------------------------------------------------- los sonidos

AMPS_CHICA = [0.35, 1.0, 0.5, 0.4, 0.30, 0.18, 0.16, 0.10]
AMPS_MEDIANA = [0.50, 1.0, 0.55, 0.45, 0.32, 0.20, 0.18, 0.10]
AMPS_GRANDE = [0.55, 1.0, 0.60, 0.50, 0.35, 0.22, 0.20, 0.12]


def s_campanada_chica() -> np.ndarray:
	return campana(880.0, 1.5, AMPS_CHICA, 0.30, _rng("campanada_chica"))


def s_campanada_mediana() -> np.ndarray:
	return campana(587.0, 2.5, AMPS_MEDIANA, 0.50, _rng("campanada_mediana"))


def s_campanada_grande() -> np.ndarray:
	# Más grave: el hum del octavo de abajo pesa más y el badajo es más sordo.
	rng = _rng("campanada_grande")
	y = campana(392.0, 4.0, AMPS_GRANDE, 0.80, rng, badajo=0.35)
	t = _t(4.0)
	y += 0.30 * np.exp(-t / 1.2) * np.sin(2 * np.pi * 98.0 * t)   # el subgrave del bronce grande
	return y


def s_hora() -> np.ndarray:
	"""Un golpe seco y grave de badajo que anuncia las campanadas."""
	rng = _rng("hora")
	dur = 1.2
	t = _t(dur)
	# El golpe: tono que cae de 120 a 70 Hz, seco.
	f = 70.0 + 50.0 * np.exp(-t / 0.05)
	fase = 2 * np.pi * np.cumsum(f) / FS
	y = 1.0 * np.exp(-t / 0.16) * np.sin(fase)
	# El bronce, tapado: una campana grave con pocos agudos.
	amps = [0.0, 1.0, 0.55, 0.45, 0.25, 0.12, 0.10, 0.0]
	y += 0.65 * campana(110.0, dur, amps, 0.28, rng, desafine=0.004, badajo=0.0)
	# El badajo contra el borde.
	y += 0.55 * ruido_banda(rng, len(t), 150.0, 900.0) * np.exp(-t / 0.012)
	return y


def _acorde_nota(f0: float, dur: float, tau: float, rng: np.random.Generator) -> np.ndarray:
	# Cálido: casi sin agudos y sin golpe duro.
	amps = [0.45, 1.0, 0.35, 0.30, 0.18, 0.08, 0.06, 0.03]
	return campana(f0, dur, amps, tau, rng, desafine=0.003, badajo=0.12)


def s_alba() -> np.ndarray:
	"""Tres campanas que se abren (do, sol, mi alto): acorde mayor y cálido."""
	rng = _rng("alba")
	dur = 4.6
	y = np.zeros(int(round(dur * FS)))
	poner(y, _acorde_nota(261.63, 4.6, 1.1, rng), 0.0, 1.0)
	poner(y, _acorde_nota(392.00, 4.1, 1.0, rng), 0.5, 0.85)
	poner(y, _acorde_nota(659.25, 3.6, 0.9, rng), 1.0, 0.7)
	return y


def s_esquila_carga() -> np.ndarray:
	"""Tintín agudo. La escena le pasa tono_extra (hasta 1,5), así que va a 2,2 kHz."""
	rng = _rng("esquila_carga")
	y = campana_chica(2200.0, 0.25, 0.055, rng)
	y += 0.25 * ruido_banda(rng, len(y), 3000.0, 9000.0) * np.exp(-_t(0.25) / 0.003)
	return y


def s_esquila_armada() -> np.ndarray:
	"""Dos tintines rápidos y un zumbido corto de la esquila temblando."""
	rng = _rng("esquila_armada")
	dur = 0.8
	y = np.zeros(int(round(dur * FS)))
	poner(y, campana_chica(2200.0, 0.30, 0.07, rng), 0.0, 0.9)
	poner(y, campana_chica(2640.0, 0.30, 0.07, rng), 0.12, 1.0)
	# El zumbido: la misma esquila, rota por un temblor de 45 Hz.
	t = _t(0.55)
	zum = campana_chica(2200.0, 0.55, 0.22, rng)
	zum *= 0.55 + 0.45 * np.sin(2 * np.pi * 45.0 * t)
	zum += 0.25 * ruido_banda(rng, len(t), 1800.0, 5000.0) * np.exp(-t / 0.15) * (0.5 + 0.5 * np.sin(2 * np.pi * 45.0 * t))
	poner(y, zum, 0.24, 0.55)
	return y


def s_cera_cae() -> np.ndarray:
	"""Una gota sorda de cera que cae, con chisporroteo de la mecha."""
	rng = _rng("cera_cae")
	dur = 0.4
	t = _t(dur)
	f = 120.0 + 260.0 * np.exp(-t / 0.035)
	fase = 2 * np.pi * np.cumsum(f) / FS
	y = np.exp(-t / 0.07) * np.sin(fase)
	y += 0.35 * ruido_banda(rng, len(t), 300.0, 1800.0) * np.exp(-t / 0.018)
	y += crepitar(rng, dur, 0.06, 0.34, 55.0, 0.22)
	return y


def s_vela_enciende() -> np.ndarray:
	"""Fósforo que raspa y llama que prende."""
	rng = _rng("vela_enciende")
	dur = 0.6
	t = _t(dur)
	y = np.zeros_like(t)
	# El raspado: ruido agudo que se tensa y se corta.
	n_r = int(0.14 * FS)
	rasp = ruido_banda(rng, n_r, 2500.0, 9000.0)
	tr = np.arange(n_r) / FS
	rasp *= (0.4 + 0.6 * tr / 0.14) * np.exp(-np.maximum(tr - 0.10, 0) / 0.02)
	rasp *= 0.5 + 0.5 * np.abs(np.sin(2 * np.pi * 70.0 * tr))
	y[:n_r] += 0.55 * rasp
	# La llama que prende: un soplido que sube y se asienta.
	soplo = ruido_banda(rng, len(t), 500.0, 2600.0)
	ts = np.maximum(t - 0.13, 0.0)
	env = (1.0 - np.exp(-ts / 0.035)) * np.exp(-ts / 0.16) * (t >= 0.13)
	y += 0.8 * soplo * env
	# Un golpe grave de aire al prender.
	y += 0.5 * np.sin(2 * np.pi * 140.0 * t) * env * 0.8
	y += crepitar(rng, dur, 0.2, 0.55, 40.0, 0.18)
	return y


def s_vela_baja() -> np.ndarray:
	"""Chisporroteo flojo con un latido grave (la vela casi no tiene cera)."""
	rng = _rng("vela_baja")
	dur = 0.5
	t = _t(dur)
	y = np.zeros_like(t)
	for inicio, amp in ((0.04, 1.0), (0.22, 0.75)):          # lub-dub
		tt = np.maximum(t - inicio, 0.0)
		f = 62.0 + 40.0 * np.exp(-tt / 0.03)
		fase = 2 * np.pi * np.cumsum(f) / FS
		y += amp * np.sin(fase) * np.exp(-tt / 0.07) * (t >= inicio)
	y += 0.45 * ruido_banda(rng, len(t), 200.0, 700.0) * np.exp(-np.maximum(t - 0.04, 0) / 0.02) * (t >= 0.04)
	y += crepitar(rng, dur, 0.0, 0.42, 45.0, 0.20)
	return y


def s_vela_apagada() -> np.ndarray:
	"""Un soplo y el siseo de la mecha que se apaga."""
	rng = _rng("vela_apagada")
	dur = 1.2
	t = _t(dur)
	y = np.zeros_like(t)
	# El soplo: aire que baja de tono (dos bandas que se cruzan) y se va.
	aire_alto = ruido_banda(rng, len(t), 900.0, 2800.0)
	aire_bajo = ruido_banda(rng, len(t), 250.0, 900.0)
	paso = np.clip(t / 0.30, 0.0, 1.0)
	soplo = (1.0 - paso) * aire_alto + paso * aire_bajo
	env_s = (1.0 - np.exp(-t / 0.03)) * np.exp(-t / 0.20)
	y += 1.0 * soplo * env_s
	# El siseo: agudo, empieza cuando acaba el soplo y se apaga despacio.
	sis = ruido_banda(rng, len(t), 4500.0, 9500.0)
	ts = np.maximum(t - 0.12, 0.0)
	env_i = (1.0 - np.exp(-ts / 0.05)) * np.exp(-ts / 0.28) * (t >= 0.12)
	y += 0.45 * sis * env_i
	y += crepitar(rng, dur, 0.15, 0.7, 22.0, 0.12)
	return y


GENERADORES = {
	"campanada_chica": (s_campanada_chica, 0.04),
	"campanada_mediana": (s_campanada_mediana, 0.06),
	"campanada_grande": (s_campanada_grande, 0.08),
	"hora": (s_hora, 0.06),
	"alba": (s_alba, 0.10),
	"esquila_carga": (s_esquila_carga, 0.03),
	"esquila_armada": (s_esquila_armada, 0.06),
	"cera_cae": (s_cera_cae, 0.05),
	"vela_enciende": (s_vela_enciende, 0.06),
	"vela_baja": (s_vela_baja, 0.05),
	"vela_apagada": (s_vela_apagada, 0.08),
}


def generar(nombre: str) -> np.ndarray:
	f, fundido = GENERADORES[nombre]
	return acabar(f(), fundido)


# ------------------------------------------------------------------ escribir


def a_bytes(x: np.ndarray) -> bytes:
	return np.round(np.clip(x, -1.0, 1.0) * 32767.0).astype("<i2").tobytes()


def escribir(ruta: Path, x: np.ndarray) -> None:
	ruta.parent.mkdir(parents=True, exist_ok=True)
	with wave.open(str(ruta), "wb") as w:
		w.setnchannels(1)
		w.setsampwidth(2)
		w.setframerate(FS)
		w.writeframes(a_bytes(x))


def escuchar(sonidos: dict, ruta: Path) -> float:
	"""Los once seguidos, 1 s de silencio entre ellos, y al final una hora 3 entera."""
	hueco = np.zeros(FS)
	trozos = []
	for n in NOMBRES:
		trozos += [sonidos[n], hueco]
	# Hora 3: «hora» y tres campanadas medianas cada 0,9 s.
	dur = 0.9 * 3 + 2.5 + 0.2
	h = np.zeros(int(round(dur * FS)))
	poner(h, sonidos["hora"], 0.0, 1.0)
	for i in range(1, 4):
		poner(h, sonidos["campanada_mediana"], 0.9 * i, 0.8)
	pico = float(np.max(np.abs(h)))
	if pico > 0.9:
		h *= 0.9 / pico
	trozos.append(h)
	todo = np.concatenate(trozos)
	escribir(ruta, todo)
	return len(todo) / FS


def main() -> None:
	ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
	ap.add_argument("--listar", action="store_true", help="solo dice qué hay y cuánto dura")
	ap.add_argument("--escuchar", default=str(ESCUCHAR), help="dónde dejar el wav para oírlos de seguido ('' = no)")
	ap.add_argument("--salida", default=str(SALIDA), help="carpeta de los wav")
	a = ap.parse_args()

	sonidos = {n: generar(n) for n in NOMBRES}
	for n in NOMBRES:
		print("%-18s %.3f s" % (n, len(sonidos[n]) / FS))
	if a.listar:
		return
	carpeta = Path(a.salida)
	for n in NOMBRES:
		escribir(carpeta / (n + ".wav"), sonidos[n])
	print("escritos %d wav en %s" % (len(NOMBRES), carpeta))
	if a.escuchar:
		ruta = Path(a.escuchar)
		try:
			s = escuchar(sonidos, ruta)
			print("escuchar: %s (%.1f s)" % (ruta, s))
		except OSError as e:
			print("escuchar: no se pudo escribir %s: %s" % (ruta, e))


if __name__ == "__main__":
	main()

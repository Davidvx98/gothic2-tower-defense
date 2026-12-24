"""Orquesta de instrumentos GRABADOS: toca partituras con las muestras de los bancos .dls de Gothic 2.

Una partitura es una lista de notas; cada nota sale de una grabacion real, afinada y con su propia dinamica.
"""
import os
import re
import struct
import wave
from pathlib import Path

import numpy as np

import dls

HZ = 44100
PARTE = 10.0                 # s de cada parte
COLA = 5.0                   # s que puede seguir sonando sobre la siguiente
MOD = Path(__file__).resolve().parent.parent
BANCOS = Path(os.environ.get("GOTHIC2", "D:/SteamLibrary/steamapps/common/Gothic II")) / "_work/Data/Music"   # solo se leen
CLASE = {"c": 0, "c#": 1, "d": 2, "d#": 3, "e": 4, "f": 5, "f#": 6, "g": 7, "g#": 8, "a": 9, "a#": 10, "b": 11, "h": 11}
# nombre: (banco, principio del nombre de sus muestras, volumen, ataque s, caida s, se queda sonando)
INSTRUMENTOS = {
    "trombones": ("DLS_Brass", "trb_forte", 1.0, 0.015, 0.18, True),
    "trombones_suaves": ("DLS_Brass", "trb_piano", 0.7, 0.05, 0.3, True),
    "trompas": ("__DLS_Horn", "horn_sust", 0.8, 0.03, 0.3, True),
    "trompetas": ("__DLS_Celli", "truF", 0.8, 0.01, 0.15, True),
    "trompetas_cortas": ("__DLS_Celli", "truS", 0.9, 0.003, 0.1, False),
    "chelos": ("__DLS_Celli", "cello", 0.8, 0.02, 0.15, True),
    "contrabajos": ("DLS_Bass", "BassStr", 0.9, 0.03, 0.25, True),
    "pizzicato": ("DLS_Bass", "Cello_S_Pizz", 1.0, 0.002, 0.2, False),
    "violines": ("__DLS_Violins", "violin_", 0.6, 0.05, 0.3, True),
    "violines_tremolo": ("__DLS_Violins", "vio_trem", 1.6, 0.03, 0.2, True),
    "cuerdas_marcato": ("DLS_Strings", "Violins_S_Marcato", 0.8, 0.003, 0.15, False),
    "coro": ("__DLS_Horn", r"choir_[a-g]#?\d", 0.6, 0.12, 0.6, True),
    "coro_grave": ("DLS_Bass", "Choir_bass_mmh", 3.0, 0.1, 0.6, False),
    "coro_uommm": ("__DLS_Horn", "choir_wommm", 0.8, 0.05, 0.6, True),
    "coro_huuu": ("__DLS_Horn", "choir_hooou", 1.2, 0.05, 0.6, True),
    "ragdung": ("__DLS_RareIngame", "ragdung", 1.0, 0.05, 0.5, True),
    "trompa_alpina": ("DLS_Alpenhorn", "ahorn_mode1", 1.0, 0.05, 0.5, False),
    "pedal_alpino": ("__DLS_RareIngame", "alphorn_drone", 1.0, 0.3, 1.0, True),
    "cuerno_africano": ("__DLS_RareIngame", "africahorn", 0.6, 0.02, 0.4, False),
    "duduk": ("DLS_Daduk", "daduk_mode4", 1.6, 0.03, 0.3, False),
}
# golpes: nombre: (banco, muestra, volumen)
P, R, M = "DLS_Percussions", "__DLS_RareIngame", "__DLS_MonoPerc"
GOLPES = {
    "bombo_f": (P, "base_01f", 1.0), "bombo_mp": (P, "base_01mp", 1.6), "bombo2_f": (P, "base_02f", 1.0), "bombo2_mp": (P, "base_02mp", 1.4),
    "bombo_seco": (P, "base_14", 0.8), "bombo_triple": (P, "base_01tripple", 0.9),
    "bombo_crece_corto": (P, "base_01f_cresc_short", 0.9), "bombo_crece_medio": (P, "base_01f_cresc_med", 0.9), "bombo_crece_largo": (P, "base_01f_cresc_long", 0.9),
    "concierto": (R, "concertbase", 1.0), "tambor_profundo": (R, "deepdrum", 0.7),
    "taiko_f": (R, "dragontaiko_f", 1.1), "taiko_m": (R, "dragontaiko_m", 1.1), "taiko_p": (R, "dragontaiko_p", 0.6),
    "africa_1": (M, "africa_01", 0.7), "africa_2": (M, "africa_02", 1.0), "africa_3": (M, "africa_03", 0.8),
    "timbal_f": (P, "timpani_01f", 1.6), "timbal_mp": (P, "timpani_01mp", 2.0), "timbal_triple": (P, "timpani_01f_tripple", 1.2), "timbal_crece": (P, "timpani_01f_cresclong", 1.3),
    "timbal_seco": (R, "timpani", 1.0), "pauke_1": (R, "pauke1", 1.0), "pauke_2": (R, "pauke2", 1.4),
    "tom_f": (P, "Tom_01f", 2.0), "tom_mp": (P, "Tom_01mp", 3.0), "caja_f": (P, "Snare_01f", 1.8), "caja_triple": (P, "Snare_01f_tripple", 1.8),
    "plato_choque": (P, "Crash_01", 1.2), "plato_f": (P, "Cymbal_01f", 1.2), "plato_crece": (P, "Cymbal_01f_cresc", 1.0), "plato_roce": (P, "Cymbal_01mp_scrape", 3.0),
    "plato_hondo": (R, "cymbal_deep_01", 1.3), "plato_hondo2": (R, "cymbal_deep_02", 0.8),
    "gong_f": (R, "gong_forte", 1.0), "gong_p": (R, "gong_piano", 1.0), "gong_medio": (P, "gong_f", 1.0),
    "sonaja_1": (P, "maracas_01", 4.0), "sonaja_2": (P, "maracas_02", 5.0), "sonajero": (M, "rasselmono_1", 1.4), "sonajero_largo": (R, "rassel_1", 1.3), "pandereta": (M, "percmono_1", 1.4),
    "madera_1": (M, "percmono_2", 0.9), "madera_2": (M, "percmono_4", 1.0), "madera_3": (M, "percmono_5", 1.0), "parche_1": (M, "percmono_3", 1.3), "parche_2": (M, "percmono_6", 1.2), "parche_3": (M, "percmono_8", 1.0),
    "tabla_grave": ("DLS_Rare", "TABLA#86", 0.8), "tabla_abierta": ("DLS_Rare", "TABLA#49", 0.7), "tabla_seca": ("DLS_Rare", "TABLA#36", 1.6), "tabla_dedo": ("DLS_Rare", "TABLA#43", 1.2),
    "grito_ha": (M, "ha", 1.6), "grito_ho": (M, "ho", 1.6), "grito_hu": (M, "hu", 1.8),
    "pisada_1": (R, "orcfoot_01", 0.6), "pisada_2": (R, "orcfoot_02", 0.7), "golpe_orquesta": ("DLS_DragonIsland", "orchhit", 0.6), "jauria": (R, "jaul", 0.8),
}
COEF = [(256, 0), (512, -256), (0, 0), (192, 64), (240, 0), (460, -208), (392, -232)]
PASO = [230, 230, 230, 230, 307, 409, 512, 614, 768, 614, 512, 409, 307, 230, 230, 230]


def _pcm(b, w):
    tipo, _, hz, _, bloque, bits = w["fmt"]
    d = b[slice(*w["pcm"])]
    if tipo == 1:
        return hz, np.frombuffer(d[:len(d) // 2 * 2], "<i2") / 32768 if bits == 16 else (np.frombuffer(d, "u1") - 128.0) / 128
    fuera = []
    for k in range(0, len(d) - 6, bloque):              # MS-ADPCM mono
        t = d[k:k + bloque]
        c1, c2 = COEF[min(t[0], 6)]
        de, s1, s2 = struct.unpack_from("<hhh", t, 1)
        fuera += [s2, s1]
        for x in t[7:]:
            for q in (x >> 4, x & 15):
                p = max(-32768, min(32767, ((s1 * c1 + s2 * c2) >> 8) + (q - 16 if q & 8 else q) * de))
                fuera.append(p)
                s2, s1, de = s1, p, max(16, PASO[q] * de >> 8)
    return hz, np.array(fuera) / 32768


def _altura(x, hz, nombre):
    """Nota MIDI real de la muestra: autocorrelacion, ajustada a la nota que dice su nombre."""
    n = min(len(x), int(hz * 1.5))
    i = min(len(x) - n, int(hz * 0.25))
    y = x[i:i + n] * np.hanning(n)
    r = np.fft.irfft(np.abs(np.fft.rfft(y, 2 * n)) ** 2)[:n]
    lo, hi = int(hz / 1300), min(n - 1, int(hz / 32))
    r = r / np.maximum(1e-9, 1 - np.arange(n) / n)      # sin favorecer lo agudo
    maximo = r[lo:hi].max()
    cand = [k for k in range(lo + 1, hi - 1) if r[k] > r[k - 1] and r[k] >= r[k + 1] and r[k] > 0.85 * maximo]
    midi = 69 + 12 * np.log2(hz / (cand[0] if cand else lo + int(r[lo:hi].argmax())) / 440)
    m = re.search(r"_([a-h]#?)-?\d", nombre.lower())
    if not m:
        return midi
    c = CLASE[m[1]]
    return c + 12 * round((midi - c) / 12)


_banco, _muestras = {}, {}


def muestras(banco, prefijo):
    """[(nota real, hz, onda mono, bucle)] de un instrumento; los pares izquierda/derecha se mezclan."""
    if (banco, prefijo) in _muestras:
        return _muestras[banco, prefijo]
    if banco not in _banco:
        _banco[banco] = dls.leer(str(next(BANCOS.rglob(f"{banco}.dls"))))
    b, ins = _banco[banco]
    grupos = {}
    for d in ins:
        for g in d["reg"]:
            w = g["w"]
            n = re.sub(r"_[lr]$", "", w["n"], flags=re.I)
            if re.match(prefijo, n, re.I):
                grupos.setdefault(n, {}).setdefault(w["n"], (w, g))
    fuera = []
    for n, par in grupos.items():
        ondas = [(_pcm(b, w), g.get("wsmp") or w.get("wsmp")) for w, g in par.values()]
        hz = ondas[0][0][0]
        largo = min(len(o[0][1]) for o in ondas)
        x = sum(o[0][1][:largo] for o in ondas) / len(ondas)
        bucle = ondas[0][1]["bucle"][0] if ondas[0][1] and ondas[0][1]["bucle"] else None
        fuera.append((n, _altura(x, hz, n), hz, x - x.mean(), bucle))
    assert fuera, (banco, prefijo)
    _muestras[banco, prefijo] = fuera
    return fuera


def _tocar_onda(x, hz, razon, dura, bucle, ataque, caida):
    n = int((dura + caida) * HZ)
    pos = np.arange(n) * razon * hz / HZ
    if bucle:
        ini, lar = bucle
        fuera = pos >= ini + lar
        pos[fuera] = ini + (pos[fuera] - ini) % lar
    pos = pos[pos < len(x) - 2]
    i = pos.astype(int)
    f = pos - i
    y = x[i] * (1 - f) + x[i + 1] * f
    t = np.arange(len(y)) / HZ
    return y * np.minimum(1, t / ataque) * np.clip((dura + caida - t) / caida, 0, 1) ** 1.5


class Pieza:
    """Una pieza en bucle de 80 s (8 partes de 10 s). Tiempos en negras (pulsos) desde el principio."""

    def __init__(self, nombre, bpm, compas=4, semilla=1, segundos=80.0):
        self.nombre, self.bpm, self.compas, self.segundos = nombre, bpm, compas, segundos
        self.azar = np.random.default_rng(semilla)
        self.notas = []
        self.pulsos = segundos * bpm / 60

    def nota(self, instrumento, pulso, dura, midi, fuerza=0.8, suelta=0.006):
        """Nota de un instrumento. midi: altura real (60 = do central). fuerza 0-1. suelta: imprecision humana en s."""
        assert instrumento in INSTRUMENTOS, instrumento
        assert 0 <= pulso < self.pulsos and dura > 0, (self.nombre, instrumento, pulso)
        self.notas.append(("i", instrumento, pulso, dura, midi, fuerza, suelta))

    def golpe(self, nombre, pulso, fuerza=0.8, tono=0.0, suelta=0.004):
        """Golpe de percusion, grito o pisada. tono: semitonos arriba o abajo."""
        assert nombre in GOLPES, nombre
        assert 0 <= pulso < self.pulsos, (self.nombre, nombre, pulso)
        self.notas.append(("g", nombre, pulso, 0, tono, fuerza, suelta))

    def _render(self):
        n_partes = max(1, round(self.segundos / PARTE))
        largo = int((min(self.segundos, PARTE) + COLA) * HZ)
        seco, sala = np.zeros((n_partes, largo)), np.zeros((n_partes, largo))
        for k, (tipo, que, pulso, dura, alt, fuerza, suelta) in enumerate(self.notas):
            s = max(0, pulso * 60 / self.bpm + (0 if pulso == 0 else self.azar.normal(0, suelta / 2)))
            p = min(n_partes - 1, int(pulso * 60 / self.bpm / PARTE + 1e-6)) if self.segundos > PARTE else 0
            i = max(0, int((s - p * PARTE) * HZ))
            v = fuerza ** 1.6 * self.azar.uniform(0.92, 1.06)
            if tipo == "i":
                banco, pre, vol, ata, cae, _ = INSTRUMENTOS[que]
                m = min(muestras(banco, pre), key=lambda q: abs(q[1] - alt) + self.azar.uniform(0, 0.4))
                y = _tocar_onda(m[3], m[2], 2 ** ((alt - m[1] + self.azar.normal(0, 0.03)) / 12), dura * 60 / self.bpm, m[4], ata, cae)
                env = 0.35
            else:
                banco, pre, vol = GOLPES[que]
                m = next(q for q in muestras(banco, pre) if q[0].lower() == pre.lower())
                y = _tocar_onda(m[3], m[2], 2 ** ((alt + self.azar.normal(0, 0.12)) / 12), 12, None, 0.001, 0.2)
                env = 0.22
            corte = 4000 + 12000 * fuerza                # tocado flojo = mas oscuro
            a = np.exp(-2 * np.pi * corte / HZ)
            if fuerza < 0.75:
                y = np.convolve(y, (1 - a) * a ** np.arange(64), "full")[:len(y)]
            y = y[:largo - i] * v * vol
            seco[p, i:i + len(y)] += y
            sala[p, i:i + len(y)] += y * env
        return seco, sala

    def escribir(self, carpeta, prefijo):
        seco, sala = self._render()
        ir = _sala()
        n = seco.shape[1] + len(ir)
        partes = seco + np.fft.irfft(np.fft.rfft(sala, n) * np.fft.rfft(ir, n), n)[:, :seco.shape[1]]
        f = np.fft.rfftfreq(partes.shape[1], 1 / HZ)     # quita lo que no se oye y da algo de presencia
        o = np.log2(np.maximum(f, 1))                    # octavas; pensado para altavoces normales, no solo cascos
        curva = 1 / np.sqrt(1 + (38 / np.maximum(f, 1)) ** 8) * (1 - 0.32 / (1 + 2 ** (3 * (o - np.log2(95))))) * (1 + 0.95 * np.exp(-((o - np.log2(3300)) / 1.3) ** 2))
        partes = np.fft.irfft(np.fft.rfft(partes) * curva, partes.shape[1])
        cae = np.ones(partes.shape[1])
        cae[-int(1.5 * HZ):] = np.linspace(1, 0, int(1.5 * HZ)) ** 2
        partes *= cae
        # la ganancia se calcula sobre el bucle entero, asi las uniones no se notan
        salto, np_ = int(PARTE * HZ), len(partes)
        total = np.zeros(np_ * salto if np_ > 1 else partes.shape[1])
        for k, x in enumerate(partes):
            idx = (k * salto + np.arange(len(x))) % len(total)
            np.add.at(total, idx, x)
        gan = _limitador(total)
        for k, x in enumerate(partes):
            y = x * gan[(k * salto + np.arange(len(x))) % len(total)]
            nombre = f"{prefijo}_{k + 1}.wav" if np_ > 1 else f"{prefijo}.wav"
            with wave.open(str(Path(carpeta) / nombre), "wb") as w:
                w.setnchannels(1), w.setsampwidth(2), w.setframerate(HZ)
                w.writeframes((np.clip(y, -1, 1) * 32767).astype("<i2").tobytes())
        fin = total * gan
        with wave.open(str(MOD / "musica_para_escuchar" / f"{self.nombre.title()}.wav"), "wb") as w:
            w.setnchannels(1), w.setsampwidth(2), w.setframerate(HZ)
            w.writeframes((np.clip(np.concatenate([fin, fin[:0]]), -1, 1) * 32767).astype("<i2").tobytes())
        return fin


def _sala():
    """Canon de roca: rebotes tempranos y cola de 2,2 s mas corta en los agudos."""
    azar = np.random.default_rng(3)
    t = np.arange(int(2.6 * HZ)) / HZ
    ruido = azar.normal(size=t.size)
    grave = np.convolve(ruido, np.ones(40) / 40, "same") * 3.2
    ir = 0.5 * ruido * np.exp(-t * 6.5) + grave * np.exp(-t * 3.0)
    ir *= np.minimum(1, t / 0.03)
    for s, g in ((0.011, 5), (0.019, -4), (0.031, 3.5), (0.047, 3), (0.071, -2.5), (0.103, 2)):
        ir[int(s * HZ)] += 6 * g
    return ir / np.sqrt((ir ** 2).sum()) * 0.9


def _limitador(x):
    """Ganancia por muestra: nivela a unos -17 dB de media y sujeta los picos a -1,5 dB, sin distorsionar."""
    b = HZ // 100
    n = len(x) // b
    rms = np.sqrt((x[:n * b].reshape(n, b) ** 2).mean(1))
    g0 = 10 ** (-17 / 20) / np.sqrt((x ** 2).mean())
    lento = np.convolve(np.concatenate([rms[-60:], rms, rms[:60]]), np.hanning(121) / np.hanning(121).sum(), "valid") * g0
    comp = np.where(lento > 0.14, (lento / 0.14) ** -0.35, np.minimum(2.2, (0.14 / np.maximum(lento, 1e-4)) ** 0.45))   # que lo flojo se oiga en plena batalla
    pico = np.abs(x[:n * b].reshape(n, b)).max(1) * g0 * comp
    tope = np.minimum(1, 0.84 / np.maximum(pico, 1e-9))
    m = np.array([tope[np.arange(i - 3, i + 4) % n].min() for i in range(n)])
    m = np.convolve(np.concatenate([m[-3:], m, m[:3]]), np.ones(7) / 7, "valid")
    g = g0 * comp * np.minimum(m, tope)
    return np.interp(np.arange(len(x)), np.arange(n) * b + b / 2, g, period=len(x))


if __name__ == "__main__":
    for n, (b, p, *_) in INSTRUMENTOS.items():
        print(f"{n:18s}", " ".join(f"{q[0].split('_', 1)[-1]}={q[1]:.1f}" for q in sorted(muestras(b, p), key=lambda q: q[1])))
    for n, (b, p, v) in GOLPES.items():
        q = next(q for q in muestras(b, p) if q[0].lower() == p.lower())
        print(f"{n:18s} {len(q[3]) / q[2]:.1f} s, pico {np.abs(q[3]).max() * v:.2f}")

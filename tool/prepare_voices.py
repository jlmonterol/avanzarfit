"""Prepara las voces del Timer a partir de las grabaciones.

Lee assets/Audio/<idioma>/*.wav (WAV de 16 bits, no se modifican) y escribe
en assets/voice/<idioma> copias en mono, sin silencio al inicio ni al final
y con un volumen parecido entre sí. Solo usa la biblioteca estándar.

    python tool/prepare_voices.py
"""

import array
import math
import wave
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent / "assets"
TARGET = 0.16  # volumen medio de la voz (1 = máximo)
PEAK = 0.97


def loudness(x, rate):
    """Volumen medio de los tramos con voz (sin contar los silencios)."""
    n = rate // 50
    e = [sum(v * v for v in x[i : i + n]) / n for i in range(0, len(x) - n, n)]
    top = max(e)
    voiced = [v for v in e if v > top * 0.03]
    return math.sqrt(sum(voiced) / len(voiced))


def prepare(src, dst):
    with wave.open(str(src), "rb") as w:
        assert w.getsampwidth() == 2, f"{src}: debe ser de 16 bits"
        ch, rate = w.getnchannels(), w.getframerate()
        a = array.array("h", w.readframes(w.getnframes()))
    x = [sum(a[i : i + ch]) / ch / 32768 for i in range(0, len(a) - ch + 1, ch)]
    edge = max(map(abs, x)) * 0.03
    loud = [i for i, v in enumerate(x) if abs(v) > edge]
    x = x[max(0, loud[0] - rate // 100) : loud[-1] + rate // 20]
    fade = rate // 200
    for i in range(fade):
        x[i] *= i / fade
        x[-1 - i] *= i / fade
    before = loudness(x, rate)
    gain = min(TARGET / before, PEAK / max(map(abs, x)))
    out = array.array("h", (round(v * gain * 32767) for v in x))
    dst.parent.mkdir(parents=True, exist_ok=True)
    with wave.open(str(dst), "wb") as w:
        w.setnchannels(1)
        w.setsampwidth(2)
        w.setframerate(rate)
        w.writeframes(out.tobytes())
    print(f"{src.parent.name}/{src.name:26} {len(x) / rate:.2f} s  volumen {before:.3f} -> {before * gain:.3f}")


for f in sorted((ROOT / "Audio").glob("*/*.wav")):
    prepare(f, ROOT / "voice" / f.parent.name / f.name)

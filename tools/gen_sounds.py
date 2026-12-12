#!/usr/bin/env python3
"""Uyarı seslerini (WAV) üretir. Sesler kodla sentezlenir; telifli kayıt
içermez.

    python tools/gen_sounds.py
"""
import math
import os
import struct
import wave

RATE = 22050


def tone(freq, dur, volume=0.6):
    n = int(RATE * dur)
    fade = int(RATE * 0.008)
    out = []
    for i in range(n):
        env = min(1.0, i / fade, (n - i) / fade)
        out.append(volume * env * math.sin(2 * math.pi * freq * i / RATE))
    return out


def silence(dur):
    return [0.0] * int(RATE * dur)


SOUNDS = {
    "alert_low": tone(660, 0.12, 0.4),
    "alert_medium": tone(880, 0.14) + silence(0.08) + tone(880, 0.14),
    "alert_high": (tone(1175, 0.12) + silence(0.06)) * 3,
    "alert_critical": (tone(1568, 0.09, 0.8) + silence(0.04)) * 5,
    "alert_fault": tone(520, 0.18) + silence(0.05) + tone(390, 0.28),
}


def main():
    out = os.path.join(os.path.dirname(__file__), "..", "assets", "sounds")
    os.makedirs(out, exist_ok=True)
    for name, samples in SOUNDS.items():
        with wave.open(os.path.join(out, name + ".wav"), "wb") as w:
            w.setnchannels(1)
            w.setsampwidth(2)
            w.setframerate(RATE)
            w.writeframes(
                b"".join(struct.pack("<h", int(s * 32767)) for s in samples)
            )
    print(f"{len(SOUNDS)} ses dosyasi yazildi.")


if __name__ == "__main__":
    main()

#!/usr/bin/env python3
"""Synthétise tous les bruitages (aucune voix). Usage : python3 art/make_sounds.py"""
import math, random, struct, wave
from pathlib import Path

OUT = Path(__file__).resolve().parent.parent / "game/audio"
RATE = 44100


def save(name: str, seconds: float, sample) -> None:
    OUT.mkdir(parents=True, exist_ok=True)
    data = [sample(i / RATE) for i in range(int(seconds * RATE))]
    peak = max(map(abs, data))
    fade = int(0.01 * RATE)  # évite le clic de fin
    data = [v / peak * 0.8 * min(1, (len(data) - i) / fade) for i, v in enumerate(data)]
    with wave.open(str(OUT / f"{name}.wav"), "wb") as w:
        w.setnchannels(1); w.setsampwidth(2); w.setframerate(RATE)
        w.writeframes(b"".join(struct.pack("<h", int(v * 32767)) for v in data))


def noise(seed: int, smooth: float):
    """Bruit filtré : smooth proche de 1 = sourd, proche de 0 = brillant."""
    rng, state = random.Random(seed), [0.0]
    def f() -> float:
        state[0] = state[0] * smooth + rng.uniform(-1, 1) * (1 - smooth)
        return state[0]
    return f


def tone(freq: float, t: float) -> float:
    return math.sin(2 * math.pi * freq * t)


for v in range(3):
    n, low = noise(10 + v, 0.82), noise(20 + v, 0.97)
    save(f"tomate_{v+1}", 0.28, lambda t, n=n, v=v: 2.2 * n() * math.exp(-t * 26) * (1 + 0.6 * tone(38 + 9 * v, t)) + 0.8 * tone((150 + 25 * v) * math.exp(-t * 7), t) * math.exp(-t * 18))
    save(f"farine_{v+1}", 0.45, lambda t, n=low, v=v: 6 * n() * min(1, t * 60) * math.exp(-t * (9 + v)) + 0.35 * tone(75 + 12 * v, t) * math.exp(-t * 20))
    ring, n2 = [2100 + 260 * v, 3370 + 190 * v, 4710 - 150 * v, 6130 + 90 * v], noise(30 + v, 0.1)
    shards = [0, 0.05 + 0.01 * v, 0.11, 0.19 - 0.02 * v]
    save(f"assiette_{v+1}", 0.5, lambda t, r=ring, n=n2, s=shards: 0.9 * n() * math.exp(-t * 45) + sum(
        0.4 * tone(r[k] * (1 + 0.07 * k), t - s[k]) * math.exp(-(t - s[k]) * 22) + 0.2 * tone(r[(k + 1) % 4], t - s[k]) * math.exp(-(t - s[k]) * 30) for k in range(4) if t >= s[k]))
save("combo", 0.5, lambda t: sum(tone(f, t - 0.08 * k) * math.exp(-(t - 0.08 * k) * 9) for k, f in enumerate((523, 659, 784, 1047)) if t >= 0.08 * k))
big, air = noise(40, 0.985), noise(41, 0.9)
save("explosion", 1.1, lambda t: 9 * big() * math.exp(-t * 4) + 0.8 * tone(90 * math.exp(-t * 3), t) * math.exp(-t * 5) + 0.7 * air() * math.exp(-t * 9))
wind = noise(50, 0.75)
save("lancer", 0.2, lambda t: wind() * math.sin(math.pi * t / 0.2) ** 2)
print("Sons écrits dans", OUT)

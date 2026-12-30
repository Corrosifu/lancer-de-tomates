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
for v in range(3):
    wet, soft = noise(60 + v, 0.6), noise(70 + v, 0.93)
    save(f"poisson_{v+1}", 0.3, lambda t, n=wet, v=v: 1.8 * n() * math.exp(-t * 48) + 0.9 * tone((320 + 50 * v) * math.exp(-t * 12), t) * math.exp(-t * 20) + (0.5 * n() * math.exp(-(t - 0.09) * 50) if t > 0.09 else 0))
    save(f"tarte_{v+1}", 0.4, lambda t, n=soft, v=v: 4 * n() * math.exp(-t * 13) * (1 + 0.7 * tone(24 + 6 * v, t)) + 0.7 * tone((110 + 20 * v) * math.exp(-t * 6), t) * math.exp(-t * 14))
    # Éponge : couinement mouillé, qui monte puis redescend.
    save(f"eponge_{v+1}", 0.32, lambda t, n=wet, v=v: 0.7 * tone(520 + 90 * v + 260 * math.sin(math.pi * t / 0.32), t) * math.sin(math.pi * t / 0.32) + 0.5 * n() * math.exp(-t * 14))
brass = lambda f, t: sum(tone(f * k, t) / k for k in (1, 2, 3, 4, 5))
save("special", 0.55, lambda t: brass(116 if t < 0.2 else 98, t) * min(1, t * 50) * (1 if t < 0.2 else math.exp(-(t - 0.2) * 7)))  # coup de tuba
save("reveil", 0.6, lambda t: (tone(1850, t) + 0.6 * tone(2470, t)) * (1 if int(t * 26) % 2 else 0.15) * math.exp(-t * 3))
clap = noise(80, 0.35)
beats = sorted(random.Random(81).uniform(0, 1.2) for _ in range(90))
save("applaudissements", 1.5, lambda t: clap() * sum(math.exp(-(t - b) * 90) for b in beats if 0 <= t - b < 0.06) * math.exp(-t * 1.2))
save("tic", 0.07, lambda t: tone(1300, t) * math.exp(-t * 80))
print("Sons écrits dans", OUT)

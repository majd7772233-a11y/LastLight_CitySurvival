from __future__ import annotations

import math
import random
import wave
from array import array
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
OUT = ROOT / "assets" / "audio"
RATE = 22050
RNG = random.Random(20261130)
OUT.mkdir(parents=True, exist_ok=True)

def write_wav(name: str, samples: list[float]) -> None:
    pcm = array("h")
    for value in samples:
        pcm.append(int(max(-1.0, min(1.0, value)) * 32767))
    with wave.open(str(OUT / f"{name}.wav"), "wb") as wav:
        wav.setnchannels(1)
        wav.setsampwidth(2)
        wav.setframerate(RATE)
        wav.writeframes(pcm.tobytes())

def env(t: float, duration: float, attack: float = 0.02, release: float = 0.12) -> float:
    a = min(1.0, t / max(attack, 1e-4))
    r = min(1.0, (duration - t) / max(release, 1e-4))
    return max(0.0, min(a, r))

def tone(name: str, duration: float, frequencies: tuple[float, ...], amplitude: float = 0.3,
         noise: float = 0.0, attack: float = 0.02, release: float = 0.15,
         sweep: float = 0.0, seed: int | None = None) -> None:
    rng = random.Random(seed if seed is not None else RNG.randrange(1_000_000_000))
    total = int(RATE * duration)
    samples: list[float] = []
    phase_offsets = [rng.random() * math.tau for _ in frequencies]
    low_noise = 0.0
    for i in range(total):
        t = i / RATE
        progress = t / duration
        e = env(t, duration, attack, release)
        value = 0.0
        for index, frequency in enumerate(frequencies):
            hz = frequency + sweep * progress
            value += math.sin(math.tau * hz * t + phase_offsets[index]) / max(1, len(frequencies))
        raw = rng.uniform(-1.0, 1.0)
        low_noise += (raw - low_noise) * 0.035
        value = value * amplitude + (raw * 0.65 + low_noise * 0.35) * noise
        samples.append(value * e)
    write_wav(name, samples)

def ambient() -> None:
    duration = 18.0
    rng = random.Random(1412)
    samples: list[float] = []
    phases = [rng.random() * math.tau for _ in range(5)]
    low_noise = 0.0
    high_noise = 0.0
    total = int(RATE * duration)
    for i in range(total):
        t = i / RATE
        pulse = 0.72 + 0.16 * math.sin(math.tau * 0.065 * t) + 0.08 * math.sin(math.tau * 0.11 * t + 1.7)
        low_noise += (rng.uniform(-1, 1) - low_noise) * 0.012
        high_noise += (rng.uniform(-1, 1) - high_noise) * 0.16
        drone = (
            0.52 * math.sin(math.tau * 37.0 * t + phases[0]) +
            0.27 * math.sin(math.tau * 54.7 * t + phases[1]) +
            0.13 * math.sin(math.tau * 91.4 * t + phases[2]) +
            0.08 * math.sin(math.tau * 143.0 * t + phases[3])
        )
        wind = low_noise * 0.36 + (high_noise - low_noise) * 0.12
        fade = min(1.0, t / 0.7, (duration - t) / 0.7)
        samples.append((drone * 0.085 + wind * 0.075) * pulse * max(0.0, fade))
    write_wav("ambient_city", samples)

ambient()
tone("footstep", 0.19, (78, 118), 0.22, 0.19, 0.004, 0.12, -18, 101)
tone("switch", 0.12, (740, 1110), 0.16, 0.015, 0.003, 0.06, -180, 102)
tone("melee", 0.28, (98, 170), 0.17, 0.31, 0.01, 0.16, 80, 103)
tone("medkit", 0.72, (440, 660, 880), 0.15, 0.008, 0.06, 0.25, 180, 104)
tone("battery", 0.42, (280, 560, 840), 0.18, 0.02, 0.01, 0.2, 210, 105)
tone("hurt", 0.52, (78, 105, 156), 0.18, 0.16, 0.01, 0.27, -26, 106)
tone("pickup", 0.24, (620, 930, 1240), 0.13, 0.0, 0.02, 0.12, 180, 107)
tone("generator_start", 1.6, (38, 48, 62, 94), 0.21, 0.12, 0.08, 0.5, 25, 108)
tone("relay_repair", 0.9, (230, 460, 690), 0.14, 0.025, 0.03, 0.27, 330, 109)
tone("transmission", 1.5, (112, 224, 448), 0.16, 0.02, 0.08, 0.5, -65, 110)
tone("enemy_attack", 0.48, (54, 83, 126), 0.22, 0.23, 0.01, 0.18, -25, 111)
tone("enemy_hit", 0.36, (62, 95, 160), 0.2, 0.19, 0.004, 0.15, -32, 112)
tone("enemy_down", 0.85, (52, 77, 104), 0.18, 0.14, 0.02, 0.45, -28, 113)
tone("ui_confirm", 0.28, (520, 780), 0.12, 0.0, 0.01, 0.1, 160, 114)
tone("ui_click", 0.09, (320, 430), 0.1, 0.005, 0.002, 0.045, 40, 115)

print("Generated", len(list(OUT.glob("*.wav"))), "original WAV assets at", RATE, "Hz")

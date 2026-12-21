"""Generate the five mono impact samples from noise and damped resonances."""
import subprocess

import numpy as np

RATE = 44100
rng = np.random.default_rng(4512)
# Modal frequencies, ring-down time, low pass width, number of falling fragments.
for name, modes, decay, width, count in [
    ("steel", [721, 1216, 2350, 3844], .157, 2, 2),
    ("wood", [153, 354, 821, 1478], .039, 5, 6),
    ("stone", [283, 512, 1227, 2649], .021, 3, 10),
    ("soil", [95, 152, 295], .057, 15, 5),
    ("snow", [88, 123], .026, 32, 0),
]:
    t = np.arange(int(.76 * RATE)) / RATE
    hiss = rng.standard_normal(len(t))
    noise = np.convolve(hiss, np.ones(width) / np.sqrt(width), "same")
    ring = sum(np.sin(t * (2 * np.pi * f)) / (1 + i * .48) for i, f in enumerate(modes))
    wave = ring * np.exp(-t / decay) * (.8 if name == "steel" else .45)
    wave += noise * np.exp(-t / (.096 if name == "snow" else .032))
    for delay in rng.uniform(.048, .43, count):
        x = np.maximum(0, t - delay)
        f = rng.choice(modes) * rng.uniform(.85, 2.4)
        wave += (hiss * .22 + np.sin(x * 2 * np.pi * f) * .32) * np.exp(-x / .016) * (x > 0)
    # Leave headroom for the rifle and the score.
    wave *= np.clip((.76 - t) * 32, 0, 1)
    subprocess.run(
        ["ffmpeg", "-v", "error", "-y", "-f", "f32le", "-ar", str(RATE), "-ac", "1",
         "-i", "-", "-c:a", "libvorbis", "-q:a", "5", f"sound/impact_{name}.ogg"],
        input=(.82 * np.tanh(wave)).astype("<f4").tobytes(), check=True,
    )

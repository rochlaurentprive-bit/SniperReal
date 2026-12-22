"""Original contact layers, and a low pizzicato part on the Veille timeline."""
from adaptive import SR, band, times, save, sine, layer, hall, rng
import numpy as np


def sole(surface, side):
    # Heel, compression, toe-off. Grains are separate short transients.
    t = times(.46)
    rng.random(side + 1)
    lo, hi, density, length = {
        'neige': (620, 4600, 82, .19), 'boue': (135, 1130, 18, .16),
        'feuilles': (1650, 10600, 47, .245), 'cailloux': (740, 6300, 20, .145),
        'herbe': (520, 5400, 26, .175),
    }[surface]
    x = np.zeros_like(t)
    for start, strength in [(0, 1.), (.089 + .01*side, .61)]:
        a = np.maximum(0., t-start)
        x += strength * np.minimum(a*245, 1.) * np.exp(-a*20) * band(t, lo, hi)
    for _ in range(density):
        onset = rng.uniform(.003, length)
        a = np.maximum(t-onset, 0.)
        attack = np.minimum(1200*a, 1.) * np.exp(-a*rng.uniform(71, 350))
        f = rng.uniform(lo, hi)
        y = sine(f*a + rng.uniform(.3, 2.7)*np.exp(-a*110))
        x += attack * (y + .35*band(t, lo, hi)) * rng.uniform(.31, 1.6)
    if surface == 'neige':
        x += .86*sine(700*t+43*t*t+6*sine(4*t)) * np.exp(-((t-.084)/.047)**2)
    if surface == 'boue':
        a = np.maximum(t-.156, 0.)
        x += 1.6*sine(174*a+1680*a*a)*np.minimum(270*a, 1.)*np.exp(-19*a)
    if surface == 'feuilles':
        x += .94*band(t, 440, 4600)*np.exp(-((t-.157)/.018)**2)
    if surface == 'cailloux':
        x += .7*band(t, 285, 880)*np.exp(-22*t)
    x *= np.minimum(1., (.46-t)*20)*np.minimum(t*970, 1.)
    save(f"pas_{surface}_{side}", x, .106)


def night():
    out = np.zeros((48*SR, 2))
    # Eight pairs of measures at 80 bpm, in step with the region soloist.
    chords = [(38,45,53), (34,46,53), (36,43,52), (33,45,52),
              (38,45,53), (34,46,53), (31,43,50), (33,45,52)]
    for bar, chord in enumerate(chords):
        for beat, idx, octave, level in [(0,0,0,1.), (1.5,1,0,.32), (3,2,0,.6), (4,0,0,.76),
                                         (5.5,1,0,.38), (6.5,2,12,.24), (7,1,0,.34)]:
            t = times(2.1)
            freq = 440*2**((chord[idx]+octave-69)/12)
            note = np.zeros_like(t)
            for k in range(1, 10):
                phase = k*freq*(1+.00012*k*k)*t-.023*k*np.exp(-34*t)
                note += sine(phase)*np.exp(-t*(1.86+.76*k))*np.sin(.78*k)/np.sqrt(k)
            note += .08*band(t, 410, 2800)*np.exp(-t*69)
            layer(out, 6*bar+.75*beat, note*level*np.minimum(355*t,1.)*np.minimum((2.1-t)*8,1.), [.16,-.44,.39][idx])
    save("affut", np.column_stack([hall(x) for x in out.T]), .126)


if __name__ == "__main__":
    for material in ("neige", "boue", "feuilles", "cailloux", "herbe"):
        for i in range(2):
            sole(material, i)
    night()

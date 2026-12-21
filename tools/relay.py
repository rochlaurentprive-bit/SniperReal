"""Generate original instrument artwork, plume masks and an electrical failure cue."""
from pathlib import Path
import math
import subprocess

import numpy as np
from PIL import Image, ImageDraw, ImageFont
from scipy.ndimage import gaussian_filter
from scipy.signal import butter, sosfilt

rng = np.random.default_rng(4416)
dest = Path("art/relay")
dest.mkdir(exist_ok=True)
ink = "#f3deb2"
black = "#13191b"


def caption(draw, xy, label, size, color=ink):
    font = ImageFont.truetype("art/OpenSans-CondBold.ttf", size)
    draw.text(xy, label, font=font, fill=color, anchor="mm")


def noise(x, y, size):
    cells = rng.normal(size=(size, size)).astype("f")
    return np.asarray(Image.fromarray(cells).resize((x, y), Image.Resampling.BICUBIC))


def panel():
    face = Image.new("RGB", (1024, 640), "#616855")
    draw = ImageDraw.Draw(face)
    draw.rounded_rectangle((5, 5, 1018, 634), 22, outline="#252b25", width=8)
    draw.rounded_rectangle((14, 15, 1008, 623), 19, outline="#a79873", width=3)
    draw.rounded_rectangle((79, 46, 464, 115), 9, fill=black, outline=ink, width=3)
    caption(draw, (270, 80), "T R  •  4 4    /    N°  01382", 32)
    draw.ellipse((94, 130, 442, 478), fill="#202c29", outline="#a59b79", width=8)
    for y in range(-146, 147, 12):
        end = int(math.sqrt(157**2 - y**2))
        for x in range(-end+(y % 24)//2, end, 12):
            draw.ellipse((264+x, 300+y, 272+x, 308+y), fill="#807960")
    for x, label in [(168, "ANT"), (355, "TERRE"), (646, "GAIN"), (864, "ACCORD")]:
        caption(draw, (x, 588), label, 26)
        if x < 500:
            continue
        for j in range(31):
            a = math.radians(140+j*8.67)
            r = 86 if j % 5 else 79
            draw.line((x+math.cos(a)*r, 457+math.sin(a)*r,
                       x+math.cos(a)*99, 457+math.sin(a)*99), fill=ink, width=4)
    caption(draw, (757, 313), "I    •    II    •    III      /      M C", 26)
    draw.rounded_rectangle((519, 54, 979, 286), 15, fill=black, outline="#beb080", width=6)
    for x in [50, 975]:
        for y in [46, 595]:
            draw.ellipse((x-17, y-17, x+17, y+17), fill="#221f19", outline="#bba889", width=4)
            draw.line((x-9, y-9, x+9, y+9), fill="#a49073", width=5)
    for _ in range(220):
        x, y = rng.integers(0, [1024, 640])
        draw.line((x, y, x+rng.integers(-12, 14), y+rng.integers(-4, 5)),
                  fill=rng.choice(["#a09476", "#423e31", "#595545"]), width=1)
    pixels = np.array(face, dtype=float)
    grain = noise(1024, 640, 17)*5 + noise(1024, 640, 63)*4 + noise(1024, 640, 455)*8
    # Soft contact shadows from the bezel, raised guards and tuning knobs.
    y, x = np.mgrid[:640, :1024]
    edge = np.minimum(np.minimum(x,1023-x), np.minimum(y,639-y))
    ao = 1.-.56*np.exp(-edge/28.) - .14*y/640.
    for cx in (646,864):
        d = np.hypot(x-cx-13, y-472)
        ao -= .55*np.exp(-(np.maximum(d-60,0)/28)**2)
    ao -= .29*np.exp(-((y-298)/23)**2)*((x>525)&(x<984))
    for i in range(-3,4):
        ao -= .34*np.exp(-((y-314-43*i)/13)**2)*(np.hypot(x-268,y-315)<178)
    pixels = (pixels + grain[..., None])*np.clip(ao[...,None],.19,1.)
    Image.fromarray(np.clip(pixels, 0, 255).astype("uint8")).save(dest/"panel.jpg", quality=94)

    dial = Image.new("RGB", (512, 208), "#ffda88")
    d = ImageDraw.Draw(dial)
    for y, offset in [(68, 0), (139, 4)]:
        d.line((6, y, 506, y), fill="#44241a", width=3)
        for i in range(61):
            x = 16 + 8*i
            length = 27 if i % 5 == 0 else 14
            d.line((x, y, x, y+length), fill="#382914", width=3 if length > 21 else 2)
            if i % 10 == 5:
                caption(d, (x, y-21), str(i//10+offset+1), 31, "#382914")
    d.rectangle((303, 0, 310, 207), fill="#be341e")
    d.polygon([(293, 0), (321, 0), (307, 28)], fill="#be341e")
    caption(d, (255, 183), "K C     ×     1 0 0", 23, "#59351c")
    y, x = np.mgrid[-1:1:208j, -1:1:512j]
    shade = 1 - .23*x*x - .25*y*y + .07*np.exp(-((x+y*.22+.6)**2)*180)
    Image.fromarray((np.array(dial)*shade[..., None]).clip(0,255).astype("uint8")).save(dest/"dial.png")


def clouds():
    y, x = np.mgrid[-1:1:256j, -1:1:256j]
    r = (x*x+y*y)**.5
    turbulence = sum(noise(256, 256, 5*2**k)*.57**k for k in range(6))
    for name in ["soot", "flare"]:
        if name == "soot":
            opacity = np.clip((.82 - r + .125*turbulence)*2, 0, 1) * np.clip((1-r)*6,0,1)
            value = np.clip(.67+.14*turbulence-.24*y, .1, 1)
        else:
            opacity = np.exp(-r*6.8) + .36*np.exp(-abs(y)*80-abs(x)*4)
            opacity = np.clip(opacity*(1-r)*2,0,1)
            value = np.ones_like(r)
        rgba = np.stack([value, value, value, opacity],axis=-1)
        Image.fromarray((255*rgba).astype("uint8")).save(dest/(name+".png"))


def audio():
    rate = 44100
    t = np.arange(int(1.85*rate))/rate
    hiss = rng.standard_normal(len(t))
    snap = sosfilt(butter(3, [550, 10500], fs=rate, btype="bandpass", output="sos"),hiss)
    sound = .95*snap*np.exp(-t*21) + .86*np.sin(math.tau*(48*t+2.6*(1-np.exp(-t*51))))*np.exp(-t*10)
    sound += .25*np.sin(math.tau*(2600*t-3800*t*t))*np.exp(-t*10)
    for delay in [.062, .109, .184, .228, .386]:
        dt = np.maximum(0,t-delay)
        sound += .64*(dt>0)*snap*np.exp(-dt*108)
    for i in range(18):
        dt = np.maximum(0,t-rng.uniform(.22,1.25))
        f = rng.uniform(350,1590)
        tone = np.sin(math.tau*f*dt) + .42*np.sin(math.tau*f*2.27*dt)
        sound += (dt>0)*(.147*tone+.22*snap)*np.exp(-dt*rng.uniform(15.,45.))
    sound += gaussian_filter(hiss, 16)*.82*np.exp(-t*2.6)
    echo = sound.copy()
    for delay, volume in [(.068,.19),(.19,.13),(.31,.075)]:
        echo[int(rate*delay):] += sound[:-int(rate*delay)]*volume
    subprocess.run(["ffmpeg","-v","error","-y","-f","f32le","-ar",str(rate),"-ac","1",
                    "-i","-","-c:a","libvorbis","-q:a","6","sound/arc.ogg"],
                   input=(.87*np.tanh(echo)).astype("<f4").tobytes(),check=True)


if __name__ == "__main__":
    panel()
    clouds()
    audio()

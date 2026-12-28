"""Print the deck's original mono effects and seamless stereo habitat.

Run with Python 3.9+ using only its standard library. No recordings or score.
Seconds are relative to the triggering simulation event.
"""

from array import array
from math import cos, exp, pi, sin, tau
from pathlib import Path
from random import Random
import sys
import wave

RATE = 22050
OUT = Path(__file__).resolve().parents[1] / "strokes"


def save(name, channels, peak):
    level = max(max(map(abs, channel)) for channel in channels)
    scale = 32767 * peak / level
    pcm = array("h", (round(v * scale) for frame in zip(*channels) for v in frame))
    if sys.byteorder != "little":
        pcm.byteswap()
    with wave.open(str(OUT / (name + ".wav")), "wb") as wav:
        wav.setnchannels(len(channels))
        wav.setsampwidth(2)
        wav.setframerate(RATE)
        wav.writeframes(pcm.tobytes())


class Stroke:
    def __init__(self, name):
        self.name = name
        self.rng = Random("atlas/" + name)
        self.samples = []

    def layer(self, start, source):
        a = round(start * RATE)
        self.samples.extend([0.0] * (a + len(source) - len(self.samples)))
        for i, v in enumerate(source, a):
            self.samples[i] += v

    def body(self, at, duration, gain, start, end, decay=5.8):
        # A short resonating surface with a changing contact area.
        phase = 0
        sample = []
        length = round(duration * RATE)
        for i in range(length):
            x = i / length
            phase += tau / RATE * (end + (start - end) * (1 - x) ** 3)
            envelope = min(i / 18, (length - i) / 80, 1) * exp(-x * decay)
            sample.append(sin(phase) * gain * envelope)
        self.layer(at, sample)

    def grain(self, at, duration, gain, low, high, texture=0, rise=0.1):
        # Moving average bandpass under a pressure curve with irregular tooth.
        a, b = (1 - exp(-tau * f / RATE) for f in (low, high))
        dark = bright = phase = 0
        speed = texture
        sample = []
        length = round(duration * RATE)
        for i in range(length):
            v = self.rng.uniform(-1, 1)
            dark += a * (v - dark)
            bright += b * (v - bright)
            x = i / length
            pressure = min(1, x / rise) * (1 - x) ** 1.4
            if texture:
                if i % 100 == 0:
                    speed = texture * self.rng.uniform(.32, 1.8)
                phase += tau * speed / RATE
                pressure *= .56 + .44 * sin(phase)
            sample.append((bright - dark) * gain * pressure / (b - a) ** .6)
        self.layer(at, sample)

    def graphite(self, at, duration, gain=1, tooth=61):
        self.grain(at, duration, gain, 320, 3100, tooth)
        self.grain(at, duration, .45 * gain, 2300, 6800, tooth * 2)
        self.body(at, .045, gain * .18, 490, 180)

    def knock(self, at, gain, width=1):
        self.grain(at, .046 * width, gain * .65, 80, 1400)
        self.body(at, .15 * width, gain, 240 / width, 95 / width)
        self.body(at, .08 * width, .3 * gain, 630 / width, 430 / width)

    def clasp(self, at, gain):
        self.grain(at, .045, gain, 700, 4680)
        for freq, time, amount in [(902, .16, .34), (2193, .14, .3), (3563, .08, .19)]:
            self.body(at, time, amount * gain, freq * 1.05, freq)

    def water(self, at, gain, size=1):
        self.body(at, .084 * size, gain, 360 / size, 1130 / size, 3.7)
        self.grain(at, .15 * size, gain * .58, 450, 2300, 47)

    def flutter(self, at, duration, gain, rough=22):
        self.grain(at, duration, gain, 60, 580, rough, .34)
        self.grain(at, duration, gain * .7, 260, 2400, rough, .24)

    def export(self, peak=.44):
        save(self.name, [self.samples], peak)


def companions():
    # Heel, heel, toe. Purl counts with four fine strokes. Knell closes his two claws.
    s = Stroke("sedge")
    s.graphite(0, .07)
    s.graphite(.089, .08, .87)
    s.graphite(.21, .26, 1.2, 25)
    s.flutter(.23, .25, .56)
    s.export(.53)
    s = Stroke("purl")
    for i in range(4):
        s.graphite(i * .071, .081, .63 + .1 * i, 93)
    s.flutter(.12, .44, .65, 32)
    s.export(.49)
    s = Stroke("knell")
    for t in [0, .22]:
        s.knock(t, .74, .72)
        s.graphite(t, .18, .75, 33)
        s.clasp(t + .035, .48)
    s.export(.51)


def actions():
    s = Stroke("mark")
    s.graphite(0, .108, 1, 47)
    s.body(0, .093, .26, 387, 145)
    s.export(.22)
    s = Stroke("dust")
    s.grain(0, .09, .73, 470, 3600, 94)
    s.export(.11)
    s = Stroke("damage")
    s.knock(0, .86, .82)
    s.clasp(.006, .46)
    s.graphite(.012, .115)
    s.export(.43)
    s = Stroke("jump")
    s.grain(0, .18, 1, 120, 960, 20)
    s.body(0, .16, .3, 120, 370)
    s.export(.31)
    s = Stroke("land")
    s.knock(0, .84)
    s.grain(.02, .096, .55, 320, 2100, 42)
    s.export(.28)
    s = Stroke("dash")
    s.flutter(0, .23, 1.0, 12)
    s.grain(.02, .19, .28, 810, 3200)
    s.export(.36)
    s = Stroke("block")
    s.knock(.006, .97, 1.45)
    s.clasp(0, 1)
    s.export(.57)
    s = Stroke("catch")
    s.flutter(0, .23, 1)
    s.graphite(.032, .12, .69)
    s.body(0, .11, .22, 1390, 225)
    s.export(.46)
    s = Stroke("water")
    s.water(0, 1, 1.35)
    s.water(.079, .57, .76)
    s.export(.34)
    s = Stroke("hit")
    s.knock(0, 1.34, 1.6)
    s.grain(0, .32, 1.3, 66, 1750, 40)
    s.grain(.01, .16, .78, 350, 4120)
    s.export(.73)


def press():
    s = Stroke("warn")
    s.grain(0, .89, 1, 110, 1360, 0, .68)
    s.knock(.59, .49, .63)
    s.clasp(.64, .58)
    s.export(.42)
    s = Stroke("open")
    s.clasp(0, .62)
    s.knock(.05, .5)
    s.flutter(.05, .6, .92, 57)
    s.clasp(.42, .6)
    s.export(.49)
    for kind, size in [("pin", 1), ("delayed", 1.5)]:
        s = Stroke(kind)
        s.clasp(0, .71)
        s.body(.011, .22 * size, .19, 1820, 354, 2.2)
        s.grain(.012, .18 * size, .94, 720, 3400)
        s.export(.45 if size == 1 else .55)
    s = Stroke("crease")
    s.knock(0, .84, 1.65)
    s.grain(0, .8, 1, 41, 530, 28)
    for i in range(8):
        s.graphite(.028 + i * .073, .16, .66 - i * .055)
    s.export(.58)
    s = Stroke("pin_card")
    s.clasp(0, 1)
    s.knock(.026, .9)
    s.graphite(.078, .32)
    s.export(.51)
    s = Stroke("unpin")
    s.graphite(0, .16)
    s.clasp(.092, .7)
    s.export(.43)
    s = Stroke("won")
    s.clasp(.014, .92)
    s.clasp(.25, .72)
    s.flutter(.22, .87, .54, 14)
    s.knock(.85, .83, 1.6)
    s.water(1.24, .49)
    s.export(.52)


def book():
    s = Stroke("turn")
    s.graphite(0, .089, 1, 35)
    s.export(.24)
    s = Stroke("cancel")
    s.graphite(0, .15, .42, 21)
    s.knock(.02, .4, 1.35)
    s.export(.32)
    s = Stroke("confirm")
    s.knock(0, .57, .79)
    s.graphite(.043, .106, .41, 39)
    s.export(.37)
    s = Stroke("tear")
    s.grain(0, .38, 1, 180, 1620, 46)
    s.graphite(.04, .27, .82, 106)
    s.export(.49)
    s = Stroke("page")
    s.graphite(0, .16, .68)
    s.flutter(.008, .43, 1.0, 13)
    s.knock(.29, .44, .84)
    s.export(.4)
    s = Stroke("lost")
    s.knock(0, .54, 1.75)
    s.grain(.06, .83, .76, 48, 930, 19)
    s.graphite(.18, .47, .48)
    s.export(.42)


def marsh():
    length, overlap = 13, 2
    channels = []
    for side in ("left", "right"):
        s = Stroke("marsh/" + side)
        s.grain(0, length + overlap, .42, 64, 273, 0, .13)
        for _ in range(26):
            t = s.rng.uniform(0, length + overlap)
            s.grain(t, s.rng.uniform(.6, 3.2), .27, 140, 870, 0, .32)
            s.grain(t, s.rng.uniform(.4, 2), .08, 710, 3500, 14, .35)
        for _ in range(7):
            t = s.rng.uniform(0, length + overlap)
            for _ in range(s.rng.randint(2, 5)):
                size = s.rng.uniform(.77, 2.6)
                s.water(t, s.rng.uniform(.035, .13), size)
                t += s.rng.uniform(.04, .36)
        # Fold the extra two seconds onto the beginning at equal power.
        channel = s.samples[:length * RATE]
        for i in range(overlap * RATE):
            theta = i / (overlap * RATE) * pi / 2
            channel[i] = channel[i] * sin(theta) + s.samples[len(channel) + i] * cos(theta)
        channels.append(channel)
    save("marsh", channels, .16)


if __name__ == "__main__":
    OUT.mkdir(exist_ok=True)
    companions()
    actions()
    press()
    book()
    marsh()

"""Master the original studio suites for seamless in-game use and a listening edition.

Run at repository root with Python, NumPy and FFmpeg. Input FLACs are lossless 48 kHz
stereo. Boundaries in seconds, measured in the masters. Never edits the originals.
"""
from pathlib import Path
import subprocess
import wave

import numpy as np

RATE = 48000
SOURCE = Path("production/score")
ALBUM = Path("build/music")
GAME = Path("sound/music")
FF = ["ffmpeg", "-y", "-loglevel", "error"]
PCM = ["-f", "s16le", "-ar", str(RATE), "-ac", "2"]

# Scene, track, suite, entrance, release, overlap, intended in-game stereo RMS (dBFS).
CUES = [
    ("cover", "A Page in Moonlight", "journal", 2.40, 37.80, 0.54, -23),
    ("intro", "Wet Footprints", "journal", 40.0, 60.72, 0.64, -26),
    ("plan", "Six Little Stations", "journal", 64.0, 103.89, 0.41, -25),
    ("route", "The Canal Keepers", "journey", 0.0, 48.0, 0.00, -24),
    ("torn", "A Missing Stitch", "journal", 49.94, 59.90, 0.37, -26),
    ("camp", "The Offered Palm", "journal", 104.0, 143.98, 0.68, -24),
    ("practice", "The Rafter", "journey", 51.82, 67.90, 0.08, -25),
    ("duel", "Heron Press", "journey", 68.0, 103.99, 0.16, -23),
    ("delayed", "One Finger Apart", "journey", 104.0, 128.10, 0.15, -24),
    ("vesper", "The Bell Keeper", "vesper", 0.0, 31.39, 0.32, -23),
    ("tempest", "Feathers in Freefall", "vesper", 31.39, 64.0, 0.50, -23),
    ("brine", "Spiral Reef", "havens", 0.010, 35.040, 0.121, -23),
    ("flint", "Horn and Hammer", "havens", 35.012, 69.883, 0.088, -23),
    ("loom", "A Knot of Eight", "havens", 70.020, 104.620, 0.760, -22),
    ("prism", "Cut Glass", "havens", 105.012, 138.973, 0.115, -24),
    ("typhoon", "Throne of Thunder", "havens", 140.0, 175.0, 0.080, -22.5),
    ("lost", "A Frayed Thread", "journey", 129.67, 141.74, 0.29, -25),
    ("won", "Unfasten", "journey", 141.76, 159.00, 0.58, -23),
]


def master(stem):
    pcm = subprocess.check_output(FF + ["-i", str(SOURCE / (stem + ".flac")), *PCM, "-"])
    return np.frombuffer(pcm, "<i2").reshape(-1, 2).astype("f") / 32768


def gain(v, rms, peak):
    return v * min(10 ** (rms / 20) / np.sqrt(np.mean(v*v)),
                   10 ** (peak / 20) / np.max(np.abs(v)))


def seam(v, seconds):
    # Move the tail under the first attacks and rotate back just before the
    # blend. Adjacent PCM samples flank the loop point, even at a forte seam.
    n = round(seconds * RATE)
    if not n:
        return v
    q = np.linspace(0, np.pi / 2, n, dtype="f")[:, None]
    blend = v[-n:] * np.cos(q) + v[:n] * np.sin(q)
    return np.concatenate([v[-n-960:-n], blend, v[n:-n-960]])


def encode(v):
    return np.rint(v * 32767).astype("<i2").tobytes()


def storm_turn(clip, overlap):
    # The last violin run cuts off two sixteenths before the brass returns.
    # Reprise its pickup from the preceding eight bars at 164 BPM, keeping
    # the downbeats of all three statements exactly 32 beats apart.
    phrase = 32 * 60 / 164
    cut = round(34.40 * RATE)
    blend = round(.082 * RATE)
    start = cut - round(phrase * RATE)
    turn = clip[start:round((2 * phrase + overlap) * RATE)].copy()
    q = np.linspace(0, np.pi / 2, blend, dtype="f")[:, None]
    turn[:blend] = clip[cut:cut+blend] * np.cos(q) + turn[:blend] * np.sin(q)
    return np.concatenate([clip[:cut], turn])


def render():
    GAME.mkdir(parents=True, exist_ok=True)
    ALBUM.mkdir(parents=True, exist_ok=True)
    scores = {stem: master(stem) for stem in dict.fromkeys(cue[2] for cue in CUES)}
    edition = ALBUM / "The Living Deck.wav"
    cues = ['TITLE "The Living Deck"', 'FILE "The Living Deck.wav" WAVE']
    with wave.open(str(edition), "wb") as album:
        album.setparams((2, 2, RATE, 0, "NONE", "PCM"))
        offset = 0
        for idx, (name, title, stem, start, end, overlap, level) in enumerate(CUES, 1):
            clip = scores[stem][round(start*RATE):round(end*RATE)].copy()
            if name == "typhoon":
                clip = storm_turn(clip, overlap)
            if name == "torn":
                # Answer the opening pizzicato with a stretched fragment of the
                # end-of-duel reed lament. The writing frays under the cello.
                phrase = scores["journey"][round(129.67*RATE):round(134.4*RATE)]
                slow = np.arange(len(phrase)*2) * 0.5
                reed = np.stack([np.interp(slow, np.arange(len(phrase)), part)
                                 for part in phrase.T], axis=1)
                reed *= np.hanning(len(slow))[:, None]
                clip[:len(reed)] += reed * 0.18
            clip[:288] *= np.linspace(0, 1, 288)[:, None]
            # The faster battles cross the loop point on a strong beat.
            release = round(RATE * (0.012 if stem == "havens" else 0.024 if name=="route" else 0.115))
            clip[-release:] *= np.linspace(1, 0, release)[:, None]
            loop = seam(gain(clip, level, -6), overlap)
            path = GAME / (name + ".ogg")
            subprocess.run(FF + PCM + ["-i", "-", "-map_metadata", "-1",
                "-metadata", "title="+title, "-c:a", "libvorbis", "-q:a", "5", str(path)],
                input=encode(loop), check=True)
            print(name, round(len(loop)/RATE,3), "seconds", path.stat().st_size, "bytes")
            # The listening edition has unlooped cadences and a little more headroom
            # between pieces. Preserve the ebb and flow within each phrase.
            clip[-28800:] *= np.cos(np.linspace(0, np.pi / 2, 28800))[:, None]
            raw = encode(gain(clip,level+4,-2.2))
            stamp = round(offset * 75 / RATE)
            cues.extend([f"  TRACK {idx:02d} AUDIO", f'    TITLE "{title}"',
                         f"    INDEX 01 {stamp//4500:02d}:{stamp//75%60:02d}:{stamp%75:02d}"])
            album.writeframes(raw)
            album.writeframes(bytes(RATE * 2))
            offset += len(clip) + RATE//2
    edition.with_suffix(".cue").write_text("\n".join(cues)+"\n")
    subprocess.run(FF + ["-i", str(edition), "-c:a", "libmp3lame", "-q:a", "2",
                   "-metadata", "title=The Living Deck", str(edition.with_suffix(".mp3"))], check=True)


if __name__ == "__main__":
    render()

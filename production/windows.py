"""Build an offline Windows ZIP. Pass --test on Windows or WSL to play the packaged duel."""

import argparse
import os
from pathlib import Path
import subprocess
import tempfile
from zipfile import ZipFile, ZIP_DEFLATED


ROOT = Path(__file__).resolve().parents[1]
BUILD = ROOT / "build"
WORK = ROOT / ".work/windows"
GAME = "The Living Deck"
BUNDLE = BUILD / "the-living-deck-windows-x86_64.zip"

INSTRUCTIONS = """THE LIVING DECK    /    The Seven Trails
Offline prototype for Windows x64

Use Extract All, then open The Living Deck.exe.
Keep The Living Deck.pck beside the EXE. No installer is needed.

Begin journey to learn by playing. Already have a journal? Select
Practice, then Field lesson. It has its own save. Shift skips the lesson.

Move with A/D. Stand on the gold print and press E for a free leap.
Hold J to break the seal. R selects Purl. E calls her to catch the pin.
Jump with Space as the fold approaches. R selects Knell. Press E on gold.

Guard at least two red pins on the map. Move one companion to an ink
drop for extra calls. Q/R selects a card and A/D changes its position.
E sets out, Space advances one stop and J skips travel.
At camp use A/D to choose a gift. E starts the duel.

Read the symbols above the arena from left to right. Break every seal.
Use Q/R to select the indicated friend, then press E on the gold cue.
Sedge leaps above tides. Purl catches swarms. Knell shields the crush.
A counter clears bullets and refunds ink. Dash with Shift to dodge red.
Hold J to shoot. Three contacts refill one ink, even on sealed armor.
Only the green core takes charcoal damage. Switch cards between calls.
Borrow a pinned friend on the gold print or spend two ink to free them.
A missed seal carries to the next wave. E advances after each win.
Practice has both phases of all seven bosses. Esc opens the guide.

Controller defaults
Left stick moves. D-pad navigates. LB/RB cycle cards.
A jumps, B dashes, X throws, Y interacts and Menu pauses.

Saves are under %APPDATA%\\the_living_deck. Practice has its own slot.
Credits and license notices are in the licenses folder.
"""


def run(command, log_name, *, player=False):
    log = WORK / log_name
    if player:
        log.unlink(missing_ok=True)
        command += ["--log-file", windows_path(log), "--", "--test", "--record"]
        if "--script" in command:
            command.append(windows_path(ROOT))
    result = subprocess.run(command, cwd=ROOT, capture_output=True, timeout=180)
    output = (result.stdout + result.stderr).decode("utf-8", errors="replace")
    # A GUI player can have no console attached on Windows.
    if player and log.exists():
        output += log.read_text(encoding="utf-8", errors="replace")
    else:
        log.write_text(output, encoding="utf-8")
    if result.returncode or "ERROR:" in output or "leaked at exit" in output:
        raise SystemExit(f"Failed {log_name}. See {log}\n{output[-1600:]}")
    return output


def windows_path(path):
    if os.name == "nt":
        return str(path)
    return subprocess.check_output(["wslpath", "-m", path], text=True).strip()


def test_windows(exe):
    exe.chmod(0o755)
    run([exe, "--headless", "--quit-after", "5"], "startup.log", player=True)
    output = run([exe, "--audio-driver", "Dummy", "--position", "-6000,-6000",
                  "--script", windows_path(ROOT / "tests/desktop.gd")],
                 "replay.log", player=True)
    if "PASS • desktop replay" not in output:
        raise SystemExit("Windows replay did not reach the victory check.")
    if "PASS • eighteen scene cues" not in output or "PASS • Vesper" not in output:
        raise SystemExit("Windows replay did not reach every music cue.")
    for boss in ("brine","flint","loom","prism","tempest"):
        if f"PASS • {boss} restored" not in output:
            raise SystemExit(f"Windows replay did not finish {boss}")
    print("Passed Windows startup, mid-pin save, restore, seven victories and all eighteen music cues.")


def package(test):
    editor = os.environ.get("GODOT", ROOT / ".tools" / ("godot.exe" if os.name == "nt" else "godot"))
    if not (ROOT / ".tools/windows_release_x86_64.exe").is_file():
        raise SystemExit("Extract templates/windows_release_x86_64.exe from Godot 4.5.1 export templates into .tools/")
    WORK.mkdir(parents=True, exist_ok=True)
    (BUILD / "windows").mkdir(parents=True, exist_ok=True)
    (BUILD / ".gdignore").touch()
    run([editor, "--headless", "--import"], "import.log")
    run([editor, "--headless", "--export-release", "Windows"], "export.log")
    if os.name != "nt":
        # WSL interop needs an executable file even for the unpackaged player.
        (BUILD / "windows" / (GAME + ".exe")).chmod(0o755)
    # Stage the actual distributable. A broken export must leave the previous ZIP intact.
    with tempfile.TemporaryDirectory(dir=WORK) as directory:
        staging = Path(directory)
        candidate = staging / BUNDLE.name
        with ZipFile(candidate, "w", compression=ZIP_DEFLATED) as archive:
            for suffix in [".exe", ".pck"]:
                archive.write(BUILD / "windows" / (GAME + suffix), f"{GAME}/{GAME}{suffix}")
            archive.writestr(f"{GAME}/PLAY.txt", INSTRUCTIONS.replace("\n", "\r\n"))
            assets = ROOT / "assets"
            for notice in [assets / "CREDITS.txt", *assets.glob("Godot*.txt"), *assets.glob("fonts/*-OFL.txt")]:
                archive.write(notice, f"{GAME}/licenses/{notice.name}")
        with ZipFile(candidate) as archive:
            if test:
                archive.extractall(staging)
                test_windows(staging / GAME / (GAME + ".exe"))
            elif archive.testzip() is not None:
                raise SystemExit("Windows ZIP failed verification.")
        # Keep the local launch folder in sync with the tested ZIP. Reuse the
        # exported binary data when the filesystem supports hard links.
        with ZipFile(candidate) as archive:
            directory = BUNDLE.with_suffix("")
            for name in archive.namelist():
                path = directory / name
                path.parent.mkdir(exist_ok=True, parents=True)
                if path.suffix in (".exe", ".pck"):
                    linked = staging / (path.name + ".new")
                    try:
                        os.link(BUILD / "windows" / path.name, linked)
                    except OSError:
                        linked.write_bytes(archive.read(name))
                    linked.replace(path)
                else:
                    archive.extract(name, directory)
                if path.read_bytes() != archive.read(name):
                    raise SystemExit(f"Local build differs from package at {name}")
        candidate.replace(BUNDLE)
    print(BUNDLE)


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--test", action="store_true", help="Launch the native EXE and replay the full duel.")
    package(parser.parse_args().test)

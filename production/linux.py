"""Export a self-contained Linux game, with an optional extracted-player replay."""
import argparse
import os
from pathlib import Path
import subprocess
import tempfile
from zipfile import ZIP_DEFLATED, ZipFile

from windows import BUILD, INSTRUCTIONS, ROOT

PLAYER = "the-living-deck.x86_64"
BUNDLE = BUILD / "the-living-deck-linux-x86_64.zip"
WORK = ROOT / ".work/linux"


def run(command, log):
    result = subprocess.run(command, cwd=ROOT, capture_output=True, timeout=180)
    output = (result.stdout + result.stderr).decode(errors="replace")
    (WORK / log).write_text(output, encoding="utf-8")
    if result.returncode or "ERROR:" in output or "leaked at exit" in output:
        raise SystemExit(f"Failed {log}\n{output[-1600:]}")
    return output


def package(test):
    editor = os.environ.get("GODOT", ROOT / ".tools/godot")
    WORK.mkdir(parents=True, exist_ok=True)
    BUILD.mkdir(exist_ok=True)
    (BUILD / ".gdignore").touch()
    run([editor, "--headless", "--import"], "import.log")
    run([editor, "--headless", "--export-release", "Linux"], "export.log")
    instructions = INSTRUCTIONS.split("Offline prototype")[0] + (
        "Offline prototype for Linux x86-64\n\n"
        f"Run ./{PLAYER} in the extracted folder. If your archive manager removed\n"
        f"the execute permission, use chmod +x {PLAYER}.\n\n"
        "Begin journey" + INSTRUCTIONS.split("Begin journey")[1].split("Saves are under")[0]
        + "Standard save folder is ~/.local/share/the_living_deck/.\n"
        "Credits and license notices are in the licenses folder.\n"
    )
    with tempfile.TemporaryDirectory(dir=WORK) as folder:
        root = Path(folder)
        candidate = root / BUNDLE.name
        with ZipFile(candidate, "w", compression=ZIP_DEFLATED) as archive:
            archive.write(BUILD / PLAYER, f"the-living-deck/{PLAYER}")
            archive.writestr("the-living-deck/PLAY.txt", instructions)
            assets = ROOT / "assets"
            for notice in [assets / "CREDITS.txt", *assets.glob("Godot*.txt"), *assets.glob("fonts/*-OFL.txt")]:
                archive.write(notice, f"the-living-deck/licenses/{notice.name}")
        with ZipFile(candidate) as archive:
            if archive.testzip() is not None:
                raise SystemExit("Linux ZIP failed verification.")
            if test:
                archive.extractall(root)
                player = root / "the-living-deck" / PLAYER
                player.chmod(0o755)
                output = run([player, "--audio-driver", "Dummy", "--script", ROOT / "tests/desktop.gd",
                              "--", "--test", "--record", ROOT], "replay.log")
                if output.count("PASS •") != 8 or "eighteen scene cues" not in output:
                    raise SystemExit(f"Linux replay incomplete\n{output[-1600:]}")
                print("\n".join(line for line in output.splitlines() if line.startswith("PASS")))
        candidate.replace(BUNDLE)
    print(BUNDLE)


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--test", action="store_true", help="Play all seven encounters in the extracted build.")
    package(parser.parse_args().test)

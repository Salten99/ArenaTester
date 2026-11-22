"""Builds an arena enemy and renders a review sheet (front, 3/4, side, running, head close-up).

    python tools/build_monster.py <unit_id> [sheet.png]

The model goes to game/models/own/ (see tools/blender/make_arena_monster.py); the sheet defaults to
<unit_id>_sheet.png in the system temp folder.
"""
import os
import subprocess
import sys
import tempfile

from PIL import Image

BLENDER = r"C:\Program Files\Blender Foundation\Blender 5.2\blender.exe"
ROOT = os.path.abspath(os.path.join(os.path.dirname(os.path.abspath(__file__)), ".."))


def run(args):
    r = subprocess.run([BLENDER, "-b", "-P", *args], capture_output=True, text=True)
    errors = [l for l in (r.stdout + r.stderr).splitlines() if "Error" in l or "Traceback" in l or "line " in l]
    if r.returncode or errors:
        print("\n".join(errors[-30:]) or r.stderr[-3000:])
    return r


def main():
    unit = sys.argv[1]
    sheet = sys.argv[2] if len(sys.argv) > 2 else os.path.join(tempfile.gettempdir(), unit + "_sheet.png")
    r = run([os.path.join(ROOT, "tools", "blender", "make_arena_monster.py"), "--", unit])
    print("\n".join(l for l in r.stdout.splitlines() if "tris" in l))
    import json
    rows = json.load(open(os.path.join(ROOT, "game", "data", "barbarians_beasts.json"), encoding="utf-8"))
    glb = os.path.join(ROOT, "game", "models", "own", next(x for x in rows if x["unit_id"] == unit)["model_file"])
    sheet_of(glb, sheet)


def sheet_of(glb, sheet):
    """Renders the five review panels of `glb` side by side into `sheet`."""
    prefix = os.path.splitext(sheet)[0]
    run([os.path.join(ROOT, "tools", "blender", "render_turnaround.py"), "--", glb, prefix])
    ims = [Image.open(f"{prefix}_{i}.png").convert("RGB") for i in range(5)]
    out = Image.new("RGB", (700 * 5, 900))
    for i, im in enumerate(ims):
        out.paste(im.resize((700, 900)), (700 * i, 0))
    out.save(sheet)
    for i in range(5):
        os.remove(f"{prefix}_{i}.png")
    print("sheet:", sheet)


if __name__ == "__main__":
    main()

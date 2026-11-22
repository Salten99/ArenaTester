"""Builds one of the arena's enemies with Pantheon Valley's people generator, so it matches the game's low-poly
people and plays the shared KayKit animations.

    blender -b -P tools/blender/make_arena_monster.py -- <unit_id>

Each enemy is a file in arena_monsters/ named after its unit id (game/data/barbarians_beasts.json) that sets:
    PROFILE   the generator's look table (see make_characters.py: BARB, MONSTER and the race tables)
    install(mc, R)   swaps in its own parts (head, legs, arms, extras) on the generator before it builds
    KINDS     optional [(color, material kind)] for the painted texture (pixel_paint)
    HEIGHT    optional height in metres (default 1.8; the game enlarges Large units itself)
Writes game/models/own/<model_file>, which the game picks over the generated one. Needs Pantheon Valley
next to this project (../GodsGame), whose tools/blender/make_characters.py does the building.
"""
import importlib
import os
import shutil
import sys
import tempfile

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.abspath(os.path.join(HERE, "..", ".."))
sys.path.insert(0, os.path.abspath(os.path.join(ROOT, "..", "GodsGame", "tools", "blender")))
sys.path.insert(0, os.path.join(HERE, "arena_monsters"))
import make_characters as mc  # noqa: E402

DATA = os.path.join(ROOT, "game", "data")
OWN = os.path.join(ROOT, "game", "models", "own")


def main():
    unit = sys.argv[sys.argv.index("--") + 1]
    mod = importlib.import_module(unit)
    load = mc.load
    mc.DATA = DATA
    mc.load = lambda name: load(name) if os.path.exists(os.path.join(DATA, name + ".json")) else []
    row = next(r for r in mc.load("barbarians_beasts") if r["unit_id"] == unit)
    R = mod.PROFILE
    mc.PROFILES[unit] = R
    mc.PEOPLE[unit] = unit
    kinds_for = mc.kinds_for
    mc.kinds_for = lambda P: (list(getattr(mod, "KINDS", [])) if P is R else []) + kinds_for(P)
    mc.write_cloth_colors = lambda _out: None  # a monster has no god colors
    if hasattr(mod, "HEIGHT"):  # the generator draws every monster 1.8 m tall
        model_list = mc.model_list
        mc.model_list = lambda races: [(f, r, k, ro, mod.HEIGHT if r == unit else s) for f, r, k, ro, s in model_list(races)]
    mod.install(mc, R)
    tmp = tempfile.mkdtemp()  # the generator also writes a held.json there; the game reads gen/held.json
    sys.argv = [sys.argv[0], "--", "--race", unit, "--files", row["model_file"], "--out", tmp, "--no-preview"]
    mc.main()
    stem = os.path.splitext(row["model_file"])[0]
    for f in os.listdir(tmp):
        if f.startswith(stem):
            shutil.copy(os.path.join(tmp, f), os.path.join(OWN, f))
    shutil.rmtree(tmp, ignore_errors=True)


if __name__ == "__main__":
    main()

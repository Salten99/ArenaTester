"""Builds a prop, weapon or other model without a skeleton, and renders a review sheet.

    python tools/build_model.py <builder script> <output .glb> [sheet.png]

The builder script runs in Blender as `blender -b -P <script> -- <output .glb>` and exports there.
"""
import os
import sys
import tempfile

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from build_monster import ROOT, run, sheet_of  # noqa: E402


def main():
    script, glb = os.path.abspath(sys.argv[1]), os.path.abspath(sys.argv[2])
    sheet = sys.argv[3] if len(sys.argv) > 3 else os.path.join(tempfile.gettempdir(), os.path.basename(glb) + "_sheet.png")
    r = run([script, "--", glb])
    print("\n".join(l for l in r.stdout.splitlines() if "tris" in l.lower()))
    sheet_of(glb, sheet)


if __name__ == "__main__":
    main()

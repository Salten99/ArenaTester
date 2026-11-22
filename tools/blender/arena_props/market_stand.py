"""Greek agora stall: plank counter on trestles, four posts, a sloping striped awning, a row of
amphorae (painted black band) and baskets of fruit on the counter."""
import os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from _common import (amphora, BRONZE, CLOTH, LINEN, WOOD, WOOD_DARK, WOOD_LIGHT, hexc,  # noqa: E402
                     build)


def market_stand(b):
    b.box((0, 0, 0.36), (0.9, 0.48, 0.05), WOOD_LIGHT)  # counter
    b.box((0, -0.225, 0.2), (0.86, 0.03, 0.28), WOOD)  # front panel
    b.box((0, -0.24, 0.3), (0.86, 0.01, 0.04), BRONZE)  # painted band
    for x in (-0.42, 0.42):
        for y in (-0.22, 0.22):
            h = 0.85 if y < 0 else 1.0
            b.box((x, y, h / 2), (0.045, 0.045, h), WOOD_DARK)
    b.box((0, 0.0, 0.95), (0.92, 0.6, 0.03), LINEN, rot=(0.25, 0, 0))  # plain linen awning
    b.box((0, -0.295, 0.85), (0.92, 0.014, 0.07), CLOTH)  # valance under the front edge
    for i in range(9):  # meander (key) steps painted on it
        x = -0.4 + i * 0.1
        b.box((x, -0.303, 0.855), (0.05, 0.004, 0.035), LINEN, shift=(0.01, 0))
    for k, x in enumerate((-0.3, -0.17, -0.04)):
        amphora(b, x, 0.08, 0.385, 0.22 if k != 1 else 0.26)
    for k, (x, col) in enumerate(((0.12, hexc("8fbf4a")), (0.28, hexc("e05a3a")))):
        b.loft([((x, -0.05, 0.385), 0.05, 0.05), ((x, -0.05, 0.43), 0.07, 0.07)], hexc("a07a42"), sides=6)  # basket
        for j in range(3):
            b.chunk((x + (j - 1) * 0.035, -0.05 + (j % 2) * 0.03, 0.445), (0.045, 0.045, 0.045), col, sides=5)


build("market_stand", market_stand, 8, 21)

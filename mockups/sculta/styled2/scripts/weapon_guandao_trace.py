# Traces style_ref/guandao_ref.jpg into styled2/scripts/weapon_guandao.sculta (blade only).
# Shaft, gold collar, dragon snout and butt cap keep the round-2 parts.
import sys, os
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from trace_lib import trace, fmt
REF = 'C:/Users/samue/Desktop/ArenaGame/mockups/sculta/style_ref/guandao_ref.jpg'
OUT = 'C:/Users/samue/Desktop/ArenaGame/mockups/sculta/styled2/scripts/weapon_guandao.sculta'
# blade tip (row, col) in the photo; butt is the far end; blade starts at z 0.34 (under the collar)
pts, ctx = trace(REF, thr=100, bright_bg=True, pick_how='big', tip=(330, 25), z0=-0.559, z1=1.16, z_cut=0.34)
print('k', ctx['k'], 'points', len(pts), 'x range', pts[:,0].min(), pts[:,0].max(), 'z range', pts[:,1].min(), pts[:,1].max())
text = f'''def steel(m) = m | flat() | mat("steel", color=(0.86, 0.88, 0.90), metallic=0.6, roughness=0.35)
def gold(m) = m | flat() | mat("gold", color=(0.85, 0.66, 0.25), metallic=0.8, roughness=0.3)
# blade: traced from style_ref/guandao_ref.jpg (points are (width, length) in metres)
blade = steel(extrude2d({fmt(pts)}, -0.02, 0.02) | rot(90, 0, 0))
# shaft ends at the gold collar
shaft = steel(cone(0.036, 0.028, 2.05, segs=6) | align_z0(-1.80) | rot(0, 0, 30))
collar = gold(box(0.09, 0.06, 0.10, at=(0, 0, 0.30)))
snout = gold(cone(0.03, 0.0, 0.06, segs=4) | rot(0, -90, 0) | move(-0.05, 0, 0.30))
cap = gold(cone(0.04, 0.004, 0.12, segs=6) | rot(180, 0, 0) | align_z0(-1.86))
'''
open(OUT, 'w').write(text)
print('wrote', OUT)

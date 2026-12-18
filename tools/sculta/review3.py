# Round-3 review images: round 3 render | the user's reference. Usage: python review3.py <mockups/sculta dir>
import sys, os
from PIL import Image, ImageDraw, ImageFont
R = sys.argv[1]
items = [(4,'gear_katana','katana_ref.jpg'),(8,'weapon_twin_khopesh','khopesh_ref.jpg'),(13,'weapon_trident','trident_ref.jpg'),(14,'weapon_guandao','guandao_ref.jpg'),(18,'gear_club','club_ref.jpg'),(20,'weapon_warhammer','warhammer_ref.jpg'),(22,'weapon_battle_axe','battle_axe_ref.jpg'),(29,'weapon_crossbow','crossbow_ref1.jpg'),(35,'gear_hooks','hooks_ref.jpg')]
os.makedirs(R+'/review3', exist_ok=True)
font = ImageFont.truetype('arial.ttf', 22); small = ImageFont.truetype('arial.ttf', 17)
S = 520
def fit(p):
    im = Image.open(p).convert('RGBA'); w = int(im.width*S/im.height)
    return im.resize((w, S))
for n, name, ref in items:
    ims = [('round 3', fit(f'{R}/styled2/render/{name}.png')), ('your reference', fit(f'{R}/style_ref/{ref}'))]
    W = sum(i.width for _, i in ims); s = Image.new('RGBA', (W, S+80), (60,60,66,255)); d = ImageDraw.Draw(s); x = 0
    for t, i in ims:
        s.alpha_composite(i, (x, 40)); d.text((x+10, 10), t, fill='white', font=small); x += i.width
    d.text((10, S+48), f'#{n}  {name}', fill='white', font=font)
    s.convert('RGB').save(f'{R}/review3/{n:02d}_{name}.png')
print('ok')

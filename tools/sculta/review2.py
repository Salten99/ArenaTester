import sys, os
from PIL import Image, ImageDraw, ImageFont
R = sys.argv[1]
rows = [l.split('|') for l in open(R+'/review.md', encoding='utf-8') if l.startswith('| ') and '| change |' in l]
pf = {'gear_sword':'arming-sword-ab8738','weapon_battle_axe':'double-bit-greataxe-d4f81b','weapon_crossbow':'crossbow-59750a','gear_chakram':'chakram-fe3ecf','gear_wand':'magic-wand-83682a'}
refs = {'gear_katana':['katana_ref.jpg'],'weapon_twin_khopesh':['khopesh_ref.jpg'],'weapon_trident':['trident_ref.jpg'],'weapon_guandao':['guandao_ref.jpg'],'gear_club':['club_ref.jpg'],'weapon_warhammer':['warhammer_ref.jpg'],'weapon_battle_axe':['battle_axe_ref.jpg'],'weapon_crossbow':['crossbow_ref1.jpg'],'gear_hooks':['hooks_ref.jpg']}
os.makedirs(R+'/review2', exist_ok=True)
try: font = ImageFont.truetype('arial.ttf', 22); small = ImageFont.truetype('arial.ttf', 17)
except: font = small = ImageFont.load_default()
S = 420
def fit(p, h=S):
    im = Image.open(p).convert('RGBA'); w = int(im.width*h/im.height)
    if w > S*1.3: w = int(S*1.3); h2 = int(im.height*w/im.width); im = im.resize((w,h2)); c = Image.new('RGBA',(w,h),(60,60,66,255)); c.alpha_composite(im,(0,(h-h2)//2)); return c
    return im.resize((w,h))
for r in rows:
    n, name, fb = r[1].strip(), r[2].strip(), r[4].strip()
    cols = [('round 1', R+'/styled/render/'+name+'.png'), ('round 2 (Sculta)', R+'/styled2/render/'+name+'.png')]
    if name in pf: cols.append(('Polyfork', R+'/polyfork/render/'+pf[name]+'.png'))
    for f in refs.get(name, []): cols.append(('your reference', R+'/style_ref/'+f))
    ims = [(t, fit(p)) for t, p in cols]
    W = sum(i.width for _, i in ims); H = S+80
    s = Image.new('RGBA', (W, H), (60,60,66,255)); d = ImageDraw.Draw(s); x = 0
    for t, i in ims:
        s.alpha_composite(i, (x, 40)); d.text((x+10, 10), t, fill='white', font=small); x += i.width
    d.text((10, S+48), f'#{n}  {name}', fill='white', font=font)
    s.convert('RGB').save(f'{R}/review2/{int(n):02d}_{name}.png')
print('ok')

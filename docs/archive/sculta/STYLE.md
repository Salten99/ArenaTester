# Weapon style guide (Sculta restyle)

Reference pictures (open them with Read before modeling):
- `ref1_warm_lowpoly.jpg`: **the main style.** Follow it closely.
- `ref2_clean_medieval.png`: colour accents, striped poles, heraldic shields, metal-rimmed wooden shields.
- `ref3_dark_fantasy.png`: fantasy extras: gems on staffs and wands, curved hooked blades, spiked heads.

## The look
- **Big flat facets.** Every part is `| flat()`. Round things use `segs=6` (handles, pommels, bands) or `segs=8` (heads, drums, big round parts). Never above 12.
- **Blades have a centre ridge.** Make them with `loft` over diamond cross-sections, `[(w,0),(0,t),(-w,0),(0,-t)]`, from wide at the guard to a point. Curved blades: offset each section's x as you go up. Single-edged blades (katana, saber, khopesh, talwar, knife): a lopsided diamond, `[(w,0),(0,t),(-w*0.3,0),(0,-t)]` (thick spine on one side). Axe and halberd heads: thin faceted plates, wider at the edge.
- **Handles are wood, tapered, 6-sided**, with 1–3 tan wrap bands slightly wider than the handle. Long poles get a black or dark iron butt cap and a pointed or faceted end.
- **Pommels and caps are pointed** 6-sided cones or faceted blocks, often dark iron.
- **Chunky silhouettes.** Clear, slightly exaggerated shapes: big axe crescents, thick hammer heads, wide guards, spikes on clubs and maces as small 4–6-sided cones.
- **Poly budget:** most weapons 60–400 faces. No smooth curves anywhere.

## Palette (sRGB 0..1, one `mat` per colour; reuse the exact names and values)
| name | colour | for |
|---|---|---|
| `steel` | (0.86, 0.88, 0.90), metallic 0.6, roughness 0.35 | blades, points |
| `iron` | (0.20, 0.20, 0.22), metallic 0.7, roughness 0.5 | guards, pommels, caps, hammer heads |
| `grey_metal` | (0.55, 0.57, 0.60), metallic 0.7, roughness 0.45 | heavy heads, rims |
| `wood` | (0.69, 0.40, 0.19), roughness 0.8 | handles, shafts, bows |
| `wood_light` | (0.86, 0.72, 0.52), roughness 0.9 | wrap bands, bow grips, inlays |
| `leather` | (0.35, 0.20, 0.12), roughness 0.9 | grips, straps |
| `gold` | (0.85, 0.66, 0.25), metallic 0.8, roughness 0.3 | fittings on fancy weapons |
| `accent_red` | (0.72, 0.16, 0.14), roughness 0.6 | lacquer, cords, stripes |
| `accent_blue` | (0.18, 0.32, 0.62), roughness 0.6 | stripes, shield paint |
| `gem_blue` / `gem_purple` / `gem_green` / `gem_red` | (0.25,0.55,0.95) / (0.55,0.25,0.85) / (0.25,0.80,0.40) / (0.90,0.15,0.20), emissive same colour, strength 1.5 | staffs, wands, magic weapons |
| `cloth` / `paper` | (0.90, 0.86, 0.78) | scrolls, ofuda, fans, drum skin |

Keep each weapon's own identity where it has one (the flame sword's orange flame blade, the yumi's lacquer bands, the bamboo blowgun): use the nearest palette colour or add one extra named colour.

## Proven recipe (an arming sword, ~80 faces)
```sculta
def dia(w, t) = [(w, 0), (0, t), (-w, 0), (0, -t)]
blade = loft([(0.10, dia(0.035, 0.009)), (0.55, dia(0.031, 0.008)), (0.78, dia(0.018, 0.006)), (0.86, dia(0.001, 0.001))], segs=8)
  | flat() | mat("steel", color=(0.86, 0.88, 0.90), metallic=0.6, roughness=0.35)
guard = loft([(0.085, [(0.15,0),(0.13,0.012),(-0.13,0.012),(-0.15,0),(-0.13,-0.012),(0.13,-0.012)]), (0.11, [(0.12,0),(0.10,0.010),(-0.10,0.010),(-0.12,0),(-0.10,-0.010),(0.10,-0.010)])], segs=8)
  | flat() | mat("iron", color=(0.20, 0.20, 0.22), metallic=0.7, roughness=0.5)
grip = cone(0.016, 0.019, 0.20, segs=6) | align_z0(-0.11) | rot(0, 0, 30) | flat() | mat("wood", color=(0.69, 0.40, 0.19), roughness=0.8)
_band = cyl(0.021, 0.035, segs=6)
wrap = union([_band | align_z0(z) for z in [-0.06, 0.03]]) | flat() | mat("wood_light", color=(0.86, 0.72, 0.52), roughness=0.9)
pommel = cone(0.028, 0.004, 0.06, segs=6) | rot(180, 0, 0) | align_z0(-0.17) | flat() | mat("iron", color=(0.20, 0.20, 0.22), metallic=0.7, roughness=0.5)
```
Note: `loft` lays its 2D sections in Sculta XY at each Z, so the blade's width is X and thickness is Y (glTF Z), the same as the current weapons.

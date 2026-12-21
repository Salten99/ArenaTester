# Element skin shader: keep, cheapen or drop
Type: grilling
Branch: 22 Materials, shaders, lighting and atmosphere
Status: closed
Blocked by: none
Needs from other branches: 12-06 The elemental avatar: the Fire skin in play + 12-07 The other three elemental skins: colours and bodies (whether the four elemental avatars stay in 2.0 and which of them get a skin)
Sources: old ticket 08 (elemental avatars, closed 2026-11-24); lane H section 2; lane N SCALE-7 (DESIGN, look); lane H section 8 (contradiction 4)

## Question
The Fire avatar's skin shader (`element_skin.gdshader`, the Lord of the Forge body) is marked "rough placeholder: Fire first". It runs a 27-cell 3D Voronoi per pixel. Which should happen?
- Keep as built: the Fire skin shader as it runs today (27-cell 3D Voronoi per pixel)
- A: Keep as it is, for Fire only.
- B: Keep, with a cheaper pattern.
- C: Drop, and show the avatar's element by the aura particles only.
- D: Something else, named by the user.

## Facts it rests on
- Shader: `game/shaders/element_skin.gdshader`, loop at line 24 (lane H section 2).
- Used by `player.gd`, `character_model.gd`, `tests_player.gd` (lane H section 2).
- Only Fire has a skin so far; the other three keep the plain body (ticket 08 resolution).
- Whether the Fire path is the one the arena runs is unchecked (lane H section 8, item 4).

## Resolution
Closed 2026-12-21 (D431), PROVISIONAL: revisit once its prototype or recording exists (D187). "Take all ten". The Fire skin shader stays, cheapened only if it is over budget.

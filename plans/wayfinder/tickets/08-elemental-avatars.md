# Elemental avatar look and feel
Type: wayfinder:prototype (HITL) · Status: closed · Assignee: Salten99 · Blocked by: —

## Question

What does each god's elemental avatar look like and how does it move? There are four: fire, ice, lightning and stone. Decide:
- The silhouette and size.
- Whether the four share one rig and animation set, as the race models do now.
- How the element shows: a glowing material, particles, a trail.
- How the avatar replaces race selection in the menu and the code.

Make a rough placeholder of one avatar to react to.

## Resolution (2026-11-24, with the user)

- **Body:** a human-shaped figure made of the element. All four avatars share the user's `player_body.glb` on the KayKit Rig_Medium skeleton, so every existing animation works.
- **Own bodies later:** a `body_<god>.glb` slot will let the user drop in a model per god. Building that slot is part of the avatar build-out, not done yet.
- **The element shows** through a skin shader on the body plus the existing aura particles.
- **Head:** keep the glowing element head ball (`set_head_ball`).
- **Race selection** was never in the menus. Play always uses `START_RACE = "dwarf"` and the player already picks a god, so nothing in the menu needs replacing. The leftover race stats and the race id can go when the race actives are removed.
- **Prototype:** Lord of the Forge's magma skin.
  - `game/shaders/element_skin.gdshader`: a dark crust with glowing cracks that slowly pulse.
  - `CharacterModel.set_element_skin`, called from `Player.setup`, with a check added to the test_element_head test.
  - Only Fire has a skin so far; the other three keep the plain body until their colors are chosen.
  - It hasn't been looked at in game yet. The user should play the Forge god and react.

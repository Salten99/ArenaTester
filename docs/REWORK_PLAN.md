# Arena Rework Plan (rebuilt on the current game, 2026-11-22)

The handoff of 2026-11-22 ("Arena Game Rework: Session Handoff") planned four themed levels, a Cowboy Elemental, a tether and a 28-enemy roster as if from scratch. Most of it already exists here. This plan keeps what's built and adds only what's missing.

## What the handoff asked vs. what's already here

| Handoff item | Already in the game | Gap |
|---|---|---|
| Godot 4.6+ | Godot 4.7.2 | none |
| Camera question | Close first/third person (`CameraRig`, T switches) | none: settled |
| Tether: yank small, pull you to large | `Chain` (player/chain.gd): hook, reel, slam, swing, drag, yank, pull-you-in + drop kick on Large/bosses | "tie up" for medium enemies |
| Tether anchors (columns, trees) | `LedgeAnchor` gold rings sling you onto walls | **swing around a column** (phase 1) |
| Tether skin per level | Steel links drawn in code (`Chain._show_line`) | per-level link look |
| Levels | `EndlessArena.SETTINGS`: Sunlit Colosseum, Frozen Ruins, Burning Pit (light, fog, obstacles, traps), one picked per run | a roster and chain skin per setting; Western/Forest/Castle settings |
| Weapons framework | Found weapons + 5 movesets (`WeaponMoveset`), throwing, data in `weapons.json` | guns/ranged class (the bow was removed on purpose, 2026-11-20) |
| Enemy roster (small/medium/large × melee/missile + boss) | Goblin warrior & archer, skeleton hoplite, berserker, Arcadian beastman, gorgon, cyclops, troll, minotaur (charger) | Large missile (boulder hurler: Large units already throw items), a boss per setting |
| Shared rigs, retargeting | `CharacterModel` merges KayKit Rig_Medium clips onto any proportions; `AnimRetarget` for imported packs | none for now |
| Ragdolls, props on bones | `PhysicalBoneSimulator3D` ragdolls, weapon on `handslot.r` | spring bones (ears, hats): later |
| Player character | Picked god element, dwarf body | Cowboy Elemental model: user's art, wait for it |

## Phases

1. **Column swing (done in this step).** A `LedgeAnchor` with `swing = true` is a ring on a column: hold grab on it and the chain swings you around the column; let go to fling off along the swing. The Frozen Ruins' six inner columns and four new Colosseum columns carry rings.
2. **Roster per setting (done).** Move the unit ids from `EndlessArena` constants into each `SETTINGS` entry (small/medium/large, melee/missile), so a setting swaps its roster. Colosseum keeps today's roster.
3. **Medium tie-up (done).** A medium unit hooked and swung around twice is bound (stunned) for a few seconds.
4. **Chain skin per setting (done: colour and glow; link shapes wait for models).** `SETTINGS.chain` picks the link color/shape (chain, lasso, vine, hooked chain).
5. **Bosses (done).** A boss joins every `BOSS_EVERY` (5) waves, named by the setting's roster: barbarian warlord, frost giant, magma golem, minigun demon, wendigo, stone giant.
6. **New settings (done, grey-box).** Western Town (street of buildings with roof rings, hitching posts), Fantasy Forest (14 trees to swing round), Medieval Castle (ramparts with rings, keep pillars), each with roster, boss, chain colour and traps. Swap in models as they arrive.
7. **Guns (done).** `WeaponMoveset.Ranged`: revolver and rifle (your own models) lie in the arena like other weapons; light fires at the crosshair, heavy fans five shots. Tuning: `gun_bullet_speed`, `gun_spread_damage`.

## Open questions for the user

- Do the themed settings (Western, Forest, Castle) still fit this game's purpose as Pantheon Valley's testbed?
- Guns: bring back a ranged class, or keep weapons melee + thrown?
- Cowboy Elemental: replace the dwarf body, or a second body to pick?

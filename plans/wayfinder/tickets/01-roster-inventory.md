# Roster inventory
Type: wayfinder:task (AFK) · Status: closed · Assignee: Salten99 · Blocked by: —

## Question

What gods, weapons, spells and enemy types exist today, and how finished is each one? Cover model, animations, effects, tuning and tests. Produce a table the user can choose from in "Pick the demo roster".

## Resolution

Gathered from reading the files, not from a Play run (2026-11-24).

**Gods: 4 can be picked in Play; 11 are set aside in SHELVED_GODS.** None has its own player model: the player uses the race's model, and each god has only a shrine. All four have effects, values in the JSON and tests.

| God | Element | Signature / Movement / Ultimate |
|---|---|---|
| Lord of the Forge | Fire | Magma Ball / Fire Lance / Orbital Beam |
| Warden of Winter | Ice | Ring of Ice / Ice Slide / Ice Snake |
| Storm Caller | Lightning | Thunder Crash / Lightning Beam / Kaminari |
| Lord of Beasts | Stone | Stone Special / Stone Slab / Crushing Pillars |

**Races: 16 can be picked; 4 are set aside (owl, elephant, dragon, fennec).**
- Picked: Dwarf, Elf, Human, Gnoll, Birdman, Orc, Gnome, Frogfolk, Centaur, Minotaur, Treekin, Angels, Demon, Ratfolk, Snow Macaque, Catfolk.
- Each has an active ability with values in the JSON.
- The tests cover only some of them.
- Ratfolk, Snow Macaque and Catfolk have placeholder active names ("<Race> Active").
- Race models weren't checked one by one.

**Weapons.** All have their own moveset, values and tests.

| Weapon | Type | Model | How you get it |
|---|---|---|---|
| Fists | Fists | none | starting weapon |
| Warhammer | Heavy | own | pickup |
| Sword and Shield | Blade | own | pickup |
| Twin Khopesh | Twin | generated only | pickup |
| Polearm (naginata) | Polearm | own | pickup |
| Revolver | Ranged | own | pickup |
| Rifle | Ranged | own (gnome rifle) | pickup |

**Enemies in the Play pool.** They share one set of KayKit animations. The data files hold about 211 more units that Play doesn't use.

| Enemy | Role | Model |
|---|---|---|
| horde_skeleton_warrior | basic | own |
| horde_goblin_warrior | basic (alt) | own |
| horde_goblin_archer | shooter | own |
| barb_berserker | tough | own |
| monster_cyclops | large | own |
| horde_troll | large (alt) | own |
| barb_warlord | boss | generated |
| horde_minigun_demon | boss | own |
| human_hired_ogre | boss | **missing: shows as a capsule** |

**Half-built**
- human_hired_ogre has no model.
- Most effects are placeholder meshes (vfx.gd).
- A "darter" in the endless_arena Play pool hasn't been traced to a unit.
- ice_snake.blend has uncommitted changes.

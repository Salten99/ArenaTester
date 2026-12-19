# Plan: bring the arena work back into Pantheon Valley

Status: draft, waiting for your approval. Nothing has changed in either game yet.

## What the comparison found (2026-12-18)
- Arena Game: ~300 commits since the copy (Pantheon Valley `ed3b96e`).
- Pantheon Valley: only 8 commits since then, but they touch the same files:
  animation picks (`character_model.gd` +147, `player.gd` +153), shrines and healing, potions/food, a dps balance number.
- The arena **deleted** valley-only code that Pantheon Valley still needs: mounts, godly gifts, homing knife,
  race actives, war chest, save system, meta, retro look, bestiary, and most of the data JSON.
  So we can never copy whole folders over: that would break the valley.

## Approach
Work in a new branch `arena-merge` in Pantheon Valley. One system per step, `tools\run_tests.bat` after each, one commit per step.

For each file: **new in the arena → copy it**. **Changed in both → take the arena version, then re-apply
Pantheon Valley's own additions** (animation pools, shrine/potion hooks, mount/gift/race calls the arena removed).

## Steps (your four choices)
1. **Combat & movement**
   - Copy new: `god_moves.gd`, `spells.gd`, `cage_hold.gd`, `breakable.gd`, `element_reactions.gd`, `fire_dragon.gd`, `witch_circle.gd`.
   - Merge: `player.gd` (biggest: +1388/-?, plus PV's animation and potion changes), `ability_runner.gd`, `chain.gd`,
     `grabber.gd`, `camera_rig.gd`, `player_input.gd`, `player_intent.gd`, `weapon_moveset.gd`, `projectile.gd`,
     `throwable.gd`, `status_effects.gd`, `player_stats.gd`, `damage_info.gd`, `health_component.gd`,
     autoloads `combat.gd`, `controls.gd`, `hit_stop.gd`.
   - `combat_tuning.gd` + `combat_tuning.tres`: add the arena's new numbers, keep PV's battle balance numbers.
   - Data: `god_abilities.json`, `weapons.json` merged entry by entry (keep PV-only entries).
   - Keep PV's mount, godly gifts, homing knife and race actives wired in.
2. **Enemies & monsters**
   - Merge `enemy.gd` (+1301, plus PV's animation picks), `crowd_director.gd`; copy `far_crowd.gd`.
   - Merge `barbarians_beasts.json`, `army_units.json` (PV keeps its full unit list; take only arena's changed/new entries).
   - Copy new monster models from `models/gen` and `models/free`; `model_registry.gd`, `beast_model.gd`, `anim_retarget.gd`.
3. **Effects & sound**
   - Copy `sfx.gd` and `game/sounds/`; merge `vfx.gd`, `element_fx.gd`, `ultimate_fx.gd`, `ui_style.gd`.
4. **Weapons & props**
   - Copy the rebuilt and Polyfork weapon/prop models and their registry entries; check licence notes come along.
5. **Tests**: bring over the arena tests for each system above into PV's `test_runner.gd`; keep all of PV's 1460 checks passing.
6. Play the valley once per step to check nothing valley-side broke; merge `arena-merge` into PV main only after you approve.

## Not included (ask if you want them)
- The arena modes themselves (endless, field battle, tutorial, museum, test arena, start menu).
- Arena HUD rework (`hud.gd` lost valley parts in the arena, so it stays PV's, with arena pieces added only if a step needs them).

## Open questions for you
- When both games changed the same number (e.g. a tuning value), which wins? Default in this plan: the arena's feel numbers, PV's balance numbers.
- Should PV's animation picks (53 clips) also come back into the Arena Game afterwards?

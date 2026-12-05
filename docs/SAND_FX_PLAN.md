# Sand effects overhaul: plan (2026-12-05)

Decided with the user:
- **Look:** grainy dust clouds (soft billowing puffs and fine grains), not rock cubes.
- **Scope:** all five sand moves and the shared Sand hit and status aura.
- **Sand Special waves travel:** a rolling wave moves out, and each enemy is hit when it arrives (a feel change, not only a look change).
- **Models:** code builds everything now. Your `models/own/fx/` files replace pieces later, using the existing hook (`ElementFx.play_own`).

## Today
| Move | Code | What you see now |
|---|---|---|
| Hits / area / aura | `element_fx.gd` STYLES "Sand": cube, spray | tan cubes sprayed out (look like rocks) |
| Sand Fists (Q) | `god_moves.gd` start_fists, `_on_hit` "Sand" | an `area` puff at the start, one `Vfx.chunk` per hit, no fist |
| Sand Special (E) | `spells.gd` `_wave` | 5 `area` puffs at once, instant hits |
| Sand Demon (R) | `spells.gd` `_demon_ride` / `_update_demon` | two see-through cylinders spinning, a box head, a beam for the bite |
| Double jump | `god_moves.gd` ~line 88 | 8 chunks falling |
| Quicksand (dash) | `god_moves.gd` + `Hazard.spawn` | the generic Hazard disc in the sand color |

## Building blocks (step 1: everything else uses these)
1. **A soft dust piece.** Add a `"puff"` shape to `ElementFx._mesh`: a camera-facing quad with a soft round alpha texture (a `GradientTexture2D` with a radial fill, so no image file). Particles grow over their life (`scale_amount_curve`) and fade (`color_ramp`).
2. **A Sand style of two layers.** STYLES "Sand" becomes puff + a new `"billow"` motion: slow, spreading out, a little gravity, damping. Each sand particle effect also adds a second, smaller emitter of fine grain specks (the existing `drop` shape, tiny, falling fast). This is one small branch in `_particles` for Sand, not a general layering system.
3. **`ElementFx.dust(pos, radius, dir := Vector3.ZERO)`**: one helper for a dust cloud, optionally blown in a direction. Every sand move below calls it.

Test: `tests_combat.gd`: the Sand style makes puff particles and a grain emitter; `dust()` adds nodes under the Vfx root and they free themselves.

## Per move
4. **Sand hit and Sand status aura.** These follow from step 2 by themselves. The aura becomes a thin dust haze swirling low around the legs (blinded and slowed), not cubes rising.
5. **Sand Fists (Q).**
   - Start: dust gathers into your hands (an `implode` dust burst at each hand bone, or at the chest if no hand bone).
   - While active: a small dust trail on each hand (the `aura` puff, sized 0.4, parented to the hand).
   - Each hit: a **fist of sand**. Code builds a placeholder (a rounded box, sand material, 1.5 m) that shoots in along the swing direction, stops at the enemy and bursts into `dust()` blown the way of the knockback. Your `models/own/fx/sand_fist.tscn` replaces it.
   - Tuning: `sand_fist_size`.
6. **Sand Special (E): a travelling wave.**
   - Each of the 3 waves becomes a moving front: an arc of dust puffs at distance `d` that grows by `sand_wave_speed` m/s until `range_m`.
   - An enemy is hit once per wave, when the front passes its distance (and it is in the 90 degree arc). This removes the `shortcut:` comment in `_wave`.
   - Look: a low dune wall of puffs along the arc, grains thrown up at its crest, a ground scar left behind that fades (reuse `Vfx.blood_stains`'s decal approach with a sand color, if it fits; otherwise skip it).
   - Tuning: `sand_wave_speed` (start 14 m/s), `sand_wave_height`.
   - Test (`tests_spells.gd`): a close enemy is hit before a far one; nobody is hit twice by one wave.
7. **Sand Demon (R).**
   - Tornado: replace the two cylinders with a particle funnel: dust puffs orbiting upward on a cone (wide at the top, `radius_m`), plus a dense dark band at the base kicking up grains, plus a faint cylinder shell kept only as a backing so it reads from far away.
   - Flung enemies: a dust burst under each one on every tick.
   - Crocodile head: still code-built for now, but shaped: a long box snout, a lower jaw that opens and snaps shut on a bite (rotate the jaw), sand material, dust trailing from it. On a bite it lunges to the target and back instead of a beam, with a `dust()` burst on the target. Your `models/own/fx/sand_crocodile.tscn` replaces it (the jaw opens if it has a node called `Jaw`).
   - End: the tornado collapses into a big `dust()` ring.
   - Tuning: `sand_demon_bite_lunge` (seconds for the lunge).
8. **Double jump.** A downward blast: a flattened dust ring spreading out on the ground under you, a column of dust pushing up behind you for 0.3 s, grains falling.
9. **Quicksand (dash).**
   - A sunken swirl: a ground disc with a spiral shader (one small `.gdshader`: sand colors and a spiral that turns over time), replacing the generic Hazard disc for Sand only.
   - Grains slide in toward the middle (an `implode` grain emitter at the edge), and slow dust rises from the middle.
   - Enemies caught sink a little (a visual offset of their model, back to normal when they leave).
   - Your `models/own/fx/sand_quicksand.tscn` replaces the disc.

## Order and commits (one commit per step, tests passing)
1 building blocks → 4 hits and aura → 6 wave (the feel change; check it in game first) → 7 Demon → 5 Fists → 8 double jump → 9 Quicksand.

## Cost
Puffs are see-through and overlap, which costs more than cubes. Each emitter stays at most 24 particles, and `HITS_PER_FRAME` already caps bursts. Check it in a big horde in the Test arena after step 4.

## Not in this plan
Sound, screen effects (a dust tint on the camera), and changes to damage numbers. Ask if you want any of them.

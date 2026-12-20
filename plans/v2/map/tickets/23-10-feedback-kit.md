# Feedback kit: hit-stop, squash, shake and jolt
Type: grilling
Branch: 23 Visual effects
Status: closed
Blocked by: none
Needs from other branches: none
Informs: 08-07 Hit-stop: keep, change or drop (the feedback kit can be decided before the hit-stop keep/change/drop)
Sources: old ticket 24 (feedback kit, open; branches 23 and 8); Small Magic brief (separate shake and jolt channels); `docs/COMBAT_FEEL_PLAN.md` (GodsGame, draft 2026-11-18, reels)

## Question
Which feedback effects does every hit, spell and kill use, and what does each one do? Keep as built: each effect as the code has it today. . Decide per effect: hit-stop (how long), squash and stretch (how much), screen shake and jolt (two separate channels, as the Small Magic brief says), and the knockback amount. Choose which to build in 2.0.

## Facts it rests on
- Separate shake and jolt channels: Small Magic brief (`plans/small-magic-overhaul/01-brief.md`).
- Combat feel plan from four reference reels (46 user mentions): mostly FIXED (lane L section 1.3).

## Resolution
Closed 2026-12-20 (D185). "Keep the built three". Feedback kit kept as built: hit-stop (light 0.055 s, heavy 0.12 s), one camera shake channel (hits, explosions, player hit), knockback (light 5.5, heavy 14.5, explosion 7), all in combat_tuning.tres and tuned after playing. No separate jolt channel and no squash and stretch in 2.0 (not chosen).

# Council report: block structures and crowd combat

Date: 2026-12-23. Scope: branch `claude/modular-pillar` (`35ad08d` to `9a693de`) and the systems it touches. Five seats, each a separate read-only agent: combat, engine, levels and art, bug hunter, producer. Every claim below marked "tested" was reproduced in the running game afterwards.

## Verdict
Four seats: merge after fixes. Producer: merge after the decisions are recorded. Nothing found crashes or loses data. Structures are only in Test; the combat changes reach every mode.

## Findings
| # | Finding | Proof | Fix |
|---|---|---|---|
| 1 | A thrown enemy's pile-up still hits everyone 4 to 5 times (weapon swings are fixed) | tested: 30 foes, 4-5 hits each | hurled bodies share one list of who was hit, like `_swing_hit` |
| 2 | A thrown body sets every third enemy it hits on fire, and fires on-hit gifts: `hit_targets` runs `_after_weapon_hit` and the gift events for knock-ons | tested: 3 of 30 burning | skip both when `knock_on` |
| 3 | Element reactions (Shatter, Ignite...) draw blood on neighbours you didn't hit | tested: Shatter, 2 of 2 neighbours | `knock_on` on `ElementReactions._hit` |
| 4 | The bridge stairs can't be walked up: risers 0.40-0.58 m, no step-up code | tested: stopped at the first step | one course per step |
| 5 | Kit models are found by exact size: 150 names, 141 of them stone | counted | one model per row of the picture, scaled in code |
| 6 | An enemy bumped by a body, then killed by a soldier, leaves no blood pool | tested | set `_knocked_on` on every hit but STATUS |
| 7 | 45-80 ms frame when a heavy lands in a packed crowd: every effect is made new at once | measured | pool and cap them (D437, D468, already decided) |
| 8 | Decisions of 2026-12-23 are not in the ledger | checked | add them |
| 9 | "hitting one leaves the others alone" checks a building nothing was aimed near | read | hit the gate |
| 10 | A stone that falls off the map is never reused | tested | take it back below the map |
| 11 | Tops and bottoms of stones stretch the picture | read, seen in stills | a patch at the right scale |

Timed: with the pool full, 36 drops take 3-7 ms; switching 36 of the hall's 1,085 shapes off takes 4.8 ms. Fine inside the measured 26 ms worst case; revisit before big battles.

All eleven were fixed the same day. The stairs also needed a small step-up for the player (block structures only; enemies still cannot climb them). The first big swing into 100 enemies went from about 47 to 26 ms, the worst frame from about 75 to 50 ms.

## Rejected
- "Bodies on the chain and off it were swapped by mistake": intended.
- "Trees, house, tower and the rest are scope drift": the user asked for them.
- "A pile-up body bursts on a wall with blood": only hurled bodies burst, and those are thrown by you.

## Open for the user
Should soldiers and enemies hitting each other still bleed? Today they do.

## Not built yet from the plan
Bench scene, sketch tool, Blender import, one shared budget for all loose pieces, holds/dust/chips in `materials.json`.

# Warm up every effect while the arena loads
Type: task
Branch: 23 Visual effects
Status: closed
Blocked by: 23-07 Pools for effects, labels, sounds and enemy bodies
Needs from other branches: none
Sources: old ticket 40 (effect warm-up, open, blocked by 27); lane H section 6; plans/small-magic-overhaul/PLAN.md

## Question
The first time a spell, hit or death effect plays, Godot may still prepare its shader and resources, so the first fireball can stall. Which effects to warm, and how: play each once off-screen during loading, then return it to its pool. Proof: a test or bench run in which the first cast of each spell is no slower than the second. The old ticket says the Play arena already builds roster types while loading; this is unchecked.

## Facts it rests on
- Warm-up does not exist today (lane H section 7).
- The "Play arena already builds each roster type while it loads" claim (old ticket 40): unchecked (lane H section 6).

## Resolution
Closed 2026-12-21 (D439), PROVISIONAL: revisit once its prototype or recording exists (D187). "Take all seven". Every effect is played once off-screen while the arena loads, so the first one does not stall.

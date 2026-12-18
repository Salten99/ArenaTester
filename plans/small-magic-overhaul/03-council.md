# Council report: the Small Magic overhaul

Stage 3 of deep-plan, 2026-12-18. Five seats reviewed [01-brief.md](01-brief.md) and [02-map.md](02-map.md) in parallel:
1. Godot/Jolt physics engineer
2. Action-game feel designer
3. Real-time VFX and technical artist
4. Game audio designer
5. Scope skeptic (an indie producer)

## Consensus (raised independently by two or more seats)

1. **The pace can't be one global `Engine.time_scale`.** (Feel, physics, audio)
   - `HitStop` sets `Engine.time_scale` today, and the camera rig's follow, shake and kick decay all use the scaled delta. At 5% pace the camera would turn at 5%, which breaks "rooted, camera free".
   - Slowing the physics step also lets slowed pieces drop under Jolt's sleep threshold and hang in mid-air.
   - Sounds don't follow `time_scale` at all, so a slowed world gets real-time thuds.
   - **Fix:** a world clock with `world_delta` and `real_delta`. The camera, aim input, UI and the player's own cut sounds read real time; everything else reads world time. Debris is slowed by scaling its velocity, gravity and damping, not the physics step. A test proves the camera turns at pace 0.
2. **One master budget, enforced in one place.** (VFX, physics, audio, skeptic)
   - Today there are separate caps (`Vfx.CHUNKS_MAX` 80, `ElementFx` 14 hits a frame, `Sfx` 6 a frame), and `Breakable` pieces are uncapped.
   - The overhaul adds pieces, rubble, cut halves, a particle pool and destruction sounds.
   - These must come from one budget, or they fight under a 40-enemy crowd.
3. **The bench has to be the worst case**, with everything on at once: all pieces released, 8 enemies ragdolling, a dig, a particle burst, the screen pass and grade, a Cleave, and the sound voice count. A static collapse proves nothing. (VFX, feel, physics, audio)
4. **A feedback ceiling and a comfort toggle are in scope, not fog.** Shake, jolt, FOV kick, hit-stop, the boom stop, flashes and Cleave's colour beats need a hard ceiling in tuning, plus toggles for flashes and shake. (Feel, skeptic)
5. **Don't split skinned enemies with a clip shader.** Use ragdoll halves or a fast fade. A live skinned cut across 8–40 enemies is too costly. (VFX, skeptic)
6. **The height grid hitches if edited during play.** Jolt rebuilds the whole heightfield (121×121 floats) on every assign. Batch the edits, rebuild at most once a frame, never per tick. Re-check structure support after a dig, because a crater under a frozen wall leaves it floating. (Physics, skeptic)
7. **Try the existing grade first.** `gladiator_arena.tscn` already has glow and a tonemapper. Push the WorldEnvironment (sun, fog, glow, tonemap, colour adjustments) before writing a second grade pass. (VFX, skeptic)

## Dissents

| # | Question | One side | Other side | Recommendation |
|---|---|---|---|---|
| D1 | **How big is the overhaul?** | Skeptic: cut sand craters, fire, audio buses, movement, three of the four gods, the rebuild and destruction scoring. Ship a small version. | The rest plan the full scope and only ask for budgets. | **Phase it.** Phase 1 is what you love: pace, feedback kit, one breakable section, Cleave, Lord of the Forge's spells, the grade. Phase 2 (sand floor, fire, the other three gods, full audio) goes ahead only if the bench and Phase 1's playtests pass. |
| D2 | **Support graph, or baked collapse?** | Skeptic: pre-made break states and a few real debris bodies give most of the look for less. | Physics engineer: the graph is right if it runs on events, not every tick, and releases pieces through a queue. | **Keep the graph**, event-driven, releasing 10–20 pieces a tick. Prove it on one section first. |
| D3 | **Cleave v1** | Skeptic: a slowed hold and line damage only; no freeze, no clip-plane split. | Feel: keep the freeze, drop the 0.43 s ring (useless in a horde). VFX: keep the split, capped at about 6 live halves; the rest shrink and fade. | **Keep the freeze and the split** (they are what you loved), cap split halves at 6, drop the ring from v1. |
| D4 | **Audio** | Skeptic: no bus work beyond today's `Sfx`. | Audio: the buses are cheap, but per-piece sounds must never happen; use one aggregated rubble emitter per structure, keyed on impact energy. | **Buses in Phase 1** (they're small), with the emitter rule. Loops and distance delay wait for Phase 2. |

## Ranked risks (merged) with mitigations

1. **Scope outgrows a solo learner and the demo never ships.**
   - Phases, with a cut line.
   - Each ticket timeboxed to two sessions.
   - If the bench fails 60 fps at the smallest size, the overhaul shrinks, not the budget.
2. **A global time scale breaks the camera, timers, physics sleep and audio.** The world clock (consensus 1), with tests: the camera turns at pace 0, cooldowns hold, slowed pieces don't sleep in mid-air.
3. **Cleave collides with the rebuilt heavy and the horde.** Ticket 22 must decide:
   - what a tap heavy stays;
   - what happens to `heavy_move_factor` 0.35, the dodge-cancel and the lunge during aim;
   - how to cancel and what it refunds;
   - whether enemies not on the line are frozen or live during the draw;
   - who takes damage first during a freeze.
   Test with 8 enemies, not a dummy.
4. **Collapse spikes and rubble build-up.** Event-driven graph; a release queue; frozen, sleeping rubble; one rubble cap with a fade rule; Jolt's Max Bodies checked against the worst case.
5. **Debris can't hit enemies today.** Chunks use layer 0 and mask world only; breakable pieces use the ragdoll layer. Decide a **collision-layer matrix**: a DEBRIS layer whose mask is ground, enemies and structures. Heavy pieces get `contact_monitor`, and a hit counts above an impulse threshold (mass × speed).
6. **Destruction sound turns to noise and churns nodes.**
   - `Sfx.play` makes and frees a player per sound.
   - It counts a sound before checking the cap, so tests read sounds that never played.
   - It has no priority, so a rubble chip can beat the killing blow.
   Fix: pool the players, count only what plays, add priority, one emitter per structure.
7. **The feel doesn't arrive.**
   - Record a reference clip of your favourite Small Magic moment.
   - Capture before/after of every spell.
   - Test a hit on one enemy before the post pass dresses it.
8. **Readability in a sand arena.** Orange cut glow, gold, warm grade and sand dust sit close in value. Rule: the cut and the hit flash must read with 40 enemies and the grade on, checked by screenshot.
9. **Rebuild teleports pieces into bodies.** Rebuild only cells with no body inside, a few per tick of the wave gap.
10. **The three-runs gate is unchecked.** Nobody has looked at the playtest log since Council XI. Write the gate into the map and check the log before any build ticket starts.

## Per-seat notes

- **Physics engineer.** Endorses the support graph and ruling out joints. Insists on:
  - a debris layer and a hit-detection design;
  - a release queue (10–20 pieces a tick);
  - pace by scaling debris motion, not the physics step;
  - one enforced budget, and rebuild that skips occupied cells;
  - batched heightfield rebuilds (never per frame) and a re-check of support after digs.
  Wants the bench built at worst-case load before any feel work, and Jolt's Max Bodies and buffer settings checked.
- **Feel designer.** The core bug is the global time scale dragging the camera. Wants:
  - a `WorldClock` as ticket 15's first deliverable;
  - an explicit mapping from the heavy to Cleave, with tuning keys;
  - an "enemies during the draw" rule;
  - a feedback budget (max FOV kick, max flash rate, max shake sources) with a test.
  Would drop Cleave's ring and keep FOV kicks to the aim pull and the dash. Warns that a hard 0.1 s freeze copied from a single-target game can read as lag in a horde.
- **VFX technical artist.** The clip-plane split doubles draws per straddling piece, and the flat-cap trick only works on convex boxes, so timber and tile need another cap or a fade. Wants:
  - the renderer pinned as Forward+ with a CompositorEffect;
  - draw order decided (`hint_screen_texture` misses transparent objects, so particles and cut glow must come after the pass or be opaque);
  - the post pass prototyped with exactly three effects (shockwave, cut line, flash), each measured;
  - the existing tonemap and glow tried before a second grade;
  - a MultiMesh particle pool, not GPUParticles3D.
- **Audio designer.** Decide the bus list (Master, SFX, World, Player, Music, reverb send, echo send) and the ducking method (a sidechain compressor). Sorts cues into real-time (your cut, UI, the release beat) and paced (debris, enemies, ambience), with `pitch_scale` ramped on paced cues only. Expects Kenney's impacts (plates and metal) to fall short for stone and sand, so one stone set and one sand set must be sourced. Rate-limit crowd reactions to one swell a wave.
- **Skeptic.** The plan is 21 tickets and 13 scope items for a solo learner, with no cut line, no deadline and an unchecked gate. Smallest version that keeps what you love:
  1. one breakable section;
  2. charge driving glow, shake and FOV;
  3. the grade through WorldEnvironment;
  4. Cleave as a slowed hold and line slash;
  5. Lord of the Forge only.
  Cut sand, fire, buses, movement, the other gods, the rebuild, scoring and split bodies until after the demo.

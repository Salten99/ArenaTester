# PLAN: the Small Magic overhaul

The one-page entry point. Made with deep-plan on 2026-12-18.

| Step | File |
|---|---|
| Analysis | [00-analysis.md](00-analysis.md) |
| Brief | [01-brief.md](01-brief.md) |
| Map | [02-map.md](02-map.md) (tickets 15–36 in [plans/wayfinder/tickets](../../plans/wayfinder/tickets/)) |
| Council | [03-council.md](03-council.md) |
| Raw research | [research/](research/) |
| Destruction, widened to every asset and the ground | [../modular-destruction/PLAN.md](../modular-destruction/PLAN.md) |

## Destination
A ticket map to build from that brings Small Magic's best ideas into the itch.io demo's Colosseum:
- a destructible environment;
- spells that feel weighty;
- a warm look.

The ideas are written fresh in GDScript; no code or art is copied.

## Gate
- **Lifted for Cleave (user, 2026-12-18):** a first Cleave is built before the three runs: full-charged blade, twin or axe heavy, held, slows the world to 5%; mouse up/down tilts the line; release freezes the world a beat, hits enemies on the line and splits trees, rocks and props (clip shader, at most 6 live halves, stumps stay). Test arena has a ring of trees and rocks for it. Buildings (support graph) still to come.
- Grilling, research and prototype tickets can go ahead now.
- **Build work waits** until the playtest log shows **three recorded runs to death** (Council XI).
- Phase 2 waits on the ticket [Phase 2: go or stop](../../plans/wayfinder/tickets/36-phase-two-go.md).

## Scope by phase

**Phase 1: what you love**
- **World clock:** world time vs real time. The world freezes, you don't.
- **Feedback kit:** charge as one value; shake, jolt and FOV with a hard ceiling; flash and shake toggles.
- **Destruction:**
  - a support graph, event-driven, releasing 10–20 pieces a tick;
  - proven on one Colosseum section, then the inner parts and new set pieces;
  - one master budget and a debris layer that hits enemies only;
  - rubble stays for the wave and is rebuilt in the gap.
- **World verbs** that every spell calls.
- **Cleave**, the charged heavy of swords, axes and twin blades:
  - aim: the world slows to about 5%; you're rooted, the camera is free;
  - draw the line, release: the world freezes and the clip-plane split happens (at most 6 live halves);
  - the top half slides off, and the ground gets a trench (once the sand floor exists);
  - no ring;
  - enemies it kills become ragdoll halves or fade.
- **Lord of the Forge's spells** rebuilt on the verbs.
- **Looks:**
  - the warm look through WorldEnvironment first;
  - a CompositorEffect screen pass with shockwave, cut line and flash;
  - a MultiMesh particle pool.
- **Audio:** named buses and ducking; an `Sfx` fix (pooled, priority, honest counts); real-time vs paced cues; one rubble emitter per structure.
- **Movement feel bits:** jump buffer, short hop, dash FOV kick, carry speed.

**Phase 2, if the bench and the playtests pass**
- Diggable sand (real craters and trenches).
- Fire in the arena.
- Warden of Winter's, Storm Caller's and Lord of Beasts' spells.
- Audio loops and distance delay.

**Out:** time rewind, Small Magic's duels and boss, physics joints, code-made sound, outer stands breaking, live splitting of skinned enemies.

## Key decisions
| Area | Decision |
|---|---|
| How things break | Support graph (not joints, not a baked collapse), proven on one section |
| Cleave | Blade charged heavy; freeze + split, no ring |
| Enemies | Debris hurts only them; cut ones become ragdoll halves |
| Time | World clock; your actions and UI are real-time, the world is paced (sound too) |
| Performance | 60 fps at 1080p on your PC, worst-case bench, one master budget; if it fails, the overhaul shrinks |
| Absorbed tickets | "Redesign the gods' magic" and "Effects look and feel" (both closed with pointers) |

## Top risks and mitigations
1. **Scope swallows the demo.** Two phases, the go-or-stop gate, each ticket timeboxed to two sessions.
2. **A global time scale breaks the camera, timers, physics and audio.** The world clock with tests (the camera turns at pace 0; slowed pieces don't hang).
3. **Cleave fights the current heavy and the horde.** Ticket 22 settles the tap heavy, cancel, the move factor, enemies during the draw, and the freeze length; it's playtested with 8 enemies against a reference clip.
4. **Collapse spikes and rubble build-up.** A release queue, sleeping rubble, one master budget, Jolt's Max Bodies checked.
5. **Debris can't touch enemies today.** A collision-layer matrix with a DEBRIS layer and impulse-based hits.
6. **Destruction sound turns to noise.** Pooled `Sfx` with priority and one emitter per structure.
7. **The feel doesn't arrive.** A reference clip, before/after captures, the hit tested on one enemy before dressing it.
8. **Readability on sand.** The cut glow and hit flash must read with 40 enemies and the grade on.

## Frontier: what to resolve next, in order
1. [One pace for the world: time control](../../plans/wayfinder/tickets/15-pace-time-control.md) (prototype)
2. [The feedback kit: charge, shake, jolt, FOV](../../plans/wayfinder/tickets/24-feedback-kit.md) (grilling)
3. [The warm grade and arena lighting](../../plans/wayfinder/tickets/26-warm-grade.md) (prototype)
4. [Audio buses and sound cues](../../plans/wayfinder/tickets/30-audio-buses-cues.md) (grilling)
5. [The destruction bench: a measured budget](../../plans/wayfinder/tickets/17-destruction-bench.md) (task)
6. [How a structure is described](../../plans/wayfinder/tickets/18-structure-format.md) (grilling)
7. [The full-screen spell pass](../../plans/wayfinder/tickets/25-spell-post-pass.md) (prototype)

Resolved so far: [Godot and Jolt facts for mass destruction](../../plans/wayfinder/tickets/16-jolt-destruction-facts.md).

**Take next:** One pace for the world: time control, with wayfinder's *Work through the map* mode, one ticket per session. It's a prototype, which the gate allows now. It unblocks Cleave and is where the council saw the biggest risk.

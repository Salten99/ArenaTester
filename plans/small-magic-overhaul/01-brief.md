# Brief: the Small Magic overhaul

Stage 1 of deep-plan, settled with the user on 2026-12-18. Background: [00-analysis.md](00-analysis.md).

## Destination
A **ticket map to build from**: decision tickets in order, each sized for one session, plus a council review and a one-page [PLAN.md](PLAN.md). Planning only, no code.

## Why
- The user loves three things about Small Magic: its **destructible environment**, how its **spells feel**, and how they **look**.
- The Arena Game's spells already "look weak, feel weak" (the "Redesign the gods' magic" ticket), and nothing in the arena can break.
- This overhaul brings Small Magic's ideas into the arena, written fresh in GDScript and Godot shaders. **No code or art is copied.**

## How success is measured
- Logged playtest runs in which the user says the spells and destruction feel great.
- The 60 fps budget holds in a bench scene.
- Every test passes.

## Where it sits
- **Part of the itch.io demo.** The demo ships with the destructible Colosseum and the new spell feel. The map lives in the demo's tracker (`plans/wayfinder/`) as a branch of the demo map.
- **It takes over** two open demo-map tickets, "Redesign the gods' magic" and "Effects look and feel". Their questions become tickets here, and the old tickets close with a pointer here.
- **Timing (Council XI):** plan now; **build only after the three recorded runs to death**, so the runs show what to fix first.

## Scope: in
1. **Destructible structures**
   - The Colosseum's inner parts break: podium wall, pillars, gates, props.
   - A few new built structures stand in the pit (for example a shrine, a watchtower, barricades).
   - Outer stands stay solid.
2. **How things break: a support graph.** Pieces stay frozen and are linked by what rests on what. A hit knocks pieces loose, and anything no longer connected to the ground falls as real Jolt physics. No physics joints.
3. **World verbs** every spell calls: blast, fling, heave, hang, cleave, orbit (black hole), twist (tornado).
4. **Persistence:** rubble stays for the wave. Structures rebuild during the wave gap, and small rubble fades.
5. **Debris hurts enemies only:** big pieces damage, knock down and ragdoll them, and pass harmlessly by the player.
6. **Spell feel**
   - A pace system: the world's speed is the product of every source, and the world can freeze while the player doesn't.
   - Charge as one value driving glow, circle, light, sound and damage.
   - Phased casting (aim, draw, strike).
   - Separate shake and jolt channels, plus FOV kicks.
7. **Cleave is the charged heavy of blade weapons** (sword, axe, twin blades):
   - hold heavy and the world slows to about 5%;
   - you're rooted but the camera is free while you draw the line;
   - let go, the world freezes, and everything the line crossed comes apart.
8. **Looks**
   - A full-screen spell pass: shockwave, cut line, flash, vignette.
   - A warm grade: sun, haze, bloom, tone curve.
   - Each god's magic keeps its element colour; Cleave uses gold and indigo.
   - Particle pools with a soft cap.
9. **Ground:** the Colosseum sand becomes a height grid with collision. Blasts leave craters, Cleave leaves trenches, sand and turf fly up, and it smooths back between waves.
10. **Fire spreading grid:** stays in scope. Where it applies in a sand arena (timber pieces, props, the stands' awnings?) is for the map.
11. **Audio**
   - Layered samples with reverb and echo buses.
   - Distance delay and muffling.
   - Cues that carry a spell's charge and size.
   - Loops for fire, wind and the crowd.
12. **Movement feel bits only:** jump buffer, short hop when jump is released early, dash FOV kick and carry-on speed. Speeds and distances stay as they are.
13. **Each of the 4 gods' spells** (Lord of the Forge, Warden of Winter, Storm Caller, Lord of Beasts) is reworked on top of these systems (from "Redesign the gods' magic").

## Scope: out
- Time rewind (the Time spell's world snapshots).
- Small Magic's online duels and its boss.
- Physics joints between pieces.
- Sound made in code (synthesis).
- Retuning movement speeds and distances.
- Outer stands breaking.
- Copying Small Magic's code, art or names.

## Constraints
- Godot 4.7, Jolt physics, GDScript.
- Project rules: tests after every change and one per new system; feel numbers in `combat_tuning.tres`; game data in `game/data/*.json`; commit each step; the Ponytail coding style.
- **Performance:** 60 fps at 1080p on the user's PC during a full collapse with 8 enemies on the field, measured in a bench scene. Caps are tuned to hold it.
- The arena is a 60 m × 1.25 Colosseum, so Small Magic's distances (95 m reach, 190 m ring) must scale down.

## Decisions made (this stage)
| Question | Answer |
|---|---|
| Freeze (Council XI) | Plan now, build after three recorded runs |
| Relation to the demo | Part of the demo |
| Scope | Structures, spell feel + Cleave, looks, ground + audio + movement |
| Output | Ticket map |
| How things break | Support graph |
| What breaks | Inner parts + new set pieces |
| Cleave owner | Blade weapons' charged heavy (sword, axe, twin blades) |
| Overlapping tickets | Absorb both |
| Player during the slow | Rooted, camera free |
| Persistence | Rubble stays, rebuilt between waves |
| Debris damage | Enemies only |
| Look | Warm grade, element colours |
| Performance | 60 fps on the user's PC, measured |
| Ground | Real craters and trenches |
| Audio | Layered samples + buses |
| Movement | Feel bits only |
| Success | Playtest runs + fps + tests |
| Out | Time rewind, duels and boss |

## Open worries (the user's)
1. **Performance:** too many pieces, particles and enemies at once.
2. **The feel doesn't match:** the systems get built but the feel doesn't arrive.
3. **Breaking current combat:** time control, new verbs or the post pass break what already works (hit-stop, the chain, the camera, the tests).

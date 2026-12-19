# Council report: the modular destruction plan

Date: 2026-12-19. Question: is [PLAN.md](PLAN.md) sound, complete and buildable as the destruction foundation for the Arena Game 2.0 plan?

**How this ran:** the five advisors and five reviewers were run as sequential passes in one session, not as parallel sub-agents. The advisors are therefore less independent than the skill intends. Each advisor was written before the next was started, from the same framed question.

**Fixed, not reopened:** the end goal (whole maps built from modular pieces, terrain destructible like Small Magic); 0.5 m blocks showing bricks on a 0.25 m grid; the sketch tool; the map tool.

**Checked against code before the council:**
- `breakable.gd` and `cleave.gd` put broken pieces on `RAGDOLL_LAYER` with mask `0b001` (ground only). Pieces cannot hit enemies today.
- `field_battle.gd` builds a 1 m `HeightMapShape3D` from `height(x, z)`.
- `valley_terrain.gd` `height()` is an instance method. It reads per-run flats and lakes, so it is not a pure formula.
- `valley_world.gd` already splits the ground into tiles with `ConcavePolygonShape3D` collision. The plan says it is one big mesh. That is wrong.
- `PLANT_CHUNK` is 250 m. That is the plant chunk, not the ground chunk.

## Framed question

Read [PLAN.md](PLAN.md). Judge it for soundness, completeness and buildability as the destruction base for the 2.0 plan. Push on: the support graph against Jolt; the performance budget with 400-soldier field battles; the scope of the sketch tool and map tool; the valley terrain as formula plus stored edits; the Blender kit pipeline; ordering and dependencies; testability; what is missing.

Fixed: the end goal, the 0.5 m blocks on a 0.25 m grid, the sketch tool, the map tool. Where an advisor recommends a gameplay choice, list it as an open question with that suggestion.

## The advisors (sequential passes)

### 1. The Contrarian
The plan is a foundation for a whole-map system, and it has no proof yet. Three claims carry everything: that a support graph on a few hundred pieces stays under a millisecond, that one `StaticBody3D` with one box per piece is "the cheapest Jolt has", and that the valley can be "formula plus edits". The first two are untested. The third is false. `ValleyTerrain.height()` reads per-run flats and lakes, so a dig stored as edits only works if the generated flats and lakes are deterministic and saved with the run. Otherwise the same seed gives different ground on reload. The map tool is bigger than everything in steps 1–8 together, and it is in the same plan with no cut line. If the 2.0 plan takes all of it, the first shippable version is far away. POSITION: Prove the valley determinism and the bench before writing any kit or tool.

### 2. The First Principles Thinker
The question is not "how do we break buildings". It is "what does the player need to feel, and at what size?" The plan answers with pieces of 0.5 m, a grid of 0.25 m, a 32 m tile, a 1 m field grid, a 0.5 m pit grid, and a 0.5 m valley grid. These are five size decisions with no shared reason. One size system would cut the work. The valley grid is the sharpest case: a 0.5 m grid over 8 km² is a storage problem the player never sees. Ask what a dig in the valley must do: change the ground under the player's feet, or only look right? If only look right, a coarser grid and a cosmetic shader may be enough. POSITION: Pick one grid size per scale of play, and justify each against what the player sees.

### 3. The Expansionist
The plan sees destruction as a feature. It could be the core of the 2.0 identity: every map is a fort the player can take apart, and the map tool makes content faster for you. The upside is that one system serves the arena, field battles and the valley, so the 2.0 plan gets three modes from one investment. The plan under-sells this. It hides the payoff in the last step (map tool, step 9) and does not say how the valley benefits. Make the 2.0 plan's pitch: one destruction system, three modes, one map tool. POSITION: The plan under-sells its reach; state the payoff for each mode in the 2.0 section.

### 4. The Outsider
Reading only the user's words: "whole maps built from modular pieces, so the environment and terrain break and dig." I do not know what a support graph, a MultiMesh or a HeightMapShape3D is. The plan says "a crater with a raised lip" and "a clip shader", and it does not say what the player will see first. The first thing I would ask: when can I play this, and what do I see? The plan does not answer that. Step 3 is a pillar in a test room, which is fine for a builder but not for a playtester. POSITION: Name the first playable moment in plain words, and put it before the kit, not after.

### 5. The Executor
Monday morning: the first step is the bench (step 1). That is good. But the bench needs the destruction cap code to measure, and the caps are in step 2. The plan lists step 2 as "one place that counts everything", and that code does not exist. So step 1 cannot run as written. Step 6 needs the user to model a kit. Step 7 and step 8 are blocked on it. The user's modelling time is the real critical path, and the plan puts no date or size on it. A "first kit" of four pieces types, modelled once, would unblock steps 6 and 7 without the full set. POSITION: Start with a stub budget and a four-piece kit; they unblock everything else.

## Peer review (sequential)

Each review below is from the same model in a separate pass, after all five advisors were written. The reviews are anonymised as A–E in the order written; the mapping is in the transcript note at the end.

- **Strongest:** the Contrarian (catches the valley determinism problem, which is the only hard factual error). **Biggest blind spot:** the Expansionist (argues for scope without a time box). **Missed by all:** navigation (enemy pathing after a dig or rubble), save state (destroyed pieces across reloads), and the Jolt body count for a whole map.

## Chairman's synthesis

### Where the council agrees
- The direction is right. Structures from pieces, a support graph run on events, one budget, and a shared world-verb API. No advisor argued for voxels or joints.
- The valley claim is wrong as written. It is not a pure formula, and the ground is already tiled. This is the first thing to fix.
- Scope is the main risk. The sketch tool and map tool are each large. Together with the rest they make a plan too big for one 2.0 push.
- The bench must come first, and it must run with the real caps.

### Where the council clashes
- **Grid sizes.** The First Principles Thinker wants one size system. The Contrarian and Executor want the smallest set that works. Both are right. Recommendation: keep 0.25 m for structures (fixed); for the valley, test whether a cosmetic dig is enough before any 0.5 m edit grid is built.
- **Map tool.** The Expansionist wants it in the 2.0 core. The Executor and Contrarian want it out, as its own plan after the valley works. The chairman sides with the Executor: the map tool is its own plan, gated on steps 1–8.
- **Payoff framing.** The Expansionist's pitch is useful for the 2.0 plan. The Outsider wants the first playable moment named. Both fit in the 2.0 section.

### Blind spots the council caught
- **Valley terrain is not a formula.** Per-run flats and lakes must be deterministic and saved with the run, or edits land on the wrong ground.
- **The ground is already tiled.** The "biggest job" in step 11 is smaller than the plan says.
- **Navigation.** Enemies need a path after a dig or after rubble settles. The plan never mentions navigation regions or rebuilds.
- **Save state.** Destroyed pieces and craters are lost on reload unless a save format is decided. Section 9 #8 touches this but does not say how.
- **Step 1 depends on step 2.** The bench needs the caps; the caps are in step 2.
- **Risk 4 points at the wrong step.** It says step 8 for the 400-soldier test; that is step 10.
- **Feel numbers.** Hold-then-rearm times (3–4 s) are feel numbers. The repo keeps those in `game/tuning/combat_tuning.tres`, not in plans.

### The recommendation
The plan is sound in direction and not yet buildable as written. Before any kit or tool work:
1. Fix the valley claim (determinism, tiling).
2. Make the bench depend on a stub of the budget, not the full step 2.
3. Split the map tool into its own plan, gated on steps 1–8.
4. Add navigation and save state to the plan and to the open questions.
5. Put a size and time box on the kit (four pieces) and on the sketch tool (walls and openings first).

### The one thing to do first
Test whether the valley's ground is deterministic from a seed, by regenerating one area twice and comparing heights. If it is not, the valley edit design changes.

## Open questions raised by the council (for the user; not decided here)

| # | Question | Council suggestion |
|---|---|---|
| A | Does a valley dig change the ground under the player's feet, or only look right? | Start cosmetic for the valley; real collision only in the arena and field battles |
| B | Is the map tool its own plan, after steps 1–8? | Yes, its own plan. **User (2026-12-19): no, it stays part of the plan.** |
| C | Do enemies path around fresh rubble, or re-path after it settles? | Re-path after it settles, not on each piece |
| D | Are destroyed structures saved across a reload? | Not in the first version; reset with the area |
| E | Hold-then-rearm: how long (the plan says 3–4 s)? | Tuning value in `game/tuning/combat_tuning.tres`, starting at 3 s |
| F | Should the first 2.0 playable moment be the Colosseum pillar or a field battle wall? | The Colosseum pillar (smallest, already the main game) |

## Transcript note: anonymisation mapping (sequential run)
Responses were written in the order listed above; no shuffle was done because the passes were not parallel. Reviews are labelled A–E in that order. This is a limitation of running the council without sub-agents.

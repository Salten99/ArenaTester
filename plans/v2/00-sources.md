# 2.0 plan: everything already planned (Stage 0 input)

Gathered 2026-12-19. Each source gets read in Stage 0 and sorted into **fixed** (a user decision, not re-grilled),
**open** (becomes a ticket on the 2.0 map), or **stale** (overtaken by a later decision).

## Fixed user decisions found so far
- The Arena Game is the one game, Pantheon Valley 2.0; the valley is a mode; the arena's mechanics, assets and data win (docs/archive/PANTHEON_MERGE_PLAN.md, HANDOFF.md, 2026-12-18).
- Kept from the valley: Mount (X), Spyglass (Z), homing knife (V; G throws your weapon), bow/staff sidearm (C, wheel). Race actives dropped.
- Destruction end goal: whole maps built from modular pieces, environment and terrain destructible like Small Magic; 0.5 m blocks showing bricks on a 0.25 m grid; a sketch tool; a map tool that stays in this plan and in 2.0 (plans/modular-destruction/PLAN.md, 2026-12-19).
- **No script-generated assets** in the finished game, for every kind of model (people, creatures, weapons, trees, buildings, props). Today's generated models stay until each one is replaced; their removal is not a step of its own. Models from Polyfork or free online sources are allowed once their licences are checked. The user makes the modular pieces; tools only place them (commits fb17c83, a578056; user: "Yes but for now keep them. Anything pulled from [Polyfork] or free online sources is viable.").
- Gate from Council XI: no real build work on the Small Magic overhaul and no real-level conversion until the playtest log shows three recorded runs to death.

## Plans and maps in this repo (valley-mode)
| Source | What it plans | Date |
|---|---|---|
| plans/modular-destruction/PLAN.md + 01-council.md (**final for now**, d98ac82) | Modular pieces, breaking, terrain digging, sketch and map tools. Entry point: its "For the 2.0 plan" section (needs, gives, gate, milestones A-D, first playable moment). Gets its own 2.0 branch, "Destruction and modular building"; the 15 open questions in section 9 become its tickets (#10 and the map-tool half of #12 are decided) | 12-19 |
| plans/small-magic-overhaul/ (PLAN, 00-analysis, 01-brief, 02-map, 03-council, research/destruction, spells, arena_inventory) | Destruction, Cleave, spell feel, warm look; two phases | 12-18/19 |
| plans/wayfinder/MAP.md + tickets 01-42 | The itch.io demo map (destination now stale against 2.0) plus the Small Magic branch | 11-24 to 12-18 |
| plans/wayfinder/movesets/MAP.md + tickets 01-08 | God movesets: slots, input, dash, double jump, special, signature/ultimate, ride ultimates | 12-05 |
| docs/archive/PANTHEON_MERGE_PLAN.md, HANDOFF.md | The valley-as-a-mode merge; 4 open questions (fists in the valley pick, tower climb gap, animation picks, retro filter) | 12-18 |
| docs/archive/AUDIT_2026-12-19.md, docs/archive/AUDIT_2026-12-19b.md | Code audits; 19b leaves 4 gameplay questions (jump clips, the stretch fix applying to all clips, shrine wakes logged as run ends, recap numbers), each a ticket on its 2.0 branch | 12-19 |
| docs/archive/council/ (Council XI 12-11, review council 12-18, audit swarm, baseline) | Freeze-and-play verdict; bugs B1-B16; lean list; ~80 feel numbers outside combat_tuning.tres | 12-11/18 |
| plans/SAND_FX_PLAN.md | Sand effects | 12-05 |
| docs/archive/MAGIC_ANIMATIONS.md | Magic animation list | 11-20 |
| docs/level_planner.html | Level layout tool | 11-22 |
| mockups/sculta/ (review.md, style_ref/STYLE.md, polyfork/) and mockups/polyfork_catalog/ | Weapon and prop look; the user's prop and weapon picks | 12-18 |
| game/ARCHITECTURE.md, docs/CODE_MAP.md | How the code fits together | 11-27/12-12 |
| agent-harness/ (ARENA.md, cli-anything-arena skill) | A command-line harness to drive the game in tests | 12-18 |

## Work outside valley-mode
- **claude/destruction-council-5ebeb3**, 1 commit ahead (d1220ee): splits the map tool into plans/map-tool/PLAN.md. The user's later decision keeps the map tool inside the destruction plan, so the split is stale. Its map-tool questions (one editor plugin with the sketch tool or separate; navigation rebuild) still need tickets.
- **claude/festive-meitner-b5a1be**, 7 commits not in valley-mode's history: big field battles (far crowd, fights decided on paper at range, your regiments). FarCrowd is already in valley-mode, so this may be in under other hashes. Stage 0 checks.
- Side-session notes: Round 3 weapon rebuild is **blocked**: the Sculta-to-glb compiler isn't on this machine, and 9 weapons don't match their references. cli-anything-arena hand-over (import gotchas).

## Pantheon Valley repo (GodsGame), now a mode here
- DECISIONS.md (450 lines), docs/COMBAT_FEEL_PLAN.md, PERFORMANCE_PLAN.md, ART_SWAP.md, TEXTURES.md, MAGIC_EFFECTS.md, WEAPON_PROMPTS.md, RACE_REFERENCES.md, RACE_WEAPONS.md, RACE_UPGRADES_PLAN.md, EXPANSION_PROPOSAL.md, PLAYTEST.md, CREDITS.md.
- Branch arena-merge (12-18): the earlier merge the other way, kept as a reference.
- Stage 0 sorts each one: what carries into 2.0, what the arena-wins rule overrides, and what the no-generated-assets rule overrides (WEAPON_PROMPTS, for example).

## Seen but left out (other projects)
MergePiece, 3d modeler/lowpoly-asset-generator, spooky-scary-game, and gamedev-claude-handoff.md (a list of tools from reels). If the user wants any of them in 2.0, they're added here.

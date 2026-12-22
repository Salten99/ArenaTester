# 2.0 Stage 0: paper trail (Lane L)

Read-only pass, 2026-12-19. Base: ArenaGame valley-mode 8fdcb77; GodsGame arena-merge 58decbd (with uncommitted changes, see M).
Ledger rows are cited as D-numbers from `plans/v2/00-decisions-ledger.md`.

**Key:** FIXED = a user decision (points to a ledger row). OPEN = a question still to settle; it becomes a 2.0 ticket and is tagged with its branch from Part 5.1 of the plan. STALE = overtaken, with what overtook it. FACT = a checked fact, not a decision.

**Honest limits:** every source in `00-sources.md` was located and opened. Long files (GodsGame DECISIONS.md, the council transcripts, the Small Magic analysis and research folder, the GodsGame docs) were read by headings, user-tagged lines and grep. Those sections are marked "section-level". Items marked **unchecked** were not verified against code.

---

## 1. Every source in 00-sources.md, sorted

### 1.1 Plans and maps in this repo (valley-mode)

| Source | Item | State | Points to |
|---|---|---|---|
| `plans/modular-destruction/PLAN.md` | End goal: whole maps from modular pieces, destructible terrain | FIXED | D20 |
| same | 0.5 m physics block, bricks shown, 0.25 m grid | FIXED | D21 |
| same | Map tool stays in the plan (not split) | FIXED | D22 |
| same | Sketch tool | FIXED (in plan) / OPEN (its questions) | D22; open: 15 questions in section 9 (branch 18) |
| same | No generated assets (the end goal) | FIXED | D23, D24, D25 |
| same | Section 9 open questions (15; #10 and the map-tool half of #12 decided) | OPEN | Branch 18 (Destruction and modular building). Each open #1-#9, #11, #13-#15 becomes a ticket. Section 9 was not re-read line by line in this pass: **unchecked for the exact list** |
| same | Save state (2.0 save system) "to be decided" | OPEN | Branch 4 (progression, saves) |
| same | The user's modelling time is the critical path | OPEN (planning) | Branch 28 (asset production) |
| `plans/modular-destruction/01-council.md` | Council findings: valley ground not a pure formula, navigation and save state missing, split the map tool (user kept it) | Findings: the split part is STALE (D22). Navigation and save-state findings: OPEN | Branch 18, branch 4 |
| `plans/small-magic-overhaul/PLAN.md` | Gate: first Cleave lifted (12-18); build waits for three runs | FIXED for Cleave (D86); rest UNCLEAR (D85) | D85, D86 |
| same | Warm look goal | OPEN | Branch 22 (ticket 26) |
| same | Two phases; Phase 2 waits on ticket 36 | OPEN | Branch 33/36 (stop rule); ticket 36 |
| `plans/small-magic-overhaul/01-brief.md` | Scope in: destructible structures, support graph, world verbs, persistence (rubble stays for the wave), debris hurts enemies only, pace system, charge as one value, phased casting, separate shake and jolt channels, Cleave as charged heavy | OPEN | Branches 18 (structures), 8 (Cleave, charge), 23 (world verbs, effects), 22 |
| same | Scope out: time rewind, Small Magic's duels and boss, physics joints, code-made sound, breaking the outer stands | FIXED as scope, not a user decision (the brief says "ruled out by the overhaul brief") | Brief; not a D-row: the user did not record these, so **UNCLEAR for 2.0** |
| same | "Part of the itch.io demo" | STALE | D130 (demo destination overtaken by D1) |
| `plans/small-magic-overhaul/02-map.md` | Tickets 15-36 and the 40-42 extras | OPEN, see section 2 | Branches 8, 18, 19, 22, 23, 24, 31 |
| `plans/small-magic-overhaul/03-council.md` | Seven findings: Cleave collides with the rebuilt heavy, debris layer matrix (chunks on layer 0, breakables on ragdoll layer), draw order for particles, audio buses, shader-pass order | OPEN | Branches 8, 18, 23, 24 |
| `plans/small-magic-overhaul/00-analysis.md`, `research/` | Analysis of Small Magic (destruction, spells, looks, audio) | FACT (research) | Input to branches 18, 22, 23, 24. **research/ folder is empty** (0 files, checked) |
| `plans/small-magic-overhaul/PLAN.md` "Scope by phase" | Phase 1 "what you love", Phase 2 | OPEN | Branch 33 |
| `plans/wayfinder/MAP.md` + tickets 01-42 | See section 2 (old tickets) | see section 2 | see section 2 |
| `plans/wayfinder/movesets/MAP.md` + tickets 01-08 | See section 2 | see section 2 | see section 2 |
| `docs/archive/PANTHEON_MERGE_PLAN.md` | Merge steps; decided 12-18 | FIXED | D1, D2, D4, D5 |
| `HANDOFF.md` (ArenaGame) | Open questions: fists in the valley starting pick; tower climb gap 3.6 to 4.3 m; valley animation picks removed; retro filter off | OPEN (all four) | Branch 12 (fists), branch 6 (climb gap, traversal), branch 21 (animation picks), branch 3/22 (retro filter). The tower climb change has no user decision recorded (see X-gap in Part 4 below). |
| `HANDOFF.md` (ArenaGame) "Gotchas" | Godot import churn, cp1252 writes, worktrees under `.claude/worktrees/` | FACT (tooling) | Branch 30 (testing) and 33 (workflow) |
| `docs/archive/AUDIT_2026-12-19.md` | Must fix: engine error on key press; F10/F12 dead. Should fix: died-fight not logged, seeded run frame dependent, playtest overlay floods log, unused constant | Must and should fixes: OPEN as bugs (N lane). The unused constant was removed: FIXED as code | Lane N; branch 29 |
| `docs/archive/AUDIT_2026-12-19b.md` | Four gameplay questions left for the user: (6) air jump pose, (7) stretch fix applies to all clips, (8) shrine wake counts as run end in the log, (9) recap numbers counted but not shown | OPEN | Branch 6 (item 6), 21 (item 7), 2 or 5 (item 8, run ends), 5 (item 9, recap) |
| same | "The morning's fixes: still in place" | FACT (checked by the audit) | Not open |
| `docs/archive/council/` | Council XI (12-11) verdict; review council (12-18) with bugs B1-B16 and lean list; audit swarm; baseline | Verdicts: UNCLEAR as decisions (D85). Bugs: see section 3. Lean list: OPEN (branch 29) | D85; Lane N |
| `docs/archive/council/council-report-2026-12-11.html`, `council-report-2026-12-18.html` | Rendered reports | FACT (same content as transcripts; **unchecked** against transcripts) | |
| `plans/SAND_FX_PLAN.md` (ArenaGame) | Sand effects plan (12-05) | OPEN | Branch 19 (sand floor, ticket 28) |
| `MAGIC_ANIMATIONS.md` | Magic animation list (11-20) | **Not found** at the root of ArenaGame (checked with ls; the file is not in this repo). It may be in GodsGame: not checked. | Gap: report only |
| `docs/level_planner.html` | Level layout tool (11-22) | FACT (tool, see M) | Branch 16, 32 |
| `mockups/sculta/` (review.md, style_ref/STYLE.md, polyfork/) and `mockups/polyfork_catalog/` | Weapon look review (12-18), STYLE guide, Polyfork picks | Review picks: FIXED (user's picks in review.md, e.g. "keep current", "approve", "change"); open changes: OPEN (Round 3 weapon rebuild blocked by the missing compiler) | Branch 9 (weapons), 28 (assets), 32 (tools) |
| `game/ARCHITECTURE.md`, `docs/CODE_MAP.md` | How the code fits together | FACT (docs, unchecked against code). ArenaGame `game/ARCHITECTURE.md`: **not found** (checked). `docs/CODE_MAP.md` exists. | Branch 29 |
| `agent-harness/` (ARENA.md, cli-anything-arena skill) | Harness to drive the game in tests | FACT (tool, see M) | Branch 30 (testing), 32 (tools) |

### 1.2 Work outside valley-mode

| Source | Item | State | Points to |
|---|---|---|---|
| `claude/destruction-council-5ebeb3` (commit d1220ee) | Splits map tool into plans/map-tool/PLAN.md | STALE (D22 keeps it in the plan). Its map-tool questions (one editor plugin or separate; navigation rebuild) are OPEN | Branch 18 (map tool questions) |
| `claude/festive-meitner-b5a1be` (6 commits not in valley-mode by patch id, see M) | Big battle work: far crowd, paper fights, regiments, open ground | Mixed: FarCrowd is in valley-mode in a different form (7bd2f6c). Paper fights and the "your regiments" block are NOT in valley-mode (checked by grep). Open ground: partly. | OPEN (branch 15: "fights decided on paper at range") |
| Side notes: Round 3 weapon rebuild blocked; cli-anything-arena hand-over | Sculta compiler missing (Lane M: not found on this PC) | OPEN (blocked) | Branch 9, 28, 32 |

### 1.3 Pantheon Valley repo (GodsGame), now a mode

| Source | Item | State | Points to |
|---|---|---|---|
| `DECISIONS.md` (450 lines, 79 KB) | About 150 user-tagged bullets; section headings listed in M | Section-level. Rows D1-D106 cover the sections read. Remaining "(user, ...)" bullets: section-level FIXED (valley) or OVERTAKEN; the full bullet-by-bullet pass is still to do | Ledger; branches 2-22 |
| `docs/COMBAT_FEEL_PLAN.md` (draft 11-18) | Combat feel plan from four reference reels (46 user mentions) | Mostly FIXED (user's picks, D41); open items OPEN | Branch 8, 23 |
| `docs/PERFORMANCE_PLAN.md` (Council X, 11-16) | Phase 0 profile; Phase 1 readability; Phase 2 crowd split | OPEN (phase 2 needs the user's approval, not given) | Branch 31 |
| `docs/ART_SWAP.md` | How to swap in your own models | FACT (process) | Branch 28 (asset production); STALE in part under D23 |
| `docs/TEXTURES.md` (retro look) | Environment textures and retro look | OVERTAKEN in part by D35/D39 | Branch 22 |
| `docs/MAGIC_EFFECTS.md` | How to make magic effects | FACT; overtaken in part by the Small Magic plan | Branch 23 |
| `docs/RACE_REFERENCES.md` | Race reference board | FACT; race look: OPEN | Branch 12 |
| `docs/RACE_UPGRADES_PLAN.md` | Race upgrades plan (not built); 32 alternative passives and actives need names, refunds, free looks | OPEN | Branch 12 (races), 4 (meta) |
| `docs/RACE_WEAPONS.md`, `docs/WEAPON_PROMPTS.md` | Race weapon ideas and image-generation prompts | STALE by D23 (generated weapons and image prompts). Ideas: UNCLEAR | Branch 9, 28 |
| `docs/EXPANSION_PROPOSAL.md` | 10 races, 10 gods, animal forms (proposal, no user lines) | OPEN (proposal, not a decision) | Branch 12, 10 |
| `docs/PLAYTEST.md` | Playtest checklist for Milestone 1 (Short run) | STALE (Milestone 1 replaced, D75, D84). Checklist items still useful as Lane P input | Branch 34 (playtesting) |
| `docs/CLAUDE_SETUP.md` | Claude Code setup for the valley | STALE (not game design; the 2.0 CLAUDE.md rewrite, H2, replaces it) | Branch 33 |
| `docs/Pantheon Valley Code Map.html` | Code map (HTML) | FACT (unchecked) | Branch 29 |
| `CREDITS.md` | Credits and licences | OPEN (licence check per model, D25) | Branch 35 (release), 28 |
| `HANDOFF.md` (GodsGame) | Art pass handoff: rules (never touch own art; no invented names; run tests; commit each step); open items: fire explosion, Ungral's Special and Ultimate scenes, village buildings not loading own models | OPEN (the three open items) | Branches 22, 23, 28 |
| `GETTING_STARTED.md`, `README.md`, `animation_notes.json`, `art_checklist.json`, `Game_Data_Template.xlsx` | Setup notes, animation notes, art checklist, spreadsheet | FACT, not read in full (**unchecked**). The spreadsheet is the data source per DECISIONS line 100 | Branch 21, 28, 29 |
| `arena-merge` branch | Earlier merge the other way (reference) | FACT (see M) | Branch 1 (direction) |

### 1.4 Memory files

| File | Item | State | Points to |
|---|---|---|---|
| ArenaGame `memory/council-xi.md` | Council XI (12-11): is the arena the main game; freeze; sound; log runs | UNCLEAR (D85) | Branch 1, 34 |
| ArenaGame `memory/field-battle-vision.md` | Army battle played as one soldier | FIXED (D92) | Branch 15 |
| ArenaGame `memory/no-generated-assets.md` | No generated assets | FIXED (D23) | Branch 28 |
| ArenaGame `memory/ask-before-design-choices.md` | Ask before design calls | FIXED (D10, D11) | Process |
| ArenaGame `memory/grilling-multiple-choice.md` | Multiple choice with Other | FIXED (D10) | Process |
| ArenaGame `memory/split-tasks-into-sessions.md` | Parallel sessions with worktrees | FIXED (D12) | Process |
| ArenaGame `memory/MEMORY.md` | Index | FACT | |
| GodsGame memory (`council-vi`, `-vii`, `-viii`, `-ix`, `-x`) | Council verdicts on the valley (Short run, freeze, race and god cuts, performance) | Verdicts: UNCLEAR as decisions. The user's picks from VIII are FIXED (D70, D71, superseded by D72) | Branch 34 (playtesting), 12, 10 |
| GodsGame memory `studio-review-plan.md` (10-29) | Six-step plan; step 1 backup done | STALE (backup done; later steps overtaken by D75 and the merge) | Branch 33 |
| GodsGame memory `no-learn-by-doing.md` | No coding exercises | FIXED (D13) | Process |
| GodsGame memory `pivot-action-rpg.md` | 2-4 h action RPG pivot (11-18) | FIXED (D75, D76, D80) for the valley; 2.0 status UNCLEAR | Branch 3, 4 |
| GodsGame memory index `MEMORY.md` | Index | FACT | |

---

## 2. Every old ticket (demo map 01-42, moveset map 01-08)

### 2.1 Demo map (`plans/wayfinder/tickets/`)

Found: 01-36, 40, 41, 42. **Missing: 37, 38, 39.** Checked with `ls`, with `git log --all -- plans/wayfinder/tickets/37*` (and 38, 39): no commit has those files. The renumber commit `5516fa6` says the speed and feel tickets were "renumbered 40-42 (36 is Phase 2: go or stop)". No ticket 37-39 exists in any commit: the gap is unexplained and **unchecked** (the author may have skipped numbers).

| Ticket | Type | Header status | Assignee | Blocked by | State in 2.0 terms |
|---|---|---|---|---|---|
| 01 roster inventory | task | closed | Salten99 | — | STALE: a fact list from 11-24 (4 gods, 16 races, 9 Play enemies). The numbers no longer hold after the 12-18 merge (CONFIRM with Lane D). |
| 02 pick roster | grilling | closed | Salten99 | 01 | STALE in part: the demo roster (4 gods, melee only, ogre cut) is overtaken by D1 and D70/D71. The "race actives removed" part HOLDS (D4). |
| 03 clear junk | task | closed | Salten99 | — | FIXED (done). Override noted in the map ("the user asked for both") |
| 04 code map | task | closed | Salten99 | 03 | FIXED (done): `docs/CODE_MAP.md` exists. Content **unchecked** |
| 05 combat feel gaps | grilling | closed | Salten99 | — | OPEN: build order (1) move freely, (2) hit harder, (3) lunge into hits, (4) elemental hits on every weapon. Build state **unchecked**. Branch 8 (core combat) and 6 (movement). |
| 06 run loop | grilling | **open** | — | 02 (closed) | OPEN: run structure for the demo. Overtaken by the merge (modes) in part. Branch 3 (modes and flow), 4 |
| 07 itch export | research | closed | — | — | STALE: the itch.io destination is overtaken by D1. The Windows-first finding is FACT (research) and may hold for a Steam or itch release (Branch 35). |
| 08 elemental avatars | prototype | closed | Salten99 | — | OPEN: per-god body slot "comes later", skin shader per element, other three skins (ice, storm, stone) need the user's reaction. Branch 12 (races and look) and 10 (gods) |
| 09 race enemies | grilling | closed | Salten99 | — | STALE in part: orc and minotaur as enemies (demo). The enemy list for 2.0 is Branch 13. |
| 10 magic redesign | grilling | closed | — | — | STALE: taken over by the Small Magic overhaul (brief "takes over" this ticket). Questions now in 15-36 |
| 11 effects style | prototype | closed | — | — | STALE: taken over by the Small Magic overhaul ("Effects look and feel") |
| 12 animation sources | research | closed | — | — | FACT + OPEN: KayKit is thin; next is Quaternius UAL 2 (CC0, an existing retarget exists: `dev/retarget_ual.gd`, FACT) then Mixamo. Branch 21 |
| 13 player attack animations | grilling | **open** | — | 12 (closed) | OPEN. Branch 21 (characters and animation) |
| 14 enemy reaction animations | grilling | **open** | — | 12 (closed) | OPEN. Branch 21 |
| 15 pace and time control | prototype | **open** | — | — | OPEN. Small Magic brief item 6. Branch 8 or 23. Build gated (D85). |
| 16 Jolt destruction facts | research | closed | — | — | FACT (research): Jolt joints report no forces; frozen pieces use FREEZE_MODE_STATIC; debris via contact monitor. No published benchmarks (must be measured). Branch 18 |
| 17 destruction bench | task | **open** | — | 16 (closed) | OPEN. Branch 31 (performance budgets) and 18 |
| 18 structure format | grilling | **open** | — | 16 | OPEN. Branch 18 (its blocker, "How a structure is described", is itself an open ticket) |
| 19 breaking rules | grilling | **open** | — | 18 | OPEN. Branch 18 |
| 20 Colosseum breakables | prototype | **open** | — | 18 | OPEN. Branch 16 (levels) and 18 |
| 21 world verbs | grilling | **open** | — | 19 (via "What knocks a piece loose") | OPEN. Branch 18 and 23 |
| 22 cleave | prototype | **open** | — | 15 (pace) | OPEN. Branch 8 (core combat). Gate lifted for the first Cleave (D86) |
| 23 cutting enemies | grilling | **open** | — | 22 | OPEN. Branch 13 (enemies) and 8 |
| 24 feedback kit | grilling | **open** | — | — | OPEN. Branch 23 (effects) and 8 (juice) |
| 25 spell post pass | prototype | **open** | — | 16 | OPEN. Branch 22 and 23 |
| 26 warm grade | prototype | **open** | — | — | OPEN. Branch 22 (lighting, grade). Look is UNCLEAR (D35, D37) |
| 27 particle pools | grilling | **open** | — | the destruction bench (17) | OPEN. Branch 23 and 31 |
| 28 sand floor | prototype | **open** | — | 16 | OPEN. Branch 19 (nature and environment), sand plan (SAND_FX_PLAN) |
| 29 arena fire | grilling | **open** | — | 19 (via knock-loose question) | OPEN. Branch 19 and 23 |
| 30 audio buses and cues | grilling | **open** | — | — | OPEN. Branch 24 (sound effects). Council XI wants impact sound (UNCLEAR, D85); the audio designer's bus list (Master, SFX, World, Player, Music, reverb, echo) is a council finding |
| 31 movement feel | grilling | **open** | — | 24 (feedback kit) | OPEN. Branch 6 (movement and traversal). Also the valley air-jump pose (19b item 6) |
| 32 forge spells | grilling | **open** | — | the world verbs (21) and the feedback kit (24) | OPEN. Branch 10 (gods and magic). Lord of the Forge |
| 33 winter spells | grilling | **open** | — | 32 | OPEN. Branch 10 |
| 34 storm spells | grilling | **open** | — | 32 | OPEN. Branch 10 |
| 35 beasts spells | grilling | **open** | — | 32 | OPEN. Branch 10 |
| 36 phase two go | grilling | **open** | — | 17 | OPEN. Gate for Small Magic phase 2. Branch 33 (production) |
| 37, 38, 39 | — | **not present** | — | — | GAP: no file, never committed (checked). Unexplained numbering gap. Report to the user |
| 40 effect warm-up | task | **open** | — | 27 | OPEN. Branch 31 |
| 41 physics interpolation | prototype | **open** | — | — | OPEN. Branch 31 |
| 42 feel lab | grilling | **open** | — | — | OPEN. Branch 30 (testing and tools) |

Counts: 36 files in 01-36 (all 36 exist), plus 40-42 = 39 files. Closed: 01, 02, 03, 04, 05, 07, 08, 09, 10, 11, 12, 16 (12 closed). Open: 06, 13, 14, 15, 17-36 except 16, 40, 41, 42 (27 open).

Note: the map's own "Frontier" rule: open with no assignee and all blockers closed. Ticket 06 (blocked by 02, closed) and 15, 41, 42 are on the frontier now (checked by reading headers).

### 2.2 Moveset map (`plans/wayfinder/movesets/tickets/`)

All 8 files exist (01-08). All 8 are closed; all have an assignee (Salten99), and 01 has no blocker.

| Ticket | Type | State | Notes |
|---|---|---|---|
| 01 infrastructure inventory | task | FIXED (done) | Fact list: 7 of 25 moves exist, 13 reuse existing parts. Facts, checked in the ticket |
| 02 slot data model | grilling (HITL) | FIXED: user's grilling answer (five JSON rows per god, E becomes `ability_special`) | D58-D62 area. Sand: see X6 |
| 03 input plumbing | grilling (HITL) | "Claude's pick" in the ticket: double jump once per airtime, instant tap | Not counted as user decision: OPEN (confirm). Built |
| 04 dash specs | grilling (HITL) | "Claude's pick" per god (burning patches, Ice Slide, teleport, spikes, quicksand) | OPEN (confirm). Built |
| 05 double-jump specs | grilling (HITL) | "Claude's pick" per god | OPEN (confirm). Built |
| 06 special specs | grilling (HITL) | "Claude's pick" per god | OPEN (confirm). Built |
| 07 signature and ultimate adjustments | grilling (HITL) | "Claude's pick" (renames; Forge 5 dragons; Ice Q fan; Sand Q buff) | OPEN (confirm). Built |
| 08 ride ultimates | prototype (HITL) | "Claude's pick" (WASD relative to camera; speeds) | OPEN (confirm). Built |

Moveset MAP "Not yet specified": animations (Ice's double jump names none yet). OPEN. Branch 21.

---

## 3. Known bugs (for Lane N, listed here only where the sources name them)

From `docs/archive/council/audit-swarm-2026-12-18.md` (B1-B16) and its Lane B results: B2, B3, B7, B8, B11 are REFUTED in play (audit lines 70-74). B6 CONFIRMED and FIXED. B14 CONFIRMED (seen). B1 is a balance call (wave mix): OPEN, needs the user (audit line 21). B5, B6, B9 change player feel: OPEN, need the user (audit line 21, with B6 now fixed). B4, B10, B12, B13, B15, B16: UNVERIFIED (in the 12-18 audit). From `docs/archive/AUDIT_2026-12-19b.md`: items 6-9 OPEN (see section 1.1). From the 19 audit: items 1-4 OPEN as bugs, 5 FIXED.

---

## 4. Contradictions between sources (each with both sides)

| # | Contradiction | Side A (source) | Side B (source) | Resolved? |
|---|---|---|---|---|
| X1 | Backup push | Plan Part 2 H1: "Done: `valley-mode` is on GitHub (`origin/valley-mode`)" (`plans/v2/00-plan-for-the-plan.md`) | `git rev-parse origin/valley-mode` gives 0ec2280; local valley-mode is 8fdcb77 (one commit, the approval, not pushed) | Not resolved. The user should push 8fdcb77. Report only |
| X2 | Knife key | G throws the knife for everyone (GodsGame DECISIONS line 345, 2026-11-01) | Knife on V; G throws the weapon (ArenaGame HANDOFF lines 7-8, 2026-12-18) | Yes: later user decision (D3) |
| X3 | Map tool | "It stays part of this plan and the 2.0 plan, not split out" (modular-destruction PLAN row 12, user 12-19) | Split into `plans/map-tool/PLAN.md` (branch `claude/destruction-council-5ebeb3`, commit d1220ee) | Yes: D22 (branch's split is STALE) |
| X4 | Generated art | "Generated art replaces the free assets" (GodsGame DECISIONS line 182, 10-26); "every race has its own weapon set" generated (line 443, 11-09) | "No script-generated assets in the finished game" (modular-destruction PLAN line 12, 12-19) | Yes: D23 (later). Generated models stay until replaced (D24) |
| X5 | Look | "Crisp pixel graphics ... replaces the soft PS2 look" (DECISIONS line 362, 11-09) | "This is the user's target style: 'more realistic, like an Elder Scrolls game', PS1 era" (GodsGame HANDOFF lines 41-43, undated) | Not resolved. Needs the user (D37) |
| X6 | Gods and the Earth/Sand slot | Movesets destination "Forge, Ice, Storm, Earth and Sand (the Desert god)" (movesets MAP, 12-05); "Sand is the Desert god (`desert_god`)" | Gods by title (DECISIONS line 391, 11-09): Lord of the Forge, Mother of the Forest, Dune Keeper (Sand), Warden of Winter (Ice)...; Radiate is now Stone (line 395, 11-06) | Not resolved. The movesets map (12-05) is later than the 11-09 titles and still names Earth and a Sand god. The two lists disagree: needs the user |
| X7 | Field battle size | "Big battles (user, 2026-11-05: 500 troops at once)" (GodsGame DECISIONS line 375) | "(user, 2026-11-28: 400, with archers, mages and large units)" (ArenaGame field_battle.gd line 27) | Yes: later number (D91). Different projects, same idea |
| X8 | Tribes | "turn on the tribe" / conquest (DECISIONS 11-05 and Decision 16) | "Tribes are never conquered" (DECISIONS 11-16) | Yes: later (D81) |
| X9 | Teaching vs code | "when the user says 'explain how, don't do it for me', teach instead of doing" (GodsGame HANDOFF lines 28-29) | "Claude writes all code; user directs" (memory no-learn-by-doing, 11-17) | Partly: the teaching request is UNCLEAR (D13). Needs the user |
| X10 | Retro filter | Valley: "O toggles it" (GodsGame HANDOFF lines 33-35, crisp look 11-09) | Arena: "The retro screen filter is off (arena dropped it)" (ArenaGame HANDOFF lines 25-27) | Not resolved. Needs the user (D39) |
| X11 | Run length and goal | "Milestone 1: a Short run ... 20-30 min" (DECISIONS line 34, 11-01) | "2-4 hours" (DECISIONS line 9, 11-18) and "Milestone 1 replaced" (pivot-action-rpg memory) | Yes for the valley: the pivot (D75). The 2.0 run length is a Stage 1 question |
| X12 | Demo versus merge destination | Demo: "a start menu with only Tutorial and Play" (wayfinder MAP destination, 11-24) | Merge: "next to Endless, Tutorial, Field Battle, Test and Jail" (PANTHEON_MERGE_PLAN, 12-18) | Yes: D1 (later). Demo destination STALE |
| X13 | Small Magic build gate | "Build work waits until the playtest log shows three recorded runs to death" (small-magic PLAN gate) | "Lifted for Cleave (user, 2026-12-18)" (same PLAN) | Partly: Cleave lifted (D86). The rest UNCLEAR (D85) |
| X14 | Sound | "No sounds yet ... sound stays in Milestone 2" (DECISIONS line 370, 11-05) | Council XI: "Still no sound ... First step: impact sound" (memory council-xi) | Not resolved. Needs the user (D87) |
| X15 | Tower climb gap | "one gap too high to jump that a plank crosses once you find and pull a lever" (DECISIONS line 363, 11-05; the gap height is not stated) | ArenaGame HANDOFF lines 18-20: gap raised from 3.6 m to 4.3 m "because the arena's higher jump skipped the lever puzzle" (no user line) | Not resolved. The change was made without a recorded user decision. Needs the user |
| X16 | Gods count | "8 gods kept (SHELVED_GODS holds 7)" (memory council-viii, 11-09, the user's picks) | Demo map ticket 02, "all 4 gods" (11-24 grilling); movesets destination names five gods, Forge, Ice, Storm, Earth and Sand (12-05) | Not resolved: 4 vs 5 vs 8. Needs the user (the gods list for 2.0 is branch 10) |
| X17 | Race starts | "Every race and every god is available from the start (user, 2026-10-23)" (DECISIONS line 205) | "The dwarf only, for now" (DECISIONS line 393, 11-16) | Yes: later (D72) |
| X18 | Shelved gods in the movesets map | "The other shelved gods (nature, war, ...) stay shelved" (movesets MAP, out of scope) | Council VIII keeps 8 gods, and gods are shelved by list (memory council-viii) | Not resolved (depends on X16) |
| X19 | Plan's "pushed" claim for the backup vs the 1 commit | See X1 | | |

---

## 5. Gaps and unchecked items (for the coverage check, 2b)

- Tickets 37, 38, 39: no files, no commits (section 2.1).
- `MAGIC_ANIMATIONS.md`: not found in ArenaGame root. Check GodsGame before any conclusion.
- `game/ARCHITECTURE.md`: not found in ArenaGame. Not checked in GodsGame.
- `plans/small-magic-overhaul/research/`: empty folder (0 files).
- The 12-18 council and Council XI transcripts: read by grep for verdicts only; the full transcripts are **unchecked**.
- GodsGame `DECISIONS.md`: section-level for the Iteration sections (about 150 user bullets; rows cover the sections read).
- GodsGame `docs/*`: headings and user-line counts only (section 1.3).
- Section 9 of the destruction plan: the 15 open questions were not extracted one by one in this pass.
- The ArenaGame working tree has 78 modified `.import` files (`git status`, Lane M); this is Godot import churn, see M.

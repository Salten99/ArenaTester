# 2.0 Stage 0: decisions ledger (Lane L)

Written 2026-12-19 by Stage 0 Lane L, read-only pass. Base: valley-mode at 8fdcb77 (ArenaGame); GodsGame at arena-merge 58decbd.

**What counts as a user decision here:** a choice the user made, recorded with their words, a date, or the user's accepted pick in a closed grilling ticket. Claude's suggestions are NOT rows here. Where a source is only a Claude pick, it is listed under "Not counted as decisions" at the end.

**Status key:** HOLDS = no later source changes it. OVERTAKEN = a later decision replaced it (named). CONTRADICTED = another source says the opposite and no later decision settles it. UNCLEAR = the source is ambiguous or the user's acceptance is not recorded.

**Coverage note (honest):** The GodsGame DECISIONS.md is 450 lines and 79 KB. This pass read its section headings, every user-tagged section header, the pivot, shrines, the 2026-11-16 sections, the 2026-11-09 and 2026-11-10 blocks, and grepped every "user" line (about 150 bullets). Rows below cover those by section. A bullet-by-bullet row for each remaining "(user, ...)" bullet in the Iteration sections is still to do: those rows are marked **section-level** in the Source column. Code state for each decision is **unchecked** (Lane P/B/D will confirm).

Date shorthand: "12-18" = 2026-12-18.

---

## 1. Direction and the merge

| # | Decision | The user's words (where recorded) | Date | Source | Status |
|---|---|---|---|---|---|
| D1 | The Arena Game is the one game, named Pantheon Valley 2.0; the valley is one mode; arena mechanics, characters, assets and data win everywhere. | "The Arena Game (this repo) is now the one game, **Pantheon Valley 2.0** (user, 2026-12-18)." | 2026-12-18 | ArenaGame `HANDOFF.md` lines 3-6; `PANTHEON_MERGE_PLAN.md` lines 3-5 | HOLDS |
| D2 | Kept from the valley: Mount (X), Spyglass (Z), homing knife (V), bow/staff sidearm switch (C, wheel). | "Kept from the valley (user): Mount (X), Spyglass (Z), homing knife (V; G throws your weapon), bow/staff sidearm switch (C, wheel)." | 2026-12-18 (earlier for some keys) | `HANDOFF.md` lines 6-8; `PANTHEON_MERGE_PLAN.md` lines 6-7 | HOLDS for Mount, Spyglass, sidearm. The knife key: see row D3. |
| D3 | The homing knife key. | Valley: "The throwing knife, on G, for everyone" (user, 2026-11-01, GodsGame DECISIONS line 345). ArenaGame: knife on V, G throws the weapon. | 2026-11-01 (valley); 2026-12-18 (arena) | GodsGame `DECISIONS.md` line 345; ArenaGame `HANDOFF.md` line 7-8 | OVERTAKEN by the 2026-12-18 merge decision (knife V, G throws weapon). Knife itself HOLDS. |
| D4 | Race active skills are dropped. | "Race actives dropped" / "Race active skills dropped." | 2026-12-18 | ArenaGame `HANDOFF.md` line 8; `PANTHEON_MERGE_PLAN.md` line 7; wayfinder MAP "Race actives ... removed from the game (code removed 2026-11-24)" | HOLDS |
| D5 | Merge the valley into the arena by copying its files and hooking them in, on `valley-mode`; merge into main only with the user's OK. | "Work happens on the `valley-mode` branch... merge into main only with the user's approval." | 2026-12-18 | `PANTHEON_MERGE_PLAN.md` lines 20-24; `HANDOFF.md` line 13 | HOLDS |
| D6 | Keep planning on `valley-mode` until Stage 1 decides about merging into main. | H4 answer: "Stay on valley-mode (Recommended)" | 2026-12-19 | `plans/v2/00-plan-for-the-plan.md` Part 2 (H4 answer) | HOLDS |
| D7 | Push valley-mode to GitHub as a backup, no merge. | H1 answer: "Push it (Recommended)" | 2026-12-19 | `plans/v2/00-plan-for-the-plan.md` Part 2 (H1) | HOLDS as a decision. **Fact check:** the plan says it is done; git shows `origin/valley-mode` at 0ec2280 while local valley-mode is 8fdcb77 (one commit, 8fdcb77, not pushed). See contradiction X1 in the paper trail. |
| D8 | CLAUDE.md is rewritten after Stage 0 (not before). | H2 answer: "Rewrite after Stage 0" | 2026-12-19 | `plans/v2/00-plan-for-the-plan.md` Part 2 (H2) | HOLDS (pending: it is due after Stage 0) |
| D9 | Old branches are cleaned up after Stage 0 checks; the user picks from Lane M's list; nothing deleted before. | H3 answer: "After Stage 0 checks (Recommended)" | 2026-12-19 | `plans/v2/00-plan-for-the-plan.md` Part 2 (H3) | HOLDS |
| D10 | The 2.0 planning rules: no assumptions, questions as multiple choice with an Other box (max 4 per box), no design or balance call made by Claude. | "Ask each grilling question with the AskUserQuestion tool..." ; "No design or balance choice is made on the user's behalf" | 2026-11-27 (multiple choice); 2026-12-04 (no design calls) | ArenaGame memory `grilling-multiple-choice.md`, `ask-before-design-choices.md`; `plans/v2/00-plan-for-the-plan.md` 1.2 | HOLDS |
| D11 | Do not make gameplay decisions during code-fix work; list them for another session. | "Leave any gameplay decisions for another session, I just want to fix code after the integration" | 2026-12-19 | ArenaGame memory `ask-before-design-choices.md` (2026-12-19 paragraph) | HOLDS |
| D12 | Split multi-part requests into parallel sessions, each writing session in its own worktree. | "break each task into its own session with its own agents running then combine when all done" | 2026-11-28 | ArenaGame memory `split-tasks-into-sessions.md` | HOLDS |
| D13 | Claude writes all the code; the user directs the game and does not write code (Learning output style paused). | "I am not going to be a game dev but I want to build this" | 2026-11-17 | GodsGame memory `no-learn-by-doing.md`. Note: GodsGame `HANDOFF.md` line 28-29 still has a teaching rule ("when the user says explain how, teach instead"). | HOLDS for the rule; the teaching request in HANDOFF is **UNCLEAR** (conflict in wording, not in date; see X9). |
| D14 | Tests run after every change; each new system gets a test; commit after each working step; end commits with the attribution line. | CLAUDE.md "Working rules" (project rule, user-owned file) | 2026-11-19 (copy); rule text current | ArenaGame `CLAUDE.md` "Working rules" | HOLDS |
| D15 | Feel numbers go in `game/tuning/combat_tuning.tres` so the user can tune them in the Inspector. | CLAUDE.md "Working rules"; GodsGame DECISIONS line 128 ("exposed in Godot's Inspector so the user can tune them") | 2026-10-22 (GodsGame) | ArenaGame `CLAUDE.md`; GodsGame `DECISIONS.md` line 128 | HOLDS as a rule. Rule breaks counted in Lane B (about 80, not checked here). |
| D16 | No invented names, except places. Gods go by titles. | "No names made up by Claude, except places" (user, 2026-11-01); "gods go by titles, not names" (user, 2026-11-09) | 2026-11-01; 2026-11-09 | GodsGame `DECISIONS.md` lines 238-243, 391; ArenaGame `CLAUDE.md` "Working rules" | HOLDS |
| D17 | Count Fuckula: the 16th dark god outside the pantheon, the user's name for him, never pledgeable. | "Count Fuckula (the user's name for him). Never pledgeable." | 2026-10-22 | GodsGame `DECISIONS.md` line 119 | HOLDS |

## 2. Destruction, the map tool and assets

| # | Decision | The user's words | Date | Source | Status |
|---|---|---|---|---|---|
| D20 | End goal: whole maps built from modular pieces; environment and terrain destructible like Small Magic. | "End goal (user, 2026-12-19)" with the destruction plan's end-goal section | 2026-12-19 | ArenaGame `plans/modular-destruction/PLAN.md` lines 9-12; `plans/v2/00-sources.md` | HOLDS |
| D21 | Physics block is 0.5 m; the model shows 4 to 8 bricks; the grid is 0.25 m. | "The physics piece is a 0.5 m block (user, 2026-12-19)"; table row 10 "Decided (user, 2026-12-19): 0.5 m blocks showing bricks, 0.25 m grid" | 2026-12-19 | `plans/modular-destruction/PLAN.md` line 103 and line 328 | HOLDS |
| D22 | Map tool stays in the destruction plan and the 2.0 plan (not split out). | "Map tool decided (user, 2026-12-19): it stays part of this plan and the 2.0 plan, not split out" | 2026-12-19 | `plans/modular-destruction/PLAN.md` row 12 (line 330) and the build-order table (line 304) | HOLDS. OVERTAKES the split made on `claude/destruction-council-5ebeb3` (commit d1220ee, which is not in valley-mode). That split is OVERTAKEN by D22. |
| D23 | No script-generated assets in the finished game, for every kind of model. Modular pieces are made by hand by the user; tools only place them. | "no generated assets (user, 2026-12-19): you make the individual modular pieces ... by hand. The tools only *place* them" | 2026-12-19 | `plans/modular-destruction/PLAN.md` line 12; ArenaGame memory `no-generated-assets.md`; `plans/v2/00-plan-for-the-plan.md` 1.3 | HOLDS. CONTRADICTED in the same sources by older decisions D24 and D25, which OVERTAKEN them. |
| D24 | Today's generated models stay until each is replaced; their removal is not its own step; do not delete them unless asked. | "Yes but for now keep them. Anything pulled from [Polyfork] or free online sources is viable." (as recorded in `00-sources.md`); memory: "don't delete existing generated models unless asked" | 2026-12-19 | `plans/v2/00-sources.md` Fixed list; memory `no-generated-assets.md` | HOLDS |
| D25 | Polyfork and free online models are allowed once licences are checked. | Memory: "Models from Polyfork or free online sources are allowed (licence checked)" | 2026-12-19 | memory `no-generated-assets.md` | HOLDS. Licence check per model **unchecked** (Lane F). |
| D26 | Generated art replaces the free assets (everything is generated low-poly in the user's reference style). | "Generated art replaces the free assets (user, 2026-10-26)" | 2026-10-26 | GodsGame `DECISIONS.md` line 182 | OVERTAKEN by D23 (2026-12-19). |
| D27 | KayKit Fantasy Weapons Bits replace most generated weapons (an exception to "generated art"). | "KayKit Fantasy Weapons Bits replaces most generated weapons (user, 2026-11-01...)" | 2026-11-01 | GodsGame `DECISIONS.md` line 327 | OVERTAKEN by D23 for the arena weapons: Polyfork and free sources are the route now (the 12-18 Sculta weapon review, `mockups/sculta/review.md`, is in ArenaGame). **UNCLEAR** whether KayKit weapons count as "free" under D23: no decision names KayKit. |
| D28 | Free animals from Quaternius (CC0) are back as an exception to "generated art". | "Free animated animals are back, by the user's choice (an exception to 'generated art replaces the free assets')" | 2026-10-31 | GodsGame `DECISIONS.md` line 305 | HOLDS (for free packs). Under D23, free packs are allowed. |
| D29 | Every race's weapon set is generated placeholders for the 2026-11-09 build; the user replaces them with own art later. | "Every race has its own weapon set (user, 2026-11-09)" | 2026-11-09 | GodsGame `DECISIONS.md` line 443 | OVERTAKEN by D23 (generated weapons are placeholders until replaced; no new generation). |
| D30 | People are "grown-up" (realistic proportions), replacing the compact look. | "Grown-up people (user, 2026-11-09 ...; replaces the compact look of 2026-11-01)" | 2026-11-09 | GodsGame `DECISIONS.md` line 428 | OVERTAKEN the compact look (2026-11-01). Note HANDOFF (GodsGame) later describes "PS1 dwarf mockup" proportions; see D35. |
| D31 | Art plan: free assets lay the game out; the user replaces them with their own models in `models/own/`. | "Art plan: the free assets lay the game out; the user replaces them with their own models later." | 2026-10-26 | GodsGame `DECISIONS.md` line 183 | HOLDS in principle. D23 changes how replacements are made (the user's own pieces, tools place them). |
| D32 | Never touch the user's own art (`game/models/own/` and its `fx/` and `world/`). | "Never touch the user's own art." | rule, date not recorded (in GodsGame HANDOFF) | GodsGame `HANDOFF.md` line 22-23 | HOLDS (rule). ArenaGame state **unchecked**. |

## 3. Look, graphics and feel

| # | Decision | The user's words | Date | Source | Status |
|---|---|---|---|---|---|
| D35 | Crisp pixel graphics: 3D drawn at 270 lines, square pixels, 48 shades, light dot pattern. | "Crisp pixel graphics (user, 2026-11-09, like the Fire Lance's pixel art; replaces the soft PS2 look above)" | 2026-11-09 | GodsGame `DECISIONS.md` line 362 | OVERTAKEN the PS2 look (2026-11-05). Its own status: CONTRADICTED by the 12-18 HANDOFF below (see X5). |
| D36 | PS2-style graphics (tried PS1 first, then PS2). | "PS2-style graphics (user, 2026-11-05 ...)" | 2026-11-05 | GodsGame `DECISIONS.md` line 361 | OVERTAKEN by D35 |
| D37 | The target look is "more realistic, like an Elder Scrolls game, PS1 era" (the PS1 dwarf mockup). | "This is the user's target style: 'more realistic, like an Elder Scrolls game', PS1 era." | undated (GodsGame HANDOFF, between 2026-11-25 and 12-18) | GodsGame `HANDOFF.md` lines 41-43 | UNCLEAR (undated; the user's words are quoted by Claude, not a recorded decision line). Conflicts with D35. |
| D38 | Art direction: low-poly shapes with retro-but-realistic textures ("Breath of the Wild meets Queen's Domain"). | "Art direction (user, 2026-11-10): low-poly shapes with retro-but-realistic textures and materials, 'Breath of the Wild meets Queen's Domain'" | 2026-11-10 | GodsGame `DECISIONS.md` line 445 | HOLDS (no later art-direction decision is recorded; D35 and D37 are the look-level ones; treat as UNCLEAR with them). |
| D39 | The valley's retro screen filter: O toggles it (valley). Arena dropped the filter. | GodsGame HANDOFF: "O toggles it." ArenaGame HANDOFF: "The retro screen filter is off (arena dropped it)." | 2026-12-18 (ArenaGame); 2026-11-09 (valley) | GodsGame `HANDOFF.md` lines 33-35; ArenaGame `HANDOFF.md` lines 25-27 (listed as an open question) | UNCLEAR (open question in ArenaGame HANDOFF; not a user decision) |
| D40 | Warm grade is a target (warm look studied from Small Magic; ticket 26). | "The warm look" (small-magic PLAN, Destination) | 2026-12-18 | `plans/small-magic-overhaul/PLAN.md` Destination; wayfinder ticket 26 | UNCLEAR (a plan goal, not a user pick of the grade; ticket 26 is open) |
| D41 | Blood, round stains, steel swing trail, charge bar, metal sparks (combat feel from four reference reels). | "Combat feel plan (user, 2026-11-18, from four reference reels): over-the-top round blood drops whose stains last 20 s, a steel swing trail tinged by your god's element, 25% faster light attacks per class, a charge bar under the crosshair, metal sparks" | 2026-11-18 | GodsGame `DECISIONS.md` line 16 | HOLDS in the valley; ArenaGame state **unchecked** |
| D42 | Blood: hits spray drops; slams spray more and leave a pool; skeletons, slimes and Treekin do not bleed. | "Blood (user, 2026-11-01)" | 2026-11-01 | GodsGame `DECISIONS.md` line 343 | HOLDS (valley; ArenaGame unchecked). Note D41 (round stains 20 s) is a later refinement; not contradictory. |

## 4. Camera, controls and the player

| # | Decision | The user's words | Date | Source | Status |
|---|---|---|---|---|---|
| D50 | Aim anywhere; the camera looks nearly straight up and down; spells do not home. | "Aim anywhere (user, 2026-11-01)" and "You aim, nothing aims for you (user, 2026-11-05)" | 2026-11-01; 2026-11-05 | GodsGame `DECISIONS.md` lines 357, 373 | HOLDS |
| D51 | Camera: first person on the opening hill, third person within 55 m; over the right shoulder for bow, crossbow and spell weapon. | "The opening (user, 2026-11-06)" and line 373 | 2026-11-05 / 11-06 | GodsGame `DECISIONS.md` lines 373, 400 | UNCLEAR for 2.0: the arena opens in first person (Council XI "camera default" was an open question for the user) |
| D52 | Stealth: crouch to sneak; enemies notice you at under half their usual distance. | "Stealth (user, 2026-11-05)" | 2026-11-05 | GodsGame `DECISIONS.md` line 364 | HOLDS (valley) |
| D53 | Jump crouches while held (tap bends the knees). | "jump crouches while held" (user, 2026-11-06) | 2026-11-06 | GodsGame `DECISIONS.md` line 399 | HOLDS (valley) |
| D54 | Your mount on foot keeps your pace; mount orders: hold X leaves, tap X calls back; with spyglass (hold Z) tap X sends it to the target or to a place. | "Mount orders (after Far Cry Primal)..." and "Your mount on foot keeps your pace (user, 2026-11-01)" | 2026-11-16 (orders); 2026-11-01 (pace) | GodsGame `DECISIONS.md` lines 311, 403-411 | HOLDS (valley; replaces 2026-11-08 hold-to-stay) |
| D55 | Heavy attacks and magic launch enemies; bosses and champions stand firm. | "Launches and ragdolls (user, 2026-11-01)" | 2026-11-01 | GodsGame `DECISIONS.md` line 342 | HOLDS (valley) |
| D56 | Every weapon is 30% bigger (the user's own too); weapons glow in the god's colour. | "Your weapon glows in your god's color (user, 2026-11-01). Every weapon is 30% bigger" | 2026-11-01 | GodsGame `DECISIONS.md` lines 346 | HOLDS (valley) |
| D58 | Movesets keys: Q signature, E special, Space twice (double jump), mouse side button dash/dodge, R ultimate. | Wayfinder moveset MAP "Keys. The sheet's 5 keys replace today's layout" (grilling answer, 2026-12-05) | 2026-12-05 | `docs/wayfinder/movesets/MAP.md` line 20; ticket 03 | UNCLEAR: the grilling answer is recorded as the decision, but the keys were later changed for the merge (D2/D3). Treat as OVERTAKEN for knife/G and UNCLEAR for the rest. |
| D59 | Dash is the dodge; it replaces the ember/frost/bolt dashes and Stone Pillar armour. | Movesets MAP "Dash. The sheet's dash *is* the dodge." | 2026-12-05 | `docs/wayfinder/movesets/MAP.md` line 21 | HOLDS (no later decision names it); ArenaGame state **unchecked** |
| D60 | Double jump fires once per airtime, with no cooldown. | Movesets MAP "Double jump. It fires once per airtime, with no cooldown." | 2026-12-05 | `docs/wayfinder/movesets/MAP.md` line 22 | HOLDS |
| D61 | Ride ultimates are steered with WASD; attacks locked while riding. | Movesets MAP "Ride ultimates." | 2026-12-05 | `docs/wayfinder/movesets/MAP.md` line 24 | HOLDS |
| D62 | Sand is the Desert god (`desert_god`), built now. | Movesets MAP "Sand is the Desert god" | 2026-12-05 | `docs/wayfinder/movesets/MAP.md` line 23 | CONTRADICTED by the god list in D70 (titles from 2026-11-09). See X6. |

## 5. Progression, rules and run structure

| # | Decision | The user's words | Date | Source | Status |
|---|---|---|---|---|---|
| D70 | Gods go by titles; the user's three are Lord of the Forge (Fire), Mother of the Forest (Thorns), Dune Keeper (Sand). Others are Claude's suggestions editable on the Gods sheet. | "gods go by titles, not names: Lord of the Forge (Fire), Mother of the Forest (Thorns), Dune Keeper (Sand) are the user's" | 2026-11-09 | GodsGame `DECISIONS.md` line 391; memory `council-viii.md` | HOLDS for the user's three. The other five titles are Claude's suggestions, NOT decisions (see "Not counted"). |
| D71 | Eight gods kept, and races reduced to 10 starting races with 6 as tribes (Milestone 1 roster). | "a smaller roster for Milestone 1. You start as one of 10 races..." | 2026-11-09 | GodsGame `DECISIONS.md` line 392 | OVERTAKEN by D72 (2026-11-16: the dwarf only, for now, in the in-game start). Gods: see D70. |
| D72 | The dwarf is the one race you can start as while the rest are built out. | "2026-11-16 (user): the dwarf only, for now. The dwarf is the one race you can start as while we build it out" | 2026-11-16 | GodsGame `DECISIONS.md` line 393 | HOLDS (for the valley build). Whether it is 2.0's rule: Stage 1 (branch 12). |
| D73 | Two picks on the start screen: race and class (the god is chosen in the game after the opening). | "Two picks on the start screen, Short and Full alike: your race ... and your class" and "The god is chosen in the game" | 2026-11-16 | GodsGame `DECISIONS.md` lines 412-417 | HOLDS (valley); ArenaGame state **unchecked** |
| D74 | Each class has one signature move: Barbarian shoulder charge, Rogue roll into stealth, Guardian parry on dodge, Lancer lunge. | "Each class gets one signature move (to build, one at a time)" | 2026-11-16 | GodsGame `DECISIONS.md` line 417 | HOLDS (Guardian parry built 2026-11-17, line 419) |
| D75 | Run length 2 to 4 hours from arrival to final battle; a short setting stays for testing. | "Run length: 2-4 hours from arrival to the final battle (replaces Tier 1 #4's 60-90 min)." | 2026-11-18 | GodsGame `DECISIONS.md` line 9 | HOLDS for the valley pivot; **UNCLEAR for 2.0** (Stage 1 question: the arena's run length is endless). |
| D76 | Runs reset; deaths do not end them. Dying sends you to the last camp or checkpoint. | "Runs reset, deaths don't end them (replaces Tier 1 #5a)" | 2026-11-18 | GodsGame `DECISIONS.md` line 11-12 | HOLDS (valley); later refined by D77 |
| D77 | Falling wakes you at the last shrine you rested at, full health; a fight in progress starts over. Shrines beside every village, camp included. | "Falling wakes you at the last shrine you rested at (your camp's until then), at full health" | 2026-11-19 | GodsGame `DECISIONS.md` lines 18-30 | HOLDS |
| D78 | Level-ups wait for a shrine; resting at a shrine offers one upgrade menu per level waiting. | "Level-ups wait for a shrine" | 2026-11-19 | GodsGame `DECISIONS.md` line 21-22 | HOLDS |
| D79 | Slower levels: xp_curve_exponent 1.4 to 1.7 (level 10 about 1000 XP). No healing just for standing around; healing from potions (3, refilled at shrines), food drops and godly gifts. | "Slower levels: xp_curve_exponent 1.4 -> 1.7" and "No more healing just for standing around outside fights" | 2026-11-19 | GodsGame `DECISIONS.md` lines 25-30 | HOLDS (valley) |
| D80 | Solo until the final battle; only the people an event is about join. Allies ride in for the final battle. | "Solo until the final battle (replaces 'Warriors join every fight')" | 2026-11-18 | GodsGame `DECISIONS.md` lines 13-14 | HOLDS |
| D81 | Tribes are never conquered. They join through events: Raid, Siege, Evil camp (brute force or stealth), Champion's challenge. | "Tribes are never conquered. You can't turn on a tribe or subjugate it" | 2026-11-16 | GodsGame `DECISIONS.md` lines 404-410 | HOLDS (replaces the 2026-11-05 "turn on the tribe" and the 2026-11-09 three-ways list) |
| D82 | The valley stays open; the way north is free (no fixed path). | "The valley stays open" | 2026-11-16 | GodsGame `DECISIONS.md` line 409 | HOLDS |
| D83 | Fewer picks before a run: race and class before, build during. | "fewer picks before a run" | 2026-11-16 | GodsGame `DECISIONS.md` line 412 | HOLDS (see D73) |
| D84 | Milestone 1 = a Short run you enjoy finishing, 20-30 min. Milestone 2 = sound and an .exe a friend can finish. | "Milestone 1: a Short run you enjoy finishing (user, 2026-11-01, Council VI; replaces '1 race, 2-3 gods, small area, no mounts')" | 2026-11-01 | GodsGame `DECISIONS.md` line 34 | OVERTAKEN by D75 (pivot, 2-4 h) and by the Council XI memory (the run goal changed). |
| D85 | Council XI: freeze features; impact sound first; log every run; play three runs to death. | Memory `council-xi.md`: "Open decisions for the user: is the arena the main game; freeze features until three recorded runs; camera default; port one mechanic now" | 2026-12-11 | ArenaGame memory `council-xi.md`; `plans/small-magic-overhaul/PLAN.md` Gate | UNCLEAR. The memory records the council verdict and the questions to the user; no user yes is recorded. Only the first Cleave was lifted (row D86). |
| D86 | Lifted gate for one thing: a first Cleave is built before the three runs. | "Lifted for Cleave (user, 2026-12-18): a first Cleave is built before the three runs" | 2026-12-18 | `plans/small-magic-overhaul/PLAN.md` line 23 (Gate) | HOLDS for Cleave. The rest of the gate: UNCLEAR (D85). |
| D87 | No sound yet (sound stays in Milestone 2). | "No sounds yet (user, 2026-11-05): generated placeholder sounds were tried and removed; sound stays in Milestone 2." | 2026-11-05 | GodsGame `DECISIONS.md` line 370 | OVERTAKEN in part: Council XI asked for impact sound first (verdict, not a user yes); status UNCLEAR. |
| D88 | Enemies hit twice as hard (70% of sheet damage); fights sized from measured enemy HP per second cleared (39). | "Harder, fuller fights (user, 2026-11-10, after a logged Short run ...)" | 2026-11-10 | GodsGame `DECISIONS.md` line 442 | HOLDS (valley) |
| D89 | Fights are 3 waves, each 1.5 times the one before, then a mini boss. | "Fights are 3 waves, each 1.5x bigger than the one before, then a mini boss" | 2026-10-29 | GodsGame `DECISIONS.md` line 258 | UNCLEAR for 2.0: ArenaGame wave ramp is a different system (`endless_arena.gd`, audit 19b item 3); the wave mix question is B1 in the 12-18 audit ("ask the user before touching it") |
| D90 | Big battles: 500 troops at once; far units think less often in big crowds. | "Big battles (user, 2026-11-05: 500 troops at once)" | 2026-11-05 | GodsGame `DECISIONS.md` line 375 | OVERTAKEN for the arena field battle by the 2026-11-28 "400" decision (D91) |
| D91 | Field battle: 400 enemy soldiers with archers, mages and large units; your side as a battle line. | "The enemy's regiments, five to a line from the front (user, 2026-11-28: 400, with archers, mages and large units)." | 2026-11-28 | ArenaGame `game/scripts/arena/field_battle.gd` line 27 (in valley-mode) | HOLDS (for the arena field battle). Overtakes D90 for the arena. |
| D92 | Field battle should feel like a big army battle, played as one soldier on the ground (Total War scale, close third person). | Memory `field-battle-vision.md`: "The user wants the valley field battle (field_battle.gd) to feel like a big historical-strategy-style army battle (they cited Total War), but played from the ground as one individual character" | 2026-11-28 | ArenaGame memory `field-battle-vision.md` | HOLDS |
| D93 | Custom battle from the start screen: pitched battle, battle at a river, and two more ways (chosen troops both sides). | "Custom battle (user, 2026-11-05, like the field battles of medieval sandbox games)" | 2026-11-05 | GodsGame `DECISIONS.md` line 376 | UNCLEAR for 2.0 (not in the arena's start menu list: Tutorial, Play, Test, Valley, Field Battle, Jail per PANTHEON_MERGE_PLAN) |
| D94 | War chest: supplies buy siege engines, a god's intervention, a giant champion and veterans for the final battle. | "War chest (user, 2026-11-05)" and "(Claude's suggestion)" on the veterans | 2026-11-05 | GodsGame `DECISIONS.md` line 372 | UNCLEAR: the line says the items are the user's, and one item is marked Claude's suggestion. Only the user's items count. |
| D95 | Towers are climbs (no stairs; a lever and a plank). | "Towers are climbs (user, 2026-11-05, like the radio towers of open-world shooters)" | 2026-11-05 | GodsGame `DECISIONS.md` line 363 | HOLDS (valley). Open question X-gap: ArenaGame tower climb gap changed 3.6 m to 4.3 m (ArenaGame HANDOFF line 19-20) without a user decision recorded. |
| D96 | Fog of war: the map is dark until you've been near; kept in the saved run. | "Fog of war (user, 2026-11-05)" | 2026-11-05 | GodsGame `DECISIONS.md` line 365 | HOLDS (valley) |
| D97 | Bestiary of every creature discovered across runs. | "a bestiary of every creature discovered across runs (near, killed or spyglassed; Meta codex)" | 2026-11-06 | GodsGame `DECISIONS.md` line 399 | HOLDS (valley) |
| D98 | Dungeons: every cave is one; every castle is one too. | "dungeons. Every cave is a dungeon ... Every castle is one too" | 2026-11-06 | GodsGame `DECISIONS.md` line 397 | HOLDS (valley) |
| D99 | The Revolver is a third sidearm class, Gun (valley). | "the revolver (the user's model) is a third sidearm, class Gun" | 2026-11-06 | GodsGame `DECISIONS.md` line 398 | UNCLEAR for 2.0: demo map ticket 02 says guns out of the demo; the 2.0 sidearm set is Stage 1 (branch 9). |
| D100 | Sidearm: bow/staff only (kept from valley); class sets the sidearm (Barbarian and Guardian: staff; Rogue and Lancer: bow). | "The class sets the sidearm (replaces the sidearm pick of 2026-11-06)" | 2026-11-16 | GodsGame `DECISIONS.md` line 415 | OVERTAKEN for the merge by D2 (sidearm switch C with wheel); the class-to-sidearm rule itself UNCLEAR for 2.0. |
| D101 | Guardian's parry (dodge key raises a shield; parry window 0.25 s). | "The Guardian's parry is built (user, 2026-11-17)" | 2026-11-17 | GodsGame `DECISIONS.md` line 419 | HOLDS (valley build) |
| D102 | Same four classes for every race; only the models change. | "Same classes, own look per race (user, 2026-11-17)" | 2026-11-17 | GodsGame `DECISIONS.md` line 418 | HOLDS |
| D103 | Tribe champions challenge at the village; beat the champion to win the tribe. | "Tribes win you over three ways ..." (2026-11-09) superseded by D81 | 2026-11-09 | GodsGame `DECISIONS.md` line 441 | OVERTAKEN by D81 |
| D104 | Mounts: X calls your mount (valley). Riding uses the sheet's speeds. | "Mounts are in (user request 2026-10-22)" | 2026-10-22 | GodsGame `DECISIONS.md` line 180 | HOLDS (valley; kept for the merge: D2) |
| D105 | Player health tripled (base 200 to 600). | "Player health tripled (base 200 -> 600, user request 2026-10-22)" | 2026-10-22 | GodsGame `DECISIONS.md` line 184 | UNCLEAR for 2.0 (arena health is its own number; `HEALTH_MULT` in the audit is a hard-coded number) |
| D106 | Race and class: races give no stats in the arena (arena rule). | "Arena-only stats: races and weapon classes give no stats (arena rule since 2026-11-24)." | 2026-11-24 | ArenaGame `HANDOFF.md` line 22-23 | HOLDS (arena rule). Valley race stats: overtaken by the merge rule (arena wins). |

## 6. Valley world, tribes and content (valley-only, shelved or open for 2.0)

| # | Decision | The user's words | Date | Source | Status |
|---|---|---|---|---|---|
| D110 | Four new races (Snow Owl, Elephant, Dragon, Fennec Fox) set aside; rows and models kept. | "Four races set aside for now (user, 2026-11-06: too much for now)" | 2026-11-06 | GodsGame `DECISIONS.md` line 401 | HOLDS (shelved); Stage 1 question whether shelved stays shelved (branch 12) |
| D111 | Count Fuckula's tribe is his horde of monsters and skeletons, not one of the races. | "Count Fuckula's tribe is his horde of monsters and skeletons" | 2026-10-30 | GodsGame `DECISIONS.md` line 289 | HOLDS |
| D112 | Villages: double size, race-built walls and three roads. | "Villages are places, not rings (user, 2026-11-03)" and "Villages are double the size (user, 2026-11-01)" | 2026-11-01; 2026-11-03 | GodsGame `DECISIONS.md` lines 354-355 | HOLDS (valley) |
| D113 | Each region has its own animals, a monster, and myths; a jungle is the eleventh region. | "Each region has its own animals (user, 2026-11-03)", "Each region has a monster (user, 2026-11-03)", "There is a jungle (user, 2026-11-03)", "Myths walk the valley (user, 2026-11-03)" | 2026-11-03 | GodsGame `DECISIONS.md` lines 347-353 | HOLDS (valley, section-level) |
| D114 | Places have real names; names are the user's. | "Places have real names (user, 2026-11-01)" | 2026-11-01 | GodsGame `DECISIONS.md` line 358 | HOLDS |
| D115 | Giant animals are mini bosses (about one pack in six). | "Giant animals are mini bosses (user, 2026-11-03)" | 2026-11-03 | GodsGame `DECISIONS.md` line 349 | HOLDS (valley) |
| D116 | Roads and caravans; a mount is 25% faster on roads (Claude's suggestion inside the row). | "Roads and caravans (user, 2026-11-05)"; the 25% speed was "Claude's suggestion, `road_mount_speed`" | 2026-11-05 | GodsGame `DECISIONS.md` line 366 | UNCLEAR: the road is the user's, the 25% number is Claude's suggestion (not a decision) |
| D117 | A giant lake and floating islands in every valley, with a castle and bands. | "a giant lake and floating islands (user, 2026-11-07)" | 2026-11-07 | GodsGame `DECISIONS.md` line 394 | HOLDS (valley) |
| D118 | Ungral's damage type is Stone; a Stone status knocks the enemy down (Radiate is now Stone). | "Radiate is now Stone, Ungral's damage type" | 2026-11-06 | GodsGame `DECISIONS.md` line 395 | HOLDS (valley). Movesets map uses "Earth" for the same slot: see X6. |
| D119 | The Minigun Demon (the user's model) is a Large unit of Count Fuckula's horde. | "the Minigun Demon (the user's model, `horde_minigun_demon`)" | 2026-11-06 | GodsGame `DECISIONS.md` line 396 | HOLDS (valley) |
| D120 | Tribes: "Tribes win you over three ways" (2026-11-09). | see D103 | | | OVERTAKEN (D81) |

## 7. Demo, store and the old destination

| # | Decision | The user's words | Date | Source | Status |
|---|---|---|---|---|---|
| D130 | The arena is a standalone learning game aiming at an itch.io demo: one Colosseum arena, a menu with Tutorial and Play, Test for development, a trimmed roster. | "Charting grilling (2026-11-24): this is a standalone learning game aiming for an itch.io demo" | 2026-11-24 | `docs/wayfinder/MAP.md` line 33 (Decisions so far) | OVERTAKEN by D1 (2026-12-18: one game, the valley is a mode, and the menu has Endless, Tutorial, Field Battle, Test, Jail, Valley). |
| D131 | Windows download first for the demo (web would force the Compatibility renderer); zip upload; butler later. | "How to ship to itch.io ... Windows download first" (research ticket 07; picked by the user in the grilling log) | 2026-11-24 | `docs/wayfinder/tickets/07-itch-export.md` (closed, research) | UNCLEAR: it is a research answer closed with no user line; stale against D130. |
| D132 | Guns (Revolver, Rifle) are out of the demo. | "Guns (Revolver, Rifle) in the demo." (out of scope in MAP) | 2026-11-24 | `docs/wayfinder/MAP.md` line 53 | OVERTAKEN by D99 (revolver is a class, valley) |
| D133 | Progression and unlocks between runs are out of the demo. | "Progression or unlocks between runs, and a Steam release." (out of scope in MAP) | 2026-11-24 | `docs/wayfinder/MAP.md` out of scope | UNCLEAR for 2.0: the old map puts it out; the 2.0 plan (Stage 1, branch 4) reopens it. Not a user decision for 2.0. |
| D134 | Small Magic overhaul: destructible structures and spell feel are part of the demo; build waits for three recorded runs. | "Part of the itch.io demo. The demo ships with the destructible Colosseum and the new spell feel." | 2026-12-18 | `plans/small-magic-overhaul/01-brief.md` "Where it sits" | UNCLEAR: the demo destination is stale (D130), and the build gate is UNCLEAR (D85). |

## 8. Movesets (grilling answers, 2026-12-05, only the user's accepted picks)

| # | Decision | Source | Status |
|---|---|---|---|
| D140 | Keys: Q, E, Space twice, mouse side button, R. The finisher and heavy elemental extras in GodMoves stay. | `docs/wayfinder/movesets/MAP.md` line 20 (grilling answer) | UNCLEAR (see D58) |
| D141 | Existing moves that work are adjusted, not rebuilt. | `docs/wayfinder/movesets/MAP.md` line 25 | HOLDS |
| D142 | Ride ultimates use WASD; attacks locked while riding. | `docs/wayfinder/movesets/MAP.md` line 26 | HOLDS (the rest of ticket 08 is "Claude's pick", see below) |
| D143 | Build one slot at a time; effects are code placeholders until `models/own/fx/<ability_id>.tscn` exists. | `docs/wayfinder/movesets/MAP.md` line 27 | HOLDS |
| D144 | Numbers: Claude guesses the blank numbers and the user tunes them. | `docs/wayfinder/movesets/MAP.md` line 28 | HOLDS (process rule) |

## 9. Housekeeping, process and the 2.0 plan itself

| # | Decision | Source | Status |
|---|---|---|---|
| D150 | The 2.0 plan for the plan is approved; "Yes, start housekeeping." | `plans/v2/00-plan-for-the-plan.md` header; coordinator message (the user) | HOLDS |
| D151 | Start Stage 0 (after housekeeping). | Coordinator message (the user): "Start Stage 0" | HOLDS |
| D152 | Stage 0 lane P (the user plays each mode) is the only lane that asks the user for time. Its timing is the user's call. | `plans/v2/00-plan-for-the-plan.md` Part 3, Lane P | HOLDS (plan; not yet run) |
| D153 | Planning files are written only under `plans/v2/`, each committed after each step. | `plans/v2/00-plan-for-the-plan.md` 1.4 and 1.6 | HOLDS |
| D154 | No generated assets of any kind in the finished game: models, sound and music (AI music such as ACE-Step included). | "Yes, all asset kinds" / "They plan order only" / "Screens out; 03-02 decides code" / "Let 11-02 ask it" (2c conflict round) | 2026-12-19 | `plans/v2/02-links.md` | HOLDS |
| D155 | Tickets about build order plan the order only; nothing is built before every ticket on the map is closed (D86 overtaken). OVERTAKEN by D159. | "Yes, all asset kinds" / "They plan order only" / "Screens out; 03-02 decides code" / "Let 11-02 ask it" (2c conflict round) | 2026-12-19 | `plans/v2/02-links.md` | HOLDS |
| D156 | Jail, Practice and Custom battle have no screens or music in 2.0; what happens to their code is ticket 03-02. | "Yes, all asset kinds" / "They plan order only" / "Screens out; 03-02 decides code" / "Let 11-02 ask it" (2c conflict round) | 2026-12-19 | `plans/v2/02-links.md` | HOLDS |
| D157 | Whether shelved gods' data stays parked on disk is a code question for 11-02 and 29-07, not a scope conflict. | "Yes, all asset kinds" / "They plan order only" / "Screens out; 03-02 decides code" / "Let 11-02 ask it" (2c conflict round) | 2026-12-19 | `plans/v2/02-links.md` | HOLDS |
| D158 | The user plays one run of each mode now (Lane P part 2), input only, and records the 06-02, 07-04 and 08-06 feel prototypes in the same sitting. | "Yes, play now" (council round answers) | 2026-12-19 | `plans/v2/03-council.md` | HOLDS |
| D159 | Build as we go: plan everything in depth, and build and playtest each piece as soon as its tickets and the tickets it needs are closed; playtests can reopen or change open tickets. Replaces R3-1 and D155. | "i just wanted to make a plan that outlined everything in depth and as we progressed through it and build and playtest as we dive in depth"; then "Build each piece when ready" (council round answers) | 2026-12-19 | `plans/v2/03-council.md` | HOLDS |
| D160 | Fewer sessions: batch the 34 earlier-decisions tickets, offer "keep as built" as option one, merge the sound and music tickets into about 6, generate the asset plan (branch 28) instead of grilling it. | "Yes, all four" (council round answers) | 2026-12-19 | `plans/v2/03-council.md` | HOLDS |
| D161 | Fold every map fix the council listed into the map (Stage 4). | "Yes, fold them all" (council round answers) | 2026-12-19 | `plans/v2/03-council.md` | HOLDS |
| D162 | PLAN.md approved; Stage 5 (working the map) starts in the order PLAN.md sets. | "Yes, approve it" | 2026-12-20 | `plans/v2/PLAN.md` | HOLDS |
| D163 | The 2.0 pillars, each a phrase plus a one-line test: (1) fluid and controlled movement; (2) attacks are detailed, physics-based and accurate (an enemy hit from the left moves to the left); (3) combat feels heavy; (4) big battles from the ground; (5) smooth and correct. | "Yes, close 01-02" (pillar words are the user's) | 2026-12-20 | `plans/v2/map/tickets/01-02` | HOLDS |

---

## Not counted as user decisions (Claude's suggestions or council advice, not accepted by the user)

- Wayfinder moveset tickets 03-07 marked "*(Claude's pick)*" (dash input, double jump, special, signature/ultimate specs). They are built (movesets MAP "Built (2026-12-05)") but are Claude's picks. Treated as OPEN until the user confirms.
- God titles other than the user's three (Warden of Winter, Lord of Beasts, etc., GodsGame DECISIONS line 391): Claude's suggestions.
- The 25% road speed (GodsGame DECISIONS line 366), the veterans item in the war chest (line 372), the healing gift values in the shrines section, the 1.5 wave ramp (D89 is user's, the exact mix is not).
- Council XI and Council X verdicts (docs/council; memory files): council advice. Accepted items are only those the user recorded (D86 is the one recorded lift).
- The 2026-12-18 audit's "ask the user before touching B1" etc.: a recommendation, not a decision.
- Demo ticket 02 "Claude's" roster numbers (4 gods, 16 races) that the user later changed on 2026-11-09 and 2026-11-16.

## Cross-source contradictions found while sorting (details in the paper trail, `00-state/L-paper-trail.md`)

- X-D3 knife key G vs V (D3).
- X-D22 map tool split (destruction-council) vs user keeps it (D22). OVERTAKEN.
- X-D23 no generated assets vs earlier generated-art decisions (D26, D29). OVERTAKEN by D23.
- X-D35 / D37 / D39 look: crisp pixel vs PS1 target vs arena dropped the filter. UNCLEAR, needs the user.
- X-D62 / D70 / D118 gods: Earth and Sand (movesets) vs titles and Stone (valley). CONTRADICTED.
- X-D90 / D91 field battle 500 vs 400. OVERTAKEN by the later user number.
- X-D7 backup push claim vs git state.

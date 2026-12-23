# How we make the 2.0 plan

Written 2026-12-19. Status: **approved by the user 2026-12-19** ("Yes, start housekeeping"). Housekeeping answers are in Part 2.

This is the plan for making the plan. The 2.0 overhaul touches everything, so before any 2.0 work starts we:
1. find out exactly where the game is today (**Stage 0**),
2. settle what 2.0 is (**Stage 1**),
3. chart every decision 2.0 needs, across every part of the game (**Stage 2**),
4. check that nothing in the repo or in any old plan was missed (**Stage 2b, 2c**),
5. have experts attack the plan (**Stage 3**),
6. fold their findings back in and write the one-page plan (**Stage 4**),
7. then work through the decision tickets one at a time (**Stage 5**), until nothing is left to decide before building.

Building 2.0 starts only after Stage 5 ends, or earlier only where the user says so.

---

## Part 1. Ground rules

### 1.1 No assumptions
Everything written in the plan is one of three kinds, and is labelled as such:
- **Fact:** something true about the repo, the game or the tools. Claude finds facts (with sub-agents where it saves time) and says where each one came from (file and line, commit, test output, screenshot). A fact nobody has checked is marked **unchecked**.
- **Decision:** something the user chose. Only the user makes decisions. Each one is recorded with the user's words, the date and where it was made.
- **Open:** anything else. Claude's suggestions are open questions with a recommendation, never decisions.

Claude never fills a gap with a guess. If a question can't be answered from the repo, it goes to the user. If Claude catches itself writing "probably" or "should be", that line becomes a fact to check or a question to ask.

### 1.2 How questions are asked
- Every question goes through the multiple-choice question box (at most 4 per box), with Claude's recommended answer first and marked, and an "Other" box for the user's own answer (user preference, 2026-11-27).
- Each question says what it decides, what hangs on it, and which facts it rests on, so it makes sense on its own.
- Questions are asked in **rounds**: only questions whose prerequisites are settled. A question that depends on an open one waits for a later round.
- No design or balance choice is made on the user's behalf, including small ones such as removing a mechanic or picking a number (user rule, 2026-12-04).
- Names are never invented, except for places. Gods go by titles (project rule).

### 1.3 Decisions already made (not asked again)
These come from earlier sessions and are listed in [00-sources.md](00-sources.md). Stage 0 checks the list is complete.
- The Arena Game is the one game, **Pantheon Valley 2.0**. The valley is a mode, and the arena's mechanics, assets and data win.
- Kept from the valley: Mount (X), Spyglass (Z), homing knife (V; G throws your weapon), bow/staff sidearm (C, wheel). Race actives dropped.
- Destruction: whole maps built from modular pieces, with environment and terrain destructible like Small Magic. 0.5 m blocks showing bricks on a 0.25 m grid. A sketch tool and a map tool, both part of the plan and of 2.0.
- No script-generated assets in the finished game, of any kind. Today's generated models stay until each one is replaced. Polyfork and free online models are allowed once their licences are checked. The user makes the modular pieces; tools only place them.
- Council XI gate: no real build work on the Small Magic overhaul or on real-level conversion until the playtest log shows three recorded runs to death. (Whether this gate still holds for 2.0 is a Stage 1 question.)

Any of these can be reopened, but only by the user.

### 1.4 Where everything lives
All planning files go in `plans/v2/` on the working branch:

| File or folder | What it holds | Made in |
|---|---|---|
| `00-plan-for-the-plan.md` | This document | now |
| `00-sources.md` | Every earlier plan, map, audit, note and decision | done (2026-12-19) |
| `00-state/` | One report per Stage 0 lane, plus `STATE.md`, the summary | Stage 0 |
| `00-decisions-ledger.md` | Every user decision ever made, with source, date and whether it still holds | Stage 0 |
| `01-brief.md` | What 2.0 is: goal, scope in and out, limits, stop rule | Stage 1 |
| `map/MAP.md` + `map/tickets/` | The 2.0 decision map and its tickets (local markdown tracker) | Stage 2 |
| `02-coverage.md` | The check that every part of the repo and every old plan has a home | Stage 2b |
| `02-links.md` | How the branches depend on each other, and conflicts found | Stage 2c |
| `03-council.md` | The expert council's findings | Stage 3 |
| `PLAN.md` | The one-page entry point | Stage 4 |

The old maps (`plans/wayfinder/MAP.md` and `plans/wayfinder/movesets/MAP.md`) stay where they are until Stage 1 decides whether they are replaced or absorbed.

### 1.5 Ticket format
Each ticket is one file in `map/tickets/`, sized to fit one session:
```
# <title>
Type: grilling | research | prototype | task      (HITL = with the user, AFK = Claude alone)
Branch: <which part of the game>
Status: open | claimed | closed | out of scope
Blocked by: <ticket titles>
Sources: <old tickets, plans, files this question comes from>

## Question
<the decision this ticket settles>

## Facts it rests on
<checked facts, each with where it came from>

## Resolution
<filled in when closed: the user's answer in their words, the date, and what it changes>
```

### 1.6 Working rules for every stage
- Every session reads `PLAN.md` (or this file before `PLAN.md` exists) and `00-decisions-ledger.md` first.
- Sub-agents that only read share the checkout. Anything that writes files gets its own worktree. No `git stash`, `checkout` or `reset` in a folder another session is using (lesson from 2026-11-28).
- Planning files are committed after each step, with the attribution line.
- Planning sessions change no game code. Stage 0's only code-adjacent work is running tests, the game and the harness, and reading.

---

## Part 2. Before Stage 0: housekeeping (each needs the user's OK)

These came up while drafting. Each one is a question, not a step Claude takes on its own.

| # | Item | Fact | Question for the user |
|---|---|---|---|
| H1 | Backup | `valley-mode` is 16+ commits past `origin/main` and has never been pushed. All of today's planning, the merge and the destruction plan exist only on this PC. | Push `valley-mode` to GitHub as a backup branch (no merge)? |
| H2 | CLAUDE.md | Says the valley code was removed on 2026-11-19, which the merge made untrue. Every new session reads it. | Update CLAUDE.md to describe 2.0 as it stands? |
| H3 | Old branches | About 10 leftover worktree branches, plus `claude/destruction-council-5ebeb3` (an outdated map-tool split) and `claude/festive-meitner-b5a1be` (7 field battle commits, maybe already merged under other hashes). | Clean up after Stage 0 checks what each one holds? |
| H4 | Working branch | Planning happens on `valley-mode`. Whether it merges into `main` is a Stage 1 question. | Keep planning on `valley-mode` until then? |

**Answers (user, 2026-12-19):**
- H1: push it. Done: `valley-mode` is on GitHub (`origin/valley-mode`), tracking set; `main` untouched.
- H2: rewrite CLAUDE.md **after Stage 0**, in one go, from the full picture. Until then it is known to be out of date on the valley.
- H3: clean up **after Stage 0** lane M checks what each branch holds; the user picks from that list. Nothing is deleted before.
- H4: planning stays on `valley-mode`.

---

## Part 3. Stage 0: where we are today

**Goal:** a complete, checked picture of the game as it is, so that no later question rests on a guess. No questions to the user except Lane P (playing) and anything Lane L can't settle.

**How:** read-only sub-agents run the lanes in parallel, each writing one report to `00-state/`. Claude spot-checks the riskiest claims in each report, as the 2026-12-18 audit did, and marks each claim checked or unchecked. Lanes that run the game (A, I, P) go one at a time, so test runs don't collide.

### The lanes

**A. Build and test health**
- Run `tools\run_tests.bat` on `valley-mode` from a clean import. Record pass and fail counts, time, warnings and flaky tests (`test_tutorial` is known flaky).
- Check that every test in the runner's hand list exists and every test file is listed.
- List the hand-run scenes in `game/tests` (clip_probe, *_shots, retarget_*, fx_preview, art_checklist, anim_library) and what each one does.
- Check the Godot gotchas: the import step, idling on a parse error, `.import` churn.
- Check that the game exports for Windows with today's presets.

**B. Code inventory**
- Every script folder (arena, autoload, combat, enemies, flow, player, progression, run, ui, valley, visual, world): what each system does, how big it is, what it talks to, and whether it's arena, valley or shared code.
- The `# ---- from Pantheon Valley` sections in shared scripts.
- Feel numbers outside `combat_tuning.tres` (the 2026-12-18 council counted about 80).
- Dead code and duplicates from the audits: which are still there.
- Update or replace `CODE_MAP.md` and `ARCHITECTURE.md` drafts as inputs (not as decisions).

**C. Game data**
- Every table in `game/data` (20 files): what it holds, which code reads it, which columns nothing reads, and which rows are shelved.
- Arena and valley rows side by side: where they clash, and what "arena wins" did to each.
- Where design notes are mixed in with data.

**D. Modes, scenes and flow**
- Every scene (start menu, endless, tutorial, test, field battle, gladiator, museum, jail, valley, run director, main): how you reach it, what's in it, whether it works, and how it ends.
- The full screen flow from launch to quit for each mode, saves included.
- What each mode teaches, scores, saves and logs.

**E. Gameplay systems, as the player meets them**
For each system, record what it does today, its controls, its tuning numbers, its tests and its known bugs:
- movement (walk, run, jump, double jump, dash, dodge, slide), camera (first and third person, lock-on), stamina, health
- attacks per weapon, combos, Cleave, lunges, hit-stop, knockback, grabbing and throwing, the chain
- weapons and weapon classes, fists, sidearms, the homing knife, pickups, weapon racks
- gods, abilities, signatures, specials, ultimates, rides, godly gifts and duo gifts
- elements, status effects, element reactions
- enemies by type, their AI, the crowd director, tokens, waves and the wave ramp, bosses, the Colossus
- friendly units, teams, the field battle army, morale and routs
- levelling, level-up offers, starting options, any meta progression
- traversal (climbing, ledges, swimming, gliding, the mount, the spyglass)
- destruction today (breakables, Cleave on structures, the building slicer)
- the valley: regions, encounters, champions, tribes, camps, the home base, villages, the run

**F. Art and assets**
- Every model, by source folder (`own`, `free`, `kaykit`, `quaternius`, `human`, `fx`, `gen`) and by kind (people, creatures, weapons, props, buildings, plants, effects). Counts, triangle ranges, texture sizes, rigs.
- Licence and credit for every model not made by the user or a script. Anything without a clear licence is flagged.
- Which models are script-generated, and therefore stand-ins under the no-generated-assets rule. Which scripts make them (`tools/blender/make_*.py`, `build_model.py`, `build_monster.py`, Sculta).
- Style consistency: side-by-side renders of each kind of asset from each source, at the same scale, light and camera, so the user can see where the styles clash. Proportions, palette, detail level, texture style, outline or no outline.
- The Sculta and Polyfork reviews: what the user picked, what's done, and what's blocked (the Round 3 weapon rebuild needs the missing Sculta compiler).

**G. Animation**
- The rig or rigs in use, retargeting (KayKit, Quaternius UAL, Mixamo, human), every clip and where it's used.
- Missing clips (stagger, knockdown and the others named in ticket 12), the stretch fix, IK.
- Non-human rigs: beasts, birds, creatures, the Colossus.

**H. Materials, shaders, lighting, effects**
- Every shader (`game/shaders`, 10 files) and material: what uses it, its cost.
- Lighting, sky, environment, fog, colour grade, the retro filter (off), per scene.
- Effects: particles, decals, blood, damage numbers, trails, element effects. What is placeholder.
- Effect costs from the audits (uncapped damage numbers and blood, meshes built per call).

**I. Performance**
- Frame times from the 2026-12-18 baseline, re-run on today's code: 40 enemies, field battle at 500 and 498 soldiers, the valley.
- Where the frame time goes, and rendered numbers (not only headless) if a run with the window is possible.
- The machine it was measured on.

**J. Audio**
- Every sound file (today: Kenney packs), what plays it, the bus layout, volume settings.
- What has no sound at all. Music: none. Council XI asked for impact sounds first.

**K. UI and controls**
- Every screen and HUD element, what it shows, and how it updates.
- Every input action, its keys, rebinding, gamepad support, the F1 help, debug keys and whether release builds hide them.
- Settings that exist today (graphics, audio, controls).

**L. Plans and decisions (the paper trail)**
- Read every source in `00-sources.md`, including the Pantheon Valley repo's 13 planning docs and DECISIONS.md.
- Sort every item into **fixed** (a user decision), **open** (becomes a ticket) or **stale** (overtaken, with what overtook it).
- Build `00-decisions-ledger.md`: every user decision, with the user's words where they exist, the date, the source and whether it still holds. Memories count as sources.
- List every old ticket (demo map 01–42, moveset map 01–08) with its state.
- List every contradiction found between sources, for Stage 1.

**M. Branches, worktrees and tools**
- What each branch and worktree holds that `valley-mode` doesn't (by content, not by hash).
- Tools: the Blender scripts, Sculta (and the missing compiler), `fit_polyfork.py`, the level planner, the agent harness (`cli-anything-arena`), `play.bat`, `open_editor.bat`. What works, what's broken, what's missing.
- The GodsGame repo: what's left in it that isn't here.

**N. Bugs and risks**
- One list of every known bug: audit swarm B1–B16, both 12-19 audits, the open questions in HANDOFF.md, the flaky test. Each marked confirmed, refuted or unchecked, with a test that fails on today's code wherever one can be written.
- Crash risks and freed-node risks still open.

**O. Playtest record**
- What the playtest log holds today: runs started, deaths, run lengths, modes. Whether the Council XI gate is met.

**P. Playing it (with the user)**
- The one hands-on lane. Two parts:
  1. Claude drives each mode through the agent harness and takes screenshots and short recordings, so the user can see every mode as it is today. Anything that crashes or looks broken goes into Lane N.
  2. The user plays each mode for a short session (suggested: 3 endless runs to death, one tutorial, one valley run, one field battle) and writes down, in their own words, what feels good, what feels bad and what's missing. Claude turns the notes into a list. No fixes.
- This is the only lane that asks something of the user. Its timing is the user's call.

### Stage 0 output
- `00-state/STATE.md`: one page per area, then the gaps list (things nothing covers today), the contradictions list, and the "unchecked" list.
- The user reads it and says whether it's right. Corrections go in before Stage 1. **Stage 0 ends with the user's yes.**

---

## Part 4. Stage 1: what 2.0 is (grilling)

**Goal:** `01-brief.md`, the destination every later question points at. Questions come in rounds; each round only holds questions whose prerequisites are settled. The list below is the starting set of question areas, not answers.

### Round 1 candidates (the trunk)
1. **Why 2.0 exists:** learning project, a game to release, a test bed for another game, or a mix, and which one wins when they conflict.
2. **What "done" means for 2.0:** a release (where, free or paid), a demo, a vertical slice, a personal milestone.
3. **Who it's for:** the user, friends, itch.io players, a wider audience.
4. **Name:** keep "Pantheon Valley 2.0", "Arena Game", or something else (the user's choice; Claude proposes none).
5. **What the overhaul means:** for each area of the game, keep, rework or rebuild. (One question per area comes later; this one asks whether anything is off limits.)
6. **Time and pace:** how many hours a week, any deadline, how long planning may take before building starts.
7. **The user's own role:** which parts the user makes (models, pieces, sounds, levels, writing), and which Claude does.

### Later rounds (each waits on round 1)
8. Which modes are in 2.0: Endless, Tutorial, Valley, Field Battle, Jail, Museum, Gladiator, Test. Which is the front door.
9. What happens to the old demo map and the moveset map: replaced, absorbed, or kept as a branch.
10. Whether the Council XI gate still holds, is changed, or is dropped for 2.0.
11. Whether `valley-mode` merges into `main` before 2.0 work, and how branches work from then on.
12. What happens to the GodsGame repo: archive, keep as a reference, or keep developing.
13. Platforms and input: Windows only or more; keyboard and mouse, gamepad, both; minimum hardware.
14. What's ruled out of 2.0 on purpose (candidates to ask about: multiplayer, translation, consoles, mobile, Steam).
15. The stop rule: which branches must be fully decided before building starts, and which can be decided while building.
16. How often the plan is reviewed once building starts.
17. What the user worries about most.

### Stage 1 output
`01-brief.md`: destination, why, who, scope in, scope out, limits, the user's role, the stop rule, the review rhythm, decisions made, open worries. **Stage 1 ends with the user's yes on the brief.**

---

## Part 5. Stage 2: the map of every decision

**Goal:** a ticket for every decision 2.0 needs, sorted by what blocks what. Per the wayfinder skill: a breadth-first grilling across all branches, then the map, then tickets, then blocking links, then research agents.

### 5.1 Branches (the parts of the game)
This is the proposed starting list. Stage 1 may merge, split, add or cut branches. Each branch lists its known inputs (old plans and tickets) and the kind of questions it holds. **The questions shown are examples of what gets asked, not answers.**

**Direction**
1. **Vision and pillars.** The 3–5 things 2.0 must be, what it is not, the one-line pitch, the games it's compared to. *Inputs:* the old demo destination, the field battle vision, Council XI.
2. **World, setting and tone.** The mythology, what the gods are, why you fight, how serious or playful it is, how much story (none, text, scenes). The naming rules. *Inputs:* gods.json, races.json, CLAUDE.md naming rule.

**Structure**
3. **Modes and flow.** Which modes, the front door, how modes connect, the start menu, the run structure in each mode. *Inputs:* PANTHEON_MERGE_PLAN, ticket 06 (run loop).
4. **Progression and meta.** Levelling, level-up offers, starting options, godly gifts, unlocks between runs (ruled out in the old map, open again for 2.0), saves. *Inputs:* level_up_options.json, starting_options.json, godly_gifts.json, the valley's run and save code.
5. **Score, failure and endings.** Death, the run recap, score, high scores, achievements, what ends a valley run. *Inputs:* the 19b audit's recap question.

**The player**
6. **Movement and traversal.** Walk, run, jump, double jump, dash, dodge, slide, climb, ledges, swim, glide, the mount. *Inputs:* moveset map tickets 04–05, ticket 31 (movement feel), the 19b jump-clip question.
7. **Camera.** First or third person (Council XI left this open), distance, lock-on, how it behaves in crowds and destruction.
8. **Core combat.** Attacks, combos, stamina, hit feel, hit-stop, knockback, Cleave, lunges, grabs, throws, the chain, blocking and parrying (if any), friendly fire. *Inputs:* ticket 05 (combat feel gaps), tickets 22–24, COMBAT_FEEL_PLAN (GodsGame).
9. **Weapon classes and movesets.** Which classes, what makes each one different, sidearms, the homing knife, pickups, racks, fists. *Inputs:* weapons.json, the Sculta picks, RACE_WEAPONS (GodsGame).
10. **Gods and magic.** The gods (by title), their kits: abilities, signatures, specials, ultimates, rides. *Inputs:* the moveset map, tickets 10 and 32–35, plans/small-magic-overhaul research/spells.md, MAGIC_EFFECTS (GodsGame).
11. **Elements and status effects.** Which elements, reactions, statuses, the rules for stacking. *Inputs:* status_effects.json, audit bugs B2–B4.
12. **Races and the player's look.** Whether races exist in 2.0 and what they do, the elemental avatar, character choice, cosmetics. *Inputs:* ticket 08, races.json, RACE_REFERENCES (GodsGame).

**The opposition and allies**
13. **Enemies and AI.** The roster, what each one does, how they think, crowd tokens, how they read from inside a melee. *Inputs:* tickets 02 and 09, barbarians_beasts.json, evil_tribe.json, audit bug B13.
14. **Waves, encounters and bosses.** The wave ramp and mix, encounters in the valley, bosses, the Colossus. *Inputs:* encounters.json, the baseline wave table, audit bug B1.
15. **Allies, factions and armies.** Friendly units, teams, villagers, the field battle: regiments, formations, morale, routs, battles decided at range. *Inputs:* the field battle vision, army_units.json, tribe_members.json, `claude/festive-meitner-b5a1be`.

**The world**
16. **Levels and maps.** Which maps exist (the Colosseum, the valley, field battle maps, others), what each is for, its size, its layout. *Inputs:* level_planner.html, valley_regions.json, ticket 20.
17. **Valley mode content.** Regions, encounters, champions, tribes, camps, the home base, villages, how a valley run plays. *Inputs:* champions.json, barbarian_camps.json, home_base_buildings.json, valley_regions.json, DECISIONS.md (GodsGame).
18. **Destruction and modular building.** The final destruction plan (d98ac82). Its "For the 2.0 plan" section is the entry point. Its 15 open section-9 questions become tickets. The map tool's open questions (one editor plugin with the sketch tool or separate; navigation rebuild) too. *Inputs:* plans/modular-destruction, tickets 15–21 and 36.
19. **Nature and environment.** Terrain, plants, trees, water, rocks, sand, digging. *Inputs:* SAND_FX_PLAN, ticket 28, the destruction plan's terrain and plant sections.

**Look and sound**
20. **Art direction and the style guide.** One style for everything: proportions, palette, detail level, texture style, how stand-ins and free models fit. *Inputs:* the Sculta style_ref, ART_SWAP and TEXTURES (GodsGame), Lane F renders.
21. **Characters, creatures and animation.** Rigs, clip sources, missing clips, non-human rigs, IK, ragdolls. *Inputs:* tickets 12–14, docs/archive/MAGIC_ANIMATIONS.md, the 19b stretch-fix question.
22. **Materials, shaders, lighting and atmosphere.** Materials, the colour grade, sky, weather, time of day, fog, the retro filter. *Inputs:* ticket 26 (warm grade), the shaders folder.
23. **Visual effects.** Spell effects, hit effects, blood, damage numbers, trails, particles, and their budgets. *Inputs:* tickets 11, 25, 27, 29, 40.
24. **Sound effects.** Hits, footsteps, spells, enemies, destruction, the crowd, UI sounds. *Inputs:* ticket 30, Council XI.
25. **Music and voice.** Whether there's music, its style, where it plays, how it reacts to combat; voices or barks.
26. **UI, HUD and menus.** Every screen, the HUD, the pause menu, loading screens, settings, accessibility (text size, colour-blind modes, screen shake toggle).
27. **Controls and input.** Keyboard and mouse, gamepad, rebinding, help, debug keys.

**Making it**
28. **Asset production plan.** The full list of models, pieces, textures and sounds 2.0 needs; who makes each (the user, Polyfork, free sources); in what order; the Blender-to-Godot route; naming; licences and credits. The user's modular pieces sit on the critical path (no-generated-assets rule). *Inputs:* Lane F, the destruction plan's kit list, the blocked Round 3 weapon rebuild.
29. **Code architecture and health.** What to rebuild, split or keep; the arena and valley code side by side; data formats; feel numbers into `combat_tuning.tres`; the bug list from Lane N. *Inputs:* the audits, the council, the lean list.
30. **Testing and quality.** What the test suites must cover, flaky tests, hand-run scenes, the harness, how feel is checked (the suite can't judge it).
31. **Performance budgets.** Frame budgets per mode, enemy and soldier counts, destruction piece counts, effect caps, target hardware. *Inputs:* Lane I, tickets 17 and 41.
32. **Tools.** The sketch tool, the map tool, the level planner, Sculta and its missing compiler, the Blender scripts, the harness, the feel lab (ticket 42).
33. **Production and workflow.** Milestones, how sessions and worktrees are used, branch rules, how plans stay current, how the user's time is used.
34. **Playtesting and logging.** What gets logged, who plays, how notes become tickets, the Council XI rule.
35. **Release.** Export, store page, screenshots, trailer, credits, licences, price, name check. (Only if Stage 1 says 2.0 ships.)
36. **The user's learning path.** Which Godot and Blender skills each part of the work needs, and lessons to go with them. (Only if Stage 1 says learning is a goal.)

**To be ruled in or out explicitly (Stage 1 or here):** multiplayer, translation, consoles and Steam Deck, mobile, mod support, Pantheon Valley as its own game again.

### 5.2 How the map is charted
1. **Breadth-first grilling:** one or two rounds across all branches, asking only the top question of each (does this branch exist in 2.0, and how far does the overhaul go here: keep, rework or rebuild).
2. **Write the map** (`map/MAP.md`): destination from the brief, notes, decisions so far, the fog ("not yet specified" per branch), out of scope.
3. **Write the tickets** that can be stated sharply now. Old open tickets and the destruction plan's open questions come in as tickets, linked to their source, so no question is asked twice.
4. **Wire blocking** in a second pass. Examples: the style guide blocks the destruction kit, the asset list and effects; core combat blocks weapon classes; the mode list blocks levels.
5. **Start research agents** for every research ticket, in parallel, each in its own context. Their findings are linked from the ticket.

---

## Part 6. Stage 2b and 2c: nothing missed, nothing clashing

### 2b. Coverage check (`02-coverage.md`)
A mechanical check, not a judgement. Every item below gets pinned to at least one branch or ticket, or is marked out of scope with a reason:
- every script folder and every script over 300 lines
- every scene
- every data table (and every column that something reads)
- every asset folder and asset kind
- every shader
- every input action
- every line in `00-sources.md`
- every old ticket (demo map 01–42, moveset map 01–08)
- every entry in `00-decisions-ledger.md`
- every bug in Lane N
- every item in Stage 0's gaps list
- every Pantheon Valley planning doc

Anything left over is a gap: it becomes a ticket, fog, or an out-of-scope line. The check is rerun whenever the map changes shape.

### 2c. Links and conflicts (`02-links.md`)
- A table of which branch decides something another branch needs (for example, the style guide feeds the destruction kit, UI, effects and creatures; the camera feeds combat, UI and destruction readability).
- Conflicts between decisions in different branches, each put to the user.
- Checks that every branch's tickets fit the brief's scope and limits.

---

## Part 7. Stage 3: the expert council

**Goal:** experts attack the map before the user spends time working through it.

Proposed seats (the user can add, swap or drop seats before it runs):
1. **Action-combat designer** (melee feel, third-person brawlers, horde games)
2. **Art director / technical artist** (one style across mixed asset sources, modular kits)
3. **Godot engine programmer** (Godot 4.7, Jolt, performance, the code's shape)
4. **Audio designer** (a game with no sound yet: what first, what matters most)
5. **Level and encounter designer** (arenas, open valley, army battles, destruction as gameplay)
6. **UI/UX and accessibility designer**
7. **Playtester / player's eye** (what a first-time player meets)
8. **Producer** (scope against the user's time; what to cut, what order)
9. **Skeptic** (argues 2.0 should be smaller, later, or not an overhaul)

Each one gets the brief, the map, the coverage check and the links file, and returns: top risks, missing or wrong decisions, assumptions they'd challenge, recommendations, what they'd rule out. Under 600 words each. They run in parallel, as separate agents (not passes in one session, which the destruction council noted made its advisors less independent).

Output: `03-council.md`: consensus, dissents (each side stated fairly, with Claude's recommendation), ranked risks with mitigations, a note per seat.

---

## Part 8. Stage 4: fold it back in

1. Every dissent, and every council finding that would change a user decision, goes to the user as a question round.
2. The map is updated: new tickets, new fog, out-of-scope lines, edits to tickets the answers changed. The coverage check is rerun.
3. `PLAN.md` is written: destination, scope, key decisions, top risks and mitigations, the frontier (what to settle next, in order), and links to everything else.
4. **Stage 4 ends with the user's yes on `PLAN.md`.**

---

## Part 9. Stage 5: working through the map

- One decision ticket per session (research tickets can run in parallel). Each session reads `PLAN.md`, the ledger and the map, claims its ticket, settles it with the user, records the answer, and updates the map.
- The frontier order comes from the blocking links and the stop rule in the brief.
- Every few tickets (the brief sets how many), a short check: is the map still pointing at the destination, has anything gone stale, does the coverage check still pass.
- **Planning is done** when every ticket the stop rule says must be decided before building is closed, and the user agrees. Then 2.0 building starts from `PLAN.md`, in the order it sets.

---

## Part 10. Risks to the planning itself

| Risk | Why it matters | What we do |
|---|---|---|
| Too many questions | 36 branches could mean well over 100 tickets; fatigue leads to rushed answers | Rounds of at most 4–12 questions; the stop rule from Stage 1; branches ruled out early stay out |
| Plans go stale while planning | Other sessions keep changing the repo | The ledger and sources list are updated when another session reports; Stage 0 facts carry the commit they were checked at |
| Parallel sessions collide | Happened on 2026-11-28 | Writers get their own worktree; one test run at a time |
| Claude's suggestions become decisions by default | The user said "make no assumptions" | Suggestions are always labelled open; only the user's words close a ticket |
| Planning never ends | Planning is easier than building | The stop rule, and the user can call building at any time |
| The plan misses something | The user asked for everything | The coverage check (2b) is mechanical and rerun; the council adds a second view; the gaps list from Stage 0 is checked off |
| Work is lost | `valley-mode` was not backed up | Housekeeping H1 (pushed 2026-12-19). Open: whether to push after every planning step |

---

## Part 11. What the user decides before anything starts

1. Is this plan for the plan right, or what changes?
2. Housekeeping H1–H4 (backup push, CLAUDE.md, old branches, working branch).
3. Can Stage 0 start now (it asks nothing of the user except Lane P)?
4. When to do Lane P (playing each mode and writing notes).
5. The council seats (can wait until Stage 3).

Everything else in here is asked in its own stage.

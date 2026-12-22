# Council transcript, 2026-12-18: the review pass

Report: https://claude.ai/artifact/GDD4TowGvQATk8yiMx2DTD (also `docs/archive/council/council-report-2026-12-18.html`).
Inputs: the seven-auditor swarm, merged in `docs/archive/council/audit-swarm-2026-12-18.md`.

## Original question (verbatim)
> run a swarm of audits. i want to try to create a council that works over the question of the most comprehensive review that fixes bugs, inconsistencies but also looks to create the cleanest, smallest most optimized code

## Framed question
What is the most comprehensive review-and-fix pass for this repo: one that fixes bugs and inconsistencies, and also leaves the code the cleanest, smallest and most optimized it can be? What should be fixed, in what order, how should it be verified, what must go to the user as a decision, and how should the work be split?
Context given: solo hobby Godot 4.7 game, ~23,000 lines of GDScript, 1,108 headless checks in ~37 s, all passing. Project rules: tests after every change, a test per new system, feel numbers in combat_tuning.tres, commit per working step, smallest complete change, ask the user before any design or balance choice. Parallel sessions in separate worktrees. Council XI (2026-12-11): the arena is the main game; freeze features, add sound, log every run, play three runs to death. Seven read-only auditors; most findings unverified; the two strongest-sounding claims checked were false. Stakes: a big cleanup can break hand-tuned feel or silently change balance; too small a pass leaves real bugs.

## Outsider version
The user's words above, plus the merged findings file. Nothing else.

## Advisor responses

### The Contrarian
Fatal flaw: the audit is mostly unverified, and the two claims that were checked were both wrong (R1, R2). Treat the 11 UNVERIFIED bugs as suspects until each has a failing test. Fixing them unreproduced means churn, and some "bugs" may be tuning the user chose on purpose.

B1 is not a bug. It changes every wave's enemy mix, so it is a balance call. Ask the user before touching it, as the memory file requires. The same goes for B5, B6 and B9, which change player feel.

The cleanup payoff is small. The lean total is about -150 GDScript lines out of roughly 23,000 (under 1%). The JSON cuts are unread columns, found by search, so a column may be waiting for a future design. Hand-run scenes are the user's call, not the auditors'.

Moving the ~80 hard-coded numbers into combat_tuning.tres is net zero in lines, and the Inspector values may differ from the constants. Use a test that asserts the resource values equal the old constants so nothing shifts silently.

Per-frame allocation fixes (_snake_tube, find_bone per frame) change timing and memory behaviour, and the test suite cannot judge feel. These need a play check by the user.

Parallel worktrees will collide. player.gd, enemy.gd and spells.gd are touched by most findings, so split by file ownership, not audit area.

Order: crash risks first (null guards, freed-node checks), then reproduced bugs with tests, then dedup, then tuning moves, then deletions last with the user's sign-off.

POSITION: Fix only crash risks and test-proven bugs; cleanup is small payoff, high feel risk.

### The First Principles Thinker
The question is the wrong one. "Most comprehensive, cleanest, smallest, most optimized" are three goals that fight each other, and the arena's real job is to show whether combat feel works before the next run to death. Cleanliness is only worth paying for where it protects that.

What the audit actually supports: the findings file is mostly UNVERIFIED, and both spot-checked strong claims (R1, R2) were false. So the first step is verifying, not fixing. Each UNVERIFIED item becomes a yes/no test on the real code before any edit.

Fix order, by what changes play or crashes:
1. Crash risks (status_effects null parent, magma after free, far_crowd divide by zero, element_fx null SpriteFrames). These are cheap and safe.
2. Verified bugs that the user would notice in play (B5, B6, B7, B14 determinism). Each gets a test.
3. Scale hazards only if a run actually stutters (per-hit Label3D, blood per frame). Measure first.
4. Cleanup last, and only deletions the code proves unused (races.json columns, dead branches). Skip the 80 hard-coded numbers for now: moving them is net zero in lines and carries no gain while the feel is still being tuned.

Must go to the user as decisions, not done on my own: B1 (wave composition is a balance call), B2 (whether thorns/drain should exist at all), the hand-run scenes in game/tests (delete or keep), and whether B3/B4 behaviour is intended.

Verification: run_tests.bat after every commit, plus three headless or hand runs to death before and after any change touching combat numbers, so balance drift is visible.

Split: one session for crash risks and verified bugs, one for test gaps, one for cleanup. Cleanup merges last so it cannot hide a behaviour change.

POSITION: Verify first, fix only what changes play, and treat cleanup as optional.

### The Expansionist
Your upside is the ~80 hard-coded feel numbers, and the review should treat them as the main prize, not a cleanup chore. The arena exists to tune combat feel for Pantheon Valley, so every number pulled into combat_tuning.tres turns the arena into a real tuning lab. The line count is almost irrelevant next to that. The cli-anything-arena harness (commits e5aefb3 and 27e0497) already reads and writes tuning from the command line, so once the numbers are exported, the user can sweep feel values from a script and see the results in the test log. That is the adjacent opportunity nobody else is naming.

The second big lever is test coverage. The runner's hand-kept list of about 120 names means a forgotten test silently never runs. Generating that list from the test files turns 1,108 checks into a trustworthy gate, and it makes the "no test" rows (status rules, Ignite and Ice, token refusal) cheap to add afterward.

The third is B1. Fixing the wave-composition ordering is a balance call, but the fix can ship as a data table in JSON, with the current order as the default. The user then picks the mix by editing a file rather than by reading code. That turns a bug report into a tuning surface.

Finally, the hand-run scenes in game/tests (shot previews, clip probes) are a visual-check toolkit. If the user says which ones are still used, the survivors can become headless screenshot checks, which the test gate could run on every change.

POSITION: Make every tunable number data-driven and generate the test list; the rest follows.

### The Outsider
Reading this cold, the file is mostly a list of IDs and file paths. Items like "B1", "Ponytail", "tuning.tres" and "the RunRng replay rule" only make sense if you already know the project. Before any fix pass, someone needs a one-line gloss for each category.

The biggest problem is that the file mixes three kinds of work that do not belong in one pass. Bug fixes change behavior. Deletions shrink the code. The rule-break move of about 80 numbers into tuning.tres is line-neutral and only adds churn. A pass that is "most comprehensive" and "smallest" at the same time will be pulled in two directions, so the doc should split them.

Most of the bug list is not verified. Of the B-items, 12 are marked UNVERIFIED or PLAUSIBLE and only 2 are CONFIRMED. Fixing those before checking each one means some fixes will target behavior that is not broken. Verify first, then fix.

Some items cannot be decided by a reviewer. B1 changes wave balance, and the doc itself says it is a balance call. The hand-run scene deletions (about -600 lines) need the user to say which scenes they still use. Those should go to the user as questions, not as work items.

Suggested order: verify the UNVERIFIED list with a failing test each, fix confirmed crashes and freed-node risks, then remove dead code, then tune the rule breaks last. Each step should run tools\run_tests.bat, as the project requires.

The "Lean total" figures are estimates and nothing in the file checks them after the change.

POSITION: Verify the unverified bugs first, then fix crashes, then delete dead code.

### The Executor
Monday morning, the first concrete step is: run the four lanes below as separate worktrees, starting with the lane that needs no decisions.

Lane A, crashes and determinism (start here). Null guards for the four risks (status_effects.gd:110/117, spells.gd magma, element_fx.gd:375, far_crowd.gd:245). Replace the global randi() in enemy.gd:239 with RunRng (B14, confirmed). Each guard gets a test that calls the path with a null or freed input. Small, low risk, no feel change.

Lane B, lean cleanup. Delete the dead branches and unused params, and merge the duplicates. Before any JSON column goes, grep for readers. Do not touch the hand-run scenes: the user must say which are still used.

Lane C, tuning move. Move the ~80 hard-coded numbers into combat_tuning.tres with values copied exactly. The test asserts each value is unchanged. This is the step that can silently change feel, so run it after Lane B, since both touch enemy.gd and player.gd.

Lane D, bug fixes. Each UNVERIFIED bug gets a failing repro test first, and is fixed only if the test fails on current code. Skip anything the test cannot reproduce.

Ask the user before touching: B1 (wave composition is a balance call), B2 (are the unimplemented statuses meant to exist), B3/B4/B5/B6 (these change how combat plays, so confirm the intended behavior first), and the hand-run scenes.

Verification: run_tests.bat after every commit, plus one manual run of the Play mode to the user's three-death check. Refuted items R1 and R2 stay closed.

Fatal flaw: Lane C and Lane D both edit player.gd and enemy.gd, so merge conflicts are likely. Merge in order A, B, C, D.

POSITION: Start Lane A now, and get the balance and feel decisions from the user before Lanes C and D.

## Peer reviews
Anonymization mapping: A = Executor, B = Outsider, C = Contrarian, D = Expansionist, E = First Principles.

1. STRONGEST: C; BLIND SPOT: E. C orders work by risk, splits by file ownership, and guards the tuning move with a value test. E skips the ~80 numbers despite the project rule and calls cleanup optional though the user asked for it. All missed: profiling baseline, a definition of done, unchecked line estimates, the untracked audit file and the need for a pinned base commit.
2. STRONGEST: A; BLIND SPOT: D. A is an ordered, mergeable plan with named collisions. D makes a reserved balance choice (a JSON table for B1) and ignores crashes and verification. All missed: baseline, stop rule, Godot hazards (parse-error idle, class_name import step), fail-before/pass-after as the bar for done.
3. STRONGEST: A; BLIND SPOT: D. A is the most actionable. D pushes balance-adjacent work ahead of verification and ranks test-list generation above crash fixes. All missed: a baseline (test count, frame times, fixed-seed run) and the dirty working tree.
4. STRONGEST: E; BLIND SPOT: D. E names the core tension and ranks by play and crash impact. D ignores the verification gap and decides balance without sign-off. All missed: a baseline (seeded traces, per-wave spawn counts), the dirty tree, unchecked 1,108 and -150 figures, possible double counting across audits.
5. STRONGEST: A; BLIND SPOT: D. A starts with the no-decision lane and sets a merge order. D never weighs the feel risk of the tuning move and adds a B1 data table without asking. All missed: a baseline (seeded RunRng outcomes and frame times), and whether it is taken from committed main or the dirty tree.

## Vote tally
Strongest: Executor 3, Contrarian 1, First Principles 1. Biggest blind spot: Expansionist 4, First Principles 1.

## Chairman's synthesis
(Written in the main session from all of the above.)

### Where the Council Agrees
Verify before fixing: an unverified bug is fixed only once a test fails on today's code. Crash guards and the RunRng fix come first; they change nothing you feel. These go to the user: B1 wave mix, B2 thorns and drain, B3/B4 intent, the feel changes B5/B6/B9, and the hand-run scenes. Deletions merge last and are grep-proven. Tests after every commit, plus play runs to death, since the suite can't judge feel.

### Where the Council Clashes
The ~80 feel numbers: the main prize (Expansionist) versus churn to skip (First Principles, Outsider) versus moving them behind a value-equality test (Executor, Contrarian). Cleanup value: under 1% of lines and optional, versus the user's explicit ask for the cleanest code. The split: by audit area versus by file ownership.

### Blind Spots the Council Caught
No baseline (4 of 5 reviewers). A dirty working tree, so a pinned base commit is needed. No stop rule. Godot traps in each worktree (import step, parse-error idle). Unchecked lean estimates, and possible double counting across the audits.

### The Recommendation
One pass split by file ownership, from a clean pinned commit, starting with a baseline. Lanes: A, crash guards and RunRng; B, a failing test for each unverified bug, fixing only what fails and isn't a feel call; C, the tuning move behind a value-equality test (sided with the Executor and the Contrarian, because the project rule makes it part of "comprehensive" and the test removes the risk); D, grep-proven deletions and duplicate merges last. Merge order A, B, C, D. Done = every finding fixed with a test, refuted, or parked as a user decision.

### The One Thing to Do First
Record a baseline from a clean commit: the test count, line count, a seeded per-wave spawn list, and frame times for the 40-enemy test. Then start Lane A.

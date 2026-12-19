# Seat 3: Godot engine programmer

Checked against the map files, the code (grep, line counts), `game/project.godot` and the Stage 0 lane reports. Items I could not check are marked **unchecked**.

## 1. Top risks

1. **Destruction cost is unmeasured, and the bench has no target yet.** Ticket 18-21 (the bench) has no blockers, yet it judges "60 fps on the user's PC" before 31-02 (target machine) and 31-03 (frame budget per mode) are settled. Mitigation: block 18-21 on 31-02 and 31-03, and record the machine with every number. No published Jolt body count at 60 fps exists (18-15), so the bench is the only real answer.
2. **Debris cannot hit enemies, and the fix lands in the two biggest files.** Breakables use mask `0b001` (ground only, `combat/breakable.gd:117`, `:315`); chunks too (`combat/vfx.gd:203`). Fixing 18-03 and 18-18 touches `enemy.gd` (2,052 lines) and `player.gd` (2,171 lines). Mitigation: settle 29-02 (split policy) before 18-03 or 18-18 start, and split the hit and death code first.
3. **Per-hit cost has no cap.** One Label3D and tween per hit (`combat/vfx.gd:58`), and blood per hit with no budget (SCALE-1, SCALE-2). Destruction adds more of the same. Mitigation: run 31-05 (measure hot spots) before 31-06 (caps), so numbers come before limits.

## 2. Missing or wrong decisions

- **18-21** has "Blocked by: none". It should wait for 31-02 and 31-03.
- **31-10** (windowed frame test) overlaps 18-21, which is a rendered 1080p run. Decide once: the bench is the windowed test, and 31-10 covers only the valley.
- **31-11** (debris and rubble caps) repeats the cap question in 18-19 and 18-20 ("one master budget"). Merge into one ticket.
- **29-06** (dead code) should be blocked by **29-09** (the full callerless-function search). It says only `_air_clip` was checked.
- **29-04** (feel numbers) says the count is unsettled, and no ticket counts them. Add a task to count the literals. The STATE report (section 1, spot-checked) also says `combat_tuning.tres` holds **no values**: all 583 settings take their defaults from `combat_tuning.gd`. So the D15 rule (feel numbers in the `.tres`, so the user can tune them in the Inspector) is not met today. 29-04 must decide: fill the `.tres`, or change D15.
- **18-12** (structure file format) and **29-10** (data formats) both decide JSON layout for `game/data`. They are not linked.

## 3. Assumptions I'd challenge

- **That 60 fps is the target.** 18-21 and 31-03 assume it. The user has not stated it (31-03 says so). **Unchecked** whether a valley or field battle needs a different number.
- **That splitting big files can wait** ("as each system is touched", 29-02). The destruction plan edits `enemy.gd` and `player.gd` heavily. The valley merge caused most open merge damage (N-bugs notes), so editing while splitting repeats that risk.
- **That 31-04 is closed for good.** It was closed by a Stage 0 re-run on a quiet PC (2.4 to 2.5 ms, 6.2 to 6.5 ms, matching the baseline). The lane report I-performance still says "cause not found". Write the re-run numbers into 31-04 so the question stays closed.
- **That physics interpolation is a simple on or off.** `project.godot` has no interpolation setting (checked). 31-08 is a cheap prototype; keep it.

## 4. Recommendations

1. Block 18-21 on 31-02 and 31-03. Run it on the user's PC with the worst-case list, and log worst frame and 95th percentile.
2. Run 31-05 first (it has no blockers): measure the blood, ring, burst and bolt mesh builds, the Ice Snake arrays, and the per-frame bone lookup.
3. Decide 29-02 (split policy) before 18-03 and 18-18. Name the first split: the hit and death code in `enemy.gd`, the attack code in `player.gd`.
4. Block 29-06 on 29-09. Add the literal-count task. Decide the `.tres` question in 29-04.
5. Merge 31-11 into 18-19. Make 31-10 cover the valley only.
6. Keep 31-04 closed and add the re-run numbers to it.

## 5. What I'd rule out

- Jolt joints for destruction (18-01 already drops them; keep it dropped).
- A blanket rewrite of `player.gd` and `enemy.gd` as one pass.
- Using the headless numbers (no rendering) as the game's frame budget.
- Reopening the field-battle slowdown (31-04) without a new measurement.
- Debris or effect counts with no cap.

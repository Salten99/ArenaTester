# Stage 3: the expert council

Run 2026-12-19. Nine seats, each a separate agent with the same brief ([council/BRIEF.md](council/BRIEF.md)), working alone. Each seat's full report is in `council/`: [01 combat](council/01-combat.md), [02 art](council/02-art.md), [03 engine](council/03-engine.md), [04 audio](council/04-audio.md), [05 levels](council/05-levels.md), [06 UI](council/06-ui.md), [07 player](council/07-player.md), [08 producer](council/08-producer.md), [09 skeptic](council/09-skeptic.md).

## The user's answers (2026-12-19)
- **Play now (D158):** one run of each mode, input only, with the 06-02, 07-04 and 08-06 recordings in the same sitting.
- **Build as we go (D159):** "i just wanted to make a plan that outlined everything in depth and as we progressed through it and build and playtest as we dive in depth." Each piece is built and playtested as soon as its tickets (and the ones it needs) are closed. This replaces the old stop rule (R3-1, D155) and settles dissent B. 33-09 (when to merge into main) is reopened.
- **Fewer sessions (D160):** all four session cuts in Consensus 1.
- **Map fixes (D161):** every fix listed below is folded in during Stage 4.

## Consensus (most seats agree)
1. **The map is too big for 5-10 hours a week.** 336 open tickets, 282 of them decisions. The producer's estimate is about 420 sessions, so **28 to 60 weeks of planning before any building** (40-60 minutes a session, 7-15 sessions a week; session length unchecked). The skeptic's estimate for the decisions alone is 14 to 56 weeks. The fix most seats name: cut sessions, not decisions. Batch the 34 "earlier decisions" tickets. Offer "keep as built" as one answer per branch in movement, camera, combat and weapons. Merge the 18 sound and music tickets into about 6. Generate the asset plan (branch 28) from the other branches instead of grilling it.
2. **Run the AFK tickets first.** These are the checks and research that need no answer from you: 17-02, 17-03, 14-02, 14-05, 15-03, 13-06, 31-05, 27-07, 27-08, 24-07, 07-02, 29-09. Their facts change many questions downstream.
3. **A few tickets hold up many others; answer them first.** 09-03 (which weapon classes stay), 08-02, 08-19, 05-02, 26-02, 20-01/20-02 (the looks to prototype), 33-04 (the cut rule), 16-03 ("map done" rule), 29-02 (split policy).
4. **Feel is being judged blind.** No one has played 2.0, and the log shows 0 deaths in 55 starts. That may be a logging gap: long runs end as "left". Combat, UI, player and skeptic all want real play or recordings before the feel tickets.
5. **The finish line needs a number.** The producer and skeptic both want each 10-ticket review to show open tickets going down, with a branch cut if not.

## Dissents (both sides stated fairly)
**A. Should the user play before more planning?**
- *For (combat, UI, player, skeptic):* decisions on feel, the camera and modes are being made from code reading. A run of each mode (Lane P part 2) costs a few hours and changes many answers.
- *Against (the brief, the user's own words):* "before I play anything I want to create the plan". Playing first risks starting to build.
- *Claude's recommendation:* play one run of each mode now, as input only, with nothing built. Record the three prototype recordings (06-02, 07-04, 08-06) in the same sitting.

**B. Keep the stop rule ("every ticket closed before building") or allow a first playable slice?**
- *For a slice (skeptic, producer):* under the rule, nothing playable exists for 6-14 months, which feeds the "never finished" worry. Add a "smallest 2.0" ticket under 01-02 (one mode end to end, e.g. Play with its Tutorial) and let it be built when its own tickets close.
- *For the rule (skeptic's steelman, the brief R3-1):* a complete map stops weekly drift and makes "every mode works" testable. A slice postpones the same decisions.
- *Claude's recommendation:* add the "smallest 2.0" ticket either way. Whether the slice may be built early is yours to decide. It changes the rule you set.

**C. Default "keep as built" or "everything open"?**
- *Keep as built (combat, producer):* this halves the decision work in branches 6-9.
- *Everything open (brief Q5, "nothing is off limits"):* an overhaul was the point.
- *Claude's recommendation:* each ticket offers "keep as built" as option one, so a branch can close in one session when nothing needs to change. Nothing is ruled out.

## Ranked risks and mitigations
| # | Risk | Mitigation |
|---|---|---|
| 1 | Planning takes 6-14 months and is never finished | Merge sessions (Consensus 1); measure the first 10 tickets and check the estimate; open tickets must go down at each review |
| 2 | Nothing playable for a long time | Dissent B: a "smallest 2.0" ticket |
| 3 | Feel decided without play | Dissent A; record the prototypes in one sitting |
| 4 | The look never gets picked, so the art chain stays blocked | One session for 20-01/20-02; build 20-03 from licence-checked models only |
| 5 | Sound and music sources never close | Let 24-05 and 25-04 close on "none found", with silence or a Kenney stand-in |
| 6 | The destruction bench measures without a target | Block 18-21 on 31-02 and 31-03 |
| 7 | Big-file edits repeat the merge damage | Decide 29-02 before 18-03 and 18-18; first split the hit and death code in `enemy.gd` and the attack code in `player.gd` |
| 8 | Deaths aren't logged, so results can't be trusted | Move 34-02 and 34-03 earlier; do a 3-minute test death |
| 9 | Gamepad layout chosen without a pad | A 30-minute real-pad test before 27-03; rerun the 27-02 docs check |
| 10 | Mixed asset sources don't match | New tickets: import rules and a checker, and a texture policy |

## Map fixes the seats found (folded in during Stage 4 if approved)
**Wrong or missing blockers:**
- 22-02 and 22-03 should wait on 20-03; 23-02 on 20-04.
- 20-10 should wait on 12-06, 12-07 and 17-14; 20-09 on 20-06.
- 18-21 should wait on 31-02 and 31-03; 29-06 on 29-09.
- 16-05 needs 15-02, and 17-16 needs 06-11.
- 17-09 waits on 06-04.
- 33-03 and 33-04 come off 33-02.
- 18-12 should link to 29-10.
- 07-06 comes before 07-05.
- The 01-01 → 01-02 order note needs fixing.

**Duplicates and merges:**
- 11-06 and 29-04.
- 31-11 into 18-19.
- 31-10 covers the valley only.

**Wrong questions:**
- 14-13: all 11 regions → only the regions 17-04 keeps.
- 06-14: a filing question; Claude decides it.
- 08-20: needs options.
- 13-04: confirm or change B13.
- 24-01 and 25-01: sound and music are already yes.
- 14-10: add "cut or replace" (its only model is generated).
- 20-09: needs a fixed close for stand-ins (D154).
- 29-04: fill `combat_tuning.tres`, or change D15. Today the file holds no values.
- 03-03: split into what a first-time player sees and the button list.
- 24-06: drop the `sounds/own/` option.
- 24-08: "each sound lands with its feature".

**Missing tickets:**
- A feel target (branch 8).
- A navigation owner (13).
- Import rules and a checker, and a texture policy (20).
- Sound file rules (24).
- The valley HUD and the Field Battle HUD (26).
- Find the death and end screens (26, a task).
- The first 15 minutes with a friend (34).
- A count of the numbers typed in code (29).
- A "smallest 2.0" (01).
- A size estimate for building (33).

**Additions to existing tickets:**
- 30-02: a soft-lock screen with no way out counts as a major bug.
- 05-04 and 05-05: each end screen gives a one-line reason and a next button.
- 25-02: the game stays playable if music is missing.
- 26-05: cap accessibility at five items.
- 31-04: write the re-run numbers in.

**Producer's note:** closed tickets 33-09 and 18-26 still list open blockers, so those links need cleaning.

## A note per seat
- **Combat:** answer 09-03, 08-02 and 08-19 first. Decide early whether grab, chain, throw and knife all stay (about 20 tickets).
- **Art:** one look session, then import rules. Licence checks before the prototype.
- **Engine:** today `combat_tuning.tres` is empty: all 583 settings come from code defaults, so D15 isn't met. Measure hot spots before setting caps.
- **Audio:** ship a small pass first: buses, the sounds that exist, one event list.
- **Levels:** define "map done" first. Run the generation audit before deciding the valley's content.
- **UI:** gamepad or keyboard as the default device for friends is an open question. Add HUD tickets for the valley and Field Battle.
- **Player:** a first-time friend meets Test and Jail on the menu, and no mode has a clear goal or ending.
- **Producer:** 28-60 weeks of planning at the stated pace. Cut sessions, not decisions.
- **Skeptic:** the map has become the project. Play first, and define the smallest 2.0. Steelman: a complete map is the best protection a part-time solo developer has.

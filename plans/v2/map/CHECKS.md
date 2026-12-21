# Map checks (R3-2)

One entry after every 10 closed tickets (D165). Each checks that the open count dropped since the last check and that the map tools are clean, and updates the progress dashboard. If the count did not drop, the check flags it and the user decides whether to cut; a cut takes whatever serves the pillars (D163) least.

## Check 1: 2026-12-20, at commit e334093
- **Open count:** 346 at PLAN.md approval → 317 now (29 closed: 28 findings tickets and 01-02). It dropped.
- **Frontier:** 76 → 51 open tickets with nothing blocking them; 66 wait on another branch.
- **Tools:** `check_links.py` problems 0, cycles 0. `coverage.py` 421 items, 0 gaps (D163 pinned).
- **01-02 pillars (D163) unblock:** 08-21 (feel target), 33-02 (milestones), 33-04 (scope check / cut rule). Every other branch is now checked against the five pillars when its ticket is worked.
- **Findings that corrected ticket facts:** 13-04 (push-apart cap vs attack turns), 14-05 (missed the `ev_` rows), 15-03 (six army roles; tribe members are not soldiers). The corrections are in those closed tickets. Open tickets that cite them refresh their Facts when worked, as the "Working a ticket" rule already says.
- **Not done in this check:** no time estimates yet. The skeptic's "check the total against 5 to 10 hours a week" waits for 33-11, which runs after 33-02. The dashboard was not updated (that rule came with D165, after this check).

## Check 2: 2026-12-20, at commit a315002
- **Open count:** 317 → 307 (10 closed: 33-03, 33-04, 03-01, 03-02, 01-04, 05-01, 05-02, 06-01, 07-01, 08-01). It dropped.
- **Frontier:** 51 → 50; 74 wait on another branch.
- **Tools:** `check_links.py` problems 0, cycles 0. `coverage.py` 430 items, 0 gaps (D164-D173 pinned).
- **Dashboard:** refreshed (D165).
- **Built since check 1:** Jail, Practice and Custom battle deleted from the game (D167, commit 178bb7e); tests pass.
- **First piece:** Play with its Tutorial (D168). Its movement, camera and combat earlier decisions are kept (D171-D173); its feel tickets wait on the user's recordings (06-02, 07-04, 08-06).

## Check 3: 2026-12-20
- **Open count:** 307 → 298 (9 closed: 13-01, 14-01, 16-01, 16-02, 16-07, 16-03, 13-02, 13-03, 14-03). It dropped. Run one ticket early, at 9, to keep the check beside a commit.
- **Frontier:** 50 → 48; 83 wait on another branch.
- **Tools:** `check_links.py` problems 0, cycles 0. `coverage.py` 439 items, 0 gaps (D174-D182 pinned).
- **Dashboard:** refreshed (D165).
- **For the Play piece:** the Colosseum is its only arena (D177); the three other settings come out when Play is built. Enemy roster and roles stay as built (D180, D181). The wave mix is retuned after its playtest, with its rules moved into the tuning file (D182).

## Check 4: 2026-12-20
- **Open count:** 298 → 287 (11 closed: 08-20, 07-09, 23-10, 13-05, 26-01, 26-02, 29-01, 29-02, 08-21, 09-01, 12-01). It dropped.
- **Tools:** `check_links.py` problems 0, cycles 0. `coverage.py` 0 gaps (D183-D194 pinned).
- **Dashboard:** refreshed (D165).
- **Rule change:** D187, plan first, then build. Playtests and building wait until the whole game is planned; the recording tickets (06-02, 07-04, 08-06) and the tickets waiting on them stay open until then.
- **Held by recordings:** 08-07 (hit-stop) waits on 08-06.

## Check 5: 2026-12-20
- **Open count:** 287 → 275 (12 closed: 17-01, 15-01, 17-15, 15-08, 04-03, 17-06, 14-06, 17-07, 12-02, 09-03, 09-11, 09-05). It dropped.
- **Tools:** `check_links.py` problems 0, cycles 0. `coverage.py` 462 items, 0 gaps (D195-D205 pinned).
- **Dashboard:** refreshed (D165).
- **Big change:** D204, no classes. Fists equal every weapon's damage; weapons differ by effect and are found or taken from enemies; signature moves dropped (D74, D101, D102 overtaken). 14 weapon and combat tickets carry a D204 note and get their question rewritten before they are asked.
- **Cut later (recorded, not built, D187):** the home base table (D200), the race stats on the start screen (D203), the three extra arena settings (D177).

## Check 6: 2026-12-20
- **Open count:** 275 → 259 (16 closed: 08-12, 09-08, 11-05, 08-16, 09-04, 04-01, 17-14, 04-07, 12-05, 04-04, 09-06, 09-09, 17-05, 12-03, 04-06, 09-07). It dropped.
- **Tools:** `check_links.py` problems 0, cycles 0. `coverage.py` 478 items, 0 gaps (D206-D221 pinned).
- **Dashboard:** refreshed (D165).
- **Weapons branch:** only 09-10 (weapon looks) is still open; it waits on the style guide (20-04), who makes assets (28-03) and the Sculta compiler (32-02).
- **Cut or built later (recorded, D187):** wall weapons pickable (D206), the weakness table (D208), weapon damage rebalanced to equal damage per second (D210), the valley weapon pick (D216), H wired to potions (D217), starting_options.json (D213), the 4 camp types wired (D218).

## Check 7: 2026-12-21
- **Open count:** 259 → 245 (14 closed: 20-01, 20-02, 01-01, 02-01, 10-01, 11-01, 18-01, 19-01, 21-01, 22-01, 23-01, 24-01, 25-01, 27-01). It dropped.
- **Tools:** check_links problems 0, cycles 0; coverage 0 gaps (D222-D235 pinned).
- **Dashboard:** refreshed, now with a Refresh button and a totals row.
- **Big change:** D224, Pantheon Valley is the main mode; the arena is a mode for quick, dense fights. D168 (Play built first) was left as it is.

## Check 8: 2026-12-21
- **Open count:** 245 → 229 (16 closed: 28-01, 30-01, 31-01, 32-01, 33-01, 34-01, 30-06, 31-02, 21-09, 29-08, 33-08, 32-02, 01-03, 02-02, 02-03, 03-05). It dropped.
- **Tools:** check_links problems 0, cycles 0; coverage 0 gaps (D236-D252 pinned).
- **Dashboard:** refreshed.
- **Changes:** D240 (all generated models and their scripts are deleted when building starts; the user chose to wait); D251 (three god titles were Claude's, so those gods go by their element until named).

## Check 9: 2026-12-21
- **Open count:** 229 → 206 (23 closed: 04-02, 13-09, 14-04, 14-07, 15-02, 15-06, 17-08, 17-10, and a bundled round of 15: 18-02, 18-27, 19-02, 19-14, 20-06, 21-03, 21-13, 21-14, 24-03, 26-09, 26-10, 28-08, 29-04, 33-05, 33-07). It dropped.
- **Tools:** check_links problems 0, cycles 0; coverage 0 gaps (D253-D275 pinned).
- **Dashboard:** refreshed. **Push:** valley-mode pushed to GitHub (D275, the first push under the new rule).
- **Way of working:** tickets are now asked in bundles, about 15 a round (user, 2026-12-21).
- **Frontier:** only 4 left (06-02, 07-04, 08-19, 33-11), all held by D187 or needing the plan first; the rest wait on tickets in other branches.

## Check 10: 2026-12-21
- **Open count:** 206 → 191 (15 closed in bundled round 2: 03-04, 05-03, 05-04, 05-05, 05-07, 08-03, 08-04, 08-08, 08-14, 08-15, 08-17, 08-18, 04-05, 14-08, 14-12). It dropped.
- **Tools:** check_links problems 0, cycles 0; coverage 0 gaps (D276-D290 pinned).
- **Dashboard:** refreshed. **Push:** valley-mode pushed (D275).
- **Changes:** D276 (a valley run aims at 2-4 hours, with no time limit); D277 (a shrine is a random-chance event that lets you respawn; without one a death ends the run); D284 (everyone can parry).

## Check 11: 2026-12-21
- **Open count:** 191 → 167 (24 closed in bundled round 3, D291-D314). It dropped.
- **Tools:** check_links problems 0, cycles 0; coverage 0 gaps.
- **Dashboard:** refreshed. **Push:** valley-mode pushed (D275).
- **Way of working:** rounds now carry 6-7 tickets per question, about 25 a round (user, 2026-12-21).
- **Changes:** D292 gliding dropped; D298 Field Battle enemy army gets archers, mages and large units; D304 the Colosseum stays wrecked all run.

## Check 12: 2026-12-21
- **Open count:** 167 → 146 (21 closed in bundled round 4, D315-D335). It dropped.
- **Tools:** check_links problems 0, cycles 0; coverage 0 gaps.
- **Dashboard:** refreshed. **Push:** valley-mode pushed (D275).
- **Changes:** D328 race stat columns removed; D329 Field Battle HUD adds army numbers, morale and rout; D325 crowd split approved once profiled.

## Check 13: 2026-12-21
- **Open count:** 146 → 135 (11 closed in bundled round 5, D336-D346). It dropped.
- **Tools:** check_links problems 0, cycles 0; coverage 0 gaps.
- **Dashboard:** refreshed. **Push:** valley-mode pushed (D275).
- **Changes:** D338 race upgrades plan dropped; D344 release builds drop god mode and cheat keys.

## Check 14: 2026-12-21 (the map is answered)
- **Open count:** 135 → 0 (round 6: 5 tickets; provisional rounds 1-4: 129 tickets, D352-D480; 25-04 closed on D448). Every ticket on the map is closed.
- **Tools:** check_links problems 0, cycles 0; coverage 737 items, 0 gaps.
- **Provisional:** 129 answers (ledger status "HOLDS (provisional)") rest on a prototype or recording that D187 held back: the look prototype, the movement, camera and hit-stop recordings, and the destruction bench. Each is revisited once its evidence exists.
- **Dashboard:** refreshed. **Push:** valley-mode pushed (D275).
- **Still to do before building:** the size estimate (33-11, D479), merging valley-mode into main (33-09, D477), and the D168 question left open on 2026-12-20 (D476's build order puts Play first, which D168 already said).

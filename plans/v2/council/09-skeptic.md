# Seat 9: Skeptic

Checked against: 01-brief.md, 00-state/STATE.md, 02-breadth.md, 02-links.md, map/MAP.md, map/tickets (345 files), 00-decisions-ledger.md. Not checked: each ticket's body, the 02-coverage.md detail, the dashboard, the lane reports.

## 1. Top risks

1. **The map is the project, and it has no end date.** 336 tickets are open. 282 are "grilling" (decision) tickets. Quick arithmetic: at 30 to 60 minutes each, grilling alone is 140 to 280 hours. At 5 to 10 hours a week, that is roughly 14 to 56 weeks before any building. Prototypes, tasks and research come on top. Mitigation: time-box the map. Set a review date (not a deadline) and stop to ask whether the map is still worth finishing. Measure the first 10 closed tickets and extrapolate before closing the other 326.
2. **The stop rule means nothing playable exists for a long time.** The brief says no building until every ticket is closed (D155 kept it). The user's worry is "it never gets finished". Under this rule, the first playable build comes only after the last ticket. Mitigation: pick a small "first playable 2.0" slice, for example one mode end to end (Play with its Tutorial), and let the user play it. This is a rule change, so it belongs to the user (see recommendations).
3. **The scope grew, and it grows as tickets are added.** Stage 2 breadth: about 20 branches "Rework", 4 "Rebuild" (16, 20, 24, 26), and "Yes, music" added. Stage 2c added 13 tickets. The ticket count is now 345. Every "Rework" means a decision ticket plus a build ticket. Mitigation: a hard scope list, and new tickets need a cut to match them.
4. **The user has not played the game yet.** STATE says Lane P part 2 (the user plays each mode) is not done. The 55 playtest runs show 0 deaths. So most of the 2.0 scope is decided from code reading and reports, not from feel. Mitigation: play before the next grilling round, at least one run per mode. The brief already names this ("before I play anything I want to create the plan"). It should be a gate, not a later step.

## 2. Missing or wrong decisions

- **33-02 (milestones) asks the wrong question.** It asks how many milestones there are. It should ask for the smallest playable checkpoint and a review date, because the user set no deadline (Q7) and milestones are only an order.
- **01-02 (pillars) has no "cut line".** The pillars are grilled first, but nothing says what 2.0 is with the least work. Add a ticket: "If only X ships, what is 2.0?" That is the decision the user most needs.
- **Missing: a time-box on the planning itself.** No ticket asks how many hours planning may take before the user reviews it. The brief says "no time limit" for planning, which removes the brake.
- **Missing: who makes the 1,092 `gen/` replacement models.** Replacing script-made models is a large hand job for the user (in the brief, the user makes the building pieces and levels). The asset plan (28-xx) lists it, but the cost is not tied to the 5 to 10 hours.
- **11-02 is settled but leaves dead data.** The shelved-god rows are parked in data (D157). Parked rows are still work to keep in sync. Ask whether to delete them and recover from git instead.

## 3. Assumptions I'd challenge

- That a complete map prevents drift. It may only move the drift into the planning.
- That "every mode works, no major bugs, stable art" is one finish line. It is at least three projects (modes, polish, art).
- That 5 to 10 hours a week is steady. No ticket checks it against a real week.
- That the tickets are small. Many "grilling" tickets are large (the breadth round alone changed 20 branches).

## 4. Recommendations

1. Add a ticket under 01-02: "smallest 2.0", with one mode end to end as the first playable. Ask the user to choose.
2. Rewrite 33-02 to ask for a first playable checkpoint and a planning review date. Keep the stop rule but let it be reopened by the user.
3. Play before more grilling: run Lane P part 2 now (suggested in STATE), then reopen 06-02, 07-04 and 13-xx with real feel notes.
4. Add a time estimate to each branch's first ticket, and check the total against 5 to 10 hours a week after 10 closed tickets. This is already the review rule (R3-2), so add the number to it.
5. Drop tickets that only restate a decision already made (for example 12-08 style duplicates) before any new grilling.

## 5. What I'd rule out

- Starting any build before the user has played a run of each mode.
- Re-opening the four settled conflicts (D154 to D157).
- Adding a publish, release or music-source question to 2.0 scope before the playable slice exists.
- Keeping the 1,092 `gen/` models for 2.0 by default. Their generators are not in this repo, so they cannot be rebuilt.

## Steelman (the opposite view)

A full map is the best protection a part-time solo developer has. Without it, the game gets a new idea every week and never converges. The map says what is decided, what is open and what is cut, so no session starts from zero. The stop rule is what makes "every mode works" testable. The 5 to 10 hour pace is slow, but the map is finite: 345 tickets, of which many are short tasks. Planning done once is cheaper than rebuilding mid-way twice, and the four settled conflicts show the map catches real contradictions in the old game (X5, X13 and others). A smaller 2.0 would only postpone these same decisions to a later version, and the user would still need to make them.

## Top 3 risks

1. The map (336 open tickets, 282 grilling) is too big for 5 to 10 hours a week, with no time-box.
2. The stop rule means no playable build until the last ticket closes.
3. The scope grew (20 reworks, 4 rebuilds, 13 new tickets) and the user has not played the game yet.

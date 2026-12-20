# Map checks (R3-2)

One entry after every 10 closed tickets (D165). Each checks that the open count dropped since the last check and that the map tools are clean, and updates the progress dashboard. If the count did not drop, the check flags it and the user decides whether to cut; a cut takes whatever serves the pillars (D163) least.

## Check 1: 2026-12-20, at commit e334093
- **Open count:** 346 at PLAN.md approval → 317 now (29 closed: 28 findings tickets and 01-02). It dropped.
- **Frontier:** 76 → 51 open tickets with nothing blocking them; 66 wait on another branch.
- **Tools:** `check_links.py` problems 0, cycles 0. `coverage.py` 421 items, 0 gaps (D163 pinned).
- **01-02 pillars (D163) unblock:** 08-21 (feel target), 33-02 (milestones), 33-04 (scope check / cut rule). Every other branch is now checked against the five pillars when its ticket is worked.
- **Findings that corrected ticket facts:** 13-04 (push-apart cap vs attack turns), 14-05 (missed the `ev_` rows), 15-03 (six army roles; tribe members are not soldiers). The corrections are in those closed tickets. Open tickets that cite them refresh their Facts when worked, as the "Working a ticket" rule already says.
- **Not done in this check:** no time estimates yet. The skeptic's "check the total against 5 to 10 hours a week" waits for 33-11, which runs after 33-02. The dashboard was not updated (that rule came with D165, after this check).

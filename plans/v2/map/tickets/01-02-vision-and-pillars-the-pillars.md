# Vision and pillars: the pillars
Type: grilling
Branch: 01 Vision and pillars
Status: closed
Blocked by: none
Needs from other branches: none
Sources: 02-breadth.md (branch 1: "Grill the pillars as the first ticket on the map; every other branch is checked against them"); 01-brief.md (no pillars in the brief); 00-plan-for-the-plan.md 5.1 branch 1 (inputs: old demo destination, field battle vision, Council XI); the examples "combat feels heavy" and "big battles seen from the ground" come from the Stage 2 question text, not from a user decision

## Question
Write the 3-5 things every 2.0 decision is checked against. For each one, the user says the words. Then choose the form each pillar takes:
- (a) a short phrase only; or
- (b) a short phrase plus a one-line test that says how a decision is checked against it (for example, "a change that makes a hit feel lighter fails this").

Each pillar is checked once in this ticket and then used by every other branch.

## Facts it rests on
- The brief (01-brief.md) has a destination, scope in and out, and limits. It has no pillars.
- D92 (ledger): field battle should feel like a big army battle, played as one soldier on the ground.
- D41 (ledger): combat feel plan from four reference reels (blood, swing trail, charge bar, sparks), approved as the user's picks.
- D85 (ledger): Council XI verdict, arena as the main game (memory council-xi.md).
- Stage 2 breadth answer: other branches will be checked against the pillars, so their open questions wait for this ticket.
- Order (council fix): 01-01 is listed first (rule 1), but it does not block this ticket. The breadth answer says the pillars come first, and the pillars are checked against the ledger rows directly, so 01-01 can run in parallel.

## Resolution
Closed 2026-12-20 (D163). Form: a phrase plus a one-line test. The user's words, from the AskUserQuestion answers: "fluid and controlled movement, attacks are detailed and physics based and accurate so like if an enemy is hit to the left they move to the left, Combat feels heavy, Big battles from the ground, Smooth and correct". The tests were drafted by Claude and approved ("Yes, close 01-02").

1. **Fluid and controlled movement.** Test: a change that makes moving feel stiff, floaty or less precise fails.
2. **Attacks are detailed, physics-based and accurate** (an enemy hit from the left moves to the left). Test: a hit whose reaction doesn't match its direction or force fails.
3. **Combat feels heavy.** Test: a change that makes a hit feel lighter fails.
4. **Big battles from the ground.** Test: a change that shrinks the battle or lifts you out of one soldier's view fails.
5. **Smooth and correct.** Test: a change that breaks a mode or adds a major bug fails.

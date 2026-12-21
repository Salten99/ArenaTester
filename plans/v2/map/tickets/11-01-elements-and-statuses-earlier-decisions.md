# Elements and status effects: earlier decisions
Type: grilling
Branch: 11 Elements and status effects
Status: closed
Blocked by: none
Needs from other branches: none
Sources: plans/v2/00-decisions-ledger.md D15, D41, D118; plans/v2/02-breadth.md row 11; plans/v2/00-state/N-bugs.md B2, B3, B4; plans/v2/00-state/E1-player.md 5.1-5.3 and 2.12; plans/v2/00-state/L-paper-trail.md

## Question
Keep as built (first option): each decision stays as the ledger says today.

Each earlier decision that touches elements and statuses is listed below with its source. Keep, change or drop each one. The breadth answer keeps the five elements and their reactions, and moves numbers into tuning.

Decisions to re-confirm:
- The five elements of the kept gods: Fire, Ice, Lightning, Stone, Sand.
- The five reactions: Shatter (heavy on an Ice enemy), Ignite (Fire on a Poison enemy), Arc (Lightning on a Water or Ice enemy), Freeze (Ice on a Water enemy), Eruption (Stone on a Fire enemy).
- Feel numbers go in game/tuning/combat_tuning.tres, so they can be tuned in the Inspector (D15, the CLAUDE.md working rule).
- Ice at 3 stacks freezes and resets, like Void (decided; fixed in d1045ed, N-bugs B4).
- Blood, round stains and the steel swing trail are tinged by the god's element (D41).

## Facts it rests on
- The reaction constants (3.0, 3.5, 3.0) and the damage multipliers (1.5, 0.9, 0.5, 0.4) are typed in game/scripts/combat/element_reactions.gd, not in the tuning file (E1-player.md 5.3, and the gap line in section 6).
- Audit B2 (shelved statuses have no code) is refuted for play: only the shelved gods use those statuses (N-bugs B2).
- Audit B3 (Ignite splash hits the target twice) is refuted: the target is hit once (N-bugs B3).

## Resolution
Closed 2026-12-20 (D227). "Keep as built". Earlier element decisions kept as built: five elements (Fire, Ice, Lightning, Stone, Sand), five reactions (Shatter, Ignite, Arc, Freeze, Eruption), numbers in tuning (D15), Ice freezes at 3 stacks, element-tinged blood and trails (D41); the weakness table stays dropped (D208).

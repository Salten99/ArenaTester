# Move the element and reaction numbers into tuning
Type: task
Branch: 11 Elements and status effects
Status: closed (duplicate)
Blocked by: Stacking, removal and chaining rules; Reactions that need Water or Poison
Needs from other branches: 29-04 Code architecture and health: feel numbers into the tuning file (the numbers-in-tuning rule)
Sources: plans/v2/00-state/E1-player.md 5.3 and section 6 ("hard-coded feel numbers outside T"); plans/v2/00-decisions-ledger.md D15; plans/v2/02-breadth.md row 11 ("numbers into tuning")

## Question
Work for after the decisions: the reaction constants and damage multipliers that are typed in code move into game/tuning/combat_tuning.tres, so they can be tuned in the Inspector. Which numbers move is set by the tickets above; the list to move is:
- Reaction radii: Shatter 3.0, Ignite 3.5, Eruption 3.0 (element_reactions.gd:14-16).
- Reaction damage multipliers: 1.5, 0.9, 0.5, 0.4 (element_reactions.gd:31-72).
- Anything the element and status decisions leave in code.

## Facts it rests on
- CLAUDE.md: feel numbers belong in game/tuning/combat_tuning.tres (D15).
- The audit found these numbers outside the tuning file (E1-player.md section 6; audit-swarm 2026-12-18 lines 61, 101-105).
- The task is AFK once the decisions are closed; a test is needed for each system touched (CLAUDE.md "add a test").

## Resolution
Duplicate of 29-04 Code architecture and health: feel numbers into the tuning file (holder). 29-04 covers all remaining feel numbers in the tuning file; this ticket's list (reaction radii, reaction multipliers, and what the element and status decisions leave in code) is part of it. The question lines move into 29-04 (listed for the main session, not edited here).

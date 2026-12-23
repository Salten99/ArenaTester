# Storm Caller's spells on the new systems
Type: grilling
Branch: 10 Gods and magic
Status: closed
Blocked by: Lord of the Forge's spells on the new systems
Needs from other branches: 18-20 World verbs spells call (the world verbs); 23-10 Feedback kit: hit-stop, squash, shake and jolt (the feedback kit)
Sources: plans/wayfinder/tickets/34-storm-spells.md (Phase 2); plans/wayfinder/tickets/10-magic-redesign.md candidate list and "Built"; plans/wayfinder/movesets/tickets/04-dash-specs.md, 06-special-specs.md; plans/v2/00-state/E1-player.md 4.2

## Question
Keep as built (first option): each of the five slots keeps the spell it has in the game today (the names are listed below).

For Storm Caller, decide each of its five slots: keep, rework or replace, using the Forge template's choices. The slots, with the name each one has today:
- Signature (Q): Lightning Strike in the data; Thunder Crash in the 2026-11-25 build (cooldown 7 to 5 s).
- Double Jump: Storm Double Jump.
- Special (E): Thunder Clap in the data; Lightning Beam (kept) in the 2026-11-25 build.
- Dash: Bolt Step in the data and the build (a 5 m teleport in the data; a 1.6x dodge in the build). Decide which one the game keeps.
- Ultimate: Kaminari (kept unchanged by the 2026-11-25 rule; see the ultimates ticket).

The candidate ideas are the starting list: Bolt Step (a short teleport that damages what you pass through), Marked Strike (light hits mark enemies, then lightning strikes every marked one), electrified chain (a hooked enemy shocks those near it), Static Charge (sprinting for 1.5 s builds a charge the next hit releases). Decide the world verbs each calls, charge and phases, cooldowns and cast rate.

## Facts it rests on
- Passive: every 4th hit chains lightning to 2 nearby enemies (game/data/gods.json). The candidate list says the 3rd hit; the data says 4th. Unchecked which one the code uses.
- The Lightning status: 2 s, one stack (game/data/status_effects.json). Lightning Arc reacts with Water or Ice (game/scripts/combat/element_reactions.gd, E1-player.md 5.3).
- Bolt Step and Static Charge are listed as built in the 2026-11-25 build (plans/wayfinder/tickets/10-magic-redesign.md "Built"), with the dodge at 1.6x.

## Resolution
Closed 2026-12-21 (D375), PROVISIONAL: revisit once its prototype or recording exists (D187). "Take all nine". The Lightning god (Storm Caller in data, D251) keeps the five spells it has today.

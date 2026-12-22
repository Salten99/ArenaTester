# Warden of Winter's spells on the new systems
Type: grilling
Branch: 10 Gods and magic
Status: closed
Blocked by: Lord of the Forge's spells on the new systems
Needs from other branches: 18-20 World verbs spells call (the world verbs); 23-10 Feedback kit: hit-stop, squash, shake and jolt (the feedback kit); 11-04 Stacking, removal and chaining rules (frost and fire rules, whether Ice puts out Fire)
Sources: plans/wayfinder/tickets/33-winter-spells.md (Phase 2); plans/wayfinder/tickets/10-magic-redesign.md candidate list and "Built"; plans/wayfinder/movesets/tickets/04-dash-specs.md, 05-double-jump-specs.md, 06-special-specs.md; plans/wayfinder/movesets/tickets/08-ride-ultimates.md

## Question
Keep as built (first option): each of the five slots keeps the spell it has in the game today (the names are listed below).

For Warden of Winter, decide each of its five slots: keep, rework or replace, using the Forge template's choices. The slots, with the name each one has today:
- Signature (Q): Avalanche in the data; Ring of Ice in the 2026-11-25 build (damage 40 to 50, cooldown 7 to 5 s).
- Double Jump: Ice Jump.
- Special (E): Icicle Spears in the data; Ice Slide kept in the 2026-11-25 build as the dash.
- Dash: Ice Slide in the data; Frost Dash in the 2026-11-25 build (shatters chilled enemies).
- Ultimate: Call of the Frost Serpent (a ride; see the ultimates ticket).

The candidate ideas are the starting list: Frost Dash (chills everything on the path; a second dash shatters the chilled), Ice Rail (a frozen ramp under a sprint; not built, because Ice Slide covers it), Flash Freeze (a zone that slows, then freezes; frozen enemies shatter under a heavy), Glacier Wall (blocks charges). Decide the world verbs each calls, charge and phases, cooldowns and cast rate.

## Facts it rests on
- The Ice status: 4 s, up to 3 stacks; at 3 stacks it freezes and resets (game/data/status_effects.json; plans/v2/00-state/N-bugs.md B4, fixed in d1045ed).
- Passive: frozen enemies take +40% damage from your next hit (game/data/gods.json).
- Ice is weak to Fire at -15% (game/data/gods.json).
- Ice Slide and the Frost Serpent ride are built; the serpent's steering in code is unchecked (plans/v2/00-state/E1-player.md 4.2).
- Ice Rail was not built (plans/wayfinder/tickets/10-magic-redesign.md "Not built").

## Resolution
Closed 2026-12-21 (D374), PROVISIONAL: revisit once its prototype or recording exists (D187). "Take all nine". The Ice god (Warden of Winter in data, D251) keeps the five spells it has today.

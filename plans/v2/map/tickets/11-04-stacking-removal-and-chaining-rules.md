# Stacking, removal and chaining rules
Type: grilling
Branch: 11 Elements and status effects
Status: closed
Blocked by: Statuses of the shelved gods: drop or park
Needs from other branches: none
Informs: 10-03 Warden of Winter's spells on the new systems (the stacking rules can be decided before each god spell rule)
Informs: 10-02 Lord of the Forge's spells on the new systems (the stacking rules can be decided before each god spell rule)
Sources: plans/v2/00-state/L-paper-trail.md (the open "rules for stacking" in plans/v2/01-brief.md scope, branch 11); plans/wayfinder/tickets/29-arena-fire.md (frost and sand put fire out); plans/v2/00-state/N-bugs.md B4

## Question
Keep as built (first option): the stack limits, the removal rules and the no-chaining rule stay as built today.

Decide the rules for how statuses stack, how they are removed by other elements, and whether a reaction can set off another reaction. Each of these is a choice:
- Stacks: the max stacks per status (Fire 5, Ice 3, Blood 10, Poison 3, Void 5, the rest 1). Keep the numbers, or change them.
- Removal: Fire is removed by Ice or Water (the data's combo note). Decide which kept elements remove which statuses, including whether frost and sand put out fire in the arena.
- Chaining: reactions never set off another reaction today. Keep that, or allow one step of chaining.
- Ice at 3 stacks freezes and resets (decided, see 11-01). Confirm this is the rule for all stacking statuses that freeze or burst, or only Ice.

## Facts it rests on
- Max stacks and durations are in game/data/status_effects.json (Fire 3 s, Ice 4 s, Lightning 2 s, Stone 4 s, Sand 4 s).
- Removal notes live in the data's combo_notes text, which no code reads (E1-player.md section 5.2 lists combo_notes as design notes; unchecked whether any code reads it).
- Reaction damage never sets off another reaction (E1-player.md 5.3, file header of element_reactions.gd).

## Resolution
Closed 2026-12-21 (D383), PROVISIONAL: revisit once its prototype or recording exists (D187). "Take all five". Stacking, removal and no-chaining rules stay as built.

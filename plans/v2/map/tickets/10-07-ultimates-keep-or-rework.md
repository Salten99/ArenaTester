# The ultimates: keep unchanged or rework
Type: grilling
Branch: 10 Gods and magic
Status: closed
Blocked by: Lord of the Forge's spells on the new systems
Needs from other branches: 21-12 Clip names for each god's specials and casts (the cast and ride animations); 23-05 What a great fire spell and a great hit look like (the ultimate's visual effects)
Sources: plans/wayfinder/tickets/10-magic-redesign.md "Rules" (ultimates unchanged); plans/v2/00-state/E1-player.md 4.3 (ultimate tuning) and 4.2; plans/wayfinder/movesets/tickets/08-ride-ultimates.md; plans/v2/02-breadth.md row 10 ("reshape spells")

## Question
Keep as built (first option): all five ultimates stay unchanged (the 2026-11-25 rule).

The 2026-11-25 rule kept all five ultimates unchanged. The breadth answer says reshape the spells. Decide, for each ultimate, one of:
- keep it unchanged for 2.0;
- rework it (say what changes);
- replace it.

The five ultimates: Dragons of the Forge (Lord of the Forge), Call of the Frost Serpent (Warden of Winter, a ride), Kaminari (Storm Caller), Crushing Pillars (Lord of Beasts), Sand Demon (Dune Keeper, a ride).

Also (moved from 06-14, closed as filing): do the ride ultimates keep WASD steering with attacks locked while riding (D61, D142)?

## Facts it rests on
- The storm_tempest gift "ultimate lasts 30% longer" is in the data but never offered in play (Lane N A19-17, docs/archive/AUDIT_2026-12-19.md). Keep it, offer it, or drop it goes with this ticket.
- The rule "ultimates unchanged" was the user's rule on 2026-11-25 (plans/wayfinder/tickets/10-magic-redesign.md "Built").
- Ultimates are tuned in combat_tuning.tres under the ult_* values (E1-player.md 4.3).
- The ride ultimates' steering is set in the Spells code; its steering in code is unchecked (E1-player.md 4.2).
- Forge's ultimate already sends a dragon from each circle (plans/wayfinder/movesets/MAP.md, "Built").
- The 2026-11-25 rule and the breadth answer for branch 10 disagree on whether the ultimates change; this ticket decides it.

## Resolution
Closed 2026-12-21 (D378), PROVISIONAL: revisit once its prototype or recording exists (D187). "Take all nine". The five ultimates stay unchanged.

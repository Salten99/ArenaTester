# Weapon look: size, god-colour glow and which models stay
Type: grilling
Branch: 9 Weapon classes and movesets
Status: closed
Blocked by: none
Needs from other branches: 20-04 Style guide: what it must fix (the style guide (look of weapons)); 28-03 Asset production plan: who makes each asset (who makes each weapon model); 32-02 Tools: the Sculta compiler (the compiler for the Sculta tools (Round 3 weapon rebuild blocked))
Sources: L-paper-trail (weapon review picks, Round 3 blocked, docs/archive/sculta/review.md); ledger D23, D27, D29, D56; docs/RACE_WEAPONS.md and docs/WEAPON_PROMPTS.md (stale by D23)

## Question
Keep as built (first option): weapon looks, the 30% size and the god-colour glow stay as they are today.

Which weapon looks stay? The user picked some in docs/archive/sculta/review.md ("keep current", "approve", "change"); the open changes wait on the Sculta compiler, which is missing on this PC. Also: is the 30% size rule (D56) and the god-colour glow kept in the arena? The user says yes or no for each.

## Facts it rests on
- D204 (2026-12-20): no classes in 2.0; fists equal every weapon's damage; weapons are mostly cosmetic with their own effects, found in the world and taken from enemies; signature moves dropped. Reread this ticket's question against D204 before asking it.
- Review picks are FIXED in docs/archive/sculta/review.md; open changes are OPEN (L-paper-trail).
- Sculta compiler missing on this PC (L-paper-trail, Lane M).
- D23: the user models pieces by hand; generated weapons are placeholders (D29 overtaken).

## Resolution
Closed 2026-12-21 (D372), PROVISIONAL: revisit once its prototype or recording exists (D187). "Take all nine". Weapon looks, the 30% size and the god-colour glow stay (D56) until the look prototype.

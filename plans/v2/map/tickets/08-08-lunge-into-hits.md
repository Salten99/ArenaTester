# Lunge: keep, rework or drop
Type: grilling
Branch: 8 Core combat
Status: closed
Blocked by: 08-02 Check which combat feel gaps are built, and whether the Cleave ring is gone
Needs from other branches: 09-11 Class signature moves: one per class (which classes lunge (Lancer's signature))
Sources: E1-player.md 2.5 (audit B6 fixed); ticket 05 gap 3 (lunge into hits); ledger D74 (Lancer lunge)

## Question
Keep as built (first option): the light lunge stays at 1.6 m distance, 1.3 m stop short and 0.15 s tween.

Does a light swing still carry the player toward the target? Parts: distance (1.6 m), stop short (1.3 m), tween time (0.15 s), and the Lancer signature lunge (D74). The user picks keep, rework or drop for each.

## Facts it rests on
- D204 (2026-12-20): no classes in 2.0; fists equal every weapon's damage; weapons are mostly cosmetic with their own effects, found in the world and taken from enemies; signature moves dropped. Reread this ticket's question against D204 before asking it.
- hit_lunge_m 1.6, hit_lunge_stop 1.3, lunge_time 0.15 (combat_tuning.gd:213, E1 2.5). Code: lunge() player.gd:1121, _lunge_step 1129.
- Audit B6 (second lunge threw the player) fixed by killing the first tween (docs/archive/council/audit-swarm-2026-12-18.md:69).

## Resolution
Closed 2026-12-21 (D283). "Take all five". A light swing still carries the player toward the target as built (1.6 m, stop 1.3 m short, 0.15 s); the Lancer lunge is gone (D204).

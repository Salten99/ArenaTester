# Vault over low obstacles
Type: grilling
Branch: 6 Movement and traversal
Status: closed
Blocked by: 06-02 Record a movement feel session to react to
Needs from other branches: none
Sources: E1-player.md 1.10

## Question
Keep as built (first option): the vault stays as the code has it today.

Keep, rework, or drop the vault (sprint into a low obstacle and go over it)? If kept, does it need its own test?

## Facts it rests on
- vault_height 1.2, vault_time 0.5 (combat_tuning.gd 862-865). Code: _try_vault (player.gd:2090), called from player.gd:814.
- No test file mentions vault (grep of game/tests and tests/valley found none).

## Resolution
Closed 2026-12-21 (D359), PROVISIONAL: revisit once its prototype or recording exists (D187). "Take all ten". Vault stays as built.

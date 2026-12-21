# Keep the input map and rebinding
Type: grilling
Branch: 27 Controls and input
Status: closed
Blocked by: Controls and input: earlier decisions
Needs from other branches: 26-02 Which screens 2.0 has (where the Controls menu lives)
Sources: 02-breadth.md branch 27 ("keep the input map"); 00-state/K-ui-controls.md section 2 (controls menu), section 3, section 7 and section 10 question 7

## Question
The breadth answer keeps the input map. Confirm the current keys (the list in `controls.gd`), and decide two rebinding rules. Keep as built for both: a key used by another action unbinds that action with a note, and a reserved key is refused silently:
1. When a new key is already used by another action, the other action is unbound silently with a note (`controls_menu.gd:115-118`). Choose: keep this, show a conflict warning before the change, or swap the two keys.
2. Keys reserved for fixed actions are refused silently (`controls.gd` `rebind` returns "" for a reserved key). Choose: keep silent, or show a message.
Decide also: whether the list of rebindable actions (`REBINDABLE`, `controls.gd` lines 26-32) stays as it is.

## Facts it rests on
- Rebinding rules (K-ui-controls.md section 2, Controls menu).
- The rebind list is `REBINDABLE` in `controls.gd` (K-ui-controls.md section 3).
- The breadth answer: keep the input map (02-breadth.md branch 27).

## Resolution
Closed 2026-12-21 (D310). "Take all six". The key map stays; rebinding a used key unbinds the other action with a note; a reserved key is refused with a message (today it is silent).

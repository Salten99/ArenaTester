# Help screen rewrite
Type: grilling
Branch: 27 Controls and input
Status: closed
Blocked by: Keep the input map and rebinding; Gamepad action map
Needs from other branches: 26-02 Which screens 2.0 has (where help lives)
Sources: 02-breadth.md branch 27 ("fix the help"); 00-state/K-ui-controls.md section 6, section 8 items 2 and 4, section 10 questions 2 and 3

## Question
What does the help show, and does a release player get help? Keep as built: the help text in `scripts/ui/hud.gd:28-37` stays as it is, and F1 works in debug builds only.
Decide:
1. The list of keys: every bound action is listed (today it is incomplete), with keyboard keys and gamepad buttons (after the gamepad map).
2. The row "V race skill": keep, or remove. (No race-skill action exists; V is throw_knife.)
3. Whether a release player sees help at all. (Today F1 is blocked in a release build, so a release player has no help screen.)
4. Where help appears: an F1 overlay, a menu screen, or both.

## Facts it rests on
- The F1 help text is `scripts/ui/hud.gd:28-37` (K-ui-controls.md section 6).
- The help says "V race skill", and `controls.gd:9` binds V to throw_knife. No race-skill action exists (K-ui-controls.md section 8 item 2).
- Bound actions missing from the help: F interact, X mount, M and Tab valley map, O retro look, H potion, C sidearm, Z spyglass, 1 2 3 choices (K-ui-controls.md section 6).
- F1 is gated to debug builds (`arena/debug_tools.gd:15-16`), so a release build has no help (K-ui-controls.md section 4).

## Resolution
Closed 2026-12-21 (D456), PROVISIONAL: revisit once its prototype or recording exists (D187). "Take all seven". The help screen is rewritten for 2.0's controls and works in release builds.

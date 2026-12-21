# What the in-fight HUD shows
Type: grilling
Branch: 26 UI, HUD and menus
Status: closed
Blocked by: Which screens 2.0 has
Needs from other branches: 27-06 Help screen rewrite (help screen keys); 23-10 Feedback kit: hit-stop, squash, shake and jolt (effect and hit feedback); 31-10 Performance budgets: a windowed frame-time test (valley only; the HUD update cost is still unchecked)
Sources: 00-state/K-ui-controls.md section 2 (HUD table) and section 9 (unchecked); 02-breadth.md branch 26

## Question
Which HUD elements stay in 2.0? Keep as built: every row stays where it is in the HUD today. Each row, keep, move, or cut:
- God name and HP.
- Abilities (signature, special, ultimate).
- Wave and enemy count.
- Level, XP, potions, supplies.
- Godly gifts list.
- Boss bar.
- Aim reticle and charge bar.
- Spyglass identify text.
- Message line.
- Choice panel (befriend or attack and other choices).
- Stats: FPS, attackers, seed (shown only with F1 help or god mode).
- Screen flash.
- Help text toggle (F1).
Decide also: whether the stats lines move to a debug overlay, and whether tutorial prompts appear on screen (not located in the state report: unchecked).

## Facts it rests on
- The HUD table is from `scripts/ui/hud.gd` (K-ui-controls.md section 2).
- The stats lines are written every update, shown only with F1 or god mode (`hud.gd:119, 215`); whether the update runs every frame is unchecked.
- Tutorial prompts: unchecked (`tutorial_arena.gd` not read).

## Resolution
Closed 2026-12-21 (D453), PROVISIONAL: revisit once its prototype or recording exists (D187). "Take all seven". The in-fight HUD keeps its rows where they are.

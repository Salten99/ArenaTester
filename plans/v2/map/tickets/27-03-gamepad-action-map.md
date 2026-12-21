# Gamepad action map
Type: grilling
Branch: 27 Controls and input
Status: closed
Blocked by: Controls and input: earlier decisions; Gamepad button support research
Needs from other branches: 08-03 Light attack and combo: keep, rework or rebuild (attack); 08-04 Heavy attack and heavy charge (heavy attack); 06-06 Slide: which time stays (slide); 06-05 Dash, dodge and the god dash rows (dash and dodge); 09-07 Sidearms: the bow and the staff on C and the wheel (switch weapon); 06-03 Walk, run, sprint and acceleration: keep, rework or rebuild (sprint); 06-04 Jump, charged jump, fall gravity and double jump (double jump)
Sources: 01-brief.md (full gamepad support); 00-state/K-ui-controls.md section 3 (the action list); 02-breadth.md branch 27

## Question
Which gamepad button or stick does each action use? Decide:
1. Movement: left stick, or left stick plus a button for sprint.
2. Camera: right stick (and whether the camera has a sensitivity option).
3. Each of the actions in the list below: one button each, with the layout chosen (for example one standard layout, or a layout the user picks).
Actions to map (from `controls.gd`): move (forward, back, left, right), jump, sprint, dodge, signature ability, special ability, ultimate ability, throw weapon (hold for force), throw knife, drink potion, sidearm, spyglass (hold), camera view, interact, mount, valley map, retro look, release mouse (pause), light attack, heavy attack, slide, switch weapon, choose 1/2/3.
4. Whether any action has no gamepad button (for example retro look or the valley map) and stays keyboard only.

## Facts it rests on
- The brief targets Windows with mouse and keys plus gamepad (R2-11): any action left without a gamepad button is a gap against that, to be named here.
- The action list and the keys are in `controls.gd` (K-ui-controls.md section 3).
- No gamepad binding exists (K-ui-controls.md section 3).

## Resolution
Closed 2026-12-21 (D455), PROVISIONAL: revisit once its prototype or recording exists (D187). "Take all seven". Claude drafts a standard gamepad layout (left stick move, right stick camera with sensitivity) for the user to tune.

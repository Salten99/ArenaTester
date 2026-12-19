# Gamepad action map
Type: grilling
Branch: 27 Controls and input
Status: open
Blocked by: Controls and input: earlier decisions; Gamepad button support research
Needs from other branches: 8: which combat actions exist (attack, heavy attack, slide, dodge, switch weapon); 6: movement actions (dash, double jump, sprint)
Sources: 01-brief.md (full gamepad support); 00-state/K-ui-controls.md section 3 (the action list); 02-breadth.md branch 27

## Question
Which gamepad button or stick does each action use? Decide:
1. Movement: left stick, or left stick plus a button for sprint.
2. Camera: right stick (and whether the camera has a sensitivity option).
3. Each of the actions in the list below: one button each, with the layout chosen (for example one standard layout, or a layout the user picks).
Actions to map (from `controls.gd`): move (forward, back, left, right), jump, sprint, dodge, signature ability, special ability, ultimate ability, throw weapon (hold for force), throw knife, drink potion, sidearm, spyglass (hold), camera view, interact, mount, valley map, retro look, release mouse (pause), light attack, heavy attack, slide, switch weapon, choose 1/2/3.
4. Whether any action has no gamepad button (for example retro look or the valley map) and stays keyboard only.

## Facts it rests on
- The action list and the keys are in `controls.gd` (K-ui-controls.md section 3).
- No gamepad binding exists (K-ui-controls.md section 3).

## Resolution
(empty until closed)

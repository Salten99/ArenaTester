# Accessibility basics
Type: grilling
Branch: 26 UI, HUD and menus
Status: closed
Blocked by: Which screens 2.0 has
Needs from other branches: 23-04 Three screen effects: shockwave, cut line, flash (effects that flash or shake the screen); 24-04 Which events get a sound in 2.0 (sound cues that need a visual stand-in)
Sources: 00-state/K-ui-controls.md section 5 (no accessibility options found) and section 10 question 6; 01-brief.md ("settings and accessibility basics"); 02-breadth.md branch 26; the old plan's list "text size, colour-blind modes, screen shake toggle" (00-plan-for-the-plan.md Part 5.1, branch 26)

## Question
Which accessibility options does 2.0 have? Cap: five items. Choose at most five from this list, yes or no for each:
- Subtitles or captions for sound cues.
- Colour-blind mode (health, stamina and XP are shown as text and bars; no alternative pattern exists).
- Text size.
- Screen shake on or off, or a strength slider.
- Screen flash on or off (`hud.gd:230` has no toggle).
- Hold-to-toggle options for held keys (sprint, aim, spyglass, charge).
- One-handed remap (keyboard side only).
Decide also: whether any of these are on by default.

## Facts it rests on
- None of these options exists today (K-ui-controls.md section 5).
- The screen flash has no toggle (`hud.gd:230`).
- Fonts are set in code (`ui_style.gd`), so text size has no setting today (K-ui-controls.md section 5).

## Resolution
Closed 2026-12-21 (D452), PROVISIONAL: revisit once its prototype or recording exists (D187). "Take all seven". Five accessibility options: captions for sound cues, colour-blind-safe colours, a screen-shake slider, hold-or-toggle for held keys, text size.

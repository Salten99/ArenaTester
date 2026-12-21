# Tools: the Sculta compiler
Type: grilling
Branch: 32 Tools
Status: closed
Blocked by: none
Needs from other branches: none
Informs: 28-10 Asset production plan: the blocked Round 3 weapon rebuild (the Sculta compiler decision can be made before the Round 3 rebuild)
Sources: 00-state/M-branches-tools.md section 5 and section 4; 00-state/F-art.md section 1 and section 8; 00-state/L-paper-trail.md section 1.1 (Sculta row, blocked)

## Question
The Sculta compiler is missing from this PC. Choices: (a) find a copy on the user's other machine and bring it over, (b) rewrite a compiler, (c) drop Sculta and keep the outputs already made (68 `.glb` files in `mockups/sculta/new_glb/`). The user chooses.

## Facts it rests on
- Search by Lane M found no definition of `extrude2d`, `loft` or a `.sculta` reader on this PC (00-state/M-branches-tools.md section 5).
- 68 `.sculta` scripts and 68 `.glb` outputs exist; the outputs were compiled somewhere else (unchecked where) (00-state/F-art.md section 1).
- The Round 3 rebuild is blocked by the missing compiler (00-state/L-paper-trail.md section 1.1).

## Resolution
Closed 2026-12-21 (D248). "Drop Sculta". Sculta is dropped (fits D240): the 68 .sculta scripts and their 68 models go when building starts; weapons come from Polyfork, free models or the user.

# Seat 2: Art director and technical artist

Checked: BRIEF, 01-brief, the map index, fog files for 12, 18-23 and 28, and ticket text for 12-02, 12-06, 12-07, 18-12, 18-13, 18-15, 18-21, 20-01 to 20-10, 21-14, 22-02 to 22-08, 23-02, 23-03 and 28-01 to 28-12. Ledger rows D23-D32 and D154-D157. Unchecked: the 00-state lane files and the Polyfork catalogue.

## 1. Top risks
1. **The look never locks, so the art chain waits.** 20-02 needs the user's picks. 20-03, 20-04, 20-08 and 20-09 queue behind it, then 22, 23 and 28. Mitigation: one user session to pick the look, starting from the three pictures in `mockups/sculta/style_ref/`.
2. **Mixed sources will not match.** Polyfork, KayKit, Quaternius, the user's models and the 1,092 stand-ins differ in scale, origin, texture size and face count. No ticket writes an import rule or a checker. Mitigation: an import-rules ticket and checker, blocked by 20-04.
3. **The licence check runs after the prototype.** 4,303 Polyfork models have no per-model licence check (20-03, 20-05). Mitigation: build the prototype from CC0 sources only, or make 20-05 a blocker of 20-03.

## 2. Missing or wrong decisions
- **22-02, 22-03 and 23-02 say "Blocked by: none".** Each depends on the look. Block 22-02 and 22-03 on 20-03, and 23-02 on 20-04.
- **20-10 says "Blocked by: none".** It needs 12-06, 12-07 and 17-14. Block it on them.
- **20-06 and 20-09 are out of order.** Close 20-06 (which files count as generated) before 20-09 (replacement order).
- **Missing: a texture policy.** 28-02 lists textures, but no ticket sets formats or a rule for mixed sources. 20-04 asks only for texture size.
- **Missing: an origin, scale and pivot rule for imports.** Modular pieces (18-15, 28-04) need it.
- **Missing: a close date for stand-in replacement.** D24 keeps the 1,092 generated models. 20-09 offers "keep until the art pass ends". D154 bans generated assets in the finished game, so that option needs a fixed date before release.

## 3. Assumptions I'd challenge
- The look can be picked from screenshots alone. 22-04 and 22-05 depend on it.
- Free models can be matched to one style by hand. 20-04 gives no method.
- The user can make the hand-made set (20-08, about eight candidate groups) in 5 to 10 hours a week.
- The retro filter stays. 22-02 says the code default is on and the HANDOFF says off.

## 4. Recommendations
1. Ask the user for the 20-01 and 20-02 picks in one session. Run 20-03 from checked sources only.
2. Add tickets: "Import rules and checker" (scale, origin, up axis, texture size, face budget per kind) and "Texture policy across sources". Both blocked by 20-04.
3. Fix the blockers listed in section 2.
4. Close 20-06 before 20-09. Give stand-in replacement a fixed close in 20-09.
5. Cap the hand-made model count in 20-08 by hours, not by a list.
6. Settle the Fire skin once (12-06) before the other three skins (12-07, 22-07).

## 5. What I'd rule out
- Shipping any `gen/` stand-in or script-made `own/` file (D154, 20-06).
- Building any prototype or model from Polyfork picks before their licence is checked (D25, 20-05).
- A separate look for effects (23-02 option C) without a written reason.
- Keeping the 27-cell Voronoi Fire shader (22-07 option A) before 31-02 gives target-machine numbers.

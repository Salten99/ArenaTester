# Stretch fix: all clips or only the spawn clips
Type: grilling
Branch: 21 Characters, creatures and animation
Status: closed
Blocked by: none
Needs from other branches: none
Sources: `docs/archive/AUDIT_2026-12-19b.md` item 7; plans/v2/00-state/N-bugs.md row A19b-7 (status LEFT); lane G sections 5, 11 (items 2 and 6), 12 (question 6)

## Question
The zero-scale fix (`_no_zero_scale`) turns zero-size scale keys into full size on load. It is applied to every KayKit clip. Keep as built: the zero-scale fix applied to every KayKit clip, as today. . The audit asks the user to choose: all clips, or only the `Spawn_*` clips? And should a test check that no clip has a zero-scale key on purpose?

## Facts it rests on
- The fix: `game/scripts/visual/character_model.gd` lines 1264 and 1276-1287; commit cdc94fc for the spawn-only version (lane N, A19b-7).
- The throws library skips this fix (`_refit` only, lines 1235-1238). Whether its clips have zero-scale keys is unchecked (lane G section 5).
- Test coverage of `_no_zero_scale`: none found by name (lane G section 5).

## Resolution
Closed 2026-12-21 (D245). "Every clip, add a test". The zero-scale fix stays on every KayKit clip, as built, and a test is added that no clip ends up at zero size (built when building starts, D187).

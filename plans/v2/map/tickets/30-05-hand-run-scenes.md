# Testing and quality: the hand-run scenes
Type: grilling
Branch: 30 Testing and quality
Status: closed
Blocked by: none
Needs from other branches: 32-05 which tools 2.0 keeps (which tools the 2.0 tool set keeps)
Sources: 00-state/A-build-tests.md "Questions for the user" item 3 and the table "Hand-run scenes in game/tests"; 00-state/N-bugs.md LEAN-4 (user kept all 9 in the 2026-12-18 review)

## Question
Nine hand-run scenes sit in `game/tests` and are not in the suite: clip_probe, clip_shots, move_shots, setting_shots, retarget_human, retarget_ual, fx_preview, art_checklist, anim_library. The user kept all nine in the earlier review. Does 2.0 keep all nine, retire some, or move some to the tool set (branch 32)?
Keep as built: all nine scenes stay. Two of them write into the repo (retarget_human, retarget_ual) and were not run.

## Facts it rests on
- The user kept all nine tool scenes (00-state/N-bugs.md LEAN-4).
- clip_probe was run by Lane A (exit 0). Four windowed scenes and two repo-writing scenes were not run (00-state/A-build-tests.md table).
- Two of the scenes are also in the suite (`test_art_checklist`, `test_anim_library`) (00-state/A-build-tests.md).

## Resolution
Closed 2026-12-21 (D351). "Take both". All nine hand-run scenes stay (D237); the two that write into the repo (retarget_human, retarget_ual) are run once to check them.

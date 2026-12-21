# Asset production plan: order for replacing stand-in models
Type: grilling
Branch: 28 Asset production plan
Status: closed
Blocked by: Asset production plan: who makes each asset; Asset production plan: master asset list
Needs from other branches: 20-03 Look prototype: the same scene in 2-3 looks (the chosen look (which stand-ins fail it))
Sources: 00-decisions-ledger.md D24 (keep generated models until each is replaced; do not delete unless asked); 00-state/F-art.md sections 1 and 6; 00-state/L-paper-trail.md section 1.1 (row "Replace gen/ by hand or wait"); 00-state/STATE.md section 6

## Question
In what order are the 1,092 stand-in models in `gen/` replaced?
Keep as built: the stand-ins stay in `gen/` until each one is replaced, and nothing is deleted. Options: by kind (people, creatures, weapons, props, world), by the branch that needs them, or all at once before 2.0 build. Also: when a stand-in is replaced, is it deleted, or kept until the 2.0 release? D24 says do not delete unless asked, so the question includes when deletion is allowed.

## Facts it rests on
- 1,092 files in `gen/`, all script-made, and the generator scripts named in `game/models/README.md` are not in this repo (00-state/F-art.md sections 1, 6).
- D24: keep until each is replaced; do not delete unless asked.

## Resolution
Closed 2026-12-21 (D460), PROVISIONAL: revisit once its prototype or recording exists (D187). "Take all eleven". Stand-ins are replaced kind by kind as each system is built.

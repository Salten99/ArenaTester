# Tools: which tools 2.0 keeps
Type: grilling
Branch: 32 Tools
Status: closed
Blocked by: Tools: earlier decisions
Needs from other branches: 34-02 what each run writes to the log (the logging tool)
Informs: 30-05 Testing and quality: the hand-run scenes (which tools stay can be decided before which hand-run scenes stay)
Sources: 02-breadth.md row 32 ("keep what helps 2.0 (harness, map and sketch tools)"); 00-state/M-branches-tools.md section 4 (full tool table); 00-plan-for-the-plan.md section 5.1 branch 32 (list of tools)

## Question
Which tools does 2.0 keep, by name? Candidates from the lanes: the agent harness (`agent-harness/`), the map tool and sketch tool (destruction plan), the level planner (`docs/level_planner.html`), the feel lab (ticket "Tools: the feel lab"), the test runner (`tools/run_tests.bat`), `play.bat`, `open_editor.bat`, `pixelfx_scene.py`, `make_player_body.py`, `render_turnaround.py`. Each is kept, changed or retired.
Keep as built: every tool in the list stays. The map tool's open questions are in branch 18, not here.

## Facts it rests on
- Tool table with what each does, what it needs and its gaps: 00-state/M-branches-tools.md section 4.
- The map tool stays in the plan (D22, 00-decisions-ledger.md).

## Resolution
Closed 2026-12-21 (D345). "Take all three". Every tool stays: the agent harness, the map and sketch tools, the level planner, the feel lab, the test runner.

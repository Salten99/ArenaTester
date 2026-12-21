# Tools: the agent harness
Type: task
Branch: 32 Tools
Status: closed
Blocked by: none
Needs from other branches: 30-01 earlier decisions (whether the harness runs the test suites)
Sources: 00-state/M-branches-tools.md section 4 (`agent-harness/`, depends on `cli-anything-godot`); 00-state/I-performance.md ("Windowed numbers": the harness is a tuning CLI with no frame-time command)

## Question
Does the agent harness run on this PC? Check: is `cli-anything-godot` installed, does `tuning check` run, and does `ARENA.md` still describe the current commands. Output: a yes or no for each, and the commands that fail. Keeping it is a decision in ticket "Tools: which tools 2.0 keeps".

## Facts it rests on
- Harness is a command-line tool with `tuning`, `data`, `test` and `engine` groups; it uses the Godot console exe as backend (00-state/M-branches-tools.md section 4; 00-state/I-performance.md).
- Its package dependency is not checked (00-state/M-branches-tools.md section 4).

## Resolution
Closed 2026-12-21 (D473), PROVISIONAL: revisit once its prototype or recording exists (D187). "Take all thirteen". Claude checks the agent harness at build start.

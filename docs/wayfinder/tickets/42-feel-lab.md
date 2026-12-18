# A feel lab: Claude plays the running game
Type: wayfinder:grilling (HITL) · Status: open · Assignee: — · Blocked by: —

Part of the [Small Magic overhaul](../../../plans/small-magic-overhaul/PLAN.md). Background: [analysis](../../../plans/small-magic-overhaul/00-analysis.md), [brief](../../../plans/small-magic-overhaul/01-brief.md). Added 2026-12-18.

## Question

Claude can only judge feel from code and headless tests today. Godot AI (github.com/hi-godot/godot-ai, MIT, Godot 4.7+) is an editor add-on that lets Claude Code run the game, send it key and gamepad input, take screenshots of the running game, and read the profiler and performance monitors. That would turn feel into numbers: press-to-hit time, how many frames hit-stop really shows, frame times in a real window at 1080p (which the bench in [ticket 17](17-destruction-bench.md) needs). Decide:
- Whether to install it: it adds `addons/godot_ai/` and an autoload, and needs uv (a Python tool) on your PC.
- Its usage data is on by default; switch it off in its settings.
- Which checks it runs, and whether they become a repeatable script next to `tools\run_tests.bat`: combo press-to-hit time, dodge-cancel timing, a screenshot strip of each hit, the frame-time report for each bench phase.
- That `tools\run_tests.bat` still passes with the add-on in the project.

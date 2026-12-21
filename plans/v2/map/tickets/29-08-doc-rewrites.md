# Code architecture and health: which docs are rewritten, and when
Type: grilling
Branch: 29 Code architecture and health
Status: closed
Blocked by: none
Needs from other branches: none
Sources: 00-decisions-ledger.md D8 (CLAUDE.md is rewritten after Stage 0, not before); 00-plan-for-the-plan.md Part 2 H2 and H3; 00-state/A-build-tests.md "Contradictions with docs"; 00-state/B-code.md "Autoload and docs check"

## Question
Which docs are rewritten as part of 2.0 code health, and in what order? Stage 0 is done, so H2 (CLAUDE.md) is due now. Candidates named in the lane reports: `CLAUDE.md` (says the valley code was removed on 2026-11-19), `HANDOFF.md` (69 valley tests, and a test-run line now out of date), `CODE_MAP.md` (player.gd about 1,500 lines), `ARCHITECTURE.md` (lists `DataCheck` and `RetroLook` as autoload files; they are not autoloads). Question: rewrite each now in one pass, or each when its system changes? Does CLAUDE.md get rewritten now or after the 2.0 plan ends?
Keep as built: each doc stays as it is until its system changes.

## Facts it rests on
- H2: CLAUDE.md rewritten after Stage 0, in one go (00-plan-for-the-plan.md Part 2).
- CLAUDE.md says the valley code was removed on 2026-11-19; the valley code is in the repo (00-state/A-build-tests.md "Contradictions with docs").
- `ARCHITECTURE.md` lists `DataCheck` and `RetroLook` as autoload files; they are `class_name` scripts, not autoloads (00-state/B-code.md summary item 10).

## Resolution
Closed 2026-12-21 (D246). "CLAUDE.md now, the rest later". CLAUDE.md's out-of-date lines are fixed now (done 2026-12-21: the valley is back and is the main mode); HANDOFF.md, CODE_MAP.md and ARCHITECTURE.md are each rewritten when their system is built.

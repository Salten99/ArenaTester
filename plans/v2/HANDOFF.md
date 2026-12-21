# Handoff: the 2.0 plan, at the start of Stage 5

Written 2026-12-20. Repo `C:\Users\samue\Desktop\ArenaGame`, branch `valley-mode`, last commit `d327f42`, working tree clean. 19 local commits since `origin/valley-mode` (`0ec2280`) are **not pushed**. Push only with the user's OK; when to push is ticket 33-07.

## Where it stands
- The deep plan (grilling → wayfinder map → council → fold-back) is complete. **[PLAN.md](PLAN.md) was approved by the user on 2026-12-20 (D162).** Stage 5, working the map, has just started; no Stage 5 ticket is closed yet.
- The map: [map/MAP.md](map/MAP.md), with 360 tickets (346 open) in 34 branches. It has no loops, and coverage is 420 items with 0 gaps.
- Dashboard: https://claude.ai/artifact/6YvPuUnmv8sGPN7vBaYmEq. Stages 0-4 show as done; Stage 5 is at 0.
- Last offer to the user, unanswered: run the 22 AFK checking tasks while they play.

## Read first, in this order
1. [PLAN.md](PLAN.md): destination, scope, how we work, risks, the work order.
2. [01-brief.md](01-brief.md): what 2.0 is.
3. [00-decisions-ledger.md](00-decisions-ledger.md): D1-D162. The newest rows (D154-D162) override older ones.
4. [map/TICKET-RULES.md](map/TICKET-RULES.md): the ticket format.
5. [03-council.md](03-council.md): only if you need the reasons behind the work order.

## The rules that matter (from the user)
- **Plan first, then build (D187):** no playtests and no building until the whole game is planned; then each chunk piece by piece. Skip tickets that wait on a recording (06-02, 07-04, 08-06 and their dependents) and keep planning the rest.
- **One decision ticket per session.** Ask through AskUserQuestion: multiple choice, recommendation first and marked "(Recommended)", an Other box, at most 4 questions per call. Task and research tickets run alongside as AFK work.
- **"Keep as built" is option one** wherever something exists (D160). Earlier-decisions tickets are worked in batches.
- **Map check after every 10 closed tickets** (R3-2). Not yet decided by the user: the council's "open count must drop, else cut something".
- **No design or balance choice the user didn't make.** Ask first. Never invent names except places. Gods go by titles.
- **No generated assets of any kind** in the finished game (D154). Today's generated models stay until each one is replaced.
- Plain language: the user is new to Godot. Commit after each step and end the message with `Co-Authored-By: Claude <noreply@anthropic.com>`.
- Python: `C:/ProgramData/anaconda3/python.exe` (bare `python` isn't on PATH). Run `tools\run_tests.bat` after any game code change.

## Next steps (PLAN.md "The frontier")
0. **Playtests wait until planning is done (D187).** The notes sheet is ready at `playtests/2026-12-20-feel-recording.md` for when the play phase starts.
1. **AFK checks (Claude):** 07-02, 08-02, 09-02, 13-04, 13-06, 14-02, 14-05, 14-09, 15-03, 17-02, 17-03, 23-11, 24-07, 26-12, 27-05, 27-08, 28-09, 29-09, 29-11, 30-04, 31-05, 34-08. These are read and measure only: write findings into each ticket under `## Findings` and set `Status: findings ready`. The user's review closes a ticket. Split them among parallel agents by file; no two agents edit the same ticket.
   - **Waiting on the user's review:** findings in 20-05, 21-02, 24-05, 27-02, 28-06, 28-07.
   - **27-02:** its Godot docs half is unchecked (the docs site returned HTTP 429); rerun it.
   - **33-11** (the building estimate) runs after 33-02.
2. **Earlier-decisions batch:** the 34 `BB-01` tickets in about five sessions:

   | Session | Branches |
   |---|---|
   | Direction | 1-5 |
   | Player | 6-12 |
   | World | 13-19 |
   | Look and sound | 20-27 |
   | Making it | 28-34 |

3. **The tickets that hold up the most others**, in order: 01-02 pillars, 33-03 weekly rhythm, 33-04 cut rule, 01-04 smallest 2.0 (after 03-02), 05-02, 26-02, 16-07, 29-02, 08-21, 09-03, 08-19, then 20-01 and 20-02.
4. **The first piece:** 01-04 names it. Work the tickets it needs, build it, playtest it, fold the lessons back in.

## Working a ticket
- Open it, check its Facts against the code (facts are yours to find, never the user's), then ask its Question.
- Write the answer under `## Resolution` with the user's words and the date, and set `Status: closed`.
- Add a ledger row for any real decision: the next id is D163.
- Then rerun the tools:
  - `C:/ProgramData/anaconda3/python.exe plans/v2/map/make_map.py` rebuilds MAP.md (the frontier and every ticket), `map/needs.md` and the dashboard ticket counts.
  - `.../map/check_links.py` must print `problems 0` and `cycles 0`. It reads only the first id of each item. The full check, which reads every id in the `Blocked by` and `Needs` lines, also gave 0 cycles at d327f42.
  - `.../map/coverage.py` must print 0 gaps. Pin new ledger rows by hand in `map/coverage-extra.md` in the form `- group | item | where | reason`.
  - Refresh `map/index.txt` after adding or renaming tickets.
- `Informs:` lines in a ticket don't block; `Blocked by` and `Needs from other branches` do.
- **Updating the dashboard** (see [dashboard/README.md](dashboard/README.md)):
  1. Edit the stage list in `dashboard/make.py` and run it, then run `make_map.py`.
  2. Upload `dashboard/stages.json` and `dashboard/branches.json` with `upload_asset` to artifact `2cf2a7ec-84c2-49e6-b5eb-4f0a8b2f0eba`.
  3. Use `db_write update` on `datasets/stages` and `datasets/branches` (stages version 11, branches version 12, 2026-12-21; run make.py then map/make_map.py before uploading; read with `db_get` if unsure), with the new `/_blob` url and a fresh `updated.at`. `ifVersion` must match; read with `db_get` if unsure.

## Open items outside the work order
- **H2:** rewrite CLAUDE.md after Stage 0. That is now ticket 29-08 (doc rewrites).
- **H3:** clean up branches. That is now ticket 33-06.
- **33-09:** when `valley-mode` merges into `main`. Reopened, because building now starts piece by piece.
- **Pantheon Valley's paper fights** exist only on branch `claude/festive-meitner-b5a1be`. They are the subject of ticket 15-02.
- `shots/` screenshots are gitignored and local only.

## Folder map (`plans/v2/`)
| File | What |
|---|---|
| `00-*` | Stage 0: state, sources, ledger, plan for the plan |
| `01-*` | Stage 1 answers and the brief |
| `02-*` | Breadth, coverage, links |
| `03-council.md`, `council/` | Stage 3 |
| `PLAN.md` | The approved plan |
| `map/` | MAP.md, tickets/, fog/, tools, rules, links files |
| `dashboard/` | Progress data and its script |

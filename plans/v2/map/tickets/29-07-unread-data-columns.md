# Code architecture and health: unread data columns and tables
Type: grilling
Branch: 29 Code architecture and health
Status: closed
Blocked by: Code architecture and health: earlier decisions
Needs from other branches: 04-07 starting options table (which progression tables 2.0 keeps); 12-02 Do races exist in 2.0, and what do they do (whether races exist in 2.0 and which stats they use)
Sources: 00-state/N-bugs.md LEAN-1, LEAN-2; 00-state/L-paper-trail.md section 1.1 (unread tables, race stat columns); 02-breadth.md row 4 ("clear out or wire the unread tables")

## Question
`races.json` has 24 stat columns that nothing reads; more unread columns sit in gods, units, weapons and abilities. The user kept every `races.json` column in the earlier lean review (LEAN-1). Does 2.0 keep them, wire them up, or clear them out? The answer is asked per table.
Keep as built: every column and table stays as it is today. Decision on races belongs to branch 12; this ticket covers the data format only.

## Facts it rests on
- `races.json` has 24 stat columns unread; the user kept them in the 2026-12-18 review (00-state/N-bugs.md LEAN-1).
- The Rings spell code (`_rings`) is kept by the user's earlier answer (LEAN-2, status UNCHECKED for this part).
- The data files are `game/data/*.json`, edited directly (CLAUDE.md).

## Resolution
Closed 2026-12-21 (D308). "Take all six". Unread data columns and tables are cleared when each system is built.

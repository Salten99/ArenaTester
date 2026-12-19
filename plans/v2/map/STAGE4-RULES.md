# Stage 4 fold-in: rules for the editing agents

Repo C:\Users\samue\Desktop\ArenaGame. Read first: map/TICKET-RULES.md (ticket format and rules 1-7), plans/v2/03-council.md (the fix list, under "Map fixes the seats found", and the user's answers), plans/v2/01-brief.md, map/index.txt. Ledger D154-D161 in plans/v2/00-decisions-ledger.md are the newest decisions.

You own only the ticket files in your branch range. Do these, in order:

1. **Council fixes.** Apply every item in 03-council.md "Map fixes the seats found" whose ticket is in your range. That covers wrong blockers, duplicates and merges, wrong questions, missing tickets and additions. For a duplicate, close the lesser ticket: set `Status: closed (duplicate)` and write the holder in its Resolution. Move its question lines into the holder. New tickets follow TICKET-RULES.md exactly, with the next free number in the branch and a Sources line of `03-council.md (seat N)`. Before you apply a fix, open the ticket and check it against the facts. If a fix turns out wrong, skip it and say why.

2. **"Keep as built" first (D160).** In every open grilling ticket in your range that asks about something that already exists in the game (keep, rework, rebuild, change, drop), make the first option `Keep as built: <one line on what that means today>`. Leave the other options as they are. Tickets about things that don't exist yet get no such option. This is not a recommendation; it is the first choice in the list.

3. **Build as we go (D159).** Any ticket text that says "before building", "after planning ends" or "every ticket closed" now means: a piece is built and playtested once its own tickets and the tickets it needs are closed. Reword only where the old rule is stated as a fact.

4. Never add answers or recommendations. Use plain language. Never invent names.

Edit only ticket files in your range. Do not edit MAP.md, index.txt or other agents' ranges. No git, no Godot.

Reply with:
- (a) the fixes applied, one line each;
- (b) fixes skipped, and why;
- (c) the new tickets (id and title);
- (d) **edits needed outside your range**: for example "add 26-10 to the Needs line of 15-07", each with its reason.

# Seat 1: Action-combat designer (branches 6-11, 13-14)

Checked against the ticket files, fog files, breadth table, 02-links.md and ledger D154-D157. I did not open any .gd file, so code facts come from the tickets and are unchecked.

## 1. Top risks

1. **Feel is judged blind.** Nobody has played 2.0. About 20 tickets wait on recordings (06-02, 07-04, 08-06, 08-07, 08-10). Mitigation: record the five prototypes in one fixed session, and close them first.
2. **Too many micro-decisions.** Branches 6-9 hold about 90 tickets, most asking keep, rework or rebuild per part (08-11 has nine parts). At 5-10 hours a week this will not close. Mitigation: one "keep as built" answer per branch; the user names only the parts to change.
3. **Central gates stall the branch.** 09-03 blocks eight tickets. 08-02 blocks five. 08-19 blocks 08-10. Answer these first.
4. **Conflicting numbers.** Base health is 400 in code and 600 in D105 (08-17). Slide has two durations (06-06). Dune Keeper's sand moves are "built" in one source and "need work" in another (10-06). Mitigation: a read-only code-check ticket for each before grilling.
5. **Stand-in models mislead the feel call.** Many combat models are placeholders (14-09, 20-09). Mitigation: a note on each feel ticket.

## 2. Missing or wrong decisions

- **Missing: a feel target.** No ticket says what good feel means. Add one grilling ticket in branch 8 before 08-03.
- **Missing: navigation owner.** 13-09 says no plan names one. Add a ticket, or Claude decides and says so.
- **Wrong question: 14-13.** It asks for a mix in each of 11 regions and can never close. Re-ask as: keep the current mix, or retune only regions 17-04 keeps.
- **Wrong question: 06-14.** "Which branch owns steering" is a filing matter. Claude decides it.
- **Empty question: 08-20.** It has a title but no options. Give three spacing choices.
- **Duplicate: 11-06 and 29-04.** Both move feel numbers to tuning. Keep one.

## 3. Assumptions I'd challenge

- That every part stays until cut. The brief says "everything is open," so the map has no default. "Keep as built, cut on request" would shrink the work.
- That the arena test scene judges valley feel (06-08, 06-11, 06-13).
- That grab, chain, throw and knife each need a full decision. Together they are about 1,000 lines of code and about 20 tickets.

## 4. Recommendations

1. Answer 09-03, 08-02 and 08-19 first.
2. Turn the grilling tickets in branches 6-9 into one "keep as built" question per branch.
3. Close 06-02, 07-04 and 08-06 in one recorded session.
4. Add the feel-target and navigation-owner tickets.
5. Re-ask 14-13 and 08-20 as above.
6. Run code checks 08-17, 06-06, 10-06 and 06-05 before grilling them.
7. Decide now which of grab, chain, throw and knife stay in 2.0. A cut saves about 20 tickets.

## 5. What I'd rule out

- Rebuilding the melee system. The breadth answer is "decide in its tickets."
- Lock-on as a new system (07-06). Nothing has it, and D50 says aim anywhere.
- A stagger, knockdown or get-up clip pass (13-07, 21-05) before 2.0. Use existing hit and death clips.
- Shelved gods' statuses as live code. Park data only (D157).
- Ride ultimate steering changes until 10-07 and 06-14 close.

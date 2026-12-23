# Modes and flow: how long a run lasts in each mode
Type: grilling
Branch: 03 Modes and flow
Status: closed
Blocked by: Modes and flow: which modes stay and what happens to the rest
Needs from other branches: 14-03 Arena wave mix and count (how many waves a Play run has and what ends the last one)
Sources: ticket 06 (plans/wayfinder/tickets/06-run-loop.md: "How long a good run should last"); L-paper-trail.md X11 and section 1.4 (pivot memory, status UNCLEAR for 2.0); ledger D75; 00-state/D-modes.md section 3 (run length picker)

## Question
Keep as built (first option): Pantheon Valley keeps its 2 to 4 hour run (D75), Play stays endless and Field Battle stays one battle, as today.

What is the length of a run in each mode?
1. Pantheon Valley: keep the 2-4 hour run (D75, the 2026-11-18 pivot); set another length; or let the player pick a length at the start as the director does today (the length picker sets a fraction of the run).
2. Play: endless until the player dies or stops (today), or a set number of waves before the arena is cleared. (Choice of wave count is branch 14's; this ticket asks only the end style.)
3. Field Battle: one battle, as today, or a set number of battles.

## Facts it rests on
- D75 (ledger): run length 2 to 4 hours from arrival to the final battle; the 2.0 status is UNCLEAR.
- X11 (paper trail): the old Milestone 1 said a short run, 20-30 minutes (GodsGame DECISIONS line 34, 11-01); D84 is overtaken by D75.
- The director sets the length with a picker (run_director.gd; D-modes.md section 3).
- Play ends on death or when all wave_sizes waves are cleared (arena.gd:521-540; D-modes.md section 4; the location of wave_sizes is unchecked).

## Resolution
Closed 2026-12-21 (D276). "I want each run to take about that long but there is no time limit". A valley run is meant to take about 2-4 hours, but there is no time limit. Play stays endless; Field Battle stays one battle.

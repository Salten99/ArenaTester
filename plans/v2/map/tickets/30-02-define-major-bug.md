# Testing and quality: define a major bug
Type: grilling
Branch: 30 Testing and quality
Status: closed
Blocked by: none
Needs from other branches: 27-07 Debug keys in release builds (which debug keys ship); 34-02 what each run writes to the log (how runs are logged)
Sources: 00-state/STATE.md section 1 and the Stage 1 answer on "done" (done = no major bugs and smooth, correct play); 02-breadth.md row 30 ("define major bug"); 00-state/N-bugs.md (bug kinds BUG and DESIGN)

## Question
What counts as a major bug for 2.0? "Done" means no major bugs. The user has not defined "major". Write the definition as a list of kinds, with a rule for each.
Council addition (03-council.md, additions to existing tickets): a soft-lock screen with no way out counts as a major bug. Yes or no. Choices to decide: which kinds count (for example crash, soft-lock, lost save or score, wrong result in a mode, broken input, performance below budget). Each kind is yes or no for "major".

## Facts it rests on
- The Stage 1 answer: "done" means no major bugs, smooth and correct play (00-plan-for-the-plan.md Part 4 answers; 01-brief.md Destination).
- Bug kinds in the lane N table are BUG (pure) and DESIGN (needs a call) (00-state/N-bugs.md key).

## Resolution
Closed 2026-12-21 (D350). "Take both". A major bug is: a crash, a soft-lock (a screen with no way out), a lost save or profile, a wrong result in a mode, input that stops working, or frame time over budget (the 60 fps target, 31-03).

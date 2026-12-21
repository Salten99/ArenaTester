# Testing and quality: the hands-on feel check
Type: prototype
Branch: 30 Testing and quality
Status: closed
Blocked by: Testing and quality: define a major bug
Needs from other branches: 34-06 who plays, how many runs, and when (how the runs are logged and who plays); 08-01 earlier decisions (combat feel rules); 06-01 earlier decisions (movement feel rules)
Sources: 00-state/A-build-tests.md (the suite "can't judge feel"); 02-breadth.md row 30 ("a hands-on feel check"); 00-state/L-paper-trail.md row 42 ("feel lab", open, branch 30)

## Question
The suite cannot judge feel. What is the hands-on check, and when is it run? Choices to settle: who plays (the user, friends and family, or both); how many runs per check; what the pass line is (a checklist of feel points, or a rating); whether the check happens per piece as it is built, or once at the end. The feel lab (old ticket 42) is the tool side and is ticket "Tools: the feel lab" in branch 32.

## Facts it rests on
- The suite has no feel check; the test suite cannot judge feel (00-state/A-build-tests.md; 02-breadth.md row 30).
- Old ticket 42 (feel lab) is open (00-state/L-paper-trail.md section 2 row 42).

## Resolution
Closed 2026-12-21 (D466), PROVISIONAL: revisit once its prototype or recording exists (D187). "Take all eleven". The hands-on check: the user plays 3 runs per mode (D314) against a feel checklist from the pillars (D163).

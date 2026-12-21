# Replacing the stand-in models: order and who
Type: grilling
Branch: 20 Art direction and style guide
Status: closed
Blocked by: 20-04 Style guide: what it must fix; 20-06 Script-made models: which files count as generated
Needs from other branches: 28-05 Asset production plan: order for replacing stand-in models + 28-03 Asset production plan: who makes each asset (who makes each replacement and when)
Sources: lane F section 12 (question 1), section 11 (unchecked item 1); ledger D24; plans/v2/01-brief.md ("today's stay until replaced")

## Question
The 1,092 stand-ins stay until each one is replaced (fixed). In what order are they replaced, and by whom? Choices for the user to set:
- Keep as built: the stand-ins stay in game/models/gen/ until each is replaced (D24)
- By kind: people first, or creatures, weapons, props, buildings, plants?
- By scene: the Colosseum first, or the valley first?
- By source: user, free online, or Polyfork (licence checked, see 20-05)?
- Whether a stand-in is removed the moment its replacement is in, or kept until the 2.0 art pass ends.

Close (fixed, D154): before the finished game, each stand-in is replaced, or any left over is named for the user to accept.
## Facts it rests on
- Stand-ins by kind: people about 800, creatures about 290, weapons about 290, props about 60, buildings about 50, plants about 110 (lane F section 3, approximate).
- Generator scripts for `gen/` are not in this repo (lane F section 6).
- D24: generated models stay until each is replaced; no deletion unless asked.

## Resolution
Closed 2026-12-21 (D419), PROVISIONAL: revisit once its prototype or recording exists (D187). "Take all seven". The stand-ins are deleted at build start (D240) and replaced kind by kind as each system is built.

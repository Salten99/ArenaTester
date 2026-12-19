# Seat 7: Playtester / the player's eye

Checked against the map files, D-modes.md, and the playtest log (84 lines, read directly). Code paths come from D-modes.md, not re-read.

## 1. Top risks
1. **"0 deaths" may be a logging gap.** The log has no "died" lines. Long Play and Field Battle runs all end as "left" (30:03 with 890 kills, 45:12 with 71 kills). "No major bugs" cannot be judged until deaths log correctly. Mitigation: 34-02 and 34-03 first; make one test death and check the line.
2. **A friend's first minutes are unclear.** The start menu shows six mode buttons, including Test and Jail (cut by the brief). Every mode except the valley asks for an element first. Mitigation: 03-02 and 03-03 cut Jail and Test from the release menu.
3. **No clear end or goal.** Play ends only on death ("You fell."). Field Battle offers only "Fight again". Mitigation: 05-04, 05-05, 05-07.
4. **The 2-4 hour valley run (D75) is not shown.** A friend may quit thinking it is broken. Mitigation: 03-04 gives a player-facing length line.

## 2. Missing or wrong decisions
- **03-03 asks the wrong first question.** It asks which buttons appear. It should ask what a first-time player must see.
- **05-02 covers rules, not the player's view.** Add: what the player sees on a fall at a shrine.
- **34-06 has no first-time-player test.** Add a ticket: one friend, no help, first 15 minutes recorded.
- **30-02 lacks an "unfinishable screen" kind.** A soft-lock with no button out should count as major.
- **No ticket owns the Controls/help text** that 03-03 lists (owner unchecked).

## 3. Assumptions I'd challenge
- The user's log is a fair sample. It is the developer's own play.
- "Left" means the player chose to leave. It may hide deaths or Try again presses (34-03).
- Tutorial is a separate button. 03-03 asks whether it belongs inside Play.
- 2-4 hours (D75) is right. Council XI wanted 20-30 minutes. No outside player has tested either.

## 4. Recommendations
1. Move 34-02 and 34-03 earlier, and run a 3-minute test death before the plan closes.
2. Split 03-03 into "what a first-time player sees" and "the button list".
3. Add a 34 ticket: "first 15 minutes with a friend", owned by 34-06.
4. Add to 05-04 and 05-05: each end screen gives a one-line reason and a next button.
5. Add the unfinishable-screen kind to 30-02.

## 5. What I'd rule out
- Jail, Practice or Custom battle showing on the start menu in any build.
- Judging "no major bugs" from the current log alone.
- Feel sign-off by the developer alone.

Unchecked: the "left" log path (arena.gd:34-37 per D-modes.md); whether Controls text exists; whether arena deaths write a log line.

# Polyfork picks: copy into the game, and with which credit
Type: grilling
Branch: 20 Art direction and style guide
Status: closed
Blocked by: 20-05 Licence and source of the free and KayKit models; 20-06 Script-made models: in or out
Needs from other branches: 32-02 Tools: the Sculta compiler (the status of the Sculta compiler (decides whether the Sculta round 3 weapons can be built))
Sources: lane F sections 5, 8, 12 (questions 3 and 6); `docs/archive/sculta/review.md`, `review2`, `review3`; `docs/archive/sculta/SOURCE.md`

## Question
The user picked four Polyfork models: sword (arming-sword-ab8738), chakram (chakram-fe3ecf), wand (magic-wand-83682a) and battle axe (double-bit-greataxe-d4f81b). None are in `game/models/` yet. Which should happen?
- A: Copy the four into `game/models/` as they are, with the CC BY 4.0 credit line where it applies.
- B: Keep them as a separate set outside the game folder until the look is chosen.
- C: Something else, named by the user.

## Facts it rests on
- Copy-in status: unchecked (lane F section 8).
- Review rounds 2 and 3 in `mockups/sculta/review2`, `review3` (lane F section 8).
- Round 3 weapon rebuild is blocked: no Sculta compiler in this repo (verified, lane F section 8).

## Resolution
Closed 2026-12-21 (D306). "Take all six". The four Polyfork picks (sword, chakram, wand, battle axe) stay outside the game until the look prototype picks a look (D223).

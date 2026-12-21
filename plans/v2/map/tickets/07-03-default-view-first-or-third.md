# Default view: first person or third person
Type: grilling
Branch: 7 Camera
Status: closed
Blocked by: 07-02 Check the camera's starting view before deciding the default
Needs from other branches: 16-03 What each 2.0 map is for, and its size and layout (whether the opening area is a special map (the old opening hill))
Sources: L-paper-trail (Council XI left the camera open); ledger D51; E1-player.md 1.13

## Question
Keep as built (first option): the view the code starts in today (the answer to 07-02) stays, and the T key stays.

Which view does a new run start in: first person, third person, or the user chooses at start? Also: is the first-person toggle (T) kept in 2.0?

## Facts it rests on
- camera_rig.gd:30 first_person default false (E1 1.13). Starting view unchecked until 07-02 is done.
- D51: first person on the opening hill, third person within 55 m (valley).
- Camera appears in 15 test files (names not read).

## Resolution
Closed 2026-12-21 (D294). "Take all seven". Runs start in third person; T still toggles first person.

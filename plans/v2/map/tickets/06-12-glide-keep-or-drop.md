# Gliding for angel and bird races: keep or drop
Type: grilling
Branch: 6 Movement and traversal
Status: closed
Blocked by: none
Needs from other branches: 12-02 Do races exist in 2.0, and what do they do (whether angel and bird races exist in 2.0)
Sources: E1-player.md 6.3 (races.json not read)

## Question
Keep as built (first option): gliding stays for races angel and bird, with the glide numbers as in code.

Does gliding stay? It applies only to races angel and bird (GLIDERS, player.gd:1739). If races are kept in 2.0, the user says whether these two stay. Parts: slow fall (glide_fall_speed 3), jump boost (glide_jump_mult 1.8).

## Facts it rests on
- glide_fall_speed 3, glide_jump_mult 1.8 (combat_tuning.gd 855-858). Code at player.gd:454-455, 500, 512-513.
- Glide appears in 2 test files.
- Whether races.json lists angel or bird and whether they are kept: unchecked.

## Resolution
Closed 2026-12-21 (D292). "Take all seven". Gliding (angel and bird races) is dropped, since a race is a look only (D203).

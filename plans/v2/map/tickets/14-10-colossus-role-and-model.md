# Colossus: role and model
Type: grilling
Branch: 14 Waves, encounters and bosses
Status: closed
Blocked by: Bosses per arena setting and valley; Colossus: check its model name resolves
Needs from other branches: 20-03 Look prototype: the same scene in 2-3 looks (the chosen look, for the boss model); 21-06 Creature clip names and rigs (the rig it uses (stone humanoid)); 28-02 Asset production plan: master asset list (whether a model for it is on the asset list (generated models stay until replaced, D24)); 16: Which maps 2.0 ships (16-02)
Sources: 00-state/E2-world.md section 2 ("Colossus"); 00-state/G-animation.md section 10; 00-decisions-ledger.md D23, D24

## Question
What is the Colossus in 2.0: which mode or mode's setting has it, how is it used (boss, mini boss, or the final battle), and which model stands for it? The choices for the place are: Keep as built: the Medieval Castle setting only, as today; the Medieval Castle setting only (today); also the valley's final battle; or other. The choices for the model are: Keep as built: the existing generated model, kept until replaced (D24); the existing generated model (kept until replaced, D24); a model from the user or a free source; cut or replace (its only model is generated, D154); or other.

## Facts it rests on
- Size `colossus_scale := 5.0` (`combat_tuning.gd:764`); hook reach 14 m, swing pump 10, release boost 1.5 (`combat_tuning.gd:765-767`) (E2 section 2).
- XP multiplier `giant_xp_mult := 10.0` (`combat_tuning.gd:1188`) applies to giants (`enemy.gd:1783`) (E2 section 2).
- No dedicated Colossus test found (E2 section 2; the grep is in the task ticket).
- No generated assets in the finished game (D23); today's generated models stay until each is replaced (D24).

## Resolution
Closed 2026-12-21 (D388), PROVISIONAL: revisit once its prototype or recording exists (D187). "Take all ten". The Colossus moves from the cut Medieval Castle setting to the valley's final battle; its model is replaced (D240).

# 2.0 brief: what Pantheon Valley 2.0 is

Stage 1 output, 2026-12-19. Every line comes from the user's answers in [01-stage1-answers.md](01-stage1-answers.md) or from the decisions already recorded in [00-plan-for-the-plan.md](00-plan-for-the-plan.md) Part 1.3. Lines marked **consequence** are Claude's reading of what an answer implies; they hold only if the user says yes to this brief.

**Status: approved by the user, 2026-12-19 ("Yes, start Stage 2"), consequences included.**

## Destination
**Pantheon Valley 2.0**: a playable game built to a release standard but not published.
- Every mode works.
- There are no major bugs.
- Gameplay is smooth and correct.
- The assets and art are at a stable point.

Publishing is a separate step after 2.0, planned then.

## Why
2.0 is **a game to release**. It's a product first; learning isn't a goal of its own.

## Who it's for
**Friends and family.**

## Scope in
- **Modes:**
  - Pantheon Valley (the open valley run).
  - Play (the endless arena) with its Tutorial.
  - Field Battle.
  - Test stays as a developer-only tool.
- **Gods:** today's 5: Lord of the Forge (Fire), Warden of Winter (Ice), Storm Caller (Lightning), Lord of Beasts (Stone) and Dune Keeper (Sand).
- **Platform:** Windows. Keyboard and mouse, with full gamepad support.
- **Everything else is open to keep, rework or rebuild.** Nothing is off limits, earlier decisions included.
- **Destruction and modular building** are in, as the destruction plan sets out. Its fixed points (pieces, grid, sketch and map tools) are earlier decisions, so they're re-confirmed in their branch like every other.

## Scope out
- Multiplayer, translation, consoles and mobile, mod support.
- **Modes:** Jail (the museum), Practice and Custom battle.
- **The 10 shelved gods:** Mother of the Forest, Lord of War, Mother of Plagues, Keeper of the Dead, Lord of Chaos, Lady of the Dawn, Lady of the Moon, Mother of the Harvest, Lord of the Tides, Wind Walker.
- **Publishing:** store page, itch.io or Steam release, pricing, trailer. These belong to the step after 2.0.
- **Consequence:** two of the proposed branches drop out of the map: branch 35 (Release) and branch 36 (Your learning path). Release-standard work stays in: credits and licences, export, stability.
- **Consequence:** the Council XI gate is gone, so the Small Magic overhaul and the destruction plan no longer wait on three recorded runs to death.

## Limits
- **Time:** 5-10 hours a week from the user. No deadline.
- **Planning:** no time limit. **Build as we go** (D159, council round, the user, 2026-12-19; replaces the old stop rule R3-1 and D155): plan everything in depth, and build and playtest each piece as soon as its tickets and the tickets it needs are closed. What a playtest teaches can reopen or change open tickets.
- **Branches:** planning stays on `valley-mode`; R2-7 said it merges into `main` when planning ends, right before building. Building now starts piece by piece, so when to merge is reopened in 33-09. The Pantheon Valley repo (GodsGame) is kept as a read-only reference.
- **Engine and tools:** Godot 4.7, as today. Not asked; it's a fact, not a decision.

## Who does what
- **The user makes:**
  - the modular building pieces (fixed earlier);
  - levels and maps;
  - writing and lore;
  - some models (which ones is a ticket).
- **Other models come from** free online sources and Polyfork, with licences checked. Script-generated models are out of the finished game, and today's stay until each one is replaced.
- **Claude writes the code** and explains it plainly. It teaches only when the user asks.
- **Sound and music:** not the user's. Where they come from is a ticket in the audio branches.

## How the plan is worked
- **Earlier decisions:** each branch's first ticket lists that branch's decisions from the [ledger](00-decisions-ledger.md), and the user keeps, changes or drops each one.
- **The look** is settled by a prototype ticket in the art branch: the same scene in 2-3 looks built from real free and Polyfork models, and the user picks from screenshots.
- **Review:** a quick check of the whole map after every 10 closed tickets.
- **Lane P part 2** (the user plays each mode) happens now, as input only, with the three feel recordings (06-02, 07-04, 08-06) in the same sitting (D158, council round, the user, 2026-12-19). This replaces "before i play anything i want to create the plan".

## Settled contradictions
- X5 the look: goes to the art prototype.
- X6, X16, X18 the gods: today's 5.
- X9 teaching vs doing: Claude does the work and explains.
- X13 the Small Magic gate: dropped.

**Still open, they become tickets:**
- X10, the retro filter: art and look branch.
- X14, when sound comes in: sound branch.
- X15, the tower climb gap: valley content branch.

## Biggest worry
**It never gets finished.** This is the first risk the council is briefed on, and the producer and skeptic seats are asked to test the plan against 5-10 hours a week.

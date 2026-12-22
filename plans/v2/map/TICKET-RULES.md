# How the 2.0 tickets are written (for the agents drafting them)

You draft the decision tickets for some branches of the Pantheon Valley 2.0 map. You do NOT answer any question and you change nothing outside your own ticket and fog files.

## Read first
- `plans/v2/00-plan-for-the-plan.md` Part 1 (ground rules) and Part 5.1 (what each branch covers and its inputs).
- `plans/v2/01-brief.md` (what 2.0 is: destination, scope in and out, who does what). Everything you write must fit it. Out of scope: Jail, Practice, Custom battle, the 10 shelved gods, multiplayer, translation, consoles and mobile, mod support, publishing.
- `plans/v2/02-breadth.md` (the user's top answer for each branch: keep, rework, rebuild, or decide in its tickets).
- `plans/v2/00-state/STATE.md`, then the lane reports it links that touch your branches (each fact there has its source).
- `plans/v2/00-decisions-ledger.md` (the user's earlier decisions, by area).
- `plans/v2/00-state/L-paper-trail.md` (every OPEN item, with the branch it belongs to; every old ticket's state; contradictions).
- Old tickets: `plans/wayfinder/tickets/*.md`, `plans/wayfinder/movesets/tickets/*.md`. Plans: `plans/small-magic-overhaul/`, `plans/modular-destruction/PLAN.md` (section 9 and "For the 2.0 plan").

## What a ticket is
One decision (or one investigation a decision waits on), sized for one session. Types:
- **grilling** (HITL): the user decides, in conversation. The default.
- **research** (AFK): a fact from outside the repo a decision waits on (a licence, an engine limit, what a free source offers).
- **prototype** (HITL): a rough concrete thing to react to (screenshots, a test scene), when "how should it look/feel" is the question.
- **task** (AFK or HITL): work that must happen before a decision can be made (e.g. find the licence of a model folder).

## Rules
1. **The first ticket of every branch** is "<Branch name>: earlier decisions". It lists, with their ledger row ids and sources, every earlier user decision in that branch, so the user keeps, changes or drops each (brief: "re-confirmed in each branch"). Type grilling.
2. **Carry every open question in.** Every OPEN item from L-paper-trail for your branches, every lane report question that fits your branches, every still-open old ticket, and (branch 18) every open question in the destruction plan's section 9 and the map-tool questions, become a ticket or part of one. In each ticket's Sources line, name where it came from, so no question is asked twice. If two sources ask the same thing, make one ticket and list both.
3. **Sharp or fog.** A ticket only when the question can be stated precisely now (even if it's blocked). If it can't, write it as fog (see below). Don't pre-slice fog.
4. **No answers, no recommendations, no assumptions.** The question states the choice; facts it rests on are checked facts with their source (file:line, report, commit) or marked unchecked. Never "probably".
5. **Blocking.** Inside your branches, write `Blocked by:` with ticket titles. For a dependency on another branch, write `Needs from other branches:` naming the branch number and the decision it needs (e.g. "20: the chosen look"). The main session wires those.
6. **Names.** Never invent names except places. Gods by title.
7. **Plain language.** The user is new to Godot.

## File format
One file per ticket in `plans/v2/map/tickets/`, named `BB-NN-short-slug.md`, where BB is the two-digit branch number and NN counts from 01 inside the branch (01 is always "earlier decisions").

```
# <title>
Type: grilling | research | prototype | task
Branch: <number> <branch name>
Status: open
Blocked by: <ticket titles, or none>
Needs from other branches: <branch number: what, or none>
Sources: <where this question comes from>

## Question
<the decision this ticket settles, with the choices if they're known>

## Facts it rests on
- <fact> (<source>)

## Resolution
(empty until closed)
```

## Fog
Write `plans/v2/map/fog/BB.md` for each of your branches that has fog: a short list of the questions you can tell are coming but can't yet state sharply, each with what it waits on. Leave it out if there's none.

## When you finish
Reply with: the list of ticket files you wrote (title, type, blocked-by), the fog files, and anything you found that doesn't fit any of your branches (for the main session).

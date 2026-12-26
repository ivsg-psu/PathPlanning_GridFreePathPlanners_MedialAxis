# Work queue: MedialAxis   (updated 2026-12-26)
Next IDs: Q010 · S001 · W009 · D005 · T001 · B006 · L001 · R001
<!-- Kit v0.9. The kit's startup hook shows Claude this file from the top down to the Item notes, Finished or Done section, each line cut at about 260 characters: keep the important parts near the top, and every card shown (the start-up text ends with "cut for length" when it is not; long sections go below Item notes). The priorities are cards: skill session-handoff and its cards.md (template, fields, rules; Kit W084). Claude updates the ID ledger in the same edit that assigns an ID. -->

## Goals
*Two to five goals: what will be true, for whom, and what shows it is reached. Every card names one. Sean's answer to Q001 (all three) came through the Kit's session (D003).*
- **G1 Anyone can plan and replan a path along the middle of corridors with this repo, without installing BoundedAStar.** Done when: the planner's tests pass here with only the libraries in `dependencies.json`, and the repo has a release.
- **G2 A new plan or replan never depends on what was planned before, unless the user asks for it.** Done when: tests that plan on two maps in a row, and replan twice, pass.
- **G3 The repo describes MedialAxis only.** Done when: none of Templates' example content is left.

## Names
*Names a cold reader (who knows the user's projects but not this session) would not know.*
- **the planner**: the 11 functions `fcn_MedialAxis_...` that came from BoundedAStar; users call `plannerWrapper` and `replanWrapper`.
- **denylist**: the global variable `denylist_route_chain_ids`, the row numbers of the corridors a route may not use.
- **the replan check**: a scratch script that compares each replan with the shortest way on the triangles, after taking out the stretches reported blocked.

## Priorities
*As of: 2026-12-26 12:58*
*One card per topic, its open W- and T-items inside, ranked in the user's order (#1 first); 7 cards or fewer recommended. Only this repo's own work. Fields and rules: skill session-handoff, cards.md.*

### #1 The planner gives a right answer, or a clear refusal, on every map
*The planner is here and works without BoundedAStar. Five bugs are fixed. One fault is left, named in the README as a known limit.*
- **Status:** Waiting
- **Goal:** G1, G2
- **What:** Handle a finish inside the blocked corridor (W006).
- **Why:** The new route drives into the blockage, which is the one thing replanning must not do.
- **How:** A failing test first, then the fix, then the replan check.
- **Then:** Claude prepares the first release (card 2).
- **Next by:** Sean
- **Next:** answer Q009
- **Sean's part:** Light: one question, 2 min
- **Duration:** Claude 30 min (a guess), Sean 2 min
- **Can start:** when Q009 is answered
- **Waits on:** Sean's answer to Q009
- **As of:** 2026-12-26 12:58
- **W-items:**
  - W006 (Claude, waiting): a finish in the blocked corridor is never reached through the blockage; next: the failing test; Resumes when: Q009 is answered

### #2 MedialAxis has its first release
*Other repos can install the planner only from a release. BoundedAStar keeps its copy until there is one.*
- **Status:** Waiting
- **Goal:** G1
- **What:** Run all tests from a fresh copy of the repo, and publish the first GitHub release.
- **Why:** The installer downloads releases, and BoundedAStar's own copy goes only after a release exists.
- **How:** Skill merge-and-release.
- **Then:** Sean merges and publishes.
- **Next by:** Claude
- **Next:** after card 1, run all tests from a fresh copy
- **Sean's part:** Light: look at the demos once, merge and publish, 15 min
- **Duration:** Claude 1 h (a guess), Sean 15 min
- **Can start:** after W006
- **Waits on:** W006
- **As of:** 2026-12-26 12:58
- **W-items:**
  - W005 (Claude, waiting): the first release is published and installs cleanly; next: all tests from a fresh copy; Resumes when: W006 is done

## Waiting on the user
*Only what is still undecided or untested; answered items come off as soon as they are read. A BUG answer closes the test and the fix becomes a card.*
### Questions
*Self-contained: files, items, options (recommended first), what each leads to.*
- **Q009** When a vehicle reports the corridor ahead of it blocked, and the finish lies ahead in that same corridor, what should the MedialAxis planner do? It cannot know whether the blockage is before or after the finish. Today it drives straight on, through the blockage, or stops with a MATLAB error. (A) Take the whole stretch as blocked: go around and come to the finish from the corridor's other end, or say there is no route. (B) Take the finish as reachable: drive straight on, as today, without the error. (C) Let the caller say how far ahead the blockage is, as a new optional input; without it, as (A). (W006)

### Tests to run
*T-step ranges and the design file they are in.*
- 

## Bugs (open)
*Full B-items are kept here until closed (skill debugging).*
- 

## Rules learned (to place into the kit)
*`L### (<who>, YYYY-MM-DD HH:MM) "<their words>" → proposed layer: global / skill / project`*
- 

## Item notes
*Longer records of cards, by ID, when a card would grow too long.*

### W006 A finish inside the blocked corridor
The finish is added to the graph after the corridor is blocked, so the piece that leads to it is open. In the replan check, all 295 such replans were wrong: 183 drove the blocked stretch, and 112 stopped with "Arrays have incompatible sizes" (neither end of the corridor is on the old route). The gap was already in the TO DO of `replanWrapper` in BoundedAStar. All 412 other replans, first to third, were right.

### W007 One or two obstacles (B005), as solved
Two junctions joined only to each other, by two or three corridors, have one neighbor each, so `pruneGraph` took them for dead ends and removed everything. A node with one neighbor now counts as a dead end only if one corridor leads there. On 24 such maps all 149 judged replans were right; those with the finish in the blocked stretch (W006) are wrong there too.

### W008 How the copy was compared with BoundedAStar's `main`
From that repo's git log and file dates, not from GitHub: its branch started from `main` as pulled at 5:55 AM (5454e92), and none of the 24 planner files (functions, tests, README text, slides) was changed after that pull. A change on GitHub's `main` since then would not show.

## Finished (newest first)
- 2026-12-26 DebugTools' release check: 262 of 262 test sections pass, no warnings left (run without the installer).
- 2026-12-26 W008 The copied planner files are those of BoundedAStar's `main` at 5454e92.
- 2026-12-26 W007, B005 The planner works on maps with one or two obstacles.
- 2026-12-26 W002 Templates' examples are out; README, demos and documents are this repo's own. Commits b6e1e5e, 3269a94.
- 2026-12-26 W001 The planner is here and uses the AStar library: 6c76180 (as copied), b232b19 (AStar), 57b46ca (template form). 12 tests pass without BoundedAStar.
- 2026-12-26 B004 The graph could not be built when two junctions lie side by side (8 of 300 random maps). Commit e52871f.
- 2026-12-26 B003 Replanning could block the wrong direction. Commit 948f4c2.
- 2026-12-26 W004, B002 A second replan could stop although a way exists. Commit 17eec8b.
- 2026-12-26 W003, B001 A new plan kept the corridors blocked on the last map. Commit 86438eb.
- 2026-12-26 Kit setup: `CLAUDE.md` and the records filled in (skill bc-setup).
- 2026-12-26 Project set up from Claude_BrennanStarterKit (core, matlab).

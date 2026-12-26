# Work queue: MedialAxis   (updated 2026-12-26)
Next IDs: Q012 · S001 · W010 · D007 · T001 · B008 · L001 · R001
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
*As of: 2026-12-26 16:08*
*One card per topic, its open W- and T-items inside, ranked in the user's order (#1 first); 7 cards or fewer recommended. Only this repo's own work. Fields and rules: skill session-handoff, cards.md.*

### #1 The planner gives a right answer, or a clear refusal, on every map
*A finish in the blocked corridor (W006) is settled. While checking it, one more fault was found and shown: B006.*
- **Status:** Waiting
- **Goal:** G1, G2
- **What:** Decide whether a blocked corridor is closed in both directions, and make it so (W009).
- **Why:** In rare cases, 4 of 1,016 new routes, the third route leads through a corridor reported blocked before, from its other end.
- **How:** A failing test from the case in B006, then the fix in `replanWrapper`, then the replan checks.
- **Then:** Claude prepares the first release (card 2).
- **Next by:** Sean
- **Next:** answer Q010
- **Sean's part:** Light: one question, 2 min
- **Duration:** Claude 30 min (a guess), Sean 2 min
- **Can start:** when Q010 is answered
- **Waits on:** Sean's answer to Q010
- **As of:** 2026-12-26 16:08
- **W-items:**
  - W009 (Claude, waiting): no new route drives a reported blockage from the other side (B006); next: the failing test; Resumes when: Q010 is answered

### #2 MedialAxis has its first release
*Other repos can install the planner only from a release. BoundedAStar keeps its copy until there is one.*
- **Status:** Waiting
- **Goal:** G1
- **What:** Run all tests from a fresh copy of the repo, and publish the first GitHub release.
- **Why:** The installer downloads releases, and BoundedAStar's own copy goes only after a release exists.
- **How:** Skill merge-and-release.
- **Then:** Sean merges and publishes.
- **Next by:** Sean
- **Next:** answer Q011
- **Sean's part:** Light: one question; later look at the demos once, merge and publish, 15 min
- **Duration:** Claude 30 min (a guess), Sean 15 min
- **Can start:** the install test when Q011 is answered; the release after W009
- **Waits on:** Q011, W009
- **As of:** 2026-12-26 16:08
- **W-items:**
  - W005 (Claude, waiting): the first release is published and installs cleanly; tested from a fresh copy with the libraries already here (Item notes); next: the install with an empty `Utilities`; Resumes when: Q011 is answered

## Waiting on the user
*Only what is still undecided or untested; answered items come off as soon as they are read. A BUG answer closes the test and the fix becomes a card.*
### Questions
*Self-contained: files, items, options (recommended first), what each leads to.*
- **Q010** When a vehicle has reported a MedialAxis corridor blocked, may a later route drive through that corridor from its other end? Today it may, and in 4 of 1,016 new routes it did. (A) No: no route may drive all of a reported stretch from its other end. The planner takes another way, or says there is none. Driving in from the other end to a finish inside the corridor stays allowed. (B) Yes, as today: a corridor is closed only the way the vehicle was driving; the README keeps it as a known limit. Claude recommends (A). In the 4 cases, (A) gives a longer way twice (25.1 to 33.8, 26.2 to 35.2) and no way twice. (B006, W009)
- **Q011** May Claude download MedialAxis's 10 libraries again (367 MB, the releases approved in Q008), into a fresh test copy in `C:\Users\snb10\Desktop\Claude\Project_MedialAxis\scratch`, to test the install as a new user gets it? (A) Yes, once, just before the release. (B) No: the release request then says the install was not tried from an empty folder. (W005)

### Tests to run
*T-step ranges and the design file they are in.*
- 

## Bugs (open)
*Full B-items are kept here until closed (skill debugging).*
- **B006** (found 2026-12-26 by the replan check, in a series of replans) A new route can lead through a corridor reported blocked earlier, from its other end. Seen in 3 of 648 new routes on the usual maps and 1 of 368 with one or two obstacles, only at the third replan. Case: four boxes, lower left and upper right corners [1.29 1.22 4.39 4.03; 5.85 1.19 8.59 4.36; 1.2 5.8 4.37 8.93; 5.52 5.57 8.79 8.65], from [2.5 5] to [2.5 0.4]. Replan 1 reports the stretch from (2.68, 4.89) to (0.90, 4.90) blocked; the route of replan 3, from (0.68, 2.32), drives all of it the other way. Cause: only the row of the direction driven is closed; the reverse row is a separate one. A TODO by Steve Harnett in the first version asked the same.
- **B007** (found 2026-12-26 while checking Q010) When a corridor is reported blocked from both ends, and the finish lies just past one of the places reported, closer than the next triangle center, the planner gives a route whose last leg goes from that place into the blocked stretch. Expected: "no way around". Seen in 6 of 611 routes to a finish in a blocked corridor, all at the second or third replan. The replan check counted them as right, because it did not flag a route where it found none. Next: make the check flag it, a failing test, then the fix. Not part of Q010.

## Rules learned (to place into the kit)
*`L### (<who>, YYYY-MM-DD HH:MM) "<their words>" → proposed layer: global / skill / project`*
- 

## Item notes
*Longer records of cards, by ID, when a card would grow too long.*

### W006 A finish inside the blocked corridor, as solved
Sean's answers are D005 and D006. A call after a stop was compared with the same call made first, 10,032 times: the same route and memory each time. `replanWrapper` has the options FinishInBlockedCorridor (stop, go around, drive on) and BlockageDistance, and a fourth output. Checked with a blockage put at a known place, in 1,245 cases on 60 maps, each before and beyond the finish: stop always stops; go around is right whenever the blockage is before the finish; drive on whenever it is beyond; BlockageDistance is right in both. As the Kit expected, going around with the blockage beyond the finish meets it from the other side: 1,243 of 1,245. Found on the way and fixed: vehicle and finish nearest to one triangle; a route that passed the finish or began toward the blockage; two triangles with one center, only one of them on the route ("not on the last route").
In the series check, 25 routes around are 0.01 to 0.6 longer than its answer: the finish lies off the center line, and the route now ends beyond it instead of passing it. One "stopped" there is right: the finish is ahead, although nearest to the vehicle's own triangle.

### W007 One or two obstacles (B005), as solved
Two junctions joined only to each other, by two or three corridors, have one neighbor each, so `pruneGraph` took them for dead ends and removed everything. A node with one neighbor now counts as a dead end only if one corridor leads there. On 24 such maps all 149 judged replans were right; those with the finish in the blocked stretch (W006) are wrong there too.

### W008 How the copy was compared with BoundedAStar's `main`
From that repo's git log and file dates, not from GitHub: its branch started from `main` as pulled at 5:55 AM (5454e92), and none of the 24 planner files (functions, tests, README text, slides) was changed after that pull. A change on GitHub's `main` since then would not show.

## Finished (newest first)
- 2026-12-26 W006 A finish inside the blocked corridor: stop, go around or drive on, and the distance to the blockage. New demo `finishBlocked`.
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

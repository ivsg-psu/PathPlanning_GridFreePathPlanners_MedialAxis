# Work queue: MedialAxis   (updated 2026-12-26)
Next IDs: Q013 · S001 · W010 · D009 · T002 · B008 · L001 · R001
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
*As of: 2026-12-26 20:44*
*One card per topic, its open W- and T-items inside, ranked in the user's order (#1 first); 7 cards or fewer recommended. Only this repo's own work. Fields and rules: skill session-handoff, cards.md.*

### #1 MedialAxis has its first release
*Other repos can install the planner only from a release. BoundedAStar keeps its copy until there is one. No known faults are open.*
- **Status:** Waiting
- **Goal:** G1
- **What:** Merge the branch and publish the first GitHub release, MedialAxis_2026_12_26.
- **Why:** The installer downloads releases, and BoundedAStar's own copy goes only after a release exists.
- **How:** Skill merge-and-release.
- **Then:** Sean merges and publishes.
- **Next by:** Sean
- **Next:** look at the demos (T001), then merge and publish (MRG1, asked 2026-12-26)
- **Sean's part:** Light: look at the demos once, merge and publish, 15 min
- **Duration:** Sean 15 min
- **Can start:** now
- **Waits on:** Sean's merge and release
- **As of:** 2026-12-26 20:44
- **W-items:**
  - W005 (Sean, waiting): the first release is published; tested: an install into an empty folder downloaded 10 libraries (369 MB, 125 s), four demos and 281 of 281 test sections passed; Resumes when: `gh release list` shows MedialAxis_2026_12_26

## Waiting on the user
*Only what is still undecided or untested; answered items come off as soon as they are read. A BUG answer closes the test and the fix becomes a card.*
### Questions
*Self-contained: files, items, options (recommended first), what each leads to.*

### Tests to run
*T-step ranges and the design file they are in.*
- **T001** Look at the four demos once, for feel and look (Claude has only seen them hidden): run `script_demo_MedialAxis` from the repo root, click "Play all", and judge whether the text is easy to follow at the playing speed, and whether routes, crosses and the vehicle stand out. (W005)

## Bugs (open)
*Full B-items are kept here until closed (skill debugging).*
- (none)

## Rules learned (to place into the kit)
*`L### (<who>, YYYY-MM-DD HH:MM) "<their words>" → proposed layer: global / skill / project`*
- 

## Item notes
*Longer records of cards, by ID, when a card would grow too long.*

### W009 Blocked corridors closed both ways (B006), and B007, as solved
Sean's answer is D007. `replanWrapper` keeps, for each report, the place up to which the corridor is free. A row, or a piece of one, that goes from the free part to beyond it, in either direction, is closed. So the way back out stays open, and so does the way in from the far end to a finish beyond the free part. B007 went with it, because the true places of vehicle and finish are compared, not those of their triangles. When no way is left, a caller who asks for the fourth output gets 'no way around' for any finish; without it, the old error stays.
The replan check was corrected first: it had counted a route as right when it found no way itself. On the version before the fix it then flagged 7 routes (6 taken for B007 and 1 of B006). One of the 6 (few obstacles, map 20) was in fact right: its finish is in the part reported free. It is also one of the 4 flagged after the fix; the other 5 are refused now. After the fix, on 1,533 replans (1,012 new routes, the rest refusals): all 544 with the finish elsewhere are right, and no route drives a blocked stretch backward. Of 989 with the finish in a blocked corridor 961 are right, 24 are up to 0.6 longer for the reason given under W006, and 4 are the check's own coarseness (nearest triangle, not true place): one refusal and three routes, all four right by the true places.
New check, `claudeRun_simulate`: a vehicle drives 720 trips twice, on 60 maps with 1 to 5 real blockages each, once knowing the distance to each blockage and once going around. It reached the finish or was refused in agreement with an independent graph every time, and met no blockage twice. The version before stopped with the error in 149 of the 1,440 trips and met one blockage twice.

### W006 A finish inside the blocked corridor, as solved
Sean's answers are D005 and D006. A call after a stop was compared with the same call made first, 10,032 times: the same route and memory each time. `replanWrapper` has the options FinishInBlockedCorridor (stop, go around, drive on) and BlockageDistance, and a fourth output. Checked with a blockage put at a known place, in 1,245 cases on 60 maps, each before and beyond the finish: stop always stops; go around is right whenever the blockage is before the finish; drive on whenever it is beyond; BlockageDistance is right in both. As the Kit expected, going around with the blockage beyond the finish meets it from the other side: 1,243 of 1,245. Found on the way and fixed: vehicle and finish nearest to one triangle; a route that passed the finish or began toward the blockage; two triangles with one center, only one of them on the route ("not on the last route").
In the series check, 25 routes around are 0.01 to 0.6 longer than its answer: the finish lies off the center line, and the route now ends beyond it instead of passing it. One "stopped" there is right: the finish is ahead, although nearest to the vehicle's own triangle.

### W007 One or two obstacles (B005), as solved
Two junctions joined only to each other, by two or three corridors, have one neighbor each, so `pruneGraph` took them for dead ends and removed everything. A node with one neighbor now counts as a dead end only if one corridor leads there. On 24 such maps all 149 judged replans were right; those with the finish in the blocked stretch (W006) are wrong there too.

### W008 How the copy was compared with BoundedAStar's `main`
From that repo's git log and file dates, not from GitHub: its branch started from `main` as pulled at 5:55 AM (5454e92), and none of the 24 planner files (functions, tests, README text, slides) was changed after that pull. A change on GitHub's `main` since then would not show.

## Finished (newest first)
- 2026-12-26 W009, B006, B007 A corridor reported blocked is closed from both ends; no route's last leg enters a stretch blocked from both ends; 'no way around' is a result for any finish.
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

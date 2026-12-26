# Work queue: MedialAxis   (updated 2026-12-26)
Next IDs: Q006 · S001 · W006 · D003 · T001 · B001 · L001 · R001
<!-- Kit v0.9. The kit's startup hook shows Claude this file from the top down to the Item notes, Finished or Done section, each line cut at about 260 characters: keep the important parts near the top, and every card shown (the start-up text ends with "cut for length" when it is not; long sections go below Item notes). The priorities are cards: skill session-handoff and its cards.md (template, fields, rules; Kit W084). Claude updates the ID ledger in the same edit that assigns an ID. -->

## Goals
*Two to five goals: what will be true, for whom, and what shows it is reached. Every card names one. Claude drafts them marked (draft); the user confirms.*
- **G1 (draft) Anyone can plan and replan a path along the middle of corridors with this repo, without installing BoundedAStar.** Done when: the planner's tests pass here with only the libraries in `dependencies.json`, and the repo has a release.
- **G2 (draft) A new plan or replan never depends on what was planned before, unless the user asks for it.** Done when: tests that plan on two maps in a row, and replan twice, pass.
- **G3 (draft) The repo describes MedialAxis only.** Done when: none of Templates' example content is left.

## Names
*Names a cold reader (who knows the user's projects but not this session) would not know.*
- **the planner**: the 11 functions `fcn_MedialAxis_...`, now in BoundedAStar, folder `Functions/ToMedialPlanner/`.
- **denylist**: the global variable `denylist_route_chain_ids`, the row numbers of the corridors a route may not use.
- **Templates**: the lab's template repo, from which this repo was copied.

## Priorities
*As of: 2026-12-26 06:05*
*One card per topic, its open W- and T-items inside, ranked in the user's order (#1 first); 7 cards or fewer recommended. Only this repo's own work. Fields and rules: skill session-handoff, cards.md.*

### #1 The MedialAxis planner works in this repo, without BoundedAStar
*The planner and its tests are still in BoundedAStar. Reading them there turned up two suspected bugs in how blocked corridors are remembered. Nothing is copied yet.*
- **Status:** Waiting
- **Goal:** G1, G2
- **What:** Copy the 11 functions and their 11 tests here, make them use the libraries AStar, PlannerTools and MapGen, and settle the two suspected bugs.
- **Why:** Sean chose to give the planner its own repo; today it can only be used by installing all of BoundedAStar.
- **How:** Copy from BoundedAStar's `main`, get the tests passing unchanged in behavior, then change the A* call, then the bugs, then the template form.
- **Then:** Claude removes the Templates examples (card 2) and prepares the first release (card 3).
- **Next by:** Claude
- **Next:** when both conditions under Waits on are met, copy the 11 functions and 11 tests (W001)
- **Sean's part:** Light: answer Q002 to Q004
- **Duration:** Claude 2 h (a guess), Sean 10 min
- **Can start:** after the go-ahead
- **Waits on:** the Kit's go-ahead in this chat, and the folder `DemoScripts/` on BoundedAStar's `main` on GitHub (its presence on this computer is not enough)
- **As of:** 2026-12-26 06:05
- **W-items:**
  - W001 (Claude, waiting): the planner and its tests are here and pass without BoundedAStar; next: copy them; Resumes when: both conditions above are met
  - W003 (Claude, waiting): a new plan forgets the corridors blocked on the last map; next: the two-map test in the item note; Resumes when: W001 is done
  - W004 (Claude, waiting): a second replan blocks only corridors that were really blocked; next: the two-replan test in the item note; Resumes when: W001 is done

### #2 The repo describes MedialAxis, not Templates
*The repo is a fresh copy of Templates: 40 files still hold its examples, its README or its names. The list is made; nothing was taken out.*
- **Status:** Waiting
- **Goal:** G3
- **What:** Rename 7 files, rewrite 4 and remove 29, as listed in the item note.
- **Why:** A reader who opens the README today is told this is the lab's template.
- **How:** Work through the list in one branch; the demo script's bootstrap block stays as it is.
- **Then:** Sean reviews the pull request that carries it.
- **Next by:** Claude
- **Next:** once the planner is here, go through the list in the item note of W002
- **Sean's part:** Light: review the README, 10 min
- **Duration:** Claude 1 h (a guess), Sean 10 min
- **Can start:** after W001
- **Waits on:** the planner's functions in `Functions/`, so that the README and demos have something to describe
- **As of:** 2026-12-26 06:05
- **W-items:**
  - W002 (Claude, waiting): no Templates example, name or text is left; next: the list in the item note; Resumes when: W001 is done

### #3 MedialAxis has its first release
*Other repos can install the planner only from a release. BoundedAStar keeps its copy until there is one.*
- **Status:** Waiting
- **Goal:** G1
- **What:** Publish the first GitHub release, after all tests pass from a fresh copy of the repo.
- **Why:** The installer downloads releases, and BoundedAStar's own copy goes only after a release exists.
- **How:** Skill merge-and-release.
- **Then:** Sean merges and publishes.
- **Next by:** Claude
- **Next:** after cards 1 and 2, run all tests from a fresh copy
- **Sean's part:** Light: merge and publish, 10 min
- **Duration:** Claude 1 h (a guess), Sean 10 min
- **Can start:** after W001 to W004
- **Waits on:** cards 1 and 2
- **As of:** 2026-12-26 06:05
- **W-items:**
  - W005 (Claude, waiting): the first release is published and installs cleanly; next: all tests from a fresh copy; Resumes when: W001 to W004 are done

## Waiting on the user
*Only what is still undecided or untested; answered items come off as soon as they are read. A BUG answer closes the test and the fix becomes a card.*
### Questions
*Self-contained: files, items, options (recommended first), what each leads to.*
- **Q001** Are these the right goals for MedialAxis: G1, anyone can plan and replan a path along corridors without installing BoundedAStar; G2, a new plan or replan never depends on what was planned before unless the user asks; G3, none of Templates' example content is left? (A) Yes, all three: the "(draft)" marks come off. (B) Only G1 and G3: the global variables stay as they are, and users clear them by hand. (C) Other goals: Sean names them.
- **Q002** What units does the MedialAxis planner use? Its inputs name none; the plot labels say km. (A) Any units, as long as all inputs agree: the help says so and the plot labels lose "km". (B) Kilometers: the help says so too. (C) Meters: the help and the plot labels say so.
- **Q003** What moves from BoundedAStar to MedialAxis besides the 11 functions and 11 tests? BoundedAStar also has a README about the planner (`README_MEDIALAXIS.md`), a slide file with its flow chart (`Documents/medial_axis_planning.pptx`) and 7 study scripts (`Studies/script_study_voronoi_*.m`), several of which also use BoundedAStar or VGraph functions. (A) The README's text and the slides; the studies stay, and new short demos are written here. (B) Those and all 7 studies: they need changes, and two of them need VGraph too. (C) Only the functions and tests.
- **Q004** How should the MedialAxis planner remember its map and the corridors found blocked? Today both are in global variables, and a new plan does not clear the blocked ones. (A) Keep the global variables, and have every new plan clear the blocked list: callers change nothing. (B) No global variables: the planner returns them and the replanner takes them as an input; every caller changes, but two maps can be used side by side. (C) Leave it as it is: users clear the list by hand.
- **Q005** Does MedialAxis have files Claude must never open? The Kit assumed "none", because the repo is a fresh copy of Templates. (A) None: the line in `CLAUDE.md` gets Sean's name and date. (B) Some: Sean names the folder or file, and Claude's proposed deny rules go to Sean to paste.

### Tests to run
*T-step ranges and the design file they are in.*
- 

## Bugs (open)
*Full B-items are kept here until closed (skill debugging). W003 and W004 are suspected from reading only; each becomes a B-item once its test shows it.*
- 

## Rules learned (to place into the kit)
*`L### (<who>, YYYY-MM-DD HH:MM) "<their words>" → proposed layer: global / skill / project`*
- 

## Item notes
*Longer records of cards, by ID, when a card would grow too long.*

### W001 Bring in the planner from BoundedAStar
Source: BoundedAStar's `main`, folder `Functions/ToMedialPlanner/`, after its next merge (that merge is in when `main` has the folder `DemoScripts/`). The local checkout already has that folder, so check `main` on GitHub, not this computer.

Read in the local checkout on 2026-12-26 (not run):
- The 11 functions, each with a test: addCostsToTriangleChains, addPointToAdjacencyMatrixAndTriangleChains, generateAltRoutesFromNode, makeAdjacencyMatrixAndTriangleChains, makeCostGraphAndAllPoints, plannerWrapper, processRoute, pruneGraph, removeDeadEnds, removeThroughNodes, replanWrapper. They keep their names.
- `fcn_BoundedAStar_planPathOnGraph` is called in exactly three: plannerWrapper:145, replanWrapper:184, generateAltRoutesFromNode:183. No other BoundedAStar function is called. The replacement `fcn_AStar_planPath` takes point numbers (from BoundedAStar's agent, not checked here).
- `fcn_PlannerTools_checkReachability`: the same three functions. MapGen: plannerWrapper:95-96, makeAdjacencyMatrixAndTriangleChains:118, and two tests (generateAltRoutesFromNode, makeAdjacencyMatrixAndTriangleChains).
- No function calls DebugTools.

To do with the move:
- List the libraries in `dependencies.json`.
- Current template form: Name=Value options, fast mode, native input checks. The functions take positional inputs now.
- Headers point to `../Documentation/medial_axis_planning.pptx`, but the file is in BoundedAStar's `Documents/`; replanWrapper's header lists a MapGen function it does not call (replanWrapper:44).
- Plots have solid lines only; the planner still has dashed ones (Sean's rule in BoundedAStar's `CLAUDE.md`:54).
- Known gap, written in replanWrapper:85: when the finish is ahead in the same corridor, the way straight to it is not blocked.
- BoundedAStar's agent reports that all their tests passed on 2026-12-26 in R2025b. Run them here before changing anything, so that a later failure can be traced.

### W002 Take out what is left of Templates
40 of the repo's files. Listed only; nothing was renamed or removed.
- **Rename, 7** ("Templates" becomes "MedialAxis" in names and text): `script_demo_Templates.m` (its bootstrap block stays exactly as it is); in `Functions/`, `fcn_Templates_demoPanels.m`, `fcn_Templates_demoMenu.m`, `fcn_Templates_demoIcon.m` and their three test scripts.
- **Rewrite, 4** (the name stays): `README.md`, all of it, including Templates' release notes; `Data/README_DATA.md`, unfilled instructions; `Images/README_IMAGES.md`, whose examples name Templates files; `dependencies.json`, now `[]`.
- **Remove, 29:**
  - `Functions/fcn_Templates_calculatePathLength.m` and its test script (2)
  - `DemoScripts/script_demo_Templates_<topic>.m` for closestPoint, fastMode, findHalfway, measurePath, resamplePath, slidingWindow, smoothSignal (7)
  - `Documents/Documentation_Templates_DemoExplanation_<topic>.md`, the same topics (7)
  - every `Images/DemoExplanation_*.png` (9)
  - `Documents/Documentation_Templates_DemoScripts.md` and `Documents/Documentation_Templates_Dependencies.md`: Templates keeps them (2)
  - `Documents/Documentation_Templates_template.md`: the kit added its own copy, `Documentation_MedialAxis_template.md` (1)
  - `Documents/ExampleTemplatePowerpoint.pptx`, judged by its name only (1)
- README lines that were already wrong in Templates: it speaks of one function pair, but there are four (README.md:16, :69); it says the first run needs internet, right after saying it does not (:95); it counts six demo examples, but there are seven (:176).

### W003 Suspected: a new plan keeps the corridors blocked on the last map
plannerWrapper:128 sets `denylist_route_chain_ids = []`, but that function never declares the variable global, so it clears only its own copy. replanWrapper:94 and :160-164 then add to the old list. Its numbers are rows of the old map's corridor table, so on a new map they block unrelated corridors. The tests clear the list by hand first (script_test_fcn_MedialAxis_replanWrapper.m:20-21).
Test that settles it: plan and replan on one map, plan on another, then check that the global list is empty. Q004 decides the fix.

### W004 Suspected: a second replan blocks a wrong piece of corridor
At each replan the replanning point is added to a copy of the saved graph, as new rows at the end of the corridor table (addPointToAdjacencyMatrixAndTriangleChains:146-157). replanWrapper:152-163 puts one of those temporary row numbers in the lasting denylist, but the copy with those rows is not saved. At the next replan the same number belongs to a piece of corridor at the new point, or at the finish, and that piece is blocked by mistake.
What would show this is wrong: the number always falls on a piece that should be blocked anyway. Each test clears the list and replans once, so none covers it.
Test that settles it: on the four-box test map, replan twice from different points without clearing the list, with the second trip going the other way along its corridor; compare the route with one planned after blocking only the two real corridors.

## Finished (newest first)
- 2026-12-26 Kit setup: `CLAUDE.md` and the records filled in (skill bc-setup).
- 2026-12-26 Project set up from Claude_BrennanStarterKit (core, matlab).

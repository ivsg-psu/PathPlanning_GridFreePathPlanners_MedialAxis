# MedialAxis   (project code MEDAX)
<!-- Kit v0.9 (DRAFT), roles per KIT-D029. Made from Claude_BrennanStarterKit profiles: core, matlab on 2026-12-26. Fill in every <...>; delete sections that don't apply. Keep under ~100 lines: this file loads in every session in this repo. -->

**Owner: Sean Brennan (sbrennan@psu.edu)**   <!-- The repo owner (KIT-D029): reviews and merges into main (in branch mode Claude makes its own claude/ branches, KIT-D053; in owner-commits mode the owner makes them), approves exceptions, deletions and copies between repos. Skills say "the repo owner" and mean this person. -->

**Session marker: ➗ MedialAxis**   <!-- One icon per project, from the list in the kit README; no two projects share one (KIT-D022). Every message starts with it, then the time. A second session on this project at the same time adds its role: ➗ MedialAxis·UI. -->

**This file and `Documents/Claude/` are this project's rules and record.** Nothing else holds project rules (no copies in a Claude app project, no stray how-we-work files). If another document disagrees with this one, say so to the user.

## Never open   <!-- KIT-D042. Files and folders Claude must never read, search, copy or check, even when asked indirectly. Each line here ALSO gets deny rules in .claude/settings.json, so Claude Code enforces it: "Read(/<path>)", "Edit(/<path>)" and "Bash(*<distinctive part of the name>*)" (a single leading / means "from the repo root"; use /<folder>/** for a whole folder). Never "//C:/...": with the colon it matches nothing (sandbox test 2026-12-07). The Read rule stops Claude's file tools and cat; only the Bash rule stops Windows type and Get-Content; the rule in the global CLAUDE.md covers everything else (scripts, MATLAB, wildcard names). Delete this section only if the repo has no such files. -->
- (none: assumed by the Kit, 2026-12-26, because the repo is a fresh copy of Templates; Sean has not confirmed it, Q005)

## Git
- GitHub: ivsg-psu/PathPlanning_GridFreePathPlanners_MedialAxis
- **Git mode: branch mode**   <!-- "branch mode" (default: Claude commits and pushes only claude/… branches; the repo owner merges into main) or "owner commits" (opt-out: Claude never commits). The two modes differ in .claude/settings.json. To switch modes, the repo owner runs the kit's update_repo_kit.ps1 -GitMode branch (or owner): it changes this line and the settings together, keeping the repo's own rules. Details: skill git-workflow. -->
- File sizes: under 20 MB may be committed; over 20 MB goes to `LargeData/` (never committed) unless the repo owner approves an exception, recorded in `Documents/Claude/style_exceptions.md` (KIT-D030). (GitHub warns at 50 MB and refuses 100 MB.) No `LargeData/` folder yet.

## Purpose
MedialAxis plans a path along the middle of the corridors between obstacles, and replans when a corridor is blocked. It is for users of grid-free path planners who want alternate routes through other corridors. (from the Kit's setup message, 2026-12-26; BoundedAStar README_MEDIALAXIS.md:4)
- **State (2026-12-26):** the planner came from BoundedAStar and works without it; first release MedialAxis_2026_12_26. No known faults are open; limits are in README.md, "Known limits".

## Start here
- State: `Documents/Claude/handoff.md`, `work_queue.md`, `decisions.md` (the kit's start-up hook, installed on each computer, shows Claude the top of the handoff and the open work at session start).
- Paths on this computer (where this repo is, Claude's work folder `Project_MedialAxis`, git, MATLAB version): `CLAUDE.local.md`, one per computer, not committed. If it is missing, ask the user and create it from the kit's template.
- Design and reference docs: `Documents/Documentation_MedialAxis_<topic>.md`.
- Using the Claude app instead of Claude Code: paste `Documents/Claude/claude_app_project_instructions.md` into the app project's instructions.

## Commands
- Demo: `script_demo_MedialAxis` from the repo root; it installs the libraries (about 370 MB the first time) and opens a menu of 4 demos.
- Tests: one script per function, `Functions/script_test_fcn_MedialAxis_<name>.m`, 15 in all. Hidden, in `<Project_MedialAxis>\scratch`: `claudeRun_plannerTests` (12, about 10 s), `claudeRun_testMenuIcon` (2, 15 s), `claudeRun_testPanels` (1, about 60 s), `claudeRun_menu` (the main demo and its menu).
- After any change to planning or replanning, also in scratch: `claudeRun_judgeNew` (replans against an independent answer; for finishes outside the blocked corridor only "right" may be above 0), `claudeRun_judgeFew` (the same with one or two obstacles), `claudeRun_judgeFinishAhead` (a finish inside the blocked corridor, each choice against a real blockage), `claudeRun_simulate` (a vehicle meets real blockages until it arrives or no way is left) and `claudeRun_routesAfter` (same routes as the first copy).
- DebugTools' release check, all 262 test sections: `claudeRun_releaseCheck` in scratch, without the installer, 1 to 2 minutes; or the section in the demo script, switched off by `if 1==0`.

## Layout (only what differs from the profile's standard)
- `DemoScripts/`: demo scripts run from the demo menu, with no test scripts; one explanation file each in `Documents/`.
- `Installer/`: a verbatim copy of DebugTools' installer; never edited here, it updates itself.

## Single sources ("one list in one place")
- Libraries this repo needs: `dependencies.json`.
- Repo settings (short name, MATLAB release, folders on the path): the demo script's "Settings for this repo (EDIT HERE)".
- Demos in the menu: `demoList` in the demo script.
- How a graph is drawn: `fcn_MedialAxis_plotGraph`; the other functions call it.
- IVSG BOOTSTRAP block: its source is the Templates repo; copied whole, never edited here.   <!-- Other files point to the list instead of copying it (example: "what never goes to the student repo: README.md, 'What stays in this repo'"). -->

## Conventions for this repo
- Units: any, as long as all inputs agree; plot labels name none (D003). Points are [x y] rows.
- The planner's functions keep their names, `fcn_MedialAxis_...`, and accept the older `flag_do_plot` by position beside `FigNum`: BoundedAStar's studies call them that way.
- Plots have solid lines only. (Sean's rule in BoundedAStar's `CLAUDE.md`:54)

## Related repos
- Change requests to any repo go to the shared folder `%USERPROFILE%\Desktop\Claude\Requests\<that repo>\`, never into that repo (skill `change-requests`, KIT-D052).   <!-- kit line: update_repo_kit.ps1 keeps it current -->
- BoundedAStar (`ivsg-psu/PathPlanning_GridFreePathPlanners_BoundedAStar`; read only from here): where the planner came from (commit dd374e3). It still has its own copy, which it can now replace by the release (its own decision); its 7 studies use the planner.
- Libraries the planner uses:
  - MapGen: `fcn_MapGen_polytopesFillFieldsFromVertices`, `fcn_MapGen_polytopesIncreaseVertexCount`.
  - PlannerTools: `fcn_PlannerTools_checkReachability`.
  - AStar: `fcn_AStar_planPath`.
- Templates (`ivsg-psu/Errata_MATLAB_Templates`): the source of the layout, the bootstrap block and the three demo functions (`demoPanels`, `demoMenu`, `demoIcon`).

## Glossary
- Medial axis: the edges of the Voronoi diagram, used as a graph with one edge per corridor. (from BoundedAStar README_MEDIALAXIS.md:4)
- Triangle chain: one edge of that graph, a list of triangles whose circumcenters run along the corridor, with the corridor's width and length. (from BoundedAStar fcn_MedialAxis_addPointToAdjacencyMatrixAndTriangleChains.m:34-39)
- Denylist: the triangle chains, by row number, that a route may not use. (from BoundedAStar fcn_MedialAxis_makeCostGraphAndAllPoints.m:80-84)
- Choke: the narrowest estimated corridor width along a route. (from BoundedAStar fcn_MedialAxis_plannerWrapper.m:42)

## Gotchas
What running changes:
- Each demo a person runs from the menu saves `Data/answersSoFar_MedialAxis_demo.mat`, which is git-ignored.
- The main demo can download into `Utilities/` (git-ignored) and overwrite the tracked file in `Installer/`.
- `fcn_INTERNAL_clearUtilitiesFromPathAndFolders`, switched off by `if 1==0` in the demo script, deletes `Utilities/`.
- The demoMenu test writes to the Windows temp folder, not the repo.

The planner:
- It keeps its graph and the denylist in the global variables `medial_axis_graph` and `denylist_route_chain_ids`; each new plan clears the denylist (B001).
- `replanWrapper` stops with an error unless `plannerWrapper` ran first.
- Rows that `addPoint...` adds to the corridor table are temporary: never keep their numbers between calls (B002).
- Corridors have a direction, one row each way. The denylist holds the row reported; `replanWrapper` also closes the other way (D007). A row put in the denylist by hand closes one way only.
- After a stop (`replan_outcome` 'stopped') the old route is kept, so the same place can be asked again. After a new route, a report from the same place means the way ahead on that new route.

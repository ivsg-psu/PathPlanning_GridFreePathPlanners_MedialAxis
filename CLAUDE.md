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
- **State (2026-12-26): the planner is not here yet.** The README, demos, functions, images and documents are still those of Templates, the lab's template repo; do not take them as a description of MedialAxis (W002). The planner's 11 functions and 11 tests are in BoundedAStar, `Functions/ToMedialPlanner/`, and come here with W001, after the Kit's go-ahead. (from README.md:1-16; file listing of both repos)

## Start here
- State: `Documents/Claude/handoff.md`, `work_queue.md`, `decisions.md` (the kit's start-up hook, installed on each computer, shows Claude the top of the handoff and the open work at session start).
- Paths on this computer (where this repo is, Claude's work folder `Project_MedialAxis`, git, MATLAB version): `CLAUDE.local.md`, one per computer, not committed. If it is missing, ask the user and create it from the kit's template.
- Design and reference docs: `Documents/Documentation_MedialAxis_<topic>.md`.
- Using the Claude app instead of Claude Code: paste `Documents/Claude/claude_app_project_instructions.md` into the app project's instructions.

## Commands
For the planner: none, because its code is not here yet (W001). For the Templates example code (read, not run in this repo):
- Demo: `script_demo_Templates` from the repo root; it installs nothing and opens a menu of 7 demos. (from script_demo_Templates.m:220-248; dependencies.json is `[]`)
- Tests: one script per function, `Functions/script_test_fcn_Templates_<name>.m`, 4 in all. (from the Functions folder)
- All tests, slow: the release check in the demo script, switched off by `if 1==0`; it installs DebugTools first. (from script_demo_Templates.m:175-182)

## Layout (only what differs from the profile's standard)
- `DemoScripts/`: demo scripts run from the demo menu, with no test scripts; all 7 are Templates examples. (from README.md:108)
- `Installer/`: a verbatim copy of DebugTools' installer; never edited here. (from README.md:113)

## Single sources ("one list in one place")
- Libraries this repo needs: `dependencies.json`, now `[]`. (from script_demo_Templates.m:119-121)
- Repo settings (short name, MATLAB release, folders on the path): the demo script's "Settings for this repo (EDIT HERE)". (from script_demo_Templates.m:94-117)
- Demos in the menu: `demoList` in the demo script. (from script_demo_Templates.m:218-228)
- IVSG BOOTSTRAP block: its source is the Templates repo; copied whole, never edited here. (from script_demo_Templates.m:263-267)
- Files left over from Templates: the item note of W002 in `Documents/Claude/work_queue.md`.   <!-- Other files point to the list instead of copying it (example: "what never goes to the student repo: README.md, 'What stays in this repo'"). -->

## Conventions for this repo
- Units and coordinates: UNCONFIRMED, waiting on Sean (Q002). The planner takes (x,y) points; only its plot labels name a unit, km. (from BoundedAStar fcn_MedialAxis_addCostsToTriangleChains.m:139-140)
- The planner's functions keep their names, `fcn_MedialAxis_...`. (from the Kit's setup message, 2026-12-26)

## Related repos
- Change requests to any repo go to the shared folder `%USERPROFILE%\Desktop\Claude\Requests\<that repo>\`, never into that repo (skill `change-requests`, KIT-D052).   <!-- kit line: update_repo_kit.ps1 keeps it current -->
- BoundedAStar (`ivsg-psu/PathPlanning_GridFreePathPlanners_BoundedAStar`; read only from here): holds the planner until W001 copies it from `main`. The two repos are not meant to need each other afterwards. (from the Kit's setup message, 2026-12-26)
- Libraries the planner will need (none is used yet):
  - MapGen: `fcn_MapGen_polytopesFillFieldsFromVertices`, `fcn_MapGen_polytopesIncreaseVertexCount`. (from BoundedAStar fcn_MedialAxis_plannerWrapper.m:95-96, fcn_MedialAxis_makeAdjacencyMatrixAndTriangleChains.m:118)
  - PlannerTools: `fcn_PlannerTools_checkReachability`. (from BoundedAStar fcn_MedialAxis_plannerWrapper.m:137)
  - AStar: `fcn_AStar_planPath`, in place of `fcn_BoundedAStar_planPathOnGraph`; not read here. (from the Kit's setup message, 2026-12-26)
- Templates (`ivsg-psu/Errata_MATLAB_Templates`): the source of the layout, the bootstrap block and every example file here. (from README.md:16, script_demo_Templates.m:263-267)

## Glossary
- Medial axis: the edges of the Voronoi diagram, used as a graph with one edge per corridor. (from BoundedAStar README_MEDIALAXIS.md:4)
- Triangle chain: one edge of that graph, a list of triangles whose circumcenters run along the corridor, with the corridor's width and length. (from BoundedAStar fcn_MedialAxis_addPointToAdjacencyMatrixAndTriangleChains.m:34-39)
- Denylist: the triangle chains, by row number, that a route may not use. (from BoundedAStar fcn_MedialAxis_makeCostGraphAndAllPoints.m:80-84)
- Choke: the narrowest estimated corridor width along a route. (from BoundedAStar fcn_MedialAxis_plannerWrapper.m:42)

## Gotchas
What running would change (read, not run):
- Each demo run from the menu saves `Data/answersSoFar_Templates_demo.mat`, which is git-ignored. (from script_demo_Templates.m:241, Functions/fcn_Templates_demoMenu.m:651)
- The release check, and any demo run once `dependencies.json` lists a library, can download into `Utilities/` (git-ignored) and overwrite the tracked file in `Installer/`. (from Installer/fcn_DebugTools_autoInstallRepos.m:1261, :1625)
- `fcn_INTERNAL_clearUtilitiesFromPathAndFolders`, switched off by `if 1==0`, deletes `Utilities/`. (from script_demo_Templates.m:150-152, :290)
- The demoMenu test writes to the Windows temp folder, not the repo. (from Functions/script_test_fcn_Templates_demoMenu.m:572-588)

The planner (in BoundedAStar until W001):
- It keeps its graph and the denylist in the global variables `medial_axis_graph` and `denylist_route_chain_ids`. Clear the denylist before planning on another map: the planner itself does not (W003). (from BoundedAStar fcn_MedialAxis_replanWrapper.m:89-94, fcn_MedialAxis_plannerWrapper.m:128)
- `replanWrapper` stops with an error unless `plannerWrapper` ran first. (from BoundedAStar fcn_MedialAxis_replanWrapper.m:90-92)

# Handoff — 2026-12-26 20:44 ET
Was doing: W005, the first release. W006, W009 (B006, B007) are done; the install into an empty folder is tested. The merge and release are asked for (MRG1, release name MedialAxis_2026_12_26).
Files touched (uncommitted): none after the release-notes commit (see git log).
Running now: nothing
Next step: when Sean says it is released, check once with `gh release list --limit 3`; then change the State line of CLAUDE.md ("no release yet"), close W005, and tell BoundedAStar (its requests REQ_MedialAxis_W001, W007, W009) that the release is there. New work before the merge goes on this branch.
Open questions: none
Waiting on the user: the merge and the release; the "Never open" line of CLAUDE.md, confirmed only through the Kit so far
Gotchas found this session: a point's nearest triangle can be on either side of it, up to about 0.4 away on the test map: compare places along the center line, not triangles. A check that finds no way itself must flag a route, not pass it. After a new route, a report from the same place means the way ahead on that new route.
Not checked: BoundedAStar's studies with this version. (Template v1.10 is the newest, by the Kit's reading of the Templates folder; the demos were looked at by Sean, T001.)
Scratch tools worth keeping, in `Project_MedialAxis\scratch`: `claudeRun_plannerTests`, `claudeRun_judgeNew`, `claudeRun_judgeFew`, `claudeRun_judgeFinishAhead`, `claudeRun_simulate`, `claudeRun_w006Sections` (each section of the replan test on its own), `claudeRun_routesAfter`, `claudeRun_menu`, `claudeRun_releaseCheck`, `claudeRun_freshCopy`, `claudeRun_freshInstall` (downloads: ask first), `claudeRun_demoPictures`.
Commit message ready: none pending
Context not carried over: none

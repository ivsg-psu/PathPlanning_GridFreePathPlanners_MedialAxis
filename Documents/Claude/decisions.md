# Decisions: MedialAxis
<!-- Kit v0.9. Append-only: add entries at the bottom; never edit an old one. To change a decision, add a new entry that says "supersedes D###". Decisions in the words of the person who made them. -->

## Entry format

```
## D### · YYYY-MM-DD HH:MM ET · <who decided>
<What was decided.>  ← <Q-ID or S-ID it answers, if any>
Why: <reason>
Affects: <W-IDs, files, skills>
```

---

## D001 · 2026-12-26 · Sean Brennan (sbrennan@psu.edu)
Set up this repo from Claude_BrennanStarterKit with profiles core, matlab.
Why: uniform behavior across projects.
Affects: CLAUDE.md, .claude/, Documents/Claude/.

## D002 · 2026-12-26, time not given · Sean Brennan, as passed on by the Kit's session (not Sean's own words)
The medial-axis planner gets its own repo, this one. Its 11 functions keep their names, `fcn_MedialAxis_...`, and are copied from BoundedAStar's `main` after its next merge.  ← the Kit's Q343
Why: not given in the message.
Affects: W001, CLAUDE.md (Purpose, Related repos).

## D003 · 2026-12-26, about 6:10 AM ET · Sean Brennan, as passed on by the Kit's session (clicked in the Kit's chat, not here)
All three draft goals. Any units, as long as all inputs agree. The README's text and the slides move here; the 7 studies stay in BoundedAStar. The global variables stay, and every new plan clears the blocked corridors. No private files.  ← Q001 A, Q002 A, Q003 A, Q004 A, Q005 A
Why: not given in the message.
Affects: G1 to G3, W001, W003. The "Never open" line of CLAUDE.md is unchanged until Sean confirms it in this repo's own chat.

## D004 · 2026-12-26, about 6:16 AM ET · Sean Brennan (clicked in this repo's chat)
"Remove all 29" Templates example files; "Copy now" the planner from BoundedAStar's folder; "Download them", the libraries AStar, PlannerTools and MapGen with what they need.  ← Q006 A, Q007 A, Q008 A
Why: not given.
Affects: W001, W002. The download came to 10 libraries, 367 MB in `Utilities/` (git-ignored).

## D005 · 2026-12-26, about 3:45 PM ET · Sean Brennan (in the Kit's chat; the words were passed on by the Kit's session)
"Each of these cases might arise under different circumstances. Would it be possible to expose an input option to the function that allows the different behaviors to occur? That would also work well with option C. Which would be a secondary optional input. Default case should probably be to simply stop whenever the corridor ahead is reported as blocked."  ← Q009
The Kit's reading, not Sean's words: the default stop is only for a finish inside the blocked corridor; a stop is a result, not an error; when the distance to the blockage is given, it settles the case.
Why: the cases arise under different circumstances.
Affects: W006, `fcn_MedialAxis_replanWrapper`.

## D006 · 2026-12-26 15:47 ET · Sean Brennan (in the Kit's chat; the words were passed on by the Kit's session)
"Correct, stop only when the finish is in that corridor. This forces the user to decide whether to proceed, or even whether to call the function again with an optional input argument that specifies where the blockage is within the corridor."  ← Q009, confirms the reading in D005
Why: the user decides whether to proceed.
Affects: W006. A second call after a stop gives the same route, and leaves the same memory, as if it had been the first.

## D007 · 2026-12-26, about 4:20 PM ET · Sean Brennan (clicked in the Kit's chat; passed on by the Kit's session)
"No, close it both ways": no route may drive all of a reported stretch from its other end; driving in from the other end to a finish inside the corridor stays allowed. "Yes, once": download the 10 libraries one time, just before the release, into a test folder in `Project_MedialAxis\scratch`.  ← Q010 A, Q011 A
Why: not given in the message.
Affects: B006, W009, W005.

## D008 · 2026-12-26, about 8:40 PM ET · Sean Brennan (clicked in this repo's chat)
"Yes, start it": the install test with one download of the 10 libraries.  ← Q012 A
Why: not given.
Affects: W005. Also corrects the time in D007: Sean's answers came shortly before 4:59 PM, not about 4:20 PM (the Kit's correction).

## D009 · 2026-12-26 21:23 ET · Sean Brennan (typed in this repo's chat)
"No private files in this repo, confirmed."  ← Q005 A, now confirmed here
Why: not given.
Affects: the "Never open" section of CLAUDE.md.

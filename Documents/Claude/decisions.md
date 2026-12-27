# Decisions: VGraph
<!-- Kit v0.9. Append-only: add entries at the bottom; never edit an old one. To change a decision, add a new entry that says "supersedes D###". Decisions in the words of the person who made them. -->

## Entry format

```
## D### · YYYY-MM-DD HH:MM ET · <who decided>
<What was decided.>  ← <Q-ID or S-ID it answers, if any>
Why: <reason>
Affects: <W-IDs, files, skills>
```

---

## D001 · 2026-12-23 · Sean Brennan (sbrennan@psu.edu)
Set up this repo from Claude_BrennanStarterKit with profiles core, matlab.
Why: uniform behavior across projects.
Affects: CLAUDE.md, .claude/, Documents/Claude/.

## D002 · 2026-12-23 about 12:43 AM ET · Sean Brennan, clicked in the Kit's chat (its Q299 A) and passed on by the Kit's session
"Test, then fix": VGraph may test, and then fix, the suspected bugs W001, W002 and W003.
Why: not stated in the message.
Affects: W001, W002, W003.

## D003 · 2026-12-23 about 12:43 AM ET · Sean Brennan, passed on by the Kit's session with D002
Both draft goals (G1 correct graphs, G2 demos and README that work for a new user) are accepted.  ← Q002
Why: not stated in the message.
Affects: the goals in work_queue.md.

## D004 · 2026-12-23 01:19 ET · Sean Brennan
"Yes, download": Claude may download the five IVSG libraries the demo needs into a scratch copy of VGraph, to run the full test suite before the merge.  ← Q006
Why: the older tests had not been run with the fixes.
Affects: W010. Note: running the demo also fetched a sixth library, GPSClass_v2023_06_29, because the newest installer adds what PlotRoad needs; it is in the scratch copies only.

## D005 · 2026-12-23 after 3:05 AM ET · Sean Brennan, clicked in the Kit's chat (its Q307 A) and passed on by the Kit's session
VGraph is released after BoundedAStar has fixed its B001 and shown in a scratch copy that both fixes work together (option B).  ← Q007
Why: not stated in the message.
Affects: W015, W016.

## D006 · 2026-12-23 after 3:51 AM ET · Sean Brennan (clicked)
How the demo and README work is done: Claude may read the Templates repo and copy its shared files, renamed; it may download the newest IVSG libraries (indirect ones too) from GitHub's ivsg-psu into scratch copies, by the lab's installer; one branch and one merge request at the end; of the five files the old main demo had changed on `main`, Claude commits only the installer, and Sean discards the other four. "A, and fix main demo to use new demo menu, avoiding creation of new files in future runs."  ← Q008 A, Q009 A, Q010 A, Q011
Why: the work runs unattended.
Affects: W017.

## D007 · 2026-12-23 after 3:51 AM ET · Sean Brennan (clicked)
VGraph moves to the whole Templates layout v1.7. The menu holds nine demos: one point's view, the whole graph, concave obstacles, the points table, adding, removing, edge costs, room to grow, points in obstacles. The menu replaces the 13 examples in the main demo. The old add/remove demo is removed.  ← Q012 A, Q013 A, Q014 A, Q015 A
Why: not stated.
Affects: W017, W005.

## D008 · 2026-12-23 after 3:51 AM ET · Sean Brennan (clicked)
Code: all DebugTools input checks are replaced now by MATLAB's own checks. Tests write into a temporary folder, and the test log is no longer tracked. Maps may use any one unit, and plot labels name none.  ← Q016 B, Q018 A, Q001 A
Why: not stated.
Affects: W017, W004.

## D009 · 2026-12-23 after 3:51 AM ET · Sean Brennan (clicked)
Documents and removals: the README is corrected and keeps its layout; the release notes get their own file, `Documents/Documentation_VGraph_ReleaseNotes.md`; pointers to the BoundedAStar slides are removed; `Documents/LapsLibrary.pptx`, the two Laps zip files and `Functions/DEPRECATED` are removed.  ← Q017 A, Q019 A, Q020 A, Q004 A, Q005 A
Why: not stated.
Affects: W006, W017.

## D010 · 2026-12-23 after 3:51 AM ET · Sean Brennan
Which repos call VGraph: "Not sure, but might check with RepoCensus".  ← Q003
Affects: W018. Until it is known, functions keep their inputs and outputs.

## D011 · 2026-12-23 05:04 ET · Sean Brennan
"Please hold merge requests until tomorrow. Continue in unattended mode hereafter."
Why: not stated.
Affects: W017 (MRG4 is held; work goes on the same branch, and one request follows on 2026-12-24), and all other cards.

## D012 · 2026-12-24 after 1:59 AM ET · Sean Brennan (clicked)
The two old animations at the repo root are removed. In concave mode, the one-point function also blocks lines inside an obstacle; if a planner in BoundedAStar or Greedy relied on them, the function would stay and only warn. The two unfinished functions stay; only the -1 read as `isConcave` is corrected.  ← Q021 A, Q022 A, Q027 A, Q023 A
Why: not stated.
Affects: W019, W020.

## D013 · 2026-12-24 after 1:59 AM ET · Sean Brennan
Claude may read the MATLAB code of BoundedAStar and Greedy, read only (Q024 A). Test runs: "Use the libraries that are installed locally", so nothing is downloaded (Q025). All work goes on `claude/2026-12-23-demo-menu`, for one merge (Q026 A).
Why: not stated.
Affects: W017, W019. Note: the main demo looks for newer libraries online each time, so tests start the demo menu without it.

## D014 · 2026-12-24 after 1:59 AM ET · Sean Brennan
"Sean just reviewed them all - they look very good!" (the nine demos, Q028). Claude prepares a release together with the merge request (Q029 A).
Affects: T001, W017.

## D015 · 2026-12-24 02:53 ET · Sean Brennan
"Hold on merging until evening activity is done. Please fix W021, W022, and W023 in unattended mode if possible. Sean wants there to be no pending work in this repo when it is archived."
Affects: W021, W022, W023, W025.

## D016 · 2026-12-24 about 3:00 AM ET · Claude, on its default while unattended; Sean may change it before the merge
(1) The new input `isConcave` goes before `figNum`, and a call with a single option still means `figNum`. (2) `fcn_VGraph_findEdgeWeights` gives (1 + cost) times the length for a line through one obstacle, its length for a free line, and Inf for none.
Why: (1) no caller breaks. (2) MapGen defines `cost` as the "fraction above free space traversal cost", and both through planners of BoundedAStar charge (1 + cost) times the distance.
Affects: W021, W023. No caller of `fcn_VGraph_findEdgeWeights` is known, but 204 repos could not be checked.

## D017 · 2026-12-24 14:02 to 14:06 ET · Sean Brennan
"Let's not do a release until all the pending tasking that we can do has been done. For example, we may discover issues in doing the demos that would, again, require another release. Generally, releases should be done when there's no known bugs and all demos and testing have passed." (L002)
- Q030 A: one fresh install that downloads the newest libraries into a scratch copy.
- Q031 "A and B as options. If results are quite different between options, perhaps we can illustrate this with another demo."
- Q032 A: renaming functions and joining X and Y inputs stay ideas in the code's to-do lists, not in this release.
Affects: W025, W026, W027.

## D018 · 2026-12-24 about 14:07 ET · Claude, on its default; Sean may change it before the merge
Both new costs include the length of the move itself. The text of Q031 B named only the route that is left.
Why: the to-do item wants a greedy planner to give Dijkstra's answer, and only the sum does that. To get the route alone, subtract the 'movement distance' costs.
Affects: W026.

## D019 · 2026-12-24 14:39 ET · Sean Brennan
Comments on the demos: "Avoid dotted lines in all demos", and "For demo 11, are we planning a follow-up to the Vgraph functionality that allows shared edges to either be classified as traversable or not? If so, would that be hard to build now? Asking as it would make sense to show this functionality as latter panels in demo 11."
Affects: W028, W029.

## D020 · 2026-12-24 about 14:50 ET · Claude, on its default; Sean may change it before the merge
(1) Classifying shared edges is a function of its own, `fcn_VGraph_classifySharedEdges`, applied to a finished graph; without it, shared edges stay in the graph, as before. (2) Its default is "not traversable". (3) Dashed lines are made solid too, not only dotted ones.
Why: (1) no existing call changes. (2) Who calls it wants edges taken out, and a gap of no width is no way for a vehicle.
Affects: W028, W029.

## D021 · 2026-12-26 21:52 ET · Sean Brennan, in the Kit's chat (its Q353) and passed on by the Kit's session
"Q353: start both": VGraph takes BoundedAStar's request W030: move the three 3D visibility functions here with tests, and prepare a release. No merge, release or download is approved by this.
Why: not stated in the message.
Affects: W031.

## D022 · 2026-12-26 about 22:05 ET · Claude, on its default; Sean may change it before the merge (Q036)
(1) The names proposed by BoundedAStar are kept: `fcn_VGraph_3dGraphGlobal`, `fcn_VGraph_3dGraphAddPoints`, `fcn_VGraph_3dEdgesThroughObstacles`, a family of three. (2) The unused input `dt` is gone. (3) `timeSpacePolytopes` is required; obstacles without it are an error, also in fast mode. (4) `fcn_VGraph_3dGraphAddPoints` takes the first six inputs of the whole-graph function, in the same order. (5) The figure number is given by name, `FigNum=`. (6) No progress windows.
Why: the names are new here, so no call exists that could break; BoundedAStar keeps the old names as relay files. A call in the old order always stops with an error (checked, 7 kinds of call). (6) The new functions are faster, and nothing else in this repo opens windows.
Affects: W031.

## D023 · 2026-12-26 about 22:20 ET · Claude, on its default; Sean may change it before the merge
The repo moves from template v1.7 to v1.10 in the same release: the setup block, the installer copy, and the demo player with its test. DebugTools is not listed in `dependencies.json`, although the test runner calls it: the installer brings it whenever the list has an entry, and the lab's release check warns when it is listed here.
Why: a release should hold all known changes (KIT-D082), and the update breaks nothing known.
Affects: W033.

## D024 · 2026-12-26 between 22:33 and 22:36 ET · Sean Brennan (clicked)
- The moved 3D functions keep the inputs Claude gave them (D022).  ← Q036 A, clicked in the Kit's chat and passed on
- One fresh install that downloads the lab's libraries into an empty scratch copy: "Yes, once".  ← Q037 A, also clicked in VGraph's session
- VGraph's sessions may always read BoundedAStar's folder, read only; it is recorded in `CLAUDE.local.md`.  ← Q038 A, also clicked in VGraph's session
Why: not stated.
Affects: W031.

## D025 · 2026-12-26 22:41 ET · Sean Brennan, in the Kit's chat (answer to T003) and passed on by the Kit's session
"For Vgraph demo 13, suggest showing after last panel the method wherein someone can use the possible paths to perform minimum cost calculations This consists of creating a virtual point that is connected to all the final endpoints time valued locations with a 0 cost for that last connection. A path planner is then called to go from the start point to the virtual point with a minimum cost specification. The resulting path is thus the one that minimizes the cost over all possible interception trajectories. And the point in time that it passes through the goal point is the point that minimizes the cost. This use of a virtual goal point that is connected to an entire sequence of points is a very powerful tool that is likely to be reused in many different forms hereafter. And this demo is a very good place to start exposing this idea."  ← T003
Affects: W034, T003b. Claude's choices: the first seven panels stay; three costs are shown (distance, time, and a mix that picks a time in between); MATLAB's own `shortestpath` is the planner; the method stays inside the demo for now, as `fcn_INTERNAL_findBestArrival`.

## D026 · 2026-12-26 about 23:15 ET · Claude, after two remarks of Sean Brennan on another repo's demo, passed on by the Kit's session; Sean may change it before the merge
Demo 13 names a unit on every axis and every number: meters and seconds. Sean, 23:02: "Avoid dotted lines in demos" (as D019 here), and a distance without a unit was hard to understand there.
Why: D008 (plot labels name no unit) stays for the functions and for demos 1 to 12, whose maps may be in any unit. Demo 13 mixes distance, time and speed, so its numbers need units.
Affects: W034, T003b.

## D027 · 2026-12-26 23:35 ET · Sean Brennan, in the Kit's chat (answer to T003b) and passed on by the Kit's session
"It looks good, and nice use of different cost valuations to show that each generates a different path, yet still using essentially the same visibility graph and path-planning tool. The only issue is one line: "So an A* planner must guess the way to the nearest goal point, or use 0" This makes little sense - there's no guessing involved at all, it's all mechanistic. A better closing line: "Each different cost valuation generates a different path, while using the same visibility graph and path-planning tool." (feel free to reword, especially to get it shorter)"  ← T003b
Affects: demo 13, and its explanation, which now says what A*'s heuristic is: a lower bound. The README and the help of `fcn_VGraph_costCalculate` say so too, in place of "guess". Demos 7 and 12 followed (D028).

## D028 · 2026-12-27 00:26 ET · Sean Brennan
Before the merge, in the Kit's chat (its Q360, passed on by the Kit's session): "Fixes first". In this chat: "Yes, both lines (Recommended)" ← Q039, and "Yes, remove both (Recommended)" ← Q040.
So: five functions refuse an `isConcave` other than 0, 1 or empty (W037); demos 7 and 12 no longer say "guess"; `CLAUDE.md` gives no count of cases, and its line on `isConcave` matches the code; `Images/ThreePolytopesMECC.gif` and `Images/dilationAnimation.gif`, which nothing showed, are removed.
Claude's choice, on its default: the new check runs in every mode, also with `figNum` = -1 and with input checks turned off, because the mistake it catches is a -1 in the wrong place.

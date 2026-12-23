# Work queue: VGraph   (updated 2026-12-23)
Next IDs: Q006 · S001 · W009 · D002 · T001 · B001 · L001 · R001
<!-- Kit v0.9. The kit's startup hook shows Claude this file from the top down to the Item notes, Finished or Done section, each line cut at about 260 characters: keep the important parts near the top, and every card shown (the start-up text ends with "cut for length" when it is not; long sections go below Item notes). The priorities are cards: skill session-handoff and its cards.md (template, fields, rules; Kit W084). Claude updates the ID ledger in the same edit that assigns an ID. -->

## Goals
*Two to five goals: what will be true, for whom, and what shows it is reached. Every card names one. Claude drafts them marked (draft); the user confirms.*
- **G1 (draft) Every function that makes or updates a visibility graph gives the right answer for path planners.** Done when: tests with known answers pass, and adding or removing an obstacle gives the same graph as computing it from scratch.
- **G2 (draft) A new user can install the repo, run its demos and follow the README without meeting an error.** Done when: both demos run cleanly from a fresh clone, and the README matches the code.

## Names
*Names a cold reader (who knows the user's projects but not this session) would not know.*
- **visibility graph (vGraph)**: a square table with a 1 where one map point can see another in a straight line.
- **points table (pointsWithData)**: the 5-column list of all map points; start and finish are its last two rows.
- **begin/end code**: column 5 of the points table: 1 for first vertex or start, 2 for last vertex or finish, 0 otherwise.
- **convex mode / concave mode**: how the visibility check treats two points on the same obstacle; convex is the default.
- **BoundedAStar**: the path-planning repo this code was taken out of.

## Priorities
*As of: 2026-12-23 00:42*
*One card per open W- or T-item, ranked in the user's order (#1 first). Status is Now, Waiting, Paused, Blocked or Someday; Next by is the user's first name, Claude, or a repo. Fields and rules: skill session-handoff, cards.md.*
*The order below is Claude's proposal. W001 to W004 come from reading the code only; nothing has been run.*

### #1 The start point sees the finish point when nothing is between them
*In the default convex mode, the code appears to mark start and finish as blocked from each other even on a clear map. Found by reading; a two-minute test settles it.*
- **Status:** Now
- **Goal:** G1
- **What:** Test, then fix, the same-obstacle rule in `Functions/fcn_VGraph_clearAndBlockedPoints.m` lines 562-578. Start and finish both have obstacle ID -1, so the rule treats them as one obstacle. Their begin/end codes are 1 and 2, so it gives 0 - 1*2 = -2, and the cleanup on line 575 removes only -1. The sum is then not zero, which means "blocked".
- **Why:** A planner would miss the straight path from start to finish. With the older code (1 for both) the result is -1, which is cleaned up, so the change to 1 and 2 may have caused it.
- **How:** Reproduce with one small obstacle well away from the line from start to finish, `isConcave` empty: expected 1 in the graph for start to finish, predicted 0. The prediction is wrong if the result is 1. Then fix, and keep the case as a test.
- **Then:** Claude does W002, whose check needs a correct full graph.
- **Next by:** Claude
- **Next:** Write the test case and run it hidden.
- **Sean's part:** Light: review the fix in the pull request.
- **Duration:** Claude 30 min, Sean 5 min
- **Can start:** now
- **As of:** 2026-12-23 00:40
- **ID:** W001

### #2 Adding an obstacle gives the same graph as computing it from scratch
*`fcn_VGraph_addObstacle` appears to mix two point orders and to fill in only one direction. The demo and tests check only sizes, so they would not notice. Found by reading.*
- **Status:** Waiting
- **Waits on:** W001, since the comparison needs a correct full graph.
- **Goal:** G1
- **What:** Three suspected faults in `Functions/fcn_VGraph_addObstacle.m`. (1) The graph puts the new points before start and finish (line 318), but the points table puts them after (line 252). (2) Edges from an old point to a new one start at zero and are never checked, because lines 331-335 list only edges that leave a new point. (3) A point's edge to itself is rechecked and can turn from 1 to 0.
- **Why:** A planner using the updated graph would miss edges or use wrong ones.
- **How:** Compare with `fcn_VGraph_clearAndBlockedPointsGlobal` on the enlarged map, point by point, with points matched by x and y. The finding is wrong if they agree.
- **Then:** Claude does the same comparison for removal (W003).
- **Next by:** Claude
- **Next:** Write the comparison test, after W001.
- **Sean's part:** Light: review the fix, including which point order is kept.
- **Duration:** Claude 1 h, Sean 10 min
- **Can start:** after W001
- **As of:** 2026-12-23 00:40
- **ID:** W002

### #3 Removing an obstacle removes only that obstacle's points
*`fcn_VGraph_removeObstacle` finds the points to delete by x and by y separately, so a point of another obstacle that shares one coordinate could be deleted. Found by reading.*
- **Status:** Now
- **Goal:** G1
- **What:** Lines 243-245 of `Functions/fcn_VGraph_removeObstacle.m` take the first point with the same x, and the first with the same y, and delete both sets. The obstacle ID in column 4 already says which points belong to it, and line 231 uses it.
- **Why:** Maps with lined-up obstacles, such as rows of rectangles, would lose the wrong points. The test map has irregular shapes, so it would not show this.
- **How:** Reproduce with two rectangles that share x values, removing the second. Then select by obstacle ID.
- **Then:** Claude adds the case to the test script.
- **Next by:** Claude
- **Next:** Write the two-rectangle test.
- **Sean's part:** Light: review the fix in the pull request.
- **Duration:** Claude 30 min, Sean 5 min
- **Can start:** now
- **As of:** 2026-12-23 00:40
- **ID:** W003

### #4 The tests check visibility values, and leave tracked files alone
*The suite's last logged run has no failures, but the visibility tests check types and sizes, with "check manually" where the values belong. Running it also rewrites tracked files.*
- **Status:** Waiting
- **Goal:** G1
- **What:** Add known answers to the tests of the core functions. Write pictures, data and the log somewhere git ignores. Decide whether the suite should also run `Functions/Demos/`, which it skips now.
- **Why:** W001 to W003 could all be true while every test passes; and each run leaves changed files that hide real changes.
- **How:** Small hand-checked maps first; then one output folder for all test files. The list of rewritten files is in CLAUDE.md, Gotchas.
- **Then:** Sean reviews; later fixes rely on the suite.
- **Next by:** Claude
- **Next:** List the values each core test should check.
- **Sean's part:** Light: confirm the hand-checked answers.
- **Duration:** Claude 2 h, Sean 15 min
- **Can start:** after W001 to W003
- **Waits on:** W001 to W003, whose test cases are the first part of it.
- **As of:** 2026-12-23 00:40
- **ID:** W004

### #5 The add/remove demo runs to the end
*`Functions/Demos/script_demo_VGraph_AddRemoveObstacles.m` calls a function under its old name, which this repo no longer has.*
- **Status:** Now
- **Goal:** G2
- **What:** Line 129 calls `fcn_visibility_graph_remove_obstacle`; the function is now `fcn_VGraph_removeObstacle`, with the same inputs in the same order.
- **Why:** The demo should stop there with an error, unless another library on the path still has the old name.
- **How:** Change the name, run the demo hidden, and check that the inputs still fit: it passes empty start and finish points.
- **Then:** Nothing further.
- **Next by:** Claude
- **Next:** Change the call and run the demo.
- **Sean's part:** Unattended: none beyond the pull request.
- **Duration:** Claude 15 min, Sean 2 min
- **Can start:** now
- **As of:** 2026-12-23 00:40
- **ID:** W005

### #6 The README matches the code
*Its purpose and function list agree with the code; some details do not. Nothing was changed.*
- **Status:** Now
- **Goal:** G2
- **What:** (1) The dependency list lacks GeomClassLibrary, which the demo installs and `fcn_VGraph_generateDilationRobustnessMatrix` uses. (2) It names MATLAB 2020b, but `fcn_VGraph_addObstacle` uses `combinations`, which Claude recalls as new in R2023a, and `fcn_VGraph_findEdgeWeights` and `fcn_VGraph_convertPolytopetoDedupedPoints` use `extractfield`, recalled as Mapping Toolbox; both to be checked. (3) The plotVGraph format line lacks the `saveFile` input. (4) It says only `isConcave` = 1 turns concave mode on; any nonzero value does. (5) It says installing happens only the first time; the installer looks for newer versions in every new session. (6) It points to `Documentation/bounded_astar_documentation.pptx`, which is not in this repo. (7) `Data/README_DATA.md` is still the blank template.
- **Why:** A new user would install the wrong things or look for a missing file.
- **How:** Correct the wrong content only; layout and voice stay.
- **Then:** Sean reviews the wording.
- **Next by:** Claude
- **Next:** Check the two MATLAB facts in (2) in the MathWorks documentation.
- **Sean's part:** Light: read the changed lines, and say where the missing document is.
- **Duration:** Claude 30 min, Sean 5 min
- **Can start:** now
- **As of:** 2026-12-23 00:40
- **ID:** W006

### #7 The points-in-obstacles check does what its header says
*Two suspected faults in `fcn_VGraph_polytopePointsInPolytopes`, found by reading while answering BoundedAStar's request. Its tests use neither option.*
- **Status:** Now
- **Goal:** G1
- **What:** (1) With `flagThrowError` = 1 and no point inside, outputs 4 and 5 are never set (lines 267-280), so asking for them, or for a plot, should give an error. (2) With `flagEdgeCheck` = 0, points on an edge probably still count as inside (line 262), because MATLAB's `inpolygon` includes edge points in its first output; the header says they are outside.
- **Why:** A planner could reject a start point that only touches an obstacle, or stop with an error on a valid map.
- **How:** Test a square with one point on its edge, and a clear map with the error option on. The findings are wrong if both match the header.
- **Then:** Claude tells BoundedAStar, which may switch to this function.
- **Next by:** Claude
- **Next:** Write the two test cases.
- **Sean's part:** Light: review the fix in the pull request.
- **Duration:** Claude 30 min, Sean 5 min
- **Can start:** now
- **As of:** 2026-12-23 00:42
- **ID:** W008

## Waiting on the user
*Only what is still undecided or untested; answered items come off as soon as they are read. A BUG answer closes the test and the fix becomes a card.*
### Questions
*Self-contained: files, items, options (recommended first), what each leads to.*
- **Q001:** What units do the maps in the VGraph repo use? Plots say km in three functions and m in four others and the main demo. (A) Any consistent unit: Claude documents that and takes the units off the plot labels. (B) Meters: all labels become m. (C) Kilometers: all labels become km.
- **Q002:** Are the two draft goals for the VGraph repo right: correct graphs from every function (including after adding or removing an obstacle), and demos and README that work for a new user? (A) Yes, both: Claude works in the proposed order, W001 first. (B) Correct graphs only: the demo and README work moves to Someday. (C) Sean rewrites them.
- **Q003:** Which other repos call the VGraph functions? This decides which callers Claude checks before a function's inputs or outputs change. (A) Only BoundedAStar. (B) BoundedAStar and others: Sean names them. (C) Not sure: inputs and outputs stay as they are.
- **Q004:** What should happen to three files in the VGraph repo that look left over from the Laps library: `Documents/LapsLibrary.pptx` and two `BreakDataIntoLaps` zip files in `Releases/`? (A) Remove all three from the repo; git history keeps them. (B) Keep the presentation, remove the zip files. (C) Keep all three.
- **Q005:** May the VGraph repo drop its two deprecated functions, `fcn_BoundedAStar_calculatePointsOnLines` and `fcn_BoundedAStar_findEdgeWeights`, with their two test scripts (all in `Functions/DEPRECATED`)? Nothing active in VGraph calls them. (A) Yes, once BoundedAStar confirms it does not use VGraph's copies. (B) Yes, now. (C) No, keep them.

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

## Finished (newest first)
- 2026-12-23 W007 Answered REQ_BoundedAStar_W005, a read-only check of where shared functions belong; the answer is in the receipt. No code changed.
- 2026-12-23 Project set up from Claude_BrennanStarterKit (core, matlab).

# Work queue: VGraph   (updated 2026-12-23)
Next IDs: Q008 · S001 · W017 · D006 · T001 · B001 · L001 · R001
<!-- Kit v0.9. The kit's startup hook shows Claude this file from the top down to the Item notes, Finished or Done section, each line cut at about 260 characters: keep the important parts near the top, and every card shown (the start-up text ends with "cut for length" when it is not; long sections go below Item notes). The priorities are cards: skill session-handoff and its cards.md (template, fields, rules; Kit W084). Claude updates the ID ledger in the same edit that assigns an ID. -->

## Goals
*Two to five goals: what will be true, for whom, and what shows it is reached. Every card names one. Claude drafts them marked (draft); the user confirms.*
- **G1 Every function that makes or updates a visibility graph gives the right answer for path planners.** Done when: tests with known answers pass, and adding or removing an obstacle gives the same graph as computing it from scratch.
- **G2 A new user can install the repo, run its demos and follow the README without meeting an error.** Done when: both demos run cleanly from a fresh clone, and the README matches the code.

## Names
*Names a cold reader (who knows the user's projects but not this session) would not know.*
- **visibility graph (vGraph)**: a square table with a 1 where one map point can see another in a straight line.
- **points table (pointsWithData)**: the 5-column list of all map points; start and finish are its last two rows.
- **begin/end code**: column 5 of the points table: 1 for first vertex or start, 2 for last vertex or finish, 0 otherwise.
- **convex mode / concave mode**: how the visibility check treats two points on the same obstacle; convex is the default.
- **BoundedAStar**: the path-planning repo this code was taken out of.

## Priorities
*As of: 2026-12-23 03:19*
*One card per open W- or T-item, ranked in the user's order (#1 first). Status is Now, Waiting, Paused, Blocked or Someday; Next by is the user's first name, Claude, or a repo. Fields and rules: skill session-handoff, cards.md.*
*The order below is Claude's proposal.*

### #1 After removing an obstacle, the obstacle IDs match the list of polytopes
*Confirmed by failing tests, then fixed in `fcn_VGraph_removeObstacle`. The full suite (216 cases) and the main demo pass. The merge is left.*
- **Status:** Waiting
- **Waits on:** Sean's merge of `claude/2026-12-23-points-in-polytopes`, which holds this fix and W008's (or of the older `claude/2026-12-23-obstacle-ids` first).
- **Goal:** G1
- **What:** After a removal, the points table kept the old obstacle IDs. `fcn_VGraph_selfBlockedPoints` then looked up the wrong obstacle, and `fcn_VGraph_findEdgeWeights` stopped with an error. The IDs are now renumbered.
- **Why:** Planners that use these functions after a removal would fail or use the wrong obstacle's cost.
- **How:** Pull request on GitHub; Claude's message has the text to paste. Guard: BUG cases 90005 to 90007 in the removal test script, and all five table columns compared in 90001 to 90004.
- **Then:** Claude starts a new branch from `main` for W005.
- **Next by:** Sean
- **Next:** Review the pull request and merge it.
- **Sean's part:** Light: review and merge.
- **Duration:** Sean 5 min
- **Can start:** now
- **As of:** 2026-12-23 03:19
- **ID:** W011

### #2 The fixed graphs reach other repos through a VGraph release
*BoundedAStar has checked its calls and does not object. The present release makes its planner draw routes straight through obstacles; part of the cause is in BoundedAStar itself.*
- **Status:** Waiting
- **Waits on:** BoundedAStar's repair of its own fault (its B001), and its check in a scratch copy that both fixes work together (D005).
- **Goal:** G1
- **What:** Release the fixes of W001, W002, W003, W011 and W008. Other repos get VGraph only through its releases.
- **Why:** Until then, planners in other repos keep getting wrong graphs.
- **How:** The release notes are drafted in `Project_VGraph\scratch\release_notes_VGraph_DRAFT.md`; Sean makes the release on GitHub.
- **Then:** Claude tells BoundedAStar.
- **Next by:** BoundedAStar
- **Next:** Repair B001, run the check, and report it to VGraph (asked in REQ_VGraph_W016).
- **Sean's part:** Light: merge W011 and W008, then make the release when Claude asks.
- **Duration:** Claude 10 min, Sean 5 min
- **Can start:** when BoundedAStar reports that the check passed
- **As of:** 2026-12-23 03:19
- **ID:** W015

### #3 The tests check visibility values, and leave tracked files alone
*The suite's last logged run has no failures, but the visibility tests check types and sizes, with "check manually" where the values belong. Running it also rewrites tracked files. First part done: 11 cases with known answers (W001 to W003).*
- **Status:** Now
- **Goal:** G1
- **What:** Add known answers to the tests of the core functions. Write pictures, data and the log somewhere git ignores. Decide whether the suite should also run `Functions/Demos/`, which it skips now.
- **Why:** The faults of W001 to W003 were all there while every test passed; and each run leaves changed files that hide real changes.
- **How:** Small hand-checked maps first; then one output folder for all test files. The list of rewritten files is in CLAUDE.md, Gotchas.
- **Then:** Sean reviews; later fixes rely on the suite.
- **Next by:** Claude
- **Next:** List the values each core test should check.
- **Sean's part:** Light: confirm the hand-checked answers.
- **Duration:** Claude 2 h, Sean 15 min
- **Can start:** now
- **As of:** 2026-12-23 01:04
- **ID:** W004

### #4 The add/remove demo runs to the end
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

### #5 The README matches the code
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

### #6 The points-in-obstacles check does what its header says
*Two faults in `fcn_VGraph_polytopePointsInPolytopes`, confirmed by failing tests, then fixed. The full suite (218 cases) and the main demo pass. The merge is left.*
- **Status:** Waiting
- **Waits on:** Sean's merge of `claude/2026-12-23-points-in-polytopes`.
- **Goal:** G1
- **What:** (1) With `flagEdgeCheck` = 0, points on an edge counted as inside; the header says they are outside. (2) With `flagThrowError` = 1 and no point inside, two outputs were never set.
- **Why:** A planner could reject a start point that only touches an obstacle, or stop with an error on a valid map.
- **How:** Pull request on GitHub; Claude's message has the text to paste. Guard: BUG cases 90001 to 90003 in its test script.
- **Then:** Claude starts a new branch from `main` for W005.
- **Next by:** Sean
- **Next:** Review the pull request and merge it.
- **Sean's part:** Light: review and merge.
- **Duration:** Sean 5 min
- **Can start:** now
- **As of:** 2026-12-23 03:19
- **ID:** W008

### #7 BoundedAStar knows that its older points-in-obstacles copy has the same faults
*The request is in BoundedAStar's mailbox as REQ_VGraph_W016. It also asks for the result of the joint check that the release waits for.*
- **Status:** Waiting
- **Waits on:** BoundedAStar's receipt.
- **Goal:** G1
- **What:** BoundedAStar weighs the two faults of W008 for its own copy, which its setup function calls, and reports the joint check.
- **Why:** The release (W015) waits for that check.
- **How:** The request gives the evidence and the VGraph commit to test with.
- **Then:** Claude reads the receipt; if the check passed, Claude asks Sean for the release.
- **Next by:** BoundedAStar
- **Next:** Answer the request.
- **Sean's part:** Unattended: none.
- **Duration:** Claude 5 min
- **Can start:** when the receipt arrives
- **As of:** 2026-12-23 03:19
- **ID:** W016

## Waiting on the user
*Only what is still undecided or untested; answered items come off as soon as they are read. A BUG answer closes the test and the fix becomes a card.*
### Questions
*Self-contained: files, items, options (recommended first), what each leads to.*
- **Q001:** What units do the maps in the VGraph repo use? Plots say km in three functions and m in four others and the main demo. (A) Any consistent unit: Claude documents that and takes the units off the plot labels. (B) Meters: all labels become m. (C) Kilometers: all labels become km.
- **Q003:** Which other repos call the VGraph functions? This decides which callers Claude checks before a function's inputs or outputs change. (A) Only BoundedAStar. (B) BoundedAStar and others: Sean names them. (C) Not sure: inputs and outputs stay as they are.
- **Q004:** What should happen to three files in the VGraph repo that look left over from the Laps library: `Documents/LapsLibrary.pptx` and two `BreakDataIntoLaps` zip files in `Releases/`? (A) Remove all three from the repo; git history keeps them. (B) Keep the presentation, remove the zip files. (C) Keep all three.
- **Q005:** May the VGraph repo drop its two deprecated functions, `fcn_BoundedAStar_calculatePointsOnLines` and `fcn_BoundedAStar_findEdgeWeights`, with their two test scripts (all in `Functions/DEPRECATED`)? Nothing active in VGraph calls them. (A) Yes, once BoundedAStar confirms it does not use VGraph's copies. (B) Yes, now. (C) No, keep them. *(Note 2026-12-23: BoundedAStar reports that it calls neither and holds no copy, so A's condition is met; other repos were not checked.)*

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
- 2026-12-23 W014 BoundedAStar answered REQ_VGraph_W014: it does not call `fcn_VGraph_removeObstacle`, so the renumbered IDs change nothing there.
- 2026-12-23 W009 BoundedAStar answered REQ_VGraph_W009: only its bounded A-star planner is affected, by W001, and no file relies on an old result as far as it could tell by reading. No objection to a release. It did not test VGraph's fixed code. Checked here afterwards: on 200 random maps, the crossings between start and finish (`D`, `num_int`) are right.
- 2026-12-23 W010 The three graph fixes are on `main`: Sean merged `claude/2026-12-23-kit-add` at 02:42 (7fec274). Checked: `main` and the branch hold the same files. Before the merge, the full suite (213 cases) and the main demo passed.
- 2026-12-23 W013 Read REQ_BoundedAStar_W007 (answers only, no action): its bearing on Q005 and W008 is noted there.
- 2026-12-23 W012 Answered REQ_AStar_W001, a read-only search for four helper functions; the answer is in the receipt. No code changed.
- 2026-12-23 W003 Fixed: `fcn_VGraph_removeObstacle` chose points by x and by y separately. Confirmed first: with two rectangles sharing x values, removing the first left 7 points where 6 belong, and removing the second left the wrong 6. Guard: BUG cases 90001 to 90004 in its test script.
- 2026-12-23 W002 Fixed: `fcn_VGraph_addObstacle` gave a different graph than computing it from scratch. Confirmed first: on a 14-point map, 34 of 182 entries wrong off the diagonal and 9 of 14 on it. Cause: two point orders, one direction never checked, and self edges rechecked. Guard: BUG cases 90001 to 90004 in its test script.
- 2026-12-23 W001 Fixed: in convex mode, start and finish blocked each other on a clear map (`fcn_VGraph_clearAndBlockedPoints`). Confirmed first; with the older finish code 1 the fault did not appear. Guard: BUG cases 90001 to 90003 in its test script.
- 2026-12-23 W007 Answered REQ_BoundedAStar_W005, a read-only check of where shared functions belong; the answer is in the receipt. No code changed.
- 2026-12-23 Project set up from Claude_BrennanStarterKit (core, matlab).

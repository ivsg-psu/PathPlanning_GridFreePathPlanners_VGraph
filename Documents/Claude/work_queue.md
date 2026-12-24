# Work queue: VGraph   (updated 2026-12-24)
Next IDs: Q030 · S001 · W025 · D015 · T002 · B001 · L002 · R001
<!-- Kit v0.9. The kit's startup hook shows Claude this file from the top down to the Item notes, Finished or Done section, each line cut at about 260 characters: keep the important parts near the top, and every card shown (the start-up text ends with "cut for length" when it is not; long sections go below Item notes). The priorities are cards: skill session-handoff and its cards.md (template, fields, rules; Kit W084). Claude updates the ID ledger in the same edit that assigns an ID. -->

## Goals
*Two to five goals: what will be true, for whom, and what shows it is reached. Every card names one. Claude drafts them marked (draft); the user confirms.*
- **G1 Every function that makes or updates a visibility graph gives the right answer for path planners.** Done when: tests with known answers pass, and adding or removing an obstacle gives the same graph as computing it from scratch.
- **G2 A new user can install the repo, run its demos and follow the README without meeting an error.** Done when: the main demo and its menu run cleanly from a fresh clone, and the README matches the code.

## Names
*Names a cold reader (who knows the user's projects but not this session) would not know.*
- **visibility graph (vGraph)**: a square table with a 1 where one map point can see another in a straight line.
- **points table (pointsWithData)**: the 5-column list of all map points; start and finish are its last two rows.
- **begin/end code**: column 5 of the points table: 1 for first vertex or start, 2 for last vertex or finish, 0 otherwise.
- **convex mode / concave mode**: how the visibility check treats two points on the same obstacle; convex is the default.
- **BoundedAStar**: the path-planning repo this code was taken out of.
- **RepoCensus**: the repo that keeps track of what the IVSG repos hold.

## Priorities
*As of: 2026-12-24 02:50*
*One card per open W- or T-item, ranked in the user's order (#1 first). Status is Now, Waiting, Paused, Blocked or Someday; Next by is the user's first name, Claude, or a repo. Fields and rules: skill session-handoff, cards.md.*
*The order below is Claude's proposal.*

### #1 Adding or removing an obstacle keeps the edges across a notch
*Confirmed by a run on a U shape: with a graph made in concave mode, adding an obstacle loses the 3 lines across the notch, and removing one that blocked them does not bring them back. No wrong edge appears. In convex mode both functions are right.*
- **Status:** Now
- **Goal:** G1
- **What:** `fcn_VGraph_addObstacle` and `fcn_VGraph_removeObstacle` always use convex mode. They need to know the mode of the graph they update. `fcn_VGraph_selfBlockedPoints` also assumes convex obstacles (its own TO-DO).
- **Why:** Routes stay safe but can be longer than needed, and the graph differs from one computed from scratch.
- **How:** A new optional input `isConcave`. `figNum` is the last input today, so where the new one goes decides whether callers must change. Failing tests first, on the maps of `claudeRun_concaveAddRemove`.
- **Then:** Tests, merge, release.
- **Next by:** Claude
- **Next:** Ask Sean where the new input goes.
- **Sean's part:** Light: one decision.
- **Duration:** Claude 30 min, Sean 2 min
- **Can start:** now
- **As of:** 2026-12-24 02:50
- **ID:** W021

### #2 Updating the graph is worth it: faster than starting over
*The headers of the add and remove functions name a quick box check, but it is commented out in both. They check lines one pair at a time.*
- **Status:** Someday
- **Goal:** G1
- **What:** Measure both against computing the graph from scratch; then check all lines of a point in one call, and skip lines that cannot touch the obstacle. Correct the headers.
- **Why:** An update that is slower than starting over has no use. The speed has not been measured.
- **How:** Together with W021, since both change the same lines.
- **Then:** Tests that the graphs stay the same.
- **Next by:** Claude
- **Next:** Measure on maps of 10, 50 and 200 obstacles.
- **Sean's part:** Unattended: none beyond the merge.
- **Duration:** Claude 45 min
- **Can start:** with W021
- **As of:** 2026-12-24 02:50
- **ID:** W022

### #3 The two unfinished functions are finished
*Sean keeps both (D012). `fcn_VGraph_findEdgeWeights` is "half done" by its own TO-DO; `fcn_VGraph_convertPolytopetoDedupedPoints` plots nothing yet.*
- **Status:** Someday
- **Goal:** G1
- **What:** Decide what each should give, then finish and test it.
- **Why:** No test checks their results, and they need the Mapping Toolbox.
- **How:** The main demo's TO-DO asks the same question.
- **Then:** A demo for each, as for the other functions.
- **Next by:** Sean
- **Next:** Say what they are for, when a planner needs them.
- **Sean's part:** Heavy: says what the results should be.
- **Duration:** Claude 1 h, Sean 15 min
- **Can start:** when needed
- **As of:** 2026-12-24 02:50
- **ID:** W023

### #4 BoundedAStar knows of a call that turns concave mode on by mistake
*One of its scripts gives -1 to `fcn_VGraph_clearAndBlockedPoints` where `isConcave` goes. Sent as REQ_VGraph_W024.*
- **Status:** Waiting
- **Waits on:** BoundedAStar's receipt.
- **Goal:** G1
- **What:** BoundedAStar corrects the call, or declines.
- **Why:** The script runs in concave mode, and not in fast mode as meant.
- **How:** The request names the script and the line.
- **Then:** Claude reads the receipt and closes this card.
- **Next by:** BoundedAStar
- **Next:** Answer the request.
- **Sean's part:** Unattended: none.
- **Duration:** Claude 5 min
- **Can start:** when the receipt arrives
- **As of:** 2026-12-24 02:50
- **ID:** W024

## Waiting on the user
*Only what is still undecided or untested; answered items come off as soon as they are read. A BUG answer closes the test and the fix becomes a card.*
### Questions
*Self-contained: files, items, options (recommended first), what each leads to.*
- 

### Tests to run
*T-step ranges and the design file they are in.*
- 

## Bugs (open)
*Full B-items are kept here until closed (skill debugging).*
- 

## Rules learned (to place into the kit)
*`L### (<who>, YYYY-MM-DD HH:MM) "<their words>" → proposed layer: global / skill / project`*
- L001 (Sean, 2026-12-24 02:47) "please add a rule to leave no uncommitted changes in a branch if it's being merged." → proposed layer: skill `git-workflow` §2 and §3 step 3, for all repos; in force here now (CLAUDE.md, Git). Why: MRG5 was posted while four files from the old main demo were still uncommitted, and Sean had to ask what to do with them.

## Item notes
*Longer records of cards, by ID, when a card would grow too long.*

## Finished (newest first)
- 2026-12-24 W017 The demo menu, the README and the concave-mode fix are merged (ae69c5a) and released by Sean as VGraph_v2026_12_24. Checked: the tag is on that commit, which is `main`. Before the merge, 331 of 331 test cases and all nine demos passed in scratch copies.
- 2026-12-24 T001 Sean looked at all nine demos: "Sean just reviewed them all - they look very good!" (Q028)
- 2026-12-24 W019 In concave mode, `fcn_VGraph_clearAndBlockedPoints` blocks lines inside an obstacle (on the branch of W017). Confirmed first by a failing test. The whole-graph function now gets the check from there: on 40 random maps (1,646 points) no entry of the graph changed. No planner relies on the old result: BoundedAStar's calls it in convex mode only, and Greedy never calls it directly (read in both repos). Guard: BUG case 90004 in its test script.
- 2026-12-24 W020 Both unfinished functions stay (Q023 A). `fcn_VGraph_findEdgeWeights` no longer turns concave mode on by mistake. Finishing them is still in the TO-DO list of the main demo.
- 2026-12-24 The two old animations at the repo root are removed (Q021 A). `script_test_all_functions` works again with the newest DebugTools, which no longer has the text search it used. `dependencies.json` names each library's function prefix.
- 2026-12-23 W004 The core functions are checked against known answers (on the branch of W017): the whole graph on two squares and on a U shape in both modes, eight random maps against a second method, both kinds of cost, and the room beside an edge. All matched at the first run. Six functions broken on purpose were all caught. Guard: TEST cases from 20911 on. Tests also leave the repo clean.
- 2026-12-23 W018 RepoCensus answered REQ_VGraph_W018: BoundedAStar, Greedy, and TimeClean (test scripts only) call VGraph. 204 repos on this computer could not be checked. The list is in CLAUDE.md, Related repos.
- 2026-12-23 W006 The README matches the code (on the branch of W017): dependencies, install steps, plotVGraph's inputs, the rule for `isConcave`, links, units; `Data/README_DATA.md` filled in. `extractfield` is in the Mapping Toolbox folder of the installed MATLAB. The README names R2025b, the release tested, and no oldest release: that was not checked.
- 2026-12-23 W005 The old add/remove demo is removed (D007); two new demos show adding and removing (on the branch of W017).
- 2026-12-23 W016 BoundedAStar answered REQ_VGraph_W016: with the settings it uses, neither fault of W008 can appear in its own copy. It plans to call VGraph's function later. Its graph repair is on its `main`.
- 2026-12-23 W015 Sean released VGraph_v2026_12_23 (told in the chat, 03:51). The receipt in BoundedAStar's mailbox now names it.
- 2026-12-23 W008 Merged by Sean (6d4f278). `fcn_VGraph_polytopePointsInPolytopes`: edge points follow `flagEdgeCheck`, and all five outputs are set. Guard: BUG cases 90001 to 90003 in its test script.
- 2026-12-23 W011 Merged by Sean (6d4f278). After a removal, `fcn_VGraph_removeObstacle` renumbers the obstacle IDs. Guard: BUG cases 90005 to 90007 in its test script.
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

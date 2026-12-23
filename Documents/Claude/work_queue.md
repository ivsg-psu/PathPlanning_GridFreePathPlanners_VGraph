# Work queue: VGraph   (updated 2026-12-23)
Next IDs: Q024 · S001 · W021 · D012 · T002 · B001 · L001 · R001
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
*As of: 2026-12-23 05:11*
*One card per open W- or T-item, ranked in the user's order (#1 first). Status is Now, Waiting, Paused, Blocked or Someday; Next by is the user's first name, Claude, or a repo. Fields and rules: skill session-handoff, cards.md.*
*The order below is Claude's proposal.*

### #1 A new user meets a menu of demos, and a README that matches the code
*The move to the Templates layout v1.7, nine demos with explanation files, own input checks, tests that leave the repo clean. In scratch copies: 330 of 330 test cases, every demo, and an install from an empty folder pass. The branch also holds the value tests of W004.*
- **Status:** Waiting
- **Waits on:** 2026-12-24: Sean asked to hold merge requests until then (D011). Then Sean's merge of `claude/2026-12-23-demo-menu`.
- **Goal:** G2
- **What:** Decisions D006 to D009, in one pull request.
- **Why:** The old main demo changed tracked files at every run, and the README pointed to files that are not here.
- **How:** Claude posts one merge request on 2026-12-24, in place of MRG4.
- **Then:** Sean tries the demos (T001), then a release.
- **Next by:** Sean
- **Next:** Discard the four old demo outputs in GitHub Desktop, then review and merge.
- **Sean's part:** Light: review and merge.
- **Duration:** Sean 15 min
- **Can start:** 2026-12-24
- **As of:** 2026-12-23 04:50
- **ID:** W017

### #2 The demos are clear and pleasant to watch
*Claude checked the numbers and the pictures in hidden runs. How the demos feel on a screen has not been seen by anyone.*
- **Status:** Waiting
- **Waits on:** Sean's look at the menu.
- **Goal:** G2
- **What:** Judge pace, wording and looks of the menu and the nine demos.
- **Why:** Only a person can judge these.
- **How:** Steps under Tests to run, T001.
- **Then:** Claude changes what Sean names.
- **Next by:** Sean
- **Next:** Run `script_demo_VGraph` and choose Play all.
- **Sean's part:** Light: watch and comment.
- **Duration:** Sean 5 min
- **Can start:** now, on the branch or after the merge
- **As of:** 2026-12-23 04:50
- **ID:** T001

### #3 In concave mode, one point's view leaves out lines inside an obstacle
*Confirmed by a run: on a U-shaped obstacle, `fcn_VGraph_clearAndBlockedPoints` calls 8 lines inside the obstacle clear. The whole-graph function removes them, and is tested.*
- **Status:** Waiting
- **Waits on:** Sean's answer to Q022.
- **Goal:** G1
- **What:** The one-point function marks these lines as blocked too, or its header warns about them.
- **Why:** A planner that calls it directly in concave mode could plan through an obstacle. BoundedAStar calls it; whether in concave mode was not checked. Adding and removing obstacles are not affected: they always use convex mode.
- **How:** Plan: (1) a failing test on the U shape; (2) the middle-point check moves from the whole-graph function into the one-point function, which adds 1 to that line's row of `D`, as convex mode does for its own rule, so `num_int`, the clear and the blocked points agree; (3) the whole-graph function drops its copy of the check; its tests must give the same graphs; (4) BoundedAStar is asked first if a planner that goes through obstacles relies on these lines.
- **Then:** Claude carries out the answer.
- **Next by:** Sean
- **Next:** Answer Q022.
- **Sean's part:** Light: one decision.
- **Duration:** Claude 20 min, Sean 2 min
- **Can start:** now
- **As of:** 2026-12-23 05:11
- **ID:** W019

### #4 The two unfinished functions are finished or removed
*`fcn_VGraph_findEdgeWeights` and `fcn_VGraph_convertPolytopetoDedupedPoints` say themselves that they are not done. No repo RepoCensus could check calls either one; 204 repos could not be checked.*
- **Status:** Waiting
- **Waits on:** Sean's answer to Q023.
- **Goal:** G1
- **What:** The first passes -1 as `isConcave`, which turns concave mode on, probably by mistake; the second opens an empty figure. The main demo's TO-DO asks the same question.
- **Why:** They need the Mapping Toolbox, and no test checks their results.
- **How:** As answered. `script_test_fcn_VGraph_clearAndBlockedPointsGlobal` calls the second one and would change with a removal.
- **Then:** Claude carries out the answer.
- **Next by:** Sean
- **Next:** Answer Q023.
- **Sean's part:** Light: one decision.
- **Duration:** Claude 30 min, Sean 2 min
- **Can start:** now
- **As of:** 2026-12-23 05:11
- **ID:** W020

## Waiting on the user
*Only what is still undecided or untested; answered items come off as soon as they are read. A BUG answer closes the test and the fix becomes a card.*
### Questions
*Self-contained: files, items, options (recommended first), what each leads to.*
- **Q021:** Two animations at the root of the VGraph repo, `ThreePolytopesMECC.gif` and `dilationAnimation.gif`, are old test output; the tests now write them into the temporary folder, and no document uses them. What should happen to them? (A) Remove both from the repo; git history keeps them. (B) Keep them.
- **Q022:** In concave mode, `fcn_VGraph_clearAndBlockedPoints` (what one point can see) calls lines inside an obstacle clear; the function for the whole graph removes them. What should the one-point function do? (A) Block them too, after BoundedAStar confirms that no planner of its relies on them. (B) Stay as it is, with a warning in its header.
- **Q023:** What should happen to the two unfinished functions, `fcn_VGraph_findEdgeWeights` and `fcn_VGraph_convertPolytopetoDedupedPoints`? No repo that could be checked calls them. (A) Keep both; Claude corrects only the -1 that turns concave mode on by mistake. (B) Remove both; git history keeps them. (C) Finish them: Sean says what they should give.

### Tests to run
*T-step ranges and the design file they are in.*
- **T001** Look and feel of the demo menu. Run `script_demo_VGraph` from the repo root, and choose Play all (about 3 minutes). Judge: is the pace right, are the words clear, are the pictures easy to read? Name a demo by its number and a panel by its number.

## Bugs (open)
*Full B-items are kept here until closed (skill debugging).*
- 

## Rules learned (to place into the kit)
*`L### (<who>, YYYY-MM-DD HH:MM) "<their words>" → proposed layer: global / skill / project`*
- 

## Item notes
*Longer records of cards, by ID, when a card would grow too long.*

## Finished (newest first)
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

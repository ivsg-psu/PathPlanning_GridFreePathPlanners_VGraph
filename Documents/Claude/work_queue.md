# Work queue: VGraph   (updated 2026-12-24)
Next IDs: Q036 · S001 · W030 · D021 · T003 · B002 · L003 · R001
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
*As of: 2026-12-24 15:02*
*One card per open W- or T-item, ranked in the user's order (#1 first). Status is Now, Waiting, Paused, Blocked or Someday; Next by is the user's first name, Claude, or a repo. Fields and rules: skill session-handoff, cards.md.*
*The order below is Claude's proposal.*

### #1 Sean has seen demo 11 with its new panels
*First look done: solid lines only, and shared edges in demo 11 (D019). Both are built; the new panels have been checked by code and as still pictures only.*
- **Status:** Waiting
- **Waits on:** Sean's look, on this branch, before the merge.
- **Goal:** G2
- **What:** Judge panels 5 to 7 of demo 11, and whether the solid lines stay easy to tell apart in demos 1, 3 to 8, 10 and 12.
- **Why:** A fault found after the release would need another release (L002).
- **How:** In a new MATLAB session, run `script_demo_VGraph` from the repo root on branch `claude/2026-12-24-clean-before-merge`, then choose 11, and any of the others.
- **Then:** Claude fixes what Sean names, or closes this card.
- **Next by:** Sean
- **Next:** Play demo 11.
- **Sean's part:** Light: look and comment.
- **Duration:** Sean 5 min
- **Can start:** now
- **As of:** 2026-12-24 15:02
- **ID:** T002

### #2 The last fixes reach everyone
*One merge and one release, only when nothing else is pending (L002).*
- **Status:** Waiting
- **Waits on:** T002.
- **Goal:** G1
- **What:** Merge `claude/2026-12-24-clean-before-merge`, then make the release, named for its day (VGraph_v2026_12_24b if made on 2026-12-24).
- **Why:** The release VGraph_v2026_12_24 still has the faults that W021 and B001 fix.
- **How:** Claude posts the merge request (MRG6) and the release notes once T002 is closed. The notes are in `Documents/Documentation_VGraph_ReleaseNotes.md`.
- **Then:** Claude checks `main` and the tag, and closes this card.
- **Next by:** Sean
- **Next:** Merge and release, after T002.
- **Sean's part:** Light: review, merge and release.
- **Duration:** Sean 15 min
- **Can start:** after T002
- **As of:** 2026-12-24 14:13
- **ID:** W025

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
- L002 (Sean, 2026-12-24 14:02) "Generally, releases should be done when there's no known bugs and all demos and testing have passed." → proposed layer: skill `git-workflow` §3 step 8, for all repos; in force here now (CLAUDE.md, Git). Why: Claude asked for a release while two new demos had not been seen and a fresh install had not been tested.

## Item notes
*Longer records of cards, by ID, when a card would grow too long.*

## Finished (newest first)
- 2026-12-24 B001 Fixed: in convex mode, lines through an obstacle were clear if one end was the corner of an obstacle that touches it. Found by Claude while studying W028; it is in every release so far. **Cause:** the rule for lines inside an obstacle compares obstacle IDs, and the corner of a touching obstacle has another ID. On gap-free maps from MapGen, rounded corners also blocked shared sides, or one direction of a line. **Fix:** `fcn_VGraph_clearAndBlockedPoints` checks for lines inside in both modes, and leaves out crossings that come from rounding. A point inside an obstacle still sees its corners in convex mode, since BoundedAStar's planner relies on it (read there). On 63 maps with gaps, 0 of 287,216 graph entries changed. **Guard:** BUG case 90005 and TEST case 20921 (one point), BUG cases 90001 and 90002 (whole graph). Confirmed first by failing tests.
- 2026-12-24 W029 All demos draw solid lines only (D019): nine lines in nine demos changed.
- 2026-12-24 W028 The new function `fcn_VGraph_classifySharedEdges` finds the edges along sides that touching obstacles share, and takes out those that are not traversable, for the whole map or per pair of obstacles (D019, D020). Demo 11 shows it in panels 5 to 7. Not covered: obstacles that meet at a corner only. Guard: its test script, 15 cases.
- 2026-12-24 W027 A fresh install from an empty folder works (Q030 A): six libraries at their newest releases, then demo 1 played.
- 2026-12-24 W026 `fcn_VGraph_costCalculate` has two more costs, which add what is left to go to each move (Q031, D018), and demo 12 shows them. A greedy planner with the real route found the shortest path on all 200 random maps tried; with the straight line it took a longer one on 114, by up to 33 %. Also fixed: plotting a graph without any edge, and a wrong line in the help. Confirmed first by failing tests. Guard: TEST cases 20912 to 20914 and BUG case 90001 in its test script.
- 2026-12-24 W024 BoundedAStar confirmed the mistaken -1 and corrected it on a branch, as its own W018 (receipt read 13:59). By its test, the results of that script are the same either way. Its merge is BoundedAStar's work; nothing is left to do here.
- 2026-12-24 W023 Both functions are finished (on the branch of W025). `fcn_VGraph_findEdgeWeights`: a free line costs its length, a line through one obstacle (1 + cost) times its length. The meaning of `cost` was taken from MapGen and from both through planners of BoundedAStar, not decided anew. `fcn_VGraph_convertPolytopetoDedupedPoints` now plots; its result was right. No toolbox is needed any more. Demos 10 and 11 are new. Guard: TEST cases from 20911 on in both test scripts.
- 2026-12-24 W022 Measured: updating the graph was slower than starting over (40 obstacles: add 0.25 s, remove 1.2 s, starting over 0.07 s). Now add takes 0.01 s and remove 0.04 s; with 90 obstacles 0.02 s and 0.12 s against 0.68 s.
- 2026-12-24 W021 Adding, removing and self-blocked points take `isConcave` (on the branch of W025). Confirmed first by failing tests. Older calls, with `figNum` right after the required inputs, still work. On random maps with and without notches, the graphs equal those computed from scratch. Guard: BUG cases 90005 (add), 90008 (remove), 90001 (self-blocked).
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

# VGraph release notes

Newest first. The release in progress is written in the header of `script_demo_VGraph.m` until it is released.

## VGraph_v2026_12_23

Corrects wrong visibility graphs: between start and finish, and after an obstacle is added or removed. Everyone who plans paths with VGraph should update.

### Fixed
- **Start and finish on a clear map.** `fcn_VGraph_clearAndBlockedPoints` and `fcn_VGraph_clearAndBlockedPointsGlobal` reported start and finish as blocked from each other even with nothing between them (in convex mode, the default). The outputs `D` and `num_int` were wrong for that pair too.
- **Adding an obstacle.** `fcn_VGraph_addObstacle` now gives the same graph as computing it from scratch. Before, edges to the new obstacle were missing, and the points table was in a different order than the graph.
- **Removing an obstacle.** `fcn_VGraph_removeObstacle` now removes exactly that obstacle's points, also when obstacles line up or touch. The obstacle IDs are renumbered to match the list of polytopes.
- **Points on an obstacle's edge.** `fcn_VGraph_polytopePointsInPolytopes` now treats edge points as outside when `flagEdgeCheck` is 0, as its help says. With `flagThrowError` on and no point inside, all five outputs are now set.

### What may break
No function changed its name, inputs or list of outputs, but some results are different:
- **After `fcn_VGraph_addObstacle`**, the new obstacle's points come before start and finish in the points table. Start and finish are always the last two rows.
- **After `fcn_VGraph_removeObstacle`**, obstacle IDs above the removed one are 1 lower.
- **A point on an obstacle's edge or corner** is no longer "inside" unless `flagEdgeCheck` is 1.
- **BoundedAStar needs its own matching fix.** Older versions of it returned routes straight through obstacles; with this release they stop with an index error instead. Update BoundedAStar as well.

### Tested
All 14 test scripts and the main demo pass in MATLAB R2025b, with 17 new test cases that compare results with known answers.

## 2025_10_28 to 2025_11_21

These notes were in the header of `script_demo_VGraph.m` and are kept as written.

```
2025_10_28 by Sean Brennan, sbrennan@psu.edu
- created a the repo by removing visibility functions out of the
   % BoundedAStar repo

2025_11_07 by Sean Brennan, sbrennan@psu.edu
- fix bug with hardcoded expected vGraphs in
   script_test_fcn_VGraph_clearAndBlockedPointsGlobal
- added fast mode test cases for all scropts

2025_11_08 by Sean Brennan, sbrennan@psu.edu
- updated variable naming:
  % * fig_num to figNum
  % * vg+raph to vGraph
  % * all_+pts to pointsWithData
  % * sta+rt to startPointData or startXY, depending on usage
  % * fi+nish to finishPointData or finishXY, depending on usage
- fixed minor MATLAB warnings

2025_11_12 by Sean Brennan, sbrennan@psu.edu
- set up auto-loading of dependencies using new DebugTools features
- fixed minor "laps" issues in README
- fixed minor test script bugs so that all run through cleanly
(new release)

2025_11_13 by Sean Brennan, sbrennan@psu.edu
- updated script_test_all_functions
- updated header flags for clearing path, to do fast checking without
  % skipping
(new release)

2025_11_14 by Sean Brennan, sbrennan@psu.edu
- cleaned up formatting of this demo
- added fcn_VGraph_polytopePointsInPolytopes
  % * pulled from BoundedAStar library
  % * updated README.md
(in script_test_fcn_VGraph_polytopePointsInPolytopes)
- renamed script after moving from BoundedAStar repo
  % * from script_test_fcn_BoundedAStar_polytopePointsInPolytopes
  % * to script_test_fcn_VGraph_polytopePointsInPolytopes
- fixed header listing of script name - it was incorrect!
(new release)

2025_11_14 by Sean Brennan, sbrennan@psu.edu
- cleaned up formatting of this demo

2025_11_17 by Sean Brennan, sbrennan@psu.edu
- Updated formatting to Markdown on Rev history in all functions
- Cleaned up variable naming in all functions
  % fig+_num to figNum
  % vis+ibilityMatrix to vGraph
  % newVi+sibilityMatrix to newVGraph
  % all_+pts to pointsWithData
  % cos+tGraph to cGraph
  % vgra+ph to vGraph
  % visib+ilityGraph to vGraph
- Added fcn_VGraph_costCalculate function
- Updated README.md
(new release)

2025_11_18 by Sean Brennan, sbrennan@psu.edu
- Added fcn_VGraph_helperFillPolytopesFromPointData function
- Updated README.md
- In fcn_VGraph_costCalculate
  % * Updated dependencies list
(new release)

2025_11_20 by Sean Brennan, sbrennan@psu.edu
- In fcn_VGraph_plotVGraph
  % * Updated rescaling on plotting to use userdata rather than children
  % * Updated auto axes to use padding methods from MATLAB

2025_11_21 by Sean Brennan, sbrennan@psu.edu
- Cleaned up rev list in this script
- Cleaned up rev lists in all functions
- Fixed bug in test script
(new release)
```

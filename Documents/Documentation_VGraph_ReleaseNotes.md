# VGraph release notes

Newest first. The release in progress is written in the header of `script_demo_VGraph.m` until it is released.

## VGraph_v2026_12_26

Visibility graphs for maps whose obstacles move. Three functions come here from the BoundedAStar library, with five faults corrected. The functions for maps that stand still give the same results as before.

### What's new
- **Moving obstacles.** `fcn_VGraph_3dGraphGlobal` makes the visibility graph with time as the third dimension: which points can be reached from which, forward in time, below a speed limit, and not through an obstacle. Without a speed limit, the third dimension can be anything, such as height.
- **Adding points.** `fcn_VGraph_3dGraphAddPoints` adds points to such a graph without starting over.
- **The check behind both.** `fcn_VGraph_3dEdgesThroughObstacles` tells which straight lines go through an obstacle.
- **Demo 13** shows them: a box moves between a start and a finish.
- **When is it best to arrive?** Demo 13 also answers this with one search: every goal point, here one place at several times, is linked at a cost of 0 to one virtual point, and the search goes there. It works for any set of goals and any cost.
- **Outside code.** `TriangleRayIntersection`, by Jaroslaw Tuszynski, comes with these functions, in its own folder with its own BSD license.
- **Demos in small windows.** From the lab's template v1.10: a plot's title no longer touches the text above it, and color bars no longer shrink the plot.

### Fixed, compared with BoundedAStar's versions
- **Maps with small numbers.** The old functions missed surfaces when coordinates were small, for example a map in kilometers instead of meters. Lines through an obstacle were then in the graph. In a test, this began with a map 2 units wide.
- **Obstacles given by their walls only.** The old check called a line free when it was inside an obstacle and left it by outlasting it.
- **One added point.** Adding a single point stopped with an error.
- **No speed limit.** The help offered it, but it stopped with an error.
- **Obstacles left out.** Without the obstacles' corners (`timeSpacePolytopes`), the old functions gave an unsafe graph, with a warning or with none. That is now an error.

### Fixed in this library
- **Plotting an edge that is not in the graph.** `fcn_VGraph_plotVGraph` now leaves it out, and `fcn_VGraph_generateDilationRobustnessMatrix` names it in a clear error. Both stopped with an unclear one.
- **An animation of one point.** `fcn_VGraph_plotVGraph` can animate any selected point, not only the first.
- **Plots.** Five functions still wrote a unit of length on their plots, though a map may use any: the labels now name none. All plots draw solid lines, told apart by color and width. The pictures in the README are redrawn.
- **One entry less in `dependencies.json`.** PathClass is no longer listed: MapGenClass now asks for it itself.

### Moving from the BoundedAStar functions

| Old name | New name | Other inputs |
|---|---|---|
| `fcn_Visibility_3dGraphGlobal` | `fcn_VGraph_3dGraphGlobal` | `dt`, which was not used, is gone. The figure number is given as `FigNum=figNum` |
| `fcn_Visibility_3dGraphAddPoints` | `fcn_VGraph_3dGraphAddPoints` | the same first six inputs as the function above, then the new points and the old graph. `timeSpacePolytopes` is required. The figure number is given as `FigNum=figNum` |
| `fcn_Visibility_3dEdgesThroughObstacles` | `fcn_VGraph_3dEdgesThroughObstacles` | the same |

A call in the old order stops with an error; it does not give a wrong graph.

### How to update
Run `script_demo_VGraph` in the repo, or the main demo of the library you use: the installer fetches the newest release.

### What may break
- **A wrong `isConcave` is now an error.** Five functions take only 0, 1 or empty for it: `fcn_VGraph_clearAndBlockedPoints`, `fcn_VGraph_clearAndBlockedPointsGlobal`, `fcn_VGraph_addObstacle`, `fcn_VGraph_removeObstacle` and `fcn_VGraph_selfBlockedPoints`. Before, any other number turned concave mode on without a word. If you see this error, a figure number is probably one position too early, as in `fcn_VGraph_clearAndBlockedPoints(polytopes, start, finish, -1)`. Write `..., finish, [], -1)` instead. A figure number of 1 in that place still counts as `isConcave` = 1: the function cannot tell the two apart.
- Apart from this error, no result of a function already here changed. In a figure less than 720 pixels tall, a demo's plot is slightly shorter.
- **Corner numbers, from the MapGen library.** Its releases since MapGenClass_v2026_12_25 turn a clockwise list of corners around in all fields. If your code lists an obstacle clockwise and picks its corners by number, those numbers now mean other corners. List corners counter-clockwise.

### Good to know
- A line that only grazes an obstacle away from the points of the map, or that needs exactly the speed limit, can be in the graph or not, by rounding. Neither goes through an obstacle.
- An obstacle that turns or changes its shape has bent walls. Two triangles per wall are then only close to it, and so is the answer.

### Tested
All 21 test scripts (444 cases) and all thirteen demos pass in MATLAB R2025b, with the newest releases of the libraries, and an install from an empty folder works. The new functions give the same answers as the old ones on three reference maps and on 31 random maps, and agree with a second method that uses no triangles.

## VGraph_v2026_12_24b

Corrects wrong visibility graphs where obstacles touch, and after adding or removing obstacles with a notch. Path planners can now choose whether to pass between touching obstacles, and weigh going through an obstacle against going around it. Everyone whose maps have touching obstacles should update.

### What's new
- **Costs through obstacles.** `fcn_VGraph_findEdgeWeights` is finished. It gives each straight move its cost: its length in free space, and (1 + `cost`) times its length through one obstacle, from corner to corner.
- **Shared corners.** `fcn_VGraph_convertPolytopetoDedupedPoints` is finished. It lists each corner once, with the obstacles that share it, and can now plot them.
- **Costs that look ahead.** `fcn_VGraph_costCalculate` can now add what is left to go to each move: the straight line to the finish (`'movement plus distance from finish'`), or the shortest route (`'movement plus route to finish'`). With the second one, a greedy planner finds the shortest path.
- **Shared sides.** The new function `fcn_VGraph_classifySharedEdges` finds the edges that run between two touching obstacles, and takes out those that a path may not use: all of them, or those of the pairs you name.
- **Three more demos**, 10 to 12, show these functions. The demos draw no dotted or dashed lines any more.
- **No toolbox needed.** The functions no longer use the Mapping Toolbox.

### Fixed
- **Lines through touching obstacles.** In convex mode, the default, `fcn_VGraph_clearAndBlockedPoints` and `fcn_VGraph_clearAndBlockedPointsGlobal` called a line clear when it ran through an obstacle to the corner of another one that touches it. A planner could cut through the obstacle.
- **Gap-free maps from MapGen.** Their corners are rounded, so touching obstacles overlap by up to about 0.0000005 of the map. That could block the side between two obstacles by mistake, or let one corner see another but not the reverse.
- **Maps without any obstacle** can be given as `[]`; before, that stopped the visibility functions with an error.
- **Adding and removing on maps with a notch.** `fcn_VGraph_addObstacle` and `fcn_VGraph_removeObstacle` lost the lines across a notch if the graph was made in concave mode. Both have a new optional input, `isConcave`, before `figNum`.
- **Speed.** Both were slower than computing the graph from scratch. On a map of 40 obstacles, adding one now takes about 0.01 s, and removing one about 0.03 s; starting over takes about 0.1 s.
- **Corners seen across a notch.** `fcn_VGraph_selfBlockedPoints` has the same new input.
- **Removing the only obstacle** of a map works.
- **Plotting a graph without any edge** with `fcn_VGraph_costCalculate` no longer stops with an error.
- **Help text.** `'distance from finish'` is measured from the point a move leads to. The function always did so; its help said otherwise.

### What may break
- **Maps with touching obstacles** get other graphs: lines through an obstacle are gone, and sides that rounding had blocked are open. Paths on such maps can become longer. Maps with a gap between all obstacles give the same graphs as before.
- **`fcn_VGraph_findEdgeWeights` gives other numbers.** Before, `cGraph` held the smaller `cost` field of the two points' obstacles, and 0 where there was no edge. Now it holds the cost of the move, and `Inf` where there is none.
- Calls to the other functions work as before: a call with `figNum` right after the required inputs is still understood.

### Tested
All 18 test scripts (370 cases) and all twelve demos pass in MATLAB R2025b, with the newest releases of the libraries, and an install from an empty folder works. Adding and removing were compared with starting over on random maps, with and without notches.

## VGraph_v2026_12_24

A menu of nine demos, a corrected README, and a fix for obstacles with a notch: in concave mode, what one point can see no longer includes lines through an obstacle.

### What's new
- **Demo menu.** `script_demo_VGraph` installs the libraries, then opens a menu of nine demos: what one point sees, the whole graph, concave obstacles, the points table, adding and removing an obstacle, edge costs, room to grow, and points in obstacles. Each plays in a few panels, and has an explanation file in `Documents`.
- **Any one unit of length.** Maps may be in meters, kilometers or any other unit, and plots no longer name one.
- **Clear errors for wrong inputs.** Each function checks its inputs with MATLAB's own functions, and each error has its own ID, such as `VGraph:costCalculate:badVGraph`.
- **Dependencies in one file.** `dependencies.json` lists the libraries this repo needs.

### Fixed
- **Lines inside an obstacle, in concave mode.** `fcn_VGraph_clearAndBlockedPoints` called a line clear when it ran inside an obstacle from corner to corner. It is now blocked, as `fcn_VGraph_clearAndBlockedPointsGlobal` already did. That function gives the same graphs as before, and faster in concave mode.
- **Files changed by running.** The main demo and the test scripts no longer change pictures or data in the repo.
- **The full test suite** runs again with the newest DebugTools.
- **Unfinished function.** `fcn_VGraph_findEdgeWeights` made its graph in concave mode by mistake; it now uses convex mode, the default.

### What may break
- **Code that calls `fcn_VGraph_clearAndBlockedPoints` with `isConcave` on** gets fewer clear points when an obstacle has a notch. In the output `D`, and in the details `fcn_VGraph_clearAndBlockedPointsGlobal` returns, the whole row of such a line is 1 or more.
- **Code that looks for the text of an input error** finds other words.
- **Removed:** the two old functions in `Functions/DEPRECATED`, which had BoundedAStar names, and the old add/remove demo.

### Tested
All 17 test scripts (331 cases) and all nine demos pass in MATLAB R2025b. Graphs, costs and room beside an edge are now compared with answers worked out by hand.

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

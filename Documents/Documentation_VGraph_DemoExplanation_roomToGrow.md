# Demo: find how far obstacles can grow before an edge is blocked

*Script `DemoScripts/script_demo_VGraph_roomToGrow.m`; it uses `fcn_VGraph_generateDilationRobustnessMatrix`. Menu option 8 of `script_demo_VGraph`.*

## How to run it

After `script_demo_VGraph` has run once (it sets the path), type:
```
script_demo_VGraph_roomToGrow
```
To open it at a panel, for example panel 5:
```
demoStartPanel = 5; script_demo_VGraph_roomToGrow
```

## Panel by panel

| Panel | What it shows | What to notice |
|---|---|---|
| 1 of 6 | The goal: how close does a clear path pass to the obstacles? | |
| 2 of 6 | The setup: two obstacles, and the edge from start to finish through the gap | |
| 3 of 6 | The room to the left of the edge: 0.50 | Left and right are as seen looking from the start to the finish |
| 4 of 6 | The room to its right: 1.00 | The smaller side decides |
| 5 of 6 | The same for every edge | 15 edges have at least 0.50, 4 have less, and 8 run along a side and have none |
| 6 of 6 | The summary | This is an estimate: an edge that ends at a corner counts as having room, though that corner touches it |

## The idea

For each edge, the function estimates the distance, straight out to each side, to the nearest obstacle. An edge with little room is the first to be blocked if the obstacles turn out larger than the map says, so a planner can prefer edges with more.

The result is an N x N x 2 array: `(i,j,1)` is the room to the left when looking from point i to point j, and `(i,j,2)` the room to the right.

The first input is the points table without its last two rows, since the start and the finish are given on their own.

```
dilationRobustness = fcn_VGraph_generateDilationRobustnessMatrix(...
    pointsWithData(1:end-2,:), startPointData, finishPointData, vGraph, '2d', polytopes, (plottingOptions), (-1));
```

## The last panel

![The last panel of the demo: two obstacles and every edge, red where one side has no room, orange dashed where there is less room than in the gap, green otherwise](../Images/DemoExplanation_roomToGrow_lastPanel.png)

## Try this

- Put the start and the finish at y = -0.75, the middle of the gap: the edge then has 0.75 on both sides.

## Where it is tested

`Functions/script_test_fcn_VGraph_generateDilationRobustnessMatrix.m`

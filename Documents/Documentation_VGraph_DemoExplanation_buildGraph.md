# Demo: build the visibility graph of a map, point by point

*Script `DemoScripts/script_demo_VGraph_buildGraph.m`; it uses `fcn_VGraph_clearAndBlockedPointsGlobal`. Menu option 2 of `script_demo_VGraph`.*

## How to run it

After `script_demo_VGraph` has run once (it sets the path), type:
```
script_demo_VGraph_buildGraph
```
To open it at a panel, for example panel 3:
```
demoStartPanel = 3; script_demo_VGraph_buildGraph
```

## Panel by panel

| Panel | What it shows | What to notice |
|---|---|---|
| 1 of 6 | The goal: find every pair of points that can see each other | |
| 2 of 6 | The setup: 14 points, numbered | The 12 corners come first, then the start (13) and the finish (14) |
| 3 of 6 (14 steps) | Each point in turn looks at all the others | Blue lines are new; green ones were found before |
| 4 of 6 | The whole graph | 48 of the 91 pairs can see each other |
| 5 of 6 | The same graph as a table | Row i, column j is 1 when point j is visible from point i |
| 6 of 6 | The summary | The table is the same above and below its diagonal: if i sees j, then j sees i |

## The idea

The function repeats the check of demo 1 from every point. The result, `vGraph`, is a square table of 0 and 1. Any path made of its edges is free of obstacles, so a path planner only has to choose among them.

```
vGraph = fcn_VGraph_clearAndBlockedPointsGlobal(polytopes, pointsWithData, pointsWithData, (isConcave), (-1));
```

## The last panel

![The last panel of the demo: three obstacles with all 48 edges of the visibility graph in green](../Images/DemoExplanation_buildGraph_lastPanel.png)

## Try this

- Delete the line that makes `polytopes(3)`: 10 points are left, with 25 edges among 45 pairs.

## Where it is tested

`Functions/script_test_fcn_VGraph_clearAndBlockedPointsGlobal.m`

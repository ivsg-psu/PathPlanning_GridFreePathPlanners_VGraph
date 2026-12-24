# Demo: use concave mode for an obstacle with a notch

*Script `DemoScripts/script_demo_VGraph_concaveObstacle.m`; it shows the input `isConcave` of `fcn_VGraph_clearAndBlockedPointsGlobal`. Menu option 3 of `script_demo_VGraph`.*

## How to run it

After `script_demo_VGraph` has run once (it sets the path), type:
```
script_demo_VGraph_concaveObstacle
```
To open it at a panel, for example panel 4:
```
demoStartPanel = 4; script_demo_VGraph_concaveObstacle
```

## Panel by panel

| Panel | What it shows | What to notice |
|---|---|---|
| 1 of 6 | The goal: what the input `isConcave` changes | |
| 2 of 6 | The setup: one U-shaped obstacle | The start is in the notch, which is free space |
| 3 of 6 | Convex mode, the default | No line crosses the notch from corner to corner |
| 4 of 6 | Concave mode | It adds 3 free lines across the notch (blue) |
| 5 of 6 | 8 lines inside the obstacle (orange) | They cross no side either, but they are blocked |
| 6 of 6 | The summary | Convex mode can miss a free line, but never adds one through an obstacle |

## The idea

A line between two corners of one obstacle may run inside it without crossing any side. Convex mode avoids that by letting a corner see only its neighbors on the same obstacle. That is right for convex obstacles, and too strict for a notch. Concave mode allows every such line that crosses no side, unless its middle point is inside an obstacle.

`fcn_VGraph_clearAndBlockedPoints`, the function for a single point, does this check, so the graph function and it always agree. It marks a line inside an obstacle by a 1 or more in the line's whole row of the output `D`.

Any value of `isConcave` other than 0 or `[]` turns concave mode on.

```
isConcave = 1;
vGraph = fcn_VGraph_clearAndBlockedPointsGlobal(polytopes, pointsWithData, pointsWithData, (isConcave), (-1));
```

## The last panel

![The last panel of the demo: a U-shaped obstacle, the edges of convex mode in green, and three blue edges across the notch that concave mode adds](../Images/DemoExplanation_concaveObstacle_lastPanel.png)

## Try this

- Set `finishXY = [3 -2]`, below the obstacle: the start no longer sees it. The graph has 14 edges in convex mode and 17 in concave mode.

## Where it is tested

`Functions/script_test_fcn_VGraph_clearAndBlockedPointsGlobal.m` and `Functions/script_test_fcn_VGraph_clearAndBlockedPoints.m`

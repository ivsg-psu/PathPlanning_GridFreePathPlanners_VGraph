# Demo: see which points are visible from one point

*Script `DemoScripts/script_demo_VGraph_seeFromPoint.m`; it uses `fcn_VGraph_clearAndBlockedPoints`. Menu option 1 of `script_demo_VGraph`.*

## How to run it

After `script_demo_VGraph` has run once (it sets the path), type:
```
script_demo_VGraph_seeFromPoint
```
To open it at a panel, for example panel 3:
```
demoStartPanel = 3; script_demo_VGraph_seeFromPoint
```

## Panel by panel

| Panel | What it shows | What to notice |
|---|---|---|
| 1 of 5 | The goal: stand at the start and find which other points no obstacle hides | |
| 2 of 5 | The setup: 3 obstacles, and 13 points to look at | Every corner is a point to look at, and so is the finish |
| 3 of 5 (13 steps) | One line of sight at a time | A line is clear if it crosses no side of an obstacle |
| 4 of 5 | All 13 lines: 5 clear (green), 8 blocked (orange) | |
| 5 of 5 | The summary: the 5 clear lines | The finish is hidden, so a path must first go to a visible corner |

## The idea

For each target point, the function checks the line from the start against every side of every obstacle. A line that crosses a side is blocked. In the default (convex) mode, two corners of the same obstacle see each other only if they are neighbors.

```
pointsWithData = fcn_VGraph_polytopesGenerateAllPtsTable(polytopes, startXY, finishXY, -1);
[clear_pts, blocked_pts] = fcn_VGraph_clearAndBlockedPoints(polytopes, startPointData, targetPoints, (isConcave), (-1));
```

## The last panel

![The last panel of the demo: three obstacles, and green lines from the start to the five corners it can see](../Images/DemoExplanation_seeFromPoint_lastPanel.png)

## Try this

- Set `startXY = [4.3 1.5]`, between the obstacles: it sees 8 of 13 points, the finish among them.
- Set `startXY = [3 6]`: it sees 7 points, but not the finish.

## Where it is tested

`Functions/script_test_fcn_VGraph_clearAndBlockedPoints.m`

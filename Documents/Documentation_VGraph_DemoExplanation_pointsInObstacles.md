# Demo: check points inside, on and outside an obstacle

*Script `DemoScripts/script_demo_VGraph_pointsInObstacles.m`; it uses `fcn_VGraph_polytopePointsInPolytopes`. Menu option 9 of `script_demo_VGraph`.*

## How to run it

After `script_demo_VGraph` has run once (it sets the path), type:
```
script_demo_VGraph_pointsInObstacles
```
To open it at a panel, for example panel 3:
```
demoStartPanel = 3; script_demo_VGraph_pointsInObstacles
```

## Panel by panel

| Panel | What it shows | What to notice |
|---|---|---|
| 1 of 5 | The goal: check the start and the finish before planning | A path cannot start or end inside an obstacle |
| 2 of 5 | The setup: two obstacles and 5 points, A to E | B is on an edge, C on a corner |
| 3 of 5 | `flagEdgeCheck = 0` | B and C count as outside |
| 4 of 5 | `flagEdgeCheck = 1` | B and C count as inside |
| 5 of 5 | The summary: 2 points are inside without the edges, 4 with them | Only B and C depend on the flag |

## The idea

The function takes pairs of points, a start and a finish, and says for each whether it is inside an obstacle, and inside which one. Two flags change what it does:

- `flagEdgeCheck`: 1 counts a point on an edge or a corner as inside. Use it when a path must keep off the obstacles. Use 0 when a path may touch them, as it does at every corner of a visibility graph.
- `flagThrowError`: 1 stops with an error if any point is inside. The demo uses 0, so it can show the results.

```
[flagsAtLeastOnePointIsInPoly, startPolys, finishPolys, flagsStartIsInPoly, flagsFinishIsInPoly] = ...
    fcn_VGraph_polytopePointsInPolytopes(startXY, finishXY, polytopes, (flagThrowError), (flagEdgeCheck), (-1));
```

## The last panel

![The last panel of the demo: points A and D inside, B on an edge and C on a corner, and E outside](../Images/DemoExplanation_pointsInObstacles_lastPanel.png)

## Try this

- Move point E from `[5 -1]` to `[7 2]` in `testXY`: it is then inside the second obstacle with either flag.

## Where it is tested

`Functions/script_test_fcn_VGraph_polytopePointsInPolytopes.m`

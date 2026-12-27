# Demo: find what can be reached when an obstacle moves

*Script `DemoScripts/script_demo_VGraph_movingObstacle.m`; it uses `fcn_VGraph_3dGraphGlobal` and `fcn_VGraph_3dGraphAddPoints`. Menu option 13 of `script_demo_VGraph`.*

## How to run it

After `script_demo_VGraph` has run once (it sets the path), type:
```
script_demo_VGraph_movingObstacle
```
To open it at a panel, for example panel 4:
```
demoStartPanel = 4; script_demo_VGraph_movingObstacle
```

## Panel by panel

| Panel | What it shows | What to notice |
|---|---|---|
| 1 of 7 | The goal: a start, a finish, and a box between them | |
| 2 of 7 (11 steps) | The setup: the box moves to the right, from time 0 to time 10 | |
| 3 of 7 | The same with time as the third axis, upward | The moving box is a slanted solid that stands still |
| 4 of 7 | What the start can reach | Of 28 points, 7 are too far for the time there is, or not later. The box hides 11 more |
| 5 of 7 | The same for every point: the visibility graph | 224 edges, all upward in time |
| 6 of 7 | One more point, added to the finished graph | Only its own 11 edges are new |
| 7 of 7 | The summary | The graph is not symmetric |

## The idea

A trip has a place and a time. With time as a third axis, a trip at a steady speed is a straight line, and a moving obstacle is a solid that stands still. So one point can reach another if the straight line between them

- goes forward in time,
- is slower than the speed limit, and
- does not go through a solid.

```
vGraph = fcn_VGraph_3dGraphGlobal(verts, start, finish, allSurfels, speedLimit, timeSpacePolytopes);
newVGraph = fcn_VGraph_3dGraphAddPoints(verts, start, finish, allSurfels, speedLimit, timeSpacePolytopes, newPoint, vGraph);
```

| Input | What it is |
|---|---|
| `verts` | the corners of the obstacles, at each time that a path may use them: `[x y t]` |
| `allSurfels` | the walls of the solids, as triangles: `[x1 y1 t1 x2 y2 t2 x3 y3 t3]` |
| `timeSpacePolytopes` | the obstacles, with the field `vertices`: `[x y t corner]` |

**A graph for height.** With an empty speed limit (`[]`), the third axis can be anything, such as height. Then only the solids block a line, and the graph is symmetric.

## The last panel

![The last panel of the demo: a slanted blue solid with time upward; green lines join its corners, the start and the finishes, and orange lines join one added point](../Images/DemoExplanation_movingObstacle_lastPanel.png)

## Try this

- Let the box stand still: `movement = [0 0];`. The solid is then upright.
- Lower the speed limit: `speedLimit = 0.6;`. More points are too far for the time there is.

## Where it is tested

`Functions/script_test_fcn_VGraph_3dGraphGlobal.m`, `Functions/script_test_fcn_VGraph_3dGraphAddPoints.m` and `Functions/script_test_fcn_VGraph_3dEdgesThroughObstacles.m`

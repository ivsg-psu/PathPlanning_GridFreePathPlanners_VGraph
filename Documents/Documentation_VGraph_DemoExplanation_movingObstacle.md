# Demo: find what can be reached when an obstacle moves, and when to arrive

*Script `DemoScripts/script_demo_VGraph_movingObstacle.m`; it uses `fcn_VGraph_3dGraphGlobal` and `fcn_VGraph_3dGraphAddPoints`. Menu option 13 of `script_demo_VGraph`.*

## How to run it

After `script_demo_VGraph` has run once (it sets the path), type:
```
script_demo_VGraph_movingObstacle
```
To open it at a panel, for example at panel 8, where the best time to arrive begins:
```
demoStartPanel = 8; script_demo_VGraph_movingObstacle
```

## Panel by panel

| Panel | What it shows | What to notice |
|---|---|---|
| 1 of 13 | The goal: a start, a finish, and a box between them | |
| 2 of 13 (11 steps) | The setup: the box moves 4 m to the right, from 0 s to 10 s | The speed limit is 1.2 m/s, about that of a person walking |
| 3 of 13 | The same with time as the third axis, upward | The moving box is a slanted solid that stands still |
| 4 of 13 | What the start can reach | Of 28 points, 7 are too far for the time there is, or not later. The box hides 11 more |
| 5 of 13 | The same for every point: the visibility graph | 224 edges, all upward in time |
| 6 of 13 | One more point, added to the finished graph | Only its own 11 edges are new |
| 7 of 13 | The graph so far | The graph is not symmetric |
| 8 of 13 | The next question: when is it best to arrive? | The finish is one place at several times: a column of goal points |
| 9 of 13 | One virtual point, linked to every goal point at a cost of 0 | Every way to it passes a goal point |
| 10 of 13 | Cost = distance: the shortest trip | 5.00 m long. It lets the box pass, and arrives at 10 s |
| 11 of 13 | Cost = time: the earliest arrival | It goes around the box, 6.16 m long, and arrives at 6 s |
| 12 of 13 | Cost = both: each second counts as much as 0.3 m of way | Best is 8 s: not the first time, and not the last |
| 13 of 13 | The summary: the three trips | Same graph, same planner: each cost gives a different path |

This example is in meters and seconds. The functions use whatever units a map has, as long as they are the same everywhere.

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

## The virtual goal point: one search for the best time to arrive

The finish can be reached at several times, so the graph has several goal points. Which one is best depends on the cost. One way to find it is one search per goal point. A virtual point does it in one search:

1. Give each edge of the graph its cost: distance, time, or any mix.
2. Add one virtual point. Link every goal point to it, one way, at a cost of 0.
3. Search the cheapest way from the start to the virtual point.

Every way to the virtual point passes a goal point, and the last link adds nothing. So the cheapest way to the virtual point is the cheapest trip to any goal point, and the goal point it passes tells when to arrive.

```
linksWithVirtual = digraph([fromID; goalIDs], [toID; repmat(virtualID,numGoals,1)], [linkCosts; zeros(numGoals,1)], virtualID);
[tripIDs, tripCost] = shortestpath(linksWithVirtual, startID, virtualID);
arrivalID = tripIDs(end-1);
```

| Lowest cost to arrive at | 4 s | 6 s | 8 s | 10 s |
|---|---|---|---|---|
| distance | too early | 6.16 m | 5.36 m | **5.00 m** |
| time | too early | **6.00 s** | 8.00 s | 10.00 s |
| both: distance + 0.3 m/s x time | too early | 7.96 m | **7.76 m** | 8.00 m |

Meters and seconds cannot be added. The factor 0.3 m/s turns time into distance: it says that one second is worth 0.3 m of way.

The demo also does the separate searches, for the numbers above the goal points, and stops with an error if the two ways do not agree.

**It works for any set of goals,** not only for times: the nearest of several parking places, or the best of several chargers. If some goals are better than others, give their links a cost instead of 0.

**Two traps:**
- *Links of cost 0 can get lost.* In a matrix of costs, MATLAB's `digraph` reads 0 as "no link". Give the links as lists, as above.
- *The heuristic of A\*.* A\* uses a heuristic: a lower bound on the cost that remains, often the straight-line distance to the goal. The virtual point has no position on the map; in the demo it is drawn beside the finish only to be seen. So the heuristic must be computed to the nearest goal point, or set to 0. With 0, A\* is the same as Dijkstra's algorithm, which the demo uses.

## The last panel

![The last panel of the demo: a slanted blue solid with time upward; three trips, blue, purple and orange, go from the start to three of the four goal points, and on to a yellow star, the virtual point](../Images/DemoExplanation_movingObstacle_lastPanel.png)

## Try this

- Let the box stand still: `movement = [0 0];`. The solid is then upright, and all three costs pick 6 s.
- Lower the speed limit: `speedLimit = 0.6;`. No trip can then reach the finish by 10 s, and the demo says so.
- Make time dearer: `pricePerTime = 0.5;`. The third trip then arrives at 6 s. With `pricePerTime = 0.1;` it arrives at 10 s.

## Where it is tested

`Functions/script_test_fcn_VGraph_3dGraphGlobal.m` (the virtual goal point is TEST case 20006), `Functions/script_test_fcn_VGraph_3dGraphAddPoints.m` and `Functions/script_test_fcn_VGraph_3dEdgesThroughObstacles.m`

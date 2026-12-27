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
| 2 of 13 (11 steps) | The setup: the box moves to the right, from time 0 to time 10 | |
| 3 of 13 | The same with time as the third axis, upward | The moving box is a slanted solid that stands still |
| 4 of 13 | What the start can reach | Of 28 points, 7 are too far for the time there is, or not later. The box hides 11 more |
| 5 of 13 | The same for every point: the visibility graph | 224 edges, all upward in time |
| 6 of 13 | One more point, added to the finished graph | Only its own 11 edges are new |
| 7 of 13 | The graph so far | The graph is not symmetric |
| 8 of 13 | The next question: when is it best to arrive? | The finish is one place at several times: a column of goal points |
| 9 of 13 | One virtual point, linked to every goal point at a cost of 0 | Every way to it passes a goal point |
| 10 of 13 | Cost = distance: the shortest trip | 5.00 long. It lets the box pass, and arrives at time 10 |
| 11 of 13 | Cost = time: the earliest arrival | It goes around the box, 6.16 long, and arrives at time 6 |
| 12 of 13 | Cost = distance + 0.3 x time | Best is time 8: not the first time, and not the last |
| 13 of 13 | The summary: the three trips | One search for each cost |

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

| Lowest cost to arrive at time | 4 | 6 | 8 | 10 |
|---|---|---|---|---|
| distance | too early | 6.16 | 5.36 | **5.00** |
| time | too early | **6.00** | 8.00 | 10.00 |
| distance + 0.3 x time | too early | 7.96 | **7.76** | 8.00 |

The demo also does the separate searches, for the numbers beside the goal points, and stops with an error if the two ways do not agree.

**It works for any set of goals,** not only for times: the nearest of several parking places, or the best of several chargers. If some goals are better than others, give their links a cost instead of 0.

**Two traps:**
- *Links of cost 0 can get lost.* In a matrix of costs, MATLAB's `digraph` reads 0 as "no link". Give the links as lists, as above.
- *A\* needs care.* It guesses the cost that is left, often by the straight line to the goal. The virtual point has no place on the map; in the demo it is drawn beside the finish only to be seen. Guess the way to the nearest goal point, or use 0, which makes A\* the same as Dijkstra's algorithm.

## The last panel

![The last panel of the demo: a slanted blue solid with time upward; three trips, blue, purple and orange, go from the start to three of the four goal points, and on to a yellow star, the virtual point](../Images/DemoExplanation_movingObstacle_lastPanel.png)

## Try this

- Let the box stand still: `movement = [0 0];`. The solid is then upright, and all three costs pick time 6.
- Lower the speed limit: `speedLimit = 0.6;`. No trip can then reach the finish by time 10, and the demo says so.
- Make time dearer: `pricePerTime = 0.5;`. The third trip then arrives at time 6. With `pricePerTime = 0.1;` it arrives at time 10.

## Where it is tested

`Functions/script_test_fcn_VGraph_3dGraphGlobal.m` (the virtual goal point is TEST case 20006), `Functions/script_test_fcn_VGraph_3dGraphAddPoints.m` and `Functions/script_test_fcn_VGraph_3dEdgesThroughObstacles.m`

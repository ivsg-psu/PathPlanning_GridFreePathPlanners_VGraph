# Demo: remove an obstacle, and update the graph

*Script `DemoScripts/script_demo_VGraph_removeObstacle.m`; it uses `fcn_VGraph_removeObstacle`. Menu option 6 of `script_demo_VGraph`.*

## How to run it

After `script_demo_VGraph` has run once (it sets the path), type:
```
script_demo_VGraph_removeObstacle
```
To open it at a panel, for example panel 4:
```
demoStartPanel = 4; script_demo_VGraph_removeObstacle
```

## Panel by panel

| Panel | What it shows | What to notice |
|---|---|---|
| 1 of 6 | The goal: update the graph when an obstacle leaves, instead of starting over | |
| 2 of 6 | The map before: 3 obstacles and 44 edges | Obstacle 2 hides the finish from the start |
| 3 of 6 | Obstacle 2 goes | The 22 edges that end on its corners go too |
| 4 of 6 | The 5 edges that open | The edge from start to finish is one of them |
| 5 of 6 | The new numbers | The points are numbered again, 1 to 10, and the old obstacle 3 is now obstacle 2 |
| 6 of 6 | The updated graph: 27 edges | It is the same as the graph computed from scratch: 0 entries differ |

## The idea

Removing an obstacle takes its corners out of the graph, and may open edges that it blocked. Lines that were clear stay clear, so the function checks only blocked lines again, and of those only the ones that came near the removed obstacle.

Use the new points table and the new list of polytopes together: the obstacle IDs in one are places in the other.

If the graph was made in concave mode, for obstacles with a notch, say so here too: `isConcave` goes before the last input, `..., indexOfPolytopeForRemoval, (1), (-1))`.

```
[newVGraph, newPointsWithData, newStartPointData, newFinishPointData, newPolytopes] = ...
    fcn_VGraph_removeObstacle(vGraph, pointsWithData, startPointData, finishPointData, polytopes, indexOfPolytopeForRemoval, (-1));
```

## The last panel

![The last panel of the demo: the two obstacles that are left, and the 27 edges of the updated graph](../Images/DemoExplanation_removeObstacle_lastPanel.png)

## Try this

- Remove obstacle 1 or 3 instead of 2: 24 or 21 edges are left. Neither removal opens an edge, so the start still does not see the finish.

## Where it is tested

`Functions/script_test_fcn_VGraph_removeObstacle.m`

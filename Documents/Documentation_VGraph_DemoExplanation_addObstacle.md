# Demo: add an obstacle, and update the graph

*Script `DemoScripts/script_demo_VGraph_addObstacle.m`; it uses `fcn_VGraph_addObstacle`. Menu option 5 of `script_demo_VGraph`.*

## How to run it

After `script_demo_VGraph` has run once (it sets the path), type:
```
script_demo_VGraph_addObstacle
```
To open it at a panel, for example panel 4:
```
demoStartPanel = 4; script_demo_VGraph_addObstacle
```

## Panel by panel

| Panel | What it shows | What to notice |
|---|---|---|
| 1 of 6 | The goal: update the graph when an obstacle appears, instead of starting over | |
| 2 of 6 | The map before: 2 obstacles and 28 edges | The start sees the finish |
| 3 of 6 | The new obstacle lands in the middle | |
| 4 of 6 | The 4 old edges it blocks | The edge from start to finish is one of them |
| 5 of 6 | Its 4 corners, with 20 new edges | |
| 6 of 6 | The updated graph: 44 edges | It is the same as the graph computed from scratch: 0 entries differ |

## The idea

A new obstacle can only do two things to a graph: block some of the old edges, and bring new corners with edges of their own. The function checks only the old edges that come near the new obstacle, against that obstacle alone, and then the lines to and from its corners. That is faster than starting over, and more so on larger maps. It returns the new graph together with the new points table and the new list of polytopes.

The start and the finish stay the last two rows of the points table; the new corners go just before them.

If the graph was made in concave mode, for obstacles with a notch, say so here too: `isConcave` goes before the last input, `..., polytopeToAdd, (1), (-1))`.

```
[newVGraph, newPointsWithData, newStartPointData, newFinishPointData, newPolytopes] = ...
    fcn_VGraph_addObstacle(vGraph, pointsWithData, startPointData, finishPointData, polytopes, polytopeToAdd, (-1));
```

## The last panel

![The last panel of the demo: three obstacles, the added one in the middle, and the 44 edges of the updated graph](../Images/DemoExplanation_addObstacle_lastPanel.png)

## Try this

- Add 3 to every y value of `polytopeToAdd(1).vertices`: the new obstacle then blocks none of the 28 old edges, and the start still sees the finish.

## Where it is tested

`Functions/script_test_fcn_VGraph_addObstacle.m`

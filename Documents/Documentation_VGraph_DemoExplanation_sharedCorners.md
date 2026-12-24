# Demo: find the corners and sides that touching obstacles share

*Script `DemoScripts/script_demo_VGraph_sharedCorners.m`; it uses `fcn_VGraph_convertPolytopetoDedupedPoints` and `fcn_VGraph_classifySharedEdges`. Menu option 11 of `script_demo_VGraph`.*

## How to run it

After `script_demo_VGraph` has run once (it sets the path), type:
```
script_demo_VGraph_sharedCorners
```
To open it at a panel, for example panel 6:
```
demoStartPanel = 6; script_demo_VGraph_sharedCorners
```

## Panel by panel

| Panel | What it shows | What to notice |
|---|---|---|
| 1 of 7 | The goal: three obstacles that touch, and one on its own | |
| 2 of 7 | The 15 rows of the points table, each number written toward its own obstacle | Where obstacles touch, one place has two or three numbers |
| 3 of 7 (3 steps) | The places with more than one row, and their obstacles | The corner at (2, 2) belongs to obstacles 1, 2 and 3 |
| 4 of 7 | All corners | 15 rows are 11 places, and 3 of them are shared |
| 5 of 7 | The visibility graph, with its edges along the two shared sides in orange | There is no gap: a path along such an edge has no width |
| 6 of 7 (3 steps) | The shortest path when all shared sides can be used, when none can, and when only the one between obstacles 1 and 3 can | 6.07 long, then 7.37 twice: the side that helps is the one between 1 and 2 |
| 7 of 7 | The summary: the path between the obstacles, and the one around them | |

## Shared corners

The points table lists the corners obstacle by obstacle, so a corner that belongs to several obstacles has several rows. The function gives each place once, with the list of its obstacles in the field `polys`. Points whose x and y agree when rounded to 5 decimals count as one place. A start or a finish that is on no obstacle has the list -1.

```
uniquePoints = fcn_VGraph_convertPolytopetoDedupedPoints(pointsWithData, (-1));
numObstaclesAtPlace = cellfun(@length, {uniquePoints.polys});
```

## Shared sides

The visibility graph has an edge along a shared side, since the line enters neither obstacle. Whether a vehicle may use it depends on the map: two fields with a fence between them are not two walls built together. `fcn_VGraph_classifySharedEdges` finds these edges and takes out those that are not traversable:

| `isTraversable` | Which shared sides can be used |
|---|---|
| `0` (the default) | none |
| `1` | all |
| a matrix with one row and one column per obstacle | those between obstacles i and j where entry (i, j) is 1 |

```
[newVGraph, isSharedEdge] = fcn_VGraph_classifySharedEdges(vGraph, pointsWithData, polytopes, (isTraversable), (-1));
```

**What it does not do.** Obstacles that meet at a corner only share no side. A path can still pass from one side of that corner to the other, by way of the corner itself.

## The last panel

![The last panel of the demo: four obstacles, three of them touching; an orange path goes straight up between obstacles 1 and 2, and a blue path goes around obstacle 2](../Images/DemoExplanation_sharedCorners_lastPanel.png)

## Try this

- Change the first `2 2` of `polytopes(3).vertices` to `1.9 2`: obstacle 3 then no longer reaches the corner at (2, 2), which belongs to obstacles 1 and 2 only.

## Where it is tested

`Functions/script_test_fcn_VGraph_convertPolytopetoDedupedPoints.m` and `Functions/script_test_fcn_VGraph_classifySharedEdges.m`

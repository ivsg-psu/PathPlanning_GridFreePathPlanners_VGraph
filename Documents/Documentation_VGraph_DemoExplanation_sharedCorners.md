# Demo: find the corners that touching obstacles share

*Script `DemoScripts/script_demo_VGraph_sharedCorners.m`; it uses `fcn_VGraph_convertPolytopetoDedupedPoints`. Menu option 11 of `script_demo_VGraph`.*

## How to run it

After `script_demo_VGraph` has run once (it sets the path), type:
```
script_demo_VGraph_sharedCorners
```
To open it at a panel, for example panel 3:
```
demoStartPanel = 3; script_demo_VGraph_sharedCorners
```

## Panel by panel

| Panel | What it shows | What to notice |
|---|---|---|
| 1 of 4 | The goal: three obstacles that touch, and one on its own | |
| 2 of 4 | The 15 rows of the points table, each number written toward its own obstacle | Where obstacles touch, one place has two or three numbers |
| 3 of 4 (3 steps) | The places with more than one row, and their obstacles | The corner at (2, 2) belongs to obstacles 1, 2 and 3 |
| 4 of 4 | The summary: 15 rows are 11 places, and 3 of them are shared | No gap is left at a shared corner |

## The idea

The points table lists the corners obstacle by obstacle, so a corner that belongs to several obstacles has several rows. The function gives each place once, with the list of its obstacles in the field `polys`. Points whose x and y agree when rounded to 5 decimals count as one place. A start or a finish that is on no obstacle has the list -1.

A planner can use the list to decide whether a vehicle may pass where obstacles meet at a corner.

```
uniquePoints = fcn_VGraph_convertPolytopetoDedupedPoints(pointsWithData, (-1));
numObstaclesAtPlace = cellfun(@length, {uniquePoints.polys});
```

## The last panel

![The last panel of the demo: four obstacles, three of them touching, with the three shared corners in orange and the numbers of their obstacles](../Images/DemoExplanation_sharedCorners_lastPanel.png)

## Try this

- Change the first `2 2` of `polytopes(3).vertices` to `1.9 2`: obstacle 3 then no longer reaches the corner at (2, 2), which belongs to obstacles 1 and 2 only.

## Where it is tested

`Functions/script_test_fcn_VGraph_convertPolytopetoDedupedPoints.m`

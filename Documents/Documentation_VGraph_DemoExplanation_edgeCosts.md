# Demo: turn the graph into costs for a path planner

*Script `DemoScripts/script_demo_VGraph_edgeCosts.m`; it uses `fcn_VGraph_costCalculate`. Menu option 7 of `script_demo_VGraph`.*

## How to run it

After `script_demo_VGraph` has run once (it sets the path), type:
```
script_demo_VGraph_edgeCosts
```
To open it at a panel, for example panel 4:
```
demoStartPanel = 4; script_demo_VGraph_edgeCosts
```

## Panel by panel

| Panel | What it shows | What to notice |
|---|---|---|
| 1 of 6 | The goal: give each edge a cost, so a planner can compare paths | |
| 2 of 6 | The setup: a graph with 48 edges, 5 of them from the start (blue) | |
| 3 of 6 | `'movement distance'`: the length of each of the 5 edges | |
| 4 of 6 | `'distance from finish'`: how far the end of each edge still is from the finish | The smallest, 5.39, is at corner 12: a greedy planner would go there first |
| 5 of 6 | The shortest path, found from the movement distances | It is 9.72 long and goes by corner 2, not corner 12 |
| 6 of 6 | The summary | A-star uses both costs: the distance moved so far, plus the distance still to the finish |

## The idea

A visibility graph says which moves are possible, not which are good. The cost graph `cGraph` has the same size, with a cost for each edge and `Inf` where there is no edge. MATLAB's `digraph` reads 0 as "no edge", so the demo changes `Inf` to 0 before it calls `shortestpath`. The function has two more costs, which add what is left to go to each move: see demo 12.

```
costOfMoving = fcn_VGraph_costCalculate(vGraph, pointsWithData, ('movement distance'), (-1));
costToFinish = fcn_VGraph_costCalculate(vGraph, pointsWithData, ('distance from finish'), (-1));
```

## The last panel

![The last panel of the demo: the visibility graph in light green, and the shortest path from start to finish, by corner 2, in purple](../Images/DemoExplanation_edgeCosts_lastPanel.png)

## Try this

- Set `finishXY = [9 -2]`: the shortest path is then 10.12 long, by way of corner 9.

## Where it is tested

`Functions/script_test_fcn_VGraph_costCalculate.m`

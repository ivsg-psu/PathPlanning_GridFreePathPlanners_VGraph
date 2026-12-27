# Demo: judge each move by what is left to go

*Script `DemoScripts/script_demo_VGraph_lookAhead.m`; it uses `fcn_VGraph_costCalculate`. Menu option 12 of `script_demo_VGraph`.*

## How to run it

After `script_demo_VGraph` has run once (it sets the path), type:
```
script_demo_VGraph_lookAhead
```
To open it at a panel, for example panel 5:
```
demoStartPanel = 5; script_demo_VGraph_lookAhead
```

## Panel by panel

| Panel | What it shows | What to notice |
|---|---|---|
| 1 of 6 | The goal: a greedy planner always makes the move that looks cheapest | |
| 2 of 6 | The setup: two walls, and the three moves from the start | The second wall can be passed only at its ends |
| 3 of 6 | `'movement plus distance from finish'`: each move, plus the straight line that is left | Corner 4 looks best (9.63), but walls block its straight line |
| 4 of 6 | `'movement plus route to finish'`: each move, plus the shortest route that is left | Corner 1 is best (11.51); corner 4 really costs 14.12 |
| 5 of 6 (5 steps) | The greedy planner at work with each cost | |
| 6 of 6 | The summary: both paths | 14.12 long by the straight line, 11.51 by the real route |

## The idea

A greedy planner looks only at its next move, so the cost of a move must say something about the rest of the way.

| Cost of a move from i to j | What is left, from j to the finish | Good for |
|---|---|---|
| `'movement plus distance from finish'` | a straight line, even through obstacles | quick to compute, and a lower bound on the distance left: what A-star needs |
| `'movement plus route to finish'` | the shortest route along the graph | the answer itself: a greedy planner then finds the shortest path, as Dijkstra's algorithm does |

```
costByStraight = fcn_VGraph_costCalculate(vGraph, pointsWithData, ('movement plus distance from finish'), (-1));
costByRoute = fcn_VGraph_costCalculate(vGraph, pointsWithData, ('movement plus route to finish'), (-1));
```

The planner of this demo never goes back to a point. Without that rule, the straight line would send it back and forth between corners 3 and 4.

**How often does it matter?** On 200 random maps with 10 obstacles each, the straight line gave a longer path on 114. The extra length was mostly small (half of them under 1.4 %), but up to 33 %.

Demo 7 shows the two parts on their own: the move, and the straight line that is left.

## The last panel

![The last panel of the demo: two walls; an orange path goes over the first wall and back down below the second, and a shorter blue path goes below both](../Images/DemoExplanation_lookAhead_lastPanel.png)

## Try this

- Raise the second wall: `polytopes(2).vertices = [5 3; 6 3; 6 7; 5 7; 5 3];`. The straight line after corner 3 is then free, and both costs give the same path, 9.68 long.

## Where it is tested

`Functions/script_test_fcn_VGraph_costCalculate.m`

# Demo: decide between going through an obstacle and around it

*Script `DemoScripts/script_demo_VGraph_throughOrAround.m`; it uses `fcn_VGraph_findEdgeWeights`. Menu option 10 of `script_demo_VGraph`.*

## How to run it

After `script_demo_VGraph` has run once (it sets the path), type:
```
script_demo_VGraph_throughOrAround
```
To open it at a panel, for example panel 4:
```
demoStartPanel = 4; script_demo_VGraph_throughOrAround
```

## Panel by panel

| Panel | What it shows | What to notice |
|---|---|---|
| 1 of 5 | The goal: an obstacle can be soft, such as mud or tall grass | |
| 2 of 5 | The free lines | Each costs its own length; none enters the obstacle |
| 3 of 5 | The two lines through the obstacle, from corner to corner | With a cost of 0.5, the short one is 3 long and costs 4.50 |
| 4 of 5 (5 steps) | The cheapest path, for obstacle costs of 0, 0.5, 1, 1.5 and 2 | It goes through for the first three, then around |
| 5 of 5 | The summary: both paths | They cost the same when the obstacle's cost is 1.21 |

## The idea

Every obstacle made by the MapGen library has a field `cost`: the fraction by which moving inside it is harder than in free space. A cost of 0.5 means 1.5 times as hard. The function gives each move between two points of the map its cost:

| Move | Cost |
|---|---|
| in free space, or along the side of an obstacle | its length |
| through one obstacle, from corner to corner | (1 + cost) times its length |
| anything else | `Inf`: there is no such move |

If touching obstacles share both corners, the smaller cost counts. An obstacle with a notch works too: a line that leaves it through the notch is not a way through.

```
[cGraph, vGraph] = fcn_VGraph_findEdgeWeights(polytopes, pointsWithData, gapSize, (-1));
edgeWeights = cGraph;
edgeWeights(isinf(edgeWeights)) = 0; % digraph reads 0 as "no edge"
[pathIDs, pathLength] = shortestpath(digraph(edgeWeights), startID, finishID);
```

`fcn_VGraph_costCalculate` (demo 7) is the function to use when no obstacle may be entered.

## The last panel

![The last panel of the demo: a tall obstacle, an orange path straight through it, and a blue path around its top corner](../Images/DemoExplanation_throughOrAround_lastPanel.png)

## Try this

- Set `costsToTry = 0:0.1:2`: the path changes from through to around between 1.2 and 1.3.

## Where it is tested

`Functions/script_test_fcn_VGraph_findEdgeWeights.m`

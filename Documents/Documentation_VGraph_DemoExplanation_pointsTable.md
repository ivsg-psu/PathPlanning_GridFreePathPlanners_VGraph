# Demo: read the points table that every function uses

*Script `DemoScripts/script_demo_VGraph_pointsTable.m`; it uses `fcn_VGraph_polytopesGenerateAllPtsTable` and `fcn_VGraph_selfBlockedPoints`. Menu option 4 of `script_demo_VGraph`.*

## How to run it

After `script_demo_VGraph` has run once (it sets the path), type:
```
script_demo_VGraph_pointsTable
```
To open it at a panel, for example panel 4:
```
demoStartPanel = 4; script_demo_VGraph_pointsTable
```

## Panel by panel

| Panel | What it shows | What to notice |
|---|---|---|
| 1 of 6 | The goal: learn to read `pointsWithData` | |
| 2 of 6 | The corners of each obstacle, in order around it | One point per column on the screen; in the table itself, one per row |
| 3 of 6 | The start (point 10) and the finish (point 11) | They are the last two rows, with obstacle ID -1 |
| 4 of 6 | The begin/end code (circled) | 1 on an obstacle's first corner, 2 on its last |
| 5 of 6 | One use of the table | Corner 5 cannot see corners 7 and 8 of its own obstacle |
| 6 of 6 | The summary: 11 rows | The point ID is the row number; the obstacle ID is the obstacle's place in the list of polytopes |

## The idea

Every function in this library works on one list of points, not on the obstacles one by one. Its five columns are:

| Column | Meaning |
|---|---|
| 1, 2 | x and y, in any one unit of length |
| 3 | point ID: the row number |
| 4 | obstacle ID: which polytope the point is on, or -1 for the start and the finish |
| 5 | begin/end code: 1 for an obstacle's first corner or the start, 2 for its last corner or the finish, 0 otherwise |

```
pointsWithData = fcn_VGraph_polytopesGenerateAllPtsTable(polytopes, startXY, finishXY, -1);
```

## The last panel

![The last panel of the demo: two obstacles with numbered corners, and the points table below them, one column per point](../Images/DemoExplanation_pointsTable_lastPanel.png)

## Try this

- Set `testPointID = 6`: it cannot see corners 8 and 9.
- Set `testPointID = 1`, on the four-sided obstacle: it cannot see corner 3 only.

## Where it is tested

`Functions/script_test_fcn_VGraph_polytopesGenerateAllPtsTable.m` and `Functions/script_test_fcn_VGraph_selfBlockedPoints.m`

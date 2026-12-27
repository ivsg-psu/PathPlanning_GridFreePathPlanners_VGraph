# VGraph   (project code VGRPH)
<!-- Kit v0.9 (DRAFT), roles per KIT-D029. Made from Claude_BrennanStarterKit profiles: core, matlab on 2026-12-23. Fill in every <...>; delete sections that don't apply. Keep under ~100 lines: this file loads in every session in this repo. -->

**Owner: Sean Brennan (sbrennan@psu.edu)**   <!-- The repo owner (KIT-D029): reviews and merges into main (in branch mode Claude makes its own claude/ branches, KIT-D053; in owner-commits mode the owner makes them), approves exceptions, deletions and copies between repos. Skills say "the repo owner" and mean this person. -->

**Session marker:  VGraph**   <!-- One icon per project, from the list in the kit README; no two projects share one (KIT-D022). Every message starts with it, then the time. A second session on this project at the same time adds its role:  VGraph·UI. -->

**This file and `Documents/Claude/` are this project's rules and record.** Nothing else holds project rules (no copies in a Claude app project, no stray how-we-work files). If another document disagrees with this one, say so to the user.

## Never open   <!-- KIT-D042. Files and folders Claude must never read, search, copy or check, even when asked indirectly. Each line here ALSO gets deny rules in .claude/settings.json, so Claude Code enforces it: "Read(/<path>)", "Edit(/<path>)" and "Bash(*<distinctive part of the name>*)" (a single leading / means "from the repo root"; use /<folder>/** for a whole folder). Never "//C:/...": with the colon it matches nothing (sandbox test 2026-12-07). The Read rule stops Claude's file tools and cat; only the Bash rule stops Windows type and Get-Content; the rule in the global CLAUDE.md covers everything else (scripts, MATLAB, wildcard names). Delete this section only if the repo has no such files. -->
- (none: Sean Brennan, 2026-12-23)

## Git
- GitHub: ivsg-psu/PathPlanning_GridFreePathPlanners_VGraph
- **Git mode: branch mode**   <!-- "branch mode" (default: Claude commits and pushes only claude/… branches; the repo owner merges into main) or "owner commits" (opt-out: Claude never commits). The two modes differ in .claude/settings.json. To switch modes, the repo owner runs the kit's update_repo_kit.ps1 -GitMode branch (or owner): it changes this line and the settings together, keeping the repo's own rules. Details: skill git-workflow. -->
- **No uncommitted changes in a branch that is being merged** (Sean Brennan, L001). Right before posting a merge request, Claude runs `git status` and settles every file it lists: Claude's own changes are committed; for a change Claude did not make, Claude asks Sean first (a clickable question: commit it, or Sean discards it in GitHub Desktop). The request goes out only when `git status` lists nothing, and says so.
- **A release only when nothing is pending** (Sean Brennan, L002): Claude asks for a release only when every task that can be done is done, no bug is known, and all demos and tests have passed, with Sean's look at new demos included.
- File sizes: under 20 MB may be committed; over 20 MB goes to `LargeData/` (never committed) unless the repo owner approves an exception, recorded in `Documents/Claude/style_exceptions.md` (KIT-D030). (GitHub warns at 50 MB and refuses 100 MB.) `LargeData/` is backed up by the repo owner, by hand: no LargeData/ yet; Claude reminds them after major data changes and weekly.

## Purpose
MATLAB functions that compute the visibility graph of a 2D map of polytope obstacles: which points can see which others in a straight line. They also update the graph when an obstacle is added or removed, and turn it into a cost graph. Three functions, `fcn_VGraph_3d...`, do the same for obstacles that move, with time as the third dimension. It is a core input for grid-free path planners, such as BoundedAStar, which this code came out of on 2025-10-28. (from README.md, script_demo_VGraph.m:11-21)

## Start here
- State: `Documents/Claude/handoff.md`, `work_queue.md`, `decisions.md` (the kit's start-up hook, installed on each computer, shows Claude the top of the handoff and the open work at session start).
- Paths on this computer (where this repo is, Claude's work folder `Project_VGraph`, git, MATLAB version): `CLAUDE.local.md`, one per computer, not committed. If it is missing, ask the user and create it from the kit's template.
- Design and reference docs: `Documents/Documentation_VGraph_<topic>.md`.
- Using the Claude app instead of Claude Code: paste `Documents/Claude/claude_app_project_instructions.md` into the app project's instructions.

## Commands
Claude runs them in scratch copies, side by side: `claudeRun_parallel` with the parts of `claudeRun_suite2`, in `Project_VGraph\scratch\` (parts explained in its first lines; parts 1, 5, 7 and 8 go online).
- Demos: `script_demo_VGraph` from the repo root. It also downloads the dependencies into `Utilities/` and sets the path, so it comes first in a new MATLAB session; then it opens the demo menu. Before a release, test with the libraries of a fresh install, not with older copies: `dependencies.json` names no versions, so users get the newest. Under `matlab -batch` the menu needs its answers in `MATLABFLAG_VGRAPH_DEMO_MENU_RESPONSES`, such as `1|2|q`. (from script_demo_VGraph.m:189-224)
- Full test suite: after the demo, `script_test_all_functions` with the repo root as current folder, since it finds `Functions` through `pwd`. (from Functions/script_test_all_functions.m:47,149)
- One function: its own script, such as `script_test_fcn_VGraph_addObstacle`. (from README.md)

## Layout (IVSG template release: the line in the header of `script_demo_VGraph.m`)
- `Functions/TriangleRayIntersection/`: outside code with its own license, kept byte for byte; its source is in `README_SOURCE.md` there. Never edit it.
- `DemoScripts/`: the thirteen demos of the menu, one script each; each has `Documents/Documentation_VGraph_DemoExplanation_<topic>.md` and a last-panel picture in `Images/`. Rules: the Templates repo's `Documentation_Templates_DemoScripts.md`.
- `Documents/Documentation_VGraph_ReleaseNotes.md`: notes of past releases; the one in progress is in the header of `script_demo_VGraph.m`.

## Single sources ("one list in one place")
- Dependencies and their subfolders put on the path: `dependencies.json`. README.md explains the same list.
- The demos: `demoList` in `script_demo_VGraph.m`. README.md repeats it as a table.
- Coding of the 5-column points table: `fcn_VGraph_polytopesGenerateAllPtsTable`; several scripts still build the table by hand with an older coding (Glossary). (from its lines 261-298)

## Conventions for this repo
- Units: any one unit of length per map; plot labels name none (Sean Brennan, D008). Demo 13 is the exception: it mixes distance, time and speed, so it names m and s everywhere (D026).
- Input checks: MATLAB's own functions, each error with its own ID, `VGraph:<function>:<what>`; never `fcn_DebugTools_checkInputsToFunctions` (D008).
- Demos draw solid lines only, told apart by color and width, never dotted or dashed (Sean Brennan, D019).
- Tests write only into `tempdir`, and find data by name through the path (D008).
- Axes: UNCONFIRMED; x and y in a plane, with no compass direction stated. (from README.md)
- `vGraph(i,j)` is 1 when point j is visible from point i: rows are "from", columns are "to". (from Functions/fcn_VGraph_plotVGraph.m, README.md)
- Start and finish, when given, are the last two rows of the points table, with obstacle ID -1. (from Functions/fcn_VGraph_polytopesGenerateAllPtsTable.m:286-298)
- The last input is `figNum`; -1 turns off input checks and plots, and counts only when every optional input before it is given too. (from Functions/fcn_VGraph_findEdgeWeights.m:113-129) The three `fcn_VGraph_3d...` functions take it by name: `FigNum=-1` (D022).
- Error IDs cannot have a part that starts with a digit: those of the `fcn_VGraph_3d<Name>` functions are `VGraph:Visibility3d<Name>:<what>`.
- Input checks and debug mode are set by `MATLABFLAG_VGRAPH_FLAG_CHECK_INPUTS` and `MATLABFLAG_VGRAPH_FLAG_DO_DEBUG`. (from script_demo_VGraph.m:81-88)

## Related repos
- Change requests to any repo go to the shared folder `%USERPROFILE%\Desktop\Claude\Requests\<that repo>\`, never into that repo (skill `change-requests`, KIT-D052).   <!-- kit line: update_repo_kit.ps1 keeps it current -->
- Errata_MATLAB_Templates: the layout, the setup block, the demo menu and panels, copied and renamed. Read only (D006).
- Errata_Tutorials_DebugTools: installer, path setup, the test runner; no function here calls it. Not in `dependencies.json`: the installer brings it anyway, and the release check warns if it is listed.
- BoundedAStar: read only, and as one whole folder (L003). It keeps relay files under the old names of the 3D functions for one release. Obstacles over time are made by functions that move from there to Timespace.
- PathPlanning_MapTools_MapGenClassLibrary: makes and plots the polytopes; used by nearly every function and test.
- FieldDataCollection_VisualizingFieldData_PlotRoad: color maps. (from Functions/fcn_VGraph_costCalculate.m:285)
- PathPlanning_GeomTools_GeomClassLibrary: polytope orientation. (from Functions/fcn_VGraph_generateDilationRobustnessMatrix.m:1346)
- PathPlanning_PathTools_PathClassLibrary and VertexSkeleton: installed because MapGen needs them (its own `dependencies.json`, since MapGenClass_v2026_12_26); not listed here, as no code in this repo calls them. (from a search for `fcn_Path`)
- Which repos call this one (RepoCensus, 2026-12-23; `fcn_VGraph_` in front of each name; 204 repos on this computer could not be checked):
  - BoundedAStar: calculatePointsOnLines, clearAndBlockedPoints, clearAndBlockedPointsGlobal, generateDilationRobustnessMatrix, polytopesGenerateAllPtsTable, selfBlockedPoints.
  - Greedy: clearAndBlockedPointsGlobal, costCalculate, helperFillPolytopesFromPointData, polytopesGenerateAllPtsTable.
  - TimeClean, in test scripts only: generateDilationRobustnessMatrix.

## Glossary
- polytope: one obstacle; a struct with `vertices` (first row repeated at the end), `xv`, `yv` and others, filled in by MapGen. (from README.md)
- pointsWithData: the points table, one row per point: x, y, point ID, obstacle ID, begin/end code. (from README.md)
- begin/end code: 1 for an obstacle's first vertex or the start, 2 for its last vertex or the finish, 0 otherwise. Tables built by hand in some tests use 1 for both ends. (from Functions/fcn_VGraph_polytopesGenerateAllPtsTable.m)
- vGraph / cGraph: visibility graph / cost graph; in cGraph, `Inf` means no edge. (from Functions/fcn_VGraph_costCalculate.m:238)
- surfel: one triangle of an obstacle's surface in x, y and time; a row of 9 numbers. (from Functions/fcn_VGraph_3dEdgesThroughObstacles.m)
- timeSpacePolytopes: obstacles over time; a struct with `vertices`, one row per corner and time: x, y, t, corner number. Not the polytopes of MapGen. (same file)
- dilation robustness: for each edge, how far the obstacles could grow, to its left and right, before blocking it. (from README.md)

## Gotchas
Running (checked 2026-12-23: neither the demos nor the tests change a tracked file, but for the installer):
- The first install in a session overwrites `Installer/fcn_DebugTools_autoInstallRepos.m` with the newest copy, and deletes older library versions in `Utilities/`. (from Installer/fcn_DebugTools_autoInstallRepos.m:332,401)
- `TriangleRayIntersection` misses a triangle when a volume made of it and the edge is below 1e-5, so on maps with small numbers (B003). Call it through `fcn_INTERNAL_meetSurfels` of `fcn_VGraph_3dEdgesThroughObstacles` only.
- In the 3D graphs, an edge that needs exactly the speed limit, or grazes a surface away from the points, can flip with rounding. Compare graphs on the same numbers, or scale by a power of 2.
- The suite appends to `script_test_fcn_VGraph_all_stdout.txt`, which git ignores. (Functions/script_test_all_functions.m:47)
- MapGen (since MapGenClass_v2026_12_25) turns a clockwise list of corners around in all fields, so corner numbers change: list corners counter-clockwise in tests (B006).
- MapGen refuses a concave polytope unless its non-convex input is set: `fcn_MapGen_polytopesFillFieldsFromVertices(polytopes, 1)`.
- A line inside an obstacle crosses no side. `fcn_VGraph_clearAndBlockedPoints` marks it by adding 1 to its whole row of `D`; the whole-graph function relies on that.
- In convex mode, a point inside an obstacle sees its corners, on purpose: BoundedAStar's bounded planner lets a path start inside. (TEST case 20921 of `fcn_VGraph_clearAndBlockedPoints`)
- MapGen rounds the corners of gap-free maps, so touching obstacles overlap by up to about 5e-7 of the map. Compare places with a tolerance, and test with such a map (`haltonset`, [11 21]), not only with hand-made ones.

Reading the code:
- Known answers are in the BUG cases and in the TEST cases from 20911 on; most older cases check only types and sizes.
- `isConcave` must be 0, 1 or empty; anything else stops with an error, also when `figNum` is -1 (D028). In `fcn_VGraph_clearAndBlockedPoints` and its global version, a figure number of 1 without `isConcave` before it still counts as `isConcave` = 1: give both, `([]), (1)`.
- `fcn_VGraph_addObstacle`, `fcn_VGraph_removeObstacle` and `fcn_VGraph_selfBlockedPoints` take `(isConcave), (figNum)` or, in the older way to call, `(figNum)` alone: a single option is always `figNum`. Give `isConcave` = 1 if the graph was made with it.
- A point's obstacle ID is the index of its polytope; `fcn_VGraph_selfBlockedPoints` relies on it, and a removal renumbers the IDs (W011).
- `fcn_VGraph_addObstacle` gives an added obstacle's last vertex begin/end code 1, as its header says, where the table builder gives 2. No function here was found to depend on the difference.
- An obstacle's `cost` is the fraction by which moving inside is harder than in free space: a move through costs (1 + cost) times its length. (from fcn_MapGen_polytopesSetCosts, and both through planners of BoundedAStar)

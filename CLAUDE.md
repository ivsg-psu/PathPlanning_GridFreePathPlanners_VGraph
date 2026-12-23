# VGraph   (project code VGRPH)
<!-- Kit v0.9 (DRAFT), roles per KIT-D029. Made from Claude_BrennanStarterKit profiles: core, matlab on 2026-12-23. Fill in every <...>; delete sections that don't apply. Keep under ~100 lines: this file loads in every session in this repo. -->

**Owner: Sean Brennan (sbrennan@psu.edu)**   <!-- The repo owner (KIT-D029): reviews and merges into main (in branch mode Claude makes its own claude/ branches, KIT-D053; in owner-commits mode the owner makes them), approves exceptions, deletions and copies between repos. Skills say "the repo owner" and mean this person. -->

**Session marker: 👀 VGraph**   <!-- One icon per project, from the list in the kit README; no two projects share one (KIT-D022). Every message starts with it, then the time. A second session on this project at the same time adds its role: 👀 VGraph·UI. -->

**This file and `Documents/Claude/` are this project's rules and record.** Nothing else holds project rules (no copies in a Claude app project, no stray how-we-work files). If another document disagrees with this one, say so to the user.

## Never open   <!-- KIT-D042. Files and folders Claude must never read, search, copy or check, even when asked indirectly. Each line here ALSO gets deny rules in .claude/settings.json, so Claude Code enforces it: "Read(/<path>)", "Edit(/<path>)" and "Bash(*<distinctive part of the name>*)" (a single leading / means "from the repo root"; use /<folder>/** for a whole folder). Never "//C:/...": with the colon it matches nothing (sandbox test 2026-12-07). The Read rule stops Claude's file tools and cat; only the Bash rule stops Windows type and Get-Content; the rule in the global CLAUDE.md covers everything else (scripts, MATLAB, wildcard names). Delete this section only if the repo has no such files. -->
- (none: Sean Brennan, 2026-12-23)

## Git
- GitHub: ivsg-psu/PathPlanning_GridFreePathPlanners_VGraph
- **Git mode: branch mode**   <!-- "branch mode" (default: Claude commits and pushes only claude/… branches; the repo owner merges into main) or "owner commits" (opt-out: Claude never commits). The two modes differ in .claude/settings.json. To switch modes, the repo owner runs the kit's update_repo_kit.ps1 -GitMode branch (or owner): it changes this line and the settings together, keeping the repo's own rules. Details: skill git-workflow. -->
- File sizes: under 20 MB may be committed; over 20 MB goes to `LargeData/` (never committed) unless the repo owner approves an exception, recorded in `Documents/Claude/style_exceptions.md` (KIT-D030). (GitHub warns at 50 MB and refuses 100 MB.) `LargeData/` is backed up by the repo owner, by hand: no LargeData/ yet; Claude reminds them after major data changes and weekly.

## Purpose
MATLAB functions that compute the visibility graph of a 2D map of polytope obstacles: which points can see which others in a straight line. They also update the graph when an obstacle is added or removed, and turn it into a cost graph. It is a core input for grid-free path planners, such as BoundedAStar, which this code came out of on 2025-10-28. (from README.md, script_demo_VGraph.m:11-21)

## Start here
- State: `Documents/Claude/handoff.md`, `work_queue.md`, `decisions.md` (the kit's start-up hook, installed on each computer, shows Claude the top of the handoff and the open work at session start).
- Paths on this computer (where this repo is, Claude's work folder `Project_VGraph`, git, MATLAB version): `CLAUDE.local.md`, one per computer, not committed. If it is missing, ask the user and create it from the kit's template.
- Design and reference docs: `Documents/Documentation_VGraph_<topic>.md`.
- Using the Claude app instead of Claude Code: paste `Documents/Claude/claude_app_project_instructions.md` into the app project's instructions.

## Commands
All three change files in the repo: read Gotchas first. Claude runs them in a scratch copy: `claudeRun_suiteInstall`, then `claudeRun_suiteWorker(1)` to `(4)` side by side, in `Project_VGraph\scratch\` (first full pass 2026-12-23). The tests find `Data` and `Images` through `pwd`, so start them by name from the repo root, not by full path.
- Demo: `script_demo_VGraph` from the repo root. It also downloads the dependencies into `Utilities/` and sets the path, so it comes first in a new MATLAB session. (from script_demo_VGraph.m:109-173)
- Full test suite: after the demo, `script_test_all_functions` with the repo root as current folder, since it finds `Functions` through `pwd`. (from Functions/script_test_all_functions.m:47,149)
- One function: its own script, such as `script_test_fcn_VGraph_addObstacle`, also from the repo root. (from README.md; Functions/script_test_fcn_VGraph_addObstacle.m:59)

## Layout (only what differs from the profile's standard)
- `Functions/Demos/`: one extra demo, which the test suite does not run. (from Functions/script_test_all_functions.m:149)
- `Functions/DEPRECATED/`: two old BoundedAStar functions and their tests; not run by the suite. (from the file list)
- `Images/`: the README's figures; the demo and some tests write into it. (from script_demo_VGraph.m:986)
- `Releases/` and `Documents/LapsLibrary.pptx`: by their names, left over from the Laps library; not opened. Waiting on Sean (Q004). (from the file list)

## Single sources ("one list in one place")
- Dependencies and the subfolders put on the path: the `dependencyURLs` block. README.md repeats the list and lacks GeomClassLibrary. (from script_demo_VGraph.m:130-147)
- Coding of the 5-column points table: `fcn_VGraph_polytopesGenerateAllPtsTable`; several scripts still build the table by hand with an older coding (Glossary). (from its lines 261-298)

## Conventions for this repo
- Units: UNCONFIRMED, waiting on Sean (Q001). The code only does geometry, so any one unit works, but plots are labelled `[km]` in three functions (addObstacle, removeObstacle, clearAndBlockedPointsGlobal) and `[m]` in four others and the demo. (from Functions/fcn_VGraph_addObstacle.m:372, script_demo_VGraph.m:1239)
- Axes: UNCONFIRMED; x and y in a plane, with no compass direction stated. (from README.md)
- `vGraph(i,j)` is 1 when point j is visible from point i: rows are "from", columns are "to". (from Functions/fcn_VGraph_plotVGraph.m, README.md)
- Start and finish, when given, are the last two rows of the points table, with obstacle ID -1. (from Functions/fcn_VGraph_polytopesGenerateAllPtsTable.m:286-298)
- The last input is `figNum`; -1 turns off input checks and plots, and counts only when every optional input before it is given too. (from Functions/fcn_VGraph_findEdgeWeights.m:113-129)
- Input checks and debug mode are set by `MATLABFLAG_VGRAPH_FLAG_CHECK_INPUTS` and `MATLABFLAG_VGRAPH_FLAG_DO_DEBUG`. (from script_demo_VGraph.m:177-178)

## Related repos
- Change requests to any repo go to the shared folder `%USERPROFILE%\Desktop\Claude\Requests\<that repo>\`, never into that repo (skill `change-requests`, KIT-D052).   <!-- kit line: update_repo_kit.ps1 keeps it current -->
- None of these is approved in `CLAUDE.local.md` yet, so their code was not read.
- Errata_Tutorials_DebugTools: installer, path setup, input checks. (from Installer/fcn_DebugTools_autoInstallRepos.m)
- PathPlanning_MapTools_MapGenClassLibrary: makes and plots the polytopes; used by nearly every function and test. (from script_demo_VGraph.m:134)
- FieldDataCollection_VisualizingFieldData_PlotRoad: color maps. (from Functions/fcn_VGraph_costCalculate.m:285)
- PathPlanning_GeomTools_GeomClassLibrary: polytope orientation. (from Functions/fcn_VGraph_generateDilationRobustnessMatrix.m:1346)
- PathPlanning_PathTools_PathClassLibrary: installed, but no code in this repo calls it directly. (from script_demo_VGraph.m:138 and a search for `fcn_Path`)
- Which repos call this one: waiting on Sean (Q003).

## Glossary
- polytope: one obstacle; a struct with `vertices` (first row repeated at the end), `xv`, `yv` and others, filled in by MapGen. (from README.md)
- pointsWithData: the points table, one row per point: x, y, point ID, obstacle ID, begin/end code. (from README.md)
- begin/end code: 1 for an obstacle's first vertex or the start, 2 for its last vertex or the finish, 0 otherwise. Tables built by hand in the demo and tests use 1 for both ends. (from Functions/fcn_VGraph_polytopesGenerateAllPtsTable.m:269-271, script_demo_VGraph.m:1283)
- vGraph / cGraph: visibility graph / cost graph; in cGraph, `Inf` means no edge. (from Functions/fcn_VGraph_costCalculate.m:238)
- dilation robustness: for each edge, how far the obstacles could grow, to its left and right, before blocking it. (from README.md)

## Gotchas
Running changes tracked files (check `git status` afterwards):
- The demo rewrites `Images/fcn_VGraph_plotVGraph.gif` (script_demo_VGraph.m:421), the `.png` and `.fig` of costCalculate and helperFillPolytopesFromPointData (:986-989, :1040-1043), and, always, `Data/DATA_testing_fcn_VGraph_findEdgeWeights.mat` (:540, :585).
- The first install in a session overwrites `Installer/fcn_DebugTools_autoInstallRepos.m` with the newest copy, and deletes older library versions in `Utilities/`. (from Installer/fcn_DebugTools_autoInstallRepos.m:332,401)
- The suite appends to the tracked log `script_test_fcn_VGraph_all_stdout.txt` (Functions/script_test_all_functions.m:47). Its tests rewrite `ThreePolytopesMECC.gif` and `dilationAnimation.gif` in the current folder (Functions/script_test_fcn_VGraph_generateDilationRobustnessMatrix.m:86,209), two gifs in `Images/` (script_test_fcn_VGraph_clearAndBlockedPointsGlobal.m:233, script_test_fcn_VGraph_plotVGraph.m:287), and the findEdgeWeights `.mat` (script_test_fcn_VGraph_findEdgeWeights.m:85,134).

Reading the code (none of this has been run):
- A passing suite says little about the visibility values: outside the BUG cases (added 2026-12-23), the tests check types and sizes (W004).
- `isConcave`: any nonzero value turns concave mode on, not only 1 as the README says; `fcn_VGraph_findEdgeWeights` passes -1 there, probably meant as `figNum`. (from Functions/fcn_VGraph_clearAndBlockedPoints.m:566, fcn_VGraph_findEdgeWeights.m:199)
- `fcn_VGraph_addObstacle` and `fcn_VGraph_removeObstacle` always use convex mode, whatever mode the graph was made with. (from their calls to `fcn_VGraph_clearAndBlockedPoints`)
- A point's obstacle ID is the index of its polytope; `fcn_VGraph_selfBlockedPoints` and `fcn_VGraph_findEdgeWeights` rely on it, and a removal renumbers the IDs (W011).
- `fcn_VGraph_addObstacle` gives an added obstacle's last vertex begin/end code 1, as its header says, where the table builder gives 2. No function here was found to depend on the difference.
- `fcn_VGraph_findEdgeWeights` is unfinished, by its own TO-DO. (from its lines 105-107)

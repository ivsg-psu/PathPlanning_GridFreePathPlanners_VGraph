# Handoff — 2026-12-23
Was doing: W017 (Templates layout v1.7, demo menu, README) and W004 (known answers in the core tests), unattended, both on branch `claude/2026-12-23-demo-menu`, pushed. **Sean asked at 05:04 to hold merge requests until tomorrow (D011).**
Files touched (uncommitted): four files that are NOT Claude's, changed by the old main demo: `Data/DATA_testing_fcn_VGraph_findEdgeWeights.mat`, `Images/fcn_VGraph_costCalculate.fig` and `.png`, `Images/fcn_VGraph_plotVGraph.gif`. Sean discards them in GitHub Desktop; never stage or restore them.
Running now: nothing
Next step: on 2026-12-24, post one merge request for the whole branch, in place of MRG4 (branch, file count, link, one box). Nothing else can go on without Sean's answers.
Open questions: Q021 (two old animations at the repo root), Q022 (concave mode for one point), Q023 (the two unfinished functions); full text in work_queue.md.
Waiting on the user: Q021 to Q023, T001 (look at the demos), and from 2026-12-24 the merge. Then a release: move the entry in progress from the main demo's header into `Documents/Documentation_VGraph_ReleaseNotes.md`.
Gotchas found this session: tests run in scratch copies with `claudeRun_parallel({'claudeRun_suite2(1)', ...})` in `Project_VGraph\scratch\` (parts 1, 7, 8: demos through the menu; 2, 3, 4, 6: tests; 5: install from an empty folder). The demo scripts are generated from `Project_VGraph\scratch\demos\` by `claudeRun_makeDemos`; edit the sources there, or stop generating and edit the scripts.
Commit message ready: none
Context not carried over: none

# Handoff — 2026-12-23
Was doing: W017, the move to the Templates layout v1.7 (demo menu, nine demos with explanation files, own input checks, README, release notes), unattended after Sean's answers (D006 to D010). Finished on branch `claude/2026-12-23-demo-menu`; merge request MRG4 posted in the chat.
Files touched (uncommitted): four files that are NOT Claude's, changed by the old main demo: `Data/DATA_testing_fcn_VGraph_findEdgeWeights.mat`, `Images/fcn_VGraph_costCalculate.fig` and `.png`, `Images/fcn_VGraph_plotVGraph.gif`. Sean discards them in GitHub Desktop; never stage or restore them.
Running now: nothing
Next step: after Sean's merge, fetch and start a new branch from origin/main for W004 (values in the core tests), then W019.
Open questions: Q021 (two old animations at the repo root); full text in work_queue.md.
Waiting on the user: the merge of W017, T001 (look at the demos), Q021. Then a release: move the entry in progress from the main demo's header into `Documents/Documentation_VGraph_ReleaseNotes.md`. Waiting on RepoCensus: REQ_VGraph_W018.
Gotchas found this session: tests run in scratch copies with `claudeRun_parallel({'claudeRun_suite2(1)', ...})` in `Project_VGraph\scratch\` (parts 1, 7, 8: demos through the menu; 2, 3, 4, 6: tests; 5: install from an empty folder). The demo scripts are generated from `Project_VGraph\scratch\demos\` by `claudeRun_makeDemos`; edit the sources there, or stop generating and edit the scripts.
Commit message ready: none
Context not carried over: none

# Handoff — 2026-12-24
Was doing: cleared all cards unattended after Sean's answers (D012 to D014). Everything is on branch `claude/2026-12-23-demo-menu`, pushed. Merge request MRG5 and the notes for the release VGraph_v2026_12_24 are posted in the chat.
Files touched (uncommitted): four files that are NOT Claude's, changed by the old main demo: `Data/DATA_testing_fcn_VGraph_findEdgeWeights.mat`, `Images/fcn_VGraph_costCalculate.fig` and `.png`, `Images/fcn_VGraph_plotVGraph.gif`. Sean discards them in GitHub Desktop; never stage or restore them.
Running now: nothing
Next step: after Sean's merge and release, fetch, check that `main` holds the branch, and close W017.
Open questions: none.
Waiting on the user: the merge, then the release.
Gotchas found this session: tests run in scratch copies with `claudeRun_parallel({'claudeRun_suite2(2)', ...})` in `Project_VGraph\scratch\`: parts 2, 3, 4, 6 are the tests, 9 to 11 the demos through the menu, 12 the checks before a release; 1, 5, 7, 8 start the main demo, which goes online. The demo scripts are generated from `Project_VGraph\scratch\demos\` by `claudeRun_makeDemos`; edit the sources there, or stop generating and edit the scripts.
Commit message ready: none
Context not carried over: none

# Handoff — 2026-12-24
Was doing: W021 to W023, unattended (D015), all finished and pushed on branch `claude/2026-12-24-clean-before-merge`, together with Sean's merge rule (L001). **Sean holds the merge until the evening's work is done.**
Files touched (uncommitted): none
Running now: nothing
Next step: once Sean says so, the merge and the release VGraph_v2026_12_24b (W025); then check `main` and the tag, and close W025. Nothing else is open in this repo.
Open questions: none. D016 holds two choices Claude made on its default; Sean may change them before the merge.
Waiting on the user: the merge, then the release. Waiting on BoundedAStar: REQ_VGraph_W024 (information for them; nothing here depends on it).
Gotchas found this session: tests run in scratch copies with `claudeRun_parallel({'claudeRun_suite2(2)', ...})` in `Project_VGraph\scratch\`: parts 2, 3, 4, 6 are the tests, 9 to 11 the eleven demos through the menu, 12 the checks before a release; 1, 5, 7, 8 start the main demo, which goes online. The demo scripts are generated from `Project_VGraph\scratch\demos\` by `claudeRun_makeDemos`; edit the sources there, or stop generating and edit the scripts.
Commit message ready: none
Context not carried over: none

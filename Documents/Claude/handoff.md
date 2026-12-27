# Handoff — after the release VGraph_v2026_12_26 (written 2026-12-27 00:29 ET, just before the merge)
Was doing: nothing is under way; ready to shut down. The release brings the three 3D visibility functions from BoundedAStar, demo 13, an error for a wrong `isConcave`, and template v1.10.
Files touched (uncommitted): none
Running now: nothing
Next step: check once that the release exists (`gh release list --limit 3`: VGraph_v2026_12_26 is there and marked Latest). If not, the merge or the release did not happen: ask Sean, and correct the Done line in `Requests\BoundedAStar\RCPT_VGraph_for_BoundedAStar_W030.md`. New work starts with a new card and a new branch from `main`.
Open questions: none. D022, D023 and D026 hold choices Claude made on its default; Sean confirmed D022 (Q036 A).
Waiting on the user: nothing for this repo's code. Two chores: the review of `Project_VGraph\delete_ready.txt` (the test copies of 2026-12-27), and one kit update for the read rule of Q038.
Not checked: BoundedAStar's own tests with the new functions: it compares after installing the release. Whether Greedy, which calls `fcn_VGraph_clearAndBlockedPointsGlobal`, gives a wrong `isConcave`: it would now stop with an error that says what to do.
Gotchas found this session: tests run in scratch copies with `claudeRun_w031suite` in `Project_VGraph\scratch\`: the main demo, all tests, the thirteen demos through the menu, and the checks before a release, in about 5 minutes. It uses the libraries in this repo's `Utilities/` (since `suite2` was cleaned up on 2026-12-27); before a release, look for newer ones, since users get the newest. Other scripts there may still name the old copy `suite2\p5_223617`; without it their tests fail for want of MapGen, not for a fault in the code. `claudeRun_w031compare` compares the 3D functions with the old ones, `claudeRun_w031mutants` breaks them on purpose. Demo 13 is written by hand; the other twelve are generated from `Project_VGraph\scratch\demos\` by `claudeRun_makeDemos`, which would drop the 2026_12_27 history lines of demos 7 and 12.
Commit message ready: none
Context not carried over: none

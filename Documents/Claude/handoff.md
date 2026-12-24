# Handoff — 2026-12-24
Was doing: all cards are done and merged by Sean (ae69c5a). Then added Sean's rule L001 (no uncommitted changes in a branch that is being merged) to CLAUDE.md, on branch `claude/2026-12-24-clean-before-merge`. It also corrects the README and two demo explanations (no box test is used when an obstacle is added or removed). Merge request MRG6 is posted in the chat.
Files touched (uncommitted): none
Running now: nothing
Next step: W021 (adding and removing on concave maps): ask Sean where the new input goes. Sean released VGraph_v2026_12_24 (tag on ae69c5a). If this branch is merged by then, start a new one from origin/main.
Open questions: none.
Waiting on the user: the merge of MRG6. Waiting on BoundedAStar: REQ_VGraph_W024.
Gotchas found this session: tests run in scratch copies with `claudeRun_parallel({'claudeRun_suite2(2)', ...})` in `Project_VGraph\scratch\`: parts 2, 3, 4, 6 are the tests, 9 to 11 the demos through the menu, 12 the checks before a release; 1, 5, 7, 8 start the main demo, which goes online. The demo scripts are generated from `Project_VGraph\scratch\demos\` by `claudeRun_makeDemos`; edit the sources there, or stop generating and edit the scripts.
Commit message ready: none
Context not carried over: none

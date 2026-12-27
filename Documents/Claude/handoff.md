# Handoff — 2026-12-26 22:20 ET
Was doing: W031, the three 3D visibility functions from BoundedAStar (REQ_BoundedAStar_W030). They are in, corrected (B003 to B005), tested and documented; the repo also moved to template v1.10 (W033). All on branch `claude/2026-12-26-visibility-3d`, started by the Kit's session.
Files touched (uncommitted): none
Running now: nothing
Next step: Sean's answers to Q036 and Q037, and T003 (a look at demo 13). Then the merge request MRG8 (MRG6 is the last number on record; 7 is skipped in case it was used in a chat) and the release request for VGraph_v2026_12_26 (notes in `Documents/Documentation_VGraph_ReleaseNotes.md`). If this file is on `main`, the merge is done: check the tag with `git log --tags --oneline`, then add the Done line to `Requests\BoundedAStar\RCPT_VGraph_for_BoundedAStar_W030.md`.
Open questions: Q036, Q037, Q038 (Q038 does not hold up the release). D022 and D023 hold choices Claude made on its default.
Waiting on the user: Q036, Q037, Q038, T003, then the merge and the release.
Not checked: an install into an empty folder with the new setup block (Q037). BoundedAStar's own tests with the new functions: it compares after the release.
Gotchas found this session: tests run in scratch copies with `claudeRun_w031suite` in `Project_VGraph\scratch\`: all tests, the thirteen demos through the menu, and the checks before a release, in about 4 minutes. `claudeRun_w031compare` compares the 3D functions with the old ones, `claudeRun_w031mutants` breaks them on purpose. Demo 13 is written by hand; the other twelve are generated from `Project_VGraph\scratch\demos\` by `claudeRun_makeDemos`.
Commit message ready: none
Context not carried over: none

# Handoff — 2026-12-23
Was doing: testing and fixing W001, W002 and W003 (approved: D002). All three were real, are fixed, and have 11 new test cases (BUG sections of three test scripts). Branch `claude/2026-12-23-kit-add` (hashes: see git log).
Files touched (uncommitted): none after the fix commit.
Running now: nothing
Next step: when Q006 is answered, run the full suite in a scratch copy (W010), then the merge. Without an answer: W011 (obstacle IDs after a removal), then W008.
Open questions: Q001 (units), Q003 (which repos call this one), Q004 (Laps leftovers), Q005 (drop the two deprecated functions), Q006 (download the libraries to run the full suite); full text in work_queue.md.
Waiting on the user: Q001, Q003 to Q006, and the merge of this branch.
Gotchas found this session: the demo and the test suite rewrite tracked files (list in CLAUDE.md, Gotchas). The libraries are not installed here, so only the BUG cases run, with `MATLABFLAG_VGRAPH_FLAG_CHECK_INPUTS` and `MATLABFLAG_VGRAPH_FLAG_DO_DEBUG` set to 0. Scratch scripts: `claudeRun_vgraphBugCases` (the kept cases) and `claudeRun_vgraphMutants` (puts each fault back and checks that a test fails).
Commit message ready: none
Context not carried over: none

# Handoff — 2026-12-23
Was doing: the full test of the fixes for W001, W002 and W003 (approved: D002, D004). The suite (14 scripts, 213 cases), its repo checks and the main demo pass in a scratch copy. Branch `claude/2026-12-23-kit-add` (hashes: see git log); merge request MRG1 posted in the chat.
Files touched (uncommitted): none after the records commit.
Running now: nothing
Next step: after Sean's merge, fetch and start a new branch from origin/main for W011 (obstacle IDs after a removal), then W008.
Open questions: Q001 (units), Q003 (which repos call this one), Q004 (Laps leftovers), Q005 (drop the two deprecated functions); full text in work_queue.md.
Waiting on the user: the merge (W010), Q001, Q003, Q004, Q005.
Gotchas found this session: the demo and the test suite rewrite tracked files (list in CLAUDE.md, Gotchas), so they run in scratch copies: `claudeRun_suiteInstall`, then `claudeRun_suiteWorker(1)` to `(4)`. In hidden runs the "current figure" can jump, so the copies check that the figure exists instead (59 lines, scratch copies only). `Functions/Demos/` was not run (W005).
Commit message ready: none
Context not carried over: none

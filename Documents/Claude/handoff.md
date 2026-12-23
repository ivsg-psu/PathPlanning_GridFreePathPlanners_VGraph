# Handoff — 2026-12-23
Was doing: W008 (points-in-obstacles check), confirmed by failing tests, then fixed. The suite (14 scripts, 218 cases), its repo checks and the main demo pass in scratch copies. Branch `claude/2026-12-23-points-in-polytopes`, stacked on `claude/2026-12-23-obstacle-ids` (W011), since that one was not merged yet: merging the newer one brings both. Merge request MRG3 posted in the chat; it replaces MRG2.
Files touched (uncommitted): none after the fix commit.
Running now: nothing
Next step: after Sean's merge, fetch and start a new branch from origin/main for W005 (the add/remove demo), then W004.
Open questions: Q001 (units), Q003 (which repos call this one), Q004 (Laps leftovers), Q005 (drop the two deprecated functions); full text in work_queue.md.
Waiting on the user: the merge (W011 and W008), Q001, Q003, Q004, Q005. Waiting on BoundedAStar: its B001 repair and the joint check (REQ_VGraph_W016). Only when that passes does Claude ask Sean for the release (D005, W015); notes drafted in `Project_VGraph\scratch\release_notes_VGraph_DRAFT.md`.
Gotchas found this session: the demo and the test suite rewrite tracked files (list in CLAUDE.md, Gotchas), so they run in scratch copies: `claudeRun_suiteWorker(1)` to `(4)` side by side; each takes the repo's present code. In hidden runs, "current figure" and "current axes" checks fail now and then; the copies check that the figure or axes exists instead (81 lines, scratch copies only).
Commit message ready: none
Context not carried over: none

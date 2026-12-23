# Handoff — 2026-12-23
Was doing: W011 (obstacle IDs after a removal), confirmed by failing tests, then fixed. The suite (14 scripts, 216 cases), its repo checks and the main demo pass in a scratch copy. Branch `claude/2026-12-23-obstacle-ids`, from the merged main (7fec274); merge request MRG2 posted in the chat.
Files touched (uncommitted): none after the fix commit.
Running now: nothing
Next step: after Sean's merge, fetch and start a new branch from origin/main for W008 (points-in-obstacles check), then W005 (the add/remove demo).
Open questions: Q001 (units), Q003 (which repos call this one), Q004 (Laps leftovers), Q005 (drop the two deprecated functions), Q007 (when to release); full text in work_queue.md.
Waiting on the user: the merge (W011), Q001, Q003, Q004, Q005, Q007. BoundedAStar has answered both requests and does not object to a release; the release is Sean's decision (W015).
Gotchas found this session: the demo and the test suite rewrite tracked files (list in CLAUDE.md, Gotchas), so they run in scratch copies: `claudeRun_suiteWorker(1)` to `(4)` side by side; each takes the repo's present code. The demo part also installs newer library releases into its copy when there are any.
Commit message ready: none
Context not carried over: none

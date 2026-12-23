# Decisions: VGraph
<!-- Kit v0.9. Append-only: add entries at the bottom; never edit an old one. To change a decision, add a new entry that says "supersedes D###". Decisions in the words of the person who made them. -->

## Entry format

```
## D### · YYYY-MM-DD HH:MM ET · <who decided>
<What was decided.>  ← <Q-ID or S-ID it answers, if any>
Why: <reason>
Affects: <W-IDs, files, skills>
```

---

## D001 · 2026-12-23 · Sean Brennan (sbrennan@psu.edu)
Set up this repo from Claude_BrennanStarterKit with profiles core, matlab.
Why: uniform behavior across projects.
Affects: CLAUDE.md, .claude/, Documents/Claude/.

## D002 · 2026-12-23 about 12:43 AM ET · Sean Brennan, clicked in the Kit's chat (its Q299 A) and passed on by the Kit's session
"Test, then fix": VGraph may test, and then fix, the suspected bugs W001, W002 and W003.
Why: not stated in the message.
Affects: W001, W002, W003.

## D003 · 2026-12-23 about 12:43 AM ET · Sean Brennan, passed on by the Kit's session with D002
Both draft goals (G1 correct graphs, G2 demos and README that work for a new user) are accepted.  ← Q002
Why: not stated in the message.
Affects: the goals in work_queue.md.

## D004 · 2026-12-23 01:19 ET · Sean Brennan
"Yes, download": Claude may download the five IVSG libraries the demo needs into a scratch copy of VGraph, to run the full test suite before the merge.  ← Q006
Why: the older tests had not been run with the fixes.
Affects: W010. Note: running the demo also fetched a sixth library, GPSClass_v2023_06_29, because the newest installer adds what PlotRoad needs; it is in the scratch copies only.

## D005 · 2026-12-23 after 3:05 AM ET · Sean Brennan, clicked in the Kit's chat (its Q307 A) and passed on by the Kit's session
VGraph is released after BoundedAStar has fixed its B001 and shown in a scratch copy that both fixes work together (option B).  ← Q007
Why: not stated in the message.
Affects: W015, W016.

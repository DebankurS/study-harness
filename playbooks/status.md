# /status

Argument: `$ARGUMENTS` → `[track]`. With no track, give the **cross-track view**. With a track, give the **single-track view**.

**Read-only. Do not write or edit anything.** Rules: `docs/rules/readiness.md`, `docs/rules/freshness.md`.

If a track's `guidelines.md` says `Kind: interview`, read the `## Talkability map` and `## Done` sections of `docs/rules/interview.md`, sliced by heading. Show its talkability map, risks to frame and verdict line in place of the readiness verdict, and skip the source-staleness flag. If the interview time has passed and the track isn't `Done`, show `Closed — not done` even though `state.md` still holds the progress line. In Cram mode or once closed, recommend `/sandbox` only to close an open exercise or remove paid resources.

If a track's `guidelines.md` says `Kind: career`, read the `## Focus set` and `## Interview-ready` sections of `docs/rules/career.md`, sliced by heading. Show what they name in place of the readiness verdict, and take the recommended command from the focus set. Its risks to frame are the one part of `notes.md` to read.

**Unfinished teach-back.** If `data/<track>/.teach-back/` exists, add one line: `Unfinished: /teach-back on <track>`, with `/teach-back <track>` to continue or debrief it. On an interview track in Cram or once closed, offer only the debrief. Read nothing in the folder and leave it alone.

**Paid resources come first.** If a next action ends with ` · PAID RUNNING: <resources>`, open the reply with the track and those resources, before any table or verdict, even when no exercise is open.

## Cross-track view (no argument)

For each folder in `data/` (skip `shared` and `_profile`), in the order given by `data/plan.md` if present (then any remaining tracks alphabetically):
1. `state.md` (verdict line, next action) and `assessments.md` (full assessment count, last three scores; leave out `S` rows, which are `/sandbox` exercises).
2. From `ledger.md` by `grep`: rows per status (`unseen`, `shaky`, `drill`, `holding`, `solid`) and the weakest area by weight-adjusted gap.
3. From `bank.md`: count of active items (`grep -c 'Status: active'`).
4. Recompute each **readiness verdict** per `docs/rules/readiness.md` (do not write it).

Report one compact table:

| Track | Verdict | Full assessments | Last 3 | Held (holding+solid / total) | Weakest area | Bank | Next |
|---|---|---|---|---|---|---|---|

Then, in at most 6 lines:
- **Focus:** suggest the track the learner has worked on most recently (newest `last` date in its ledger or newest log entry) so they can continue. If nothing has been started, suggest the first track in `data/plan.md` if present, else `/track-new`. Say once that any order is fine and that they can switch freely. Never refuse or discourage a track; at most repeat a sequencing note that `data/plan.md` itself records.
- **Shared concept progress:** count of entries in `data/shared/concepts.md` (`grep -c '^- \*\*'`), and which tracks have `deep`-tagged rows still `unseen`, `shaky` or `drill`.
- **Ready now:** any track whose verdict is READY. If it has an external exam (READY TO BOOK), say to check the exam provider's page for fees and format before booking.
- **Stale:** tracks with no session in 14 days (from the newest `last` date in the ledger), and tracks whose `syllabus.md` `Checked:` date (else `Retrieved or derived:`) is over 30 days old → `/refresh <track>`.

## Single-track view (`/status <track>`)

1. Read `data/<track>/state.md` and `assessments.md`. `S` rows never count as full assessments.
2. Count ledger rows by status per area from `ledger.md` using `grep`. Don't read notes or the log.
3. Flag stale ledger rows (`last` older than 14 days and status not `unseen`) and a `syllabus.md` whose `Checked:` date (else `Retrieved or derived:`) is over 30 days old. The target date is ASAP by default and needs no flag. Flag a date only if the learner set one within 21 days.
4. Report the **readiness verdict** first (NOT READY, CLOSE or READY; READY TO BOOK when the track has an external exam) with the full assessment count, last three scores, weakest area, and exactly what is blocking.
5. Then in about 10 lines: readiness per area against its weight, the drill queue, over-confident misses (cal `over`), the bank count, and **one** recommended next command.
6. Optionally one more line, `Optional: /teach-back <track> <id>`, for a `holding` row that is also `deep` or in an area weighing 15% or more, has no `teach-back` note in its last cell, isn't on the `- sandbox open:` line, and whose `last` isn't today. If no row fits, there is no line. It is never the recommended command, and the recommendation is the same without it. On an interview track, skip it in Cram or once closed.

## Recommendation logic
- Paid resources running, and an exercise is open or one of their lines isn't marked `kept` (`grep -rhE --include=exercise.md '· (running|stopped)$' data/<track>/sandbox`) → `/sandbox <track>` first. If all are `kept`, show the cost and go on down this list
- `- sandbox open:` under Open flags → `/sandbox <track>` to resume it
- Syllabus check over 30 days old → `/refresh <track>` first
- No `/probe` done yet (all rows `unseen`) → `/probe <track>`
- Queued `drill` items, especially `struct` or over-confident misses → `/drill <track>`
- Drills done recently but rows not yet confirmed → `/quiz <track> mixed practice 8`
- The top gap lacks only Composition and is better shown by doing (the learner can produce a result you can check) → `/sandbox <track> <id>`
- Target is something to build or operate, most rows `holding` or better, no `S` row, and no gap from an earlier try still queued → `/sandbox <track>` for the whole-target exercise. With such a gap, `/drill <track>` or the full assessment instead
- Most rows `holding` or `solid` → `/quiz <track> mixed full` (full length)
- Stale rows → `/quiz <track> <area> practice` to retest

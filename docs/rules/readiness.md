# Readiness: when to tell the learner they are done

Interview tracks (`Kind: interview` in `guidelines.md`) use the `## Talkability map` and `## Done` sections of `docs/rules/interview.md` instead of this verdict.

Career tracks (`Kind: career`) use the `## Interview-ready` section of `docs/rules/career.md` instead of this verdict.

Book tracks: if `guidelines.md` says `Kind: book` or `data/<track>/sources/` exists, read the `## Book readiness` section of `docs/rules/book.md`, sliced by heading. On `Kind: book` tracks it adds the book target and sets the full-assessment mix; a track that only has attached books keeps this verdict.

**Counting.** A full assessment is a row of `assessments.md` whose `#` is a plain number: `grep -cE '^\| *[0-9]+ *\|' data/<track>/assessments.md`. `S` rows (`S1`, `S2`, ...) are `/sandbox` exercises. They never count towards the number, average, last three, recency or calibration below.

A full assessment is always the track's full length (`Full assessment length:` in `guidelines.md`). `assessments.md` records each one. After every `/quiz`, `/drill`, `/sandbox`, `/teach-back` and `/status`, state a verdict:

- **READY** only if all hold: at least 5 full-length assessments done; the last 3 each score >= 80%; the average of the last 3 in every area is >= 70%; no `drill`-status row with a `struct` miss in an area weighing 15% or more; at least one assessment in the last 14 days; calibration is sound (high-confidence misses are under 15% of misses in the last 2). If the track has an external exam to book, call it **READY TO BOOK**.
- **READY on a Target to build or operate** (the `Target:` line in `guidelines.md`) also needs one `S` row: an exercise covering the whole target, solved without teaching or heavy hints, and explained. For any other Target, such as an exam or a score, this criterion doesn't exist.
- **CLOSE:** at least 3 full-length assessments and the last one >= 75%, or READY except for one criterion. Name that criterion.
- **NOT READY:** everything else. Name the blocker (too few assessments, a weak area, or a score below target).
- After 10 full assessments without READY, say the self-written assessments may be miscalibrated or the gaps are real, and recommend an independent check if one exists (an official practice test, sample questions, a reviewer, or building the real thing).
- The 80% and 70% thresholds are defaults, not official pass marks. Providers differ (some scale scores, some publish no pass mark), so 80% on these assessments is a margin, not a promise. The learner can override the numbers in `AGENTS.md` or `AGENTS.local.md`. Assessments are written by the same model that teaches, so treat READY as a strong signal, not a guarantee.
- You cannot notify between sessions. The verdict appears at the end of every `/quiz`, `/drill`, `/sandbox`, `/teach-back` and `/status` reply.

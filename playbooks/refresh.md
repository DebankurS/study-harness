# /refresh

Argument: `$ARGUMENTS` → `<track>`. This writes. It sets up state only: no questions, no teaching.

A track is **stale** when the `Checked:` date in `syllabus.md` (or `Retrieved or derived:` if there is no `Checked:` line) is more than 30 days old. `scripts/status.sh` holds that threshold. The per-session quick check is in `docs/rules/freshness.md`.

If `guidelines.md` says `Kind: interview`, read the `## Refresh (/refresh)` and `## Done` sections of `docs/rules/interview.md`, sliced by heading. Leave the JD snapshot alone and re-check only the fact sources.

If `guidelines.md` says `Kind: career`, read the `## Career defaults`, `## Career intake`, `## Role discussion`, `## Trimming`, `## Coverage`, `## Career refresh`, `## Focus set` and `## Interview-ready` sections of `docs/rules/career.md`, sliced by heading. They replace steps 2 to 5.

If `guidelines.md` says `Kind: book` or `data/<track>/sources/` exists, read these sections of `docs/rules/book.md`, sliced by heading: `## Flagged facts`. On a `Kind: book` track it replaces steps 2 to 6: re-check only `## Flagged facts` in `syllabus.md` and never re-fetch the book. Steps 7 and 8 still apply.

## Steps

1. **Load.** `syllabus.md` header and area headings (`grep -nE '^(- (Source|Page|Reference|Retrieved|Checked)|## )'`), `guidelines.md` target and assessment facts, and `state.md` Open flags. Rule: `docs/rules/question-bank.md`.
2. **Fetch or re-check the source.**
   - **Anchored source:** open the landing page (`Page:`) and the source (`Reference:`) named in `syllabus.md`. Follow the page to whatever guide or spec it links now, which may be a newer version. Use official or primary sources only. If they can't be reached, add an Open flag `refresh failed YYYY-MM-DD: <why>`, leave `Checked:` as it was, and stop.
   - **Self-derived source (`Source: self-derived`):** re-check against the references listed in `Reference:` (or ask whether an authoritative source now exists).
3. **Diff.** Compare the fetched source or references with the files, item by item: source version or edition, date, area names and weights, every objective, and the assessment facts in `guidelines.md` (question count, time, target/passing score, question types). The diff is complete when every syllabus line and every assessment fact is marked `same`, `changed`, `added` or `removed`.
4. **New source version or edition.** If the exam code, version or edition changed fundamentally, stop before editing. Report the diff and recommend archiving or deleting `data/<track>/` and running `/track-new <track>`, because ledger evidence is tied to the old objectives. If an exercise is open, name it and its `work/` in the same message, since they go with the track. If something on the track still bills, `## Open exercise lines` in `AGENTS.md` comes first. Act only on the learner's answer. This is the one case that always waits for the learner, even when the refresh started automatically.
5. **Apply in-version changes**, keeping IDs stable:
   - `changed` objective: rewrite the syllabus line under the same ID. If the meaning changed and the ledger row isn't `unseen`, set it to `shaky` and note `source changed YYYY-MM-DD: <what>` (its evidence was for the old wording). Add the note to an `unseen` row too if an open exercise covers it. When that exercise closes, `/sandbox` skips evidence older than the note.
   - `added` objective: next free ID in that area, a syllabus line, and a new `unseen` ledger row.
   - `removed` objective: delete the syllabus line and ledger row, and retire bank items that target only that ID.
   - Weights and assessment facts: update in place. Mark anything not stated by the source `(unverified)`.
6. **Re-verify facts.** Check each Open flag in `state.md` (except the `- sandbox open:` line, which is not a fact) and each active bank item whose `Verified:` date is over 6 months old or whose IDs changed in step 5, against authoritative sources. Resolved: fix the fact where it lives (bank item, `notes.md` generator, `guidelines.md`), update its verified date, and drop the flag. Unresolved: keep the flag with `checked YYYY-MM-DD`.
7. **Write back.** Set `- Checked: <today>` in `syllabus.md` (add the line under `Retrieved or derived:` if missing; `Retrieved or derived:` changes only when the source file itself changed). Update `state.md`: Updated date, Open flags, readiness per area and drill queue if rows moved (`docs/rules/readiness.md`), and the next action. Keep the lines named in `## Open exercise lines` of `AGENTS.md`. Append a 4-line entry to `log.md`.
8. **Report** in at most 10 lines: source unchanged or what changed, ledger rows affected, bank items fixed or retired, flags resolved or still open, and the next command. When the refresh started automatically, report, then resume the session that called it with the updated files (re-read the slices it loaded).

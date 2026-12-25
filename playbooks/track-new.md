# /track-new

Argument: `$ARGUMENTS`. The first token is the track slug (lowercase, hyphens, e.g. `rust-basics` or `vendor-exam-code`). The rest, if any, is the source to anchor on: a URL, a file path, or a description (an exam guide, a course outline, a book, a spec, documentation).

A **track** is one learning goal. This playbook sets up its files and its syllabus, and nothing else. It never writes study content or questions.

If the source is one job description (or the track is `Kind: interview`), read these sections of `docs/rules/interview.md`, sliced by heading: `## Intake`, `## JD judgement defaults`, `## Company research`, `## Tiering`, `## Yield filter`, `## Syllabus budget`, `## Approval gate`, `## Resume claims`, `## Depth ladder`, `## Risks to frame`, `## Modes`, `## Done`. Where they conflict with the steps below, the interview rule wins: it replaces steps 3 and 4 and their approval gate, and it sets step 7's target date (the interview time) and next action (from the mode).

If the source is several job descriptions, a skill list, or roles the learner wants to be ready for rather than one interview (or the track is `Kind: career`), read these sections of `docs/rules/career.md`, sliced by heading: `## Career defaults`, `## Career intake`, `## Role discussion`, `## Trimming`, `## Coverage`, `## Focus set`, `## Interview-ready`. They replace steps 3 and 4 and their approval gate.

For a career track, also read `## JD judgement defaults`, `## Tiering`, `## Yield filter`, `## Resume claims`, `## Depth ladder` and `## Risks to frame` of `docs/rules/interview.md`, sliced by heading.

If the source is a book file (PDF, EPUB, HTML or Markdown that the learner wants to study from, not a job description), or the track is `Kind: book`, read these sections of `docs/rules/book.md`, sliced by heading: `## Ingest and index`, `## Book syllabus`, `## Tiering`, `## Difficulty`, `## Prerequisites`. After step 2, run `sh scripts/ingest.sh <slug> <file>` and build `index.md` if the book needs one (a PDF always does). Where they conflict with the steps below, the book rule wins: it replaces steps 3 and 4 and their approval gate, and it sets step 5's target, full-assessment length and `Kind:`.

## Steps

1. **Refuse to overwrite.** If `data/<slug>/` exists, stop and say so. Offer `/status` instead. The one exception is a career track whose next action starts with `/track-new <slug> to finish setup`: resume it at the step named there, from its files.
2. **Copy the template.** Create `data/` if it doesn't exist. Run `cp -R templates/track data/<slug>`. If `data/shared/` doesn't exist, run `cp -R templates/shared data/shared`. Replace the `{{...}}` placeholders as you fill them in. If you can't run `cp` (a restricted shell), create the files by hand from the templates, keeping the same names and headings. If `data/profile.md` doesn't exist and the learner wants a reusable profile (held topics, deep topics), offer to create it from `templates/profile.md`.
3. **Settle the goal (one message, at most 4 questions).** Skip any question the arguments already answer, and all of them if the learner has said not to ask.
   - What do you want to be able to do or understand when this is done?
   - How will you know you are done: an external test with a pass mark, a thing you can build or explain, or just a feeling of fluency? ("none" is a valid answer.)
   - What is your starting level and background?
   - Is there an authoritative source to anchor on (an exam guide, a course outline, a book, a spec, official docs)?
4. **Build the syllabus from the best available source.** Never present memory as if it were a source.
   - **A source exists:** read it (the supplied URL or PDF, or search for the provider's official one) and build the syllabus **only** from it. Record its name, version, optional landing page (`Page:`), reference URL/path, retrieved date, and set `Checked:` to today. Use only official or primary sources.
   - **No source exists:** derive the syllabus from the goal and your own knowledge, with the learner. Cross-check it against at least one authoritative reference (documentation, standards, a recognised textbook, or the working system itself) and list what you used. If you can't cross-check (no web access, nothing to run), say so under `Reference:`. Either way mark the file `Source: self-derived (unverified)` and set both `Retrieved or derived:` and `Checked:` to today. Show the learner the draft and let them cut, add or reorder. This is the only approval gate in the playbook. Skip it if the learner has already approved the draft or asked not to be asked.
   - **Shape:** areas, each with objectives that can be tested ("can do X", "can explain why Y"). Stable IDs `<area>.<n>`. Weights: use the source's weights, or equal weights unless the learner says otherwise. Keep it as small as it can be while covering the goal. Add one line of key concepts per objective.
5. **Fill `guidelines.md`.**
   - **Target:** what done means (a pass mark, a demonstration criterion, or none), and whether it has an external date or fee.
   - **Full assessment length:** the real test's length if there is one. Otherwise choose 20 to 60 questions that cover every area in proportion to its weight. This length is not the done criterion: "solve 10 problems" goes under **Target**, while the length sets how many questions one full assessment has.
   - **How it is assessed:** question types, style, qualifiers and distractor patterns of the real test, if there is one. Otherwise say "scenario and application questions".
   - **Pacing, known traps and study resources.** Mark anything not stated by a source as `(unverified)`.
   - **Standard and book tracks:** delete its `## Interview` section. It is only for interview tracks.
   - **All but career tracks:** delete its `## Career` section.
6. **Seed `ledger.md`.** One row per syllabus ID with status `unseen`, layers `-`, cal `?`, and the concept set to the objective's short title, not its key-concepts line. Leave the `miss`, `last` and misconception columns empty.
7. **Seed `state.md`.** Next action: `/probe <slug>`, with at most a few words of reason. Keep the headings `## Readiness verdict` and `## Next action` exactly, with the content on the line below, because `scripts/status.sh` reads them. Target date `ASAP (default)`. Never ask for a date. Change it only if the learner volunteers one.
8. **Update `data/plan.md` (when applicable).** If `data/plan.md` already exists, or the learner is setting up multiple tracks, offer to add `<slug>` in skill-progression order (foundations and shared skills first, dependent tracks later; copy `templates/plan.md` if creating it for the first time).
9. **Log it.** Append one line to `log.md`: `YYYY-MM-DD · track-new · <slug> · source or self-derived`.
10. **Report** the areas with weights, the number of ledger rows, the source (or "self-derived"), anything unverified, and where it sits in `data/plan.md` if used.

## Rules
- Keep every file as small as it can be while staying useful. These files are re-read every session.
- Do not write questions or study content here. This playbook sets up state only.
- Facts must come from an authoritative source. If none exists for a fact, mark it unverified.
- Leave `data/shared/concepts.md` and the deep-understanding topics list in `AGENTS.md` as they are unless the learner asks to change them.

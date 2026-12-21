# Book sources: study from a book kept beside the track

A **book** is a source kept under `data/<track>/sources/<book>/`, which is gitignored. A track holds at most 3. A `Kind: book` track (in `guidelines.md`) also takes its syllabus from one book: `/track-new <slug> <book-file>`. Sessions never read a book whole: they read its `index.md`, then only the line ranges they need.

**Read by section, never whole.** Each pointer names its `## ` headings. Slice each one out, for example `sed -n '/^## Ingest and index/,/^## /p' docs/rules/book.md`.

The book's text, its index and anything quoted from it stay under `data/`. Never copy them into tracked files.

## Ingest and index

**Ingest.** Run `sh scripts/ingest.sh <track> <file>`. It takes a PDF, EPUB, HTML or Markdown file and writes `data/<track>/sources/<book>/`, where `<book>` is the file name without its extension, in lowercase with dashes. When that slug already holds a different file (the same book as `systems.pdf` and `systems.epub`), the new file gets its own source, `<stem>-<ext>` (`systems-epub`), so both formats coexist. The script prints the slug it used:

- `original.<ext>`: a copy of the file.
- `text.md`: the text. A PDF gets one `=== p.N ===` line before each page, where N is the PDF's page number (not the number printed on the page). EPUB and HTML are converted to Markdown with headings. Markdown is copied as is.
- `report.md`: what to trust. For a PDF, one row per page with its character count and status: `text`, `ocr` (read by OCR, so check names and numbers), `skipped` (image-only and no OCR tools: the page is missing) or `empty`. Pages with U+FFFD or unmapped ligature characters (ﬁ, ﬂ) are flagged: their text is garbled.
- `index.md`: for EPUB, HTML and Markdown, a draft built from the headings.

If `pdftotext` or `pandoc` is missing, the script stops with an install hint. Image-only pages are read by OCR when `pdftoppm` and `tesseract` are installed; otherwise they are skipped, listed, and an install hint is printed. Re-running on the same file replaces only that file's source and leaves the other books alone. A fourth source is refused; a second format of the same book is a source of its own and counts toward the 3.

After ingest, tell the learner what the report found: page count, OCR'd and skipped pages, and garbled pages. A chapter with skipped or garbled pages is taught from other sources until the learner fixes it.

**Index format.** `index.md` is one table. Each chapter has a row with an empty Section cell, followed by one row per section. Lines are inclusive line numbers in `text.md`. Pages are the book's printed page numbers, `-` when unknown (EPUB, HTML, Markdown).

```
| Chapter | Section | Pages | Lines |
|---|---|---|---|
| 4 Caching | | 81-112 | 4120-6310 |
| 4 Caching | Write-through caches | 86-91 | 4301-4580 |
```

Read a slice with `sed -n '4301,4580p' data/<track>/sources/<book>/text.md`. Find a chapter's rows with `grep`.

**Check a draft index.** The script takes the top heading level as chapters (the level below it when the top level holds only a book title) and the next level as sections. It drops headings with nothing under them, such as a title block. If the book splits chapters differently (parts above chapters, or an H1 per section), fix the rows by hand. Delete rows for front and back matter (copyright, index, acknowledgements).

**Build a PDF index from the table of contents.** The script never guesses a PDF's chapters. It prints the line ranges of the first pages; read only those, a few pages at a time, until you find the table of contents. Then:

1. Take each chapter and section with its printed page number from the contents.
2. Find the offset between printed and PDF page numbers: `grep -n` the first chapter's title in `text.md` and note which `=== p.N ===` it falls under. Check the offset again near the end of the book; front matter in roman numerals or inserted plates can shift it.
3. For each row, the PDF page is printed page plus offset. Its first line is the line of that page's `=== p.N ===` marker (`grep -n '^=== p.N ===$'`). It ends on the line before the next row's start at the same or a higher level, or at the end of the file.
4. Write `index.md` in the format above, with printed pages in Pages.

If the book has no usable contents (a scan with skipped contents pages), build the index from chapter titles found with `grep` instead, and say so to the learner.

## Book syllabus

Run by `/track-new <slug> <book-file>` in place of its steps 3 and 4 and their approval gate, after the ingest and the index are done. The track is `Kind: book`: its syllabus comes from the book, ranked by value and difficulty, and shaped by the author's reasoning.

1. **Read by chapter.** Work from `index.md`. Read one chapter's line ranges at a time, never the whole `text.md`. Skim for the ideas each chapter builds, the problems it poses and how it resolves them.
2. **Areas and objectives.** Chapters become areas (parts, when chapters are too small to stand alone). Objectives are testable ideas ("can explain why X breaks under Y", "can choose between A and B for a case"), with stable IDs `<area>.<n>`. Keep only what Tiering ranks `core` or `adjacent`.
3. **Key-concepts line.** Each objective's line carries, in this order: its tier (`core` or `adj`), `hard` if Difficulty applies, `needs: <id>[, <id>]` per Prerequisites, `src: <book> pp. X-Y` (printed pages from `index.md`; the section name when pages are unknown), then the author's reasoning in short form: problem → tension → resolution. For example: `- 4.2 Can explain why write-through caches cost write latency — core · hard · needs: 4.1 · src: systems-book pp. 86-91 · stale reads after writes → writing twice is slow → write-through keeps the cache correct and pays on every write`.
4. **Skipped (low value).** List noise under `## Skipped (low value)` at the end of `syllabus.md`, one line per item with its chapter and pages and a few words on why. It gets no ledger rows.
5. **Source fields.** `Source:` names the book, its edition and its year. `Reference:` gives the path `data/<track>/sources/<book>/`. `Page:` is the publisher's page for the book if known, else delete it. `Retrieved or derived:` and `Checked:` are today. Add the line `- Books: <book>`: this book is the primary source, and later books join it as `## Attaching a source` describes.
6. **Approval gate.** Before writing `syllabus.md` or seeding the ledger, show in one message: the areas with weights, their objectives with tier, `hard` and `needs:` tags, and the skipped list with its reasons. The learner can move skipped items up, demote or cut objectives, drop whole chapters, and add or remove `hard` and `needs:`. Their corrections always win. Skip the gate only if the learner has already approved the draft or asked not to be asked.
7. **Guidelines.** Set `- Kind: book` and delete the `## Interview` section.
   - **Target:** every core objective `holding` or better, every core + hard objective `solid`, every adjacent objective `holding`. Skipped items never count.
   - **Full assessment length:** 30 to 40 questions over core and adjacent objectives by weight, always including every core + hard objective.
   - **How it is assessed:** "scenario and application questions" built on the book's own problems.
   - **Study resources:** the book, with a note on the reading-companion flow: read a chapter, then run `/quiz <track> <area>` for the area holding that chapter.

Then continue with `/track-new` step 5's remaining fields and step 6 onward as usual.

## Tiering

Reuses the interview tier names and weight mechanics: core ×3, adjacent ×1, noise left out. Put every idea a chapter teaches in exactly one tier:

| Tier | Signals |
|---|---|
| **core** | A generator: it explains many other ideas, later chapters reuse it, or it carries over beyond this book |
| **adjacent** | Supports a core idea: an example, a refinement, a special case worth knowing |
| **noise** | History, anecdotes, one product's API or flags, exact numbers, setup walkthroughs |

Keep a noise item only when the author's argument depends on it, and then as part of the objective it supports, not as its own row. Judge by the ideas, never by page count: a long chapter of walkthroughs can hold one core idea, and a two-page section can hold the book's main one.

**Weights.** An objective's weight is its tier weight, times 1.5 when it is `hard`. An area's weight is its objectives' weights summed, as a share of the total over all areas, rounded to whole percent.

## Difficulty

Tag an objective `hard` when the book treats it as subtle (it warns about it, spends a worked example on a wrong first attempt, or returns to it later to correct a simpler version), or when it is commonly misunderstood by practitioners. Don't tag something hard just because it is long or full of detail. Core + hard objectives are the ones a learner most needs to reason with, so the Target holds them to `solid`, and every full assessment includes them.

## Prerequisites

Give a core objective `needs: <id>` when it can't be understood without an earlier objective, usually one the author builds on directly. List only direct prerequisites, at most 3, and only ones in the syllabus (never a skipped item). Adjacent objectives don't carry `needs:`. A `needs:` chain never loops, and it points backwards in the book unless the author forward-references on purpose.

## Attaching a source

Run by `/source-add <track> <file>`. It attaches a book to an existing track of any kind (standard, interview or book) and maps the book onto the objectives already there.

**Never change the syllabus.** Attaching adds no objective, removes none and changes no weight, area or ID. The ledger, bank and assessments stay as they are. Book content with no matching objective is reported to the learner, not added. If they want it in the syllabus, that is a separate change they ask for.

**At most 3 sources.** A track holds at most 3 books under `data/<track>/sources/`. Re-attaching the same file replaces its source and doesn't count as a new one. A fourth is refused, and nothing is written.

**Source order.** `syllabus.md` lists the attached books on one header line, in the order they were attached: `- Books: <book-1>, <book-2>`. The first is the primary source. Later books are other angles, offered when the first explanation didn't land.

**Mapping.** Work from `index.md`, one area at a time. For each objective in the area:

1. Find the chapter and section rows whose titles match the objective's concepts. When the titles are ambiguous, read only the first lines of the candidate slice to decide.
2. Take the narrowest range that teaches the objective, usually one section, at most one chapter. Use the printed pages from `index.md`; for a book with no page numbers (`-`), use the section title.
3. Append it to the objective's key-concepts line in `syllabus.md`: `src: <book> pp. X-Y` (or `src: <book> § <section title>`). An objective cites at most 3 sources, separated by `; `, in the order of the `- Books:` line, so the primary book comes first. Re-attaching a book replaces its own citations only.
4. No good match: leave the line alone. A loose match is worse than none, because drill and answer keys will cite it.

Chapters and sections that no objective cites are the book's unmatched content. Front and back matter (preface, appendices of setup steps, index) don't count.

**Interview tracks.** Attaching a book loosens nothing. Objectives keep their tiers, and `## Yield filter` in `docs/rules/interview.md` still decides what gets tested: a book page full of API signatures or flags is cited for reading, never turned into questions.

## Teaching from a book

Applies to `/probe`, `/drill` and `/sandbox` on a `Kind: book` track or one with `data/<track>/sources/`. Tiers, `hard` and `needs:` exist only on `Kind: book` syllabi; on other tracks, skip the parts that use them.

**Probe.**
- **Prerequisites gate.** Probe a `needs:` foundation before what depends on it. When the foundation is missed, wrong, guessed (even if right) or "I don't know", don't probe its dependents this session: set each one's status to `unseen (blocked by <id>)`. A blocked row is not a miss and sets no `miss`, `cal` or `last`. It goes back to plain `unseen` once its foundation is `holding` or better. While a foundation is `cued`, re-probe it before its dependents.
- **Core + hard rows go to the deepest layer.** Escalate until the strand breaks or the learner shows Composition on a scenario built from the book's own problem. Never stop a core + hard strand at Recall.

**Drill.**
1. **Prerequisites first.** When the top gap has a `needs:` foundation that isn't `holding` or `solid`, drill the foundation first and say why in one line.
2. **Read only the cited slice.** Take the objective's first `src:` citation, find its rows in `index.md` and read only those line ranges (`sed -n 'A,Bp'`). Never read a whole chapter for one objective.
3. **Teach along the author's reasoning:** the problem, the naive approach, why it breaks, the resolution. The syllabus line holds it in short form; the slice holds the detail. Each part becomes one or more predict → teach → check steps, so the learner meets the problem before the fix.
4. **Another angle.** If a step still misses after one repair and another book cites the objective (the next `src:` in `- Books:` order), offer it: "the other book explains this through <its framing>; want that version?". On yes, read its slice and teach from it.
5. **Close with the pages.** End each repaired objective with `read <book> pp. X-Y for the full version` (`§ <section>` when the book has no page numbers).
6. **More retest surfaces for core + hard.** The closing retest uses 3–4 fresh scenarios instead of 2–3, at least one at the Composition layer.

**Sandbox.** Build the exercise from the slice the objective cites, read as in Drill step 2: the author's problem in a fresh setting, not a worked example the book solves. Pick objectives whose `needs:` foundations are `holding` or better. Cite the deciding pages in `.key.md`, and name the pages to read only when the exercise closes, since they may give the solution away. An exercise is not one of the fresh-surface passes that `solid` needs.

Never paste the book to the learner. Teach in your own words; quote a sentence only when its exact wording is the point.

## Grading and citations

Applies to every question and key on a `Kind: book` track or one with `data/<track>/sources/`.

- **Keys cite pages.** Each key in `.session/key.md`, and each reveal shown to the learner, ends with `<book> p. N` (or `§ <section>`) for the fact that decides it. Take the page from the slice you read, not from memory. Questions built from general knowledge, not the book, carry no citation.
- **PDF code is never graded on whitespace.** Code extracted from a PDF loses indentation and line breaks. Show such a listing with "check against p. N", and grade only what whitespace can't change (names, order, logic). When the track has the same book as EPUB, take code from the EPUB text instead.
- **Excerpts.** `notes.md` and `bank.md` may quote only short excerpts (a sentence or a definition), always with a page citation. Never copy a passage, a listing or a table.
- **Reading-companion flow.** A learner reading chapter by chapter reads a chapter, then runs `/quiz <track> <area>` for the area holding that chapter (areas can be parts, not single chapters). It is an ordinary practice quiz scoped to the area. Don't ask about later chapters, and say which objectives the chapter covered that the quiz didn't reach.

## Flagged facts

Books date; docs move on. Before a version-sensitive fact (an API, a default, a limit, a flag, a version number) goes into a question, key, hint or note, check it against current official docs.

- **They agree:** use it, citing the book.
- **They disagree:** record it once in `syllabus.md` under `## Flagged facts`, one line per fact: `- <id> · <book> p. N says <X> (<year>) · <doc URL> now says <Y> · checked YYYY-MM-DD`. Keys follow the current docs. Tell the learner the first time it comes up: "book says X (year), docs now say Y". Never silently override the book or quietly grade against it.
- **No official docs exist:** keep the book's version, mark it unverified in the key, and say so.

**Refresh.** On a `Kind: book` track, `/refresh` re-checks only the lines under `## Flagged facts`: fetch each URL. Unchanged: update its `checked` date. Docs changed again: update the line and fix the fact where it lives (keys in `bank.md`, generators in `notes.md`). Docs now agree with the book: delete the line. Then set `Checked:` to today. Never re-fetch, re-ingest or diff the book itself: a printed edition doesn't change. A new edition is a new book: `/source-add` it, or start a new track. On a track that only has attached books, `/refresh` runs its usual steps and also re-checks `## Flagged facts`.

## Book readiness

Applies only to `Kind: book` tracks, in place of the default verdict in `docs/rules/readiness.md`. A track that only has attached books keeps the default verdict.

- **Target met:** every core objective `holding` or `solid`, every core + hard objective `solid`, every adjacent objective `holding` or `solid`. Skipped items never count. Name the first gap when it isn't met.
- **`solid` for core + hard** needs everything `solid` always needs, plus passes on at least 2 fresh surfaces in later sessions, at least one at the Composition layer.
- **Full assessment:** 30 to 40 questions over core and adjacent objectives by area weight, always including every core + hard objective. Never on skipped items.
- **Verdict:** the default READY, CLOSE and NOT READY rules, with the target as one more READY criterion. READY needs the target met and the default criteria on full assessments. When the target is the blocker, name the objective.
- **Drill queue order:** core + hard first, then core, then adjacent. Within a tier, misconceptions first, then by area weight. A row blocked by a prerequisite queues its foundation instead.

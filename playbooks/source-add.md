# /source-add

Arguments: `$ARGUMENTS` → `<track> <file>`. The file is a PDF, EPUB, HTML or Markdown book. This writes. It attaches the book and maps it onto the track's objectives: no questions, no teaching, and no change to the syllabus's objectives or weights.

Read these sections of `docs/rules/book.md`, sliced by heading: `## Ingest and index`, `## Attaching a source`.

If `guidelines.md` says `Kind: interview` or `Kind: career`, also read `## Yield filter` and `## Tiering` of `docs/rules/interview.md`, sliced by heading. The book changes nothing about what gets tested.

## Steps

1. **Refuse a missing track.** If `data/<track>/` or its `syllabus.md` doesn't exist, stop and say so. Offer `/track-new <track> <file>` instead (a book can start a track).
2. **Ingest.** Run `sh scripts/ingest.sh <track> <file>`. It picks the book's slug and refuses a fourth source: a track holds at most 3, and re-ingesting the same file replaces its source rather than adding one. If it stops (a fourth source, a missing tool, an unreadable file), relay its message and stop; for a fourth source, also name the 3 books in `data/<track>/sources/`. Use the slug it prints as `<book>` from here on. Tell the learner what the report found: page count, OCR'd, skipped and garbled pages.
3. **Index.** For EPUB, HTML and Markdown, check the draft `index.md`. For a PDF, build it from the table-of-contents pages only. Both per `## Ingest and index`.
4. **Record the source order.** In `syllabus.md`, add the book to the `- Books:` header line (create it under `Checked:` if missing). A re-attached book keeps its place.
5. **Map.** Load the syllabus one area at a time (`grep`/`sed -n`) and append `src:` citations per `## Attaching a source`. Write back after each area. Never add, remove or reweight an objective, and never touch the ledger, bank or assessments.
6. **Log it.** Append one line to `log.md`: `YYYY-MM-DD · source-add · <track> · <book>`.
7. **Report** in at most 12 lines:
   - the objectives the book now covers (count, and IDs by area);
   - the objectives it doesn't cover (IDs);
   - notable chapters with no matching objective (titles and pages), with a note that the syllabus stays as it is unless the learner asks to change it;
   - where the book sits in the source order (primary, or another angle);
   - pages to distrust (skipped, garbled, OCR'd) in chapters that objectives cite.

## Rules
- The book's text, index and anything quoted from it stay under `data/`. Never copy them into tracked files.
- Read only `index.md` and the line ranges you need, never `text.md` whole.

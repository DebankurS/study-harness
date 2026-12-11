# /source-add

Arguments: `$ARGUMENTS` → `<track> <file>`. The file is a PDF, EPUB, HTML or Markdown book. This writes. It attaches the book and maps it onto the track's objectives: no questions, no teaching, and no change to the syllabus's objectives or weights.

Read these sections of `docs/rules/book.md`, sliced by heading: `## Ingest and index`, `## Attaching a source`.

If `guidelines.md` says `Kind: interview`, also read `## Yield filter` and `## Tiering` of `docs/rules/interview.md`, sliced by heading. The book changes nothing about what gets tested.

## Steps

1. **Refuse a missing track.** If `data/<track>/` or its `syllabus.md` doesn't exist, stop and say so. Offer `/track-new <track> <file>` instead (a book can start a track).
2. **Refuse a fourth source.** Work out the book's slug the way `scripts/ingest.sh` does (the file name without its extension, lowercase, dashes). List `data/<track>/sources/`. If it already holds 3 books and none of them has that slug, stop and say so: name the 3 books and say the track holds at most 3. A book already there is re-attached, not added.
3. **Ingest.** Run `sh scripts/ingest.sh <track> <file>`. If it stops (a missing tool, an unreadable file), relay its message and stop. Tell the learner what the report found: page count, OCR'd, skipped and garbled pages.
4. **Index.** For EPUB, HTML and Markdown, check the draft `index.md`. For a PDF, build it from the table-of-contents pages only. Both per `## Ingest and index`.
5. **Record the source order.** In `syllabus.md`, add the book to the `- Books:` header line (create it under `Checked:` if missing). A re-attached book keeps its place.
6. **Map.** Load the syllabus one area at a time (`grep`/`sed -n`) and append `src:` citations per `## Attaching a source`. Write back after each area. Never add, remove or reweight an objective, and never touch the ledger, bank or assessments.
7. **Log it.** Append one line to `log.md`: `YYYY-MM-DD · source-add · <track> · <book>`.
8. **Report** in at most 12 lines:
   - the objectives the book now covers (count, and IDs by area);
   - the objectives it doesn't cover (IDs);
   - notable chapters with no matching objective (titles and pages), with a note that the syllabus stays as it is unless the learner asks to change it;
   - where the book sits in the source order (primary, or another angle);
   - pages to distrust (skipped, garbled, OCR'd) in chapters that objectives cite.

## Rules
- The book's text, index and anything quoted from it stay under `data/`. Never copy them into tracked files.
- Read only `index.md` and the line ranges you need, never `text.md` whole.

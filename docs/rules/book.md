# Book sources: study from a book kept beside the track

A **book** is a source kept under `data/<track>/sources/<book>/`, which is gitignored. A track holds at most 3. Sessions never read a book whole: they read its `index.md`, then only the line ranges they need.

**Read by section, never whole.** Each pointer names its `## ` headings. Slice each one out, for example `sed -n '/^## Ingest and index/,/^## /p' docs/rules/book.md`.

The book's text, its index and anything quoted from it stay under `data/`. Never copy them into tracked files.

## Ingest and index

**Ingest.** Run `sh scripts/ingest.sh <track> <file>`. It takes a PDF, EPUB, HTML or Markdown file and writes `data/<track>/sources/<book>/`, where `<book>` is the file name in lowercase with dashes:

- `original.<ext>`: a copy of the file.
- `text.md`: the text. A PDF gets one `=== p.N ===` line before each page, where N is the PDF's page number (not the number printed on the page). EPUB and HTML are converted to Markdown with headings. Markdown is copied as is.
- `report.md`: what to trust. For a PDF, one row per page with its character count and status: `text`, `ocr` (read by OCR, so check names and numbers), `skipped` (image-only and no OCR tools: the page is missing) or `empty`. Pages with U+FFFD or unmapped ligature characters (ﬁ, ﬂ) are flagged: their text is garbled.
- `index.md`: for EPUB, HTML and Markdown, a draft built from the headings.

If `pdftotext` or `pandoc` is missing, the script stops with an install hint. Image-only pages are read by OCR when `pdftoppm` and `tesseract` are installed; otherwise they are skipped, listed, and an install hint is printed. Re-running on the same file replaces that book's outputs and leaves the other books alone. A fourth book is refused.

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

## Attaching a source

Run by `/source-add <track> <file>`. It attaches a book to an existing track of any kind (standard, interview or book) and maps the book onto the objectives already there.

**Never change the syllabus.** Attaching adds no objective, removes none and changes no weight, area or ID. The ledger, bank and assessments stay as they are. Book content with no matching objective is reported to the learner, not added. If they want it in the syllabus, that is a separate change they ask for.

**At most 3 sources.** A track holds at most 3 books under `data/<track>/sources/`. Re-attaching a book already there (same `<book>` slug) replaces it and doesn't count as a new one. A fourth is refused before ingest.

**Source order.** `syllabus.md` lists the attached books on one header line, in the order they were attached: `- Books: <book-1>, <book-2>`. The first is the primary source. Later books are other angles, offered when the first explanation didn't land.

**Mapping.** Work from `index.md`, one area at a time. For each objective in the area:

1. Find the chapter and section rows whose titles match the objective's concepts. When the titles are ambiguous, read only the first lines of the candidate slice to decide.
2. Take the narrowest range that teaches the objective, usually one section, at most one chapter. Use the printed pages from `index.md`; for a book with no page numbers (`-`), use the section title.
3. Append it to the objective's key-concepts line in `syllabus.md`: `src: <book> pp. X-Y` (or `src: <book> § <section title>`). An objective cites at most 3 sources, separated by `; `, in the order of the `- Books:` line, so the primary book comes first. Re-attaching a book replaces its own citations only.
4. No good match: leave the line alone. A loose match is worse than none, because drill and answer keys will cite it.

Chapters and sections that no objective cites are the book's unmatched content. Front and back matter (preface, appendices of setup steps, index) don't count.

**Interview tracks.** Attaching a book loosens nothing. Objectives keep their tiers, and `## Yield filter` in `docs/rules/interview.md` still decides what gets tested: a book page full of API signatures or flags is cited for reading, never turned into questions.

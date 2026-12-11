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

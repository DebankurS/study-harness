# Freshness: is the syllabus source still current?

Two levels. The quick check runs every study session; `/refresh` does the full update only when something changed.

## Quick check (start of every `/probe`, `/quiz`, `/drill`, `/sandbox`, `/teach-back`)

Run it once per session, before the first question (in `/sandbox`, before suggesting or resuming an exercise; in `/teach-back`, before resuming or fixing the key). Skip it if `syllabus.md` already shows `Checked:` as today.

- **If `guidelines.md` says `Kind: book`:** skip the fetch, even when `Page:` has a URL, and never run `/refresh` from here. A printed book doesn't change, so it is never re-fetched; `/refresh` on a book track re-checks only the facts listed under `## Flagged facts` (read `## Flagged facts` in `docs/rules/book.md`, sliced by heading). Rely on the 30-day STALE backstop to revisit them.
- **If `Source:` is `self-derived` (or `Page:` and `Reference:` have no URL):** skip the web fetch and continue. Rely on the 30-day STALE backstop to revisit it with `/refresh <track>`.
- **If an authoritative URL exists (`Page:` line in `syllabus.md`, else the URL in `Reference:`):**
  1. Fetch the official landing page or source URL.
  2. Compare what the page links or publishes now with the `syllabus.md` header: source file or URL, version/edition, and date if shown.
  3. Act on the result:
     - **Same:** set `- Checked: <today>` in `syllabus.md` and tell the learner in one line ("Syllabus source still current, checked today"). Continue.
     - **Different or unclear:** tell the learner in one line what differs, then run `/refresh <track>` yourself before the first question (follow `playbooks/refresh.md`). It reports what changed and hands back to this session. A new version or edition is the exception: `/refresh` stops and waits for the learner.
     - **Fetch failed:** say so in one line, leave `Checked:` unchanged, and continue.

The quick check doesn't re-verify individual facts. That is `/refresh`'s job, and each question's facts are still verified as they are written.

## Backstop

`scripts/status.sh` marks a track `STALE` when `Checked:` (else `Retrieved or derived:`) is over 30 days old. That catches tracks not studied recently. The next study session clears an anchored track through the quick check, or `/refresh <track>` checks it now. A `Kind: book` track is cleared only by `/refresh <track>`, which re-checks its flagged facts.

# Interview tracks: prepare for one interview from a job description

An interview track is an ordinary track whose source is a job description (JD). `guidelines.md` marks it `- Kind: interview`. Every playbook that sees that line loads this file. Standard tracks never read it.

Everything below stays under the gitignored `data/<track>/`: the JD snapshot, the learner's context and any later interview material. Never copy it into tracked files, and never put the learner's personal details in web requests.

## Intake

Run by `/track-new <slug> <jd>` in place of its step 3 (settle the goal). The rest of `/track-new` runs as usual, with the changes named here.

1. **Accept any JD format.** A text or Markdown file, a PDF, a link, or text pasted into the chat. Read it whole.
2. **Never build from a partial JD.** A link fetch can fail or come back thin: a login wall, a JavaScript-rendered job board that returns only a page shell, a listing cut off before the requirements. Treat a fetch as thin when it lacks the role's responsibilities or its requirements. Then:
   - look for the real posting once (the company's own careers page, or the job board's direct posting URL), and use it if it holds the full text;
   - otherwise stop and ask the learner to paste the text or provide a PDF. Do not continue until a full JD is in hand.
3. **Freeze the snapshot.** Write the full JD text, unedited, to `data/<slug>/jd.md`, headed by its origin (file name, URL, or `pasted`) and the retrieval date. This file is the track's source from now on. It never changes, even if the posting is edited or taken down.
4. **Ask once, in one message** (skip anything the learner already gave):
   - When is the interview? (date, time and time zone)
   - How many hours can you spend preparing before then?
   - Anything the JD doesn't say: what the recruiter told you, the team, the interview format or rounds?

   This is the only time a date is asked for. It is the interview-track exception to the ASAP rule in `AGENTS.md`. Never ask again; if the learner later volunteers a change, record it.
5. **Record the answers in `guidelines.md`:** set `- Kind: interview`, fill `Interview time:`, `Prep hours:` and `Context from the learner:` in its Interview section. Set `state.md`'s target date to the interview time instead of `ASAP`.
6. **Source line.** In `syllabus.md` set `- Source: JD snapshot (jd.md); objectives self-derived (unverified)`, put the JD's origin under `Reference:` and its retrieval date under `Retrieved or derived:` and `Checked:`. Leave `Page:` empty: the freshness quick check then skips the web fetch. Facts used later in questions are still verified against authoritative sources.

`scripts/status.sh` never flags a `Kind: interview` track `STALE`: the frozen snapshot is the source, so there is nothing upstream to go stale.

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
   - Optionally, your resume (a file, PDF or pasted text). See Resume claims below.

   This is the only time a date is asked for. It is the interview-track exception to the ASAP rule in `AGENTS.md`. Never ask again; if the learner later volunteers a change, record it.
5. **Record the answers in `guidelines.md`:** set `- Kind: interview`, fill `Interview time:`, `Prep hours:` and `Context from the learner:` in its Interview section. Set `state.md`'s target date to the interview time instead of `ASAP`.
6. **Source line.** In `syllabus.md` set `- Source: JD snapshot (jd.md); objectives self-derived (unverified)`, put the JD's origin under `Reference:` and its retrieval date under `Retrieved or derived:` and `Checked:`. Leave `Page:` empty: the freshness quick check then skips the web fetch. Facts used later in questions are still verified against authoritative sources.

`scripts/status.sh` never flags a `Kind: interview` track `STALE`: the frozen snapshot is the source, so there is nothing upstream to go stale.

## Resume claims

A resume is optional. If the learner gives one (a file, a PDF or pasted text) at intake or later, save its full text, unedited, to `data/<slug>/resume.md`, headed by its origin and the date received. Like the JD, it stays under `data/` and never goes into tracked files or web requests.

A resume is a sales document, so treat every line as a **claim to verify, never as evidence**. Knowledge fades after the work is done, and years of experience do not prove depth. A claimed skill starts `unseen` like any other objective and is never skipped, inferred or marked `holding` because the resume names it.

- **Keep only claims an interviewer would ask about for this role.** A claim is relevant when it overlaps the JD's skill clusters or the learner's context. Leave out the rest (unrelated stacks, old roles, hobbies) without listing them.
- **Make them an area.** The relevant claims become a `Resume claims` area in `syllabus.md`, one objective per claim, written as what an interviewer would test ("explain how the Kafka consumer-group rebalancing you ran in production works, and when it goes wrong"), not as the resume's wording. If a claim duplicates a JD objective, keep the JD objective and note the claim on it instead of adding a row.
- **Weight by exposure.** Order and weight the claims by how likely an interviewer is to dig into them: headline claims, recent roles, quantified results and anything the JD also asks for first; passing mentions last.
- **Set each claim's bar** from how it is worded (see the depth ladder).
- **Judge depth on the quality of the answers, never on years listed.** Probing looks for two things: knowledge that has faded since the work was done, and claims bigger than the depth the learner can show.

**No resume:** there is no `Resume claims` area and no claim bars. Every JD objective takes the bar its JD wording implies, and everything else (probing, the overclaim flag on JD items, risks to frame) works from probing alone.

## Depth ladder

Every objective on an interview track is measured on one ladder:

| Level | The learner can |
|---|---|
| 1 | Define it: what it is, in a sentence |
| 2 | Explain how it works: the mechanism, not just the name |
| 3 | Weigh trade-offs: when to choose it, when not to, and what to use instead |
| 4 | Handle failure modes, scale and operations: what breaks, how it is detected and fixed, how it behaves under load |

**Bars.** Each objective has a required level:

- **Level 4** for senior or extensive claims ("led", "designed", "owned", "expert in", "N years of", a headline skill) and for core JD items at the seniority the JD implies for senior roles.
- **Level 2** for "familiarity with", "exposure to", "nice to have" and passing mentions.
- **Level 3** for everything in between (a plain "experience with X", core items for mid-level roles).

When unsure between two bars, take the higher one for resume claims (an interviewer will push on what the learner said) and the lower one for JD items.

**Ledger.** On interview tracks the `layers` column holds the highest ladder level demonstrated, written `L0` to `L4` (`L0`: not even a definition shown). The required bar and any flag go at the start of the last cell, for example `bar L4 · OVERCLAIM · F: ... C: ...`. No other column changes.

**Overclaim risk.** An objective whose demonstrated level stops below its bar is flagged `OVERCLAIM` in the ledger. The flag clears only when a later session demonstrates the bar. For each flagged item, offer the learner the choice:

- **shore it up** with `/drill`, if the prep time allows; or
- **soften how they talk about it:** give honest wording that matches what they can show ("I used it day to day; the cluster operations were owned by another team"), and have them say it once.

Never suggest editing the resume. It has already been sent; the advice is only about how to talk about it.

## Risks to frame

Some JD items only lived experience can cover: "5+ years running X in production", "has scaled a team from 3 to 15", "shipped a product used by millions". They cannot be studied into existence, so never teach or test them as objectives and never invent experience for the learner.

List them instead as **risks to frame** in `notes.md` under a `## Risks to frame` heading, one line each: the JD line, the honest gap, and the wording the learner will use (adjacent experience that is real, and what they would do to close the gap). Overclaims the learner chose to soften join the same list. A risk counts as framed once the learner has said its wording aloud (or typed it) once in a session.

## Gap scan (/probe)

On an interview track, `/probe` is a **fast multiple-choice gap scan**, not a slow bracket of every objective. It finds gaps in minutes so the remaining prep time goes to repair and mock rounds.

- **Scope:** the core JD items and the `Resume claims` area, highest weight first. Adjacent items only if time is left. Risks to frame are never probed.
- **Start from the current baseline.** Read the ledger first and skip rows that already show their bar. A re-run resumes where the ledger stands; it never starts over.
- **One question per objective where possible**, pitched at its bar. Correct and confident: record that level and move on. Wrong, hesitant or "I don't know": ask one question a level lower to find the level actually held, then move on. Never more than two questions per objective.
- **Resume claims are probed as claims:** pitch the first question at the claim's bar, not below it, so an overclaim shows straight away.
- **Record** in the ledger as in a normal probe, but with ladder levels in `layers`, the bar and any `OVERCLAIM` flag in the last cell, and a `gap` note where the learner showed nothing. The probe's other rules (no teaching, verdict only, misses to the bank, checkpoints) still apply.
- **Conclude** with the map grouped as gaps, overclaims and held, and put the top gaps and overclaims in the drill queue, core items first.

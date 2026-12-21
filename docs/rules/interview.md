# Interview tracks: prepare for one interview from a job description

An interview track is an ordinary track whose source is a job description (JD). `guidelines.md` marks it `- Kind: interview`. Every playbook that sees that line reads the sections of this file it names. Standard tracks never read it.

**Read by section, never whole.** Each pointer names its `## ` headings. Slice each one out, for example `sed -n '/^## Mock round/,/^## /p' docs/rules/interview.md`. Read `## JD judgement defaults` with any section that uses a default by name.

Everything below stays under the gitignored `data/<track>/`: the JD snapshot, the learner's context and any later interview material. Never copy it into tracked files, and never put the learner's personal details in web requests.

## Intake

Run by `/track-new <slug> <jd>` in place of its step 3 (settle the goal). The rest of `/track-new` runs as usual, with the changes named here.

1. **Accept any JD format.** A text or Markdown file, a PDF, a link, or text pasted into the chat. Read it whole.
2. **Never build from a partial JD.** A link fetch can fail or come back thin: a login wall, a JavaScript-rendered job board that returns only a page shell, a listing cut off before the requirements. Treat a fetch as thin when it lacks the role's responsibilities or its requirements. A summary or paraphrase is thin too, even a complete-looking one: a search snippet, an aggregator's rewrite, or a fetch tool that returns its own summary. The snapshot must be the posting's own text. On a JavaScript-rendered page, judge the rendered text, not the HTML size; if the page's raw HTML embeds the posting itself (for example a JSON field holding the description), that is the posting's own text and the fetch is not thin. Then:
   - look for the real posting once (the company's own careers page, or the job board's direct posting URL), and use it if it holds the full text;
   - otherwise stop and ask the learner to paste the text or provide a PDF. Do not continue until a full JD is in hand.
3. **Freeze the snapshot.** Write the full JD text, unedited, to `data/<slug>/jd.md`, headed by its origin (file name, URL, or `pasted`, plus where on the page the text came from if not its visible text) and the retrieval date. Converting HTML to plain text is not editing; keep link targets inline and note any dropped images or video. This file is the track's source from now on. It never changes, even if the posting is edited or taken down.
   Right after freezing, set `- Kind: interview` in `guidelines.md`, and in `state.md` put `Intake: waiting on interview time and prep hours` under `## Readiness verdict` and `answer the intake questions for <slug>` under `## Next action`. Then a session that ends before the answers still shows the track as an interview track, not a standard one with placeholders.
4. **Ask once, in one message** (skip anything the learner already gave):
   - When is the interview? (date, time and time zone)
   - How many hours can you spend preparing before then?
   - Anything the JD doesn't say: what the recruiter told you, the team, the interview format or rounds?
   - Optionally, your resume (a file, PDF or pasted text). See Resume claims below.

   This is the only time a date is asked for. It is the interview-track exception to the ASAP rule in `AGENTS.md`. Never ask again; if the learner later volunteers a change, record it.
5. **Record the answers in `guidelines.md`:** set `- Kind: interview`, fill `Interview time:`, `Prep hours:` and `Context from the learner:` in its Interview section, and pick `Mode:` per Modes. In `state.md`, set the target date to the interview time instead of `ASAP`. Seed the verdict line with the Done progress line (see Done). Set the next action from the mode (see Modes), not `/probe`. These override `/track-new` step 7.
6. **Source line.** In `syllabus.md` set `- Source: JD snapshot (jd.md); objectives self-derived (unverified)`, put the JD's origin under `Reference:` and its retrieval date under `Retrieved or derived:` and `Checked:`. Leave `Page:` empty: the freshness quick check then skips the web fetch. Facts used later in questions are still verified against authoritative sources.

`scripts/status.sh` never flags a `Kind: interview` track `STALE`: the frozen snapshot is the source, so there is nothing upstream to go stale.

## JD judgement defaults

Starting values for the sections below (JD judgement, gap scan, mock rounds, drill repair and modes). Tune them here. The sections refer to them by name and never restate the numbers.

| Name | Default | Used by |
|---|---|---|
| Core weight | ×3 | Tiering, syllabus weights |
| Adjacent weight | ×1 | Tiering, syllabus weights |
| Noise weight | 0 (left out) | Tiering |
| Research source cap | about 3 primary sources | Company research |
| Syllabus budget | about 4 objectives per prep hour | Syllabus budget |
| Gap-scan question cap | at most 2 per objective | Gap scan |
| Multiple-choice ceiling | L2: a multiple-choice answer never records above it | Gap scan |
| Mock block size | about 4–6 questions | Mock round |
| Follow-up cap | at most 2 per question | Mock round, Drill repair |
| Strong-answer length | 2–4 lines | Mock round |
| Drill warm-up | up to 2 bank items | Drill repair |
| Drill retest | 2–3 fresh open questions | Drill repair |
| Cram cut-off | interview within about 24h, or under about 3 prep hours | Modes |
| Steady cut-off | interview a week or more away (and prep hours at or above the Cram cut-off) | Modes |
| Cram sprint count | 1–2 sprints | Modes |
| Cram mock length | about 45–60 min per mock round | Modes |

## Company research

Runs automatically during `/track-new`, after intake and before tiering, whenever the JD or the learner's context names a company. Never ask permission for it.

- **Capped.** Read at most the research source cap of primary sources: the company's engineering blog, its stack or careers-tech page, its public repositories, or talks by its engineers. Skip aggregators, reviews and salary sites.
- **Engineering signal only.** Look for what the team actually builds and runs. Ignore culture, funding, salary and news.
- **Cited.** Every finding carries its source URL and date. Keep the findings in `data/<slug>/jd.md` under a `## Research` heading below the frozen JD text.
- **Re-tier only.** A finding can move a JD item between tiers or pick an anchor tool. It never adds an area: anything new it suggests is listed at the gate as a proposal, and enters the syllabus only if the learner approves it.
- **Private.** Search with the company and technology names only, never the learner's name or other personal details.
- **Nothing useful, or no company named:** say so in one line and continue with the JD and the learner's context. Never stall setup on research.

## Tiering

Run in place of `/track-new` step 4 (build the syllabus). Split the JD into items (one requirement, responsibility or tool mention each) and put every item in exactly one tier:

| Tier | Meaning | Weight |
|---|---|---|
| **core** | Defines the role; an interviewer for this job will certainly probe it | core weight |
| **adjacent** | Plausibly asked, supports the core, but not what the role is about | adjacent weight |
| **noise** | Wishlist, boilerplate, or nothing an interview would test | noise weight |

Judge each item on these signals, never on the JD's own "required" or "nice to have" labels, which are routinely inflated:

- **Fit with the title and seniority.** Does a person in this role, at this level, need it every week?
- **Repetition and order.** Items named more than once, or in the opening responsibilities, weigh more than items at the end of a long list.
- **Specificity.** A concrete skill tied to the team's work ("design idempotent event consumers") outranks a generic mention ("experience with messaging").
- **Coherence.** Items that fit the story the rest of the JD tells outrank outliers. A lone item that fits nothing else is usually noise.
- **The learner's context and research findings,** which override the JD text where they disagree.

**Inflation verdict.** Once every item is tiered, write one line for the whole JD to `JD inflation verdict:` in `guidelines.md`, for example "14 tools listed, about 5 carry the role" or "tight JD, little noise".

## Yield filter

Keep only what an interviewer asks about **conceptually**: what it is, why it works, trade-offs and when not to use it, failure modes, and design and debugging reasoning. Rewrite each kept item as such an objective, pitched at the seniority the JD implies.

**Dropped as low-yield**, even for tools central to the role:

- library syntax, API signatures, method names;
- command-line flags, config keys, default values;
- "write the X code" or "implement Y in Z" content (coding rounds are out of scope);
- narrowly targeted questions about one tool's quirks. Some interviewers ask them; the learner accepts that risk on purpose rather than spend prep time on it.

**Tool lists collapse into concepts.** Group listed tools by the job they share (for example several stream processors become "partitioned log and consumer groups", "exactly-once and idempotency", "backpressure"). Each group becomes one or a few concept objectives. Pick one **anchor tool** per group, preferring what research or the learner's context says the team uses, else the JD's first-named tool. The anchor is vocabulary only: questions may set a scenario in it, but never test its API, syntax or configuration. Record the anchor in the objective's key-concepts line (`anchor: <tool>`).

**Soft and vague lines.** Drop soft and behavioural lines ("strong communicator", "ownership mindset", "team player") silently: they don't appear at the gate. When a vague line hides a testable skill ("comfortable with ambiguity in distributed systems", "cares about reliability"), turn it into a concrete objective (for example "can explain how to set and defend an SLO and error budget") and tier it like any other item.

## Syllabus budget

The syllabus holds at most prep hours × the syllabus budget objectives (round down, minimum 1). Fill it core first, highest-signal items first, then adjacent. Core and adjacent items that don't fit go to "Cut for time", never silently away. If core alone overflows the budget, say so at the gate: the learner can add hours, cut, or accept the overflow.

**Syllabus shape.** Areas are the JD's skill clusters (collapsed tool groups count as one cluster). Each objective's weight is its tier weight; an area's weight is its objectives' weights summed and expressed as a share of the total, so core-heavy areas dominate. Note each objective's tier in its key-concepts line (`core` or `adj`).

## Approval gate

This replaces `/track-new`'s approval gate for interview tracks. Show it once, in one message, before writing `syllabus.md` or seeding the ledger:

1. **Inflation verdict** (one line).
2. **Research findings,** each with its citation, and any proposed new areas (not yet in the syllabus). Or the one line saying research found nothing useful or no company was named.
3. **Core** and **Adjacent:** the proposed areas with weights, and their objectives, each with a one-line reason for its tier.
4. **Anchors:** one per collapsed tool group, with the tools it stands for.
5. **Filtered out** (noise and low-yield items), each with a one-line reason.
6. **Cut for time** (core or adjacent items over the budget), each with a one-line reason.

The learner can restore, demote, promote, cut or re-anchor any item, or approve a proposed area. Their corrections always override the agent's judgement. Apply them, then write the syllabus (marked self-derived and unverified, per Intake step 6) and continue with `/track-new` step 5. Skip the gate only if the learner has already approved the draft or asked not to be asked.

## Resume claims

A resume is optional. If the learner gives one (a file, a PDF or pasted text) at intake or later, save its full text, unedited, to `data/<slug>/resume.md`, headed by its origin and the date received. Like the JD, it stays under `data/` and never goes into tracked files or web requests.

A resume is a sales document, so treat every line as a **claim to verify, never as evidence**. Knowledge fades after the work is done, and years of experience do not prove depth. A claimed skill starts `unseen` like any other objective and is never skipped, inferred or marked `holding` because the resume names it.

- **Keep only claims an interviewer would ask about for this role.** A claim is relevant when it overlaps the JD's skill clusters or the learner's context. Leave out the rest (unrelated stacks, old roles, hobbies) without listing them.
- **Make them an area.** The relevant claims become a `Resume claims` area in `syllabus.md`, one objective per claim, written as what an interviewer would test ("explain how the Kafka consumer-group rebalancing you ran in production works, and when it goes wrong"), not as the resume's wording. If a claim duplicates a JD objective, keep the JD objective and note the claim on it (`claim: <resume line>` in its key-concepts line) instead of adding a row.
- **Tier them like any other item.** A claim that touches the role's core concepts is **core**. Any other relevant claim is **adjacent**. Each takes its tier weight, counts toward the Done totals, and uses up the syllabus budget like any JD objective. Claims that don't fit the budget go to "Cut for time" at the gate.
- **Order by exposure within a tier.** Headline claims, recent roles, quantified results and anything the JD also asks for come first. Passing mentions come last.
- **Set each claim's bar** from how it is worded (see the depth ladder).
- **Judge depth on the quality of the answers, never on years listed.** Probing looks for two things: knowledge that has faded since the work was done, and claims bigger than the depth the learner can show.

**No resume:** there is no `Resume claims` area and no claim bars. Every JD objective takes the bar its JD wording implies. Overclaims can then come only from claims the learner states themselves (see Depth ladder).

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

**Overclaim risk.** `OVERCLAIM` applies only to a row backed by a claim. A claim is a resume line (a `Resume claims` row, or a JD row with a `claim:` note), or a claim the learner made themselves (in their context, or in an answer). A claim-backed row whose demonstrated level stops below its bar is flagged `OVERCLAIM` in the ledger. A JD-only row below its bar is never an overclaim: it is a gap or shaky on the talkability map.

Every overclaim joins the risks to frame (see Risks to frame). For each one, offer the learner the choice:

- **shore it up** with `/drill`, if the prep time allows; or
- **soften how they talk about it:** give honest wording that matches what they can show ("I used it day to day; the cluster operations were owned by another team"), and have them say it once.

The flag clears only when a later session demonstrates the bar on a fresh question.

Never suggest editing the resume. It has already been sent; the advice is only about how to talk about it.

## Risks to frame

Some JD items only lived experience can cover: "5+ years running X in production", "has scaled a team from 3 to 15", "shipped a product used by millions". They cannot be studied into existence, so never teach or test them as objectives and never invent experience for the learner.

List them instead as **risks to frame** in `notes.md` under a `## Risks to frame` heading. Write one line each: the JD line, the honest gap, and the wording the learner will use (adjacent experience that is real, and what they would do to close the gap).

Every `OVERCLAIM` joins the same list when it is flagged, with the claim, the level shown and the bar. Its honest wording is added when the learner chooses to soften it.

A risk counts as framed once the learner has said its wording aloud (or typed it) once in a session. Mark it `framed YYYY-MM-DD` at the end of its line. An overclaim whose flag later clears counts as framed too: mark it `framed YYYY-MM-DD (cleared)`.

## Gap scan (/probe)

On an interview track, `/probe` is a **fast multiple-choice gap scan**, not a slow bracket of every objective. It finds gaps in minutes so the remaining prep time goes to repair and mock rounds.

- **Scope:** the core JD items and the `Resume claims` area, highest weight first. Adjacent items only if time is left. Risks to frame are never probed.
- **Start from the current baseline.** Read the ledger first and skip rows that already show their bar. A re-run resumes where the ledger stands; it never starts over.
- **Depth is capped.** A multiple-choice answer shows recognition, not depth. It never records a level above the multiple-choice ceiling. Higher levels are shown only by open answers, in a mock round or a drill retest.
- **One question per objective where possible**, pitched at its bar or the multiple-choice ceiling, whichever is lower. Correct from knowledge (`playbooks/probe.md`, section 5; confidence of 70% or more when the learner gave no reason): record that level and move on. Wrong, guessed, partial or "I don't know": ask one question a level lower to find the level actually held, then move on. Stay within the gap-scan question cap; a `cued` question doesn't count towards it.
- **Resume claims are probed as claims:** frame the question in the claim's own terms ("You ran X in production. Which of these ..."), so a miss shows the overclaim straight away.
- **Record** in the ledger as in a normal probe, but with ladder levels in `layers`, the bar in the last cell, and a `gap` note where the learner showed nothing. Flag `OVERCLAIM` only on a claim-backed row that missed or was guessed, right guesses included. A correct answer capped below a higher bar is not an overclaim: the bar is still to be shown in a mock. The probe's other rules (no teaching, verdict only, misses to the bank, checkpoints) still apply.
- **Conclude** with the map grouped as gaps, overclaims and held, and put the top gaps and overclaims in the drill queue, core items first.

## Mock round (/quiz)

On an interview track, `/quiz` is a **mock interview round**, whatever scope or mode is given (say so once if the learner asked for `full` or a count). It replaces `/quiz`'s steps 2 to 6; its freshness check, context loading and write-back discipline still apply.

**Persona.** Play the interviewer for this role at the seniority the JD implies, in the format the learner's context describes (for example a system-design round or a technical deep dive). Stay in role for the whole block: no teaching, no hints, no praise or correction.

**Pick the questions.** One block holds the mock block size of questions. Choose objectives by weight × gap from the ledger: core items and `Resume claims` first, then rows with an `OVERCLAIM` flag or a `gap` note, then adjacent items; skip rows shown at their bar in the latest mock that covered them unless there is nothing else. Interleave areas. Every question is new: **mock rounds never take questions from the bank**, like full assessments. Use a fresh scenario for each question. Never reuse a scenario that the gap scan, a debrief, a drill or an exercise has already asked or explained, or the answer becomes recall. Risks to frame are not asked as questions.

**Each question** is open, the way an interviewer asks it: a short scenario or prompt with no options ("You're seeing consumer lag climb on one partition only. Walk me through it."). Pitch it at the objective's bar, and ask resume claims as claims ("You mention running X in production. How did you ..."). Anchor tools may set the scene, never be tested for API, syntax or configuration. Verify every fact the strong answer depends on before asking. Write the key to `data/<track>/.session/key.md` first: objective ID, bar, what a strong answer includes at each ladder level, and the likely overclaim tells.

**Follow-ups are the depth-ladder test.** After each answer, ask at most the follow-up cap of follow-ups, each one rung up the ladder from what the answer showed ("What happens when that node dies mid-write?", "When would you not use it?"). Stop early once the bar is shown or the answer has clearly topped out. A follow-up is a new probe, never a hint.

**No verdicts mid-block.** The turn format's verdict slot stays empty for the whole block: each turn is just the next question or follow-up. Do not say `Correct.` or `Incorrect.`, and do not signal it any other way.

**No confidence %.** A real interviewer doesn't ask for one, so a mock doesn't either. Read hedging, self-correction and bluffing in the answer as the calibration evidence instead.

Answers may be spoken or rough: read them per `docs/rules/voice-input.md`. Record each answer and the level it reached in `.session/answers.md` as it arrives.

**Debrief** after the block, in one message. If it gives away the idea of an objective in an open exercise, record it first, per `## Open exercise lines` in `AGENTS.md`. Per question:

- the objective, its bar and the **level reached** (`L0`–`L4`);
- **what a strong answer would have included**, at the bar, within the strong-answer length;
- the **overclaims shown**: places the answer claimed more than it could support, or a level below the bar on a claim-backed row.

Then the overall picture in one line (questions at or above bar), and the top gaps and overclaims to drill. Add each new overclaim to the risks to frame, and offer the choice from Depth ladder (shore it up or soften the wording).

**Record.** After the debrief, before anything else:

- **`assessments.md`:** append one row per mock round. Fill its columns like this:
  - `#`: `M` plus the mock number (`M1`, `M2`, ...).
  - `Qs`: the question count.
  - `score %`: the share of questions at or above bar.
  - `weakest area (%)`: the area with the lowest share.
  - `conf. calibration`: the overclaims and bluffs seen.
  - `notes`: `mock:`, then each objective covered with its level and bar (`mock: 2.1 L3/L4, 4.2 L2/L2, R.1 L1/L4 OVERCLAIM`).
- **ledger:** `layers` takes the highest level reached (raise only on what this round showed; a lower showing on a row recorded higher lowers it and notes the fade), and the bar and `OVERCLAIM` flag lead the last cell, per Depth ladder.
- **bank:** every question below its bar, or bluffed, goes to `bank.md` with its stem, the follow-ups asked, the strong-answer key and the objective IDs (no options; open items are re-asked only as `/drill` warm-ups, never in a mock).
- **state.md:** the top gaps and overclaims into the drill queue, core first; next action `/drill`.

A mock round is a measurement: no retests in the same session. Run another block only if the learner asks.

## Drill repair (/drill)

On an interview track, `/drill` repairs one gap or overclaim from the drill queue with the normal teaching doctrine, then **retests it with open questions** instead of multiple choice:

- **Target:** the bar from the ledger, not just the level that broke. For an overclaim the learner chose to soften, skip teaching: practise the honest wording once and add it to Risks to frame.
- **Warm-up:** the drill warm-up count of bank items for the objective, asked open as stored. In Cram, an item banked earlier the same day is eligible. This relaxes the earlier-date rule in `docs/rules/question-bank.md`. An item is still never re-asked in the session that banked it.
- **Retest** (replaces the multiple-choice retest): the drill retest count of fresh open questions in the mock style, each with at most the follow-up cap of follow-ups climbing to the bar. Verdicts are allowed here, after each question concludes: this is practice, not a mock.
- **Write back:** the level shown goes in `layers`; clear `OVERCLAIM` only when the bar is shown on a fresh question. A repaired row still needs a later mock at its bar before it counts as held there.

## Modes

The mode sets the order of sessions for the time left. Every mode **starts from the current ledger baseline**: picking, switching or restarting a mode never resets the ledger, the bank or the mock rows; it only changes what comes next.

**Pick** the mode from the interview time and prep hours, using the cut-offs in the defaults table: **Cram** if either Cram cut-off is met, **Steady** if the Steady cut-off is met, else **Sprint** (a few days). Write it to `Mode:` in `guidelines.md` and **announce it** in one line with the reason ("Cram: interview in 20h").

Pick it at the end of `/track-new`. Pick it again at the start of a later session in two cases: the time left now falls in a shorter mode, or the learner has volunteered a new interview time or prep hours. A re-pick is never silent: announce the new mode and its reason before anything else in the session.

**Switch** whenever the learner asks: record the new mode, announce it, and continue from the baseline.

- **Cram:** the Cram sprint count of sprints. Each sprint is a mock round (`/quiz`) of about the Cram mock length, then a debrief that patches **only core gaps** (a short `/drill` on the top core gap or overclaim) and practises the wording of the risks to frame. No `/sandbox`. No broad gap scan unless the ledger is still all `unseen` and the learner wants one: the first mock is the measurement.
- **Sprint:** a short gap scan (`/probe`) first, then cycles of mock round → targeted `/drill` on that round's gaps → next mock round. Each later round picks the previous round's below-bar objectives first, on fresh questions, before anything else by weight × gap.
- **Steady:** the normal `/probe` → `/drill` → `/quiz` loop, with every interview rule above on top (gap scan, mock rounds, open-question retests).

Set `state.md`'s next action from the mode.

## Talkability map

The interview-track view of where the learner stands, built from the ledger and the mock rows in `assessments.md`. Each objective is:

- **solid:** at its bar in the latest mock round that covered it, the ledger's `layers` still hold it there, and its `status` hasn't since become `shaky` or `drill`;
- **shaky:** one level below its bar, at its bar only outside a mock (gap scan, drill, exercise or teach-back), at its bar now although its latest mock showed less, or shown at its bar in its latest mock when its `status` has since become `shaky` or `drill`;
- **gap:** `unseen`, a `gap` note, or two or more levels below its bar.

An area is **gap** if any core objective in it is a gap, **solid** if every objective in it is solid, else **shaky**. The map lists each area with its mark and, beside it, the objectives that are gaps or carry `OVERCLAIM`. Below the map, list the **risks to frame** from `notes.md`, each marked framed or not yet.

On interview tracks the map takes the place of `state.md`'s Readiness (by area) table. Its columns are Area, Tier weight, Mark, and Gaps and overclaims. `/status` shows the map with the risks to frame and the verdict line, in place of the full-assessment verdict and its blockers.

## Done

On interview tracks the Done rules replace the READY / CLOSE / NOT READY verdict of `docs/rules/readiness.md`. **Done** is set only when all three hold:

1. for every core objective, the latest mock row in `assessments.md` that covers it shows it at or above its bar, and the ledger's `layers` still hold it there, whatever its `status`;
2. no adjacent objective is a gap on the talkability map;
3. every risk to frame is framed, overclaims included (marked `framed YYYY-MM-DD` at the end of its line in `notes.md`; see Risks to frame).

Done is computed from those records only. **There is no manual override:** if the learner asks to be marked done, show what is still missing instead. If a later mock drops a core objective below its bar before the interview, Done goes back to the progress line.

**Verdict line.** Keep the `## Readiness verdict` heading in `state.md`; the line below it is one of:

- the progress line: `Done: <core at bar in a mock>/<core total> core · <n> adjacent gaps · <framed>/<total> risks framed · interview in <time left> (<interview time>)`, for example `Done: 9/12 core · 0 adjacent gaps · 2/3 risks framed · interview in 18h (2026-12-12 10:00)`. Time left is in hours under 48h, else in days. The absolute interview time is always there, so the line can't mislead once that time has passed;
- `Done`, once all three criteria hold;
- `Closed — not done: <remaining gaps>`, once the interview time has passed without Done, for example `Closed — not done: 3/12 core below bar (2.1, 4.2, R.1) · 1 risk not framed`.

**When to write it.** Recompute and write it at the end of every `/probe`, `/quiz`, `/drill`, `/sandbox`, `/teach-back` and `/refresh` on an interview track. Print it as the last line of the reply wherever a standard track prints its readiness verdict.

**Closing.** The first writing command run after the interview time writes `Closed — not done` before anything else, unless the track is already `Done`. It also sets the next action to `none: interview passed; delete data/<track>/ when finished` and recommends no more sessions. Keep the lines named in `## Open exercise lines` of `AGENTS.md`: while something still bills, the next action is `/sandbox <track>` to remove it, then delete the folder. Once closed, the track stays closed. A track that reached Done keeps `Done`.

**`/status` never writes.** It recomputes the line. If the interview time has passed and the track isn't `Done`, it shows `Closed — not done`, even though `state.md` still holds the progress line.

## Sandbox (/sandbox)

On an interview track, an exercise prepares the learner to talk about something they have done. The interview still tests the talking.

- **When:** in Sprint or Steady, if the prep hours left cover the exercise and a mock round after it. Never in Cram: say so and recommend the mode's next session. If an exercise is already open in Cram, or the track is closed, only close it: finish the explanation if every check has passed, otherwise offer to abandon it. Teardown always runs.
- **What:** objectives that passed the Yield filter, pitched at their bar. Never a rehearsal of a live-coding round or a take-home. Syntax, flags and configuration are free help and are never judged. An exercise is not lived experience, so it never frames a risk or backs a claim to have run something in production.
- **Level:** passing checks shows no ladder level. Explaining does. Ask the explanation questions open, and climb towards the bar with at most the follow-up cap of follow-ups per question.
- **Ledger:** judge `status` from the closing table in `playbooks/sandbox.md`, but `layers` holds `L0` to `L4`, so write the highest level explained in place of Composition. In the table's first two rows it can raise the level; in the last two the level stays as it was. An exercise never lowers a level and never clears `OVERCLAIM`: that takes a fresh question. Keep the bar and any flag at the start of the last cell, with the `hands-on` date after them.
- **Done:** only mock rounds count. Write no row in `assessments.md`, not even an `S` row. An objective shown only in an exercise is at most shaky on the talkability map. The next action is usually a mock round, on a different scenario.

## Teach-back (/teach-back)

On an interview track, a teach-back has the learner explain a topic to a newcomer. A mock round still tests them under pressure.

- **When:** in Sprint or Steady. Never in Cram, and never once the track is closed: say so and recommend what `## Modes` recommends (in Cram, a mock round). If a `.teach-back/` folder is left over in either, only close it: offer the debrief on what was covered.
- **Key:** follow the depth ladder up to the objective's bar and no higher. Give the twin and every edge case the ladder level of the idea it tests (the twin sits at L3, or at the bar if that is lower), and every essential point one too, with at least one point per level up to the bar.
- **Level explained:** the highest level N such that every item at N or below has landed (`## 4. The student` of the playbook defines landing). Leave out `unclear` items and edge cases that were never put. A level with nothing left isn't shown, and neither is any level above it. If the level explained is below the bar only because of `unclear` items, that leaves the status unchanged, unless one of the last four rows of the result table applies. No level above the bar can be shown, as the key has none.
- **Ledger:** `layers` becomes the higher of the recorded level and the level explained, written `L0` to `L4`. This bullet replaces the playbook's layer crediting here, so a `bare`, `missing` or `wrong` point above the level explained doesn't withhold it, while `status` still follows the result table. With `Raises: no`, no level and no status goes up. A teach-back never lowers a level, even when the status drops. `status` follows the playbook's result table, judged against the bar: the key stops at the bar, so only an explanation held up to it is explained well and can give `holding`, and every other row applies as written. Keep the bar and any flag at the start of the last cell, with `teach-back YYYY-MM-DD` after them.
  - An L2 explanation on a row recorded at L3 leaves `layers` at L3.
  - An L2 explanation on an L4-bar row recorded at L1 raises `layers` to L2. The row isn't `holding`: the L3 and L4 points aren't landed, so no row of the table gives it.
- **Done:** Only mock rounds count towards the core objectives, so a teach-back never changes the core count on the verdict line, even when the row goes to `shaky` or `drill`. The talkability map shows such a row as shaky. A raised level can close an adjacent gap, as an exercise can. Write no row in `assessments.md`. A row shown only here is at most shaky on the talkability map. A teach-back never clears `OVERCLAIM`: that takes a fresh question.
- **After it:** recompute the verdict line per `## Done` and print it last. The next action is `/drill <track> <id>` for a gap. With no gap, keep the one already there unless it was about this row or an edge case `failed`: then a mock round on a different scenario, as `## Modes` sets. After a leftover folder is debriefed, the ledger is still written. In Cram the next action is the one `## Modes` sets; on a closed track it is the one `## Done` sets (`none: interview passed; ...`), never overwritten.

## Refresh (/refresh)

On an interview track, `/refresh` **never touches the JD snapshot**: `jd.md` is not re-fetched, diffed or rewritten, even if the posting has changed or gone (steps 2 to 5 are skipped, and the syllabus changes only through the learner). It still runs step 6 on the **fact sources** behind questions, notes and bank keys: re-verify Open flags and stale `Verified:` dates against authoritative sources, then write back per step 7 (`Checked:` set to today) and recompute the verdict line per Done.

## Out of scope

Say plainly that these are out of scope when the learner asks for them, and point them elsewhere; never improvise them:

- behavioural or STAR rounds, DSA and live-coding rounds, take-home assignments (a `/sandbox` exercise is practice for explaining a concept, not for these);
- teaching or inventing lived experience (those items are risks to frame only);
- library syntax, API signatures, config trivia and narrowly targeted tooling questions (a risk accepted on purpose; see Yield filter);
- several interview rounds for the same role: one JD is one track;
- a pre-interview brief document (`notes.md` and the risks to frame cover it);
- a post-interview debrief;
- resume editing advice;
- salary, negotiation, or company research beyond engineering signal;
- a manual override for Done;
- an archive or lifecycle step after the interview: delete the track folder.

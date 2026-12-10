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

## JD judgement defaults

Starting values for the JD judgement sections below. Tune them here; the sections refer to them by name and never restate the numbers.

| Name | Default | Used by |
|---|---|---|
| Core weight | ×3 | Tiering, syllabus weights |
| Adjacent weight | ×1 | Tiering, syllabus weights |
| Noise weight | 0 (left out) | Tiering |
| Research source cap | about 3 primary sources | Company research |
| Syllabus budget | about 4 objectives per prep hour | Syllabus budget |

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

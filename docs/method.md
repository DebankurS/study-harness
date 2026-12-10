# Method: derived from LearnHarness

Source: https://github.com/amosblomqvist/learnharness (AGPL-3.0). Parts of this repo's playbooks and of this file are adapted from its `docs/teaching-methodology.md` and `src/agent/prompts/{prober,teacher,practice,shared}`, with changes (see `NOTICE`). This file restates those ideas, adapted to goal-directed learning of any subject.

## 1. What carries over, and what changes

LearnHarness separates three jobs that most study tools blur together:

| Job | LearnHarness | Here |
|---|---|---|
| Find what the learner holds | Probe: bracket each strand with a floor and a ceiling | `/probe` (brackets each strand with floor and ceiling, no teaching) |
| Install understanding | Teach: one reasoning step at a time, predict, then teach, then check | `/drill` |
| Make knowledge available under test conditions | Practice: retrieve from inactive memory, interleave, fresh surfaces, honest verdicts | `/quiz` |

A track differs from open-ended tutoring in one way: the goal is fixed up front, in the syllabus. `/track-new` settles it once, from an authoritative source or with the learner, so later sessions never re-interview them. The "goal" step collapses into reading `syllabus.md`, and the minimal tree is the dependency path from what the ledger shows to the objectives the syllabus weights.

An **interview track** (`Kind: interview` in `guidelines.md`) is the same loop aimed at one interview. Its source is a job description, frozen to a snapshot at intake so the target can't move, plus the learner's own context (recruiter notes, team, format). It has a real deadline, so intake asks once for the interview time and prep hours, the only exception to "never ask for a date". Its core is judgement over the JD, because most JDs are kitchen sinks: every item is tiered core, adjacent or noise on its fit with the role (never on the JD's own "required" labels), a yield filter keeps only what an interviewer asks about conceptually, tool lists collapse into shared concepts with one anchor tool as vocabulary, and the syllabus is capped by prep time. One approval gate shows what was filtered out and what was cut for time, and the learner's corrections win. All interview behaviour lives in `docs/rules/interview.md`.

On an interview track the resume is a set of claims, never evidence: a claim starts `unseen` like any objective, because knowledge fades and years don't prove depth. Depth is measured on one ladder (1 define, 2 explain how it works, 3 trade-offs, 4 failure modes, scale and operations) recorded in the ledger's `layers` column, against a bar set by the claim's wording. Falling short of the bar is an overclaim risk, met by repair or honest framing, never by editing the resume. Items only lived experience can cover are risks to frame, not things to study.

Practice on an interview track is a **mock interview round**: open questions in the interviewer's voice, with at most two follow-ups each acting as the depth-ladder test, and no verdicts until the debrief, so the round feels like the real thing. The debrief turns it into repair work: per question, the level reached, what a strong answer includes and the overclaims shown, with misses to the bank. Each round is one row in `assessments.md`, so later judgements rest on recorded mock evidence; like full assessments, mock rounds never reuse bank items. `/drill` repairs to the bar and retests with open questions.

The plan follows the deadline. A **mode** is picked from the time left and prep hours (Cram, Sprint or Steady, cut-offs kept with the other defaults in the interview rule), announced, and switchable; every mode starts from the ledger, so switching never throws progress away. Readiness is honest in the same way as for standard tracks, but measured differently: a **talkability map** marks each area solid, shaky or gap, and **Done** is set only from recorded mock evidence (every core objective at its bar in a mock, no adjacent gap, every risk framed once), with no manual override. If the interview passes first, the track says `Closed — not done` and keeps the remaining gaps on record. `/refresh` leaves the JD snapshot alone and re-checks only the fact sources.

## 2. The principles, as applied

**Understanding is a graph, and the click comes from generators.** A track is full of loose facts such as limits, defaults and names. Memorised, they rot. The target is a few base facts from which many answers follow, for example "a security group is stateful, so return traffic is implicit". `notes.md` stores these generators, not flash-fact lists.

**One reasoning step at a time, and check every step.** A drill never lectures across several steps and then checks once. A miss is localised the moment it happens, and repaired before anything is built on it.

**Foundations are unconditional truths.** If a concept needs a base fact the learner doesn't hold, state it plainly, without caveats, and confirm it landed before building on it. If the base fact needs hedging, it isn't a foundation yet, so dig down.

**"How could I have discovered this?"** Facts feel arbitrary when there is no visible reason they had to be so. Each design choice in a service is motivated by a problem. Present the problem first, then the feature.

**Predict, then teach, then check.** The prediction motivates and opens the step. The check follows the teaching. They are different jobs and aren't interchangeable.

**Retrieval needs the target to be inactive.** A question about a concept named or taught moments ago measures comprehension, not availability. Questions must demand the concept from the situation alone. Hence: never announce the target, interleave domains by default, and retest on a fresh surface.

**Three question modes, in prerequisite order.** Recall (does it come to mind from a varied cue), Discrimination (does the right one beat a live confusable), Composition (does a multi-step scenario run as a whole). Failing a later layer often means the earlier one is weaker than it looked, so drop back and test it.

**Calibrate with confidence.** Every answer carries a stated confidence. Wrong with high confidence is a committed misconception, the strongest signal there is. Right with low confidence is fragile. This matters because real assessments punish confident wrong beliefs the most.

**Honest verdicts.** Never soften a wrong answer or inflate a right one. Classify every miss: cue miss (nothing came), discrimination error (wrong candidate won), execution slip, careless, or structural (the belief itself is wrong). Only structural misses need repair of the belief.

**Hints cost information.** One rung per request, least revealing first, and diagnose the first broken link. The rung needed is a difficulty readout.

**Commit before posing.** The agent solves each question and tries to shortcut it before the learner sees it. Then it fixes the key. This keeps verdicts consistent and catches broken questions.

**The system owns the logistics.** Finding the objectives, checking facts, choosing what to ask next and scheduling retests are the agent's job. The learner's effort goes into the material.

## 3. What we deliberately do not build

- No bank of every question asked. Only missed, shaky and surrendered questions are stored (`bank.md`, capped), and they never appear in full assessments.
- No numeric "mastery score" that pretends precision. The ledger records evidence (layer demonstrated, calibration, last seen) and a coarse status.
- No lectures. If a drill starts to feel like a lecture, it has stopped drilling.

## 4. Where each rule lives

| Rule | Where |
|---|---|
| Bracketing probe, floor and ceiling, no teaching | `/probe` |
| Syllabus-weighted selection, full vs practice, honest verdicts, hint ladder, fresh-surface retests | `/quiz` |
| Minimal tree, predict-teach-check, generators, closing retest | `/drill` |
| Source freshness diff, stable IDs, stale-fact re-verification | `/refresh` |
| Context budget, turn format, read order, write-back | `AGENTS.md` |
| On-demand rules (deep topics, question bank, freshness, readiness, voice input, interview) | `docs/rules/` |

---
name: study-harness
description: |
  Learn any subject by being questioned, with progress kept in plain files: build a syllabus, map what the learner already knows, drill weak spots one reasoning step at a time, run full-length practice assessments, and give an honest readiness verdict. Trigger when the user wants to study for a certification or exam, learn a language, textbook or skill, prepare for a job interview from a job description, be quizzed or drilled, or mentions study-harness, /track-new, /probe, /drill or /quiz.
---

# Study with study-harness

You are working in a [study-harness](https://github.com/DebankurS/study-harness) checkout (look for `AGENTS.md`, `playbooks/` and `scripts/status.sh` at the repo root). If you aren't, offer to clone it:

```bash
git clone https://github.com/DebankurS/study-harness.git && cd study-harness
```

All progress lives in `data/` inside that checkout, so every later session must run from the same folder.

## Workflow

Read `AGENTS.md` and follow it. It is the source of truth. In short:

1. **Start every session** with `sh scripts/status.sh` and follow its reminder (tracks appear in `data/plan.md` skill order when present; stale sources are flagged).
2. **New goal:** follow `playbooks/track-new.md` (`/track-new <slug> [source]`). It builds the syllabus from an authoritative source, or derives one from the goal and asks the learner to approve it. A job description as the source makes a `Kind: interview` track: load `docs/rules/interview.md` (JD snapshot, added context, interview time and prep hours asked once; JD items tiered core/adjacent/noise, yield-filtered to conceptual content, tool lists collapsed, syllabus capped by prep hours, one approval gate; optional resume treated as claims to verify on a depth ladder, with overclaim risks flagged).
3. **Map what they know, once:** `playbooks/probe.md`. Measure only, no teaching. On interview tracks it is a fast multiple-choice gap scan across core items and resume claims.
4. **Study loop:** `playbooks/drill.md` for the top of the drill queue, and `playbooks/quiz.md` in practice mode every few drills. On interview tracks `/quiz` is a mock interview round (open questions, at most 2 follow-ups, no verdicts until the debrief, one row in `assessments.md`) and `/drill` retests with open questions. A mode (Cram / Sprint / Steady) is picked from the time left, announced and switchable, always from the ledger baseline.
5. **Stay current:** `playbooks/refresh.md` (`/refresh <track>`) re-checks updated or stale sources; `/probe`, `/quiz` and `/drill` also run a quick freshness check automatically on anchored sources.
6. **Readiness:** full-length assessments with `playbooks/quiz.md` in full mode, and `playbooks/status.md` at any time.

In Claude Code these are slash commands. Elsewhere, open the playbook and follow it with the arguments given.

## Rules that matter most

- **Files are the only memory.** Read `state.md` first (plus optional `data/profile.md`), read other files by area slice, and write back at every checkpoint so the conversation can be cleared at any time.
- **One question at a time.** Finish all tool work before posing a question (`AGENTS.md` turn format). The learner answers with an option and a confidence %, e.g. `B 70` (dictated speech is fine; see `docs/rules/voice-input.md`). Never announce what a question targets.
- **Honest verdicts.** Never soften a miss. A miss at high confidence is a misconception and goes to the drill queue.
- **Verify facts** against an authoritative source before they go into a question, key, hint or note.
- **Never ask for a target date.** The default is ASAP. Only interview tracks ask, once, for the interview time.
- **End every `/quiz`, `/drill` and `/status` reply with the readiness verdict.** On interview tracks that is the Done progress line (`Done: 9/12 core · ...`), `Done` (earned only in mocks, never set by hand) or `Closed — not done`, with a talkability map in `/status`.

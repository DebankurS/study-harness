---
name: study-harness
description: |
  Learn any subject by being questioned, with progress kept in plain files: build a syllabus, map what the learner already knows, drill weak spots one reasoning step at a time, run full-length practice assessments, and give an honest readiness verdict. Trigger when the user wants to study for a certification or exam, learn a language, textbook or skill, prepare for a job interview from a job description, be quizzed or drilled, or mentions study-harness, /track-new, /probe, /drill, /quiz, /sandbox or /teach-back.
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
2. **New goal:** follow `playbooks/track-new.md` (`/track-new <slug> [source]`). It builds the syllabus from an authoritative source, or derives one from the goal and asks the learner to approve it. One job description as the source makes a `Kind: interview` track (several, or target roles, a `Kind: career` one), which every playbook handles through `docs/rules/interview.md`. A book file makes a `Kind: book` track, and `playbooks/source-add.md` (`/source-add <track> <file>`) attaches a book to any track; both are handled through `docs/rules/book.md`.
3. **Map what they know, once:** `playbooks/probe.md`. Measure only, no teaching.
4. **Study loop:** `playbooks/drill.md` for the top of the drill queue, and `playbooks/quiz.md` in practice mode every few drills. `playbooks/sandbox.md` (`/sandbox <track>`) is for topics better shown by doing. `playbooks/teach-back.md` (`/teach-back <track>`) has the learner explain a topic.
5. **Stay current:** `playbooks/refresh.md` (`/refresh <track>`) re-checks updated or stale sources; `/probe`, `/quiz`, `/drill`, `/sandbox` and `/teach-back` also run a quick freshness check automatically on anchored sources.
6. **Readiness:** full-length assessments with `playbooks/quiz.md` in full mode, and `playbooks/status.md` at any time.

In Claude Code these are slash commands. Elsewhere, open the playbook and follow it with the arguments given.

## Rules that matter most

- **Files are the only memory.** Read `state.md` first (plus optional `data/profile.md`), read other files by area slice, and write back at every checkpoint so the conversation can be cleared at any time.
- **One question at a time.** Finish all tool work before posing a question (`AGENTS.md` turn format). The learner answers with an option and a confidence %, e.g. `B 70` (dictated speech is fine; see `docs/rules/voice-input.md`). Never announce what a question targets.
- **Honest verdicts.** Never soften a miss. A miss at high confidence is a misconception and goes to the drill queue.
- **Verify facts** against an authoritative source before they go into a question, key, hint or note.
- **Never ask for a target date.** The default is ASAP. Interview tracks are the one exception (`docs/rules/interview.md`).
- **End every `/quiz`, `/drill`, `/teach-back` and `/status` session, and every closed `/sandbox` exercise, with the readiness verdict.** Interview tracks use their own verdict line instead.

# Changelog

## Unreleased

### For other people to use
- An installable skill, `skills/study-harness` (`npx skills add DebankurS/study-harness --skill study-harness`).
- A Claude Code plugin and marketplace (`.claude-plugin/`) that carries the same skill (`/plugin install study-harness --marketplace DebankurS/study-harness`).
- `make check` (`scripts/check.sh`) and a CI workflow that runs it on every push and pull request.
- `CONTRIBUTING.md`, issue and pull request templates, `.editorconfig`.
- A rewritten README: banner, what it does, how a session flows, an example exchange, and example prompts for agents.

## 0.1.0 (2026-11-17)

First release.

- Five commands as agent-neutral playbooks: `/track-new`, `/probe`, `/drill`, `/quiz` (practice and full-length) and `/status`, with Claude Code wrappers in `.claude/skills/`.
- Tracks for any learning goal, with a syllabus built from an authoritative source, or derived from the goal and approved by the learner when there is none.
- Stateless sessions: all progress lives in `data/<track>/` (state, ledger, notes, question bank, assessments, log).
- A question bank that re-asks missed and shaky questions in later sessions, and never in full assessments.
- Readiness verdicts (READY / READY TO BOOK, CLOSE, NOT READY) from full-length assessments, per-area scores and calibration.
- Shared concepts (`data/shared/concepts.md`) learned once and reused across tracks.
- `scripts/status.sh`, run at session start, prints each track's verdict and next action.

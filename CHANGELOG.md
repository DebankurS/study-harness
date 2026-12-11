# Changelog

## Unreleased

### Guardrails
- **Privacy guard:** `scripts/privacy.sh` scans the git index and fails if it holds anything under `data/`, `AGENTS.local.md`/`CLAUDE.local.md`, `.claude/settings.local.json`, `.env*`, `.privacy-patterns` or a book file (`.pdf`, `.epub`, `.mobi`, `.azw*`), an email address outside a small allowlist, or a string from the learner's gitignored `.privacy-patterns`. It prints `file:line` only, never the matched text. `make check` and CI run it and smoke-test it; `make hooks` installs it as a pre-commit hook.
- `make check` now fails when a `docs/rules/` file is missing from the `AGENTS.md` on-demand rules table or from `CONTRIBUTING.md`, and when a script carries a comment (the existing ones are removed). It warns, without failing, when a rule file over 60 lines is read whole by a playbook; naming the `## ` sections to read silences it.
- `docs/agents/issue-tracker.md` says how to write specs and tickets: user-facing docs are updated once, in the last build ticket, and the installable skill gets a pointer, never a feature summary.

### Interview tracks
- **Interview-track intake:** `/track-new <slug> <jd>` with a job description (file, PDF, link or pasted text) creates a `Kind: interview` track. A thin or failed link fetch falls back to the real posting or a paste/PDF, never a partial JD. The JD is frozen to `data/<slug>/jd.md`, the learner's context is recorded, and the interview time and prep hours are asked once (the one exception to "never ask for a date"). Rules live in the new on-demand `docs/rules/interview.md`.
- `templates/track/guidelines.md` gains a `Kind:` line (default `standard`) and interview-only fields; `scripts/status.sh` never flags `Kind: interview` tracks `STALE`.
- **JD judgement at the approval gate:** interview tracks tier every JD item core ×3 / adjacent ×1 / noise 0 on role fit (not the JD's "required" labels) and record an inflation verdict; a yield filter drops syntax, API, config and coding content; tool lists collapse into shared concepts with one anchor tool as vocabulary; soft lines are dropped and vague ones made testable; capped company research (about 3 cited sources) can re-tier but not add areas; the syllabus is capped at about 4 objectives per prep hour. One gate shows tiers, research, anchors, "Filtered out" and "Cut for time". Defaults sit in one table in `docs/rules/interview.md`; `check.sh` asserts its Tiering and Yield filter headings.
- **Resume claims, depth ladder and gap scan:** an optional resume is saved to `data/<slug>/resume.md` and treated as claims to verify, not evidence; role-relevant claims form a `Resume claims` area, tiered core or adjacent like any JD item and ordered by how likely an interviewer is to dig in. Every objective is measured on a depth ladder (1 define, 2 how it works, 3 trade-offs, 4 failure modes and scale) against a bar (level 4 for senior claims, level 2 for "familiarity with"); a claim-backed row below its bar is flagged an overclaim risk and joins the risks to frame, with honest-wording advice and never a resume edit (a JD-only row below its bar is a gap, not an overclaim). Lived-experience JD items become risks to frame. `/probe` on an interview track is a fast multiple-choice gap scan from the ledger baseline; a multiple-choice answer records at most level 2.
- **Mock interview round:** `/quiz` on an interview track is a mock round: the agent plays the role's interviewer and asks about 4–6 open questions, each with at most 2 follow-ups as the depth-ladder test, with no verdicts mid-block. A debrief gives per question the level reached, what a strong answer would have included and the overclaims shown; misses go to the bank, and each round is one row (`M1`, `M2`, ...) in `assessments.md`. Mock rounds never take bank items. `/drill` repairs a gap or overclaim to its bar and retests with open questions. `check.sh` asserts the `quiz` and `drill` pointers and the `## Mock round` heading.
- **Modes, talkability map and Done / Closed:** an interview track picks and announces a mode from the time left and prep hours (Cram within about 24h or under about 3 prep hours; Sprint for a few days; Steady for a week or more; cut-offs in the defaults table), switchable at any time and always starting from the ledger baseline. `/status` shows a talkability map (solid / shaky / gap per area) and the risks to frame; the `state.md` verdict line carries `Done: 9/12 core · 0 adjacent gaps · 2/3 risks framed · interview in 18h (2026-12-12 10:00)`, `Done`, or `Closed — not done` once the interview passes. Done is earned only from mock evidence, with no manual override. `/refresh` leaves the JD snapshot alone but re-checks fact sources. The interview rule lists what is out of scope. `check.sh` asserts the `status`, `refresh` and readiness-rule pointers and the `## Modes` and `## Done` headings.
- **Interview review fixes:** playbook pointers name the `docs/rules/interview.md` sections to read, and `check.sh` checks those sections exist. The verdict line carries the absolute interview time; the first writing command after it writes `Closed — not done`, and `/status` shows Closed without writing. Every overclaim must be framed before Done. Mock rounds use fresh scenarios, never ones the gap scan or a drill explained. A summary or paraphrase of a posting is a thin fetch. In Cram, same-day bank items can be drill warm-ups. Standard tracks delete the template's Interview section.
- **JavaScript job boards at intake:** a JS-rendered posting is judged by its rendered text; a posting embedded in the page's raw HTML counts as the posting's own text. HTML-to-text conversion keeps link targets. The track is marked `Kind: interview` with an intake verdict and next action as soon as the JD is frozen, so a session that ends before the intake answers no longer leaves a standard-looking track with placeholders.

### Best practices and skill-ordered planning
- **Skill-ordered study plan & learner profile:** optional `data/plan.md` (`templates/plan.md`) orders tracks by the skills to study (foundations and shared concepts first), and `data/profile.md` (`templates/profile.md`) captures held and deep-understanding topics. `scripts/status.sh` and `/status` display tracks in plan order.
- **Progressive disclosure (`docs/rules/`):** moved `deep-topics.md`, `question-bank.md`, `freshness.md`, `readiness.md`, and `voice-input.md` into `docs/rules/`, keeping `AGENTS.md` lean and loaded on demand by playbooks.
- **Interactive turn format:** `AGENTS.md` enforces completing all tool work before emitting one message (verdict, then full question, nothing after the last option).
- **Voice / dictated input:** `docs/rules/voice-input.md` handles transcribed speech by intent rather than spelling.
- **Source freshness & `/refresh`:** `syllabus.md` tracks `Page:` and `Checked:`, `/probe`/`/quiz`/`/drill` quick-check anchored sources at session start, `scripts/status.sh` flags `STALE` sources (>30 days), and `/refresh <track>` (`playbooks/refresh.md`) diffs and syncs updated sources while preserving stable ledger IDs.
- **Local overrides & agent compatibility:** `.gitignore` excludes `AGENTS.local.md`, `CLAUDE.local.md`, and `.claude/settings.local.json`; `.agents/skills` symlinks to `.claude/skills`.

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

# Contributing

Thanks for your interest! Bug reports, teaching and testing ideas, and support for more agents are all welcome.

## Development setup

There is nothing to install. The harness is Markdown plus a few POSIX shell scripts.

```bash
make check
make hooks   # once: run the privacy guard before every commit
```

`make check` checks shell syntax (and runs ShellCheck if it's installed), checks that every playbook has a Claude Code wrapper and a row in the `AGENTS.md` command table, checks that the templates and `docs/rules/` files exist and keep the headings `scripts/status.sh` reads, checks that every `docs/rules/` file is listed in the `AGENTS.md` on-demand rules table and under "How the pieces fit" below, warns (without failing) when a rule file over 60 lines is read whole, fails if a script carries a comment, checks that every playbook also has a row in the `README.md` command table, checks that the interview, career and book rules keep their key sections and that every pointer to them names sections they really have (and that the playbooks that must point at the book rule do), checks that `playbooks/sandbox.md` keeps its sections and that the playbooks and rules around it keep the lines `/sandbox` relies on, checks that `playbooks/teach-back.md` keeps its sections, a few key rules, the prepared follow-ups, the check of each reply against its easiest answer, the forms a question may take and the second look before grading, and defines every mark, and that `AGENTS.md`, `scripts/status.sh` and the playbooks and rules around it keep the lines `/teach-back` relies on (its data folder, its turn format, the exception for wrong beliefs voiced in role, the optional line in `/status`, `/quiz` and `/drill`, and its interview rules, including that it never changes the core count), and that the installable skill lists it, checks that `docs/rules/resume.md` keeps the sections both playbooks point at, checks that the command in `docs/rules/readiness.md` doesn't count `S` rows as full assessments, checks that `/probe`, `/quiz` and `/drill` point at `docs/rules/questions.md`, that its command to draw the key's letter gives every letter, and that the follow-up question in `playbooks/probe.md` is worded the same in `AGENTS.md`, checks that the searches in `playbooks/sandbox.md` find an open exercise and every resource still up (kept ones too, removed ones not), smoke-tests `scripts/ingest.sh` on throwaway Markdown, EPUB, HTML and PDF books it builds itself (index line ranges, page markers, OCR or skipped pages, missing-tool hints, the 3-book limit, same-stem files in two formats kept as separate sources), smoke-tests `status.sh` (including `data/plan.md` ordering, `STALE` source detection, an interview track's verdict line, which is never `STALE`, and a next action ending in `PAID RUNNING`) on a throwaway track, runs the privacy guard (`scripts/privacy.sh`) on the repo and smoke-tests it in a throwaway git repo (a force-added `data/` file, a book file, a stray email address and a `.privacy-patterns` entry must each fail), and checks relative links in every Markdown file. CI runs the same thing.

To try a change for real, open your agent in the repo and run the command you changed against a scratch track (`/track-new scratch`). Delete `data/scratch/` when you're done.

## How the pieces fit

- **`AGENTS.md`** holds the always-needed rules every session follows. Keep it short. Personal local overrides belong in `AGENTS.local.md` (gitignored).
- **`docs/rules/`** holds on-demand rules (`deep-topics.md`, `questions.md`, `question-bank.md`, `freshness.md`, `readiness.md`, `voice-input.md`, `paid-resources.md`, `interview.md`, `career.md`, `book.md`, `resume.md`) loaded only by the playbooks that need them. `interview.md`, `career.md` and `book.md` are read by section: playbooks name the `## ` sections to read and slice them by heading. `career.md` holds only what differs from `interview.md` for a track aimed at roles instead of one interview. `book.md` covers book sources: ingest and index, `Kind: book` syllabi, `/source-add`, teaching, grading, flagged facts and readiness. `paid-resources.md` is read only when a `/sandbox` exercise needs something outside its own folder, free or paid, or has a resource listed. `resume.md` is read by section, only when `/teach-back` or `/sandbox` finds a session or a close left unfinished.
- **`playbooks/<name>.md`** is the full procedure for one command, written for any agent.
- **`.claude/skills/<name>/SKILL.md`** is a thin Claude Code wrapper that says "follow `playbooks/<name>.md`". Logic never goes here. `.agents/skills` symlinks here for other skill-aware agents inside a checkout.
- **`skills/study-harness/`** is the installable skill (`npx skills add DebankurS/study-harness --skill study-harness`). It only points at the checkout. The `--skill` flag matters: without it the CLI also offers the `.claude/skills/` wrappers, which are useless outside a checkout.
- **`scripts/`** holds `status.sh` (session-start readout), `ingest.sh` (turns a book into page-marked text and an index under `data/<track>/sources/`), `privacy.sh` (the tracked-file guard) and `check.sh` (`make check`).
- **`templates/`** is copied into `data/` by `/track-new` (with optional `profile.md` and `plan.md`). `scripts/status.sh` reads the line under `## Readiness verdict` and `## Next action` in `state.md`, so those headings must stay.

## Conventions

- **Agent-neutral first.** A playbook must work in an agent with no slash commands, no hooks and no subagents. Claude-only conveniences go in `.claude/`.
- **Context is the budget.** Sessions read files by slice (`grep`, `sed -n`), never whole. A change that makes a session read more needs a reason.
- **Files are the only memory.** Anything a later session needs must be written to `data/<track>/` at a checkpoint.
- **Facts are verified.** Example questions and keys in docs must be correct. Cite a source if there's any doubt.
- **Plain writing.** Short sentences, one idea each. Scripts carry no comments; explain the why in commit messages and docs.
- **Never commit `data/` or personal details.** `data/` is personal progress, and `.gitignore` already excludes it. `scripts/privacy.sh` (run by `make check`, CI and the `make hooks` pre-commit hook) also fails on force-added learner data, local override files, books, email addresses outside its allowlist, and any string in your gitignored `.privacy-patterns`. Never put personal strings in a tracked file, not even in a test or an allowlist.

## Adding a command

1. Write `playbooks/<name>.md`.
2. Add `.claude/skills/<name>/SKILL.md` with `disable-model-invocation: true`, pointing at the playbook.
3. Add a row to the command tables in `AGENTS.md` and `README.md`.
4. Run `make check`.

## Licence

The project is AGPL-3.0 because it adapts parts of [LearnHarness](https://github.com/amosblomqvist/learnharness) (see [`NOTICE`](NOTICE)). Contributions are accepted under the same licence.

## Pull requests

- Keep changes focused, and describe what you changed and why.
- Run `make check` before opening a PR.
- If you changed a playbook, say which agent you tried it in and include a short transcript excerpt.

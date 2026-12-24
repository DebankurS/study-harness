<p align="center">
  <img src="docs/assets/banner.svg" alt="study-harness: learn anything by being questioned" width="100%">
</p>

<p align="center">
  <a href="https://github.com/DebankurS/study-harness/actions/workflows/ci.yml"><img alt="CI" src="https://github.com/DebankurS/study-harness/actions/workflows/ci.yml/badge.svg"></a>
  <a href="LICENSE"><img alt="License: AGPL-3.0" src="https://img.shields.io/badge/license-AGPL--3.0-blue.svg"></a>
  <img alt="Agent-neutral" src="https://img.shields.io/badge/agents-Claude%20Code%20%C2%B7%20Codex%20%C2%B7%20Cursor%20%C2%B7%20Gemini%20CLI-purple.svg">
  <img alt="No install" src="https://img.shields.io/badge/install-none%20(markdown%20%2B%20sh)-green.svg">
</p>

<p align="center">
  Pick a goal: a certification, a language, a textbook, a skill.<br>
  Your coding agent maps what you know, <b>drills the gaps</b>, and tells you <b>honestly</b> when you're ready.
</p>

---

## Contents

- [What it does](#what-it-does)
- [How it works](#how-it-works)
- [Quick start](#quick-start)
- [What a session looks like](#what-a-session-looks-like)
- [Use it with an AI agent](#use-it-with-an-ai-agent)
- [Commands](#commands)
- [How "ready" is decided](#how-ready-is-decided)
- [Customize](#customize)
- [Project layout](#project-layout)
- [Troubleshooting](#troubleshooting)
- [Licence and credits](#licence-and-credits)
- [Contributing](#contributing)

## What it does

- 🗺️ **Maps what you already know.** One question at a time, it brackets each objective with a floor and a ceiling, so later sessions skip what you hold.
- 🧠 **Teaches one reasoning step at a time.** Predict, teach, check. It aims for the few base facts that make many answers feel obvious, not for memorised lists.
- 🎯 **Tests like the real thing.** Practice questions with a hint ladder, and full-length assessments with no feedback until the end.
- 🛠️ **Has you do the real thing.** Some topics only make sense once you work with them. You solve a hands-on exercise, the agent checks the result, and you explain why it works.
- 🗣️ **Has you teach it.** You explain a topic, by voice or typing, and the agent plays a student with a problem. It asks about the cases where your explanation might stop working, then tells you honestly how it held up.
- 🔁 **Brings misses back.** Missed and shaky questions return in later sessions, and a fresh variant has to pass before a topic counts as learned.
- ⚖️ **Gives honest verdicts.** Every answer carries a confidence %. A confident miss is treated as a misconception (in `/probe`, unless you guessed), and readiness is a rule, not a feeling.
- 📁 **Keeps no hidden memory.** Every session starts cold and reads plain Markdown files in `data/`. Clear the chat whenever you like; nothing is lost.
- 🤝 **Works with any coding agent.** Playbooks are plain Markdown. Claude Code also gets slash commands.

## How it works

```
  goal or source ──► /track-new ──► syllabus + ledger (one row per objective)
                                          │
                                          ▼
                     /probe   map floor and ceiling per objective, no teaching
                                          │
                     ┌────────────────────┴────────────────────┐
                     ▼                                         ▼
       /drill  repair the top gap,               /quiz practice  fresh questions,
               one step at a time                       misses → drill queue + bank
                     └────────────────────┬────────────────────┘
                                          ▼
                     /sandbox  when doing shows more than answering:
                               solve an exercise, then explain why it works
                                          │
                                          ▼
                     /teach-back  optional, once a topic is holding:
                               explain it to a student who keeps asking
                                          │
                                          ▼
                     /quiz full  full-length assessment ──► READY / CLOSE / NOT READY
```

Every command reads `data/<track>/state.md` first, reads only the slices it needs, and writes back at each checkpoint. That keeps sessions cheap and lets any session resume where the last one stopped.

## Quick start

**You need:** a coding agent that can read files, run shell commands and follow written instructions (Claude Code, Codex, Cursor, Gemini CLI and similar). There is nothing to install.

```bash
git clone https://github.com/DebankurS/study-harness.git && cd study-harness
```

Open your agent in that folder. Claude Code reads `CLAUDE.md`, which imports `AGENTS.md`. Most other agents read `AGENTS.md` automatically. If yours doesn't, start with: *"Read AGENTS.md and follow it."*

1. **Create a track,** one per learning goal: `/track-new rust-basics`, or `/track-new my-exam https://example.com/exam-guide.pdf`. It asks up to four questions about your goal. With a source (an exam guide, a course outline, a book, official docs) it builds the syllabus from that source only. Without one, it derives a syllabus from your goal, cross-checks it against references, marks it **self-derived**, and asks you to approve it. If you're studying several tracks, you can order them by skill progression in `data/plan.md`. Preparing for a job interview? Pass the job description instead (a file, PDF, link or pasted text): `/track-new acme-backend jd.pdf` makes an **interview track**. It saves a frozen snapshot of the JD, records what the recruiter told you, and asks once for the interview time and your prep hours. It then filters the JD: every item is tiered core, adjacent or noise (ignoring the JD's own "required" labels), syntax and API trivia are dropped, tool lists collapse into the concepts they share, and the syllabus is capped at about 4 objectives per prep hour. You approve it once, with "Filtered out" and "Cut for time" lists showing why each item was left out (see [`docs/rules/interview.md`](docs/rules/interview.md)). An optional resume is treated as claims to verify, not evidence: each relevant claim is measured on a **depth ladder** (define, how it works, trade-offs, failure modes and scale), and a claim below the depth its wording implies is flagged as an overclaim risk, with advice on how to talk about it honestly. On an interview track `/probe` is a fast multiple-choice gap scan, `/quiz` is a **mock interview round** (the agent plays the interviewer, asks 4–6 open questions with at most 2 follow-ups each, gives no verdicts until a debrief of the level reached, what a strong answer includes and any overclaims), and `/drill` repairs a gap or overclaim and retests it with open questions. A **mode** is picked from the time left and announced (Cram: interview within about 24h or under about 3 prep hours, one or two mock-and-patch sprints; Sprint: a few days, scan then mock → drills → mock; Steady: a week or more, the normal loop); you can switch any time, and every mode starts from your current ledger. `/status` shows a **talkability map** (each area solid, shaky or gap) and your risks to frame, and the verdict line reads like `Done: 9/12 core · 0 adjacent gaps · 2/3 risks framed · interview in 18h (2026-12-12 10:00)`. **Done** is earned only in mocks (every core objective at its bar, no adjacent gaps, every risk framed once) and can't be set by hand; if the interview passes first, the track shows `Closed — not done` with what was left.
   Getting ready for a kind of role, with no interview booked? See [Preparing for a role](#preparing-for-a-role).
   Studying from a book? See [Studying from a book](#studying-from-a-book).
2. **Map what you know, once:** `/probe rust-basics`.
3. **Study loop:** `/drill rust-basics` to repair the top gap, then `/quiz rust-basics mixed practice 8` every few drills. When a topic is better shown by doing, use `/sandbox rust-basics`. See [Learning by doing](#learning-by-doing). To find out whether you can explain a topic you already get right, use `/teach-back rust-basics`. See [Learning by teaching](#learning-by-teaching).
4. **Stay current & check readiness:** `/probe`, `/drill`, `/quiz`, `/sandbox` and `/teach-back` quick-check anchored sources automatically and run `/refresh <track>` if they changed. Use `/quiz rust-basics mixed full` for full-length assessments, and `/status` at any time.

In an agent without slash commands, name the playbook instead: *"Follow playbooks/probe.md for rust-basics."* At the start of each session the agent runs `sh scripts/status.sh`, which lists every track's verdict and next command (in `data/plan.md` order when present).

### Studying from a book

Give `/track-new` a technical book (PDF, EPUB, HTML or Markdown) and it makes a **book track**: `/track-new systems ~/books/systems-design.pdf`. `scripts/ingest.sh` turns the book into page-marked text under `data/<track>/sources/<book>/`, with a report of what to trust (OCR'd, skipped and garbled pages; OCR needs `tesseract`). An `index.md` maps each chapter and section to its pages and lines, so sessions read only the slices they need. Chapters become areas, and objectives are ranked by value (core, adjacent, or noise, which is listed but skipped) and difficulty (`hard`), not by page count. Prerequisites (`needs:`) let `/probe` skip what depends on a missed foundation and make `/drill` teach the foundation first.

Already have a track? `/source-add <track> <file>` attaches a book (up to 3 per track, of any kind) and cites its pages on the objectives it covers, without changing the syllabus.

With a book attached, `/drill` teaches from the cited pages along the author's reasoning (problem, naive approach, why it breaks, resolution), ends with "read pp. X–Y for the full version", and offers a second book as another angle when the first explanation didn't land. Answer keys cite pages. Code from a PDF is never graded on whitespace. Facts that depend on versions are checked against current docs, and any disagreement is flagged in `syllabus.md` ("book says X (year), docs now say Y"); `/refresh` re-checks only those flags. A book track is done when every core objective is holding, every core + hard objective is solid, and every adjacent objective is holding. The book's text never leaves `data/`.

**Reading companion.** Prefer to read the book yourself? Read a chapter, then run `/quiz <track> <area>` for the area holding that chapter to test it straight away. Rules: [`docs/rules/book.md`](docs/rules/book.md).

### Preparing for a role

A **career track** gets you ready for the jobs you want, not for one posting: `/track-new backend-roles ~/jobs/`. Give it a folder of job descriptions, a skill list, role names, or any mix.

- **First, a talk about the role.** Not about one posting, but the job in general: what it is for, what you would own, what is expected at your level and what makes it hard. You start with your own picture, and the agent says where it agrees or differs and why.
- **Wider than the postings.** They show what the market asks for. The track adds what the role needs even when no posting says so. If you aim at several kinds of role, each gets an equal share.
- **Trimmed first.** Many roles are inflated: two jobs in one, long tool lists, asks from the level above. The track cuts what the job doesn't need, shows you each cut with its reason, and lets you put anything back.
- **Ideas, not trivia.** Tools that rest on the same idea become one objective. Nothing asks you to recite syntax, flags or numbers.
- **Deep where it counts.** At most 15 core objectives go as far as trade-offs, and up to 5 of those as far as failure and scale. The rest you only need to explain. The syllabus stops at 40, and what doesn't fit waits on a list for later.
- **Five at a time.** You work on at most 5 open objectives. The next one comes in when one is finished.
- **Your resume, tested.** Each relevant claim is something to show, not something assumed.
- **Private.** Your resume, postings and progress stay in the gitignored `data/` folder. Web searches use role and technology names only.

`/quiz` is a mock round for one of your target roles. The verdict reads `Building: 6/14 core in mocks · 11/22 breadth held · 24/36 tested` until you're `Interview-ready`. Keep applying meanwhile. When an interview is booked, make an interview track for that posting. To take in new postings, run `/refresh`, which asks before changing anything and keeps your progress. Rules: [`docs/rules/career.md`](docs/rules/career.md).

### Learning by doing

`/sandbox <track>` gives you an exercise instead of a question. It works for any subject where you can make or do something whose result can be checked. That could be a program, a circuit or a letter in Spanish.

Take a statistics track. You get a file of patients who had one of two treatments. Treatment B worked for 83% of them and treatment A for 78%. Your task is to decide which treatment you'd choose, and to back it up from the data.

1. **Pick.** The agent suggests two or three exercises and says what each one needs. You choose.
2. **Solve.** The agent writes the starting files and the checks. You do the work and say "check". Here the checks recompute your figures from the file. Work that can't be run, such as a letter, is judged against a rubric written before you start.
3. **Get unstuck.** Ask for a hint at any time. If your attempts show a missing idea, the agent teaches that piece on a different case. It won't write the solution unless you give up.
4. **Explain.** Say why your answer holds, and predict what one change would do. Here, A did better on mild cases and on severe ones. B looked better overall because it was given mostly to mild cases. If both had treated the same mix, A would have come out ahead.

Passing the checks without explaining them doesn't move a topic forward. You can stop midway and resume in a later session.

If an exercise needs something you don't have, the agent says so before any setup. Nothing paid is created without a cost estimate and your yes, and you create it yourself. When you pause or finish, the agent has paid resources stopped or removed unless you choose to keep them. Rules: [`playbooks/sandbox.md`](playbooks/sandbox.md) and [`docs/rules/paid-resources.md`](docs/rules/paid-resources.md).

### Learning by teaching

You can pick the right option and still be unable to say how something works. In `/teach-back <track>` you do the explaining. The agent plays a student who has a problem and keeps asking until they could solve it. It works for any subject in your tracks, and you can speak through a dictation tool or type.

An illustrative excerpt:

> **Student:** I've got a Kafka topic that one consumer can't keep up with. Someone said to run a few more copies of it. How does that work? I'd expect them all to read the same messages.
>
> **You:** no so um they share a group, and each partition goes to just one consumer in the group, so they split it
>
> **Student:** Okay, so they split it. My topic has three partitions and I started five consumers. What will I see?
>
> **You:** it'll be faster, five is more than three
>
> **Student:** I don't follow. You said each partition goes to just one of them, and that five will be faster than three. How do those fit together?

The student doesn't say whether you're right, and its rules don't let it give you the missing piece. (Here, two of the five have nothing to read.) An economics student might ask instead why someone who is better at everything should bother to trade.

1. **Pick.** Name an objective, or let the agent choose one. It prefers topics you already hold. One you haven't started goes to `/probe` or `/drill` first.
2. **Explain.** Talk it through in your own words. There are no options, no confidence % and no turn limit. Good explanations get edge cases too, so a hard question doesn't mean you were wrong.
3. **Fix it as you go.** Needing several tries is fine. What counts is the explanation you end up with. "I don't know" is a fair answer too, and is recorded as a gap. If one part won't come, you can try again, leave it, or stop and go to `/drill`.
4. **Tell it once more.** When all the pieces are there, the student asks for the whole thing from the start.
5. **Debrief.** The agent drops the role and says what was right, wrong, missing or given without a reason. It also corrects anything false the student said. Until then it's there to ask, not to teach.

Say "I'm done" at any point to go straight to the debrief. If the session is cut off, run the command again to continue.

Only what you say counts, not how you say it. Rambling, filler and misheard words cost nothing, and polish earns nothing. If dictation keeps scrambling an important word, the student tells you, so you can type it or put it another way. A clean explanation can move a topic to `holding`, never to `solid`. Gaps go to the drill queue. On an interview track it doesn't replace a mock round or change the count of core objectives at their bar, though it can close a gap in an adjacent one. It isn't available in Cram mode. Rules: [`playbooks/teach-back.md`](playbooks/teach-back.md).

### Answering questions

Reply with the answer plus a confidence %, for example `B 70`, and optionally your reasoning. In `/probe`, add a few words on why, or say "guess": `B 70 guess`. A guess is recorded as a gap and never held against you. Multi-select: `AC 60`. "I don't know" is a valid answer and is recorded as a gap, not a miss. Dictated speech ("bee, seventy percent") is interpreted by intent (`docs/rules/voice-input.md`). Confidence matters: a wrong answer at high confidence is the strongest sign of a misconception.

## What a session looks like

An illustrative excerpt from `/quiz git-basics mixed practice`:

> **Agent:** You amend the last commit with `git commit --amend` after it was already pushed to a shared branch that nobody else has touched, then run `git push`. What happens?
> A. The push is rejected as a non-fast-forward
> B. The remote commit is updated in place
> C. Git creates a merge commit automatically
> D. The push succeeds and the old commit is kept as the parent
>
> **You:** B 80
>
> **Agent:** Not right, at 80% confidence. Check the assumption behind B: does `--amend` change the commit that's on the remote, or make another one?
>
> **You:** It makes a new commit with a new hash, so the remote still has the old one and my branch no longer contains it. A, 85.
>
> **Agent:** Right. The load-bearing move: amend replaces a commit, it never edits one, so the histories diverge and a plain push is refused. That first answer was a confident miss, so it's queued for `/drill` and saved to the bank to come back in a later session.

A full assessment is different: you answer in blocks (`1 B 70, 2 A 90, ...`) and get no feedback until the end, then a score per area and a review of every miss.

## Use it with an AI agent

The repo is built for coding agents. [`AGENTS.md`](AGENTS.md) holds the rules every session follows, and each command is a playbook in [`playbooks/`](playbooks/) that any agent can open and follow.

There's also an installable skill for skill-aware agents:

```bash
npx skills add DebankurS/study-harness --skill study-harness
```

In Claude Code, you can install it as a plugin instead:

```
/plugin install study-harness --marketplace DebankurS/study-harness
```

On Claude Code versions before 2.1.275, add the marketplace first, then install:

```
/plugin marketplace add DebankurS/study-harness
/plugin install study-harness@study-harness
```

The plugin brings in the skill. Your progress still lives in `data/` inside a clone of this repo, and the skill offers to clone it if you aren't in one.

Then just ask. For example:

> *I'm sitting a cloud certification exam. Here's the official exam guide PDF: set up a track and find out what I already know.*

> *I want to read Spanish news without a dictionary. There's no syllabus; build one with me.*

> *Drill me on whatever I got wrong last time.*

> *Give me a full-length practice exam, and tell me honestly whether I'm ready to book.*

## Commands

| Command | Playbook | What it does |
|---|---|---|
| `/track-new <slug> [source]` | [`track-new.md`](playbooks/track-new.md) | Creates a track and its syllabus, from a source or from your goal. One job description makes an interview track; several, a skill list or target roles make a career track. |
| `/source-add <track> <file>` | [`source-add.md`](playbooks/source-add.md) | Attaches a book (PDF, EPUB, HTML or Markdown) to an existing track and cites its pages on the objectives it covers. The syllabus stays as it is. At most 3 books per track. |
| `/probe <track> [area]` | [`probe.md`](playbooks/probe.md) | One question at a time. Finds the floor and ceiling of each objective. No teaching. Run once per track. |
| `/drill <track> [id]` | [`drill.md`](playbooks/drill.md) | Probes briefly, teaches one reasoning step at a time (predict, teach, check), writes generators to notes, retests on fresh questions. Every turn ends with a question. |
| `/quiz <track> [area\|mixed] practice [N]` | [`quiz.md`](playbooks/quiz.md) | One question at a time with hints and honest verdicts. Retests misses on fresh scenarios. |
| `/quiz <track> mixed full` | [`quiz.md`](playbooks/quiz.md) | A full-length assessment. No feedback until the end. Logged in `assessments.md`. |
| `/sandbox <track> [objective-id]` | [`sandbox.md`](playbooks/sandbox.md) | A hands-on exercise. The agent sets up the workspace and the checks, you solve the problem and explain why it works. Can span sessions. |
| `/teach-back <track> [objective-id]` | [`teach-back.md`](playbooks/teach-back.md) | You teach, the agent plays a student with a problem. It pushes back with edge cases until your explanation holds up, then gives an honest debrief. |
| `/status [track]` | [`status.md`](playbooks/status.md) | Read-only. Readiness verdict, drill queue, next command. With no track, a cross-track table (ordered by `data/plan.md`). |
| `/refresh <track>` | [`refresh.md`](playbooks/refresh.md) | Re-checks the syllabus source and references, and updates files if anything changed. Auto-runs on anchored source changes. |

## How "ready" is decided

At the end of every `/quiz`, `/drill`, `/teach-back` and `/status`, and when a `/sandbox` exercise closes, you get a verdict. **READY** needs: at least 5 full-length assessments; the last 3 each at 80% or higher; every area averaging 70% or higher over those; no open misconception in an area worth 15% or more; an assessment in the last 14 days; and high-confidence misses under 15% of misses. For a track with an external exam it is called **READY TO BOOK**. A book track also needs its target met: core objectives holding, core + hard objectives solid, adjacent objectives holding. If your target is something to build or operate, READY also needs one `/sandbox` exercise that covers all of it, solved without teaching or heavy hints, and explained. It doesn't count as a full-length assessment.

The numbers are defaults, editable in [`docs/rules/readiness.md`](docs/rules/readiness.md) (or override locally in `AGENTS.local.md`). They are not official pass marks. The assessments are written by the same model that teaches, so treat READY as a strong signal, not a guarantee, and use an official practice test if one exists.

### Principles worth remembering

- A fact you can recite but doesn't feel obvious is memorised, not learned. `/drill` aims for the click: loose facts collapsing into a few base facts.
- Retrieval needs the answer to be inactive. Questions never name their target, topics interleave, and retests within a session use fresh scenarios.
- Missed and shaky questions return verbatim in later sessions (that's the spacing). A repeat hit only shows you remember the question, so it never promotes a row; after two good repeats a fresh variant has to pass. Full assessments always use new questions.
- Wrong with high confidence is a committed misconception, the strongest signal, unless it was a guess. `/probe` asks which. Honest verdicts are the point.
- Rows tagged `deep` are taught to understanding, not just tested. `solid` needs a generator for them.
- Only `/quiz` in a later session can promote a row to `solid`.

The full reasoning is in [`docs/method.md`](docs/method.md).

## Customize

Settings live in `AGENTS.md`, `docs/rules/`, or gitignored `AGENTS.local.md` (plus optional `data/profile.md` and `data/plan.md`):

- **Skill-ordered study plan:** list your tracks in `data/plan.md` (from [`templates/plan.md`](templates/plan.md)) ordered by the skills you want to build first. `scripts/status.sh` and `/status` display tracks in that order and suggest the first track until you start; you can still switch tracks any time.
- **Learner profile & held topics:** use `data/profile.md` (from [`templates/profile.md`](templates/profile.md)) to record your background, topics you already hold (probe-and-move-on), and deep-understanding topics.
- **Deep-understanding topics:** list the topic areas you want taught until they feel obviously true, not just passed, in `AGENTS.md` or `data/profile.md`. Matching rows get a `deep` tag and share generators in `data/shared/concepts.md`.
- **Readiness:** the thresholds for "ready" in [`docs/rules/readiness.md`](docs/rules/readiness.md) are defaults. Edit them or override in `AGENTS.local.md`.
- **Target date:** defaults to `ASAP` (the shortest realistic path). Change it if you want date-based pacing. Interview tracks are the exception: they ask once for the interview time.

## Project layout

```
AGENTS.md                  core rules every session follows (agent-neutral)
AGENTS.local.md            your private overrides (gitignored)
CLAUDE.md                  imports AGENTS.md for Claude Code
playbooks/                 one Markdown playbook per command
.claude/skills/            thin Claude Code wrappers that point at the playbooks
.agents/skills             symlink to .claude/skills for other skill-aware agents
.claude/settings.json      runs scripts/status.sh at session start (Claude Code)
skills/study-harness/      installable skill for `npx skills add`
.claude-plugin/            Claude Code plugin and marketplace manifests
scripts/status.sh          prints each track's verdict and next action (ordered by data/plan.md), flags STALE sources
scripts/ingest.sh          turns a book (PDF, EPUB, HTML, Markdown) into page-marked text and an index under data/<track>/sources/
scripts/check.sh           repo checks, run by `make check` and CI
scripts/privacy.sh         privacy guard: fails if learner data, books or personal details are tracked
.githooks/pre-commit       runs the privacy guard before each commit (opt in with `make hooks`)
.privacy-patterns          your private strings for the guard to block, one per line (gitignored)
templates/track/           blank track files, copied by /track-new
templates/shared/          blank shared-concepts file
templates/profile.md       blank learner profile template
templates/plan.md          blank skill-ordered study plan template
docs/method.md             the principles behind the playbooks
docs/rules/                on-demand rules (deep topics, question bank, freshness, readiness, voice input, paid resources, interview, career, book)
data/                      your tracks (created on first use, never committed)
  profile.md               optional learner profile (background, held topics, deep topics)
  plan.md                  optional skill-ordered track sequence
  <track>/
    state.md               hot file (<40 lines): next action, readiness verdict, drill queue
    guidelines.md          target, full-assessment length, question style, known traps
    syllabus.md            objectives with IDs and weights, and their source
    ledger.md              one row per objective: status, floor/ceiling, calibration, misconception
    notes.md               your generators: a few base facts that explain many answers
    bank.md                missed and shaky questions, re-asked in later sessions
    assessments.md         one row per full-length assessment (or mock round, on interview and career tracks), plus whole-target /sandbox exercises
    log.md                 append-only session log
    jd.md                  interview tracks only: frozen snapshot of the job description
    role.md                career tracks only: what each target role is for, owns and expects
    jds/, demand.md        career tracks only: the job descriptions used, and what they ask for
    resume.md              interview and career tracks, optional: the resume, kept as claims to verify
    sandbox/<exercise>/    one hands-on exercise: exercise.md (its memory), work/, checks/
    .teach-back/           a /teach-back in progress, deleted when it closes
    sources/<book>/        books: original file, text.md, report.md, index.md (at most 3)
  shared/concepts.md       concepts learned once, reused by every track
```

Your progress is plain Markdown in `data/`. It's excluded by `.gitignore`, so pulling updates to the harness never touches it. Back it up however you like.

**Keeping personal details out of GitHub.** `make check` and CI run `scripts/privacy.sh`. Books you study from stay under `data/<track>/sources/`. The guard fails if git tracks anything under `data/`, a local override file, or a book (`.pdf`, `.epub`, `.mobi`, `.azw*`), or if a tracked file holds an email address outside a small allowlist (`example.com`, `.invalid`, `.test`, GitHub and Anthropic noreply addresses). To block your own strings too, such as your name or employer, list them one per line in `.privacy-patterns` at the repo root. That file is gitignored and never printed. Run `make hooks` once to run the same guard before every commit.

## Troubleshooting

- **The status script prints no tracks:** expected on a fresh copy. Run `/track-new`.
- **A session seems to forget things:** it is stateless on purpose. Check that `data/<track>/state.md` and `ledger.md` were written at the last checkpoint.
- **A fact in a question looks wrong, or a track shows STALE:** sources change. Record it in `state.md` under "Open flags", and run `/refresh <track>` to re-check the syllabus source and re-verify flagged facts.
- **A self-derived syllabus feels off:** edit `syllabus.md` and the ledger rows directly. The IDs only need to stay stable.

### Known gaps (planned, not built)

- **Spaced review scheduling.** Not built, by choice. Repeating banked questions in later sessions stands in for it.
- **Fact flashcards** for quotas, limits and defaults, which Socratic drilling suits badly.
- **Worked examples** for topics that are brand new to you, instead of forcing Socratic questions on them.

## Licence and credits

Licensed under the **[GNU Affero General Public License v3.0](LICENSE)**. This project adapts parts of [LearnHarness](https://github.com/amosblomqvist/learnharness), also AGPL-3.0, mainly in `playbooks/probe.md`, `playbooks/drill.md` and `docs/method.md`; see [`NOTICE`](NOTICE). If you fork or redistribute, keep `LICENSE` and `NOTICE`, and share your changes under the same licence.

## Contributing

Issues and pull requests are welcome. See [`CONTRIBUTING.md`](CONTRIBUTING.md) and the [`CHANGELOG`](CHANGELOG.md). Run `make check` before opening a PR.

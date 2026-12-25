# Study harness: rules for any coding agent

(`CLAUDE.md` imports this file. Personal overrides go in `AGENTS.local.md`, gitignored.)

Stateless, question-driven learning of any subject. Every session starts cold and learns where the learner stands only from files in `data/<track>/`. Those files are the only memory. Chat history is not.

A **track** is one learning goal (a certification, a language, a textbook, a skill). Its **syllabus** is what must be learned, taken from an authoritative source or derived from the goal. A **full assessment** is a complete, full-length test of the track.

## Running commands (any agent)

Each command is a playbook in `playbooks/<name>.md`. Claude Code exposes them as slash commands through `.claude/skills/` (with `.agents/skills` symlinked for other skill-aware agents). In any other agent, when the user types a command or names one ("probe my rust-basics track"), open the playbook and follow it exactly with the arguments given.

At the start of a session run `sh scripts/status.sh` and follow its reminder.

| Command | Playbook | Purpose |
|---|---|---|
| `/track-new <track> [source]` | `playbooks/track-new.md` | Create `data/<track>/` from `templates/track/` and build the syllabus from a source (one job description makes an interview track; several, a skill list or target roles make a career track), or from the learner's goal when there is none |
| `/source-add <track> <file>` | `playbooks/source-add.md` | Attach a book (PDF, EPUB, HTML or Markdown, up to 3 per track) to an existing track and map its pages onto the objectives, without changing the syllabus |
| `/probe <track> [area]` | `playbooks/probe.md` | One-time map of what you already know: bracket each objective with a floor and a ceiling, no teaching |
| `/quiz <track> [area\|mixed] [full\|practice] [N]` | `playbooks/quiz.md` | Questions graded honestly, results written to the ledger |
| `/drill <track> [concept-id]` | `playbooks/drill.md` | Repair and harden weak concepts: probe, teach one step at a time, then retest on fresh surfaces |
| `/sandbox <track> [objective-id]` | `playbooks/sandbox.md` | Hands-on exercise: the agent prepares the workspace and checks, the learner solves it, then explains why it works |
| `/teach-back <track> [objective-id]` | `playbooks/teach-back.md` | The learner teaches: the agent plays a student with a problem, pushes back with edge cases, then drops the role and debriefs |
| `/status [track]` | `playbooks/status.md` | Read-only readout and recommended next session |
| `/refresh <track>` | `playbooks/refresh.md` | Re-check the syllabus source and references; update syllabus, ledger, bank and flags to match. Auto-run by the freshness quick check |

## Local data vs. framework

The repo holds only the framework (playbooks, rules, templates, scripts, docs). Everything under `data/` is learner state: progress, profile, study plan, notes, bank. It is gitignored and never committed or pushed. Never move learner state or personal details into tracked files.

```
data/<track>/
  state.md        HOT. <= 40 lines. Read first, rewritten at session end. Next action, drill queue, readiness.
                  Keep the headings `## Readiness verdict` and `## Next action`: scripts/status.sh reads the line below each.
  guidelines.md   Target, full-assessment length, question styles, pacing, traps. Small and rarely changes.
  syllabus.md     Objectives with stable IDs (e.g. 2.3) and area weights, and their source. Read by area slice only.
  ledger.md       One table row per syllabus ID: status, demonstrated layer, calibration, misconceptions, confusables.
  notes.md        The learner's distilled "generators" (few base facts that explain many), sectioned by area.
  bank.md         Missed and shaky questions, kept to be re-asked in later sessions. Max 40 active. Read by area slice.
  assessments.md  One row per full-length assessment (or mock round, on interview and career tracks), plus `S` rows for /sandbox. Source of the readiness verdict. Small; read whole.
  log.md          Append-only, one short entry per session. Never read in full.
  sandbox/<exercise>/  One hands-on exercise: exercise.md (<= 40 lines, longer only for a whole-target exercise's objectives; read first), work/, checks/. One open at a time.
  .teach-back/    A /teach-back in progress: key.md (the points, fixed first) and answers.md (what the learner has shown). Deleted after write-back.
  jd.md           Interview tracks only. Frozen job-description snapshot: the track's source.
  resume.md       Interview and career tracks, optional. The resume, kept as claims to verify.
  role.md         Career tracks only. What each target role is for, owns and expects, as discussed with the learner (<= 40 lines).
  jds/            Career tracks only. The picked job descriptions, unedited.
  demand.md       Career tracks only. Which concepts the roles ask for, counted per role group. Read only by /track-new and /refresh.
  skill-list.md   Career tracks only, optional. The learner's own skill list, unedited.
data/profile.md           Optional learner profile (background, held topics, deep topics) from templates/profile.md.
data/plan.md              Optional skill-ordered sequence of tracks from templates/plan.md (display and recommendation order).
data/shared/concepts.md   Generators for deep-understanding topics, learned once and reused across tracks.
```

## Context discipline (non-negotiable)

1. Read order: `state.md`, optional `data/profile.md` (if present), `guidelines.md`, then ONLY the syllabus, ledger and notes slices for the area in play. Slice with `grep`/`sed -n`, never load whole files for a one-area session.
2. Never read `log.md` beyond `tail -n 30`. The ledger and `state.md` already hold everything decision-relevant.
3. Question text is stored only in `bank.md`, and only for questions worth seeing again (missed, shaky, hint-heavy, surrendered). Everything else is generated fresh and not stored. Full assessments never use bank items and never write to it. See `docs/rules/question-bank.md`.
4. Keep answer keys for the live session in `data/<track>/.session/` and delete it at session end. This stops drift or leakage after context compaction. `/sandbox` keeps its solution notes in the exercise folder until the exercise closes, and `/teach-back` keeps its key and answers in `.teach-back/` until its write-back.
5. Write back at checkpoints (after each assessment block, each concluded problem, each drill step, each teach-back turn), not only at the end. Then clearing the conversation is always safe and the next session resumes from files.
6. `state.md` must stay under 40 lines. If it grows, compress it. The ledger holds detail.

## Turn format in interactive sessions (`/probe`, `/quiz`, `/drill`, `/sandbox`, `/teach-back`)

In many coding agents, the learner sees only the message written after your last tool call; text written before or between tool calls can be lost, and tool output is hidden or noisy.

1. Finish all tool work first: grading notes, saving the next key, checkpoints.
2. Then write one message, always in this order:
   1. **Verdict** on the previous answer, if there was one: just `Correct.` or `Incorrect.` in `/probe` and `/quiz` practice, on its own line.
   2. **The question**, complete: number, stem and every option, each option on its own line.
   Explain how to answer (letter + confidence, and in `/probe` a few words on why or "guess") once, with the first question of the session, never again.
3. Nothing comes after the last option. Never call a tool after posing the question.
4. One exception, in `/probe` only: when what an answer was based on isn't clear, the whole message is `What made you pick that?`. The verdict and the next question come on the following turn (`playbooks/probe.md`, section 5).

In `/sandbox`, check results take the verdict's place (each check pass or fail, with what was observed), and the next thing to do takes the question's place. The learner may work for a long time between turns, so the message must stand on its own.

In `/teach-back`, while the agent plays the student, the message is only the student's reply: no verdict line, no question number, no options. All file writes happen before it.

## Open exercise lines

When any command other than `/sandbox` writes `state.md`, re-read it first and carry these over unchanged, however much else is rewritten or compressed:
- the `- sandbox open:` line under `## Open flags`;
- the ` · PAID RUNNING: <resources>` ending of the next action, moved onto the new one. It can be there with no exercise open, because the learner may keep a resource after closing.

Only `/sandbox` changes or removes them. Never delete or archive a track that has that ending: its files are the only record of what is billing. Have the learner run `/sandbox <track>` to remove the resources first.

**An exercise earns no credit for what another command gave away.** When a command teaches an objective named on the `- sandbox open:` line, or reveals an answer that gives its idea away, write `taught YYYY-MM-DD by /<command>` in the `taught` field of that objective's line in `data/<track>/sandbox/<exercise>/exercise.md`. Keep what the field already holds, unless it is `none`, and change nothing else in that file. Write it before the message that gives the idea away. This covers `/drill`, the keys `/probe` reveals, the review of a full assessment, a mock debrief, the debrief of a `/teach-back`, and practice questions the learner asked for.

## Rules loaded on demand

Read these only when the task needs them. Each playbook names the ones it loads.

| File | Read when |
|---|---|
| `docs/rules/deep-topics.md` | Teaching, testing or probing `deep` rows or using `data/profile.md` |
| `docs/rules/questions.md` | Writing a new question (`/probe`, `/quiz`, `/drill`) |
| `docs/rules/question-bank.md` | Re-asking or writing `bank.md` items (`/quiz` practice, `/drill`, `/probe`) |
| `docs/rules/freshness.md` | Starting `/probe`, `/quiz`, `/drill`, `/sandbox` or `/teach-back` (quick source check), or a track marked `STALE` |
| `docs/rules/readiness.md` | Stating or recomputing a readiness verdict (`/quiz`, `/drill`, `/sandbox`, `/teach-back`, `/status`) |
| `docs/rules/voice-input.md` | Interpreting a learner's answer (any interactive session) |
| `docs/rules/paid-resources.md` | Offering a `/sandbox` option that needs anything outside the exercise folder, free or paid, or an exercise that lists a resource under `## Resources` |
| `docs/rules/interview.md` | Any command on a track whose `guidelines.md` says `Kind: interview`, or `/track-new` with a job description |
| `docs/rules/career.md` | Any command on a track whose `guidelines.md` says `Kind: career`, or `/track-new` with several job descriptions, a skill list or target roles (by `## ` section) |
| `docs/rules/book.md` | Ingesting a book with `scripts/ingest.sh`, attaching one with `/source-add`, reading a track's book through its `index.md`, or `/track-new` with a book file (by `## ` section) |
| `docs/rules/resume.md` | `/teach-back` or `/sandbox` finds a session or a close left unfinished (by `## ` section) |
| `docs/method.md` | Changing a playbook or the method itself |

## Deep-understanding topics

List here (or in `data/profile.md`) the topic areas you want taught to the "feels obviously true" standard. Leave empty if none.

- (your topic areas)

## Target date: ASAP by default

Every track's target date is `ASAP` unless the learner volunteers a date. Never ask for one. The one exception: for a `Kind: interview` track, `/track-new` asks once for the interview time and prep hours (`docs/rules/interview.md`). ASAP means: pace for the shortest realistic path to the goal. Rank targets by weight times gap, favour assessment blocks and the highest-weight weak objectives over breadth, and move on to the next track as soon as the current track's areas are `holding` or better with calibrated confidence. Say when a track looks ready.

## Truthfulness

- Facts must be right. If a fact feels even slightly uncertain, verify it against an authoritative source (official documentation, standards, primary texts, or run it) before it goes into a question, answer key, hint or note. A wrong key grades the learner against a lie.
- One exception: a wrong belief voiced in role during `/teach-back`. It is written in `key.md` with its correction before it is said, and the debrief corrects it.
- If no authoritative source exists for a fact, say so and mark it unverified. Verdicts are never softened or inflated.
- Sources change. Record the source and its version and date in `syllabus.md`, and flag staleness.

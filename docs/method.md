# Method: derived from LearnHarness

Source: https://github.com/amosblomqvist/learnharness (AGPL-3.0). Parts of this repo's playbooks and of this file are adapted from its `docs/teaching-methodology.md` and `src/agent/prompts/{prober,teacher,practice,shared}`, with changes (see `NOTICE`). This file restates those ideas, adapted to goal-directed learning of any subject.

## 1. What carries over, and what changes

LearnHarness separates three jobs that most study tools blur together:

| Job | LearnHarness | Here |
|---|---|---|
| Find what the learner holds | Probe: bracket each strand with a floor and a ceiling | `/probe` (brackets each strand with floor and ceiling, no teaching) |
| Install understanding | Teach: one reasoning step at a time, predict, then teach, then check | `/drill` |
| Make knowledge available under test conditions | Practice: retrieve from inactive memory, interleave, fresh surfaces, honest verdicts | `/quiz` |
| Show the knowledge by doing | Not one of its three jobs; added here | `/sandbox` |
| Show the knowledge by explaining it | Not one of its three jobs; added here | `/teach-back` |

A track differs from open-ended tutoring in one way: the goal is fixed up front, in the syllabus. `/track-new` settles it once, from an authoritative source or with the learner, so later sessions never re-interview them. The "goal" step collapses into reading `syllabus.md`, and the minimal tree is the dependency path from what the ledger shows to the objectives the syllabus weights.

**Doing is a separate job.** Probing, teaching and quizzing all work through questions. A question asks for one answer and then it is over. In real work the learner chooses a move, sees what happens and tries again. Some ideas are understood only that way. An exercise also differs in practice: it can span sessions, it needs somewhere to run, and it may need tearing down. So it has its own command and its own saved progress.

**A check plays the part of a question.** It is written before the attempt, like an answer key. It tests a result, not a method, so a sound solution the agent didn't expect still passes. It is proven first: it must fail on the starting files and pass on a real solution, or the learner is told it is unproven. Where a result can't be run, such as a letter, a rubric fixed in advance does the job. A failed check isn't a miss, because trying things is the work. What counts is what the attempt shows about an objective. Hints and teaching follow the same rules as in `/quiz` and `/drill`.

**Passing isn't enough.** A solution can pass by luck, by copying a pattern, or for a reason the learner has wrong. So the learner also explains why it works and predicts what one change would do. Without that, no row is promoted, and the gap goes to the drill queue. Each objective is judged on its own evidence. If another command teaches its idea while the exercise is open, that counts as teaching, and a later miss elsewhere outweighs an earlier pass here. A wrong belief about something outside the exercise goes straight to the drill queue, without costing the exercise anything. An exercise never sets `solid`. That still takes a fresh question in a later `/quiz`.

**Explaining is a separate job too.** Every other mode asks for an answer or teaches one. A learner can pick the right option, or finish an exercise, and still be unable to say how the thing works. Building the whole explanation in their own words shows gaps that a right answer hides. It isn't the last step of a drill, because an explanation given straight after teaching shows comprehension, not recall. So a topic taught the same day raises nothing.

**The student leads.** The learner explains and the agent plays a newcomer with a problem. The problem carries the conversation, so the learner always has something to respond to. The cost is that a question can give the answer away. So the points of a good explanation are fixed and verified first, and each reply is checked against them. To reach a missing point, the student describes a situation where it matters and asks what happens.

This isn't airtight. When the learner is stuck on one idea, a student under pressure asks leading questions, and early on it once stated a reason the learner hadn't given. So the follow-ups for each point are written with the key, before the talk. And before every reply the agent writes down which missing points it touches and checks that the reply doesn't hand them over.

That was tried with agents playing stuck learners. A separate agent judged every message of the student against the key:

| Trial | Sessions | Messages | Gave a point away | Borderline |
|---|---|---|---|---|
| Follow-ups and a written check | 5 | 78 | 4 | 28 |
| The same, and only four forms of question | 10 | 128 | 1 | 23 |
| The same, with tighter rules on situations | 10 | 119 | 2 | 22 |

In those trials the check asked what was left for the learner to supply. That alone wasn't enough: the agent noted what the learner had left to say, then sent a leading question anyway. All four led by their form, such as "how would the copies take any of that work?". So a question about a missing point may only ask what happens in a situation, why, how two statements that contradict each other fit together, or how the topic compares with its twin. A form is easier to check than a meaning. The one giveaway in the second trial was a comparison: a shop with one cashier, standing in for a database, already held the answer. Comparisons with something else were then ruled out, and so were questions that say where to look.

The aim was no clear giveaway in ten sessions, and that wasn't reached. The last trial had two. In one, the student carried a torch example over to the Sun, which was the learner's step to take. It didn't notice, and the row went up. In the other, a question about both options left one answer, and the learner stopped without answering. In a third session, a point was credited on a stretched quote, and the rule on reasons was tightened after that. Giveaways were rarer once the forms were restricted: 3 in 20 sessions, against 4 in 5. Tightening them further showed no gain, and with so few sessions the gap between one and two may be chance. The trials reused the same made-up learners, and one session of the second was judged without a complete key. A few small rules were added after the last trial.

With those rules, ten more sessions had one clear giveaway in 114 messages. The situation described the reason itself: a beam on a little patch, and the same beam stretched over a big one. The check had listed the reason as still missing, because it looked at the key and not at the message. So the check now asks for the easiest answer: what would someone who doesn't know the point most naturally say? If the message and that answer hold the point, the message is rewritten. Prepared follow-ups get the same test.

There is also a second look before grading. For each credited point, the agent covers the learner's reply, writes the easiest answer to the message before it, and drops the credit if that is enough. Just asking "did that give the point away?" didn't work: on a known giveaway it caught none in four tries, and the covered reply caught four.

Both were tried together in twenty sessions, with the same ten made-up learners twice:

| Trial | Sessions | Messages | Gave a point away | Credited anyway | Borderline |
|---|---|---|---|---|---|
| Before the change | 10 | 114 | 1 | 0 | 11 |
| Easiest answer and second look | 20 | 226 | 2 | 0 | 15 |

**The student gives points away about as often as before.** In both cases the agent did write an easiest answer, but one that made its question look safe. On known giveaways, a fresh agent given the same wording had caught 23 of 24. An agent in the middle of the talk seems to judge its own question too kindly. **The second look did its job:** it caught both, so neither was credited. It also dropped four points that the judge didn't call clear giveaways, three of them borderline, and that kept one row from going up. Sessions didn't get longer: 11.3 student messages on average, against 11.4.

A model playing a student can still say too much. Whether it notices during the talk or the second look finds it, that point isn't counted, for or against, and the debrief says so. The rest of the session still counts. That is one more reason a teach-back never sets `solid`: a fresh `/quiz` question has the last word.

**Shorter playbooks, same results.** `/teach-back` and `/sandbox` were then cut from 5,009 and 3,433 words to under 3,500 and 2,500, mostly by letting one rule do the work of several. An agent reads a playbook whole before the session starts, so every word costs time and context. Rare recovery steps moved to `docs/rules/resume.md`, and rules for anything outside the exercise folder to `docs/rules/paid-resources.md`. Five new made-up learners were run on both versions:

| `/teach-back` | Sessions | Messages | Gave a point away | Borderline |
|---|---|---|---|---|
| Before the cut | 5 | 44 | 0 | 1 |
| After the cut | 13 | 124 | 0 | 5 |

Ten of the 13 ran before a review of the cut, whose fixes the last three include. Every ledger result was judged fair in both versions. The judge faulted a detail of the debrief in 1 session before and 3 after. These learners were easier than the ones in the trials above, since the old version gave nothing away either. So the numbers show no harm, not an improvement. Three `/sandbox` cases, one of them cut off and resumed, ended with comparable results before and after. Paid resources, interview tracks, and a teach-back resumed after a cut-off weren't run.

**One set of rules for writing questions.** `/probe`, `/quiz` and `/drill` share `docs/rules/questions.md`. To test it, an agent saw only the options, with each word replaced by a number, and picked the likely key. In three full assessments before the rules were shared and three after, it found 26% and 24% of 60 keys, where chance is 25%. So the form of the options gave nothing away either way. An earlier version of the test used nonsense words and seemed to show a large giveaway, but the agent had recognised the subject. What did change is the key's letter: 10 of 15 were B in one practice and one drill session before, and 3 of 12 after. One of the three later assessments still had a question that hinted at another, so that rule helps at most.

**Pushback means edge cases.** The student doesn't argue or say "wrong". It takes what the learner just said to a limit, a failure or an exception, and asks what happens. A case that doesn't fit lets the learner find the hole and mend it, and what they end up with is what counts. Right explanations get edge cases too, so being pushed carries no verdict. When the pieces are there, the learner tells it once more from the start, to show that they hold together. Teaching waits for the debrief. That is also where anything false said in role is corrected.

**Reasons count, delivery doesn't.** A point given without its reason earns nothing, however fluent it sounds. Neither does a remark that only comes near the point. Filler, rambling and dictation errors cost nothing. If the transcription garbles a point beyond reading, it counts neither way. A clean explanation can take a row to `holding`. It never sets `solid`, for the same reason an exercise doesn't. On an interview track it can raise a level but never lowers one, and it never changes the count of core objectives at their bar, which rests on mock rounds. It can close an adjacent gap, as an exercise can.

An **interview track** (`Kind: interview` in `guidelines.md`) is the same loop aimed at one interview. Its source is a job description, frozen to a snapshot at intake so the target can't move. The learner's own context (recruiter notes, team, format) sits beside it. The deadline is real, so intake asks once for the interview time and prep hours. That is the only exception to "never ask for a date".

Most JDs are kitchen sinks, so the core of intake is judgement. Every item is tiered core, adjacent or noise on its fit with the role, never on the JD's own "required" labels. A yield filter keeps only what an interviewer asks about conceptually. Tool lists collapse into the concepts they share, with one anchor tool as vocabulary. Prep time caps the syllabus. One approval gate shows what was filtered out and what was cut for time, and the learner's corrections win. All interview behaviour lives in `docs/rules/interview.md`.

A resume is a set of claims, never evidence. Knowledge fades, and years don't prove depth, so a claim starts `unseen` like any objective. Claims are tiered and budgeted like JD items. Depth is measured on one ladder: define, explain how it works, weigh trade-offs, handle failure modes and scale. The ledger's `layers` column records it against a bar set by the wording. Multiple choice can only show the lower rungs; the upper ones need open answers. A claim that falls short of its bar is an overclaim. It is met by repair or by honest framing, never by editing the resume. Items only lived experience can cover are risks to frame, not things to study.

Practice is a **mock interview round**. The agent asks open questions in the interviewer's voice, on fresh scenarios. Follow-ups climb the depth ladder. No verdicts come until the debrief, so the round feels like the real thing. The debrief turns it into repair work: per question, the level reached, what a strong answer includes, and the overclaims shown. Misses go to the bank. Each round is one row in `assessments.md`, so later judgements rest on recorded mock evidence. Like full assessments, mock rounds never reuse bank items. `/drill` repairs to the bar and retests with open questions.

The plan follows the deadline. A **mode** (Cram, Sprint or Steady) is picked from the time left and prep hours. It is announced and can be switched. Every mode starts from the ledger, so switching never throws progress away. Readiness is as honest as on standard tracks, but measured differently. A **talkability map** marks each area solid, shaky or gap. **Done** is set only from recorded mock evidence: every core objective at its bar in a mock, no adjacent gap, every risk framed once. There is no manual override. The verdict line always shows the interview time. If that time passes first, the track says `Closed — not done` and keeps the remaining gaps on record. `/refresh` leaves the JD snapshot alone and re-checks only the fact sources.

A **career track** (`Kind: career`) aims at a kind of role instead of one interview. Preparing for the union of many postings would bury the learner, and preparing for one would leave holes. So it starts with a discussion of the role itself: what it is for, what it owns, what is expected. The learner speaks first, because a wrong picture of the job skews everything studied for it. Whole kinds of role can be inflated, so an ask isn't kept just because many postings repeat it. The test is whether someone doing the job well would be worse at it without that knowledge. Postings only show demand, and a role map adds what the job needs that they leave out. Coverage comes from merging: one idea that explains several tools is one objective. Depth is rationed, with a small core taken to trade-offs and the breadth around it only to how it works. Pace is rationed too. At most five objectives are open at once, so a long syllabus never shows up as a long list of debts. These limits are judgement, not measured results. The rules live in `docs/rules/career.md`, which reuses the interview rules and states only the differences.

A **book** can be a source kept beside the track, not read once and lost. `scripts/ingest.sh` turns it into page-marked text and an index under `data/<track>/sources/`, and sessions read only the slices they need. A book can start a track (`Kind: book`), or `/source-add` can attach it to any track, up to 3 per track, citing pages on existing objectives without changing the syllabus.

A book track ranks objectives by value and difficulty, never by page count. The value tiers are the interview ones (core, adjacent, noise), and noise is listed but never tested. `hard` marks what the book treats as subtle or what practitioners often get wrong. `needs:` records direct prerequisites, so the probe doesn't test what sits on a missed foundation, and the drill teaches the foundation first. The method doesn't change: probe, drill and quiz run as before. What changes is the ground they stand on. The drill teaches along the author's reasoning (the problem, the naive approach, why it breaks, the resolution) from the cited pages, and points to them for the full version. Keys cite pages. A book dates, so a version-sensitive fact is checked against current docs, and a disagreement is flagged, never silently overridden; `/refresh` re-checks only those flags. The bar is higher where it matters: core + hard objectives must be `solid`, with more fresh surfaces behind them. A learner who would rather read can read a chapter and then run `/quiz <track> <area>` for the area holding that chapter. All book behaviour lives in `docs/rules/book.md`.

Learner state and books stay private. Everything under `data/` is gitignored, and a tracked-file guard (`scripts/privacy.sh`, run by `make check`, CI and the optional pre-commit hook) fails if learner data, a book file, a stray email address or a learner-listed private string ever reaches the git index.

## 2. The principles, as applied

**Understanding is a graph, and the click comes from generators.** A track is full of loose facts such as limits, defaults and names. Memorised, they rot. The target is a few base facts from which many answers follow, for example "a security group is stateful, so return traffic is implicit". `notes.md` stores these generators, not flash-fact lists.

**One reasoning step at a time, and check every step.** A drill never lectures across several steps and then checks once. A miss is localised the moment it happens, and repaired before anything is built on it.

**Foundations are unconditional truths.** If a concept needs a base fact the learner doesn't hold, state it plainly, without caveats, and confirm it landed before building on it. If the base fact needs hedging, it isn't a foundation yet, so dig down.

**"How could I have discovered this?"** Facts feel arbitrary when there is no visible reason they had to be so. Each design choice in a service is motivated by a problem. Present the problem first, then the feature.

**Predict, then teach, then check.** The prediction motivates and opens the step. The check follows the teaching. They are different jobs and aren't interchangeable.

**Retrieval needs the target to be inactive.** A question about a concept named or taught moments ago measures comprehension, not availability. Questions must demand the concept from the situation alone. Hence: never announce the target, interleave domains by default, and retest on a fresh surface.

**Three question modes, in prerequisite order.** Recall (does it come to mind from a varied cue), Discrimination (does the right one beat a live confusable), Composition (does a multi-step scenario run as a whole). Failing a later layer often means the earlier one is weaker than it looked, so drop back and test it.

**Calibrate with confidence.** Every answer carries a stated confidence. Wrong with high confidence usually means a committed misconception, the strongest signal there is. Right with low confidence is usually fragile. This matters because real assessments punish confident wrong beliefs the most.

**Confidence isn't evidence of knowledge.** People guess at 90%, and reason soundly at 40%. So `/probe` also asks what an answer was based on, and that decides what the map records. A guess shows a gap whether it lands or not. A right answer taken from a clue in the question shows nothing about the learner, because the question failed. This relies on honesty: a guess with an invented reason still earns credit, until a fresh `/quiz` question tests it.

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
| Hands-on exercises: proven checks, learner-written solution, explanation, evidence per objective | `/sandbox` |
| Learner explains: points fixed first, edge cases, retelling, debrief | `/teach-back` |
| Source freshness diff, stable IDs, stale-fact re-verification | `/refresh` |
| Attaching a book to an existing track, page citations on objectives | `/source-add` |
| Context budget, turn format, read order, write-back | `AGENTS.md` |
| How a question is written | `docs/rules/questions.md` |
| On-demand rules (deep topics, questions, question bank, freshness, readiness, voice input, paid resources, interview, career, book, resume) | `docs/rules/` |

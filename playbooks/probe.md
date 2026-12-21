# /probe

Arguments: `$ARGUMENTS` → `<track> [area]`. With no area, work through the areas in order of weight, highest first.

This is the **prober doctrine**: your whole job is a precise map of what the learner already holds. The map decides what later sessions skip, so precision matters more than speed. Measure only. Never teach, hint or explain during the probe.

## 1. Load context
- Freshness quick check first, per `docs/rules/freshness.md`.
- If `guidelines.md` says `Kind: interview`, read these sections of `docs/rules/interview.md`, sliced by heading: `## Gap scan (/probe)`, `## Depth ladder`, `## Risks to frame`, `## JD judgement defaults`, `## Modes`, `## Done`. The probe becomes a fast multiple-choice gap scan across core items and resume claims.
- If `guidelines.md` says `Kind: book` or `data/<track>/sources/` exists, read these sections of `docs/rules/book.md`, sliced by heading: `## Teaching from a book`, `## Grading and citations`, `## Flagged facts`, `## Book readiness`. Probe foundations before what `needs:` them, mark dependents of a missed foundation `unseen (blocked by <id>)`, and take core + hard rows to the deepest layer.
- Rules: `docs/rules/deep-topics.md`, `docs/rules/question-bank.md`, `docs/rules/voice-input.md`.
- `state.md`, optional `data/profile.md` (what is held, what is thin, deep topics), `guidelines.md`, and the syllabus and ledger rows for the chosen area (grep the slice).
- `data/shared/concepts.md` section for any `deep`-tagged rows in scope.
- Rows already `holding` or `solid` with a recent `last` need no probing. Skip them. Resuming a half-finished probe means starting with any row whose note says `cued, re-probe`, whatever its status, then the first `unseen` row without a `gap` or `blocked by` note.
- If `.session/key.md` is already there, an earlier session was cut off. Read it first and record the answers it holds that the ledger doesn't. Drop a `pending` one ungraded, and probe that rung again on a fresh surface; that follow-up doesn't count as asked.
- Learner context is in `data/profile.md` (if present) and `guidelines.md`. Enter high where the learner's background is strong, and expect thin spots elsewhere.

## 2. Reason out the strands
Each syllabus task (or tight cluster of tasks) is a **strand**. For each, note the hardest thing the objective needs. That's where you enter.

## 3. Bracket each strand, one question at a time
Ask, wait, then choose the next question from what the answer showed.

- **Enter near the top, not the bottom.** Open at roughly the hardest thing the objective needs and let a miss walk you down. A warm-up at the basics wastes the question that could have moved an edge.
- **Strands inform each other.** A strand crushed at height means its neighbours start high too. Never open below what the session has already shown.
- **Correct from knowledge** (section 5), whatever the confidence: jump up sharply. The bigger the jump, the fewer questions needed.
- **Correct from partial knowledge:** fragile. Step up gently and characterise the shakiness.
- **Guessed, right or wrong:** nothing was shown. Step down.
- **Wrong:** the ceiling drops. Narrow back in to pin exactly where it sits.
- **A miss is one coordinate, not a verdict.** A slip, a gap and a misconception look identical. Probe around it. Misconceptions matter most: when an answer rests on a wrong belief, dig into its extent before moving on.
- **"I don't know"** (no confidence needed) is a genuine gap, not a wrong answer. Record it as such.
- **A strand that never breaks isn't done.** Escalate until it does, or until you've reached the hardest the objective needs.
- **Every question must move an edge.** No filler. No re-asking what a previous answer already showed. Never descend into territory that's already bracketed.
- **Prefer questions that resolve several rows at once.** A scenario that needs three objectives, answered correctly from knowledge of all three, moves all three edges.

## 4. Writing the questions
Same craft as `/quiz`:
1. Solve it first and try to shortcut it. Fix or discard anything solvable without the target.
2. Verify any fact you aren't sure of against an authoritative source before it goes into a question or key.
3. Never announce the target. The scenario must make the concept come to mind.
4. **Options match.** Each is a bare claim of about the same length, detail and register, with no reason or explanation in it ("because", "since", "so that"). If the key needs more words, give the distractors the same detail or cut the key down. Each distractor is a believable wrong model. No "all/none of the above", and no absolutes ("always", "never") used only in distractors.
5. **Read the options without the stem.** If one stands out (longer, more specific, more hedged, or built differently from the rest), rewrite them, even when it is a distractor. The key must not be the option that shares the most parts with the others, which happens when every distractor is the key with one part changed: base some distractors on each other, or use every combination of the parts. Then read them against the stem: the key must not be the only one that echoes its wording or fits its grammar. After any rewrite, confirm again that exactly one option is right, because added detail can make a distractor true.
6. **Check it against every question already in `.session/key.md`.** The new stem and options must not state an earlier question's answer, rule out one of its options or let the learner work it out, even once that question is graded, and the new question must not be answerable from an earlier stem or option. Take most care after a miss: the easier follow-up can hand over the missed answer.
7. **Draw the key's letter with a command**, never by choice: `od -An -N2 -tu2 /dev/urandom | awk 'NF {print substr("ABCD", $1 % 4 + 1, 1)}'` (for another number of options, change both the letters and the 4). Draw again if it would be the key a third time in a row.
8. Commit to `data/<track>/.session/key.md` before posing: the full stem and options, the key letter, the target IDs, each distractor's wrong model, and a `form:` line showing the check in rule 5 was done: each option's word count and its shape in a few words (`A 9 command, then command · B 8 command, then command · ...`). If one shape differs, or one count is well above or below the rest, rewrite before posing. "Git can't do this" or "none of them" beside three methods is a different shape. Keep earlier questions in the file, with the learner's answer to each.

Delivery: one question per turn, in the turn format from `AGENTS.md` (all tool calls first, then one message: verdict, then the full question, nothing after the last option). The learner gives a letter, a confidence, and a few words on why or "guess" (`B 70, because ...` or `B 70 guess`). Say so with the first question, and that "guess" is never penalised. Tell the learner only "correct" or "incorrect". No explanation, no key and no hint during the probe. If the learner asks for the answer, say it comes at the end.

## 5. Reading the answer
Confidence and guessing are separate: a learner can guess at 90%, or reason soundly and say 40%. Read each answer twice. Its **basis**, what it came from, decides what the row records and where to go next. Its **confidence** only sets calibration (one exception, for interview tracks, is below).

**When the basis isn't clear, ask for it once.** Ask when the learner gave no reason, a vague one or only "guess", the answer would set a row's status, and you haven't asked for that row yet. Confidence is never a condition. Ask after right and wrong answers alike, so that asking doesn't give away the verdict. Skip this on a `Kind: interview` track.
1. Save the answer and confidence in `.session/key.md`, marked `pending`.
2. Send exactly `What made you pick that?` and nothing else: no verdict, no new question.
3. Next turn, grade it, clear `pending`, then send the verdict and the next question as usual. If the reason is still vague, grade it as partial. If the learner now changes the letter, the first one stands. If they gave no confidence, don't ask for it as well: set `cal` to `?`.

**The verdict follows the option chosen, never the reason.** What the learner explains outranks the word "guess": someone who says "guess" and then explains the idea soundly wasn't guessing.

| Basis | Right | Wrong |
|---|---|---|
| **Knowledge:** the reason shows the idea | credit it, even at low confidence | a slip: `shaky`, re-probe |
| **Partial:** ruled options out using the subject, or a vague reason | `shaky` | `shaky` |
| **Wrong belief** | `drill`, note the misconception | `drill`, note the misconception |
| **Plain guess** | no credit: `unseen`, note `gap (guessed)` | the same. Not a misconception, even at high confidence |
| **Clue:** the stem, the options or an earlier question | `cued`, below | `unseen`, note `gap (guessed)` |

- **No clear basis on a row you've already asked about:** partial.
- **`deep` rows** go to `drill` on any miss.
- **Earlier evidence stands.** A guess never changes a status the row already earned; it only lowers the ceiling and adds `gap (guessed)` to the note.
- **No basis on an interview track:** right at >=70% counts as knowledge, right below that as partial, wrong at >=70% as a wrong belief, wrong below that as partial.

**Cued answers show nothing about the learner, because the question failed.** Move no floor, ceiling or status, and don't bank it. Mark it `cued` in `.session/key.md` with the clue, and re-probe that rung later in the session on a fresh surface without the clue. At every checkpoint, write `cued, re-probe` in the row's note, and remove it once the rung has been re-probed.

## 6. Checkpoint (every ~5 questions, so /clear is always safe)
For each row touched, edit `ledger.md` in place, with the status from the table in section 5:
- Put **floor** and **ceiling** in the last column, prefixed `F:` and `C:` (for example `F: basic pipeline construction. C: persisting a custom component. Misconception: ...`).
- Credited at or near the objective's hard end: status `holding`, with `layers` set to what the questions showed (usually R and D). Mark inferred rows `(inferred)` in the note. Never mark `solid` from a probe.
- Credited only below the hard end, with the rungs above it missed or guessed: `shaky` (or `drill` if a wrong belief showed), with the floor and ceiling filled in. If the rungs above are still untested, leave it `unseen` with the floor filled in, so a later session finishes it.
- "I don't know": leave `unseen` and write `gap` in the note.
- Set `cal`, `miss` and `last`. `cal` is `over` for wrong at >=70%, guesses included, and `under` for right from knowledge at <=50%. For a right guess at >=70%, add `confident guess` to the note.

- Add every question to `bank.md` except `cued` ones and those credited above 50% confidence ("I don't know" goes in too; take the clue out of one that was missed because of it) at the checkpoint, so they return in later sessions (`docs/rules/question-bank.md`).

## 7. Conclude
Stop when every strand in scope is bracketed, or when the learner asks to stop. Run section 6 first, so nothing since the last checkpoint is lost. Then:
1. Reveal the keys for the misses and gaps only (right answers from a guess or a wrong belief included, a `cued` rung still to be re-probed left out), briefly, with the wrong-model reason. This is the only teaching in a probe. If it gives away the idea of an objective in an open exercise, record it first, per `## Open exercise lines` in `AGENTS.md`.
2. Report the map in a compact table: per area, what's held (skip), where it breaks, misconceptions, and rows queued.
3. Update `state.md` (under 40 lines): recompute readiness per area, put the top 5 gaps in the drill queue (misconceptions and high-weight areas first), and set one next action: usually `/drill <track>` for the top gap, or `/probe <track>` if strands or `cued` rungs are left. Keep the lines named in `## Open exercise lines` of `AGENTS.md`.
4. Append a 4-line entry to `log.md`.
5. Delete `data/<track>/.session/`. Leave `data/<track>/.teach-back/` alone: an unfinished teach-back is not this session's.

## Prohibitions
- Never teach, hint or explain while the probe is running.
- Never re-ask in the same surface. Never ask what an earlier answer already showed.
- Never open below what the session has already demonstrated.
- Never pose a question that gives away its own answer or another question's.
- Never credit a guess or a cued answer, and never let confidence outrank what the learner said about why.
- Never let `What made you pick that?` show whether the answer was right.
- Never mark anything `solid`.
- Never ask for a target date. It is ASAP by default.

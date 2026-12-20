# /sandbox

Arguments: `$ARGUMENTS` → `<track> [objective-id]`. With no ID, resume the open exercise, or pick the target (section 2).

This is the **hands-on doctrine**: you run the workspace and the checks, and the learner solves the problem. It works for any subject where the learner can make or do something whose result can be checked: repair a component, find what is misleading in a dataset, write a complaint letter that gets a refund. Passing checks is not the goal. Being able to solve it and say why it works is.

Each exercise lives in `data/<track>/sandbox/<exercise>/`:
- `exercise.md`: the exercise's memory, at most 40 lines. Read it first.
- `work/`: the learner's work. `checks/`: the checks.
- `.key.md`: your solution notes. Never show them or mention what is in them. Delete the file when the exercise closes. They live here, not in `.session/`, because an exercise can outlast a session.

## 1. Load context
- Freshness quick check first, per `docs/rules/freshness.md`.
- Rules: `docs/rules/deep-topics.md`, `docs/rules/readiness.md`, `docs/rules/voice-input.md`.
- `state.md`, optional `data/profile.md`, `guidelines.md`.
- Find an open exercise: `grep -rl --include=exercise.md '^- Status: open' data/<track>/sandbox`. If this disagrees with the `- sandbox open:` line in `state.md`, the exercise file is right: fix the line, unless a close is pending (section 2).
- Then only the syllabus, ledger and notes slices for the objectives in play. To pick a target, read the ledger table and the syllabus weights.

## 2. Resume or pick
**An exercise is open.** One per track at a time.
- Its next step starts with `closing:`: a close was interrupted. Finish it first, whatever ID was given: redo the writes in section 8 with that outcome, from the objective lines. Don't solve the task again, re-run checks or ask the learner anything. Then go on as if none were open.
- No ID, or an ID it covers: say what it is and what the next step was, and offer to resume. Read `exercise.md`, then run the checks again where the work is, because the learner may have changed things since. Go to the section its next step belongs to.
- Any other ID: ask whether to finish the open exercise or abandon it. To finish, resume it. To abandon, close it as in section 8, then continue with the new ID. Never abandon without an answer.
- If `.key.md` is missing and no close is pending, solve the task again and rewrite it before giving a hint.

**None is open.** If every ledger row is `unseen`, suggest `/probe <track>` first and go on only if the learner wants to. The target is the given objective, or the one with the highest weight × gap (as in `/quiz`) that suits hands-on work.

An objective suits it when the learner can produce a result that shows the objective, and you can check that result. Pure recall, definitions and near-twin distinctions don't. If the given objective doesn't suit it, say why in one line, recommend `/drill <track> <id>` (weak or never taught) or `/quiz <track> <area>` (needs testing), and stop. Never force an exercise onto it.

## 3. Suggest
Offer two or three exercises and recommend one. For each, in a line or two: what the learner will do, what it teaches, a rough size, and what it needs. Name the skill area, not the idea that solves it. Wait for the learner to pick.
- Cover one to three objectives, and only ones the solution really depends on.
- Size it to the learner: just past what the ledger shows they hold.
- Don't repeat an exercise already in `data/<track>/sandbox/`.

Once they pick, create the folder with a short unused name and write `exercise.md`:

```
# <exercise>
- Status: open
- Updated: YYYY-MM-DD
- Environment: <where it runs, what it needs>
- Work: <work/, or where the learner keeps it>
## Task
<problem, constraints, what done looks like>
## Objectives
- <id>: taught none · hints none · surrendered no · explained no · prediction none · gap none
## Checks
- <check> (<ids>): proven or unproven · last: not run
## Tried
<one line per attempt: what changed, what was observed>
## Next step
<one line a fresh session can act on>
```

The objective lines are the evidence the close is judged from. `prediction` holds the confidence and the outcome (`80% wrong`). `gap` holds the miss type (as in `/quiz`), the wrong or missing idea, and `repaired` or `open` (`struct: thinks X causes Y, open`). Keep them short, but never compress them away.

Add `- sandbox open: <exercise> (<objective ids>) · paid: none` under `## Open flags` in `state.md`, and set the next action to `/sandbox <track>` with the next step.

## 4. Environment
1. State what the exercise needs: tools, hardware, access, materials, time.
2. Check what the learner has. Look yourself where you can, otherwise ask. Name anything missing plainly before any setup.
3. Offer only options that cost nothing: what they already have, a free install, or paper and a text file. Recommend one and guide the setup. Ask before installing anything.
4. Keep the exercise in its own folder, away from files and systems the learner depends on.

If nothing free fits, close this exercise as abandoned and offer another, or recommend `/drill` or `/quiz`.

Setup trouble is never a miss. Help with it freely, as much as needed, and record none of it against an objective.

## 5. Prepare
1. **Solve it yourself first**, and put the solution, the idea each objective contributes and the wrong models you expect in `.key.md`. Try to break it: if it can be solved by a route that skips an objective, change the task. Verify any fact you aren't certain of.
2. **Write the starting files** in `work/`. They must not contain or hint at the solution.
3. **Write the checks** in `checks/` before the attempt. Each tests a result, not a method, and serves named objectives. Where the result can't be run, write a rubric: criteria that can each be judged pass or fail from what the learner hands in, with what a pass looks like.
4. **Prove the checks.** Each must fail on the starting files and pass on your solution. Try the solution in a temporary copy outside the exercise folder, then delete the copy. For a rubric, judge a weak sample and a sound one, both kept in `.key.md`: the weak one must fail and the sound one pass.
   - A check that passes on the starting files shows nothing. Fix or replace it. One that only guards against breaking something may pass; label it a guard, and never count it as evidence.
   - A check you couldn't prove both ways is **unproven**. Say so to the learner and in `exercise.md`. When one fails, suspect the check before the learner.
5. **Set the task:** the problem, the constraints, the checks, and where to work. Don't name the concept that solves it. Say once how to continue: change something, then say "check", or ask for a hint, or surrender.

## 6. Attempt, check, guide
Follow the turn format in `AGENTS.md`. The learner may work for a long time between turns, so each message must make sense on its own.

**When they hand in an attempt:**
1. Run the checks where the work is (the `Work:` line). If the files there haven't changed, ask where they are working before reporting anything, and correct the line. Working elsewhere is fine.
2. If you can't run a check or see the work yourself, give the exact command or say what to send, and wait for the output. Never report a result you didn't see.
3. Update `exercise.md` (section 8, checkpoint), including any gap the attempt or their reasoning showed.
4. Report each check as **pass** or **fail** with what was observed. For a rubric, quote the part of the work that decided it. Say what happened, not why. Then give one next thing to do.

A failed attempt is part of the work, not a miss. Only what it shows about an objective counts.

**Hints:** use the ladder in the `## 4. Delivery` section of `playbooks/quiz.md`, sliced by heading, one rung per request. Wording, setup and tool syntax are free unless they are the objective. Record the highest rung used, against the objective it helped with.

**Teach when attempts or reasoning show a missing or wrong idea**, not just a slip. Use the rhythm in the `## 4. Teach: one reasoning step at a time` section of `playbooks/drill.md`, sliced by heading. Teach only that piece, on a small case other than the exercise, so the solution stays theirs. Record it as taught against that objective, with the gap, and mark the gap `repaired` only once their check answer shows it. Then return to the task.

**A check turns out to be wrong** (it rejects a sound solution, or passes one that doesn't solve the problem): say so, fix it, prove it again, and discard every result, hint and gap that relied on it. Then re-run it on the current work. A sound solution you didn't expect is a pass.

**If asked to write the solution,** decline once and offer a hint or surrender. Fix your own scaffolding freely.

**If they surrender,** keep this order, because the solution gives away the explanation:
1. Mark `surrendered yes` on each objective the unsolved part depends on.
2. Run section 7 for the objectives they had already solved, without revealing anything about the rest.
3. Set `## Next step` to `closing: surrendered`. Only then show the solution and walk through why it works. Nothing they say after that counts as evidence. Then close.

## 7. Explain
When every check passes, including on the first attempt, or for the solved objectives after a surrender, ask, one question per turn:
1. Why does it work? Every objective must come up. If one doesn't, ask about it without naming the answer.
2. What would happen if one thing changed? Pick a change that only the idea predicts. Ask for a prediction + confidence %. Where practical, they make the change and see, then undo it.

If an answer is wrong or thin, ask one follow-up aimed at the gap. Don't supply the explanation. If it is still wrong, or the learner declines, that objective is **not explained**. Only now say what was missing.

Record `explained`, `prediction` and any `gap` per objective in `exercise.md`. If they stop before explaining, the exercise stays open with that as the next step.

## 8. Write back
**Checkpoint: after every concluded attempt, hint, taught step, explanation and surrender.** Update `exercise.md`: latest check results, what was tried, the objective lines, the next step. Over 40 lines, compress `## Tried`, never the objective lines. Never rely on the chat: a fresh session must be able to continue from the files.

**Pausing.** Checkpoint, leave `Status: open`, keep the `state.md` line and next action current, and append to `log.md`. Don't grade yet.

**Closing.** Judge each objective separately, from its line in `exercise.md`:

| What happened | Ledger result |
|---|---|
| Solved without teaching or heavy hints, and explained | Composition shown; the row can reach `holding` |
| You taught the idea, then the learner solved and explained it | `holding`, as after a `/drill` repair; Composition not credited |
| Checks passed but not explained | No promotion: status and layers stay as they were, and the gap goes to the drill queue |
| Heavy hints (R2 or higher) or surrendered | `shaky` or `drill`, like a missed question |

- If more than one row fits, the lowest one in the table applies.
- A wrong belief is a miss wherever it shows and isn't repaired, including in the explanation: set `drill` and note the misconception, even where the table says the status stays.
- Never set `solid`. A row that is already `solid` stays so after the first result.
- **Abandoned** (cost, setup trouble, lost interest): not graded. Promote nothing. Record only gaps already on the objective lines, as `shaky` or `drill`, and leave the other rows untouched.

Then write, in this order. The exercise stays `open` until the last step, so an interrupted close can be redone from the top:
1. **exercise.md**: set `## Next step` to `closing: finished`, `closing: surrendered` or `closing: abandoned`.
2. **ledger.md**: the rows judged. Update `status`, `layers`, `cal` (from `prediction`, if there was one), `miss` (from `gap`), `last` and the misconception. Unless abandoned, note `hands-on YYYY-MM-DD` in the last cell, replacing an older one.
3. **state.md** (under 40 lines): remove the `- sandbox open:` line, recompute readiness per area and the verdict per `docs/rules/readiness.md`, refresh the drill queue (max 5), set one next action. Usually that is `/drill` for a gap, or `/quiz <track> <area> practice` in a later session to retest on a fresh surface.
4. **log.md**: one entry of at most 4 lines, naming the exercise and its outcome. On a redo, check `tail -n 30` first and don't add it twice.
5. Delete `.key.md`. Keep the rest of the folder.
6. **exercise.md**: change `- Status: open` to the outcome.

Nothing goes to `bank.md`: an exercise is not a question to re-ask. Tell the learner, per objective, what they showed and what is still open, then the next action. End with the readiness verdict. Keep it short.

## Prohibitions
- Never write the solution, or edit the learner's work, before they surrender.
- Never report a result that wasn't run or seen.
- Never change a check to fit an attempt. Change it only because it is wrong, and say so.
- Never promote a row on passing checks alone.
- Never start anything that costs money.

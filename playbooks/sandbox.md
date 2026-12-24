# /sandbox

Arguments: `$ARGUMENTS` → `<track> [objective-id]`.

You run the workspace and checks; the learner solves the problem.

Each exercise lives in `data/<track>/sandbox/<exercise>/`:
- `exercise.md`: the exercise's memory, at most 40 lines. Read it first.
- `work/`: the learner's work. `checks/`: the checks.
- `.key.md`: your solution notes. Never show or mention them.

## 1. Load context
- Freshness quick check first, per `docs/rules/freshness.md`.
- If `guidelines.md` says `Kind: interview`, read these sections of `docs/rules/interview.md`, sliced by heading: `## Sandbox (/sandbox)`, `## Depth ladder`, `## Risks to frame`, `## JD judgement defaults`, `## Yield filter`, `## Modes`, `## Done`. They decide whether an exercise is allowed now and replace what section 8 writes to `layers` and `assessments.md`.
- If `guidelines.md` says `Kind: career`, read these sections of `docs/rules/career.md`, sliced by heading: `## Career defaults`, `## Focus set`, `## Career sessions`, `## Interview-ready`. They name the interview sections that replace what section 8 writes to `layers` and `assessments.md`.
- If `guidelines.md` says `Kind: book` or `data/<track>/sources/` exists, read these sections of `docs/rules/book.md`, sliced by heading: `## Teaching from a book`, `## Grading and citations`, `## Flagged facts`, `## Book readiness`.
- Rules: `docs/rules/deep-topics.md`, `docs/rules/readiness.md`, `docs/rules/voice-input.md`.
- `state.md`, optional `data/profile.md`, `guidelines.md`.
- Find an open exercise: `grep -rl --include=exercise.md '^- Status: open' data/<track>/sandbox`. If the `- sandbox open:` line in `state.md` disagrees, fix the line, unless a close is pending.
- Find resources still up, in closed exercises too: `grep -rE --include=exercise.md '· (running|stopped)$' data/<track>/sandbox`. Correct the next action's ending to match.
- **Whenever you write the next action,** end it with ` · PAID RUNNING: <resources>` if that search finds anything on the track that still bills. Mark a stopped one `(stopped, still billed)`.
- Then only the slices for the objectives in play. To pick a target, the ledger table and the syllabus weights.

## 2. Resume or pick
**Something paid is still up.** Say so first: what, since when, and the estimated cost so far. Check it as in "Keep watch" in `docs/rules/paid-resources.md`. If it belongs to a closed exercise, offer to remove it now.

**An exercise is open.** One per track at a time. First mark `repaired` any open gap that a `/drill` has clearly repaired since.
- Its next step starts with `closing:`: a close was interrupted. Follow `## Sandbox` in `docs/rules/resume.md` first, whatever ID was given.
- No ID, or an ID it covers: say what it is and what the next step was, and offer to resume. Run the checks again where the work is. If that means restarting or rebuilding something paid, give the cost first and wait for a yes. Then go to the section its next step belongs to. If `.key.md` is missing, solve the task again and rewrite it first.
- They decline, or gave another ID that suits hands-on work: ask whether to leave it paused or abandon it (section 8). Paused, go through **Pausing**, start no other exercise, and recommend `/quiz`, or `/drill` on a concept outside it. Abandoned, go on with the new ID.

**None is open.** If every ledger row is `unseen`, suggest `/probe <track>` once. The target is the given objective, or the one with the highest weight × gap that suits hands-on work: the learner can produce a result that shows it, and you can check that result. Pure recall, definitions and near-twin distinctions don't suit it: say why in one line, recommend `/drill <track> <id>` (weak or never taught) or `/quiz <track> <area>` (needs testing), and stop.

**Whole-target exercise.** Only when the track's Target names something to build or operate, never on interview tracks. With no ID given, offer it once most rows are `holding` or better and `assessments.md` has no `S` row. After a try that didn't earn one, `/drill` its weak objectives first, then change the conditions.

## 3. Suggest
Offer two or three exercises and recommend one. For each: the work, what it teaches, its size, and what it needs, likely costs included. Name the skill area, not the idea that solves it.
- Cover one to three objectives, and only ones the solution really depends on. A whole-target exercise covers every objective its Target needs.
- Size it just past what the ledger shows they hold.
- Don't repeat an exercise already in `data/<track>/sandbox/`, unless setup or cost ended it.

Once they pick, create the folder with a short unused name and write `exercise.md`:

```
# <exercise>
- Status: open
- Updated: YYYY-MM-DD
- Environment: <where it runs, what it needs>
- Work: <work/, or where the learner keeps it>
- Whole target: <yes or no>
## Task
<problem, constraints, what done looks like>
## Objectives
- <id>: taught none · hints none · surrendered no · explained no · prediction none · gap none
## Checks
- <check> (<ids>): proven, unproven or guard · last: not run
## Resources
none
## Tried
<one line per attempt: what changed, what was observed>
## Next step
<one line a fresh session can act on>
```

The objective lines are the evidence the close is judged from. Date each `taught`, `explained` and `gap`. A `taught YYYY-MM-DD by /<command>` from another command counts like your own. Write a `prediction` as `80% wrong`, and a `gap` as `struct: thinks X causes Y, open YYYY-MM-DD` (miss type as in `/quiz`, idea, `open` or `repaired`).

**A wrong belief about an objective outside the exercise** goes straight to that objective's ledger row, whatever becomes of the exercise: `drill`, miss `struct`, `cal` over if they were confident (>=70%), and the misconception. Add it to the drill queue.

Add `- sandbox open: <exercise> (<objective ids>) · paid: none` under `## Open flags` in `state.md`, and set the next action to `/sandbox <track>: resume <exercise>`, ending as in section 1.

## 4. Environment
If the exercise needs only the chat, go to section 5.

1. **Limits first.** Compare what the exercise needs (tools, hardware, access, materials, time) with what the learner has. Name what is missing before any setup.
2. **If a smaller setup would hide the effect being taught,** say so, and say what size would show it, without naming the idea that solves the task.
3. **Offer places to run it:** first what they have or can already reach, then a suitable provider. Recommend one, free if it shows the effect. Ask before installing.
4. **Keep it separate** from what the learner depends on, in its own folder, project or account.

If no place shows the effect, or the learner declines them all, close this exercise as abandoned (section 8) and offer another, or `/drill` or `/quiz`. Setup trouble is never a miss.

**Anything outside the exercise folder** (an account, metered use of one they have, a server, a cloud resource, free ones too): read `docs/rules/paid-resources.md` before offering it, and whenever `## Resources` lists a resource. Anything that can bill needs an estimate and a yes before it is created or used, and the learner creates it, never you.

**Credentials** never go into files, chat or command output. If the learner pastes one, don't repeat or store it, and tell them to replace it.

## 5. Prepare
1. **Solve it yourself first**, and put the solution, each objective's idea and the wrong models you expect in `.key.md`. If a route skips an objective, change the task.
2. **Write the starting files** in `work/`. They must not hint at the solution.
3. **Write the checks** in `checks/` before the attempt. Each tests a result, not a method, and serves named objectives. Where the result can't be run, write a rubric: criteria that can each be judged pass or fail, with what a pass looks like.
4. **Prove the checks.** Each must fail on the starting files and pass on your solution. Try the solution in a temporary copy kept outside the exercise folder, then delete it. For a rubric, judge a weak sample and a sound one, both kept in `.key.md`.
   - A check that passes on the starting files shows nothing: replace it. One that only guards against breaking something may pass; label it a guard, and never count it as evidence.
   - An effect that doesn't show every time (a race, timing, chance) needs repeats built into the check, enough for the starting files to fail every time.
   - A check you couldn't prove both ways is **unproven**. Tell the learner. When one fails, suspect the check first. A whole-target exercise earns no `S` row without a proven check for every objective.
5. **Set the task:** the problem, the constraints, the checks, and where to work. Don't name the concept that solves it. Say once how to continue: say "check", ask for a hint, or surrender.

## 6. Attempt, check, guide
**When they hand in an attempt:**
1. Run the checks where the work is (the `Work:` line). Work done in the chat: copy each draft verbatim into `work/` first. If the files haven't changed, ask where they are working.
2. If you can't run a check or see the work, say exactly what to run or send, and wait.
3. Update `exercise.md` (section 8, checkpoint), including any gap shown.
4. Report each check as **pass** or **fail** with what was observed. For a rubric, quote the part of the work that decided it. Say what happened, not why. Then give one next thing to do. A failed attempt isn't a miss: only what it shows about an objective counts.

**Hints:** use the ladder in the `## 4. Delivery` section of `playbooks/quiz.md`, one rung per request. Setup and tool syntax are free unless they are the objective. Record the highest rung used against the objectives it gave something away about.

**Teach when attempts or reasoning show a missing or wrong idea**, not just a slip. Use the rhythm in the `## 4. Teach: one reasoning step at a time` section of `playbooks/drill.md`. Teach only that piece, on a small case other than the exercise. Record it as taught, with the gap, against those objectives too, and mark the gap `repaired` only once their check answer shows it. Then return to the task.

**A check turns out to be wrong** (it rejects a sound solution, or passes one that doesn't solve the problem): say so, fix it, prove it again, and discard every result, hint and gap that relied on it. Keep the rung of a hint that gave away part of the real solution.

**If they surrender,** keep this order, because the solution gives away the explanation:
1. Mark `surrendered yes` on each objective the unsolved part depends on.
2. Run section 7 for the objectives they had already solved, without revealing anything about the unsolved part.
3. Set `## Next step` to `closing: surrendered`. Only then show the solution and walk through why it works. Nothing they say after that counts as evidence. Then close.

## 7. Explain
When every check passes, or for the solved objectives after a surrender, ask, one question per turn:
1. Why does it work? If an objective doesn't come up, ask about it without naming the answer.
2. For each objective being explained: what would happen if one thing changed? Pick one that only the idea predicts, and ask for a prediction + confidence %. Then try it on a temporary copy.

If an answer is wrong or thin, ask one follow-up aimed at the gap, without supplying the explanation. If it is still wrong, or they decline, that objective is **not explained**. Only now say what was missing.

Record `explained`, `prediction` and any `gap` per objective in `exercise.md`. If they stop before explaining, treat it as a pause (section 8), with that as the next step.

## 8. Write back
**Checkpoint: after every concluded attempt, hint, taught step, explanation and surrender.** Update every part of `exercise.md` that changed. Over 40 lines, compress `## Tried`, then the checks and `removed` resources, never an objective line or a resource still up.

**Pausing.** Checkpoint, leave `Status: open`, keep the `state.md` line and the next action's ending current, and append to `log.md`. Don't grade yet. If `## Resources` lists a resource, stop or tear down what is paid per `docs/rules/paid-resources.md`.

**Closing.** Judge each objective separately, from its line in `exercise.md`:

| What happened | Ledger result |
|---|---|
| Solved without teaching or heavy hints, and explained | Composition shown; the row can reach `holding` |
| The idea was taught, here or by another command, then the learner solved and explained it | `holding`, as after a `/drill` repair, with no new layer |
| Checks passed but not explained | Status and layers stay, and the gap goes to the drill queue |
| Heavy hints (R2 or higher) or surrendered | `shaky` or `drill`, like a missed question |

- If several rows fit, the lowest applies.
- A wrong belief that isn't repaired, wherever it showed, sets `drill` with the misconception noted, whatever the table says.
- **Newer results elsewhere stand.** If a row was missed elsewhere, or got a `source changed` note, after this exercise's evidence for it (its `explained` or `gap` date), leave it alone and write no `S` row, unless an open gap here, newer than any `source changed` note, sets it to `drill`.
- Never set `solid`. An already `solid` row stays so after the first result.
- **Abandoned:** not graded. Record only gaps already on the objective lines, as `shaky` or `drill`.

Then, in this order, so that an interrupted close can be redone:
1. **exercise.md**: set `## Next step` to `closing: finished`, `closing: surrendered` or `closing: abandoned, <why>`.
2. **Teardown**, if `## Resources` lists a resource, per `docs/rules/paid-resources.md`. Go on only when every resource line is `removed` or marked `kept` by the learner's choice. Until then the exercise stays open.
3. **ledger.md**: the rows judged, unless `/refresh` has removed one. Update `status`, `layers`, `cal` (only from a `prediction`), `miss` (from `gap`), `last` and the misconception. Unless abandoned, note `hands-on YYYY-MM-DD` in the last cell, replacing an older one.
4. **assessments.md**, only if `Whole target:` is `yes`, and every objective the exercise covers has a proven check and landed in the table's first row with no wrong belief left: append the next `S` row (`S1`, `S2`, ...): `| S1 | YYYY-MM-DD | - | - | - | - | sandbox: <exercise>, whole target, solved unaided and explained |`.
5. **state.md** (under 40 lines): remove the `- sandbox open:` line, recompute readiness per area and the verdict per `docs/rules/readiness.md`, refresh the drill queue (max 5), set one next action, ending as in section 1. Usually `/drill` for a gap, or `/quiz <track> <area> practice` in a later session.
6. **log.md**: one entry of at most 4 lines, with the exercise and its outcome.
7. Delete only `.key.md`.
8. **exercise.md**: change `- Status: open` to `finished`, `surrendered` or `abandoned`.

Nothing goes to `bank.md`. Tell the learner, per objective, what they showed and what is still open, then the next action and the readiness verdict.

## Prohibitions
Never write the solution or edit the learner's work before they explicitly surrender (offer a hint instead), report a result nobody saw, change a check to fit an attempt, or promote a row on passing checks alone.

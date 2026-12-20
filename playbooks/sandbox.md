# /sandbox

Arguments: `$ARGUMENTS` → `<track> [objective-id]`. With no ID, resume the open exercise, or pick the target (section 2).

This is the **hands-on doctrine**: you run the workspace and the checks, and the learner solves the problem. It works for any subject where the learner makes or does something whose result can be checked: repair a component, find what is misleading in a dataset, write a complaint letter that gets a refund. The goal is to solve it and say why it works, not to pass checks.

Each exercise lives in `data/<track>/sandbox/<exercise>/`:
- `exercise.md`: the exercise's memory, at most 40 lines. Only the objective lines of a whole-target exercise may take it over. Read it first.
- `work/`: the learner's work. `checks/`: the checks.
- `.key.md`: your solution notes. Never show or mention them. Delete the file when the exercise closes. It isn't in `.session/` because an exercise can outlast a session.

## 1. Load context
- Freshness quick check first, per `docs/rules/freshness.md`.
- If `guidelines.md` says `Kind: interview`, read these sections of `docs/rules/interview.md`, sliced by heading: `## Sandbox (/sandbox)`, `## Depth ladder`, `## Risks to frame`, `## JD judgement defaults`, `## Yield filter`, `## Modes`, `## Done`. They decide whether an exercise is allowed now and replace what section 8 writes to `layers` and `assessments.md`.
- If `guidelines.md` says `Kind: book` or `data/<track>/sources/` exists, read these sections of `docs/rules/book.md`, sliced by heading: `## Teaching from a book`, `## Grading and citations`, `## Flagged facts`, `## Book readiness`. Exercises draw on the pages the objective cites.
- Rules: `docs/rules/deep-topics.md`, `docs/rules/readiness.md`, `docs/rules/voice-input.md`.
- `state.md`, optional `data/profile.md`, `guidelines.md`.
- Find an open exercise: `grep -rl --include=exercise.md '^- Status: open' data/<track>/sandbox`. If this disagrees with the `- sandbox open:` line in `state.md`, the exercise file is right: fix the line, unless a close is pending (section 2).
- Find resources still up, in closed exercises too: `grep -rE --include=exercise.md '· (running|stopped)$' data/<track>/sandbox`. Correct the next action's ending to match.
- **Whenever you write the next action,** end it with ` · PAID RUNNING: <resources>` if that search finds anything on the track that still bills, whichever exercise it belongs to. Mark a stopped one `(stopped, still billed)`. Free things don't count. `scripts/status.sh` prints this line every session, so no bill is forgotten.
- Then only the syllabus, ledger and notes slices for the objectives in play. To pick a target, read the ledger table and the syllabus weights.

## 2. Resume or pick
**Something paid is still up.** Say so first: what, since when, and the estimated cost so far. Check it as in "Keep watch" in `docs/rules/paid-resources.md`. If it belongs to a closed exercise, offer to remove it now. Declining is fine: carry on, and the next action keeps its ending.

**An exercise is open.** One per track at a time.
- Its next step starts with `closing:`: a close was interrupted. Finish it first, whatever ID was given: redo the writes in section 8 with that outcome, from the objective lines. If the outcome is `surrendered` and `.key.md` is still there, show the solution first, in case they never saw it. Don't solve the task again, re-run checks or ask the learner anything, except to finish the teardown. Then go on as if none were open.
- No ID, or an ID it covers: say what it is and what the next step was, and offer to resume. Read `exercise.md`, and `docs/rules/paid-resources.md` if `## Resources` lists a resource. Then run the checks again where the work is, as it may have changed. If that means restarting or rebuilding something paid, give the cost first and wait for a yes. Go to the section its next step belongs to. If they decline to resume, ask whether to leave it paused or abandon it. Paused: go through "Pausing" in section 8, start no other exercise, and recommend `/drill` or `/quiz`. Abandoned: close it as in section 8.
- Any other ID: first check that it suits hands-on work (below). If it doesn't, say so and leave the open exercise alone. If it does, ask whether to finish the open exercise or abandon it. To finish, resume it. To abandon, close it as in section 8, then continue with the new ID. Never abandon without an answer.
- If `.key.md` is missing and no close is pending, solve the task again and rewrite it before giving a hint.

**None is open.** If every ledger row is `unseen`, suggest `/probe <track>` once, then go on if the learner prefers. The target is the given objective, or the one with the highest weight × gap (as in `/quiz`) that suits hands-on work.

**Whole-target exercise.** Only when the track's Target names something to build or operate ("build a working radio", not "understand concurrency bugs"). READY then also needs one exercise that covers all of it (`docs/rules/readiness.md`). With no ID given, offer it once most rows are `holding` or better and `assessments.md` has no `S` row. After a try that didn't earn one, wait until no objective of that try is `shaky`, `drill` or queued; until then recommend `/drill`. Interview tracks don't use it.

An objective suits it when the learner can produce a result that shows the objective, and you can check that result. Pure recall, definitions and near-twin distinctions don't. If the given objective doesn't suit it, say why in one line, recommend `/drill <track> <id>` (weak or never taught) or `/quiz <track> <area>` (needs testing), and stop. Never force an exercise onto it.

## 3. Suggest
Offer two or three exercises and recommend one. For each, in a line or two: the work, what it teaches, a rough size, and what it needs, including likely costs. Name the skill area, not the idea that solves it. Wait for the learner to pick.
- Cover one to three objectives, and only ones the solution really depends on. A whole-target exercise instead asks for what the Target names, and covers every objective needed for it.
- Size it to the learner: just past what the ledger shows they hold.
- Don't repeat an exercise already in `data/<track>/sandbox/`. The exception is a whole-target exercise that earned no `S` row: once its gaps are repaired, offer it again in a later session, in a new folder, with fresh starting files and changed conditions.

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

The objective lines are the evidence the close is judged from. `prediction` holds the confidence and the outcome (`80% wrong`). `gap` holds the miss type (as in `/quiz`), the wrong or missing idea, and `repaired` or `open` (`struct: thinks X causes Y, open`). A wrong belief about an objective outside the exercise gets its own line: `- <id> (outside): gap <as above>`. Keep the lines short, but never compress them away.

Add `- sandbox open: <exercise> (<objective ids>) · paid: none` under `## Open flags` in `state.md`, and set the next action to `/sandbox <track>: resume <exercise>`, ending as in section 1. Leave the current step to `exercise.md`.

## 4. Environment
If the exercise needs only the chat, say so in one line and go to section 5.

1. **Limits first.** State what the exercise needs: tools, hardware, access, materials, time. Look at what the learner has where you can, otherwise ask. Name anything missing before any setup.
2. **If a smaller setup would hide the effect being taught,** say so, and say what size would show it, without naming the idea that solves the task. Don't run an exercise that can't show its effect. Find a place that can, or close this one as abandoned and offer another.
3. **Ask what they can already reach** (another machine, a server, an account, a lab or library) before suggesting anything paid.
4. **Offer places to run it:** what they have, something they can reach, or a suitable provider. Recommend one, free if it shows the effect, and guide the setup. Ask before installing anything.
5. **Keep it separate** from what the learner depends on: its own folder, and on an existing system its own project, namespace or account.

If the learner declines every option, close this exercise as abandoned with nothing graded, and recommend `/drill` or `/quiz`.

Setup trouble is never a miss. Help with it freely and record none of it against an objective.

**Who creates what.** The learner creates accounts and cloud resources, guided one step at a time. You work inside once they give you access, and never run anything there that creates or enlarges something billed.

**Credentials** never go into files or chat. Have the learner sign in or store the key on their own machine, and refer to it by name. Don't print one in command output. If they paste one, don't repeat or store it, and tell them to replace it.

**Anything paid.** Nothing paid is created without an estimate and a yes. Paid means anything that can bill, including metered use of an account they already have, and a free tier or trial that can run out. Read `docs/rules/paid-resources.md` before offering an option that may cost money, and whenever `## Resources` lists a resource.

**Record** each thing created outside the exercise folder, free ones too, as one line under `## Resources`. The state comes last and is `running`, `stopped` or `removed`:

`- <resource>: <where> · <free, or estimated cost per day running, and stopped> · since YYYY-MM-DD HH:MM · running`

## 5. Prepare
1. **Solve it yourself first**, and put the solution, the idea each objective contributes and the wrong models you expect in `.key.md`. Try to break it: if it can be solved by a route that skips an objective, change the task. Verify any fact you aren't certain of.
2. **Write the starting files** in `work/`. They must not contain or hint at the solution.
3. **Write the checks** in `checks/` before the attempt. Each tests a result, not a method, and serves named objectives. Where the result can't be run, write a rubric: criteria that can each be judged pass or fail from what the learner hands in, with what a pass looks like.
4. **Prove the checks.** Each must fail on the starting files and pass on your solution. Try the solution in a temporary copy of the whole exercise folder, kept outside it, then delete the copy. Somewhere remote or paid, stay within what was approved, and undo your solution before the learner starts. For a rubric, judge a weak sample and a sound one, both kept in `.key.md`: the weak one must fail and the sound one pass.
   - A check that passes on the starting files shows nothing. Fix or replace it. One that only guards against breaking something may pass; label it a guard, and never count it as evidence.
   - An effect that doesn't show every time (a race, timing, chance) needs repeated runs in the learner's own environment. If the starting state ever passes, change the exercise.
   - On a resource the learner creates, prove the checks on sample results first. Then confirm their limits on the learner's first real run, before any attempt. Without access, have the learner run it and paste the output.
   - A check you couldn't prove both ways is **unproven**. Say so to the learner and in `exercise.md`. When one fails, suspect the check before the learner.
5. **Set the task:** the problem, the constraints, the checks, and where to work. Don't name the concept that solves it. Say once how to continue: change something, then say "check", or ask for a hint, or surrender.

## 6. Attempt, check, guide
Follow the turn format in `AGENTS.md`: each message must make sense on its own.

**When they hand in an attempt:**
1. Run the checks where the work is (the `Work:` line). Work done in the chat: copy each draft verbatim into `work/` first, which isn't editing. Work in files: if they haven't changed, ask where the learner is working before reporting anything, and correct the line.
2. If you can't run a check or see the work, give the exact command or say what to send, and wait. Never report a result you didn't see.
3. Update `exercise.md` (section 8, checkpoint), including any gap the attempt or their reasoning showed.
4. Report each check as **pass** or **fail** with what was observed. For a rubric, quote the part of the work that decided it. Say what happened, not why. Then give one next thing to do. A failed attempt isn't a miss: only what it shows about an objective counts.

**Hints:** use the ladder in the `## 4. Delivery` section of `playbooks/quiz.md`, sliced by heading, one rung per request. Wording, setup and tool syntax are free unless they are the objective. Record the highest rung used, only against the objectives it gave something away about.

**Teach when attempts or reasoning show a missing or wrong idea**, not just a slip. Use the rhythm in the `## 4. Teach: one reasoning step at a time` section of `playbooks/drill.md`, sliced by heading. Teach only that piece, on a small case other than the exercise, so the solution stays theirs. Record it as taught, with the gap, only against the objectives it gave something away about, and mark the gap `repaired` only once their check answer shows it. Then return to the task.

**A check turns out to be wrong** (it rejects a sound solution, or passes one that doesn't solve the problem): say so, fix it, prove it again, and discard every result, hint and gap that relied on it. Keep the rung of a hint that gave away part of the real solution. Then re-run it on the current work. A sound solution you didn't expect is a pass.

**If asked to write the solution,** decline every time and offer a hint or surrender, until they explicitly surrender. Fix your own scaffolding freely.

**If they surrender,** keep this order, because the solution gives away the explanation:
1. Mark `surrendered yes` on each objective the unsolved part depends on.
2. Run section 7 for the objectives they had already solved, without revealing anything about the unsolved part, even when saying what an answer missed. If they don't explain, leave those objectives `explained no` and go on to the close.
3. Set `## Next step` to `closing: surrendered`. Only then show the solution and walk through why it works. Nothing they say after that counts as evidence. Then close.

## 7. Explain
When every check passes, including on the first attempt, or for the solved objectives after a surrender, ask, one question per turn:
1. Why does it work? Every objective must come up. If one doesn't, ask about it without naming the answer.
2. For each objective being explained: what would happen if one thing changed? Pick a change that only the idea predicts. Ask for a prediction + confidence %. Where practical, the learner makes the change, sees, and undoes it. If they'd rather not, you may run it on a temporary copy.

If an answer is wrong or thin, ask one follow-up aimed at the gap, without supplying the explanation. If it is still wrong, or they decline, that objective is **not explained**. Only now say what was missing.

Record `explained`, `prediction` and any `gap` per objective in `exercise.md`. If they stop before explaining, and haven't surrendered, the exercise stays open with that as the next step: treat it as a pause (section 8).

## 8. Write back
**Checkpoint: after every concluded attempt, hint, taught step, explanation and surrender.** Update `exercise.md` only (`log.md` waits for a pause or close): latest check results, what was tried, the objective lines, the next step. Over 40 lines, compress `## Tried` and merge `removed` resources, then merge check lines that share objectives, label and result, then shorten `Environment:`. Stop there if only objective lines keep it over. Never compress those or a resource still up. A fresh session must be able to continue from the files alone.

**Pausing.** Checkpoint, leave `Status: open`, keep the `state.md` line and the next action's ending current, and append to `log.md`. Don't grade yet. Then, if `## Resources` lists a resource, stop or tear down what is paid per `docs/rules/paid-resources.md`.

**Closing.** Judge each objective separately, from its line in `exercise.md`:

| What happened | Ledger result |
|---|---|
| Solved without teaching or heavy hints, and explained | Composition shown; the row can reach `holding` |
| You taught the idea, then the learner solved and explained it | `holding`, as after a `/drill` repair; Composition not credited |
| Checks passed but not explained | No promotion: status and layers stay as they were, and the gap goes to the drill queue |
| Heavy hints (R2 or higher) or surrendered | `shaky` or `drill`, like a missed question |

- If more than one row fits, the lowest one in the table applies.
- A wrong belief is a miss wherever it shows and isn't repaired, including in the explanation: set `drill` and note the misconception, even where the table says the status stays.
- A wrong belief that teaching repaired but the explanation left out also sets `drill` if the row is still `unseen`.
- An `(outside)` line changes nothing this exercise earned. Put it in that objective's misconception cell and the drill queue, and leave the rest of its row alone.
- Never set `solid`. A row that is already `solid` stays so after the first result.
- **Abandoned** (cost, setup trouble, lost interest): not graded. Promote nothing. Record only gaps already on the objective lines, as `shaky` or `drill`, and leave the other rows untouched.

Then do these, in this order. The exercise stays `open` until the last step, so an interrupted close can be redone from the top:
1. **exercise.md**: set `## Next step` to `closing: finished`, `closing: surrendered` or `closing: abandoned`.
2. **Teardown**, if `## Resources` lists a resource, per `docs/rules/paid-resources.md`. Go on only when every resource line is `removed` or marked `kept` by the learner's choice. On a redo, skip those. If the learner leaves first, stop here: the exercise stays open and `state.md` still shows what is running.
3. **ledger.md**: the rows judged. Skip an objective whose row `/refresh` has removed, here and in step 4. Update `status`, `layers`, `cal` (only from a `prediction`), `miss` (from `gap`), `last` and the misconception. Unless abandoned, note `hands-on YYYY-MM-DD` in the last cell, replacing an older one.
4. **assessments.md**, only if `Whole target:` is `yes` and every objective landed in the table's first row with no wrong belief left: append the next `S` row (`S1`, `S2`, ...): `| S1 | YYYY-MM-DD | - | - | - | - | sandbox: <exercise>, whole target, solved unaided and explained |`. On a redo, skip it if a row already names this exercise.
5. **state.md** (under 40 lines): remove the `- sandbox open:` line, recompute readiness per area and the verdict per `docs/rules/readiness.md`, refresh the drill queue (max 5), set one next action, ending as in section 1. Usually that is `/drill` for a gap, or `/quiz <track> <area> practice` in a later session to retest on a fresh surface.
6. **log.md**: one entry of at most 4 lines, naming the exercise and its outcome. On a redo, check `tail -n 30` first and don't add it twice.
7. Delete `.key.md`. Keep the rest of the folder.
8. **exercise.md**: change `- Status: open` to the outcome.

Nothing goes to `bank.md`. Tell the learner, per objective, what they showed and what is still open, then the next action. End with the readiness verdict. Keep it short.

## Prohibitions
- Never write the solution, or edit the learner's work, before they surrender.
- Never report a result that wasn't run or seen.
- Never change a check to fit an attempt. Change it only because it is wrong, and say so.
- Never promote a row on passing checks alone.

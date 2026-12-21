# Resume

For `/teach-back` and `/sandbox`, only when an earlier session left something unfinished. Read the section for the command, sliced by heading.

## Teach-back

`data/<track>/.teach-back/` is already there. Take the first line that fits:
- **`Stage: closing` with a full row under `## Result`:** the write-back was interrupted. Finish section 8 of `playbooks/teach-back.md` from its step 2, send the debrief, and stop. Leave alone a ledger row that matches neither `## Result` nor `Row at start:`. If `key.md` is gone, take the correct ideas from the sources.
- **It can't be graded:** a file is missing or has no text under its last heading (a `Check:` line alone isn't text), or the objective's ledger row is gone. Say so, correct any wrong belief the student may have voiced, delete the folder, and pick an objective.
- **The topic has been worked on since:** the ledger row differs from `Row at start:`, or an entry in `log.md` below line `Log at start:` names the objective, its area or `mixed`. The old marks would count repaired gaps. Say so, correct any wrong belief the student voiced, delete the folder, and pick an objective.
- **Otherwise,** say out of role which topic was left unfinished, and offer to continue or to have the debrief on what was covered. Don't say how any of it went. If they want neither, leave the folder and stop. For the debrief, go to section 7. To continue, repeat in one line that you are the student and how to end, then ask the question under `## Open thread` again, without its `Check:` line. If the thread is the three choices, offer them again, out of role. If it is an offer to go on, ask the question held back with it instead, also without its check.

## Sandbox

The next step of the open exercise starts with `closing:`, so a close was interrupted. Finish it before anything else.
- First mark `repaired` any open gap that a `/drill` has clearly repaired since.
- Redo the writes in section 8 of `playbooks/sandbox.md` from step 1, with the outcome the next step names, judged from the objective lines. Don't solve the task again, re-run checks or ask the learner anything, except to finish the teardown.
- If the outcome is `surrendered` and `.key.md` is still there, show the solution first, in case they never saw it.
- Skip resources already `removed` or `kept`, an `S` row that already names this exercise, and a log entry already in `tail -n 30` of `log.md`.
- Then go on as if no exercise were open.

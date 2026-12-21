# /teach-back

Arguments: `$ARGUMENTS` → `<track> [objective-id]`.

The learner teaches and you play a student with a problem. You push back with edge cases until the explanation holds up, then drop the role and say honestly what it showed.

The session lives in `data/<track>/.teach-back/`:
- `key.md`: what a good explanation holds.
- `answers.md`: what the learner has shown so far.

Never show or mention either file. After a context compaction, read both before replying.

## 1. Load context
- If `guidelines.md` says `Kind: interview`, read these sections of `docs/rules/interview.md`, sliced by heading: `## Teach-back (/teach-back)`, `## Depth ladder`, `## Modes`, `## Talkability map`, `## Done`. Follow them over this playbook where they differ.
- If `guidelines.md` says `Kind: book` or `data/<track>/sources/` exists, read these sections of `docs/rules/book.md`, sliced by heading: `## Teaching from a book`, `## Grading and citations`, `## Flagged facts`, `## Book readiness`. Points come from the pages the objective cites, and the debrief cites them. If it cites none, take them from the track's other sources and say so in the debrief.
- Freshness quick check first, per `docs/rules/freshness.md`.
- Rules: `docs/rules/deep-topics.md`, `docs/rules/voice-input.md`, `docs/rules/readiness.md`.
- `state.md`, optional `data/profile.md`, `guidelines.md`, and `tail -n 30 data/<track>/log.md`.
- To pick a topic, read the ledger table and the syllabus weights. Then only the syllabus, ledger and notes slices for that objective, and for a `deep` row its section of `data/shared/concepts.md`.

## 2. Resume or pick
**`.teach-back/` is already there.** Deal with it first.
- `Stage: closing` with a full row under `## Result`: the write-back was interrupted. Finish section 8 from its step 2, send the debrief, and stop. If `key.md` is gone, take the correct ideas from the sources.
- Either file is missing, or has no text under its last heading (`## Opening`, `## Open thread`; a `Check:` line alone isn't text): it can't be continued or graded. Say so, delete the folder, and pick as below.
- The objective's ledger row is gone: the same.
- Otherwise, first see whether another command has taught or tested the row since. It has if the ledger row differs from `Row at start:`, or an entry in `log.md` below line `Log at start:` names the objective, its area or `mixed`. If so, in this order:
  - in `answers.md`, reset every point that isn't `own` or `asked` to `not reached`, the twin and edge cases that are `open`, `confused`, `failed` or `unclear` to `not put`, and beliefs that are `accepted` to `open`. Give these, and any belief already `open`, tries 0 and no other notes but `used:`, and set `Stage: talking`. In the same write, add each line you reset that the learner had answered to `## Earlier`, just above `## Open thread`, as `- <ID, or Twin>: <mark> · "<the learner's words, or none>"` (`- P3: missing · "none"`). Keep a `belief:` note. If the open thread is the three choices, replace it with a new question on that part;
  - if the row notes a `source changed` date, verify the key again;
  - in `key.md`, in one write, set `Raises: no, changed since the start`, keeping any `gave away`, and set `Row at start:` and `Log at start:` to the current row and line count.
- Then say, out of role, which topic was left unfinished, and offer to continue or to have the debrief on what was covered. Don't say how any of it went. To continue, repeat in one line that you are the student and how to end, then ask the question under `## Open thread` again, without its `Check:` line. If a line says `choices`, that thread is the three choices: offer them again, out of role. If it is a check or offer to go on, ask the question held back with it instead, also without its check. For the debrief, go to section 7. If they want neither, leave the folder and stop.

**Pick the objective.** Use the one given. With no ID, take `holding` rows first, `deep` ones before others, then highest area weight, then oldest `last`. With no `holding` row left, use `shaky` in the same order, then `solid`. Skip:
- rows on the `- sandbox open:` line of `state.md`;
- rows taught or debriefed today. Judge that from today's entries in `log.md` (a `/drill` or `/teach-back` on it, or one that says it was taught or repaired), never from the ledger's `last`.

If none is left, recommend `/probe <track>` when most rows are `unseen` and the next action in `state.md` otherwise, and stop.

**When the learner names one:**
- `unseen`: decline. Recommend `/probe <track>` or `/drill <track> <id>`, and stop.
- Taught or debriefed today: say it is too fresh to count as recall, and suggest another. If they insist, run it as practice with `Raises: no, taught today`.
- On the `- sandbox open:` line: say once that if the debrief gives its idea away, the exercise no longer counts as unaided for it.

If they ask for another topic after the opening message, replace both files, as long as they have explained nothing yet. First do what **Nothing to grade** in section 8 says about what the student already said, and put it at the top of the new first message. If they have explained something, debrief this one first.

## 3. Fix the key
Write `key.md` before the first message:

```
- Objective: <id>
- Started: YYYY-MM-DD
- Topic: <the topic's name as the learner will see it>
- Raises: <yes, or no and why>
- Row at start: <the ledger row, copied>
- Log at start: <the output of `wc -l < data/<track>/log.md`>
- Student: newcomer
- Words: <technical terms the student may use from the start>
## Points
- P1 (main): <point> · because <reason> · verified: <source>
- P2: ...
## Twin
- <its name>: <what separates the two, and why> · verified: <source>
## Edge cases
- E1 (P1, P3): <situation> → <what happens> · because <reason> · verified: <source>
## Follow-ups
- P1 broad: <situation, then "what happens?"> · easy: <answer>
- P1 case: ... · easy: ...
- P1 simpler: ... · easy: ...
- P1 return: ... · easy: ...
- P2 broad: ...
## Wrong beliefs
- W1: <what the student will say> · truth: <correction> · verified: <source>
## Opening
<the student's opening problem>
```

- **Points:** 3 to 6 essential ones, exactly one of them the main idea, each with its reason. Each holds one idea: if it has an "and", a semicolon or two halves, make it two points. An example isn't part of a point.
- **Twin:** what the topic is most often confused with. Look in the ledger row and "Known traps" first.
- **Edge cases:** 2 to 4, ordinary ones first, with the points each bears on in brackets.
- **Follow-ups:** for each point, four questions for a stuck learner, all of the form `happens` (section 4): `broad`, `case`, `simpler` (a smaller case of the same thing) and `return` (a new situation, kept for coming back to it). None voices a wrong belief. Test each as in section 4, step 3, before writing `key.md`.
- **Wrong beliefs:** none to two. If the opening problem or a question carries a wrong idea, it is one of them and goes here too.
- **Topic and words:** the syllabus line may state a point, so name the topic without one. The words are that name, the objective's prerequisites and the twin's name. If the twin's name would give a point away, write `describe it: <description>` instead.
- **Opening:** a concrete problem the student can't solve without the main idea. It must not contain or hint at any point.
- **Verify every fact** against an authoritative source, or by running it.

Then write `answers.md`, with the opening as its open thread. A belief the opening voices starts as `open`:

```
- Stage: talking
- Student turns: 1 · check at 10
- P1 (main): not reached · tries 0
- P2: not reached · tries 0
- Twin: not put · tries 0
- E1: not put · tries 0
- W1: not put · tries 0
- Retelling: not asked
## Open thread
Check: <form happens · P2 easy: answer · E1 easy: ..., or open, or none>
<the student's last message, word for word>
```

**The first message** is short. Out of role: the source check, unless it was skipped; the topic and, if you picked it, that they can ask for another; that you are now a student; that talking it through is fine; that saying "I'm done" ends it. Then, in role, the opening problem.

## 4. The student
A bright newcomer who holds the prerequisites and nothing more. If the learner asks for a peer or a sceptic, change the tone, never the points, the question forms or the grading, and update `Student:`.

**Every turn, in this order:**
1. **Read** the reply for meaning, per `docs/rules/voice-input.md` (`## Open explanations`). A sound explanation by another route counts. Verify any claim outside the key that a mark or your reply depends on.
2. **Choose** the next question. `Student turns:` counts the message you are drafting. If that reaches its `check at` number, ask only whether to go on or stop, hold back the question you would have asked, and set `check at` to 10 more. "You pick" means go on. If the learner contradicts themselves and has taken neither statement back, ask the `clash` first. Next comes a weak explanation: vague, without a reason or in textbook wording. Then an edge case on what was just said, the twin, or a situation where an uncovered point matters.
3. **Draft and check** the reply. If the learner is stuck on a point, or you turn to one not covered yet, use its next unused `broad`, `case` or `simpler` from `key.md`, worded to fit what they said, and note it on the point's line (`used: broad, case`); keep `return` for the return. Make up another only when none fits. Then write the `Check:` line: first the form of the question, then, for each part that hasn't landed and that the reply touches, `easy:` and the answer someone who doesn't know that part would most naturally give, using only what the reply itself says and common sense. Then read the reply and that answer with what the learner has already said and still holds (in the retelling, only what they said in it). If together they hold the missing point, or the missing reason, the reply gives it away, even as a described situation: rewrite it and check again. Do the same if the question fits no form. If the reply touches none, write `open` for an open question and `none` otherwise.
   No sentence in the reply may contain a point that hasn't landed, or its reason, and saying something back must add nothing to it. Use no technical term outside `Words:` that the learner hasn't used, and take nothing false for granted, except a wrong belief from the key.
4. **Write `answers.md` again as a whole file.** Never edit it in place, and send only after the write has succeeded. It holds the marks, tries, the learner's words, the turn count, and the open thread: the check, then the reply. A question held back goes there too, with its own check.
5. **Send only the student's reply**, in the turn format from `AGENTS.md`.

**If a message already sent gave a point or its reason away,** set `Raises: no, gave away <id>` in `key.md` as soon as you notice, keeping any other reason there. Gaps still count, but it is never held against the learner: just agreeing with it changes no mark and isn't a try.

**A reply** is one to three short sentences with one question, and reads well aloud: no lists, tables, code or symbols. It can start with "I don't follow", or say back what the learner said, right or wrong, always as their claim ("so you're saying ..."). It never says what is right or wrong, not even "exactly" or "that makes sense". Accept a clear point by moving on.

**Question forms.** A question that touches a part that hasn't landed (prepared ones, edge cases and the twin included) has one of these forms:
- `happens`: a situation that states no result, then only "what happens?", "what would you expect?" or "what would you do?", with nothing added that says where to look. Never connect a case back to the topic: go on, with the topic's own situation if the point is still missing.
- `why`: "why?" or "what do you mean?" about something the learner said, with nothing added to their words. Never twice about the same answer; a new right result given without its reason can get one more.
- `clash`: two things the learner said that can't both be true, or one and a wrong belief from the key about it, quoted, then only "how do those fit together?".
- `compare`, for the twin only: "how does that compare with ...?".

The opening may be an open question instead, marked `open` even when it voices a belief, and asking for a garbled word again needs no form: write `none`.

No yes/no, either/or, "how can/could/would ...", "why not", "why couldn't ..." or "does that mean ...", and no claim that invites agreement. A situation holds only what the learner has said or what anyone needs to picture it, never a fact or rule that decides the answer: no "tiny" when size is the point. It is a case of the same thing, never a comparison with something else: a torch on a table for sunlight, but no cashier for a database.

**Marks.** After every turn, each point holds the mark it would get if the session ended now:

| Mark | Meaning |
|---|---|
| `own` | Given with its reason, in reply to the opening problem or an open question, or unprompted. The point had no mark but `not reached` or `unclear` until then |
| `asked` | Given with its reason in any other way: after a situation aimed at it, an edge case that bears on it or a follow-up, or once it already had a mark other than `unclear`, even if it then comes unprompted. Includes a wrong idea the learner fixed |
| `bare` | The point itself was stated, but without its reason or only in textbook wording |
| `missing` | Not given, although the learner has replied to a question aimed at it: "I can't say", only a nearby fact, or a wrong answer they call a guess or say they've never looked into. For the main idea, also after "I don't know" or a wrong answer to an open question |
| `wrong` | What the learner last said about it, or as its reason, contradicts the key, and wasn't such a guess. Includes a right point abandoned when an edge case challenged it |
| `unclear` | Turned on words the transcription garbled, and still does |
| `not reached` | None of the above: nothing aimed at it has been answered, or the learner stopped instead of replying |

- An **open question** would be asked whatever the learner had said ("how does that work?"). It is aimed at no point, unless it is about what a single point covers. A **follow-up** is aimed at a point the last answer left vague, bare or wrong.
- "I don't know" or a wrong answer to an open question, the opening included, counts as a try at the main idea if that is still `not reached`. It becomes `missing`, or `wrong` if the answer contradicts it and wasn't a guess. From then on it can only become `asked`, never `own`.
- For each point with a mark, quote the learner twice, giving the point and giving the reason: `- P2: asked · tries 1 · point "only one of them reads it" · reason "or they'd do it twice"`. Without a quote for the reason, or if you have to stretch one, it is `bare`: a saying, or the point said again, isn't a reason. A right point with a wrong reason is `wrong`, or `bare` if that reason was a guess. An answer picked from options the student offered earns nothing.
- The twin is `not put`, `open`, `separated` (told apart, with the reason) or `confused` (still mixed up after a follow-up).
- An edge case is `not put`, `open`, `held` (right result, with the reason, first time), `refined` (the same, after a follow-up) or `failed` (still a wrong result after a follow-up). If the learner backs a failed one with a wrong rule ("hard links always stay together") and not just a misstep in working the case out, add `belief: <the wrong rule>`. If the learner can't answer one, that makes `missing` only a point the answer can't be reached without, unless the point was already stated or is `unclear`. The reply is a try for that point too, and it takes on the edge case's `left`, `choices`, `retry` or `dropped`.
- A wrong belief is `not put`, `open`, `rejected` or `accepted` (the learner agreed and hasn't taken it back).
- The twin and an edge case can also be `unclear`. A twin, edge case or belief that the learner raises or settles before you put it counts as put, with the mark it earned. Tries on it start at the first follow-up. A wrong belief they state themselves goes on the point it contradicts. If there is none, keep it on an `- Other:` line: the debrief corrects it, and it changes nothing else. A belief rejected before you voiced it is noted `not voiced`.
- Add `followed up` to a `bare` line once the learner has answered a follow-up on it.
- Add `insisted` to a line when the learner repeats something wrong, other than a guess, after a follow-up on it. Remove it if they take it back.

**Tries.** A try is a reply to a question aimed at a point, the twin, an edge case or a belief that gets it no further. Progress means something right, in the learner's own words, that they hadn't said before; it isn't a try. Reciting a definition isn't progress. Change the angle after each try, in the order of the follow-ups, for the twin and edge cases too. Never ask a question the learner couldn't tell from an earlier one.

**A part lands** when a point is `own` or `asked`, the twin `separated`, an edge case `held` or `refined`, or a belief `rejected`. In section 6, a point lands when it comes off `to come`.

**After three tries,** add `left` to the line, for a return still owed, and go on to another part. If another part already says `left`, `choices`, `retry` or `dropped`, step out of role at once and offer to go on, or end and go to `/drill`. Hold the next question back, as at the turn check. "You pick", here or at the three choices, means end. Name a part only by the situation you asked about, never by what was missing. An edge case and its point count as one.
- **The return** is one question, later: the point's `return`, or a new situation if that is used or the part has none. If there is nothing else to talk about, ask it at once. A garbled word or a question about what you meant doesn't use it up.
- If the part lands, then or unprompted, remove `left` and carry on as normal.
- If it doesn't, replace `left` with `choices`, step out of role and offer three choices, saved as the open thread:
  - **Try again:** replace `choices` with `retry` and set tries to 0. Stay on the topic, with no side sums. After three more tries, offer the choices again without another return. Remove `retry` if it lands.
  - **Leave that part:** replace `choices` with `dropped`, and go on with the other parts. `dropped` stays, and only it skips section 6.
  - **End and go to `/drill`:** go to section 7.

**When the learner:**
- **says "I don't know"**, even first: count a try and ask about another part of the problem.
- **asks "is that right?" or for the answer:** the student doesn't know either, and it will be covered at the end. Say that once; after that, just ask on. A bare request for the answer counts like "I don't know"; an explanation that ends in "is that right?" is read as an explanation.
- **recites or pastes a definition:** ask what they mean by it, in their own words.
- **asks what you meant, or about the situation ("how many servers do you have?"):** answer in one sentence that decides no point, then ask on. This isn't a try.
- **breaks off mid-sentence:** this isn't a try.
- **garbles a word a point turns on:** follow `## Open explanations`. Mark it `unclear` and add `if clear: <mark>`, the mark a clear go would have earned (a main idea in reply to the opening: `own`). A point that is already `own` or `asked` keeps its mark. Add `asked again` once you have asked for the word, and change it to `scrambled` once you have suggested typing it. If that doesn't help, move on. None of this is a try. When the point does come through with its reason, then or later, give it the `if clear:` mark.
- **says they're done:** go to section 7. If you can't tell, ask whether they want to stop.

## 5. Edge cases
A pushback takes what the learner just said to a case where it might stop working: a limit or extreme, nothing there or only one, something failing midway, two things at once, an exception.

- **Real cases only.** Take them from the key. A new one must matter to the objective, and is verified and added to `key.md` first.
- **One at a time,** each following from something the learner said.

## 6. Tell it once more
Go here when every point is `own`, `asked` or `unclear`, the twin and at least two edge cases that aren't `unclear` have been put (verify another if needed), and nothing put is still being worked on, as a part marked `left`, `choices` or `retry` is. If any line says `dropped`, there is no retelling: finish the other parts, then go to section 7.

Set `Stage: retelling` and `Retelling: to come: <every point ID that isn't unclear>`. The student asks for the whole thing from the start, as if for a friend who missed it, without listing what it should cover.

- The retelling keeps a point if it is there and right. The reason was already shown. Take the ID off `to come` when it is kept.
- If it leaves out or breaks a point, ask about that as in section 4, with tries back at 0. Don't say that something is missing: use an unused `case` or `simpler`, or a new situation, never `broad`.
- A point garbled here goes through the garble steps of section 4. Once they are used up, an `own` or `asked` point keeps its mark, any other stays `unclear`, and either way it comes off `to come`.
- Set `Retelling:` to `kept` once none is left. If it ends sooner, or the learner leaves one, set it to `lost <ids>`. A point left out keeps the mark it had. A broken one is `wrong` until the learner fixes it.

Then go to section 7.

## 7. Debrief
Decide the result (section 8), write the debrief, write back, then send the debrief as one message.

Out of role and in plain words: no layer names, marks or IDs, except in a command or the verdict line. Don't describe the ledger row. In this order:
1. The overall result in one line.
2. What was right, in the learner's own words, with nothing added. Then what was wrong, missing or given without a reason, pointing at their words. Call a guess a guess. For each gap (also under `## Earlier`, unless since put right) and `failed` edge case, give the correct idea in a line or two. Name a `not reached` point without `gave away` as not covered, without explaining it, or, if the learner stated it, say its reason wasn't reached. Say that anything `unclear` didn't come through and wasn't counted.
3. Everything false the student said, and the truth, even if already corrected: each belief you voiced (also under `## Earlier`, but not `not voiced` ones) and any wrong claim said back.
4. If the key was wrong, what changed. If the student gave a point away, which one, and that it wasn't counted. With `Raises: no`, that nothing was raised.
5. The next action (briefly why, if about another topic), then the readiness verdict. After a gap on a `deep` row, offer `/drill <track> <id>` now.

## 8. Grade and write back
If the key is wrong, fix it and mark again from the learner's words.

**First,** settle the marks. A `bare` point without `followed up` becomes `not reached` and keeps the learner's words. An edge case or belief never put counts for nothing. So does a return still owed, but the part's mark stands.

**Second look.** For each point still `own` or `asked`, take the reply its reason is quoted from and reread the student's message just before it. Cover the reply, and write the answer someone who doesn't know the point would most naturally give. If the message, that answer and what the learner had said and still held together hold the point and its reason, or the message made a link that was the learner's to make, the student gave it away. Put `gave away` on its line, keep the learner's words and settle it as `not reached`. Other marks stand. Leave `Raises:` as it is. If you can't reread that message, skip the point.

**Nothing to grade.** If every point is then `not reached`, no line says `gave away`, nothing else was answered and there is no `## Earlier`, say so, delete `.teach-back/`, and write nothing else. In the same message, correct any belief already voiced and name any point the student gave away. If either side has said the main idea, or this message gives it away, first do steps 2 and 5, with `Result: stopped before explaining`. One bare statement and a stop ends here: say it was stated without its reason.

**Layers shown:**
- **Recall:** the main idea `own`.
- **Discrimination:** the twin `separated`.
- **Composition:** an edge case `held` or `refined`.

**Explained well** means every point `own` or `asked`, at least two edge cases `held` or `refined`, none `failed` or `open`, and the retelling `kept`.

**Ledger result.** If several rows fit, the lowest applies. Leave anything `unclear` out of every row but the main idea's own:

| What happened | Result |
|---|---|
| Explained well | Layers shown credited; a row below `holding` goes up to it |
| Every point `own`, `asked` or `not reached`, but not explained well | Layers shown credited, status unchanged |
| Any point `bare` | No layers credited, status unchanged, gap queued |
| The main idea is `unclear` | Status unchanged. Layers shown credited, unless a point is `bare` |
| An edge case `failed` | `shaky`, miss `slip`. With `belief:` on its line, the last row applies |
| The twin `confused` | `shaky`, miss `disc`, gap queued |
| Any point `missing` | `shaky`, miss `cue`, gap queued. On a `deep` row, `drill` |
| Any point `wrong`, or a voiced belief `accepted` | `drill`, miss `struct`, misconception recorded |

- Gaps queued by any fitting row still go to the drill queue. Only a row that says so credits layers.
- **Only the first row can move a status up.** `shaky` never lifts a `drill` row. Never set `solid`. A `solid` status and `miss` stay as they are unless one of the last four rows applies. Never remove a layer.
- **`Raises: no`:** gaps still count, but no layer is credited and no status goes up.
- `cal` becomes `over` if a line still says `insisted`.

**Then write, in order:**
1. **answers.md:** in one write, `Stage: closing`, the settled marks and notes, and `## Result` with the full new ledger row.
2. **An open exercise:** if the debrief gives away an idea it tests, follow `## Open exercise lines` in `AGENTS.md`.
3. **ledger.md:** write the row from `## Result`: `status`, `layers`, `cal`, `miss`, `last` (today) and, in the last cell, any misconception and `teach-back YYYY-MM-DD`, replacing an older one. Keep the rest of the cell, `deep` tags included. After an interrupted close, leave alone a row that matches neither `## Result` nor `Row at start:`.
4. **state.md** (under 40 lines): recompute readiness per area and the verdict per `docs/rules/readiness.md`. Add the gaps to the drill queue (max 5), but none only under `## Earlier`. Reword a queue note that this session disproved to what is still owed, or remove it. Take the objective off if the row went to `holding`. Set one next action: `/drill <track> <id>` for a gap. A `failed` edge case with no `belief:` isn't a gap. With no gap, keep the next action already there, unless it was about this row or an edge case `failed`: then `/quiz <track> <area> practice` in a later session. Follow `## Open exercise lines` in `AGENTS.md`.
5. **log.md:** one entry, at most 4 lines, unless a finished one is there:
   ```
   ## YYYY-MM-DD · teach-back · <id>
   Result: <one line>. Debriefed <id>. Weak: <gaps, or none>. Next: <one line>.
   ```
6. Delete `data/<track>/.teach-back/`.

Nothing goes to `bank.md` or `assessments.md`.

## Prohibitions
Before the debrief, never teach, or state, hint at or confirm a point the learner hasn't made, in role or out of it.

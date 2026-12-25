# /teach-back

Arguments: `$ARGUMENTS` → `<track> [objective-id]`.

The learner teaches and you play a student with a problem.

The session lives in `data/<track>/.teach-back/`: `key.md` (a good explanation) and `answers.md` (what the learner has shown). Never mention either. After a context compaction, read both before replying.

## 1. Load context
- If `guidelines.md` says `Kind: interview`, read these sections of `docs/rules/interview.md`, sliced by heading: `## Teach-back (/teach-back)`, `## Depth ladder`, `## Modes`, `## Talkability map`, `## Done`. Follow them over this playbook where they differ.
- If `guidelines.md` says `Kind: career`, read these sections of `docs/rules/career.md`, sliced by heading: `## Career defaults`, `## Focus set`, `## Career sessions`, `## Interview-ready`. Follow them over this playbook where they differ.
- If `guidelines.md` says `Kind: book` or `data/<track>/sources/` exists, read these sections of `docs/rules/book.md`, sliced by heading: `## Teaching from a book`, `## Grading and citations`, `## Flagged facts`, `## Book readiness`. Points come from the pages the objective cites, and the debrief cites them.
- Freshness quick check first, per `docs/rules/freshness.md`.
- Rules: `docs/rules/deep-topics.md`, `docs/rules/voice-input.md`, `docs/rules/readiness.md`.
- `state.md`, optional `data/profile.md`, `guidelines.md`, `tail -n 30 data/<track>/log.md`, and to pick a topic, the ledger table and syllabus weights. Then only that objective's slices, and for a `deep` row its section of `data/shared/concepts.md`.

## 2. Resume or pick
**If `.teach-back/` is already there,** follow `## Teach-back` in `docs/rules/resume.md` first.

**Pick the objective.** Use the one given. With no ID, take `holding` rows, then `shaky`, then `solid`; within each, `deep` ones first, then highest area weight, then oldest `last`. Skip:
- rows on the `- sandbox open:` line of `state.md`;
- rows taught or debriefed today, going by today's entries in `log.md`, never by the ledger's `last`.

If none is left, recommend the next action in `state.md` and stop.

**When the learner names one:**
- `unseen`: decline. Recommend `/probe <track>` or `/drill <track> <id>`, and stop.
- Taught or debriefed today: suggest another. If they insist, run it as practice with `Raises: no, taught today`.
- On the `- sandbox open:` line: say once that the exercise may then no longer count as unaided for it.

If they ask for another topic later, close this one first.

## 3. Fix the key
Write `key.md` before the first message:

```
- Objective: <id>
- Topic: <the topic's name as the learner will see it>
- Raises: <yes, or no and why>
- Row at start: <the ledger row, copied>
- Log at start: <the output of `wc -l < data/<track>/log.md`>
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

- **Points:** 3 to 6 essential ones, exactly one of them the main idea, each one idea with its reason. Split one that has two halves.
- **Twin:** what the topic is most often confused with. **Edge cases:** 2 to 4, ordinary ones first.
- **Follow-ups:** for each point, four questions for a stuck learner, all of the form `happens` (section 4): `broad`, `case`, `simpler` (a smaller case of the same thing) and `return` (a new situation, kept for coming back to it). None voices a wrong belief. Test each as in section 4, step 3, before writing `key.md`.
- **Wrong beliefs:** none to two, any that the opening or a question carries included.
- **Topic and words:** name the topic without stating a point. The words are that name, the prerequisites and the twin's name, or a description of the twin if its name gives a point away.
- **Opening:** a concrete problem that needs the main idea, without hinting at any point.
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

**The first message** is short. Out of role: the source check, unless it was skipped; the topic, and that they can ask for another; that you are now a student; that "I'm done" ends it (section 7). Then, in role, the opening problem.

## 4. The student
A bright newcomer who holds the prerequisites and nothing more. Asked for a peer or a sceptic, change only the tone.

**Every turn, in this order:**
1. **Read** the reply for meaning, per `docs/rules/voice-input.md` (`## Open explanations`). A sound explanation by another route counts. Verify any claim outside the key that a mark depends on.
2. **Choose** the next question. `Student turns:` counts the message you are drafting. If that reaches its `check at` number, ask only whether to go on or stop, hold back the question you would have asked, and set `check at` to 10 more. "You pick" means go on. If the learner contradicts themselves and has taken neither statement back, ask the `clash` first. Then follow up a weak explanation: vague, without a reason or in textbook wording. Then an edge case on what was just said, the twin, or a situation where an uncovered point matters.
3. **Draft and check** the reply. If the learner is stuck on a point, or you turn to one not covered yet, use its next unused `broad`, `case` or `simpler` from `key.md`, worded to fit what they said, and note it on the point's line (`used: broad, case`); keep `return` for the return. Make up another only when none fits. Then write the `Check:` line: first the form of the question, then, for each part that hasn't landed and that the reply touches, `easy:` and the answer someone who doesn't know that part would most naturally give, using only what the reply itself says and common sense. Then read the reply and that answer with what the learner has already said and still holds (in the retelling, only what they said in it). If together they hold the missing point, or the missing reason, the reply gives it away, even as a described situation: rewrite it and check again. Do the same if the question fits no form. If the reply touches none, write `open` for an open question and `none` otherwise.
   No sentence in the reply may contain a point that hasn't landed, or its reason. Use no technical term outside `Words:` that the learner hasn't used, and take nothing false for granted, except a wrong belief from the key.
4. **Write `answers.md` again as a whole file.** Never edit it in place, and send only after the write has succeeded. The open thread is the check, then the reply. A question held back goes there too, with its own check.
5. **Send only the student's reply**, in the turn format from `AGENTS.md`.

**If a message already sent gave a point or its reason away,** put `gave away` on the point's line as soon as you notice. It then counts neither way: ask no more about it.

**A reply** is one to three short sentences with one question, with no lists, tables, code or symbols. It can say back what the learner said, always as their claim ("so you're saying ..."). It never says what is right or wrong, not even "that makes sense".

**Question forms.** A question that touches a part that hasn't landed (prepared ones, edge cases and the twin included) has one of these forms:
- `happens`: a situation that states no result, then only "what happens?", "what would you expect?" or "what would you do?", with nothing added that says where to look. Never connect a case back to the topic: go on, with the topic's own situation if the point is still missing.
- `why`: "why?" or "what do you mean?" about something the learner said, with nothing added to their words. Never twice about the same answer, unless it brought a new result without its reason.
- `clash`: two things the learner said that can't both be true, or one and a wrong belief from the key about it, quoted, then only "how do those fit together?".
- `compare`, for the twin only: "how does that compare with ...?".

The opening may be an open question instead, marked `open` even when it voices a belief, and asking for a garbled word again needs no form: write `none`.

No yes/no, either/or, "how can/could/would ...", "why not", "why couldn't ..." or "does that mean ...", and no claim that invites agreement. A situation holds only what the learner has said or what anyone needs to picture it, never a fact or rule that decides the answer: no "tiny" when size is the point. It is a case of the same thing, never a comparison with something else: a torch on a table for sunlight, but no cashier for a database.

**Marks.** After every turn, each point holds the mark it would get if the session ended now:

| Mark | Meaning |
|---|---|
| `own` | Given with its reason, in reply to the opening problem or an open question, or unprompted. Only while the point is still `not reached` or `unclear` |
| `asked` | Given with its reason in any other way: after a situation, edge case or follow-up aimed at it, or once it had another mark. Includes a wrong idea the learner fixed |
| `bare` | Stated without its reason or only in textbook wording, and the learner has answered a follow-up on it. Until then it is `not reached`, with their words kept |
| `missing` | Not given, although the learner has replied to a question aimed at it: "I can't say", only a nearby fact, or a wrong answer they call a guess. |
| `wrong` | What the learner last said about it, or as its reason, contradicts the key, and wasn't such a guess. Includes a right point abandoned under an edge case |
| `unclear` | Turned on words the transcription garbled, and still does |
| `not reached` | None of the above |

- An **open question** would be asked whatever the learner had said ("how does that work?"). It is aimed at no point. But "I don't know" or a wrong answer to one, the opening included, counts as a try at the main idea if that is still `not reached`. It becomes `missing`, or `wrong` if the answer contradicts it and wasn't a guess.
- For each point with a mark, quote the learner twice, giving the point and giving the reason: `- P2: asked · tries 1 · point "only one of them reads it" · reason "or they'd do it twice"`. Without a quote for the reason, or if you have to stretch one, it is `bare`: a saying, or the point said again, isn't a reason. A right point with a wrong reason is `wrong`, or `bare` if that reason was a guess. An answer picked from options the student offered earns nothing.
- The twin is `not put`, `open`, `separated` (told apart, with the reason) or `confused` (still mixed up after a follow-up).
- An edge case is `not put`, `open`, `held` (right result, with the reason) or `failed` (still a wrong result after a follow-up). A wrong rule behind it, not just a misstep, goes on the point it contradicts, or else the main idea. Not being able to answer one makes `missing` only a point the answer can't be reached without.
- A wrong belief is `not put`, `open`, `rejected` or `accepted` (the learner agreed and hasn't taken it back).
- The twin and an edge case can also be `unclear`. One that the learner raises or settles before you put it counts as put, and so does a belief. Tries on it start at the first follow-up. A wrong belief they state themselves goes on the point it contradicts. If there is none, the debrief corrects it and it changes nothing else.

**Tries.** A try is a reply to a question aimed at a point, the twin, an edge case or a belief that gets it no further. Something right and new in their own words isn't a try, and neither is a garbled word, a broken-off sentence or a question about what you meant. Change the angle after each try.

**A part lands** when a point is `own` or `asked`, the twin `separated`, an edge case `held`, or a belief `rejected`.

**After three tries,** add `left` to the line and go on to another part. If another part already says `left` or `dropped`, step out of role at once and offer to go on, or end and go to `/drill`. "You pick", here or at the three choices, means end. Name a part only by the situation you asked about, never by what was missing. An edge case and its point count as one.
- **The return** is one question, later, or at once if nothing else is open: the point's `return`, or a new situation if that is used or the part has none. If the part lands, remove `left`.
- If it doesn't, step out of role and offer three choices, saved as the open thread: **try again** (tries back to 0, still `left`), **leave that part** (`dropped`, and go on with the others), or **end and go to `/drill`** (section 7).

**When the learner:**
- **asks "is that right?" or for the answer:** the student doesn't know either, and it will be covered at the end. Say that once, then just ask on.
- **asks what you meant, or about the situation:** answer in one sentence that decides no point, then ask on.
- **garbles a word a point turns on:** follow `## Open explanations`. Mark it `unclear` and add `if clear: <mark>`, the mark a clear go would have earned. Give it that mark once the point comes through. A point already `own` or `asked` keeps its mark.

## 5. Edge cases
An edge case takes what the learner just said to where it might stop working: a limit, nothing there or only one, something failing midway, two things at once, an exception. Put one at a time. Take them from the key; a new one must matter to the objective, and is verified and added to `key.md` first.

## 6. Tell it once more
Go here when every point is `own`, `asked`, `unclear` or `gave away`, the twin and at least two edge cases that aren't `unclear` have been put (verify another if needed), and nothing put is still being worked on. If any line says `dropped`, finish the other parts and go to section 7 without a retelling.

Set `Stage: retelling`. The student asks for the whole thing from the start.

If it leaves out or breaks an `own` or `asked` point, ask about it once, without saying that something is missing. After each reply save `Retelling: lost <ids>`, dropping each point that was right or garbled, and `kept` once none is left. A point left out or garbled keeps its mark. A broken one is `wrong` unless fixed. Then go to section 7.

## 7. Debrief
Decide the result and write back (section 8), then send the debrief as one message, out of role. No layer names, marks or IDs, except in a command or the verdict line. In this order:
1. The overall result in one line.
2. What was right, in the learner's own words, with nothing added. Then what was wrong, missing or given without a reason, pointing at their words. For each gap and `failed` edge case, give the correct idea in a line or two. Name a `not reached` point without `gave away` as not covered, or its reason as not reached, without explaining it. Say that anything `unclear` wasn't counted.
3. Everything false the student said, and the truth, even if already corrected.
4. Any correction to the key. If the student gave a point away, which one, and that it wasn't counted. With `Raises: no`, that nothing was raised.
5. The next action, then the readiness verdict. After a gap on a `deep` row, offer `/drill <track> <id>` now.

## 8. Grade and write back
If the key is wrong, fix it and mark again from the learner's words.

**First,** settle the marks. An edge case or belief never put counts for nothing. A point marked `gave away` is `not reached`.

**Second look.** For each point still `own` or `asked`, take the reply its reason is quoted from and reread the student's message just before it. Cover the reply, and write the answer someone who doesn't know the point would most naturally give. If the message, that answer and what the learner had said and still held together hold the point and its reason, or the message made a link that was the learner's to make, the student gave it away. Put `gave away` on its line, keep the learner's words and settle it as `not reached`. Other marks stand. If you can't reread that message, skip the point.

**Nothing to grade.** If every point is then `not reached`, no line says `gave away` and nothing else was answered, say so, correct any belief already voiced, delete `.teach-back/`, and write nothing else. If either side has said the main idea, or this message gives it away, first do steps 2 and 5.

**Layers shown:**
- **Recall:** the main idea `own`.
- **Discrimination:** the twin `separated`.
- **Composition:** an edge case `held`.

**Explained well** means the main idea and every other point not `unclear` is `own` or `asked`, at least two edge cases are `held`, none `failed` or `open`, and the retelling `kept`.

**Ledger result.** If several rows fit, the lowest applies. Leave out anything `unclear`:

| What happened | Result |
|---|---|
| Explained well | Layers shown credited; a row below `holding` goes up to it |
| Every point `own`, `asked` or `not reached`, but not explained well | Layers shown credited, status unchanged |
| Any point `bare` | No layers credited, status unchanged, gap queued |
| An edge case `failed` | `shaky`, miss `slip` |
| The twin `confused` | `shaky`, miss `disc`, gap queued |
| Any point `missing` | `shaky`, miss `cue`, gap queued. On a `deep` row, `drill` |
| Any point `wrong`, or a voiced belief `accepted` | `drill`, miss `struct`, misconception recorded |

- Gaps queued by any fitting row go to the drill queue.
- **Only the first row can move a status up**, and `shaky` never lifts a `drill` row. Never set `solid`, and never remove a layer. `miss` changes only through the last four rows.
- **`Raises: no`:** gaps still count, but no layer is credited and no status goes up.
- `cal` becomes `over` if something wrong, other than a guess, survived a follow-up and still stands.

**Then write, in order:**
1. **answers.md:** in one write, `Stage: closing`, the settled marks and notes, and `## Result` with the full new ledger row.
2. **An open exercise:** if the debrief gives away an idea it tests, follow `## Open exercise lines` in `AGENTS.md`.
3. **ledger.md:** write the row from `## Result`: `status`, `layers`, `cal`, `miss`, `last` (today) and, in the last cell, any misconception and `teach-back YYYY-MM-DD`, replacing an older one. Keep the rest of the cell, `deep` tags included.
4. **state.md** (under 40 lines): recompute readiness per area and the verdict per `docs/rules/readiness.md`. Add the gaps to the drill queue (max 5). Fix or remove a queue note that this session disproved. Take the objective off if it went to `holding`. Set one next action: `/drill <track> <id>` for a gap. A `failed` edge case isn't a gap. With no gap, keep the next action already there, unless it was about this row or an edge case `failed`: then `/quiz <track> <area> practice` in a later session. Follow `## Open exercise lines` in `AGENTS.md`.
5. **log.md:** one entry, at most 4 lines:
   ```
   ## YYYY-MM-DD · teach-back · <id>
   Result: <one line>. Debriefed <id>. Weak: <gaps, or none>. Next: <one line>.
   ```
6. Delete `data/<track>/.teach-back/`.

Nothing goes to `bank.md` or `assessments.md`.

## Prohibitions
Before the debrief, never teach, state, hint at or confirm a point the learner hasn't made, in role or out.

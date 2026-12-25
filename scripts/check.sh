#!/bin/sh
cd "$(dirname "$0")/.." || exit 1
fail=0
err() { echo "FAIL: $*"; fail=1; }

for s in scripts/*.sh; do
  sh -n "$s" || err "shell syntax: $s"
done
if command -v shellcheck >/dev/null 2>&1; then
  shellcheck -S warning scripts/*.sh || err "shellcheck"
else
  echo "skip: shellcheck not installed"
fi

for p in playbooks/*.md; do
  n=$(basename "$p" .md)
  w=".claude/skills/$n/SKILL.md"
  if [ -f "$w" ]; then
    grep -q "playbooks/$n.md" "$w" || err "$w does not point at $p"
  else
    err "no Claude Code wrapper for $p (expected $w)"
  fi
  grep -q "| \`/$n" AGENTS.md || err "AGENTS.md command table has no /$n"
  grep -q "| \`/$n" README.md || err "README.md command table has no /$n"
done
for w in .claude/skills/*/SKILL.md; do
  [ -L "$(dirname "$w")" ] && continue
  n=$(basename "$(dirname "$w")")
  [ -f "playbooks/$n.md" ] || err "$w has no matching playbook"
done

if command -v ruby >/dev/null 2>&1; then
  for f in .claude/skills/*/SKILL.md skills/*/SKILL.md; do
    [ -L "$(dirname "$f")" ] && continue
    ruby -ryaml -e 'y = File.read(ARGV[0])[/\A---\n(.*?)\n---\n/m, 1] or abort "no frontmatter"; YAML.safe_load(y)' "$f" >/dev/null 2>&1 || err "invalid YAML frontmatter: $f"
  done
else
  echo "skip: ruby not installed, frontmatter not parsed"
fi

for f in state guidelines syllabus ledger notes bank assessments log; do
  [ -f "templates/track/$f.md" ] || err "missing templates/track/$f.md"
done
[ -f templates/shared/concepts.md ] || err "missing templates/shared/concepts.md"
[ -f templates/profile.md ] || err "missing templates/profile.md"
[ -f templates/plan.md ] || err "missing templates/plan.md"
for r in deep-topics questions question-bank freshness readiness voice-input paid-resources; do
  [ -f "docs/rules/$r.md" ] || err "missing docs/rules/$r.md"
done
[ -f docs/rules/interview.md ] || err "missing docs/rules/interview.md"
rule_max_lines=60
for r in docs/rules/*.md; do
  n=$(basename "$r")
  grep -q "^| \`$r\`" AGENTS.md || err "AGENTS.md on-demand rules table has no $r"
  grep '^- \*\*`docs/rules/`\*\*' CONTRIBUTING.md | grep -q "\`$n\`" || err "CONTRIBUTING.md 'How the pieces fit' does not list $n"
  lines=$(wc -l < "$r" | tr -d ' ')
  [ "$lines" -gt "$rule_max_lines" ] || continue
  readers=$(grep -l "$r" playbooks/*.md docs/rules/*.md | grep -vxF "$r")
  whole=$(echo "$readers" | while read -r p; do
    [ -n "$p" ] && grep "$r" "$p" | grep -v '`## ' | grep -q . && echo "$p"
  done)
  if [ -z "$readers" ] || [ -n "$whole" ]; then
    echo "WARN: $r is $lines lines (over $rule_max_lines) and is read whole (${whole:+by }$(echo "${whole:-no pointer names its sections}" | tr '\n' ' ' | sed 's/ $//')) - weigh the context budget, or name the \`## \` sections to read in each pointer"
  fi
done
for s in scripts/*.sh; do
  awk 'NR > 1 && /^[[:space:]]*#/ { printf "%s:%d: %s\n", FILENAME, NR, $0 }' "$s" | grep . && err "$s carries comments (CONTRIBUTING: scripts carry no comments)"
done
for h in 'Intake' 'JD judgement defaults' 'Tiering' 'Yield filter' 'Resume claims' 'Depth ladder' 'Risks to frame' 'Mock round' 'Modes' 'Talkability map' 'Done' 'Sandbox (/sandbox)' 'Teach-back (/teach-back)'; do
  grep -q "^## $h" docs/rules/interview.md 2>/dev/null || err "interview rule lost its '## $h' section"
done
check_rule_pointers() {
  rule=$1
  shift
  for p in playbooks/*.md docs/rules/*.md; do
    [ "$p" = "$rule" ] && continue
    grep "$rule" "$p" | grep -o '`## [^`]*`' | tr -d '`' | while IFS= read -r h; do
      grep -qxF "$h" "$rule" 2>/dev/null || echo "FAIL: $p names '$h', which $rule does not have"
    done | grep . && fail=1
  done
  for p in "$@"; do
    ptr=$(grep "$rule" "$p")
    [ -n "$ptr" ] || { err "$p does not point at $rule"; continue; }
    echo "$ptr" | grep -q '`## ' || err "$p points at $rule without naming the sections to read"
  done
}
check_rule_pointers docs/rules/career.md playbooks/track-new.md playbooks/probe.md playbooks/quiz.md playbooks/drill.md playbooks/sandbox.md playbooks/teach-back.md playbooks/status.md playbooks/refresh.md docs/rules/readiness.md
for h in 'Career defaults' 'Career intake' 'Role discussion' 'Trimming' 'Coverage' 'Focus set' 'Career sessions' 'Interview-ready' 'Career refresh'; do
  grep -qxF "## $h" docs/rules/career.md 2>/dev/null || err "career rule lost its '## $h' section"
done
for p in track-new probe quiz drill sandbox teach-back status refresh; do
  grep 'docs/rules/career.md' "playbooks/$p.md" | grep -q 'Kind: career' || err "playbooks/$p.md does not hand Kind: career tracks to docs/rules/career.md"
done
for c in probe quiz drill sandbox teach-back; do
  sed -n '/^## Career sessions$/,/^## Interview-ready$/p' docs/rules/career.md | grep -F -- "- **\`/$c\`:**" | grep -qF 'docs/rules/interview.md' || err "docs/rules/career.md '## Career sessions' does not cover /$c"
done
grep -qF 'Web searches use role and technology names only' docs/rules/career.md || err "docs/rules/career.md lost its rule on what web searches may carry"
for p in playbooks/track-new.md docs/rules/career.md; do
  grep -qF '/track-new <slug> to finish setup' "$p" || err "$p does not resume an unfinished career setup"
done
grep '^- Kind: standard' templates/track/guidelines.md | grep -q 'career' || err "guidelines template's 'Kind:' line does not list career"
grep -q '^## Career' templates/track/guidelines.md || err "guidelines template has no Career section"
grep -qF 'delete its `## Career` section' playbooks/track-new.md || err "playbooks/track-new.md does not delete the template's Career section on other tracks"
check_rule_pointers playbooks/quiz.md playbooks/sandbox.md
check_rule_pointers playbooks/drill.md playbooks/sandbox.md
check_rule_pointers docs/rules/interview.md playbooks/track-new.md playbooks/probe.md playbooks/quiz.md playbooks/drill.md playbooks/sandbox.md playbooks/status.md playbooks/refresh.md playbooks/teach-back.md docs/rules/readiness.md
sandbox_sections='1. Load context
2. Resume or pick
3. Suggest
4. Environment
5. Prepare
6. Attempt, check, guide
7. Explain
8. Write back
Prohibitions'
[ -f playbooks/sandbox.md ] || err "missing playbooks/sandbox.md"
echo "$sandbox_sections" | while IFS= read -r h; do
  grep -qxF "## $h" playbooks/sandbox.md 2>/dev/null || echo "FAIL: playbooks/sandbox.md lost its '## $h' section"
done | grep . && fail=1
grep -qF 'docs/rules/paid-resources.md' playbooks/sandbox.md || err "playbooks/sandbox.md does not point at docs/rules/paid-resources.md"
grep -qF '`/sandbox`' docs/rules/freshness.md || err "docs/rules/freshness.md does not run the quick check for /sandbox"
grep -qF '  sandbox/' AGENTS.md || err "AGENTS.md data layout has no sandbox/"
grep '^## Turn format' AGENTS.md | grep -qF '`/sandbox`' || err "AGENTS.md turn format does not cover /sandbox"
grep 'docs/rules/interview.md' playbooks/sandbox.md | grep -qF '`## Sandbox (/sandbox)`' || err "playbooks/sandbox.md does not point at the '## Sandbox (/sandbox)' section of docs/rules/interview.md"
grep -qxF '## Open exercise lines' AGENTS.md || err "AGENTS.md lost its '## Open exercise lines' section"
for p in playbooks/probe.md playbooks/quiz.md playbooks/drill.md playbooks/teach-back.md playbooks/refresh.md docs/rules/interview.md; do
  grep 'AGENTS.md' "$p" | grep -qF '`## Open exercise lines`' || err "$p does not point at '## Open exercise lines' in AGENTS.md"
done
for p in playbooks/quiz.md playbooks/drill.md playbooks/status.md; do
  grep -qF '`/sandbox <track> <id>`' "$p" || err "$p never recommends /sandbox <track> <id>"
done
open_lines=$(sed -n '/^## Open exercise lines$/,/^## Rules loaded/p' AGENTS.md)
for t in '- sandbox open:' 'PAID RUNNING' 'taught YYYY-MM-DD by /<command>'; do
  echo "$open_lines" | grep -qF -- "$t" || err "AGENTS.md '## Open exercise lines' does not keep '$t'"
done
while IFS='|' read -r p t; do
  grep -qF -- "$t" "$p" || err "$p lost '$t'"
done <<'EOF'
docs/rules/readiness.md|`/sandbox` exercises. They never count towards the number, average, last three, recency
docs/rules/readiness.md|**READY on a Target to build or operate** (the `Target:` line in `guidelines.md`) also needs one `S` row
playbooks/status.md|leave out `S` rows
playbooks/status.md|`S` rows never count as full assessments
playbooks/status.md|- `- sandbox open:` under Open flags → `/sandbox <track>` to resume it
playbooks/quiz.md|ignore `S` rows
playbooks/quiz.md|skip the objectives on the `- sandbox open:` line
playbooks/sandbox.md|append the next `S` row
playbooks/sandbox.md|**Newer results elsewhere stand.**
playbooks/sandbox.md|Paused, go through **Pausing**
playbooks/sandbox.md|needs an estimate and a yes before it is created or used
playbooks/sandbox.md|**Credentials** never go into files, chat or command output
docs/rules/paid-resources.md|never run anything there that creates or enlarges something billed
playbooks/drill.md|the exercise no longer counts as unaided for it
playbooks/probe.md|Send exactly `What made you pick that?`
AGENTS.md|the whole message is `What made you pick that?`
docs/rules/question-bank.md|never one marked `cued`
templates/track/assessments.md|they never count towards the number, average, last three or recency of full assessments
EOF
teach_back_sections='1. Load context
2. Resume or pick
3. Fix the key
4. The student
5. Edge cases
6. Tell it once more
7. Debrief
8. Grade and write back
Prohibitions'
[ -f playbooks/teach-back.md ] || err "missing playbooks/teach-back.md"
echo "$teach_back_sections" | while IFS= read -r h; do
  grep -qxF "## $h" playbooks/teach-back.md 2>/dev/null || echo "FAIL: playbooks/teach-back.md lost its '## $h' section"
done | grep . && fail=1
for m in own asked bare missing wrong unclear 'not reached'; do
  grep -qF "| \`$m\` |" playbooks/teach-back.md 2>/dev/null || err "playbooks/teach-back.md does not define the mark '$m'"
done
for t in 'send only after the write has succeeded' 'only a point the answer can'"'"'t be reached without' 'a queue note that this session disproved' '`wc -l < data/<track>/log.md`' 'No sentence in the reply may contain a point that hasn'"'"'t landed' 'keep the next action already there' '`if clear: <mark>`' 'the learner has answered a follow-up on it. Until then it is `not reached`' 'two edge cases that aren'"'"'t `unclear`' 'dropping each point that was right or garbled' 'finish the other parts and go to section 7 without a retelling' 'Never set `solid`' 'no layer is credited and no status goes up' 'again as a whole file' 'It then counts neither way: ask no more about it' 'A belief the opening voices starts as `open`' 'correct any belief already voiced'; do
  grep -qF -- "$t" playbooks/teach-back.md 2>/dev/null || err "playbooks/teach-back.md lost '$t'"
done
tb_key=$(sed -n '/^## Follow-ups$/,/^## Opening$/p' playbooks/teach-back.md 2>/dev/null)
echo "$tb_key" | grep -qxF '## Opening' || err "playbooks/teach-back.md: key.md has no '## Follow-ups' before '## Opening'"
for t in broad case simpler return; do
  echo "$tb_key" | grep "^- P1 $t: " | grep -qF 'easy: ' || err "playbooks/teach-back.md: key.md has no '$t' follow-up with the easiest answer to it"
done
grep '^- \*\*Follow-ups:\*\*' playbooks/teach-back.md | grep -F 'of the form `happens`' | grep -qF 'None voices a wrong belief' || err "playbooks/teach-back.md does not hold the prepared follow-ups to the form 'happens'"
sed -n '/^## Open thread$/,/^```$/p' playbooks/teach-back.md | grep '^Check: <form ' | grep -qF 'easy: ' || err "playbooks/teach-back.md: answers.md has no 'Check:' line with the form, then the easiest answer, in its open thread"
grep '^- \*\*Follow-ups:\*\*' playbooks/teach-back.md | grep -F 'section 4, step 3' | grep -qF 'before writing `key.md`' || err "playbooks/teach-back.md does not test the prepared follow-ups against the easiest answer before key.md is written"
grep -qF 'needs:' playbooks/teach-back.md && err "playbooks/teach-back.md still has 'needs:' where 'easy:' belongs"
tb_check=$(grep '^3\. \*\*Draft and check' playbooks/teach-back.md)
for t in '`Check:`' 'its next unused `broad`, `case` or `simpler`' 'keep `return` for the return' 'note it on the point'"'"'s line (`used: broad, case`)' 'first the form of the question' 'for each part that hasn'"'"'t landed and that the reply touches, `easy:`' 'the answer someone who doesn'"'"'t know that part would most naturally give' 'using only what the reply itself says and common sense' 'read the reply and that answer with what the learner has already said and still holds' 'in the retelling, only what they said in it' 'If together they hold the missing point, or the missing reason, the reply gives it away' 'even as a described situation' 'rewrite it and check again' 'fits no form' 'write `open` for an open question and `none` otherwise'; do
  echo "$tb_check" | grep -qF -- "$t" || err "playbooks/teach-back.md: the check before each reply lost '$t'"
done
tb_forms=$(sed -n '/^\*\*Question forms\.\*\*/,/^\*\*Marks\.\*\*/p' playbooks/teach-back.md)
for t in '- `happens`: ' '- `why`: ' '- `clash`: ' '- `compare`, for the twin only: ' 'prepared ones, edge cases and the twin included' 'a situation that states no result' 'quoted, then only "how do those fit together?"' 'how does that compare with ...?' 'No yes/no, either/or, "how can/could/would ...", "why not", "why couldn'"'"'t ..." or "does that mean ..."' 'never a fact or rule that decides the answer' 'never a comparison with something else' 'with nothing added that says where to look' 'Never connect a case back to the topic' 'that can'"'"'t both be true' 'Never twice about the same answer' 'The opening may be an open question instead' 'asking for a garbled word again needs no form'; do
  echo "$tb_forms" | grep -qF -- "$t" || err "playbooks/teach-back.md: the question forms lost '$t'"
done
grep '^- \*\*Follow-ups:\*\*' playbooks/teach-back.md | grep -qF '`simpler` (a smaller case of the same thing)' || err "playbooks/teach-back.md does not hold 'simpler' to a smaller case of the same thing"
grep '^2\. \*\*Choose' playbooks/teach-back.md | grep -qF 'If the learner contradicts themselves and has taken neither statement back, ask the `clash` first' || err "playbooks/teach-back.md does not put a contradiction before a new case"
grep '^| `missing` |' playbooks/teach-back.md | grep -qF 'a wrong answer they call a guess' || err "playbooks/teach-back.md does not mark a wrong guess as missing"
grep -F 'counts as a try at the main idea' playbooks/teach-back.md | grep -qF "wasn't a guess" || err "playbooks/teach-back.md marks a wrong guess at an open question as wrong"
grep '^- For each point with a mark' playbooks/teach-back.md | grep -qF 'or `bare` if that reason was a guess' || err "playbooks/teach-back.md marks a right point with a guessed reason as wrong"
grep '^\*\*Nothing to grade' playbooks/teach-back.md | grep -qF 'or this message gives it away' || err "playbooks/teach-back.md leaves no record when the closing correction gives the main idea away"
grep '^- \*\*asks what you meant' playbooks/teach-back.md | grep -qF 'decides no point' && grep '^\*\*Tries' playbooks/teach-back.md | grep -F "isn't a try" | grep -qF 'a question about what you meant' || err "playbooks/teach-back.md does not say how to answer a question about the situation"
grep -F 'raises or settles before you put it counts as put' playbooks/teach-back.md | grep -qF 'Tries on it start at the first follow-up' || err "playbooks/teach-back.md counts a try before the first follow-up on a twin or belief the learner raised"
grep '^- `cal` becomes `over`' playbooks/teach-back.md | grep -qF 'other than a guess' || err "playbooks/teach-back.md counts a guess as overconfidence"
grep '^- \*\*asks "is that right?"' playbooks/teach-back.md | grep -qF 'Say that once' || err "playbooks/teach-back.md repeats that the answer comes at the end"
grep '^\*\*After three tries' playbooks/teach-back.md | grep -F '"You pick", here or at the three choices, means end' | grep -qF 'Name a part only by the situation' || err "playbooks/teach-back.md does not end on 'you pick' when parts are stuck, or names what was missing"
sed -n '/^## 7/,/^## 8/p' playbooks/teach-back.md | grep '^2\. ' | grep -qF "in the learner's own words, with nothing added" || err "playbooks/teach-back.md adds to what the learner said in the debrief"
for t in '· point "' '· reason "' 'Without a quote for the reason, or if you have to stretch one, it is `bare`' 'A right point with a wrong reason is `wrong`' 'picked from options the student offered earns nothing' 'a saying, or the point said again, isn'"'"'t a reason'; do
  grep '^- For each point with a mark' playbooks/teach-back.md | grep -qF -- "$t" || err "playbooks/teach-back.md: the two quotes behind a mark lost '$t'"
done
grep -qxF -- '- Student turns: 1 · check at 10' playbooks/teach-back.md || err "playbooks/teach-back.md: answers.md does not hold the number of the next turn check"
grep '^2\. \*\*Choose' playbooks/teach-back.md | grep -F '`check at`' | grep -F '10 more' | grep -qF '"You pick" means go on' || err "playbooks/teach-back.md does not run the turn check from its number"
grep -F 'An edge case and its point count as one' playbooks/teach-back.md | grep -F 'step out of role at once' | grep -qF '`/drill`' || err "playbooks/teach-back.md does not offer to end when a second part is stuck"
grep '^5\. ' playbooks/teach-back.md | grep -qF "Send only the student's reply" || err "playbooks/teach-back.md does not keep the written check out of the message"
grep -F 'ask the question under `## Open thread` again' docs/rules/resume.md | grep -F 'without its `Check:` line' | grep -qF 'held back with it instead, also without its check' || err "docs/rules/resume.md does not drop the 'Check:' line when a resume asks the question again"
grep -F 'has no text under its last heading' docs/rules/resume.md | grep -qF 'a `Check:` line alone' || err "docs/rules/resume.md takes a 'Check:' line alone for an open thread"
grep '^- \*\*The return\*\*' playbooks/teach-back.md | grep -qF 'or a new situation if that is used' || err "playbooks/teach-back.md has no question for a return whose follow-up is used"
grep -qF '  .teach-back/' AGENTS.md || err "AGENTS.md data layout has no .teach-back/"
grep '^## Turn format' AGENTS.md | grep -qF '`/teach-back`' || err "AGENTS.md turn format does not cover /teach-back"
sed -n '/^## Truthfulness$/,$p' AGENTS.md | grep -F '`/teach-back`' | grep -qF '`key.md`' || err "AGENTS.md '## Truthfulness' lost the exception for wrong beliefs voiced in /teach-back"
echo "$open_lines" | grep -qF '`/teach-back`' || err "AGENTS.md '## Open exercise lines' does not cover the /teach-back debrief"
grep '^## Quick check' docs/rules/freshness.md | grep -qF '`/teach-back`' || err "docs/rules/freshness.md does not run the quick check for /teach-back"
grep 'docs/rules/interview.md' playbooks/teach-back.md | grep -qF '`## Teach-back (/teach-back)`' || err "playbooks/teach-back.md does not point at the '## Teach-back (/teach-back)' section of docs/rules/interview.md"
grep 'docs/rules/interview.md' playbooks/teach-back.md | grep -q 'Kind: interview' || err "playbooks/teach-back.md does not hand Kind: interview tracks to docs/rules/interview.md"
for p in playbooks/status.md playbooks/quiz.md playbooks/drill.md; do
  grep -qF 'Optional: /teach-back <track> <id>' "$p" || err "$p does not carry the optional /teach-back line"
  grep -F 'Optional: /teach-back <track> <id>' "$p" | grep -qF 'a `holding` row that is also `deep`' || err "$p's optional /teach-back line does not require a holding row that is also deep or heavy"
  grep -F 'Optional: /teach-back <track> <id>' "$p" | grep -qF -- "isn't on the \`- sandbox open:\` line, and whose \`last\` isn't today" || err "$p's optional /teach-back line does not skip open-exercise and same-day rows"
done
for p in playbooks/probe.md playbooks/quiz.md playbooks/drill.md; do
  grep -qF 'data/<track>/.teach-back/' "$p" || err "$p does not say to leave data/<track>/.teach-back/ alone"
done
grep -F '.teach-back/' playbooks/status.md | grep -qF 'Unfinished' || err "playbooks/status.md does not mention an unfinished .teach-back/ folder"
grep -F 'Unfinished' playbooks/status.md | grep -qF 'offer only the debrief' || err "playbooks/status.md offers to continue a teach-back on a Cram or closed interview track"
for t in 'quick freshness check' 'with the readiness verdict'; do
  grep -F "$t" skills/study-harness/SKILL.md | grep -qF '`/teach-back`' || err "skills/study-harness/SKILL.md leaves /teach-back out of the line on '$t'"
done
grep -qF '/teach-back' docs/rules/readiness.md || err "docs/rules/readiness.md does not cover /teach-back"
grep '^\*\*When to write it' docs/rules/interview.md | grep -qF '`/teach-back`' || err "docs/rules/interview.md '## Done' does not write the verdict line after /teach-back"
grep 'STALE tracks' scripts/status.sh | grep -qF '/teach-back' || err "scripts/status.sh STALE reminder does not list /teach-back"
tb_rule=$(sed -n '/^## Teach-back (\/teach-back)$/,/^## Refresh/p' docs/rules/interview.md)
for t in 'replaces the playbook' 'With `Raises: no`' 'the one `## Done` sets' 'never lowers a level' 'never clears `OVERCLAIM`' 'Only mock rounds count' 'never changes the core count' 'Never in Cram, and never once the track is closed' 'neither is any level above it' 'After a leftover folder is debriefed, the ledger is still written' 'edge cases that were never put' 'leaves the status unchanged, unless one of the last four rows'; do
  echo "$tb_rule" | grep -qF -- "$t" || err "docs/rules/interview.md '## Teach-back (/teach-back)' lost '$t'"
done
sed -n '/^## Done$/,/^## /p' docs/rules/interview.md | grep -qF 'whatever its `status`' || err "docs/rules/interview.md '## Done' does not say that Done reads \`layers\`, not \`status\`"
sed -n '/^## Done$/,/^## /p' docs/rules/interview.md | grep '^1\. ' | grep -qF 'the latest mock row' || err "docs/rules/interview.md '## Done' does not judge a core objective by its latest mock row"
grep '^- \*\*solid:' docs/rules/interview.md | grep -F 'latest mock round' | grep -qF "\`status\` hasn't since become" || err "docs/rules/interview.md '## Talkability map' calls a row solid after a weaker mock or a dropped status"
sed -n '/^## Talkability map$/,/^## /p' docs/rules/interview.md | grep -qF 'its `status` has since become `shaky` or `drill`' || err "docs/rules/interview.md '## Talkability map' does not mark a row at its bar whose status dropped"
tb_look=$(grep '^\*\*Second look' playbooks/teach-back.md)
for t in 'the reply its reason is quoted from' 'Cover the reply' 'write the answer someone who doesn'"'"'t know the point would most naturally give' 'a link that was the learner'"'"'s to make' '`gave away` on its line' 'settle it as `not reached`' 'can'"'"'t reread that message, skip the point'; do
  echo "$tb_look" | grep -qF -- "$t" || err "playbooks/teach-back.md: the second look before grading lost '$t'"
done
check_rule_pointers docs/rules/resume.md playbooks/teach-back.md playbooks/sandbox.md
grep 'docs/rules/resume.md' playbooks/teach-back.md | grep -qF '`## Teach-back`' || err "playbooks/teach-back.md does not point at the '## Teach-back' section of docs/rules/resume.md"
grep 'docs/rules/resume.md' playbooks/sandbox.md | grep -qF '`## Sandbox`' || err "playbooks/sandbox.md does not point at the '## Sandbox' section of docs/rules/resume.md"
grep -F 'The topic has been worked on since' docs/rules/resume.md | grep -F '`Log at start:`' | grep -qF 'correct any wrong belief the student voiced' || err "docs/rules/resume.md does not start afresh, with voiced beliefs corrected, when the topic was worked on since"
sed -n '/^\*\*Second look/,$p' playbooks/teach-back.md | grep -q '^\*\*Nothing to grade' || err "playbooks/teach-back.md does not take the second look before 'Nothing to grade'"
grep '^\*\*Nothing to grade' playbooks/teach-back.md | grep -qF 'no line says `gave away`' || err "playbooks/teach-back.md treats a session whose only credited points were given away as nothing to grade"
grep '^1\. \*\*answers.md:' playbooks/teach-back.md | grep -qF 'the settled marks and notes' || err "playbooks/teach-back.md does not save the second look for an interrupted write-back"
tb_debrief=$(sed -n '/^## 7/,/^## 8/p' playbooks/teach-back.md)
echo "$tb_debrief" | grep '^2\. ' | grep -qF '`not reached` point without `gave away`' || err "playbooks/teach-back.md calls a given-away point not covered in the debrief"
echo "$tb_debrief" | grep '^4\. ' | grep -F "it wasn't counted" | grep -qF 'With `Raises: no`' || err "playbooks/teach-back.md does not say in the debrief that a given-away point wasn't counted, or that nothing was raised"
book_sections='Ingest and index
Book syllabus
Tiering
Difficulty
Prerequisites
Attaching a source
Teaching from a book
Grading and citations
Flagged facts
Book readiness'
[ -f docs/rules/book.md ] || err "missing docs/rules/book.md"
echo "$book_sections" | while IFS= read -r h; do
  grep -qxF "## $h" docs/rules/book.md 2>/dev/null || echo "FAIL: book rule lost its '## $h' section"
done | grep . && fail=1
grep 'docs/rules/book.md' playbooks/source-add.md 2>/dev/null | grep -qF '`## Attaching a source`' || err "playbooks/source-add.md does not point at the '## Attaching a source' section of docs/rules/book.md"
check_rule_pointers docs/rules/book.md docs/rules/freshness.md
ptr=$(grep 'docs/rules/book.md' playbooks/track-new.md)
for h in 'Ingest and index' 'Book syllabus' 'Tiering' 'Difficulty' 'Prerequisites'; do
  echo "$ptr" | grep -qF "\`## $h\`" || err "playbooks/track-new.md does not point at docs/rules/book.md naming '## $h'"
done
echo "$ptr" | grep -q 'Kind: book' || err "playbooks/track-new.md does not hand Kind: book tracks to docs/rules/book.md"
echo "$ptr" | grep -q 'scripts/ingest.sh' || err "playbooks/track-new.md does not run scripts/ingest.sh before building a book syllabus"
while IFS='|' read -r p secs; do
  ptr=$(grep 'docs/rules/book.md' "$p")
  [ -n "$ptr" ] || { err "$p does not point at docs/rules/book.md"; continue; }
  echo "$ptr" | grep -q 'Kind: book' || err "$p does not hand Kind: book tracks to docs/rules/book.md"
  echo "$ptr" | grep -qF 'data/<track>/sources/' || err "$p does not hand tracks with data/<track>/sources/ to docs/rules/book.md"
  echo "$secs" | tr ',' '\n' | while IFS= read -r h; do
    echo "$ptr" | grep -qF "\`## $h\`" || echo "FAIL: $p does not point at docs/rules/book.md naming '## $h'"
  done | grep . && fail=1
done <<'EOF'
playbooks/probe.md|Teaching from a book,Grading and citations,Flagged facts,Book readiness
playbooks/drill.md|Teaching from a book,Grading and citations,Flagged facts,Book readiness
playbooks/sandbox.md|Teaching from a book,Grading and citations,Flagged facts,Book readiness
playbooks/teach-back.md|Teaching from a book,Grading and citations,Flagged facts,Book readiness
playbooks/quiz.md|Grading and citations,Flagged facts,Book readiness
playbooks/refresh.md|Flagged facts
docs/rules/readiness.md|Book readiness
EOF
grep -q '^## Interview' templates/track/guidelines.md && { grep -q 'delete its `## Interview` section' playbooks/track-new.md || err "playbooks/track-new.md does not delete the template's Interview section on standard tracks"; }
grep -q '^- Kind: standard' templates/track/guidelines.md || err "guidelines template has no 'Kind:' line defaulting to standard"
grep '^- Kind: standard' templates/track/guidelines.md | grep -q 'book' || err "guidelines template's 'Kind:' line does not list book"
grep -q '## Flagged facts' templates/track/syllabus.md || err "syllabus template does not document '## Flagged facts'"
grep -q '## Skipped (low value)' templates/track/syllabus.md || err "syllabus template does not document '## Skipped (low value)'"
for t in core adj hard 'needs:' 'src:'; do
  grep -qF "\`$t" templates/track/syllabus.md || err "syllabus template does not document the '$t' key-concepts tag"
done
grep -q '^## Readiness verdict$' templates/track/state.md || err "state template lost '## Readiness verdict'"
grep -q '^## Next action$' templates/track/state.md || err "state template lost '## Next action'"

tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
cp -R scripts templates "$tmp/"
sh "$tmp/scripts/status.sh" | grep -q 'no tracks yet' || err "status.sh: empty data/ not reported"
mkdir -p "$tmp/data"
cp -R templates/track "$tmp/data/alpha"
cp -R templates/track "$tmp/data/demo"
cp -R templates/shared "$tmp/data/shared"
out=$(sh "$tmp/scripts/status.sh")
echo "$out" | grep -q '^- demo | NOT READY' || err "status.sh: demo track not listed with its verdict"
echo "$out" | grep -q '^- shared' && err "status.sh: listed data/shared as a track"
cat <<'EOF' > "$tmp/data/plan.md"
| Order | Track | Skills to study | Builds on | Notes |
|---|---|---|---|---|
| 1 | `demo` | basics | — | first |
| 2 | `alpha` | advanced | demo | second |
EOF
sed 's/{{YYYY-MM-DD}}/2020-01-01/' templates/track/syllabus.md > "$tmp/data/demo/syllabus.md"
out_ordered=$(sh "$tmp/scripts/status.sh")
demo_line=$(echo "$out_ordered" | awk '/^- demo \|/{print NR; exit}')
alpha_line=$(echo "$out_ordered" | awk '/^- alpha \|/{print NR; exit}')
[ -n "$demo_line" ] && [ -n "$alpha_line" ] && [ "$demo_line" -lt "$alpha_line" ] || err "status.sh: did not follow data/plan.md order"
echo "$out_ordered" | grep -q '^- demo | .* | STALE:' || err "status.sh: stale source not flagged"
cp -R templates/track "$tmp/data/job"
sed 's/^- Kind: standard.*/- Kind: interview/' templates/track/guidelines.md > "$tmp/data/job/guidelines.md"
sed 's/{{YYYY-MM-DD}}/2020-01-01/' templates/track/syllabus.md > "$tmp/data/job/syllabus.md"
awk '/^## Readiness verdict/{print; getline; print "Done: 9/12 core · 0 adjacent gaps · 2/3 risks framed · interview in 18h (2026-12-12 10:00)"; next} {print}' templates/track/state.md > "$tmp/data/job/state.md"
out_job=$(sh "$tmp/scripts/status.sh")
echo "$out_job" | grep -qF -- '- job | Done: 9/12 core · 0 adjacent gaps · 2/3 risks framed · interview in 18h (2026-12-12 10:00)' || err "status.sh: interview track not listed with its progress line and interview time"
echo "$out_job" | grep -q '^- job | .*STALE' && err "status.sh: interview track flagged STALE"
echo "$out_job" | grep -q '^- demo | .* | STALE:' || err "status.sh: standard track no longer flagged STALE beside an interview track"
cp -R templates/track "$tmp/data/roles"
sed 's/^- Kind: standard.*/- Kind: career/' templates/track/guidelines.md > "$tmp/data/roles/guidelines.md"
sed 's/{{YYYY-MM-DD}}/2020-01-01/' templates/track/syllabus.md > "$tmp/data/roles/syllabus.md"
awk '/^## Readiness verdict/{print; getline; print "Building: 6/14 core in mocks · 11/22 breadth held · 24/36 tested"; next} {print}' templates/track/state.md > "$tmp/data/roles/state.md"
sh "$tmp/scripts/status.sh" | grep '^- roles | Building: 6/14 core in mocks · 11/22 breadth held · 24/36 tested | ' | grep -q 'STALE:' || err "status.sh: career track not listed with its progress line, or not flagged STALE"
cp -R templates/track "$tmp/data/lab"
awk '/^## Next action/{print; getline; print "/sandbox lab: run the checks again · PAID RUNNING: rented machine, disk (stopped, still billed)"; next} {print}' templates/track/state.md > "$tmp/data/lab/state.md"
sh "$tmp/scripts/status.sh" | grep -q '^- lab | .* | next: .* · PAID RUNNING: rented machine, disk (stopped, still billed)$' || err "status.sh: paid resources still running not shown on the next-action line"

full_row=$(sed -n "s/.*\`grep -cE '\([^']*\)' data\/<track>\/assessments.md\`.*/\1/p" docs/rules/readiness.md)
[ -n "$full_row" ] || err "docs/rules/readiness.md gives no command to count full assessments"
cp templates/track/assessments.md "$tmp/assessments.md"
for n in 1 2 3 4 5 S1; do
  echo "| $n | 2026-01-01 | 40 | 85 | basics (80) | ok | - |" >> "$tmp/assessments.md"
done
[ "$(grep -cE "${full_row:-^}" "$tmp/assessments.md")" = 5 ] || err "readiness: five full assessments plus an S1 row do not count as 5"

for p in playbooks/probe.md playbooks/quiz.md playbooks/drill.md; do
  grep '^- Rules:' "$p" | grep -qF '`docs/rules/questions.md`' || err "$p does not load docs/rules/questions.md"
done
draw=$(sed -n 's/^7\. .*`\(od [^`]*\)`.*/\1/p' docs/rules/questions.md)
[ -n "$draw" ] || err "docs/rules/questions.md gives no command to draw the key's letter"
draws=$(i=0; while [ $i -lt 60 ]; do sh -c "${draw:-:}"; i=$((i + 1)); done)
[ "$(echo "$draws" | grep -c '')" = 60 ] || err "questions: a draw of the key's letter does not print exactly one line"
[ "$(echo "$draws" | sort -u | tr -d '\n')" = ABCD ] || err "questions: 60 draws of the key's letter do not cover exactly A to D"

load_context=$(sed -n '/^## 1\. Load context$/,/^## 2\./p' playbooks/sandbox.md)
open_row=$(echo "$load_context" | sed -n "s/.*\`grep -rl --include=exercise.md '\([^']*\)' data\/<track>\/sandbox\`.*/\1/p")
up_row=$(echo "$load_context" | sed -n "s/.*\`grep -rE --include=exercise.md '\([^']*\)' data\/<track>\/sandbox\`.*/\1/p")
status_row=$(sed -n "s/.*\`grep -rhE --include=exercise.md '\([^']*\)' data\/<track>\/sandbox\`.*/\1/p" playbooks/status.md)
[ -n "$open_row" ] || err "playbooks/sandbox.md section 1 gives no command to find an open exercise"
[ -n "$up_row" ] || err "playbooks/sandbox.md section 1 gives no command to find resources still up"
[ "$status_row" = "$up_row" ] || err "playbooks/status.md and playbooks/sandbox.md look for resources still up in different ways"
box="$tmp/data/lab/sandbox"
mkdir -p "$box/now/work" "$box/old"
cat <<'EOF' > "$box/now/exercise.md"
- Status: open
- Approved: up-run, up-stop up to 10, spent about 2, of which 1 in closed periods · pricing page, 2026-01-01
- up-run: provider · 5 per day running, 1 stopped · since 2026-01-01 10:00 · running
- up-stop: provider · 1 per day stopped · since 2026-01-01 10:00 · stopped
- up-free: own server · free · since 2026-01-01 10:00 · running
- gone: provider · 5 per day running, 1 stopped · since 2026-01-01 10:00 · removed
the job is no longer running
EOF
cat <<'EOF' > "$box/old/exercise.md"
- Status: finished
- up-kept-run: provider · 5 per day running · since 2026-01-01 10:00 · kept 2026-01-02 · running
- up-kept-stop: provider · 1 per day stopped · since 2026-01-01 10:00 · kept 2026-01-02 · stopped
- gone-kept: provider · 5 per day running · since 2026-01-01 10:00 · kept 2026-01-02 · removed
EOF
cp "$box/now/exercise.md" "$box/now/work/notes.md"
[ "$(grep -rl --include=exercise.md "${open_row:-^}" "$box")" = "$box/now/exercise.md" ] || err "sandbox: the search for an open exercise does not find exactly the open one"
up=$(grep -rhE --include=exercise.md "${up_row:-^}" "$box" | sed 's/^- \([^:]*\):.*/\1/' | sort | tr '\n' ' ')
[ "$up" = "up-free up-kept-run up-kept-stop up-run up-stop " ] || err "sandbox: the search for resources still up found '$up', expected every running, stopped, kept and free one and no removed one"

ingest() { sh "$tmp/scripts/ingest.sh" "$@" 2>&1; }
src="$tmp/data/bk/sources"
fx="$tmp/fx"
mkdir -p "$fx"
printf '%s\n' '# Chapter One: Foundations' '' 'Every system starts small.' '' '## Why naive fails' '' 'One server cannot hold every request.' '' '```sh' '# not a heading' '```' '' '## Better design' '' 'Split the load.' '' '# Chapter Two: Scaling' '' 'Growth changes the design.' '' '## Partitioning' '' 'Split the data by key.' > "$fx/systems-book.md"
index_ok() {
  i="$1/index.md"
  t="$1/text.md"
  [ -f "$i" ] && [ -f "$t" ] || { echo "no index.md or text.md in $1"; return; }
  grep -q 'not a heading' "$i" && echo "$i indexed a line inside a code fence"
  rows=$(grep -cE '^\| [^-|]' "$i" | tr -d ' ')
  [ "$rows" = 6 ] || echo "$i has $rows rows, expected a header and 5 headings"
  grep -E '^\| [^-|]' "$i" | sed 1d | while IFS='|' read -r _ ch se _ ln _; do
    h=$(echo "${se:-$ch}" | sed 's/^ *//; s/ *$//')
    a=$(echo "$ln" | tr -d ' ' | cut -d- -f1)
    b=$(echo "$ln" | tr -d ' ' | cut -d- -f2)
    sed -n "${a}p" "$t" | grep -qE "^#+ .*$h" || echo "$i: '$h' starts at line $a, which is not its heading"
    [ "$b" -ge "$a" ] 2>/dev/null || echo "$i: '$h' has a bad range '$ln'"
  done
  c1=$(grep -E '^\| Chapter One: Foundations \| +\|' "$i" | awk -F'|' '{print $5}' | tr -d ' ' | cut -d- -f2)
  sed -n "$((c1 + 1))p" "$t" | grep -q '^# Chapter Two' || echo "$i: Chapter One does not end right before Chapter Two"
}
out_md=$(ingest bk "$fx/systems-book.md") || err "ingest.sh: Markdown ingest failed: $out_md"
for f in original.md text.md report.md index.md; do
  [ -f "$src/systems-book/$f" ] || err "ingest.sh: Markdown ingest wrote no $f"
done
cmp -s "$fx/systems-book.md" "$src/systems-book/text.md" || err "ingest.sh: Markdown text.md is not the book as is"
bad=$(index_ok "$src/systems-book")
[ -z "$bad" ] || err "ingest.sh: Markdown index: $bad"
if command -v pandoc >/dev/null 2>&1; then
  for f in epub html; do
    pandoc "$fx/systems-book.md" -s --metadata title=Systems -o "$fx/systems-$f.$f" 2>/dev/null || { err "pandoc could not build the $f fixture"; continue; }
    o=$(ingest bk "$fx/systems-$f.$f") || err "ingest.sh: $f ingest failed: $o"
    [ -f "$src/systems-$f/original.$f" ] && [ -f "$src/systems-$f/report.md" ] || err "ingest.sh: $f ingest wrote no original.$f or report.md"
    bad=$(index_ok "$src/systems-$f")
    [ -z "$bad" ] || err "ingest.sh: $f index: $bad"
  done
else
  echo "skip: pandoc not installed, EPUB and HTML ingest not tested"
fi
pdf_obj() {
  wc -c < "$pdf_f" | tr -d ' ' >> "$pdf_f.off"
  printf '%s 0 obj\n%s\nendobj\n' "$1" "$2" >> "$pdf_f"
}
pdf_make() {
  pdf_f=$1
  shift
  printf '%%PDF-1.4\n' > "$pdf_f"
  : > "$pdf_f.off"
  kids=""
  k=0
  for _ in "$@"; do kids="$kids $((4 + 2 * k)) 0 R"; k=$((k + 1)); done
  pdf_obj 1 '<< /Type /Catalog /Pages 2 0 R >>'
  pdf_obj 2 "<< /Type /Pages /Kids [$kids ] /Count $# >>"
  pdf_obj 3 '<< /Type /Font /Subtype /Type1 /BaseFont /Helvetica >>'
  k=0
  for s in "$@"; do
    pdf_obj $((4 + 2 * k)) "<< /Type /Page /Parent 2 0 R /MediaBox [0 0 612 792] /Resources << /Font << /F1 3 0 R >> >> /Contents $((5 + 2 * k)) 0 R >>"
    pdf_obj $((5 + 2 * k)) "<< /Length $(printf '%s' "$s" | wc -c | tr -d ' ') >>
stream
$s
endstream"
    k=$((k + 1))
  done
  x=$(wc -c < "$pdf_f" | tr -d ' ')
  printf 'xref\n0 %d\n0000000000 65535 f \n' $((4 + 2 * $#)) >> "$pdf_f"
  while read -r o; do printf '%010d 00000 n \n' "$o" >> "$pdf_f"; done < "$pdf_f.off"
  printf 'trailer\n<< /Size %d /Root 1 0 R >>\nstartxref\n%d\n%%%%EOF\n' $((4 + 2 * $#)) "$x" >> "$pdf_f"
  rm -f "$pdf_f.off"
}
pdf_make "$fx/scan-book.pdf" \
  'BT /F1 18 Tf 72 700 Td (Contents: Chapter One, page 2) Tj ET' \
  'BT /F1 18 Tf 72 700 Td (Chapter One explains the naive design) Tj ET' \
  '12 w 100 600 m 100 700 l S 100 600 m 150 600 l S 180 600 m 180 700 l S 210 700 m 270 700 l S 240 700 m 240 600 l S 300 600 m 300 700 l 350 700 l S 300 650 m 340 650 l S 300 600 m 350 600 l S' \
  'BT /F1 18 Tf 72 700 Td (Chapter One ends with partitioning) Tj ET'
fakebin() {
  rm -rf "${tmp:?}/bin" && mkdir "$tmp/bin"
  for t in awk basename cat cp dd dirname grep mkdir mv rm sed tr wc pandoc pdftotext pdftoppm tesseract; do
    case " $* " in *" $t "*) continue ;; esac
    p=$(command -v "$t") && ln -s "$p" "$tmp/bin/$t"
  done
}
sh_bin=$(command -v sh)
pdf_ok() {
  t="$src/scan-book/text.md"
  [ "$(grep -c '^=== p\.[0-9]* ===$' "$t" 2>/dev/null)" = 4 ] || echo "text.md does not have one page marker per page"
  [ "$(grep '^=== p\.' "$t" 2>/dev/null | tr -d '=p. ' | tr '\n' ' ')" = "1 2 3 4 " ] || echo "page markers are not p.1 to p.4 in order"
  sed -n '/^=== p\.4 ===$/,$p' "$t" 2>/dev/null | grep -q 'ends with partitioning' || echo "page 4 text is missing after the image-only page"
  grep -q '^| 2 | [0-9]* | text |' "$src/scan-book/report.md" 2>/dev/null || echo "report.md does not list page 2 as text"
}
if command -v pdftotext >/dev/null 2>&1; then
  o=$(ingest bk2 "$fx/scan-book.pdf") || err "ingest.sh: PDF ingest failed: $o"
  src="$tmp/data/bk2/sources"
  bad=$(pdf_ok)
  [ -z "$bad" ] || err "ingest.sh: PDF: $bad"
  [ -f "$src/scan-book/original.pdf" ] || err "ingest.sh: PDF ingest wrote no original.pdf"
  [ -f "$src/scan-book/index.md" ] && err "ingest.sh: PDF ingest guessed an index"
  echo "$o" | grep -q '^- p\.1: lines 1-' || err "ingest.sh: PDF ingest did not print the first pages' line ranges"
  if command -v pdftoppm >/dev/null 2>&1 && command -v tesseract >/dev/null 2>&1; then
    grep -q '^| 3 | [0-9]* | ocr |' "$src/scan-book/report.md" || err "ingest.sh: image-only page not reported as ocr"
    sed -n '/^=== p\.3 ===$/,/^=== p\.4 ===$/p' "$src/scan-book/text.md" | grep -q 'LITE' || err "ingest.sh: OCR text of the image-only page missing"
  else
    echo "skip: pdftoppm or tesseract not installed, OCR not tested"
  fi
  fakebin pdftoppm tesseract
  o=$(PATH="$tmp/bin" "$sh_bin" "$tmp/scripts/ingest.sh" bk2 "$fx/scan-book.pdf" 2>&1) || err "ingest.sh: PDF ingest without OCR tools failed: $o"
  bad=$(pdf_ok)
  [ -z "$bad" ] || err "ingest.sh: PDF without OCR tools: $bad"
  grep -q '^| 3 | [0-9]* | skipped |' "$src/scan-book/report.md" || err "ingest.sh: image-only page not reported as skipped without OCR tools"
  echo "$o" | grep -q 'install .*tesseract' || err "ingest.sh: no install hint for OCR tools"
  src="$tmp/data/bk/sources"
else
  echo "skip: pdftotext not installed, PDF ingest not tested"
fi
fakebin pdftotext
o=$(PATH="$tmp/bin" "$sh_bin" "$tmp/scripts/ingest.sh" nopdf "$fx/scan-book.pdf" 2>&1) && err "ingest.sh: PDF ingest without pdftotext did not fail"
echo "$o" | grep -q 'pdftotext not found.*install' || err "ingest.sh: no install hint when pdftotext is missing: $o"
[ -d "$tmp/data/nopdf/sources/scan-book" ] && err "ingest.sh: wrote a source without pdftotext"
fakebin pandoc
printf '<html><body><h1>One</h1><p>x</p></body></html>\n' > "$fx/page.html"
o=$(PATH="$tmp/bin" "$sh_bin" "$tmp/scripts/ingest.sh" nopdf "$fx/page.html" 2>&1) && err "ingest.sh: HTML ingest without pandoc did not fail"
echo "$o" | grep -q 'pandoc not found.*install' || err "ingest.sh: no install hint when pandoc is missing: $o"
for b in a b c d; do cp "$fx/systems-book.md" "$fx/$b.md"; done
for b in a b c; do ingest four "$fx/$b.md" >/dev/null || err "ingest.sh: source $b refused below the limit"; done
o=$(ingest four "$fx/d.md") && err "ingest.sh: a fourth source was accepted"
[ -d "$tmp/data/four/sources/d" ] && err "ingest.sh: a refused fourth source left files behind"
touch "$tmp/data/four/sources/a/stale" "$tmp/data/four/sources/b/keep"
ingest four "$fx/a.md" >/dev/null || err "ingest.sh: re-ingesting an existing source at the limit failed"
[ -f "$tmp/data/four/sources/a/stale" ] && err "ingest.sh: re-ingest did not replace the source's outputs"
[ -f "$tmp/data/four/sources/b/keep" ] || err "ingest.sh: re-ingest touched another source"
cp "$fx/systems-book.md" "$fx/twin.md"
cp "$fx/systems-book.md" "$fx/twin.markdown"
ingest twins "$fx/twin.md" >/dev/null || err "ingest.sh: twin.md refused"
o=$(ingest twins "$fx/twin.markdown") || err "ingest.sh: twin.markdown refused beside twin.md: $o"
[ -f "$tmp/data/twins/sources/twin/original.md" ] || err "ingest.sh: twin.markdown replaced twin.md's source"
grep -q '^- File: twin.markdown$' "$tmp/data/twins/sources/twin-markdown/report.md" 2>/dev/null || err "ingest.sh: twin.markdown did not get its own source twin-markdown"
touch "$tmp/data/twins/sources/twin/keep" "$tmp/data/twins/sources/twin-markdown/stale"
ingest twins "$fx/twin.markdown" >/dev/null || err "ingest.sh: re-ingesting twin.markdown failed"
[ -f "$tmp/data/twins/sources/twin-markdown/stale" ] && err "ingest.sh: re-ingesting twin.markdown did not replace its own source"
[ -f "$tmp/data/twins/sources/twin/keep" ] || err "ingest.sh: re-ingesting twin.markdown touched twin.md's source"
[ "$(find "$tmp/data/twins/sources" -mindepth 1 -maxdepth 1 -type d | wc -l | tr -d ' ')" = 2 ] || err "ingest.sh: twin re-ingest did not leave exactly 2 sources"
cp "$fx/systems-book.md" "$fx/a.markdown"
ingest four "$fx/a.markdown" >/dev/null && err "ingest.sh: a same-stem fourth source was accepted"
[ -d "$tmp/data/four/sources/a-markdown" ] && err "ingest.sh: a refused same-stem fourth source left files behind"

sh -n .githooks/pre-commit || err "shell syntax: .githooks/pre-commit"
[ -x .githooks/pre-commit ] || err ".githooks/pre-commit is not executable"
grep -q 'scripts/privacy.sh' .githooks/pre-commit || err ".githooks/pre-commit does not run scripts/privacy.sh"
grep -qxF '.privacy-patterns' .gitignore || err ".gitignore does not exclude .privacy-patterns"
if command -v git >/dev/null 2>&1 && git rev-parse --git-dir >/dev/null 2>&1; then
  pg_out=$(sh scripts/privacy.sh) || err "privacy guard:
$pg_out"
  root=$(pwd)
  pg="$tmp/pg"
  pg_new() {
    rm -rf "$pg" && mkdir "$pg" && git -C "$pg" init -q && printf 'ok\n' > "$pg/README.md" && git -C "$pg" add README.md
  }
  pg_run() { (cd "$pg" && sh "$root/scripts/privacy.sh") >/dev/null 2>&1; }
  pg_new
  pg_run || err "privacy.sh: clean index flagged"
  mkdir "$pg/data" && printf 'x\n' > "$pg/data/state.md" && git -C "$pg" add -f data/state.md
  pg_run && err "privacy.sh: force-added data/ file not caught"
  pg_new
  printf 'x\n' > "$pg/book.PDF" && git -C "$pg" add book.PDF
  pg_run && err "privacy.sh: tracked book file not caught"
  pg_new
  printf 'mail %s\n' "learner""@""inbox.zz" > "$pg/a.md" && git -C "$pg" add a.md
  pg_run && err "privacy.sh: email address not caught"
  pg_new
  printf 'see %s\n' "someone""@""example.com" > "$pg/a.md" && git -C "$pg" add a.md
  pg_run || err "privacy.sh: allowlisted email flagged"
  pg_new
  printf '# names\nAcme Widgets\n' > "$pg/.privacy-patterns"
  printf 'I work at acme widgets\n' > "$pg/a.md" && git -C "$pg" add a.md
  pg_run && err "privacy.sh: .privacy-patterns entry not caught"
  git -C "$pg" rm -q --cached a.md
  pg_run || err "privacy.sh: untracked .privacy-patterns flagged on a clean index"
  git -C "$pg" add -f .privacy-patterns
  pg_run && err "privacy.sh: tracked .privacy-patterns not caught"
else
  echo "skip: git not available, privacy guard not run"
fi

scan_links() {
  find . -name '*.md' -not -path './data/*' -not -path './.git/*' | while read -r f; do
    d=$(dirname "$f")
    grep -o '](\([^)]*\))' "$f" | sed 's/^](//; s/)$//; s/#.*//' | while read -r l; do
      case "$l" in
        '' | http://* | https://* | mailto:*) continue ;;
      esac
      [ -e "$d/$l" ] || echo "$f -> $l"
    done
  done
}
broken=$(scan_links)
[ -z "$broken" ] || err "broken relative links:
$broken"

if [ "$fail" = 0 ]; then
  echo "all checks passed"
else
  exit 1
fi

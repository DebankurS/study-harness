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
for r in deep-topics question-bank freshness readiness voice-input; do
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
for h in 'Intake' 'JD judgement defaults' 'Tiering' 'Yield filter' 'Resume claims' 'Depth ladder' 'Risks to frame' 'Mock round' 'Modes' 'Talkability map' 'Done'; do
  grep -q "^## $h" docs/rules/interview.md 2>/dev/null || err "interview rule lost its '## $h' section"
done
for p in playbooks/track-new.md playbooks/probe.md playbooks/quiz.md playbooks/drill.md playbooks/status.md playbooks/refresh.md docs/rules/readiness.md; do
  ptr=$(grep 'docs/rules/interview.md' "$p")
  [ -n "$ptr" ] || { err "$p does not point at docs/rules/interview.md"; continue; }
  secs=$(echo "$ptr" | grep -o '`## [^`]*`' | tr -d '`')
  [ -n "$secs" ] || err "$p points at docs/rules/interview.md without naming the sections to read"
  echo "$secs" | while read -r h; do
    [ -z "$h" ] || grep -qxF "$h" docs/rules/interview.md || echo "FAIL: $p names '$h', which docs/rules/interview.md does not have"
  done | grep . && fail=1
done
grep -q '^## Interview' templates/track/guidelines.md && { grep -q 'delete its `## Interview` section' playbooks/track-new.md || err "playbooks/track-new.md does not delete the template's Interview section on standard tracks"; }
grep -q '^- Kind: standard' templates/track/guidelines.md || err "guidelines template has no 'Kind:' line defaulting to standard"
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

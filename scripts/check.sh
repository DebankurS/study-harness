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
grep -q '^| `docs/rules/interview.md`' AGENTS.md || err "AGENTS.md on-demand rules table has no docs/rules/interview.md"
grep -q '^## Intake' docs/rules/interview.md 2>/dev/null || err "interview rule lost its '## Intake' section"
for h in 'Tiering' 'Yield filter'; do
  grep -q "^## $h" docs/rules/interview.md 2>/dev/null || err "interview rule lost its '## $h' section"
done
grep -q 'docs/rules/interview.md' playbooks/track-new.md || err "playbooks/track-new.md does not point at docs/rules/interview.md"
grep -q 'docs/rules/interview.md' playbooks/probe.md || err "playbooks/probe.md does not point at docs/rules/interview.md"
grep -q '^## Depth ladder' docs/rules/interview.md 2>/dev/null || err "interview rule lost its '## Depth ladder' section"
grep -q 'docs/rules/interview.md' playbooks/quiz.md || err "playbooks/quiz.md does not point at docs/rules/interview.md"
grep -q 'docs/rules/interview.md' playbooks/drill.md || err "playbooks/drill.md does not point at docs/rules/interview.md"
grep -q '^## Mock round' docs/rules/interview.md 2>/dev/null || err "interview rule lost its '## Mock round' section"
for p in status refresh; do
  grep -q 'docs/rules/interview.md' "playbooks/$p.md" || err "playbooks/$p.md does not point at docs/rules/interview.md"
done
grep -q 'docs/rules/interview.md' docs/rules/readiness.md || err "docs/rules/readiness.md does not point at docs/rules/interview.md"
for h in 'Modes' 'Done'; do
  grep -q "^## $h" docs/rules/interview.md 2>/dev/null || err "interview rule lost its '## $h' section"
done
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
# Study plan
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
awk '/^## Readiness verdict/{print; getline; print "Done: 9/12 core · 0 adjacent gaps · 2/3 risks framed · interview in 18h"; next} {print}' templates/track/state.md > "$tmp/data/job/state.md"
out_job=$(sh "$tmp/scripts/status.sh")
echo "$out_job" | grep -q '^- job | Done: 9/12 core' || err "status.sh: interview track not listed with its progress line"
echo "$out_job" | grep -q '^- job | .*STALE' && err "status.sh: interview track flagged STALE"
echo "$out_job" | grep -q '^- demo | .* | STALE:' || err "status.sh: standard track no longer flagged STALE beside an interview track"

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

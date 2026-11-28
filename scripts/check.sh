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
grep -q '^## Readiness verdict$' templates/track/state.md || err "state template lost '## Readiness verdict'"
grep -q '^## Next action$' templates/track/state.md || err "state template lost '## Next action'"

tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
cp -R scripts templates "$tmp/"
sh "$tmp/scripts/status.sh" | grep -q 'no tracks yet' || err "status.sh: empty data/ not reported"
mkdir -p "$tmp/data"
cp -R templates/track "$tmp/data/demo"
cp -R templates/shared "$tmp/data/shared"
out=$(sh "$tmp/scripts/status.sh")
echo "$out" | grep -q '^- demo | NOT READY' || err "status.sh: demo track not listed with its verdict"
echo "$out" | grep -q '^- shared' && err "status.sh: listed data/shared as a track"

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

#!/bin/sh
top=$(git rev-parse --show-toplevel 2>/dev/null) || { echo "skip: privacy guard needs a git checkout"; exit 0; }
cd "$top" || exit 1
fail=0
hit() { echo "PRIVACY: $*"; fail=1; }

paths=$(git ls-files | grep -iE '^data/|(^|/)(AGENTS|CLAUDE)\.local\.md$|^\.claude/settings\.local\.json$|(^|/)\.env|(^|/)\.privacy-patterns$|\.(pdf|epub|mobi|azw|azw3)$')
if [ -n "$paths" ]; then
  echo "$paths" | while read -r p; do echo "PRIVACY: $p is learner data, a local override or a book, and must not be tracked"; done
  fail=1
fi

allow='@(example\.(com|org|net)|[a-z0-9.-]+\.(invalid|test))$|^noreply@(anthropic|github)\.com$|@users\.noreply\.github\.com$'
emails=$(git grep --cached -I -n -o -E '[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}' 2>/dev/null | while IFS= read -r l; do
  e=${l##*:}
  echo "$e" | grep -qiE "$allow" || echo "${l%:*}"
done)
if [ -n "$emails" ]; then
  echo "$emails" | while read -r p; do echo "PRIVACY: $p has an email address outside the allowlist"; done
  fail=1
fi

if [ -f .privacy-patterns ]; then
  pf=$(mktemp)
  grep -vE '^[[:space:]]*(#|$)' .privacy-patterns > "$pf"
  if [ -s "$pf" ]; then
    pats=$(git grep --cached -I -n -i -F -f "$pf" 2>/dev/null | cut -d: -f1,2)
    if [ -n "$pats" ]; then
      echo "$pats" | while read -r p; do echo "PRIVACY: $p matches a line in .privacy-patterns"; done
      fail=1
    fi
  fi
  rm -f "$pf"
fi

if [ "$fail" = 0 ]; then
  echo "privacy guard: clean"
else
  echo "Unstage or remove the files above (git rm --cached <file> keeps your copy)."
  exit 1
fi

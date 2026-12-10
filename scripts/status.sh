#!/bin/sh
# Prints each track's readiness verdict and next action in data/plan.md order
# when present (then remaining tracks alphabetically), and marks a track STALE
# when its syllabus source hasn't been confirmed current recently (never for
# `Kind: interview` tracks, whose source is a frozen JD snapshot). Read-only.
# Reads the line below "## Readiness verdict" and "## Next action" in each state.md.
cd "$(dirname "$0")/.." || exit 0
STALE_DAYS=30

age_days() {
  s=$(date -j -f %Y-%m-%d "$1" +%s 2>/dev/null || date -d "$1" +%s 2>/dev/null) || return 1
  echo $(( ($(date +%s) - s) / 86400 ))
}

print_track() {
  c=$1
  d="data/$c"
  f="$d/state.md"
  [ -f "$f" ] || return 1
  v=$(awk '/^## Readiness verdict/{getline; print; exit}' "$f")
  n=$(awk '/^## Next action/{getline; print; exit}' "$f")
  b="$d/syllabus.md"
  ck=$(grep -m1 '^- Checked:' "$b" 2>/dev/null | grep -oE '[0-9]{4}-[0-9]{2}-[0-9]{2}' | head -1)
  [ -n "$ck" ] || ck=$(grep -m1 '^- Retrieved or derived:' "$b" 2>/dev/null | grep -oE '[0-9]{4}-[0-9]{2}-[0-9]{2}' | head -1)
  tag=""
  # Interview tracks anchor on a frozen JD snapshot, so they are never STALE.
  if grep -qE '^- Kind:[[:space:]]*interview' "$d/guidelines.md" 2>/dev/null; then
    ck=""
  fi
  if [ -n "$ck" ]&& a=$(age_days "$ck") && [ "$a" -gt "$STALE_DAYS" ]; then
    tag=" | STALE: source last checked $ck ($a days)"
    stale=1
  fi
  echo "- $c | $v | next: $n$tag"
  found=1
  return 0
}

echo "Study harness: where you left off (from data/*/state.md)"
found=0
stale=""
seen=" "

if [ -f data/plan.md ]; then
  ordered=$(awk -F'|' '
    NF >= 3 {
      col1 = $2
      gsub(/^[ \t]+|[ \t]+$/, "", col1)
      if (col1 ~ /^[0-9]+/) {
        col2 = $3
        gsub(/`|^[ \t]+|[ \t]+$/, "", col2)
        gsub(/[ \t]+$/, "", col2)
        if (col2 != "" && col2 !~ /\{\{/) print col2
      }
    }
  ' data/plan.md)
  for c in $ordered; do
    case "$seen" in *" $c "*) continue ;; esac
    if [ "$c" = "shared" ] || [ "$c" = "_profile" ]; then
      continue
    fi
    [ -d "data/$c" ] || continue
    if print_track "$c"; then
      seen="$seen$c "
    fi
  done
fi

for d in data/*/; do
  [ -d "$d" ] || continue
  c=$(basename "$d")
  if [ "$c" = "shared" ] || [ "$c" = "_profile" ]; then
    continue
  fi
  case "$seen" in *" $c "*) continue ;; esac
  if print_track "$c"; then
    seen="$seen$c "
  fi
done

[ "$found" = 1 ] || echo "(no tracks yet: run /track-new <slug> [source])"
if [ -f data/plan.md ]; then
  echo "Reminder for the agent: if the learner's first message is not a command, show this list, recommend the single best next command (prefer the track most recently worked on, else the first in data/plan.md; any order is fine and the learner can switch freely), and ask whether to start it. If there are no tracks, offer /track-new. Never ask for a target date."
else
  echo "Reminder for the agent: if the learner's first message is not a command, show this list, recommend the single best next command (prefer the track most recently worked on; any order is fine and the learner can switch freely), and ask whether to start it. If there are no tracks, offer /track-new. Never ask for a target date."
fi
[ -n "$stale" ] && echo "STALE tracks: the next /probe, /quiz or /drill on them re-checks anchored sources automatically; /refresh <track> does it now (docs/rules/freshness.md)."
exit 0

#!/bin/sh
max_sources=3
min_chars=10
first_pages=15

die() { echo "ingest: $*" >&2; exit 1; }
[ $# -eq 2 ] || { echo "usage: sh scripts/ingest.sh <track> <file>" >&2; exit 2; }
track=$1
file=$2
case "$track" in '' | .* | */*) die "bad track name '$track'" ;; esac
[ -f "$file" ] || die "no such file: $file"
file="$(cd "$(dirname "$file")" && pwd)/$(basename "$file")"
cd "$(dirname "$0")/.." || exit 1

name=$(basename "$file")
ext=$(echo "${name##*.}" | tr '[:upper:]' '[:lower:]')
[ "$ext" = "$name" ] && ext=""
slug=$(echo "${name%.*}" | tr '[:upper:]' '[:lower:]' | sed 's/[^a-z0-9][^a-z0-9]*/-/g; s/^-//; s/-$//')
[ -n "$slug" ] || slug=book

fmt=""
[ "$(dd if="$file" bs=5 count=1 2>/dev/null)" = "%PDF-" ] && fmt=pdf
[ -z "$fmt" ] && [ "$(dd if="$file" bs=1 skip=30 count=28 2>/dev/null)" = "mimetypeapplication/epub+zip" ] && fmt=epub
if [ -z "$fmt" ]; then
  case "$ext" in
    pdf) die "$name does not look like a PDF" ;;
    epub) [ "$(dd if="$file" bs=2 count=1 2>/dev/null)" = "PK" ] && fmt=epub || die "$name does not look like an EPUB" ;;
    html | htm | xhtml) fmt=html ;;
    md | markdown | mdown | txt) fmt=md ;;
    *) sed -n '1,20p' "$file" | grep -qiE '<html|<!doctype html' && fmt=html ;;
  esac
fi
[ -n "$fmt" ] || die "cannot tell the format of $name (supported: PDF, EPUB, HTML, Markdown)"

case "$fmt" in
  pdf) command -v pdftotext >/dev/null 2>&1 || die "pdftotext not found. Install poppler: brew install poppler (macOS) or sudo apt install poppler-utils (Debian/Ubuntu)" ;;
  epub | html) command -v pandoc >/dev/null 2>&1 || die "pandoc not found. Install it: brew install pandoc (macOS) or sudo apt install pandoc (Debian/Ubuntu)" ;;
esac

sdir="data/$track/sources"
lname=$(echo "$name" | tr '[:upper:]' '[:lower:]')
holds_other() {
  [ -d "$sdir/$1" ] || return 1
  had=$(sed -n 's/^- File: //p' "$sdir/$1/report.md" 2>/dev/null | head -1 | tr '[:upper:]' '[:lower:]')
  [ -n "$had" ] && [ "$had" != "$lname" ]
}
taken=""
if holds_other "$slug"; then
  taken=$slug
  other=$had
  slug="$slug-$(echo "${ext:-$fmt}" | sed 's/[^a-z0-9]//g')"
  holds_other "$slug" && die "$sdir/$slug already holds another file. Rename $name and ingest it again."
fi
if [ ! -d "$sdir/$slug" ]; then
  n=0
  for d in "$sdir"/*/; do
    [ -d "$d" ] && n=$((n + 1))
  done
  [ "$n" -lt "$max_sources" ] || die "$track already has $n sources, the most a track can hold ($max_sources). Remove one from $sdir/ first."
fi
mkdir -p "$sdir" || exit 1
work="$sdir/.$slug.tmp"
rm -rf "$work"
mkdir "$work" || exit 1
trap 'rm -rf "$work"' EXIT
cp "$file" "$work/original.$fmt" || exit 1

fffd=$(printf '\357\277\275')
lig=$(printf '\357\254[\200-\206]')
count_hits() { LC_ALL=C grep -c "$1" "$2" | tr -d ' '; }

build_index() {
  awk -v slug="$slug" '
    { P[NR] = P[NR - 1] + ($0 !~ /^[ \t]*$/ && $0 !~ /^[ \t]*<\/?(div|span|header|section)[^>]*>[ \t]*$/) }
    /^[ \t]*(```|~~~)/ { fence = !fence; next }
    fence { next }
    /^#+[ \t]/ {
      match($0, /^#+/)
      t = $0
      sub(/^#+[ \t]+/, "", t)
      sub(/[ \t]*\{[^}]*\}[ \t]*$/, "", t)
      sub(/[ \t]+#+[ \t]*$/, "", t)
      gsub(/\|/, "/", t)
      if (t == "") next
      n++; L[n] = RLENGTH; T[n] = t; S[n] = NR; cnt[RLENGTH]++
    }
    END {
      print "# Index: " slug
      print ""
      print "Draft built from headings. Lines are in text.md."
      print ""
      print "| Chapter | Section | Pages | Lines |"
      print "|---|---|---|---|"
      if (n == 0) exit
      m = 99
      for (i = 1; i <= n; i++) if (L[i] < m) m = L[i]
      c = m
      if (cnt[m] == 1) { nx = 99; for (i = 1; i <= n; i++) if (L[i] > m && L[i] < nx) nx = L[i]; if (nx < 99) c = nx }
      s = 99
      for (i = 1; i <= n; i++) if (L[i] > c && L[i] < s) s = L[i]
      ch = ""
      for (i = 1; i <= n; i++) {
        if (L[i] != c && L[i] != s) continue
        e = NR
        for (j = i + 1; j <= n; j++) if (L[j] <= L[i]) { e = S[j] - 1; break }
        if (P[e] - P[S[i]] == 0) continue
        if (L[i] == c) { ch = T[i]; printf "| %s | | - | %d-%d |\n", T[i], S[i], e }
        else printf "| %s | %s | - | %d-%d |\n", ch, T[i], S[i], e
      }
    }' "$1"
}

if [ "$fmt" = md ]; then
  cp "$file" "$work/text.md" || exit 1
elif [ "$fmt" != pdf ]; then
  pandoc -f "$fmt" -t gfm --wrap=none "$file" -o "$work/text.md" || die "pandoc could not convert $name"
fi

if [ "$fmt" != pdf ]; then
  build_index "$work/text.md" > "$work/index.md"
  {
    echo "# Ingest report: $slug"
    echo ""
    echo "- File: $name"
    echo "- Format: $fmt"
    echo "- Lines: $(awk 'END { print NR }' "$work/text.md")"
    echo "- Characters: $(wc -m < "$work/text.md" | tr -d ' ')"
    echo "- Headings in the draft index: $(grep -cE '^\| [^-|]' "$work/index.md" | awk '{ print $1 - 1 }')"
    echo "- Lines with U+FFFD: $(count_hits "$fffd" "$work/text.md")"
    echo "- Lines with unmapped ligatures: $(count_hits "$lig" "$work/text.md")"
  } > "$work/report.md"
else
  ocr=""
  command -v pdftoppm >/dev/null 2>&1 && command -v tesseract >/dev/null 2>&1 && ocr=1
  pdftotext -layout "$file" "$work/raw.txt" || die "pdftotext could not read $name"
  mkdir "$work/p"
  np=$(awk -v d="$work/p" 'BEGIN { RS = "\f" } { n++; f = d "/" n ".txt"; printf "%s", $0 > f; close(f) } END { print n + 0 }' "$work/raw.txt")
  : > "$work/text.md"
  : > "$work/rows"
  : > "$work/first"
  skipped=""
  ocrd=""
  empty=""
  flagged=""
  line=0
  i=1
  while [ "$i" -le "$np" ]; do
    pf="$work/p/$i.txt"
    c=$(tr -d ' \t\r\n\f' < "$pf" | wc -c | tr -d ' ')
    st=text
    if [ "$c" -lt "$min_chars" ]; then
      if [ -n "$ocr" ]; then
        rm -f "$work/img.png"
        pdftoppm -f "$i" -l "$i" -r 300 -png -singlefile "$file" "$work/img" 2>/dev/null
        tesseract "$work/img.png" stdout > "$pf.ocr" 2>/dev/null
        oc=$(tr -d ' \t\r\n\f' < "$pf.ocr" | wc -c | tr -d ' ')
        if [ "$oc" -gt "$c" ]; then
          mv "$pf.ocr" "$pf"
          c=$oc
          st=ocr
          ocrd="$ocrd $i"
        elif [ "$c" -eq 0 ]; then
          st=empty
          empty="$empty $i"
        fi
      else
        st=skipped
        skipped="$skipped $i"
      fi
    fi
    fl=""
    [ "$(count_hits "$fffd" "$pf")" -gt 0 ] && fl="U+FFFD"
    [ "$(count_hits "$lig" "$pf")" -gt 0 ] && fl="${fl:+$fl, }ligature"
    [ -n "$fl" ] && flagged="$flagged $i"
    printf '=== p.%d ===\n' "$i" >> "$work/text.md"
    awk '1' "$pf" >> "$work/text.md"
    a=$((line + 1))
    line=$(awk 'END { print NR }' "$work/text.md")
    [ "$i" -le "$first_pages" ] && echo "p.$i: lines $a-$line" >> "$work/first"
    echo "| $i | $c | $st | $fl |" >> "$work/rows"
    i=$((i + 1))
  done
  {
    echo "# Ingest report: $slug"
    echo ""
    echo "- File: $name"
    echo "- Format: pdf"
    echo "- Pages: $np"
    echo "- OCR'd pages:${ocrd:- none}"
    echo "- Skipped pages (no OCR tools):${skipped:- none}"
    echo "- Empty pages:${empty:- none}"
    echo "- Pages with U+FFFD or unmapped ligatures:${flagged:- none}"
    echo ""
    echo "## First pages (find the table of contents here)"
    echo ""
    sed 's/^/- /' "$work/first"
    echo ""
    echo "## Pages"
    echo ""
    echo "| Page | Chars | Status | Flags |"
    echo "|---|---|---|---|"
    cat "$work/rows"
  } > "$work/report.md"
  rm -rf "$work/p" "$work/raw.txt" "$work/rows" "$work/first" "$work/img.png"
fi

rm -rf "${sdir:?}/$slug"
mv "$work" "$sdir/$slug" || exit 1
trap - EXIT
out="$sdir/$slug"
echo "Ingested $name as $out ($fmt)."
[ -n "$taken" ] && echo "- $sdir/$taken holds another file ($other), so this one is the separate source $slug."
echo "- text: $out/text.md"
echo "- report: $out/report.md"
if [ -f "$out/index.md" ]; then
  echo "- draft index: $out/index.md (check it against the book's contents)"
else
  echo "- no index yet: build $out/index.md from the table of contents (docs/rules/book.md, ## Ingest and index)."
  echo "First pages in text.md:"
  sed -n '/^## First pages/,/^## Pages/p' "$out/report.md" | grep '^- '
fi
if [ -n "${skipped:-}" ]; then
  echo "Skipped image-only pages:$skipped. To OCR them, install poppler (pdftoppm) and tesseract: brew install poppler tesseract (macOS) or sudo apt install poppler-utils tesseract-ocr (Debian/Ubuntu), then ingest again."
fi
exit 0

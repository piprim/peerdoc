#!/bin/sh
# Builds docs/audit.md from the checked results under .peerdoc/audit/pages/. Run from the repository root.
# usage: build-audit.sh                  build, check, copy to docs/audit.md, print "findings: <n>"
#        build-audit.sh list             print the pages that have a result (a meta, and the page still exists)
#        build-audit.sh counts <page>    check the result of one page, print its counts in the form of the check's answer
set -eu
P=.peerdoc/audit/pages
OUT=.peerdoc/audit/audit.md
SECTIONS='security work workflow coherence not-settled not-checkable rejected'
MARK='<!-- peerdoc:audit -->'

die() { echo "build-audit: $*" >&2; exit 1; }

title() {
  case $1 in
    security) echo 'Security' ;; work) echo "User's work" ;; workflow) echo 'Workflow logic' ;;
    coherence) echo 'Coherence' ;; not-settled) echo 'Not settled' ;; not-checkable) echo 'Not checkable' ;;
    rejected) echo 'Reported and rejected' ;;
  esac
}

# An entry is a "#### " heading in a class file, a "- " item at the start of a line in the three others.
pattern() { case $1 in security|work|workflow|coherence) echo '^#### ' ;; *) echo '^- ' ;; esac; }

# grep -c exits 1 when it counts nothing.
count() { grep -c "$(pattern "$1")" "$2" || true; }

pages() {
  [ -d "$P" ] || return 0
  find "$P" -type f -name meta | LC_ALL=C sort | while IFS= read -r m; do
    p=${m#"$P"/}; p=${p%/meta}
    if [ -f "$p" ]; then printf '%s\n' "$p"; fi
  done
}

# Refuses a result the counts cannot be trusted on, then prints the counts.
page_counts() {
  d=$P/$1
  for k in commit date; do
    [ -n "$(sed -n "s/^$k: //p" "$d/meta" 2>/dev/null)" ] || die "$d/meta: no \"$k: \" line"
  done
  for s in $SECTIONS; do
    f=$d/$s.md
    [ -f "$f" ] || die "missing file: $f"
    if grep -Eq '^#{1,3} ' "$f"; then die "$f: a line starts with \"# \", \"## \" or \"### \", which the audit file reads as a heading"; fi
    n=$(count "$s" "$f")
    if [ -s "$f" ] && [ "$n" = 0 ]; then die "$f: text but no entry; a section with nothing is an empty file"; fi
    case $s in security|work|workflow|coherence)
      [ "$(grep -c '^- \*\*Kind:\*\*' "$f" || true)" = "$n" ] || die "$f: $n \"#### \" headings, not as many \"- **Kind:**\" lines" ;;
    esac
  done
  printf 'security %s, work %s, workflow %s, coherence %s, not settled %s, not checkable %s, rejected %s\n' \
    "$(count security "$d/security.md")" "$(count work "$d/work.md")" "$(count workflow "$d/workflow.md")" \
    "$(count coherence "$d/coherence.md")" "$(count not-settled "$d/not-settled.md")" \
    "$(count not-checkable "$d/not-checkable.md")" "$(count rejected "$d/rejected.md")"
}

case ${1:-build} in
  list) pages; exit 0 ;;
  counts) [ $# -eq 2 ] || die "usage: build-audit.sh counts <page path>"; page_counts "$2"; exit 0 ;;
  build) ;;
  *) die "usage: build-audit.sh [list | counts <page path>]" ;;
esac

list=$(pages)
[ -n "$list" ] || die "nothing to build: no audited page"
if [ -e docs/audit.md ]; then
  [ "$(sed -n 2p docs/audit.md 2>/dev/null)" = "$MARK" ] || die "docs/audit.md has no peerdoc marker: not overwritten"
fi
printf '%s\n' "$list" | while IFS= read -r p; do page_counts "$p" > /dev/null; done

{
  printf '# Documentation audit\n%s\n\n' "$MARK"
  cat <<'NOTICE'
Pages checked against the code by two independent readers; each finding below was then
checked in the code by a third. No finding on a page does not mean the page is free of
errors. Nothing was run: every finding rests on reading the code. This file may hold
security findings with exact code pointers: read it before you commit or publish it.

| Page | Code as of | Audited on | Security | User's work | Workflow logic | Coherence | Not settled |
|---|---|---|---|---|---|---|---|
NOTICE
  printf '%s\n' "$list" | while IFS= read -r p; do
    d=$P/$p
    printf '| %s | %s | %s | %s | %s | %s | %s | %s |\n' "$p" \
      "$(sed -n 's/^commit: //p' "$d/meta")" "$(sed -n 's/^date: //p' "$d/meta")" \
      "$(count security "$d/security.md")" "$(count work "$d/work.md")" "$(count workflow "$d/workflow.md")" \
      "$(count coherence "$d/coherence.md")" "$(count not-settled "$d/not-settled.md")"
  done
  for s in $SECTIONS; do
    printf '\n## %s\n' "$(title "$s")"
    # awk 1, not cat: it ends a file that has no final newline.
    body=$(printf '%s\n' "$list" | while IFS= read -r p; do
      if [ -s "$P/$p/$s.md" ]; then printf '\n### %s\n\n' "$p"; awk 1 "$P/$p/$s.md"; fi
    done)
    if [ -n "$body" ]; then printf '%s\n' "$body"; else printf '\nNone found.\n'; fi
  done
} > "$OUT"

# The checks, on the file as built.
[ "$(sed -n 2p "$OUT")" = "$MARK" ] || die "check failed: the marker is not on line 2"
want=$(for s in $SECTIONS; do printf '## %s\n' "$(title "$s")"; done)
[ "$(grep '^## ' "$OUT")" = "$want" ] || die "check failed: the seven sections are not there, in order"
total=0
for s in $SECTIONS; do
  sum=0
  for n in $(printf '%s\n' "$list" | while IFS= read -r p; do count "$s" "$P/$p/$s.md"; done); do sum=$((sum + n)); done
  got=$(awk -v h="## $(title "$s")" '$0 == h { on = 1; next } /^## / { on = 0 } on' "$OUT" | grep -c "$(pattern "$s")" || true)
  [ "$got" = "$sum" ] || die "check failed: section $(title "$s") holds $got entries, the pages hold $sum"
  case $s in security|work|workflow|coherence) total=$((total + sum)) ;; esac
done

mkdir -p docs
cp "$OUT" docs/audit.md
echo "findings: $total"

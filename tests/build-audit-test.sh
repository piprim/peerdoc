#!/bin/sh
# Shell test of skills/doc-audit/build-audit.sh.
# usage: sh tests/build-audit-test.sh [shell]    the shell that runs the script, "sh" if none is given
set -eu
S=${1:-sh}
B=$(cd "$(dirname "$0")/.." && pwd)/skills/doc-audit/build-audit.sh
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
fail=0
ok() { if eval "$2"; then echo "ok   $1"; else echo "FAIL $1"; fail=1; fi; }

cd "$T" && git init -q . && mkdir -p docs "my docs"
echo '# A' > docs/a.md; echo '# B' > "my docs/b c.md"
A=.peerdoc/audit/pages/docs/a.md
page() { # page <path> <commit>: a result with seven empty files and a meta
  d=.peerdoc/audit/pages/$1; mkdir -p "$d"
  for s in security work workflow coherence not-settled not-checkable rejected; do : > "$d/$s.md"; done
  printf 'page: %s\ncommit: %s\ndate: 2026-12-15\n' "$1" "$2" > "$d/meta"
}
work_a() { printf '#### One\n\n- **Kind:** disagreement\n- **Checked:** read, not run\n\n#### Two\n\n- **Kind:** omission\n' > $A/work.md; }

ok "list is empty without results"        '[ -z "$($S "$B" list)" ]'
ok "build with nothing fails"             '! $S "$B" 2>/dev/null'
ok "and writes no audit file"             '[ ! -e docs/audit.md ]'

page docs/a.md abc1234; page "my docs/b c.md" abc1234; page docs/gone.md 0000000
work_a
printf -- '- "no newline at the end"' > $A/not-checkable.md
printf -- '- "a quote"\n  continued\n- "another"\n' > ".peerdoc/audit/pages/my docs/b c.md/not-checkable.md"

ok "list: existing pages only, sorted"    '[ "$($S "$B" list)" = "docs/a.md
my docs/b c.md" ]'
ok "counts of a page"                     '[ "$($S "$B" counts docs/a.md)" = "security 0, work 2, workflow 0, coherence 0, not settled 0, not checkable 1, rejected 0" ]'
ok "counts of a page with a space"        '[ "$($S "$B" counts "my docs/b c.md")" = "security 0, work 0, workflow 0, coherence 0, not settled 0, not checkable 2, rejected 0" ]'
ok "counts fails on a missing page"       '! $S "$B" counts docs/none.md 2>/dev/null'
ok "build prints the findings"            '[ "$($S "$B")" = "findings: 2" ]'
ok "marker on line 2"                     '[ "$(sed -n 2p docs/audit.md)" = "<!-- peerdoc:audit -->" ]'
ok "seven sections in order"              '[ "$(grep -c "^## " docs/audit.md)" = 7 ] && [ "$(grep "^## " docs/audit.md | sed -n 2p)" = "## User'"'"'s work" ] && [ "$(grep "^## " docs/audit.md | tail -n 1)" = "## Reported and rejected" ]'
ok "None found. in the five empty ones"   '[ "$(grep -c "^None found\.$" docs/audit.md)" = 5 ]'
ok "table row with the counts"            'grep -qF "| docs/a.md | abc1234 | 2026-12-15 | 0 | 2 | 0 | 0 | 0 |" docs/audit.md'
ok "the deleted page is not in the file"  '! grep -q "gone.md" docs/audit.md'
ok "a finding is copied as it is"         'grep -qxF -- "- **Checked:** read, not run" docs/audit.md'
ok "page heading in its section"          '[ "$(grep -c "^### docs/a.md$" docs/audit.md)" = 2 ] && [ "$(grep -c "^### my docs/b c.md$" docs/audit.md)" = 1 ]'
ok "a blank line before every heading"    'awk '"'"'/^##/ && prev != "" { bad = 1 } { prev = $0 } END { exit bad }'"'"' docs/audit.md'
cp docs/audit.md "$T/first"
ok "a second build gives the same file"   '$S "$B" >/dev/null && cmp -s docs/audit.md "$T/first"'

printf '## Not a section\n' >> $A/coherence.md
ok "a ## line in a section file fails"    '! $S "$B" 2>/dev/null && cmp -s docs/audit.md "$T/first"'
: > $A/coherence.md

printf -- '- "a quote\n## Usage"\n' > $A/not-settled.md
ok "a ## line beside an entry: counts fails" '! $S "$B" counts docs/a.md 2>/dev/null'
ok "and the build names the file"         '$S "$B" 2>&1 | grep -qF "not-settled.md" && cmp -s docs/audit.md "$T/first"'
: > $A/not-settled.md
printf '\n### Usage\n' >> $A/work.md
ok "a ### line in a class file: counts fails" '! $S "$B" counts docs/a.md 2>/dev/null'
work_a

echo 'None.' > $A/rejected.md
ok "text and no entry: counts fails"      '! $S "$B" counts docs/a.md 2>/dev/null'
ok "text and no entry: the build fails"   '! $S "$B" 2>/dev/null && cmp -s docs/audit.md "$T/first"'
: > $A/rejected.md

printf '\n#### A quoted line, not a finding\n' >> $A/work.md
ok "a #### without its Kind: counts fails" '! $S "$B" counts docs/a.md 2>/dev/null'
ok "a #### without its Kind: build fails"  '! $S "$B" 2>/dev/null && cmp -s docs/audit.md "$T/first"'
work_a

printf 'page: docs/a.md\ndate: 2026-12-15\n' > $A/meta
ok "a meta without its commit fails"      '! $S "$B" counts docs/a.md 2>/dev/null && ! $S "$B" 2>/dev/null && cmp -s docs/audit.md "$T/first"'
printf 'page: docs/a.md\ncommit: abc1234\ndate: 2026-12-15\n' > $A/meta

rm $A/rejected.md
ok "a missing section file fails"         '! $S "$B" 2>/dev/null && cmp -s docs/audit.md "$T/first"'
: > $A/rejected.md
ok "repaired, the build passes again"     '$S "$B" >/dev/null && cmp -s docs/audit.md "$T/first"'

printf '# Mine\n\nnotes\n' > docs/audit.md
ok "a foreign docs/audit.md is kept"      '! $S "$B" 2>/dev/null && [ "$(sed -n 1p docs/audit.md)" = "# Mine" ]'

# The check subagent reads SKILL.md, not the script: both must refuse the same lines.
ok "the skill forbids the prefixes the script refuses" 'grep -qF "starts with \`# \`, \`## \` or \`### \`" "${B%/*}/SKILL.md"'

exit $fail

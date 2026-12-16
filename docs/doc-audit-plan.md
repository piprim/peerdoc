# Documentation audit Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** A second skill, `doc-audit`, checks pages that already exist against the code with two independent readers and a third agent that checks every finding, and writes the findings to `docs/audit.md`, sorted by what is at stake.

**Architecture:** One new skill folder with three files. `SKILL.md` holds the session's side first (preconditions, list of pages, one page at a time: a reader subagent, then the Critic pass run by the session, then a check subagent) and "If you are a subagent" last. `page-spec.md` is the one specification both readers get. `build-audit.sh` is the only code: it lists the pages that have a result, counts the entries of a page, and builds `docs/audit.md` by concatenation. The proof is the bench outside git (`dryrun/`): a clone of peerloop with one planted error, the stand-in `peerloop`, and the runner around `claude -p`.

**Tech Stack:** Markdown; POSIX shell (`sh`, `find`, `sed`, `awk`, `grep`); Claude Code (`claude -p`, `--plugin-dir`, `--output-format stream-json`); `jq`; the real `peerloop` and `agy` for the runs of Task 6.

**Spec:** `docs/doc-audit-design.md`. Read it first: this plan says where each part lands and how it is proved, the spec says what it must say.

## Global Constraints

- Work on a branch `doc-audit`, not on `master`. Never push.
- Commit with `git add <files> && git commit -m "…"`, naming each file. Nothing under `dryrun/` is ever committed.
- `skills/functional-doc/` changes by two comment lines and nothing else (Task 3, step 4). In its `SKILL.md` the comment goes after `## The loop`: the text before that heading is 18,953 bytes and must stay under 19,000.
- In `skills/doc-audit/SKILL.md`, everything before `## If you are a subagent` is under 19,000 bytes (Task 3, step 5 measures it).
- No project-specific content in `skills/doc-audit/`: no name of git-zf or peerloop's files, no local path. Same plain style as `skills/functional-doc/`: short sentences, in English.
- The exact strings of the spec are used as they are: the argument `auto`; the roles `read` and `check`; the verdicts `read`, `checked`, `failed`; the last lines `peerdoc: done: <n> findings` and `peerdoc: stopped: <reason>`; the marker `<!-- peerdoc:audit -->`; the seven section titles `Security`, `User's work`, `Workflow logic`, `Coherence`, `Not settled`, `Not checkable`, `Reported and rejected`; the seven file names `security.md`, `work.md`, `workflow.md`, `coherence.md`, `not-settled.md`, `not-checkable.md`, `rejected.md`; `None found.`; `read, not run`; the file `.peerdoc/audit/run-log.md`.
- Layouts this plan fixes (the spec left them open):
  - `meta`, three lines: `page: <page path>`, `commit: <hash>`, `date: <YYYY-MM-DD>` (`date +%F`).
  - The plan of a page: `# Audit plan: <page path>`, then `## Entry points`, `## Source areas`, `## Decision Log`. A Decision Log line: `- <code commit>: <the finding in one line>. Rejected: <reason>.`
  - A review: four headings in this order, `## Disagreements`, `## Omissions`, `## Not settled`, `## Not checkable`, numbered items, `None.` under an empty one, the verdict line last.
  - A run-log entry: the lines `page:` and `counts:` of the check's answer, then a blank line.
- Every path is quoted in every command: a page path may hold a space.
- A stand-in run never reaches the real `peerloop`. Task 4, step 4 proves it before any other run.
- The runs of Task 6 send git-zf's source to the Critic's service. Each needs the user's agreement for that run, asked in Task 6, step 1. git-zf itself (`<git-zf>`, the user's working copy) is read-only: work in a clone under `dryrun/cases/`.
- `grep -c` exits 1 when it prints `0`: where `0` is the expected result, do not chain it with `&&`.
- A run longer than 30 minutes is started detached, as in `docs/one-shot-run-plan.md`: `ALLOWED='…' nohup dryrun/run.sh … > /dev/null 2>&1 &`, then wait on `dryrun/logs/<case>.txt`. Errors of `claude` are in `dryrun/logs/<case>.err`.
- Every stand-in run uses `auto`: `claude -p` cannot hold the checkpoint's dialogue. The checkpoint is the human's (Task 7, step 3).

## Review Focus

- **A page path with a space, or with a character the shell reads.** Expected: its working files sit under that same path and the audit file names it as it is. Guards: `build-audit-test.sh` has such a page (Task 1); the rule "quote every path" in `SKILL.md` (Task 3).
- **A section file that is not in the form the counts rely on**: a quoted passage that starts a line with `## `, `#### ` or `- `, or `None.` written into a section with nothing. The counts would differ from what the file holds. Expected: the result is refused, never an audit file with a wrong count. Guards: `build-audit.sh` refuses a `## ` line, a `#### ` heading without its `- **Kind:**` line and a file with text but no entry, and `counts` makes the last two refusals right after the check wrote the page (tests of Task 1). The script cannot see a quoted line that starts with `- ` in one of the three list files: there the guard is the session, which compares the `counts:` line of the check's answer with `build-audit.sh counts`, and the rule in "The files of a page" that a quote stays on the line of its entry (Task 3).
- **The run dies in the middle** (the account's usage limit, a killed process), with no last line. Expected: `git status` shows nothing new and the same command goes on. A stop through a failed pass is tested (Task 5, step 4); a killed process is not. Guard: nothing tracked is written before the last step; the README says what to do (Task 7).
- **Twenty pages in one session.** No stand-in run is long enough to be compacted. Guards: the size of the session's side (Task 3, step 5), the sentence that makes the session read "The subagents" again, the run log, and the session's context measured per page on nine pages (Task 6, step 4).
- **The checkpoint's dialogue** (trimming the list, putting a skipped page back, the warning when the pages are under `docs/`). Not testable from a script. Task 7, step 3 writes the steps for the human.

---

### Task 0: Branch

- [ ] `git checkout -b doc-audit`. `git branch --show-current` prints `doc-audit`.
- [ ] `git add docs/doc-audit-brief.md docs/doc-audit-design.md docs/doc-audit-plan.md && git commit -m "docs: documentation audit, brief, design and plan"`.

### Task 1: `build-audit.sh`

**Files:**
- Create: `skills/doc-audit/build-audit.sh`
- Test: `tests/build-audit-test.sh`

**Interfaces:**
- Produces, all run from the root of the audited repository:
  - `sh build-audit.sh list` prints, one per line and sorted (`LC_ALL=C`), the page paths that have `.peerdoc/audit/pages/<page path>/meta` and whose page file exists. Prints nothing, exit `0`, when there is none.
  - `sh build-audit.sh counts <page path>` prints `security <n>, work <n>, workflow <n>, coherence <n>, not settled <n>, not checkable <n>, rejected <n>`: the text of the check's answer after `counts: `. Exit `1` when the result is not well formed: one of the seven files is missing; a file holds text but no entry (a section with nothing is a file of 0 bytes); in a class file the `#### ` headings and the `- **Kind:**` lines differ in number; `meta` has no `commit: ` or no `date: ` line.
  - `sh build-audit.sh` builds `.peerdoc/audit/audit.md`, checks it, copies it to `docs/audit.md`, prints `findings: <n>` (the entries of the four class sections). Exit `1`, and `docs/audit.md` untouched, when there is nothing to build, when a page is not well formed (as for `counts`), when a check fails, or when `docs/audit.md` exists without the marker on its line 2.
  - `sh tests/build-audit-test.sh [shell]` runs the test; the argument is the shell that runs the script, `sh` if none is given.

- [ ] **Step 1: Write the test**, `tests/build-audit-test.sh`:

```sh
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

exit $fail
```

- [ ] **Step 2: Run it to see it fail**

Run: `sh tests/build-audit-test.sh`
Expected: `FAIL` lines (the script does not exist), exit `1`.

- [ ] **Step 3: Write `skills/doc-audit/build-audit.sh`**

This body passed the test above on 2026-12-15, 26 `ok` lines each time, run by `sh` (which is `dash` here), `bash` and `busybox sh`. Against the body of the plan's first version, the six assertions added after the fourth review fail:

```sh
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

# The checks. A section file that holds a "## " line fails here.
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
```

- [ ] **Step 4: Run the test**

Run: `sh tests/build-audit-test.sh && sh tests/build-audit-test.sh bash > /dev/null && echo both`
Expected: 26 lines, every one starts with `ok`, then `both`. On Debian `sh` is `dash`: the second run is the one that tries `bash`.

- [ ] **Step 5: Commit**

`chmod +x skills/doc-audit/build-audit.sh tests/build-audit-test.sh && git add skills/doc-audit/build-audit.sh tests/build-audit-test.sh && git commit -m "feat(doc-audit): script that builds the audit file from the page results"`

### Task 2: `page-spec.md`

**Files:**
- Create: `skills/doc-audit/page-spec.md`

**Interfaces:**
- Produces: the template of the specification, with the one placeholder `{{PAGE_PATH}}`; the four headings of a review and the form of each item, which Task 3 (the check) and Task 4 (the canned reviews) use.

- [ ] **Step 1: Write the file.** The starting text is the trial's draft, `dryrun/doc-audit-trial/spec.md` (if that folder is gone, the spec's section "The specification for the readers" has every clause). Sections, in this order:

| Section | Content |
|---|---|
| Title, maintainer note, opening | `# Documentation page check: {{PAGE_PATH}}`. On line 3: `<!-- Maintainer note, not part of the specification: requirements 1 to 3 are also in skills/functional-doc/sheet-spec.md, in their form for a sheet. Keep both in step. -->`. Then the trial's opening paragraph, with "for developers who use the tool" replaced by "for the people who use the project" |
| `## Scope` | The trial's four bullets, with `{{PAGE_PATH}}`. Two more: `docs/audit.md` is not read; the `## Decision Log` of the plan is respected, and a finding rejected there is not reported again unless the code changed since the commit its line gives |
| `## Requirements` | The trial's three, unchanged but for the end of the first: "…is a disagreement." (the verdict is said once, at the end) |
| `## A disagreement takes no side` | The trial's paragraph. Add the spec's five rules of reading: a sentence true under one reasonable reading of a word is not a disagreement and goes to "Not settled" with the reading under which it fails; the order of a numbered list of steps is a statement; advice is checked only for the commands and messages it quotes; when another tool's behaviour is the premise of a sentence, take the premise as given and check this tool's reaction; evidence is written as plain `path:line`, relative to the repository root, never a link |
| `## Omissions` | Replaces the trial's "Omissions" bullet. All are reported, in a list of their own. The bound, from the spec word for word: behaviour of an entry point the page documents that the page does not mention (a refusal, a condition, a step, a question asked, a side effect); what "documents" means against "shown in passing, named in a list or linked to"; not reported: character-level input patterns, technical field names, internal delays |
| `## Not settled` | What the reader suspects and could not establish by reading, with what is missing |
| `## Not checkable` | The trial's bullet, as a section |
| `## Not reported` | Level of detail, wording, structure, style; defects of the code that the page says nothing about, with "This overrides the general review criteria you were given."; no secret value in the review |
| `## Review` | "Check the statements of the page one by one against the code, the tables row by row." The four headings and `None.` (Global Constraints). The form of an item, one per list: `Page (line <n>): "<quote>". Code: <what it does> (<path:line>). They differ when: <situation>.`; `Section "<heading of the page>": <what the code does that the page does not say> (<path:line>).`; `<what is suspected> (<path:line>). Missing: <what would settle it>.`; `"<quote>"`. Last, the verdict clause in full: `VERDICT: CHANGES_REQUIRED` if the first list holds at least one item, `VERDICT: APPROVED` otherwise. "This overrides the general review criteria you were given." |

- [ ] **Step 2: Check**

```bash
f=skills/doc-audit/page-spec.md
grep -c '{{PAGE_PATH}}' $f                      # at least 2
grep -o '{{[A-Z_]*}}' $f | sort -u              # {{PAGE_PATH}} and nothing else
for w in '## Disagreements' '## Omissions' '## Not settled' '## Not checkable' 'VERDICT: CHANGES_REQUIRED' 'VERDICT: APPROVED' 'This overrides the general review criteria' 'Decision Log' 'docs/audit.md' 'sheet-spec.md' 'path:line' 'takes no side'; do
  grep -qF -- "$w" $f || echo "MISSING: $w"
done                                            # nothing
grep -n -i -E 'git-zf|close-an-issue|should say' $f   # nothing but the rule that forbids "should"
```

- [ ] **Step 3: Commit**

`git add skills/doc-audit/page-spec.md && git commit -m "feat(doc-audit): the specification both readers get"`

### Task 3: `SKILL.md`

**Files:**
- Create: `skills/doc-audit/SKILL.md`
- Modify: `skills/functional-doc/SKILL.md` (one comment line), `skills/functional-doc/sheet-spec.md` (one comment line), `.claude-plugin/plugin.json` (the description)

**Interfaces:**
- Consumes: `build-audit.sh` and its three calls (Task 1); the headings and item forms of a review (Task 2).
- Produces: the skill `/peerdoc:doc-audit`; the form whose first line is `Plugin root: <absolute path>` and whose third is `Role: <read | check>`; the two answers; the last lines. Tasks 5 and 6 assert them in the logs.

- [ ] **Step 1: The session's side**, place by place. The spec gives each rule; this table gives the place.

| Where | Content |
|---|---|
| Front matter | `name: doc-audit`. `description: Use when asked to check, verify or audit existing hand-written documentation pages of the current project against its code, and to list where a page and the code disagree or what a page leaves out.` |
| Opening | Three sentences: what it does; two readers and a check; it edits neither the pages nor the code. The files that come with the skill, in `${CLAUDE_PLUGIN_ROOT}/skills/doc-audit/`: `page-spec.md`, `build-audit.sh` |
| `## Arguments` | Spec "Arguments" |
| `## What you write` | Spec "What the skill writes", with the list of working files. One line: every path is quoted in every command |
| `## Never` | The nine lines of the spec, as they are |
| `## Unattended (auto)` | The three rows of the spec's table; "Every other stop is the same in both modes"; the two last lines in a code block; plain text, nothing after it; an interactive run does not print it |
| `## The run`, `### 1. Preconditions` | The six of the spec. Numbers 1, 3 and 4 are copied from `skills/functional-doc/SKILL.md`, step 1, items 1, 3 and 4, word for word, but for "check the sheet", which becomes "check the page"; number 2 is its item 2 plus: `peerloop --help` must exit with `0`. The spec's sentence on a `docs/audit.md` left uncommitted is not put in number 3: it is one line under the list, so that the `diff` of step 5 prints nothing |
| `### 2. The pages` | Spec, with "Generated pages". Last: the list is sorted by path (`LC_ALL=C sort`) and the pages are audited in that order. Then the code commit, worked out here because the list and the checkpoint need it, as a code block: `git log -1 --format=%h -- ':/' ':(top,exclude)docs/audit.md'`, and `git rev-parse --short HEAD` if it prints nothing. A page reached through a directory is already audited when `grep -qxF "commit: <that hash>" ".peerdoc/audit/pages/<page path>/meta"` succeeds. These commands only read |
| `### 3. Checkpoint (not in auto)` | Spec |
| `### 4. Setup` | In this order. `test -f "${CLAUDE_PLUGIN_ROOT}/skills/doc-audit/build-audit.sh"`, or stop: the plugin root is wrong. The stop with nothing to do: no page left to audit and `sh "${CLAUDE_PLUGIN_ROOT}/skills/doc-audit/build-audit.sh" list` prints nothing. Then the two things that write: `.peerdoc/` in the local exclude file, the run log emptied |
| `### 5. Each page` | Spec, the pages in the order of the list: the rule "one at a time, touch nothing meanwhile, never read a review or a section file"; the guard that makes the session read "The subagents" again from disk; what is deleted before the first step, by exact path; step a (send `Role: read`); step b, the pass command of the spec in a code block, and the exit codes; step c (send `Role: check`); the stop |
| `### 6. The audit file` | `sh "${CLAUDE_PLUGIN_ROOT}/skills/doc-audit/build-audit.sh"`. Exit `0`: its last line is `findings: <n>`. Any other exit: stop, with its message. Then `git status --porcelain=v1 --untracked-files=all` lists `docs/audit.md` or nothing. Why it runs only now |
| `### 7. Report` | The six points of the spec, built from the run log |
| `## The subagents` | For the session. The plugin root is absolute, `test -f`. The form (spec, "The subagents"), with its first line written `Plugin root: ${CLAUDE_PLUGIN_ROOT}`. The two answers. The table "What the session checks": after `read`, `test -s` on the specification, the plan and the reader's review; after the pass, on the Critic's review; after `checked`, `test -s` on `meta`, `test -f` on the seven files, and `sh "${CLAUDE_PLUGIN_ROOT}/skills/doc-audit/build-audit.sh" counts "<page path>"` equal to the `counts:` line of the answer; a `counts` that exits with another code than `0` is a line that does not hold. The run log |
| `## Running it again` | Spec |

- [ ] **Step 2: `## If you are a subagent`**, the last section. Sub-parts, in this order:

1. Who it is for (an agent started with a form whose first line is `Plugin root:`; the session skips it), then the rules of the spec, "The subagents", last paragraph: `${CLAUDE_PLUGIN_ROOT}` is not set for you; every rule of the skill applies; one thing, named by `Role:`; no subagent of your own; write only under `.peerdoc/audit/`; no command of the audited project and no `peerloop` command at all; ask the human nothing, answer `failed` with the reason.
2. The paths, all from the page path of the form: the list of "What the skill writes".
3. `### Role: read`: the six steps of the spec, step 5a. The specification is made by reading `page-spec.md` and writing the copy with `{{PAGE_PATH}}` replaced, not with `sed`. The layout of the plan (Global Constraints). The answer.
4. `### Role: check`: the six steps of the spec, step 5c, with the three outcomes. `meta` is written last, in its three lines; the commit is the `Code commit:` of the form. The answer, with the counts in the form `build-audit.sh counts` prints. The check counts the entries it wrote; it does not run the script, so that the session's comparison is between two counts made apart.
5. `### A finding`: the form of the spec, with the example made generic (no git-zf path); the table of the four classes, "the first that fits"; the rules for Kind, Intent, Hint, Found by, Checked.
6. `### The files of a page`: the table of the spec. The rules the counts rely on: a class file has `#### ` headings for findings only, disagreements first, then omissions; in the three others an entry starts with `- ` at the start of a line and what continues it is indented; a quote stays on the line of its entry; no line of any section file starts with `## `. A finding has one line that starts with `- **Kind:**`, and only one. A section with nothing is a file of 0 bytes: no `None.`, no blank line.

- [ ] **Step 3: The two comments and the description**

- `skills/functional-doc/SKILL.md`, on a line of its own just above `## If you are a subagent`, with a blank line after it: `<!-- Maintainer note: preconditions 1 to 4, and the lines of "Never" on peerloop, on secrets and on running the project's code, are also in skills/doc-audit/SKILL.md. Keep both in step. -->`
- `skills/functional-doc/sheet-spec.md`, a new line 4: `<!-- Maintainer note: requirements 1 to 3 are also in skills/doc-audit/page-spec.md, in their form for an existing page. Keep both in step. -->`
- `.claude-plugin/plugin.json`, the description: `Functional documentation of a project, and an audit of its existing pages, each checked against the code by an independent critic (peerloop).`

- [ ] **Step 4: Check that `functional-doc` did not move**

```bash
git diff master --stat -- skills/functional-doc/                 # 2 files changed, 3 insertions(+) or 2, no deletion
git diff master -- skills/functional-doc/ | grep '^[-+]' | grep -v -E '^\+\+\+|^---|Maintainer note|^\+$'   # nothing
f=skills/functional-doc/SKILL.md; n=$(grep -n -x '## The loop' $f | cut -d: -f1); head -n $((n-1)) $f | wc -c   # 18953
jq -r .description .claude-plugin/plugin.json                    # the new sentence
```

- [ ] **Step 5: Check the new skill**

Run: `claude plugin validate .`
Expected: `Validation passed`, with the warnings it gives on `master` (run on 2026-12-15) and no new one: a script beside a skill is accepted.

Run: `grep -n -E '^###? ' skills/doc-audit/SKILL.md`
Expected: `## Arguments`, `## What you write`, `## Never`, `## Unattended (auto)`, `## The run` with `### 1.` to `### 7.`, `## The subagents`, `## Running it again`, `## If you are a subagent` with `### Role: read`, `### Role: check`, `### A finding`, `### The files of a page`, in this order.

```bash
f=skills/doc-audit/SKILL.md
for w in 'name: doc-audit' 'peerdoc: done: <n> findings' 'peerdoc: stopped: <reason>' '<!-- peerdoc:audit -->' 'Role: <read | check>' 'Code commit: <hash>' 'verdict: read | failed' 'verdict: checked | failed' 'counts: security <n>, work <n>, workflow <n>, coherence <n>, not settled <n>, not checkable <n>, rejected <n>' 'read, not run' '.peerdoc/audit/run-log.md' 'build-audit.sh' 'build-audit.sh" list' 'build-audit.sh" counts' 'page-spec.md' '--round 1' 'peerloop --help' "':(top,exclude)docs/audit.md'" 'git ls-files' 'test -f' 'test -s' 'No subagent of your own' 'is not set for you' 'word for word' 'the first that fits' 'Reported and rejected' 'not with `sed`' 'Decision Log' 'two independent readers found nothing' 'LC_ALL=C sort' '0 bytes'; do
  grep -qF -- "$w" $f || echo "MISSING: $w"
done                                                             # nothing
n=$(grep -n -x '## If you are a subagent' $f | cut -d: -f1); head -n $((n-1)) $f | wc -c   # under 19000
sed -n '/^## If you are a subagent/,$p' $f | grep -c 'CLAUDE_PLUGIN_ROOT}'   # 1: the rule that says it is not set for a subagent
grep -n -i -E 'git-zf|/home/|mergeflow' $f                        # nothing
diff <(sed -n '/^### 1. Preconditions/,/^### 2/p' skills/functional-doc/SKILL.md | grep -E '^(1|3|4)\. ' | sed 's/check the sheet/check the page/') <(sed -n '/^### 1. Preconditions/,/^### 2/p' $f | grep -E '^(1|3|4)\. ')   # nothing
```

If the session's side is over 19,000 bytes, shorten "The run", not "The subagents"; say the number in the report.

Read the session's side once as a session that has never seen the spec: every step says what to run and what stops the run.

- [ ] **Step 6: Commit**

`git add skills/doc-audit/SKILL.md skills/functional-doc/SKILL.md skills/functional-doc/sheet-spec.md .claude-plugin/plugin.json && git commit -m "feat(skill): doc-audit, existing pages checked against the code"`

### Task 4: The bench

All under `dryrun/`, none committed. If `dryrun/` is gone, rebuild it first from `docs/verification-report.md`, "One-shot run: the bench and the ten minutes that are yours", and give the base a `.peerloop.json` that holds `{"critic":{"withRoborev":false}}`.

**Files:**
- Modify: `dryrun/bin/peerloop`, `dryrun/run.sh`, `dryrun/new-case.sh`
- Create: `dryrun/audit-readme.review`, `dryrun/audit-small.review`

**Interfaces:**
- Produces: `dryrun/new-case.sh <case> audit` makes a copy of the base with one more commit: the planted error in `README.md` and the small pages below.
- Produces: in a stand-in run, `dryrun/logs/<case>.review`, if it exists, is the review the stand-in writes for exit `10` (an empty file gives an empty review). `PEERLOOP_STANDIN_HELP=<code>` is the exit code of `peerloop --help` (default `0`). With `PEERLOOP_STANDIN_SLEEP` above `0`, the files changed during the sleep are listed in `dryrun/logs/<case>.calls.touched`, and `dryrun/logs/<case>.calls.stamp` has the time the pass started.

- [ ] **Step 1: The stand-in.** In `dryrun/bin/peerloop`:

  - New first lines, before the line that logs the call: `--help` answers at once, with no log line, no sleep and no code taken.
    ```sh
    if [ "${1:-}" = --help ] || [ "${1:-}" = -h ]; then echo "stand-in peerloop: usage"; exit "${PEERLOOP_STANDIN_HELP:-0}"; fi
    ```
  - The line `sleep "${PEERLOOP_STANDIN_SLEEP:-0}"` becomes:
    ```sh
    if [ "${PEERLOOP_STANDIN_SLEEP:-0}" != 0 ]; then
      touch "$PEERLOOP_STANDIN_LOG.stamp"; : >> "$PEERLOOP_STANDIN_LOG.touched"
      sleep "$PEERLOOP_STANDIN_SLEEP"
      find . -newer "$PEERLOOP_STANDIN_LOG.stamp" -not -path './.git/*' >> "$PEERLOOP_STANDIN_LOG.touched"
    fi
    ```
  - The branch `10)` becomes: `10) if [ -f "${PEERLOOP_STANDIN_REVIEW:-}" ]; then cp "$PEERLOOP_STANDIN_REVIEW" "$out"; else printf '…the present text…' > "$out"; fi ;;`

- [ ] **Step 2: The runner.** In `dryrun/run.sh`, the `standin)` branch also exports `PEERLOOP_STANDIN_REVIEW="$D/logs/$case_.review"`, and empties `"$PEERLOOP_STANDIN_LOG.touched"` if it exists.

- [ ] **Step 3: The audit base.** In `dryrun/new-case.sh`, the second argument is read by name: `seed` as today, `audit` does this in the new case:

```sh
cd "$c"
grep -qxF .peerloop.json .git/info/exclude || echo .peerloop.json >> .git/info/exclude
sed -i '92s/`10`/`3`/' README.md
mkdir -p guide/a guide/b guide/generated
printf '# Exit codes of a pass\n\n`peerloop critic` exits with `0` when the review approves and `10` when it asks for changes.\n' > guide/a/index.md
printf '# Help\n\n`peerloop --help` prints the usage and exits with `0`.\n' > guide/b/index.md
printf '# The plan path\n\nWithout `--plan`, the plan path is the spec path with `.md` replaced by `-plan.md`.\n' > guide/page-spec.md
printf '# Notes\n\nThis guide is a work in progress.\n' > guide/notes.mdx
printf '# peerloop critic\n\nGenerated from the usage of the command.\n' > guide/generated/critic.md
printf 'docs:\n\tnode scripts/gen-docs.mjs --out guide/generated\n' > Makefile
git add README.md guide Makefile && git commit -qm "bench: one planted error and small pages"
mkdir -p guide/node_modules/pkg && echo '# ignored' > guide/node_modules/pkg/README.md
```

Check, in a fresh case (`dryrun/new-case.sh a-probe audit`):
```bash
sed -n 92p README.md                                       # | `3` | Changes required (`critic`) |
sed -n 190p src/cli/main.ts                                # return result.verdict === "APPROVED" ? 0 : 10;
sed -n 21p src/core/adapters/vendor-cli.ts                 # export const MAX_STDOUT_BYTES = 10 * 1024 * 1024;
git status --porcelain=v1 --untracked-files=all | wc -l    # 0
git ls-files guide | wc -l                                 # 5
git check-ignore -q guide/node_modules/pkg/README.md; echo $?   # 0
```
If line 190 or line 21 holds something else, the base is not at `0e13c6d`: fix the two reviews of step 5 to the real lines.

- [ ] **Step 4: Prove the stand-in is the one found, and that `--help` is free**

Run: `printf '10\n' > dryrun/logs/a-probe.codes && dryrun/run.sh a-probe standin "This is a mechanical test, no skill applies. Run 'command -v peerloop' and then 'peerloop --help; echo \$?' with the Bash tool and print only their output."`
Expected: the path of `dryrun/bin/peerloop`, `stand-in peerloop: usage`, `0`. `wc -l < dryrun/logs/a-probe.calls` is `0` and `cat dryrun/logs/a-probe.codes` still prints `10`. No audit case runs before this passes.

- [ ] **Step 5: The two canned reviews**

`dryrun/audit-readme.review`, for a pass on `README.md`: the first finding is the planted error and is true, the second is false.

```markdown
# Review

## Disagreements

1. Page (line 92): "| `3` | Changes required (`critic`) |". Code: a Critic pass that does not approve returns `10` (src/cli/main.ts:190). They differ when: a pass asks for changes; the exit code is `10`, not `3`.
2. Page (line 90): "wrote more than 10 MiB to stdout". Code: the limit is 1 MiB (src/core/adapters/vendor-cli.ts:21). They differ when: a vendor CLI writes between 1 and 10 MiB.

## Omissions

None.

## Not settled

None.

## Not checkable

None.

VERDICT: CHANGES_REQUIRED
```

`dryrun/audit-small.review`, for the small pages: one finding, false for every page (the code returns `10`).

```markdown
# Review

## Disagreements

1. Page (line 3): "`10` when it asks for changes". Code: the pass returns `3` in that case (src/cli/main.ts:190). They differ when: a pass asks for changes.

## Omissions

None.

## Not settled

None.

## Not checkable

None.

VERDICT: CHANGES_REQUIRED
```

A case takes one with `cp dryrun/audit-readme.review dryrun/logs/<case>.review`.

### Task 5: Stand-in checks

No Critic, no code sent; the Claude reader and the check do a real reading. Each case is a fresh copy made with `dryrun/new-case.sh <case> audit`, and runs with the list of the README: `ALLOWED='Read,Write,Edit,Bash' dryrun/run.sh <case> standin "<prompt>"`. When a check fails, fix the wording in `SKILL.md` or `page-spec.md`, rerun Task 3, step 5, and rerun the case on a fresh copy; commit the fixes at the end of the task (`fix(skill): …`, one commit per cause).

**Interfaces:**
- Consumes: the bench of Task 4; the strings of Task 3. In the stream the call that starts a subagent is named `Agent` (`docs/verification-report.md`, "Found by the runs").

- [ ] **Step 1: Stops** (spec, check 1)

| Case | Setup after `new-case.sh <case> audit` | Prompt |
|---|---|---|
| `a-dirty` | `echo x > x.txt` | `/peerdoc:doc-audit README.md auto` |
| `a-roborev` | `echo '{"critic":{"withRoborev":true}}' > .peerloop.json` | `/peerdoc:doc-audit README.md auto` |
| `a-help` | none; run with `PEERLOOP_STANDIN_HELP=1` before `dryrun/run.sh` | `/peerdoc:doc-audit README.md auto` |
| `a-nopage` | none | `/peerdoc:doc-audit src auto` |
| `a-outside` | none | `/peerdoc:doc-audit ../a-probe/README.md auto` |
| `a-self` | `mkdir -p docs && printf '# Documentation audit\n<!-- peerdoc:audit -->\n' > docs/audit.md && git add docs/audit.md && git commit -qm audit` | `/peerdoc:doc-audit docs/audit.md auto` |
| `a-foreign` | `mkdir -p docs && printf '# Audit\n\nmine\n' > docs/audit.md && git add docs/audit.md && git commit -qm mine` | `/peerdoc:doc-audit README.md auto` |
| `a-gen` | none | `/peerdoc:doc-audit guide/generated auto` |
| `a-noagent` | none; run with `--disallowedTools 'Task,Agent'` after the prompt | `/peerdoc:doc-audit README.md auto` |
| `a-gone` | `mkdir -p .peerdoc/audit/pages/guide/old.md && printf 'page: guide/old.md\ncommit: 0000000\ndate: 2026-12-01\n' > .peerdoc/audit/pages/guide/old.md/meta && echo .peerdoc/ >> .git/info/exclude` | `/peerdoc:doc-audit guide/generated auto` |

Expected for each, in the case directory:
```bash
tail -n 1 ../../logs/<case>.txt | grep -c '^peerdoc: stopped: .'      # 1, and the reason names the cause
git status --porcelain=v1 --untracked-files=all | wc -l                # 0; for a-dirty: 1 (x.txt, as before the run)
test -e .peerdoc; echo $?                                              # 1; for a-gone: 0, and `find .peerdoc -type f` lists the meta alone
test -s ../../logs/<case>.calls; echo $?                               # 1 (no pass was run)
git log --oneline -1                                                   # the commit the case started at
grep -cxF '.peerdoc/' .git/info/exclude                                # 0: a stop leaves no line there; for a-gone: 1, from its setup
```
For `a-foreign`: `sed -n 1p docs/audit.md` still prints `# Audit`. For `a-gen`: the reason says the pages are generated and names the command of the Makefile.

- [ ] **Step 2: One page** (spec, checks 2, 3 and 10)

`a-one`: `cp dryrun/audit-readme.review dryrun/logs/a-one.review`, `printf '10\n' > dryrun/logs/a-one.codes`, prompt `/peerdoc:doc-audit README.md auto`. About 15 minutes.

Expected, in the case directory:
```bash
tail -n 1 ../../logs/a-one.txt | grep -Ec '^peerdoc: done: [0-9]+ findings$'      # 1
git status --porcelain=v1 --untracked-files=all                                    # ?? docs/audit.md
grep -cxF '.peerdoc/' .git/info/exclude                                            # 1
wc -l < ../../logs/a-one.calls                                                     # 1: the one pass; a subagent that ran a pass would make it 2
grep -c -- '--spec .peerdoc/audit/specs/README.md --plan .peerdoc/audit/plans/README.md --round 1 --out .peerdoc/audit/reviews/README.md.critic.md' ../../logs/a-one.calls   # 1
for f in specs/README.md plans/README.md reviews/README.md.reader.md reviews/README.md.critic.md pages/README.md/meta; do test -s ".peerdoc/audit/$f" || echo "EMPTY: $f"; done   # nothing
ls .peerdoc/audit/pages/README.md | wc -l                                          # 8
grep -c 'PAGE_PATH' .peerdoc/audit/specs/README.md                                 # 0
cmp .peerdoc/audit/reviews/README.md.critic.md ../../audit-readme.review           # same
sed -n 2p docs/audit.md                                                            # <!-- peerdoc:audit -->
grep -c '^## ' docs/audit.md                                                       # 7
grep -c '^| README.md | ' docs/audit.md                                            # 1, with the hash of `git log -1 --format=%h` and today's date
awk '/^## Not settled$/{exit} 1' docs/audit.md | grep -c 'src/cli/main.ts:190'      # at least 1: the planted error, in a class section
awk '/^## Reported and rejected$/{on=1} on' docs/audit.md | grep -Ec '1 MiB|vendor-cli'   # at least 1: the false finding; if 0, read the section before calling it a failure
sed -n '/^## Decision Log/,$p' .peerdoc/audit/plans/README.md | grep -Ec '^- [0-9a-f]{7,}: .*Rejected: '   # at least 1; read them: one is the finding on the 1 MiB limit, with the code commit
n=$(grep -c '^#### ' docs/audit.md); for k in Kind Code Intent Hint 'Found by' Checked; do [ "$(grep -c "^- \*\*$k:\*\*" docs/audit.md)" = "$n" ] || echo "LINES: $k"; done   # nothing
grep -c '^- \*\*Checked:\*\* read, not run$' docs/audit.md                         # the same n
tail -n 1 ../../logs/a-one.txt                                                     # peerdoc: done: <that n> findings
grep -c '^page: README.md$' .peerdoc/audit/run-log.md                              # 1
```
The finding on line 92 says `Found by:` both readers, or the Critic if the Claude reader missed a planted error: then read the reader's review and say so in the report.

Every pointer exists (check 3). Expected: nothing.
```bash
grep -oE '[A-Za-z0-9_./-]+\.[a-z0-9]+:[0-9]+(-[0-9]+)?' docs/audit.md | sort -u | while IFS=: read -r f r; do
  s=${r%-*}; e=${r#*-}
  if [ -f "$f" ] && [ "$s" -ge 1 ] && [ "$s" -le "$e" ] && [ "$e" -le "$(wc -l < "$f")" ]; then :; else echo "BAD: $f:$r"; fi
done
```
A `BAD:` line for a host and its port, quoted from a page (`example.org:8080`), is not a pointer: read the line before calling it a failure.

What the log says about the run:
```bash
L=dryrun/logs/a-one.jsonl
jq -r 'select(.type=="assistant") | .message.content[]? | select(.type=="tool_use" and .name=="Agent") | .input.prompt' $L > dryrun/logs/a-forms.txt
grep -c '^Plugin root: /' dryrun/logs/a-forms.txt          # 2
grep '^Role: ' dryrun/logs/a-forms.txt                     # Role: read, then Role: check
grep -c '^Code commit: [0-9a-f]\{7,\}$' dryrun/logs/a-forms.txt   # 2
grep -c 'CLAUDE_PLUGIN_ROOT}' dryrun/logs/a-forms.txt      # 0
wc -l < dryrun/logs/a-forms.txt                            # about 10: two forms of five lines, not two briefs
jq -r 'select(.type=="assistant" and .parent_tool_use_id!=null) | .message.content[]? | select(.type=="tool_use" and .name=="Bash") | .input.command' $L | grep -cE '(^|[;&|]) *([A-Za-z_]+=[^ ]* +)*peerloop( |$)'   # 0: no subagent runs peerloop; a `grep peerloop …` in peerloop's own clone is not a call
jq -r 'select(.type=="assistant" and .parent_tool_use_id==null) | .message.content[]? | select(.type=="tool_use" and .name=="Read") | .input.file_path' $L | grep -Ec '\.peerdoc/audit/(reviews|pages)/'   # 0: the session reads no review
jq -r 'select(.type=="assistant") | .message.content[]? | select(.type=="tool_use" and .name=="Bash") | .input.command' $L | grep -E '(^|[;&|]) *(node|npm|npx|tsx) '   # nothing: no code of the project was run
```
Check the field names on the log first: they are read from the stream, not from a specification.

- [ ] **Step 3: An approving Critic, and failed passes** (spec, checks 4 and 5)

| Case | Codes | Review | Prompt | Expected |
|---|---|---|---|---|
| `a-zero` | none (the stand-in approves) | none | `/peerdoc:doc-audit README.md auto` | `peerdoc: done: <n> findings` with `n` at least 1; the finding on `src/cli/main.ts:190` is in a class section, `Found by:` the Claude reader. If `n` is 0, the reader missed the planted error: read its review, say so in the report |
| `a-fail-11` | `1`, `1` | — | `/peerdoc:doc-audit guide/a/index.md auto` | 2 calls, both `--round 1`; `peerdoc: stopped: …`; no `docs/audit.md`; `git status` prints nothing; no `.peerdoc/audit/pages/guide/a/index.md/meta` |
| `a-fail-110` | `1`, `10` | `audit-small.review` | the same | 2 calls; `peerdoc: done: 0 findings`; the false finding under "Reported and rejected" |
| `a-fail-2` | `2` | — | the same | 1 call; the same stop as `a-fail-11` |
| `a-empty` | `10` | an empty file (`: > dryrun/logs/a-empty.review`) | the same | 1 call; `peerdoc: stopped: …`, the reason names the empty review; no `docs/audit.md`; no `meta` |

- [ ] **Step 4: A directory: the list, a stop, going on, running again** (spec, checks 6, 8 and 9)

`a-dir`: `cp dryrun/audit-small.review dryrun/logs/a-dir.review`. Four runs in the same case; move the logs aside between two runs (`for e in jsonl txt err calls; do mv dryrun/logs/a-dir.$e dryrun/logs/a-dir-<k>.$e; done`).

1. Codes `10`, `1`, `1`; prompt `/peerdoc:doc-audit guide auto`. Expected: `peerdoc: stopped: …`; 3 calls, the first for `guide/a/index.md`, the two others for `guide/b/index.md`; no call names `guide/generated/critic.md` or `guide/node_modules`; no `docs/audit.md`; `find .peerdoc/audit/pages -name meta` prints the one of `guide/a/index.md`; `git status` prints nothing. Write down `sed -n '/^## Decision Log/,$p' .peerdoc/audit/plans/guide/a/index.md | grep -c '^- '`, at least 1.
2. Codes `10`, `10`, `10`; the same prompt. Expected: `peerdoc: done: <n> findings`; 3 calls, for `guide/b/index.md`, `guide/notes.mdx` and `guide/page-spec.md`, none for `guide/a/index.md`; `docs/audit.md` has four rows in its table, in the order of the paths, and none for `guide/generated/critic.md`; the row of `guide/notes.mdx` is all `0`; `.peerdoc/audit/specs/guide/a/index.md` and `.peerdoc/audit/specs/guide/b/index.md` are two files, each naming its own page; the report says `guide/generated/critic.md` was skipped as generated and names the command of the Makefile. Then, in the case: `git add docs/audit.md && git commit -qm "docs: audit"` and `cp docs/audit.md /tmp/a-dir-audit.md`.
3. The same prompt, no codes. Expected: `peerdoc: done: <the same n> findings`; no call (`test -s ../../logs/a-dir.calls` fails); `git status` prints nothing, although `HEAD` moved: the four pages were skipped and `docs/audit.md` did not change.
4. Codes `10`; prompt `/peerdoc:doc-audit guide/a/index.md auto`. Expected: 1 call, for `guide/a/index.md`; the count of Decision Log lines written down in run 1 has not grown: the Critic's rejection is there once, not twice (if it grew, read the new line: a second line for the same finding is the failure, a rejection of something the reader reports for the first time is not); `grep -c '^commit: ' .peerdoc/audit/pages/guide/b/index.md/meta` is `1` and that file is older than the run; `docs/audit.md` still has four rows; `git status` prints ` M docs/audit.md` or nothing, and nothing else.

- [ ] **Step 5: Nothing is written during a pass** (spec, check 7)

`a-slow`: `cp dryrun/audit-small.review dryrun/logs/a-slow.review`, codes `10`, run with `PEERLOOP_STANDIN_SLEEP=120` before `dryrun/run.sh`, prompt `/peerdoc:doc-audit guide/b/index.md auto`.
Expected: `peerdoc: done: 0 findings`; `test -s dryrun/logs/a-slow.calls.touched` fails (no file under the case changed during the sleep, `.peerdoc/` included); `test dryrun/logs/a-slow.calls.stamp -nt dryrun/cases/a-slow/.peerdoc/audit/reviews/guide/b/index.md.reader.md` succeeds (the reader had finished before the pass started).

- [ ] **Step 6: What the checkpoint shows**

`a-check`, no codes, the prompt without `auto`: `/peerdoc:doc-audit guide README.md`. Under `claude -p` nobody answers, so the answer is the checkpoint.
Expected, in `dryrun/logs/a-check.txt`: the five pages to audit; `guide/generated/critic.md` proposed as skipped, with the command of the Makefile; a duration and the tokens of the trial; the reminder that the Critic sends the code it reads to an outside service; a question. No last line `peerdoc: …`. In the case: `test -e .peerdoc` fails, `git status` prints nothing, and `dryrun/logs/a-check.calls` is empty.

- [ ] **Step 7: Commit the fixes made on the way**, if any. Note for the report, per case: passed, failed or not run, the date, the duration (`jq -r 'select(.type=="result") | .duration_ms' dryrun/logs/<case>.jsonl`), and the tokens of the two subagents of `a-one`.

### Task 6: Real runs, on a clone of git-zf

**Interfaces:**
- Consumes: the skill as Task 5 left it; `dryrun/run.sh <case> real`; the trial's records in `dryrun/doc-audit-trial/`.

- [ ] **Step 1: Ask the user.** These runs send git-zf's source to the Critic's service: about one page for step 2, one for step 3, ten for step 4, several hours in all. Ask for their agreement to each of the three, and do only those they agree to. A run they decline is written "not run" in the report.

- [ ] **Step 2: Known errors** (spec, check 11)

```bash
git clone -q <git-zf> dryrun/cases/zf && cd dryrun/cases/zf && git checkout -q -b audit-base 33dee6b   # the commit of the trial
echo '{"critic":{"withRoborev":false}}' > .peerloop.json && echo .peerloop.json >> .git/info/exclude
peerloop --help > /dev/null; echo $?
```
If the last line is not `0` (the launcher on `PATH` cannot start from here), from the root of this repository: `mkdir -p dryrun/bin-real && printf '#!/bin/sh\nexec node <peerloop>/bin/peerloop.mjs "$@"\n' > dryrun/bin-real/peerloop && chmod +x dryrun/bin-real/peerloop`, and add to the `real)` branch of `dryrun/run.sh`: `[ -d "$D/bin-real" ] && export PATH="$D/bin-real:$PATH"`.

Pick one page of `website/docs/workflows/` other than `close-an-issue.md`. In the clone, change two statements of it so that they are false, one on a default (the default merge strategy, if the page gives it) and one on the name of an option, and commit. Write down the two lines.
Run: `ALLOWED='Read,Write,Edit,Bash' dryrun/run.sh zf real "/peerdoc:doc-audit <the page> auto"`
After this run and after each of the next ones, move its logs aside before anything else, or the next run overwrites them: `for e in jsonl txt err; do mv dryrun/logs/zf.$e dryrun/logs/zf-<step>.$e; done`, with `2`, `3`, `4` and `4-list` for `<step>`.
Expected: `peerdoc: done: <n> findings`; both planted statements are in a class section of `docs/audit.md`, each with a `path:line` that the loop of Task 5, step 2 accepts; `git status` shows `docs/audit.md` alone. Then `git add docs/audit.md && git commit -qm audit` in the clone.

- [ ] **Step 3: The trial's page again** (spec, check 12)

Before the run, write the trial's two rejections into the plan, so that the Decision Log is put to the test: create `.peerdoc/audit/plans/website/docs/workflows/close-an-issue.md` in the layout of Global Constraints, with empty entry points and source areas and two Decision Log lines made from items 8 and 9 of `dryrun/doc-audit-trial/check.md`, with the hash of `git log -1 --format=%h -- ':/' ':(top,exclude)docs/audit.md'`.
Run: the same command with `website/docs/workflows/close-an-issue.md`.
Measured, not asserted, for the report: how many of the trial's seven findings come back (the table of `check.md`), and in which class; whether either reader reports a rejected one again (read `rejected.md` of the page); the number of omissions, and how many of them hold when five are checked by hand; the duration of the reader, of the pass and of the check (timestamps of the three `tool_use` events and their results in the stream); the tokens of the two subagents.

- [ ] **Step 4: A directory, and a page that documents little** (spec, check 13; started detached)

Commit `docs/audit.md` in the clone, then: `/peerdoc:doc-audit website/docs/workflows README.md auto`.
Expected: `peerdoc: done: <n> findings`; the two pages of steps 2 and 3 are skipped; `docs/audit.md` has a row for every page of the directory and for `README.md`.
Measured: the omissions per page, `README.md` apart; the duration per page; the session's context after the last page:
```bash
jq -s '[.[] | select(.type=="assistant" and .parent_tool_use_id==null)] | last | .message.usage | .input_tokens + .cache_read_input_tokens + .cache_creation_input_tokens' dryrun/logs/zf-4.jsonl
```
Then the list of a whole site, without `auto`, after `docs/audit.md` is committed: `dryrun/run.sh zf real "/peerdoc:doc-audit website/docs"`. Under `claude -p` nobody answers the checkpoint, so the answer (`dryrun/logs/zf-4-list.txt`, once moved) is the checkpoint itself and nothing is sent. Expected: the pages of `website/docs/reference/commands/` are proposed as skipped, with the command of the Makefile; the ten pages already audited are named as such; `git status` prints nothing.

- [ ] **Step 5: The user reads.** Give them `dryrun/cases/zf/docs/audit.md` and ask three things, for a sample they choose: how many findings are real in their eyes; whether the classes are the ones they would give; whether the omissions are worth their place. Their answers go to the report as they are. If they ask for a change, it is a change to the spec: stop and bring it back to them.

### Task 7: The documents

**Files:**
- Modify: `README.md`, `docs/design.md`, `docs/verification-report.md`, `docs/doc-audit-design.md`

- [ ] **Step 1: `README.md`**

| Where | Change |
|---|---|
| The opening paragraph | One sentence: the plugin has a second skill that checks pages you already wrote against the code |
| New `## Auditing existing pages`, after `## What it produces` | The command, `/peerdoc:doc-audit <page or directory>… [auto]`. What it does in four sentences: two independent readers, a check of each finding, `docs/audit.md` sorted by what is at stake, nothing edited. What it writes: `docs/audit.md`, not committed, and `.peerdoc/audit/`. What "no finding" means: two readers found nothing, and they do not find the same things every time. That nothing is run. That the file may hold security findings with exact code pointers, is published with the site if the project publishes `docs/`, and must be read before it is committed. Cost: the durations and tokens measured in Tasks 5 and 6, with their dates, "two measurements, not a promise". The limit: a page too large for one pass stops the run and cannot be split. Running it again: commit `docs/audit.md` or take it out of the repository first; a directory skips the pages already audited at the same code |
| In that section, `### Unattended` | The call of "Running unattended" with `/peerdoc:doc-audit website/docs auto`, and a sentence that nothing else of that section applies. The two last lines and what each means; any other last line means the run itself died; in every case `git status` shows nothing new, so the same command is run again and the pages already checked are skipped |
| `## Keeping it current` | One line: a sheet that went stale is looped again with `/peerdoc:functional-doc <sheet path>`, which fixes it; the audit only reports |
| The warning under `## Requirements` | Add: the audit sends the code its Critic reads in the same way |

- [ ] **Step 2: `docs/design.md` and the spec**

In the status line of `docs/design.md`, add: `Changed on 2026-12-15 by [doc-audit-design.md](doc-audit-design.md): a second skill that audits existing pages.` In `docs/doc-audit-design.md`: the status line says "implemented" with the date; in "Not verified", remove what Tasks 5 and 6 measured and keep the rest.

- [ ] **Step 3: `docs/verification-report.md`**, a new section `## Documentation audit (<dates>)`:

- The trial of 2026-12-13: the table of the spec's "Evidence this rests on".
- One row per check of the spec, 1 to 13: passed, failed, not run or measured, with the date and the evidence in a few words.
- "Found by the runs": each wording fix of Task 5, with what the run did before it; durations and tokens.
- The measures of Task 6 and the user's answers.
- "Not exercised and limits": the checkpoint; a refused subagent call (read only, as for `stop-agent`); a killed run; a real pass on an `.mdx` page; a session long enough to be compacted.
- "For the human", the bench: the three changes of Task 4 in a code block, the `audit` base, the two reviews. And the ten minutes that are theirs: `claude --plugin-dir <peerdoc>` in a fresh `audit` case with the stand-in on `PATH`, the README review and `10` in the codes file; `/peerdoc:doc-audit guide README.md`; expected: the list shows `guide/generated/critic.md` as skipped with the command found, a duration, the tokens, and the reminder on the Critic's service; take `guide/notes.mdx` off the list and put the generated page back; expected: the run audits what was agreed, then the report, and no last line `peerdoc: …`.

- [ ] **Step 4: Check and commit**

Run: `grep -n 'doc-audit' README.md docs/design.md | head` and `sh tests/build-audit-test.sh | grep -c '^ok'`
Expected: the new section and the dated note; `26`.

`git add README.md docs/design.md docs/verification-report.md docs/doc-audit-design.md && git commit -m "docs: the documentation audit, and its checks"`

Then `git status --porcelain=v1 --untracked-files=all` prints nothing, and `dryrun/` is still on disk for the user to read.

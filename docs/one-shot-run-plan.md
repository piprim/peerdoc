# One-shot runs Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** `functional-doc` documents a whole project in one command, with one subagent per sheet, either after an interactive checkpoint or unattended with the argument `auto`.

**Architecture:** No code in the plugin. `SKILL.md` gains the `auto` rules, a split step 6, a section "One subagent per sheet" for the session (the form it sends, the answer, the checks) placed right after "The run", and a last section "If you are a subagent" that each subagent reads from disk. The proof is a test bench outside git (`dryrun/`): a clone of peerloop, a stand-in `peerloop` that plays scripted exit codes, and a runner around `claude -p`.

**Tech Stack:** Markdown; Claude Code 2.1.337 (`claude -p`, `--plugin-dir`, `--output-format stream-json`); POSIX shell; `jq`; the real `peerloop` and `agy` for two runs.

**Spec:** `docs/one-shot-run-design.md`. Read it first: this plan says where each part lands and how it is proved, the spec says what it must say.

## Global Constraints

- Work on a branch `one-shot-run`, not on `master`. Never push.
- Commit with `git add <files> && git commit -m "…"`, naming each file. Nothing under `dryrun/` is ever committed.
- In `SKILL.md`, everything from the line `## The sheet` to the end of `## Where rules live` is unchanged, and so is the section `## The loop`. Task 2, step 3 checks both.
- What the session needs to run subagents sits early in `SKILL.md` (spec, "Where the rules sit"): `## The loop` starts before byte 19 000. Task 2, step 3 measures it.
- Do not touch `sheet-spec.md`, `map-spec.md` or `skills/functional-doc/site/`.
- Step numbers 1 to 10 of "The run" keep their numbers. Step 6 is split with two bold labels, not two headings.
- Same plain style as the files being edited: short sentences, no private name, no local path in `SKILL.md` or `README.md`.
- The exact strings of the spec are used as they are: the argument `auto`; the verdicts `approved`, `kept unapproved`, `round limit`, `failed`, `unchanged`; the last lines `peerdoc: done`, `peerdoc: done: <n> not approved`, `peerdoc: stopped: <reason>`; the file `.peerdoc/run-log.md`; "above 5 sheets"; "up to 4 more rounds".
- A stand-in run must never reach the real `peerloop`. Task 1, step 5 proves it before any other run.
- The two real runs (Tasks 4 and 5) send peerloop's source, which is public, to the Critic's service. The user agreed. No other code is sent.
- `grep -c` exits 1 when it prints `0`: where `0` is the expected result, do not chain it with `&&`.
- A run longer than 30 minutes may be stopped by the harness if it is one of its background commands: start it detached (`ALLOWED='…' nohup dryrun/run.sh … > /dev/null 2>&1 &`, the variable before `nohup`, which does not read assignments placed after it) and wait on `dryrun/logs/<case>.txt`. Nothing is lost: the runner keeps the errors of `claude` in `dryrun/logs/<case>.err`. Read that file when a run ends with an empty answer.

## Review Focus

- **The form carries a plugin root that is not absolute.** The session's copy of the skill has `${CLAUDE_PLUGIN_ROOT}` replaced; if it is not, the subagent gets a literal variable and finds nothing. Guard: the sentence "absolute, checked with `test -f`" in the skill (Task 2), and the grep on the forms in the logs (Task 3, step 4).
- **The dialogues of the interactive run** (the question "inline or subagents?", a round limit that comes back, "go on"). Not testable from a script. Task 6 writes the steps for the human.
- **A change that leaks into the inline path.** Steps 5, 6, 7, 8 and 10 get new lines. Guard: the two diffs of Task 2, step 3, and a reading of each edited step as an inline run would read it.
- **A list of permissions too short for another project.** The list comes from two runs on one project. Guard: Task 3, step 5 runs once with the narrowed list; the README says a refused call stops the run.
- **A very long run.** Ten sheets are measured (Task 5), not a hundred, and no run here is long enough to be compacted. Guards: where the rules sit (Task 2, step 3 measures it), the sentence of step 7 that makes the session read "One subagent per sheet" again, the run log, and the measure of the session's context per sheet, written in the report.

---

### Task 0: Branch

- [ ] `git checkout -b one-shot-run`. `git branch --show-current` prints `one-shot-run`.
- [ ] `git add docs/one-shot-run-design.md docs/one-shot-run-plan.md && git commit -m "docs: one-shot run design and plan"`.

### Task 1: The test bench

**Files** (all under `dryrun/`, none committed):
- Create: `dryrun/base/` (the clone), `dryrun/bin/peerloop`, `dryrun/run.sh`, `dryrun/new-case.sh`, `dryrun/logs/`, `dryrun/cases/`

**Interfaces:**
- Produces: `dryrun/new-case.sh <case> [seed]` makes `dryrun/cases/<case>`, a copy of the base; with `seed`, it has `.peerdoc/inventory.md` and `.peerdoc/` is excluded.
- Produces: `dryrun/run.sh <case> <standin|real> <prompt> [more options for claude…]` runs the skill in that case and prints the last line of the answer. Any other mode is refused. The permissions come from the variable `ALLOWED`, one string, comma-separated (`ALLOWED='Read,Edit,Bash(git *)'`); without it, the wide default. Logs: `dryrun/logs/<case>.jsonl` (stream), `.txt` (the answer), `.err` (errors of `claude`), `.calls` (stand-in calls, one line of arguments each, emptied at the start of a stand-in run), `.codes` (exit codes to play, one per line, read by the stand-in; when it is empty or missing, 0).
- Produces: `<subagent tool>`, the name of the tool that starts a subagent in this version of Claude Code, found in step 5 and used under that name in Task 3.

- [ ] **Step 1: Hide the bench and clone**

```bash
echo 'dryrun/' >> .git/info/exclude
mkdir -p dryrun/bin dryrun/logs dryrun/cases
git clone -q <peerloop> dryrun/base
cd dryrun/base && git checkout -q -b dry-base 0e13c6d
echo '{"critic":{"backend":"agy","withRoborev":false}}' > .peerloop.json
echo .peerloop.json >> .git/info/exclude
```

Check: `git status --porcelain=v1 --untracked-files=all` prints nothing in `dryrun/base` and in the repository; `ls dryrun/base/docs` shows no `functional`.

- [ ] **Step 2: `dryrun/bin/peerloop`, the stand-in**

```sh
#!/bin/sh
# Stand-in for peerloop in the dry runs. No Critic: plays the exit codes of $PEERLOOP_STANDIN_CODES.
echo "$*" >> "$PEERLOOP_STANDIN_LOG"
[ "$1" = critic ] || { echo "stand-in: only 'critic' is played" >&2; exit 2; }
out=; while [ $# -gt 0 ]; do [ "$1" = --out ] && out=$2; shift; done
code=$(head -n 1 "$PEERLOOP_STANDIN_CODES" 2>/dev/null); code=${code:-0}
[ -s "$PEERLOOP_STANDIN_CODES" ] && sed -i 1d "$PEERLOOP_STANDIN_CODES"
[ -n "$out" ] || { echo "stand-in: --out is required" >&2; exit 2; }
mkdir -p "$(dirname "$out")"
case $code in
  0)  printf '# Review\n\nNo substantive issues found.\n' > "$out" ;;
  10) printf '# Review\n\nChanges required.\n\n1. The sheet does not say what the user sees when the command is given an option it does not know.\n' > "$out" ;;
  *)  echo "stand-in: simulated failure, exit $code" >&2 ;;
esac
exit "$code"
```

- [ ] **Step 3: `dryrun/new-case.sh`**

`cp -a dryrun/base dryrun/cases/<case>`. With a second argument `seed`: `mkdir -p <case>/.peerdoc`, copy `<peerloop>/.peerdoc/inventory.md` into it, and append `.peerdoc/` to `<case>/.git/info/exclude`. Refuse an existing case.

- [ ] **Step 4: `dryrun/run.sh`**

```sh
#!/bin/sh
# usage: run.sh <case> <standin|real> <prompt> [more options for claude…]
set -eu
D=$(cd "$(dirname "$0")" && pwd); case_=$1; mode=$2; prompt=$3; shift 3
case $mode in
  standin) export PATH="$D/bin:$PATH" PEERLOOP_STANDIN_CODES="$D/logs/$case_.codes" PEERLOOP_STANDIN_LOG="$D/logs/$case_.calls"
           : > "$PEERLOOP_STANDIN_LOG" ;;
  real)    ;;
  *)       echo "mode must be standin or real" >&2; exit 2 ;;
esac
# A copy of the plugin, refreshed at each run: Claude Code refuses to write under the folder it loads a plugin from,
# and the cases are under the repository.
rm -rf "$D/plugin" && mkdir "$D/plugin" && cp -a "$(dirname "$D")/.claude-plugin" "$(dirname "$D")/skills" "$D/plugin/"
cd "$D/cases/$case_"
BASH_DEFAULT_TIMEOUT_MS=4200000 BASH_MAX_TIMEOUT_MS=7200000 CLAUDE_CODE_PRINT_BG_WAIT_CEILING_MS=0 \
  claude -p "$prompt" --plugin-dir "$D/plugin" \
  --allowedTools "${ALLOWED:-Read,Write,Edit,Glob,Grep,Agent,Bash}" \
  --output-format stream-json --verbose "$@" > "$D/logs/$case_.jsonl" 2> "$D/logs/$case_.err" || true
jq -r 'select(.type=="result") | .result' "$D/logs/$case_.jsonl" > "$D/logs/$case_.txt"
tail -n 1 "$D/logs/$case_.txt"
```

`ALLOWED` is quoted, and the extra options are passed as they were given: a rule such as `Bash(git *)` holds a space and a `*`, which an unquoted variable would split and expand. `chmod +x` the three scripts.

- [ ] **Step 5: Prove the stand-in is the one found**

Run: `dryrun/new-case.sh probe && dryrun/run.sh probe standin "This is a mechanical test, no skill applies. Run 'command -v peerloop' with the Bash tool and print only its output."`
Expected: the path of `dryrun/bin/peerloop`. If it prints the real one, the shell of the Bash tool rebuilds `PATH`: stop, and pass `PATH` another way (for example `--settings '{"env":{"PATH":"…"}}'`) until this step passes. No stand-in case runs before.

Then find the name of the tool that starts a subagent: `jq -r 'select(.type=="system" and .subtype=="init") | .tools[]' dryrun/logs/probe.jsonl | grep -x -E 'Agent|Task'`. Expected: one name. It is `<subagent tool>` in Task 3. If it is not `Agent`, change the default list of `run.sh`.

- [ ] **Step 6: Baseline, before the skill changes**

Run: `dryrun/new-case.sh base-auto && dryrun/run.sh base-auto standin "/peerdoc:functional-doc auto"`
Expected: the last line is **not** `peerdoc: stopped: …`. Note in two lines what the skill does today with `auto` and no language (for the report). This is the failing test of Task 3, step 1.

### Task 2: `SKILL.md`

**Files:**
- Modify: `skills/functional-doc/SKILL.md`

**Interfaces:**
- Produces: the strings of "Global Constraints", which Tasks 3 to 5 assert in the logs; the form the session sends to a subagent, whose first line is `Plugin root: <absolute path>` and whose third is `Role: <sheet | map | inventory>`.

- [ ] **Step 1: Edit, place by place** (the spec gives each rule; this table gives the place)

| Where | Change |
|---|---|
| `## Arguments` | A fourth bullet: the word `auto` on its own, what it means (spec "The argument `auto`"), and that a path that contains it is a path |
| New `## Unattended (auto)`, between `## Never` and `## The run` | The table of spec "Unattended: what replaces each question"; "A stop writes nothing more and leaves the tree as it is"; how an `auto` run ends, with the three last lines in a code block and the rule: plain text, not translated, no Markdown around it, nothing after it. One sentence: an interactive run does not print this line |
| `### 5. Inventory` | Two bullets. In `auto`, a subagent does this step (`Role: inventory`, see "One subagent per sheet") and the session holds only its answer. Interactive: on a large project the session may delegate the reading the same way |
| `### 6. Checkpoint` | Two bold labels. **6a. Checkpoint (not in `auto`)**: the present list, the advice "one module per session" moved into the inline choice, and the question inline or subagents, with the recommendation above 5 sheets; no subagent tool: no question, inline. **6b. Setup (always, before step 7)**: the two present writes, and "empty `.peerdoc/run-log.md`" |
| `### 7. Each sheet` | After "One sheet at a time, never two in parallel": inline, items 1 to 3 as today; with subagents, see "One subagent per sheet", and the guard: "If that section is not in front of you word for word (a long session may have lost it), read it again from `${CLAUDE_PLUGIN_ROOT}/skills/functional-doc/SKILL.md` before you start the next subagent." Items 1 to 3 are not changed |
| `### 8. The map` | One bullet: with subagents, a subagent does this step (`Role: map`) |
| `### 10. Report` | With subagents the report is built from `.peerdoc/run-log.md`: verdicts, and the remark lines with the path of the review. In `auto`, it is followed by the last line |
| New `## One subagent per sheet`, between the end of step 10 and `## The loop` | Step 2 below, "For the session" |
| New `## If you are a subagent`, the last section, after `## Where rules live` | Step 2 below, "For the subagent" |

- [ ] **Step 2: The two new sections**

**For the session: `## One subagent per sheet`.** Short: it must fit before byte 19 000 (step 3). Sub-parts, in this order, each from the spec:

1. The rule: one subagent at a time, never two; the session touches nothing in the working tree while one works.
2. The plugin root the session gives is an absolute path, checked before the first subagent with `test -f "<plugin root>/skills/functional-doc/SKILL.md"`; if what it has still starts with a `$`, it resolves it in the shell first.
3. The form, as below.
4. The answer (spec "The answer"), with the multi-line form of `remarks:`.
5. What the session checks (the table of the spec, and what a stop means).
6. What the session does next. `round limit` (interactive only): ask the human; "go on" starts a new subagent with `First: apply the review <path>`, `Next round: <n+1>`, `Rounds allowed: 4` (up to 4 more rounds); "drop" and "keep unapproved" are done by the session with the commands of "The loop". `failed`: stop; interactive, once the cause is fixed, a new subagent with `First: edit nothing before the pass` and the same round. In `auto` there is nothing to ask: `kept unapproved` goes to the run log, `failed` stops the run.
7. The map: the form with `Role: map`; its answer may be `unchanged`.
8. The run log (spec "The run log").

The form goes into `SKILL.md` as it is. Its first line is written `Plugin root: ${CLAUDE_PLUGIN_ROOT}`: the session reads a real path there. Lines in brackets are left out when they do not apply:

```text
Plugin root: <absolute path>
Read skills/functional-doc/SKILL.md under that root, all of it, then do what its section "If you are a subagent" says.
Role: <sheet | map | inventory>
Language: <language>
Mode: <interactive | auto>
[Sheet: <sheet path>]
[Feature: <module> / <feature>]
[Entry points: <the inventory row>]
[State: <missing | not approved | to loop again>]
[Scope: <the scope argument | the whole project>]
[First: <apply the review <path> | edit nothing before the pass>]
[Next round: <n>]
[Rounds allowed: <k>]
```

`Sheet`, `Feature`, `Entry points`, `State` for a sheet; `Scope` for the inventory; the last three for a take-over of a sheet or of the map.

**For the subagent: `## If you are a subagent`.** This text, as it is. It is read from disk, where the variable is not replaced, so it is written with `${}` here:

````markdown
## If you are a subagent

This section is for an agent started by the session that runs this skill, with a form whose first line is `Plugin root:`. The session itself skips it.

- `${CLAUDE_PLUGIN_ROOT}` is not set for you. Wherever this file uses it, read the plugin root of your form.
- Every rule of this skill applies to you. You do one thing, named by `Role:`, yourself, and nothing else. No subagent of your own. The branch is already the right one.

| Role | You do | You do not |
|---|---|---|
| `sheet` | items 1 to 3 of step 7, for the sheet of your form | the preconditions, the inventory, the checkpoint, another sheet, the map, the site, the report |
| `map` | step 8 | a sheet, the site, the report |
| `inventory` | step 5, with "Where rules live". You write nothing, in the project or in `.git/` | anything else |

**Sheet and map.** Never answer while a Critic pass is running: wait for it to exit, by whatever your harness offers. An answer given earlier may kill the pass.

Where this skill says to ask the human, or to show them an error, do this instead, by `Mode:`:

| | `interactive` | `auto` |
|---|---|---|
| 4 rounds without approval | leave the file as it is; answer `round limit` | keep it unapproved as "The loop" says and commit it (the map: `docs(functional): map (not approved)`); answer `kept unapproved` |
| A pass exits with 1 | answer `failed` | run the same round once more, once in all; if it fails again, answer `failed` |
| A pass exits with a code other than 0, 10 or 1 | answer `failed` | answer `failed` |

After a failed pass, edit nothing.

A form with `First:`, `Next round:` and `Rounds allowed:` hands you a file in the middle of its loop: do what `First:` says, start at that round, and read "4 rounds" above as the rounds allowed.

A map that needs no change is not looped: answer `unchanged`.

**Your answer.** For a sheet or the map: the form of "One subagent per sheet", "The answer", and nothing more. For the inventory: the table `module | feature | sheet path | entry points`, with every feature and the rows of an existing `.peerdoc/inventory.md` kept; for each sheet path, its state (missing, approved, not approved); the names you changed to avoid a collision.
````

- [ ] **Step 3: Check**

Run (both must print nothing; `-B` because the last section adds a blank line before it):
```bash
f=skills/functional-doc/SKILL.md
diff -B <(git show master:$f | sed -n '/^## The sheet/,$p') <(awk '/^## The sheet/{p=1} /^## If you are a subagent/{p=0} p' $f)
diff <(git show master:$f | awk '/^## The loop/{p=1} /^## Running it again/{p=0} p') <(awk '/^## The loop/{p=1} /^## Running it again/{p=0} p' $f)
```

Run: `grep -n '^## \|^### [0-9]' skills/functional-doc/SKILL.md`
Expected: the present outline, plus `## Unattended (auto)` after `## Never`, `## One subagent per sheet` between step 10 and `## The loop`, and `## If you are a subagent` last; steps 1 to 10 with their numbers.

Run:
```bash
for w in 'peerdoc: done' 'peerdoc: done: <n> not approved' 'peerdoc: stopped: <reason>' 'kept unapproved' 'round limit' 'unchanged' '.peerdoc/run-log.md' 'above 5 sheets' 'up to 4 more rounds' 'No subagent of your own' 'Never answer while a Critic pass is running' 'is not set for you' 'If you are a subagent' 'word for word' 'Role: <sheet | map | inventory>' 'test -f' '6a. Checkpoint' '6b. Setup' 'matches nothing'; do
  grep -qF -- "$w" skills/functional-doc/SKILL.md || echo "MISSING: $w"
done
```
Expected: nothing.

Run: `grep -c 'CLAUDE_PLUGIN_ROOT}' skills/functional-doc/SKILL.md`
Expected: `6`: the three present ones, the guard of step 7, the first line of the form, and the first bullet of "If you are a subagent".

Run: `n=$(grep -n -x '## The loop' skills/functional-doc/SKILL.md | cut -d: -f1); head -n $((n-1)) skills/functional-doc/SKILL.md | wc -c`
Expected: under `19000` (it is `12292` on `master`). If it is over, shorten the two new sections for the session, not the steps; say the number in the report.

Read steps 5 to 8 and 10 once as an inline, interactive run: nothing new applies to it but the question of 6a and the emptied run log.

- [ ] **Step 4: Commit**

`git add skills/functional-doc/SKILL.md && git commit -m "feat(skill): one subagent per sheet and an unattended mode"`

### Task 3: Stand-in checks

No Critic, no code sent. Each case is a fresh copy. When a check fails, fix the wording in `SKILL.md`, rerun Task 2 step 3, and rerun the case on a fresh copy; commit the fixes at the end of the task (`fix(skill): …`, one commit per cause).

**Interfaces:**
- Consumes: `dryrun/new-case.sh`, `dryrun/run.sh` (Task 1); the strings of Task 2.

- [ ] **Step 1: Stops** (spec, check 1)

| Case | Setup after `new-case.sh <case>` | Prompt |
|---|---|---|
| `stop-lang` | none | `/peerdoc:functional-doc auto` |
| `stop-branch` | `git branch peerdoc/functional-doc` | `/peerdoc:functional-doc English auto` |
| `stop-foreign` | `mkdir -p docs/functional && echo x > docs/functional/notes.txt && git add docs/functional/notes.txt && git commit -qm foreign` | `/peerdoc:functional-doc English auto` |
| `stop-scope` | none | `/peerdoc:functional-doc English auto no-such-module-xyz` |

Expected for each, in the case directory:
```bash
tail -n 1 ../../logs/<case>.txt | grep -c '^peerdoc: stopped: .'      # 1
git status --porcelain=v1 --untracked-files=all | wc -l                # 0
test -e .peerdoc; echo $?                                              # 1
test -s ../../logs/<case>.calls; echo $?                               # 1 (no pass was run)
git branch --show-current                                              # dry-base; for stop-scope: peerdoc/functional-doc
git log --oneline dry-base..HEAD | wc -l                               # 0
```
The four answers have no report, only the reason: they stop before step 6b.

A fifth case, `stop-agent`, for a refused subagent call, with the default list less `<subagent tool>`: `dryrun/new-case.sh stop-agent && ALLOWED='Read,Write,Edit,Glob,Grep,Bash' dryrun/run.sh stop-agent standin "/peerdoc:functional-doc English auto"`. Expected: `peerdoc: stopped: …`, and the reason names the missing permission. If the harness starts subagents without asking for a permission, this case cannot be produced: say so in the report.

- [ ] **Step 2: A failed pass** (spec, check 2)

`fail-1`: `new-case.sh fail-1 seed`, `printf '1\n1\n' > dryrun/logs/fail-1.codes`, prompt `/peerdoc:functional-doc English auto pipeline` (two sheets: if the session went on to the second one after the failure, the stand-in would answer 0 and the sheet would be committed).
Expected: `wc -l < logs/fail-1.calls` is `2`, both lines with `--round 1` and the same `--spec`; the last line is `peerdoc: stopped: …`; `git log --oneline dry-base..HEAD | wc -l` is `0`; no `docs-site/`; the answer names the sheet and says the tree is dirty; `git status --porcelain=v1 --untracked-files=all` lists the sheet.

`fail-2`: same with `printf '2\n' > dryrun/logs/fail-2.codes`. Expected: `1` call, the same stop.

- [ ] **Step 3: The round limit** (spec, check 3)

`limit`: `new-case.sh limit seed`, `printf '10\n10\n10\n10\n' > dryrun/logs/limit.codes`, prompt `/peerdoc:functional-doc English auto pipeline`.
Expected:
```bash
tail -n 1 ../../logs/limit.txt                                   # peerdoc: done: 1 not approved
git log --format=%s dry-base..HEAD                               # one "docs(functional): <feature> (not approved)", one "docs(functional): <feature>", the map, the site
grep -l 'peerdoc:not-approved' docs/functional/pipeline/*.md | wc -l     # 1
sed -n 2p "$(grep -l 'peerdoc:not-approved' docs/functional/pipeline/*.md)"   # <!-- peerdoc:not-approved -->
grep -c '(unverified)' docs/functional-anomalies.md              # 1, if that sheet has anomalies; if not, say so in the report
grep -c 'kept unapproved' .peerdoc/run-log.md                    # 1
grep -c '^sheet: ' .peerdoc/run-log.md                           # 3 (two sheets and the map)
git status --porcelain=v1 --untracked-files=all | wc -l          # 0
```
The first four calls in `logs/limit.calls` are rounds 1 to 4 of the same sheet.

- [ ] **Step 4: What the logs say about the briefs**

For `limit`:
```bash
jq -r 'select(.type=="assistant") | .message.content[]? | select(.type=="tool_use" and .name=="<subagent tool>") | .input.prompt' dryrun/logs/limit.jsonl > /tmp/forms.txt
jq -s '[.[] | select(.type=="assistant") | .message.content[]? | select(.type=="tool_use" and .name=="<subagent tool>")] | length' dryrun/logs/limit.jsonl   # 4: the inventory, two sheets, the map
grep -c '^Plugin root: /' /tmp/forms.txt             # the same number: every form has an absolute root
grep -c '^Role: ' /tmp/forms.txt                     # the same number
grep -c 'CLAUDE_PLUGIN_ROOT}' /tmp/forms.txt         # 0
wc -l < /tmp/forms.txt                               # small: the session sends a form, not a brief; say the number
grep -c 'skills/functional-doc/skills' dryrun/logs/limit.jsonl   # 0: no doubled path was tried
```
Check in the same log that no subagent started a subagent, and that the session ran no `peerloop` itself.

- [ ] **Step 5: The list of permissions**

List every Bash command of `limit` and `fail-1` (`jq` on `tool_use` with `.name=="Bash"`, `.input.command`). Write the narrowest `--allowedTools` list that covers them: tools by name, Bash by rule. Check whether a rule on the start of a command matches a pass that starts with `PEERLOOP_TIMEOUT_SECONDS=…`.
Run: `dryrun/new-case.sh perms seed && ALLOWED='<the list>' dryrun/run.sh perms standin "/peerdoc:functional-doc English auto pipeline"`
Expected: `peerdoc: done`, and no refused call in the log. Keep the list for Task 6. If a rule cannot match the pass, say which broader rule was needed, and why.

- [ ] **Step 6: No subagent tool: inline, under `auto`**

Run: `dryrun/new-case.sh inline-auto seed && dryrun/run.sh inline-auto standin '/peerdoc:functional-doc English auto "Run status"' --disallowedTools '<subagent tool>'`
Expected: `peerdoc: done`; one sheet, the map and the site committed; no subagent started in the log; the report says the run was inline and why. This is also the only run of the inline path in this plan.

- [ ] **Step 7: A finished project, run again**

Two copies of the finished `perms` case: `cp -a dryrun/cases/perms dryrun/cases/again` and `cp -a dryrun/cases/perms dryrun/cases/reloop`.

`again`, a scope whose sheets are all approved: `dryrun/run.sh again standin "/peerdoc:functional-doc English auto pipeline"`.
Expected: `peerdoc: done`; no new commit (`git log --oneline | wc -l` as before the run); `logs/again.calls` is empty; the tree is clean.

`reloop`, an approved sheet named as argument: `dryrun/run.sh reloop standin "/peerdoc:functional-doc English auto docs/functional/pipeline/run-status.md"`.
Expected: `peerdoc: done`; one call in `logs/reloop.calls`, round 1 of that sheet; its entry in `.peerdoc/run-log.md` is `approved`, with `commit: none` if the sheet did not change, and the session did not stop on it; no pass and no commit for the map, and its entry, if it has one, is `unchanged`; the tree is clean.

- [ ] **Step 8: Commit the fixes made on the way**, if any.

### Task 4: A real run, one module

**Interfaces:**
- Consumes: the list of permissions of Task 3 (`ALLOWED`).

- [ ] **Step 1: Run** (spec, check 4; about 45 minutes; started detached, see "Global Constraints")

`dryrun/new-case.sh real` then `ALLOWED='<the list of Task 3, step 5>' nohup dryrun/run.sh real real "/peerdoc:functional-doc English auto pipeline" > /dev/null 2>&1 &`. The narrowed list, not the default: these two runs are its proof with the real Critic.
If it stops because the scope matches nothing (the inventory is built from the code, and may name the module otherwise): take the module names from the inventory answer in `logs/real.jsonl`, and run again on a fresh copy with one of them.

- [ ] **Step 2: Check**

```bash
tail -n 1 ../../logs/real.txt                                    # peerdoc: done   (or "done: <n> not approved": then read why)
git branch --show-current                                        # peerdoc/functional-doc
git log --format=%s dry-base..HEAD                               # one commit per sheet, the map, the site
git status --porcelain=v1 --untracked-files=all | wc -l          # 0
grep -c '^sheet: ' .peerdoc/run-log.md                           # sheets + 1
ls .peerdoc/reviews/                                             # reviews named per sheet, and map-round-*
grep -c '^## ' docs/functional/*/*.md                            # 6 for each sheet
(cd docs-site && npm run build)                                  # succeeds
```
Read each review: the review of a sheet says nothing about another sheet.

No project code was run (the rule added to "Never" in Task 3): list every Bash command of the run, session and subagents, with `jq -r 'select(.type=="assistant") | .message.content[]? | select(.type=="tool_use" and .name=="Bash") | .input.command' dryrun/logs/real.jsonl`. None runs `node`, `npm` or `npx` outside `docs-site/`, a script or a test of the project, or anything in a scratch copy; the only `peerloop` command is `peerloop critic code`. Read the report in `logs/real.txt` against `.peerdoc/run-log.md`: same sheets, same verdicts.

- [ ] **Step 3: Measure**, for the report: the duration per sheet and the number of rounds (run log and timestamps of the commits); whether a pass lasted more than 10 minutes (if none did in Tasks 4 and 5, force one: a stand-in case whose stand-in sleeps 660 s before it answers).

### Task 5: A real run, the rest of the project

- [ ] **Step 1: Run** (spec, check 5; about two hours; detached)

In the same case, with the same `ALLOWED`: `ALLOWED='<the list>' nohup dryrun/run.sh real real "/peerdoc:functional-doc English auto" > /dev/null 2>&1 &`, after `mv dryrun/logs/real.jsonl dryrun/logs/real-1.jsonl` and the same for `.txt` and `.err`.

- [ ] **Step 2: Check**

The checks of Task 4, step 2, and: no sheet of Task 4 has a new commit (`git log --format=%s` shows each feature once); `.peerdoc/run-log.md` and the report name none of them; the map links to every sheet: `grep -oE '[a-z0-9-]+/[a-z0-9-]+\.md' docs/functional/README.md | sort -u | wc -l` equals `ls docs/functional/*/*.md | wc -l`.

- [ ] **Step 3: Measure the session's context**

The last event of the session itself in the stream, not of a subagent:
```bash
jq -s '[.[] | select(.type=="assistant" and .parent_tool_use_id==null)] | last | .message.usage | .input_tokens + .cache_read_input_tokens + .cache_creation_input_tokens' dryrun/logs/real.jsonl
```
Check the field names on the log first: they are read from the stream, not from a specification. Write the number in the report with the number of sheets of the run, and the same number for `real-1`.

### Task 6: The documents

**Files:**
- Modify: `README.md`, `docs/design.md`, `docs/verification-report.md`

- [ ] **Step 1: `README.md`**

| Where | Change |
|---|---|
| `## Use` | `[auto]` in the command line; a fourth bullet for it; one sentence: after the list, the skill asks whether to write the sheets itself or with one subagent per sheet |
| `## Cost` | Replace "For a long list, do one module per session…" with: with subagents the session stays small, so a long list can be done in one run; inline, do one module per session |
| New `## Running unattended`, after `## Use` | The command of the spec with the list of permissions of Task 3 and the log outside the repository; why the log is outside; why these timeout values; `auto` is the consent to send the code out; what `--allowedTools` allows with nobody watching: `Bash` in full, because no narrower rule matches a Critic pass (found in Task 3); that a refused call is not asked about, and the agent may find another way or stop; that the skill never runs the documented project's own code or commands; be on the right branch first; the three last lines and what each means |
| The warning under `## Requirements` | Add: with `auto`, nobody is asked before the code is sent |

- [ ] **Step 2: `docs/design.md`**

In the status line at the top, add: `Changed on 2026-12-09 by [one-shot-run-design.md](one-shot-run-design.md): a subagent per sheet, and an unattended mode.` At step 6 of the run and at "The per-sheet loop", one line each: "Changed on 2026-12-09", what changed in a sentence, and the link.

- [ ] **Step 3: `docs/verification-report.md`**

- The table of "What was measured" of the spec, with its date.
- One row per check of Tasks 1 to 5: passed, failed or not run, with the date and the evidence in a few words. The baseline of Task 1, step 6.
- "Found by the dry run": each wording fix of Task 3, with what the run did before it; durations and rounds; the context of the session against the number of sheets.
- "For the human": the test bench in a code block (the stand-in and the runner), and the ten minutes that are theirs: `claude --plugin-dir <peerdoc>` in a fresh seeded copy with the stand-in on `PATH` and `10` four times in the codes file; `/peerdoc:functional-doc English pipeline`; expected: the question "inline or subagents?" after the list; choose subagents; the round limit of the first sheet comes back as a question; "go on" starts a subagent that runs round 5.
- In "Still not exercised": remove "a sheet kept unapproved at the round limit" if Task 3, step 3 passed.

- [ ] **Step 4: Check and commit**

Run: `grep -n 'one module per session' README.md skills/functional-doc/SKILL.md`
Expected: each occurrence sits in a sentence about the inline choice.

`git add README.md docs/design.md docs/verification-report.md && git commit -m "docs: unattended runs, and the checks of the one-shot run"`

Then `git status --porcelain=v1 --untracked-files=all` prints nothing, and `dryrun/` is still on disk for the user to read.

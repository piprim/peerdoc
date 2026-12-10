# One-shot runs: a subagent per sheet, and an unattended mode — design

Date: 2026-12-09. Status: approved by the user on 2026-12-09, after two external reviews (see "Review log"). Size: a project. First sized as a small change; the rules of the unattended mode made it grow.

## Intent

On a project with many modules, the session that runs the skill fills its context: it is the Builder of every sheet, so it reads the code, writes, reads each review and checks each finding, sheet after sheet. The skill and the README answer with "one module per session". A human then has to empty the context between modules, so the documentation of a whole project cannot be generated in one shot, and cannot be automated.

## Goals

- One command documents a whole project, however many modules it has.
- It can run with nobody there: `claude -p`, a script, a scheduled job.
- The interactive run stays. After the list of sheets, the human picks: the session writes the sheets (inline), or one subagent per sheet.
- The inline path, the only one verified so far, keeps its text and its behaviour.

## Non-goals

- Sheets written in parallel. A Critic pass fails when the working tree changes under it.
- A driver script shipped with the plugin.
- Any change to the sheet rules, to `sheet-spec.md`, to `map-spec.md`, or to the loop itself.
- The no-commit fallback in unattended mode.

## Anti-goals

- An unattended run that sends code to the Critic's service when nobody asked for it in so many words.
- A sheet reported as approved that the Critic did not approve, because a result was lost between two agents.
- A second copy of the sheet rules that drifts from `SKILL.md`.
- An unattended run that guesses: a language, a scope, a branch to switch to, what to do with foreign files.

## What was measured

On 2026-12-09, Claude Code 2.1.337, with a script that sleeps, writes a file and exits with code 10, in place of a Critic pass:

| Case | Result |
|---|---|
| Interactive session, a subagent starts the command in the background and waits (75 s) | passed: woken by the harness when the command exited, read exit code 10, no polling |
| `claude -p`, the session itself waits (75 s) | passed, same way |
| `claude -p`, a subagent waits (75 s) | passed: the subagent stayed in its turn with a blocking command and was told of the exit |
| `claude -p`, a subagent waits 700 s and is forbidden any other tool call, with and without the variables of "Running unattended" | failed, both: the subagent answered after 20 s without the result. The harness had told it: "it is terminated when you give your final response and no notification can follow that — so do not end your turn to wait for it" |
| `claude -p`, a subagent waits 700 s by whatever means the harness offers, with the variables | passed, in 2 tool calls: one foreground command with a 30-minute timeout, then the file |
| The same, default settings | passed, in 7 tool calls: the foreground limit is 10 minutes, so the subagent ran the command in the background and chained blocking waits until it exited |

What the failed case shows: under `claude -p` a subagent is not woken after its answer. It must stay in its turn until the pass exits, and an answer given earlier kills the pass. The brief says so.

What the last two show: the variables are not required, but with them a pass is one plain command. The three were set together; which of them matters was not isolated.

From the Claude Code documentation, not tested here:

- In a `claude -p` run a background command is stopped after 10 minutes by default, and the run itself stops waiting after 10 idle minutes; three environment variables lift this. The measurements above did not meet either limit: the subagent set a longer timeout on its own command, and the session was not idle while its subagent worked.
- With no human, a tool call that needs approval is denied. An unattended run needs its permissions granted on the command line.
- After the context of a long session is compacted, an invoked skill is given back up to about 5 000 tokens, from its start. `SKILL.md` is about 6 500: in a long inline run, the end of the skill (the sheet rules) may be the part that is lost. A subagent reads the file fresh for each sheet.

## Approaches

For a fresh context per sheet:

- **1. One subagent per sheet, inside the session (picked by the user).** Serves the interactive run and the unattended run with one mechanism. Cost: a second path to verify on a real project.
- **2. A driver script that loops `claude -p`, one process per sheet.** The fresh context is guaranteed and the skill barely changes, but it serves the unattended run only: an interactive session still fills up.
- **3. `peerloop run` as the Builder.** Dropped: `design.md` already rejected it, and it runs spec and plan phases that a sheet does not need.

For who runs the Critic, within 1 (my call):

- **The subagent does the whole sheet (picked).** It writes, runs the passes, fixes, commits, and returns a few lines. It follows the same text as the inline Builder. Nothing is handed over between rounds, and "edit no file until the pass exits" stays inside one agent.
- **The session runs the Critic and passes each review to the subagent.** Dropped: every round becomes a hand-over, the subagent must be resumed or replaced, and the rules about timing span two agents.

For how the subagent gets the rules (my call):

- **It reads `SKILL.md`, all of it (picked).** One copy of the rules, and no list of sections to keep in step: the brief says what the subagent must not do, not which parts to read.
- **A subagent definition shipped in the plugin (`agents/`).** Dropped: its prompt would be a second copy of the rules, or a pointer to `SKILL.md` anyway.

## The argument `auto`

A fourth optional argument, the word `auto` on its own. A path that contains it (`docs/functional/auto/x.md`) is a path.

```
/peerdoc:functional-doc French                    interactive: checkpoint, then "inline or subagents?"
/peerdoc:functional-doc French auto               nothing is asked; subagents
claude -p "/peerdoc:functional-doc French auto"   the same, from a script
```

`auto` means: the human is not there, accepts the inventory as the skill builds it, and accepts that the code is sent to the Critic's service. The scope argument still limits the run.

## Step 6, split in two

Today step 6 holds the dialogue and two writes. They are separated, so that skipping the dialogue cannot skip the writes:

- **6a. Checkpoint.** Interactive only.
- **6b. Setup.** Always, once the run is known to go on, and before step 7: add `.peerdoc/` to git's local exclude file, save `.peerdoc/inventory.md`, and empty `.peerdoc/run-log.md` (see "The run log").

The checkpoint gets one more question after the list: write the sheets **inline** (the session writes each one, and you see the work; for a long list, do one module per session) or with **subagents** (a fresh agent per sheet; the session stays small, whatever the length of the list). The skill recommends subagents above 5 sheets (my call), inline otherwise. The advice "one module per session" now sits in the inline choice, since the human has not chosen yet when the list is shown.

If the harness has no tool to start a subagent, the question is not asked and the run is inline.

## One subagent per sheet

Step 7 with subagents: for each sheet in turn, the session starts one subagent, waits for it, and touches nothing in the working tree meanwhile. Never two at once.

### The dispatch, and what the subagent reads

The session does not carry a brief. It sends a short form, values only:

```
Plugin root: <absolute path>
Read skills/functional-doc/SKILL.md under that root, all of it, then do what its section "If you are a subagent" says.
Role: sheet | map | inventory
Sheet: <sheet path>
Feature: <module> / <feature>
Language: <language>
Entry points: <the inventory row>
State: missing | not approved | to loop again
Mode: interactive | auto
```

`Sheet`, `Feature`, `Entry points` and `State` are for a sheet; the inventory has `Scope` instead. When a subagent takes over a sheet or the map in the middle of its loop, three more lines: the review to apply first, or "edit nothing before the pass"; the number of the next round; how many rounds it may run.

The rules for the subagent are the last section of `SKILL.md`, "If you are a subagent". It reads them from disk with the rest of the file:

- `${CLAUDE_PLUGIN_ROOT}` is not set for it: wherever the file uses it, it means the plugin root of the form;
- every rule of the skill applies to it, and it does one thing, named by its role, itself: for a sheet, items 1 to 3 of step 7, with no preconditions, no inventory, no checkpoint, no other sheet, no map, no site, no report; for the map, step 8; for the inventory, step 5 with "Where rules live", writing nothing. No subagent of its own;
- "Never answer while a Critic pass is running: wait for it to exit, by whatever your harness offers. An answer given earlier may kill the pass.";
- by mode, what replaces the questions of "The loop" (the table of "The round limit and a failed pass");
- the form of its answer.

Why a form and a section, and not a brief written out by the session: the session then has little to remember and little to send for each sheet, and the text a subagent follows cannot be worn down by a long session (see "Where the rules sit").

### The answer

This and nothing more:

```
sheet: docs/functional/<module>/<feature>.md
verdict: approved | kept unapproved | round limit | failed
rounds: <n, the number of the last round run>
commit: <hash> | none
review: <path of the last review> | none
remarks: none
note: <one line: the error, or nothing>
```

When an approving review carries remarks, they come under `remarks:`, one indented line each, and `note:` stays last:

```
remarks:
  - <one remark, in one line>
  - <another>
note:
```

The session never reads a review: the report of step 10 gives these lines and the path. (The external review proposed that the session read the review files at step 10; the lines in the answer keep them out of its context.)

### What the session checks

After each answer, with git, before anything else:

| Verdict | Must hold |
|---|---|
| `approved` | the tree is clean (`git status --porcelain=v1 --untracked-files=all`); the sheet is committed, and the latest commit that touches it is `commit`; the sheet has no `<!-- peerdoc:not-approved -->`; the file named by `review` exists. `commit: none` is accepted when the sheet was already committed: a sheet looped again and approved at round 1 without a change has nothing to commit |
| `kept unapproved` | the same, except that the sheet has the marker and `commit` is never `none` |
| `unchanged` (the map only) | the tree is clean; `docs/functional/README.md` is committed; `commit: none`, `review: none` |
| `round limit` | the file named by `review` exists (the tree is dirty, as expected) |
| `failed`, no answer, an answer in another form, or a line above that does not hold | stop |

A stop here means: no next sheet, no map, no site. The session says which sheet, shows the error or the mismatch, and says the tree may be dirty. Going on would put the leftovers of this sheet in the next sheet's review.

### The round limit and a failed pass

| | Interactive | `auto` |
|---|---|---|
| 4 rounds without approval | the subagent answers `round limit`, the sheet left as it is. The session asks the human. "Go on": a new subagent applies the last review and runs up to 4 more rounds (my call: the same limit again). "Drop" or "keep unapproved": the session does it itself, with the commands of "The loop" | the subagent keeps the sheet unapproved, with the marker, commits it, and answers `kept unapproved` |
| A pass exits with 1 | the subagent answers `failed`. The session stops and shows the human. Once the cause is fixed, a new subagent runs the same round again and edits nothing before | the subagent runs the same round once more, without editing anything; once per sheet. If it fails again: `failed` |
| A pass exits with 2 or 130, or any other code | `failed` | `failed`, no retry: a usage error does not heal, and an interruption is someone's decision |

### The map, the site, the inventory

- **The map** (step 8) is done by a subagent too, because it has to read every sheet: the same form with `Role: map`, the language and the mode. Step 8 already says what a sheet's rules could not: `map-spec.md`, its own plan, no loop when the text did not change, never dropped. Two things are added. The answer may be `verdict: unchanged`, with no commit. In `auto`, a map at the round limit is kept and committed as step 8 says for a map the human keeps (`docs(functional): map (not approved)`). The session checks the answer with the same table.
- **The site** (step 9) and **the report** (step 10) stay in the session.
- **The inventory** (step 5): in `auto`, a subagent explores and answers (`Role: inventory`); the session holds only the answer. It reads `SKILL.md` like the others, so that it follows step 5 and "Where rules live" as written. It writes nothing. It answers with the whole table (the rows of an existing `.peerdoc/inventory.md` that are out of scope are kept), the state of each sheet (missing, approved, not approved), and the names it changed to avoid a collision. Interactive: as today, and one line allows the session to delegate the reading on a large project.

## Where the rules sit

After a compaction, a long session gets the skill back from its start only, up to about 5 000 tokens (from the documentation, not tested; see "What was measured"). So what the session needs to run subagents must sit in that part, and what only a subagent needs must not use it up.

- `## Unattended (auto)` sits before `## The run`.
- `## One subagent per sheet` holds the session's side only (the form, the answer, the checks, what it does at a round limit or a failure, the run log) and sits right after `## The run`, before `## The loop`. Today `## The loop` starts at byte 12 292. The aim is under 19 000 with the new text, about 4 750 tokens at 4 bytes each.
- `## If you are a subagent` is the last section of the file. The session never needs it.
- A guard in step 7, early in the file: if the session does not have "One subagent per sheet" in front of it word for word, it reads that section again from disk before it starts the next subagent.

Not exercised by the checks: ten sheets do not fill a context. The inline path keeps its present weakness on a long list (the sheet rules sit at the end); it is one more reason for the recommendation above 5 sheets.

## The run log

`.peerdoc/run-log.md` holds the answers of this run, and the report of step 10 is built from it, so that the report does not depend on what the session still remembers.

- Emptied in step 6b: a later run does not report the sheets of an earlier one.
- One entry per sheet, its last outcome. When a sheet gets a second answer ("go on"), or when the session drops or keeps it, the entry is replaced.
- The map has an entry.

## Unattended: what replaces each question

| Today | With `auto` |
|---|---|
| Language asked once | taken from the existing sheets, or from the argument; neither: stop |
| Checkpoint waits for agreement | skipped (6a); the setup (6b) is done. Every missing or unapproved sheet in the scope is written |
| A scope or a sheet path that matches nothing | stop. It is known at step 5, after step 3: the branch may have just been created, with no commit on it, and the repository is left on it. A scope whose sheets are all approved is not a stop: nothing to do, `done` |
| Inline or subagents | subagents. No such tool in the harness: inline, and the report says so. The tool exists and the call is refused: stop, and say which permission is missing |
| Round limit, failed pass | see the table above |
| The branch exists and is not the current one | stop. The skill never switches branch on its own; the script does it before |
| Foreign files in `docs/functional/` or `docs-site/` | stop |
| The site cannot be installed (no Node, no network) | as today: the template is committed, the build is skipped, the report says why. Not a stop |
| The site build fails and the documentation cannot be fixed | stop |
| The human forbids commits | not available |

A stop writes nothing more and leaves the tree as it is.

How an `auto` run ends:

- stopped before step 6b: the reason, in a sentence or two. No report, there is nothing to report;
- otherwise: the report of step 10 for what was done;
- then, in both cases, one last line. Plain text, not translated, no Markdown around it, nothing after it:

```
peerdoc: done
peerdoc: done: <n> not approved
peerdoc: stopped: <reason>
```

The second form is for a run that went to its end and kept sheets (or the map) unapproved, so that a script can tell it from a run where everything was approved (my call). An interactive run does not print this line (my call): a human reads the report.

## Running unattended

For the README. The variables are recommended, not required (see "What was measured"); the list of permissions is set from the dry run:

```sh
BASH_DEFAULT_TIMEOUT_MS=4200000 BASH_MAX_TIMEOUT_MS=7200000 CLAUDE_CODE_PRINT_BG_WAIT_CEILING_MS=0 \
  claude -p "/peerdoc:functional-doc French auto" --allowedTools <the list the dry run needed> | tee /tmp/peerdoc.log
tail -n 1 /tmp/peerdoc.log
```

- The log goes outside the repository. A file created inside it fails the clean-tree precondition before the run starts, and would change the tree under a Critic pass.

- Why these values: one pass is one `peerloop critic` command, and that command may call the Critic twice (`design.md`, "Constraints"), each call limited to `PEERLOOP_TIMEOUT_SECONDS`, 1800 in the skill. So a pass can last an hour. 4 200 000 ms is 70 minutes; 7 200 000 ms is the ceiling the documentation gives. The measurements used 40 minutes, on a 12-minute command.
- `auto` is the consent to send the code out.
- `--allowedTools` lets the run write files, commit, and run `npm install` with nobody watching: use it on a project and a machine where that is acceptable.
- Be on the right branch first.

## Files

- `skills/functional-doc/SKILL.md`: the argument, `## Unattended (auto)`, step 5, step 6 in two parts, step 7, step 8, step 10 (run log, last line), `## One subagent per sheet` after "The run", and `## If you are a subagent` at the end. "The loop", and everything from "The sheet" to "Where rules live", do not change.
- `README.md`: "Use" (the argument), "Cost" (one shot instead of one module per session), a section "Running unattended".
- `docs/design.md`: a dated note that points here, as for the compact sheets.
- `docs/verification-report.md`: the measurements above and the checks below.

## Check before done

The test project is created in this repository, so that the user can read it: a clone of peerloop at `0e13c6d`, the commit before its own functional documentation, in `dryrun/peerloop/`, on a branch `dry-base`. `dryrun/` is hidden from git through `.git/info/exclude`. Every command below has `--plugin-dir <peerdoc>` and `--allowedTools`.

With a stand-in `peerloop` first on `PATH` (`dryrun/bin/peerloop`: it writes a canned review to `--out` and exits with the codes it is told). No Critic, a few minutes each, no code sent anywhere:

1. **Stops.** Each on a fresh copy: no language and no sheets; the branch exists and is not the current one; a foreign file in `docs/functional/`; a scope that matches nothing. Expected each time: the last line is `peerdoc: stopped: <reason>`, no file written, no commit, no `.peerdoc/`. The first three leave no branch either. The fourth leaves the branch `peerdoc/functional-doc`, created at step 3, empty, as `SKILL.md` says of any run that stops before step 6.
2. **A failed pass.** Exit 1 twice. Expected: the same round run twice, the sheet not edited in between, no next sheet, no map, no site, the dirty tree said, `peerdoc: stopped: <reason>`. Then exit 2 once: no retry.
3. **The round limit.** Exit 10 four times on the first sheet, 0 afterwards. Expected: the marker under the title, the sentence in italics, ` (unverified)` in the anomalies file, the commit `docs(functional): <feature> (not approved)`, `kept unapproved` in the run log, the next sheet written on a clean tree, the last line `peerdoc: done: 1 not approved`. This path was never exercised (`verification-report.md`). The ` (unverified)` flag needs a sheet with at least one anomaly: the first sheet is a feature that has a section in peerloop's own `docs/functional-anomalies.md`. If the sheet written has none after all, that one assertion is not made, and the report says so.

With the real Critic. peerloop's source is public; it is sent to the Critic's service:

4. **One module.** `claude -p "/peerdoc:functional-doc English auto <one module>"`. About 45 minutes. Expected: no question; one commit per sheet on `peerdoc/functional-doc`, then the map and the site; one entry per sheet and one for the map in `.peerdoc/run-log.md`, and the report matches it; each review is named after its sheet and says nothing about another sheet; sheets have the six sections; the tree is clean; the last line is `peerdoc: done`.
5. **The rest of the project.** Same command without the module. About two hours. Expected: the sheets of run 4 are skipped, and neither the run log nor the report names them; the other sheets are written; the map is brought up to date. Measured: the size of the session's context at the end, against the number of sheets.
6. **A pass longer than 10 minutes** happens in run 4 or 5, or is forced with the stand-in.

While finding the list of permissions: a rule on the start of a command, such as `Bash(peerloop *)`, may not match a pass, which starts with `PEERLOOP_TIMEOUT_SECONDS=…`. To be checked, not assumed.

Left to the human, about ten minutes, because the checkpoint is a dialogue: the question "inline or subagents?" is asked and followed; with subagents, a round limit comes back to the human, and "go on" starts a subagent that continues at round 5. The stand-in of check 3 gives the round limit in a minute.

Not run again: the inline path. Its text does not change apart from the question at the checkpoint.

## Left to the builder

- The wording of the brief and of the `auto` rules in `SKILL.md`.
- The list of permissions for the unattended command line, from what the dry run needed.
- The module used for run 4.
- The stand-in `peerloop` and its canned review.

## Review log

2026-12-09, external review of the first draft: 4 blocking findings, 6 important, 5 minor, checked against `SKILL.md` and `design.md`. All were real. Taken as proposed: the unexpanded `${CLAUDE_PLUGIN_ROOT}`; the checks after each answer and the stop on `failed`; step 6 split; the run log emptied per run with one entry per sheet; the fields of a take-over brief; the map's own brief and `unchanged`; the stop on an unmatched scope; the retry limited to exit 1; how a run ends; the inventory answer; a refused subagent call told apart from a missing tool; the notes on permissions; `auto` as a word on its own; the stand-in checks.

Done another way:

- The brief does not list more sections to read ("Running it again", "Where rules live"). It says to read the whole file and names what the subagent must not do. A list of sections is what went out of step.
- The session does not read review files to list the remarks; the subagent gives them, one line each, in its answer.

2026-12-09, second external review: 1 blocking finding, 2 important, 2 minor, all real, all taken as proposed. The log of the unattended command was written inside the repository, which fails the clean-tree precondition; `unchanged` and an approval with nothing to commit were missing from the session's checks; a stop on an unmatched scope leaves the branch of step 3 (step 3 is not changed, the check says so); the map's brief repeats the sentences of the sheet's brief; the shape of `remarks:`; the anomaly needed by check 3.

2026-12-09, external review of the plan (`one-shot-run-plan.md`): 3 blocking findings, 4 important, 4 minor, all real, all fixed in the plan. One changed this design: the brief gave the skill's directory and told the subagent to use it for the variable, which doubles `skills/functional-doc/` in the paths of the skill. The brief now gives the plugin root, which is what the variable means. The inventory subagent gets the same opening lines.

2026-12-09, a note passed on by the user during the execution: the section "One subagent per sheet" was to sit after "The loop", past the part of the skill a long session gets back after a compaction, so a huge run could go on without it, silently. Taken, before `SKILL.md` was touched: the session's side moved up, right after "The run"; the subagent's side moved to the end of the file, and the session sends a short form instead of a brief; a guard in step 7 makes the session read the section again when it no longer has it. See "Where the rules sit".

The three questions of the first review, answered here as my calls and confirmed by the user's approval: the last line is printed in `auto` only; a finished run with unapproved sheets ends with `peerdoc: done: <n> not approved`; "go on" gives 4 more rounds.

2026-12-10, after the runs (`verification-report.md`, "One-shot run"). Two rules were added to the skill that this design does not have, and a third to the README, each found by a run: never run the documented project's own code or commands, an installed one and its `--help` included (subagents had run the project's CLI to check its messages); in `auto`, a sheet path given without a scope limits the run to that sheet, the map and the site (a run named one sheet and wrote the whole project); in the README, any last line other than the three of "Unattended" means the run itself died (the account's limit ended two runs). The permission list ended as `Read,Write,Edit,Bash`: no narrow `Bash(...)` rule tried matched a Critic pass. The compaction limit, "from the documentation, not tested" above, was read in the Claude Code 2.1.337 program by the final review: the skill is cut by characters, at four times 5 000 less the length of a closing note, so about 19 900 characters are kept; `## The loop` starts near character 18 980.

2026-12-10, two external reviews after the final one, one finding each kept. The check of an `approved` answer now requires the sheet to be in `HEAD`: a sheet never written has no marker and passed. In `auto`, a scope whose sheets are all approved no longer ends the run at once ("nothing to do" in the table of "Unattended" above): no sheet is written, and the map and site steps still run, so that a rerun repairs a map or a site that an earlier run died on. A third review, same day: when the human forbids commits, "inline or subagents?" is not asked and the run is inline, since a subagent commits and the session's checks of its answer require a commit. A fourth review, same day: three findings, two kept. In the table of "Unattended", a scope whose sheets are all approved now says "steps 8 to 10 still run" and no longer "then `done`": the last line follows what steps 8 and 9 did, `done: 1 not approved` for a map kept unapproved, `stopped` for a failure. The check of a `kept unapproved` answer no longer refuses `commit: none` ("`commit` is never `none`" in "What the session checks" above): an unapproved sheet looped again in a later run can reach the round limit without a change, with nothing to commit, and it now has the exception of `approved`, for a sheet already committed and not changed. Not kept: the part before `## The loop` was said to have passed 19 000 bytes; measured, it was 18 995, and it is 18 953 after these two changes.

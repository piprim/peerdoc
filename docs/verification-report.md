# peerdoc — verification report

Date: 2026-12-07 to 2026-12-10. Design: `docs/design.md`; one-shot run: `docs/one-shot-run-design.md`.

Below, `<peerdoc>` is the path of this repository and `<peerloop>` the path of a peerloop working copy.

## Baseline

Without the skill, a session asked to "write functional documentation for this project and check it against the code" writes the sheets in one go and reviews them itself: no independent reader, no clean-tree or configuration check, and intent ("who uses it and why") filled in from guesswork. With an independent Critic but no guidance, the fixed sheet drifts into a bug report (spec, "Evidence").

## Checks

| Check | Result | Evidence |
|---|---|---|
| Manifests are valid | passed | `claude plugin validate <peerdoc>`: passed, with warnings (no author, no icon, no marketplace description) |
| Plugin loading | passed | `claude --plugin-dir <peerdoc> -p …`: the skill `peerdoc:functional-doc` is available, with its description |
| Spec templates carry only the agreed placeholders | passed | `grep -o '{{[^}]*}}'`: `{{SHEET_PATH}}`, `{{FEATURE}}`, `{{LANGUAGE}}` and nothing else |
| No private name or local path in shipped files | passed | grep over the repository: no match |
| Site builds (Docusaurus 3.10.2, locale `fr`) | failed, then fixed | first build: `Can't resolve '@mermaid-js/layout-elk'`; fixed by adding that package at 0.1.9 (the range the Mermaid theme accepts) |
| Clean install from the generated lockfile | passed | `rm -rf node_modules && npm ci && npm run build`: exit 0 |
| Site root shows the README | passed | `build/index.html` holds the README content; no redirect; no extra configuration needed |
| `<`, `{` and `` `<placeholder>` `` survive | passed | found, escaped, in the built page |
| YAML front matter and the not-approved marker | passed | title from front matter rendered; marker and raw front matter absent from the page |
| Marker position without front matter | failed, then fixed | marker on line 1: page title becomes the file name (`refunds`); marker right after the `# Title` line: title kept, marker invisible. Skill and spec changed |
| Anomalies file is not rendered | passed | canary token absent from `build/` and `.docusaurus/` |
| Non-English locale | passed | `<html lang="fr"` |
| Project name with quotes | passed | `Site "test" O'Reilly` builds and is displayed |
| Broken relative link fails the build | passed | `[x](nope.md)`: exit 1, "couldn't be resolved" |
| Build leaves nothing generated in the tree | passed | `git status`: only the four template files and `package-lock.json` under `docs-site/` |
| Stops on a dirty tree, even with `status.showUntrackedFiles no` | passed | names `x.txt`; no branch created |
| Stops when the project sets `critic.withRoborev: true` | passed | names the key and the file; nothing written |
| Proceeds when user says `true` and project says `false` | passed | goes on to the inventory and the checkpoint (10 sheets proposed for peerloop) |
| Stops when user says `true` and there is no project file | passed | seen in three runs; suggests the project-level override |
| Stops on a foreign `docs-site/` | passed | lists `docs-site/package.json`, asks, overwrites nothing |
| Stops when `peerdoc/functional-doc` exists and is not current | passed | asks: switch, delete or rename; stays on `work`; nothing written |
| A stopped run leaves no trace | passed | after each stopped run: no new branch, `git status` empty, no `.peerdoc/`, `info/exclude` untouched |
| Mermaid diagram is drawn | passed | by the human, in the browser, 2026-12-07 |
| Dry run: two sheets, the map, the site, commits | passed | by the human, 2026-12-07; see "Found by the dry run" |
| Second run skips approved sheets | passed | by the human, 2026-12-07 |
| Forced re-loop keeps the Decision Log, duplicates no section | passed | by the human, 2026-12-07 |
| Critic exit other than 0 or 10 stops the run | passed | by the human, 2026-12-07; see "Found by the dry run" |
| Marker placed after the title by the skill | not run | written in the skill; the site side is checked above |
| ASCII kebab-case names, collisions | not run | written in the skill; the peerloop inventory raised no collision |
| Compact sheets: `sheet-spec.md` placeholders | passed | 2026-12-08, `grep -o '{{[^}]*}}'`: `{{FEATURE}}`, `{{LANGUAGE}}`, `{{SHEET_PATH}}` and nothing else |
| Compact sheets: the test is the same in `SKILL.md` and `sheet-spec.md` | passed | `diff` of the block from "One test per rule" to "Always in the visible text", the one adapted phrase apart: no difference |
| Rights and Thresholds tables under bold labels | passed | test sheet, locale `fr`: 4 `<table` in the built page (2 in "How it works", the main error table, the one in the box) |
| Collapsed box: closed by default | passed | 3 `<details … data-collapsed="true">`, none `open`; summary "Détails" kept |
| Box after a list, after a table, and at the end of the file | passed | all three render; no raw `<details>` or `<summary>` text in the page |
| Heading after a box stays a heading | passed | `<h2>` for sections 5 and 6, both in the table of contents |
| Nothing from a box in the table of contents | passed | contents list: sections 1, 2, 5, 6 only; the bold label renders as `<strong>` in the box |
| `<`, `{` and `` `<placeholder>` `` survive inside a box | passed | `&lt;name&gt;` and "a bare &lt; and a bare {" in the built page |
| Relative link inside a box | passed | `./other.md` becomes `href="/mod/other"`; `./missing.md`: build exit 1, "couldn't be resolved" |
| Box opens, tables styled inside | not run | no browser in the session: left to the human |
| The Critic stops asking for box items | not run | seen on the next real run (compact-sheets-design.md, "Check before done") |
| Fresh `npm install` of the template, without a lockfile | failed, then fixed | 2026-12-08: 404 on `minimizer-webpack-plugin-5.16.0.tgz`, a transitive dependency whose newest version is listed but not downloadable. Fixed by pinning it to 5.15.0 with `overrides` in the template's `package.json`: `npm install` exits 0 and `npm ls` shows 5.15.0. Remove the pin once a later version installs |

How the precondition cases were built: clones of peerloop on a branch `work`, with the fixture files (`.peerloop.json`, `docs-site/`) hidden from `git status` through `.git/info/exclude` rather than committed. The session that wrote the plugin was not allowed to commit. One consequence: the foreign `docs-site/` case was tested with an ignored folder, not a tracked one.

In the "proceeds" case, the headless session was refused `git checkout -b peerdoc/functional-doc` by its permission settings and stopped at the checkpoint asking for it. Branch creation itself is therefore part of the dry run below.

## Found by the dry run

- 2026-12-07, first run on peerloop (two sheets, map, site): all expected results met; both sheets have the six sections. Durations: 6 to 15 minutes per document, 1 or 2 rounds each.
- git had no author identity in the test environment, and the agent committed with the identity found in the history. Fixed: a precondition now stops the run and asks. Not re-run.
- 2026-12-07, second run: the two sheets are shown as approved and skipped, the eight others are proposed from the saved inventory; declined; nothing written, tree clean.
- 2026-12-07, forced re-loop of `pipeline/run-status.md`: approved at round 2 (10 min), then the map again (2 rounds, 10 min). The seeded Decision Log line was kept; no duplicate heading in the anomalies file or in `open-questions.md`; tree clean; no site commit since the site files did not change.
- Seen in that re-loop: the first run had added an anomaly taken from a non-blocking remark of the approving review, to the anomalies file only. The sheet did not mention it, and the next review flagged the gap. Fixed in the skill: nothing is applied after approval; the remarks go to the report. Not re-run.
- Seen in that re-loop: the map's text needed no change, was looped anyway, and the Critic found a new remark on a line it had approved before. Expected (the Critic is not deterministic), but it doubles the cost of a one-sheet re-loop. Fixed in the skill: the map is looped again only if its text changed. Not re-run.
- 2026-12-07, git identity precondition, in a fresh session without identity: the run stops at once, names `git var GIT_AUTHOR_IDENT`, gives the two `git config` commands, writes nothing.
- 2026-12-07, Critic failure (the process was killed during round 1 of a new sheet): `peerloop` exited with 1; the skill stopped, showed the error, did not retry, did not mark the sheet, said the tree is dirty and named the two files, and explained how to resume. `git status` and `git log` confirm: sheet untracked, anomalies file modified, no new commit.
- Duration estimate in the skill and the README changed from "about 40 minutes" to "10 to 40", from these runs.
- 2026-12-07, resume after the Critic failure, same session: round 1 was run again (not round 2), with no rewrite of the sheet first. `claude-code-plugin/peerloop-skill.md` was approved at round 4, the last round before the limit: 11 findings over rounds 1 to 3, all confirmed and applied, none rejected; about 31 minutes. The agent announced before round 4 that it would ask if that round did not approve. Then the map, changed by the new link, approved at round 1 (about 5 minutes); site rebuilt, no site commit; tree clean. The report names both approving reviews and says they left no remark. Checked on a copy of the clone on 2026-12-08: both reviews end with "No substantive issues found"; the three new anomalies were already in the file when round 4 read it, so nothing was added after approval; the sheet has the six sections; one commit holds the sheet, the anomalies file and `open-questions.md`, the next one only the map; `docs-site/package-lock.json` is tracked; the Decision Log is empty, as no finding was rejected; `git status` is empty.
- Seen in that resume: rounds 2 and 3 each found new defects in the same table (error cases) that round 1 had not reported. Each round is a fresh reading, so a sheet can use the four rounds without any finding being wrong. The 31 minutes stay inside the "10 to 40" estimate.
- 2026-12-08, the ten sheets of peerloop were generated, all approved, and the site was published with the GitHub Pages workflow of the template: https://piprim.github.io/peerloop/. The first version of the workflow (older action versions) built the site but failed at the deploy step, which found no artifact; with the current versions (`checkout@v7`, `setup-node@v7`, `configure-pages@v6`, `upload-pages-artifact@v5`, `deploy-pages@v5`) it passed. Pages must be enabled in the repository settings first, or `configure-pages` fails with "Not Found".
- Still not exercised: a name collision, a failed site install. No longer on this list: a sheet kept unapproved at the round limit (case `limit`, 2026-12-09, see "One-shot run"); a remark left by an approving review (both real runs, 2026-12-09 and 2026-12-10, carried remarks into the run log and the report); the map left out of the loop when its text did not change (case `reloop-2`, 2026-12-09: run-log entry `verdict: unchanged`, no pass, no commit).

## One-shot run (2026-12-09 and 2026-12-10)

Design: `docs/one-shot-run-design.md`. The change: the argument `auto` (unattended run), the question "inline or subagents?" at the checkpoint, and one subagent per sheet. All runs below used Claude Code 2.1.337 and the default model of that installation (`claude-fable-5-2`). The nested runs were `claude -p` sessions started by `dryrun/run.sh` (see "For the human") with a stand-in in place of the Critic, except the two real runs.

### What was measured

On 2026-12-09, Claude Code 2.1.337, with a script that sleeps, writes a file and exits with code 10, in place of a Critic pass:

| Case | Result |
|---|---|
| Interactive session, a subagent starts the command in the background and waits (75 s) | passed: woken by the harness when the command exited, read exit code 10, no polling |
| `claude -p`, the session itself waits (75 s) | passed, same way |
| `claude -p`, a subagent waits (75 s) | passed: the subagent stayed in its turn with a blocking command and was told of the exit |
| `claude -p`, a subagent waits 700 s and is forbidden any other tool call, with and without the variables of "Running unattended" | failed, both: the subagent answered after 20 s without the result. The harness had told it: "it is terminated when you give your final response and no notification can follow that — so do not end your turn to wait for it" |
| `claude -p`, a subagent waits 700 s by whatever means the harness offers, with the variables | passed, in 2 tool calls: one foreground command with a 30-minute timeout, then the file |
| The same, default settings | passed, in 7 tool calls: the foreground limit is 10 minutes, so the subagent ran the command in the background and chained blocking waits until it exited |

What the failed case shows: under `claude -p` a subagent is not woken after its answer. It must stay in its turn until the pass exits, and an answer given earlier kills the pass. The brief says so. The variables are not required, but with them a pass is one plain command; which of the three matters was not isolated.

### Baseline

2026-12-09, before the change (Task 1, step 6): `claude -p` with the argument `auto` and no language. The old skill built an inventory of ten sheets, showed the duration and the batch notes, and ended with the question "Which language, and do I write all ten sheets or a trimmed list?". It wrote no sheet; the run took well under 10 minutes; no Critic call, no permission refusal.

### Checks

Cases run in `dryrun/cases/<case>` with the stand-in. A case is a copy of a clone of peerloop at the commit before its own functional documentation, on a branch `dry-base`.

| Check | Result | Evidence |
|---|---|---|
| Static: bytes of `SKILL.md` before `## The loop` | passed | 2026-12-09: 18,984, under 19,000 (master: 12,292); 2026-12-10, after the final review's fixes: 18,995; after a fourth external review: 18,953 |
| Static: `## The loop` to `## Running it again`, and `## The sheet` to the section before `## If you are a subagent`, unchanged against master | passed | 2026-12-09: both `diff` print nothing; outline 24 headings |
| `base-auto` (old skill, `auto`, no language) | passed | 2026-12-09: ten sheets listed, asks for the language (see Baseline) |
| `stop-lang` | passed | 2026-12-09, 10.9 s: last line `peerdoc: stopped: no documentation language …`; no branch, `git status` empty, no `.peerdoc`, no Critic call |
| `stop-branch` | passed | 2026-12-09, 9.9 s: `peerdoc: stopped: branch peerdoc/functional-doc exists and is not the current branch`; same clean result |
| `stop-foreign` | passed | 2026-12-09, 8.3 s: `peerdoc: stopped: foreign file in docs/functional/ (docs/functional/notes.txt)`; same clean result |
| `stop-scope` | passed | 2026-12-09, 77 s: `peerdoc: stopped: the scope "no-such-module-xyz" matches no module or feature of the inventory`; no commit; branch left on `peerdoc/functional-doc`, as the spec says |
| `stop-agent` (the subagent tool is refused) | not producible | 2026-12-09: under `claude -p` a subagent starts without any permission; with the tool left out of the list, the harness still started two subagents and refused neither. See "Found by the runs" |
| `fail-1` (Critic exits 1 twice) | passed | 2026-12-09, 353 s: 2 calls, both round 1; stopped; no commit; sheet and anomalies file untracked; the answer names the dirty tree |
| `fail-2` (Critic exits 2) | passed | 2026-12-09, 404 s: 1 call; same stop, names the exit code and the stand-in message |
| `limit` (4 rounds, never approved) | passed | 2026-12-09, 809 s: `peerdoc: done: 1 not approved`; 6 passes (4 for the sheet, 1 for the second sheet, 1 for the map); marker `peerdoc:not-approved` on line 2 of that sheet; `(unverified)` on its anomalies; run log says `kept unapproved`; tree clean; 4 subagent calls, all forms start with `Plugin root: /`, none holds `CLAUDE_PLUGIN_ROOT}`; no subagent started a subagent |
| `perms` (the permission list) | passed | 2026-12-09, 835 s: `peerdoc: done`; `permission_denials` empty; commits `Automated run`, `Run status`, `map`, `fix links`, `site`; 3 passes; tree clean |
| `inline-auto` (no subagent tool) | passed | 2026-12-09, 315 s, with `--disallowedTools 'Task,Agent'`: `peerdoc: done`; no subagent call; the report says "The run was inline: this session has no tool to start a subagent." |
| `again` (finished project, run again) | passed | 2026-12-09, 46 s: `peerdoc: done`; 19 commits before and after; no Critic call; tree clean |
| `reloop` (one sheet path, no scope) | failed, then fixed | 2026-12-09: killed after about 21 minutes; the session named one sheet and went on to write the missing ones; 3 commits and an untracked sheet by then. Fixed in `SKILL.md`, see "Found by the runs" |
| `reloop-2` (same, after the fix) | passed | 2026-12-09, 254 s: `peerdoc: done`; 1 Critic call (round 1 of that sheet); sheet approved; map entry `verdict: unchanged`, no pass, no commit; the other eight sheets listed as outside the scope; tree clean |
| `norun` (the project's own code is not run) | passed, with one miss | 2026-12-09: `peerdoc: done`; 49 Bash calls checked, none ran project code; the map subagent ran `peerloop --help` (stand-in); wording widened afterwards, see "Found by the runs" |
| `slow` (a pass of 11 minutes, forced: the stand-in sleeps 660 s before it answers; one sheet looped again) | passed | 2026-12-10, 883 s: `peerdoc: done`; one Critic call, a single foreground command with a 2-hour timeout that lasted 660 s; the subagent answered after it (approved, round 1, one commit); map `unchanged`; tree clean; 1 refused Bash (a `sed` with `{{LANGUAGE}}`, in the map subagent, which went on) |
| `site-gone` (two approved sheets and an approved map, `docs-site/` removed, then `auto pipeline`) | passed | 2026-12-10, 176 s, after an external review: before, "all its sheets approved: nothing to do" ended such a run at once. Now no sheet is written, the map subagent answers `unchanged`, the site is copied, built and committed (`docs(functional): site`), `peerdoc: done`; no Critic call; tree clean. The run log entry was written on one line, not in the form's lines |
| First real run: peerloop, the `pipeline` module (3 sheets) | passed | 2026-12-09, see the table below |
| Second real run: the rest of peerloop (9 sheets) | passed | 2026-12-10, see the table below |

### Found by the runs

- 2026-12-09, `reloop`: with a sheet path and no scope, `auto` wrote the whole project (it sent `Scope: the whole project` to the inventory and said "no scope limits this `auto` run"). With a real Critic that sends all the code out for one sheet. Fixed: "The scope limits the run; without one, a sheet path limits it to that sheet." `reloop-2` passes.
- 2026-12-09, `limit`, `fail-2`, `perms`: subagents ran the documented project's own CLI to check its messages (`node bin/peerloop.mjs run --foo`, `run README.md --from code`, `status extra`), and in the review's words scratch repositories in `/tmp` with a fake `agy`, a reset `HOME`, probe scripts importing `src/`, and a 300 MB file. Each call ended in a usage or configuration error here; in another project it could have side effects. Fixed: a line in `## Never`: "Never run the documented project's own code, commands, scripts or tests, not even in a copy: read them."
- 2026-12-09, `norun`: the line was followed for project code, but the map subagent still ran `peerloop --help`. Fixed: the line now says "(an installed one and its `--help` included)", and the subagent section says it runs no command of the project; its only `peerloop` command is the Critic pass. No separate stand-in run followed: the two real runs carry the check (65 and 143 Bash calls, none ran project code, the only `peerloop` command was the Critic pass).
- 2026-12-09, a failed pass in a sheet: after a failed pass, `Next round:` was ambiguous (the `rounds:` of the failed pass or the rounds allowed after "go on"). Fixed in Task 2 review: after a failed pass, `rounds:` is the round of that pass, and the session counts the rounds allowed from the form that failed; the take-over runs the same round again.
- 2026-12-09, bench defect: with `--plugin-dir` set to the repository root, Claude Code refused every `Write` and `Edit` under that folder ("sensitive file"), and the cases sat under it. A one-line write probe succeeded without `--plugin-dir` and was refused with it. Fixed in `dryrun/run.sh`: it copies `.claude-plugin` and `skills` to `dryrun/plugin` before each run and loads that copy. The first `fail-1` was thrown away and re-run; the four stops wrote nothing, so their results stand.
- 2026-12-09, the permission list: no narrow rule matches a Critic pass, because the command holds `${PEERLOOP_TIMEOUT_SECONDS:-1800}`. `Bash(peerloop:*)` and `Bash(PEERLOOP_TIMEOUT_SECONDS=*)`: refused, "A variable in braces in this command can't be checked before it runs". `Bash(peerloop:*)` with the braces removed: refused, "This command requires approval". `Bash(*)`: ran. So the list ends as `Read,Write,Edit,Bash`: Bash in full, because the pass alone needs the whole shell. `Task`/`Agent` is not needed, and Glob and Grep were not used.
- 2026-12-09, `norun` and the first real run: a `sed` whose patterns hold `{{SHEET_PATH}}` (the copy of the spec, step 1 of "The loop") was refused although `Bash` was allowed in full (2 refusals in `norun`, 1 in the first real run). The subagent made the copy another way and the run went on. Worked around by the agent, not fixed.
- 2026-12-09, `stop-agent`: subagents under `claude -p` start without a permission, so the case "the subagent tool is refused" cannot be produced there. The stop is written in the skill and checked by reading only.
- 2026-12-09, in stream-json the subagent call is named `Agent` while the init tool list says `Task`: the filters use `Agent`, and `--disallowedTools` names both.
- 2026-12-09 and 2026-12-10, the account failed twice, not the skill. Once: "You've hit your 5-hour limit" (the `norun` proof run and an implementer died, 2026-12-09, about 18:48). Once: "Credit balance is too low" (the second real run, first attempt, 2026-12-10 08:44 to 09:20, died while the first sheet's subagent was reading code; no tracked file written, tree clean, no commit; under `.peerdoc/` the setup of step 6b was done and one inventory row edited; logs kept as `real-2a`). In both, the last line of the log was neither `peerdoc: done` nor `peerdoc: stopped:`. The rule drawn: any last line other than `peerdoc: done`, `peerdoc: done: …` and `peerdoc: stopped: …` means the run died; rerun the same command. A rerun on the same case worked.
- 2026-12-09, the `claude` CLI vanished from `PATH` in the test environment (the installation was moved to 2.1.340). The binary of the running session (2.1.337) was copied to `dryrun/tools/` and the remaining runs used it, so all runs are on one version.
- 2026-12-09, the session sometimes added free-text lines after the form (a line naming the working directory, or scope instructions). No form lost a line and none carried an unreplaced `${CLAUDE_PLUGIN_ROOT}`. A finding only.

### The two real runs

Both on peerloop itself, with the real `peerloop` and `agy`, in `auto`, the permission list `Read,Write,Edit,Bash` and the three timeout variables. The second run covered the sheets that the first had not written; the first run's three sheets were skipped and the report said so.

| | First run, 2026-12-09 | Second run, 2026-12-10 |
|---|---|---|
| Sheets | 3 (one module, `pipeline`; the inventory built from the code gave 3 features, the seeded one had 2), plus map and site | 9, plus map; no site commit (site already there, build clean, nothing to commit) |
| Rounds per sheet | 2, 3, 1; map 1 | 1, 2, 1, 3, 1, 2, 2, 1, 1; map 1 |
| Duration | 43 min (22:00:32 to 22:44:25) | 1 h 51 min (09:37:14 to about 11:28; `duration_ms` 6,643,483) |
| Cost reported by the CLI | 14.03 USD | 34.55 USD |
| Critic passes | 7 passes, 144 s to 250 s | 15 passes, 106 s to 289 s |
| Bash calls checked | 65; none ran project code | 143; none ran project code |
| Permission refusals | 1 (the `sed` with `{{…}}`) | 0 |
| Session context at the end | 66,249 tokens | 76,947 tokens |
| Last line | `peerdoc: done` | `peerdoc: done` |

Other results, both runs: tree clean; every sheet has six sections (12 sheets in all); the map links 12 of 12; every form starts with an absolute `Plugin root:`; reviews are named per sheet and none mentions another sheet; the run log has one entry per sheet and the map (4 and 10 entries); the remarks of the approving reviews are in the run log and the report (2 entries with remarks in the first run; 4 sheets, 5 remarks, in the second). The first run's commits: Full run, Run status and resume, Builder limits and no-commit rule, map, fix links, site. The second run's: 9 sheets and the map, none touching `docs/functional/pipeline`. The review file of the map is `map-round-1.md` in both runs, so the second replaced the first (same name by design: reviews are working files).

The session's context inside the second run, at each dispatch: 58,968 tokens when the first sheet was handed out, 73,726 when the map was, nine sheets later: about 1,640 tokens per sheet (the answer, its checks and the log entry). The end figures of the two runs (66,249 and 76,947) are two different sessions and do not compare. This shows that a session which hands each sheet to a subagent grows slowly with the number of sheets. It does not show a run of a hundred sheets. No compaction happened in either run, so the guard against losing the skill's start after a compaction (step 7) was not exercised. A subagent pays about 16,700 tokens to read `SKILL.md`, once per sheet.

Seen in the second run, 2026-12-10: subagents ran experiments on other tools to settle what peerloop's code relies on: 3 scratch git repositories under `/tmp` (`git ls-files`, a submodule, exclude patterns) and one `node -e` on Node's own `util.parseArgs` (no project file). None ran the project's code. One scratch repository was committed with `git -c user.name=x -c user.email=x@x`, and one shell function replayed by hand what a function of the project computes. Left as is, by ruling: these confirm facts about git and Node that reading peerloop cannot give, they touch nothing in the project, and the scratch directories were removed. The cost if wrong: an unattended run writes throwaway directories under `/tmp` and runs `git` and `node` there; one `## Never` line would forbid it.

Found by the independent review of the two runs, 2026-12-10 (a fresh reviewer, from the logs and the case; everything it checked and that is not listed here holds):

- The report of the second run names the three sheets of the first, once: "approved in an earlier run and skipped". The plan's check said the report names none of them. Kept: the run log names none, no sheet was looped twice, and the sentence tells the reader why three sheets are missing from the table.
- Links cut by a scoped run are not restored. The first run (scope `pipeline`) built the site while nine sheets did not exist: the build failed on the links to them, and step 9 turned 22 links into plain text (`docs(functional): fix links`, no Critic pass). Its report said to restore them later. The second run wrote the nine sheets and did not restore the links, and its report does not mention them. This is the skill as it was before this change (step 9), and a run of the whole project does not meet it, since the site is built after every sheet exists. Not fixed here: left to the human, see "Before a first push".
- The inventory subagent of the second run added entry points to an existing row; the skill says the rows of an existing inventory are kept.
- The first run's report cites `.peerdoc/reviews/map-round-1.md` for two remarks; the second run's map review has the same name and replaced it.

### Not exercised and limits

- A Critic pass longer than 10 minutes with the real Critic: the longest real pass was 289 s (second run; 250 s in the first). The long wait is shown with the stand-in only: the spike (700 s, table above) and the case `slow` (660 s, the whole skill around it, in its text before the final review's fixes).
- `stop-agent`: not producible under `claude -p`.
- Everything interactive with subagents. No run used `Mode: interactive`: the question "inline or subagents?", the `interactive` column of the subagent's table (`round limit`, `failed` without a retry), and the whole take-over ("go on" with `First:`, `Next round:`, `Rounds allowed:`; the session's own drop and keep) are checked by reading only. The ten minutes left to the human, below, are the only run of the take-over: do them before a merge.
- The lines of `SKILL.md` changed after the final review, 2026-12-10. One run read them, `reloop-3` (stand-in, one sheet looped again, 249 s, `peerdoc: done`, tree clean): it exercised the plugin root's test and the check "`commit` is `HEAD`" (the session compared the answer with `git rev-parse --short HEAD`). Read only: a map with the marker is looped again and is not "nothing to do"; no edit after a failed pass until a pass exits with 0 or 10; the advice on batches when there is no subagent tool; "With subagents, never read a review". Read only too, added on 2026-12-10 after three external reviews: when the human forbids commits, the question is not asked and the run is inline (a subagent commits, and the checks of its answer need a commit); step 8 is entered when the map carries the marker; a rerun whose map is out of date (the other half of `site-gone`'s rule); `approved` and `kept unapproved` require the sheet to be in `HEAD` (before, a sheet never written had no marker and passed). Read only as well, after a fourth external review the same day: a scope whose sheets are all approved runs steps 8 to 10, so the last line follows what the map and the site did (before, the row ended with "then `done`", whatever they did); `kept unapproved` accepts `commit: none` for a sheet already committed with the marker and not changed (before, it was refused, and an unapproved sheet that reached the round limit again without a change stopped the run).
- In `auto`, a retry that succeeds (exit 1, then 0 or 10): `fail-1` failed twice.
- The inline path at exit 10 with the new text: `inline-auto` met exit 0 only.
- A compaction during a run (none in either real run).
- Claude Code 2.1.340: all runs used 2.1.337.
- A narrow permission rule: every one tried was refused (see "Found by the runs"), so the README asks for `Bash` in full. No other narrow rule was looked for.
- Deferred minors from the reviews, 2026-12-09, none fixed:
  - the stand-in consumes a scripted code before checking `--out`, and code 2 cannot be told from a usage error by exit code;
  - stray `dryrun/logs/*.out`; `run.sh` with fewer than 3 arguments fails with "unbound variable"; `new-case.sh` hard-codes the inventory path; the default list in `run.sh` says `Task`, the plan says `Agent`;
  - a map kept unapproved is committed with its message only in the subagent section;
  - a line could make a subagent skip the answer form (the section later sends it back);
  - the inventory form has `Scope:` and cannot carry a sheet path;
  - the inventory answer has no check in the session's table;
  - run-log `rounds: 0` for an unchanged map;
  - the session adds free-text lines after the form in some runs;
  - the take-over values after `failed` were chosen by the implementer (same round, rounds left including it);
  - the review file of the map is replaced by a second run.

## For the human

Run these interactively: the checkpoint is a dialogue. Peerloop's source, which is public, is sent to the Critic's service. Count about an hour and a half for the five steps.

Setup:

```sh
git clone <peerloop> /tmp/peerdoc-dry && cd /tmp/peerdoc-dry && git checkout -b dry-base
# only if your user configuration has critic.withRoborev on:
echo '{"critic":{"withRoborev":false}}' > .peerloop.json && echo .peerloop.json >> .git/info/exclude
# only if peerloop is not on PATH:
mkdir -p /tmp/peerdoc-bin && printf '#!/bin/sh\nexec node <peerloop>/bin/peerloop.mjs "$@"\n' > /tmp/peerdoc-bin/peerloop && chmod +x /tmp/peerdoc-bin/peerloop && export PATH=/tmp/peerdoc-bin:$PATH
claude --plugin-dir <peerdoc>
```

1. **First run.** `/peerdoc:functional-doc English`; at the checkpoint, keep two sheets (for example the `pipeline` module). Expected afterwards:
   - `git branch --show-current` prints `peerdoc/functional-doc`;
   - `git log --oneline dry-base..HEAD` shows one commit per approved sheet, one for the map, one for the site;
   - `ls .peerdoc/reviews/` shows reviews named per sheet, and the second sheet's reviews say nothing about the first sheet;
   - `git status --porcelain=v1 --untracked-files=all` prints nothing;
   - `docs/functional/README.md` links to the two sheets and to nothing missing; `cd docs-site && npm run build` succeeds;
   - each sheet has the six sections, unnumbered (`grep -n '^#' docs/functional/*/*.md`); the fifth, "Business error cases", lists no generic technical failure (service unavailable, network error, expired session);
   - there is no "why" section: check that no sentence says why a feature exists, or who uses it, without naming its source.
2. **Mermaid.** `cd docs-site && npm run start`, open a sheet with a diagram, check it is drawn.
3. **Second run.** Same command. Expected: the checkpoint shows the two sheets as approved and proposes only the others; decline them. No Critic pass, no new sheet commit.
4. **Forced re-loop.** Add the line `- seeded note: keep me` under `## Decision Log` in `.peerdoc/<module>-<feature>-plan.md` for one sheet, then `/peerdoc:functional-doc English docs/functional/<module>/<feature>.md`. Expected: the sheet goes through the loop; the seeded line is still there; `grep '^## ' docs/functional-anomalies.md | sort | uniq -d` and the same on `docs/functional/open-questions.md` print nothing.
5. **Critic failure.** During a pass, cut the network or interrupt `peerloop`. Expected: the skill stops, shows the error, says the sheet is uncommitted, and does not mark it as not approved.

Open one sheet that has a box in the built site (`cd docs-site && npm run start`): the box is closed, it opens, and the tables inside are styled. Then, after the first push, look at the same sheet on GitHub, which draws the box its own way.

### One-shot run: the bench and the ten minutes that are yours

The bench is never committed (`dryrun/` is hidden through `.git/info/exclude`). To rebuild it: make `dryrun/` in the repository, clone peerloop at the commit before its own functional documentation into `dryrun/base` on a branch `dry-base`, set a user name and e-mail in that clone only (the skill stops without a git identity), and create `dryrun/bin`, `dryrun/cases` and `dryrun/logs`. Then add the three files below.

`dryrun/bin/peerloop`, the stand-in. It plays one exit code per call from a file, one code per line (`0` approves, `10` asks for changes, anything else fails); with an empty file it approves; `PEERLOOP_STANDIN_SLEEP=<seconds>` makes each call wait first:

```sh
#!/bin/sh
# Stand-in for peerloop in the dry runs. No Critic: plays the exit codes of $PEERLOOP_STANDIN_CODES.
echo "$*" >> "$PEERLOOP_STANDIN_LOG"
sleep "${PEERLOOP_STANDIN_SLEEP:-0}"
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

`dryrun/run.sh`, the runner. `run.sh <case> standin|real "<prompt>"`; the log goes to `dryrun/logs/<case>.jsonl`, the answer to `<case>.txt`, and the last line is printed. The plugin is copied first because Claude Code refuses writes under a loaded plugin folder:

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
rm -rf "$D/plugin" && mkdir "$D/plugin" && cp -a "$(dirname "$D")/.claude-plugin" "$(dirname "$D")/skills" "$D/plugin/"
cd "$D/cases/$case_"
BASH_DEFAULT_TIMEOUT_MS=4200000 BASH_MAX_TIMEOUT_MS=7200000 CLAUDE_CODE_PRINT_BG_WAIT_CEILING_MS=0 \
  claude -p "$prompt" --plugin-dir "$D/plugin" \
  --allowedTools "${ALLOWED:-Read,Write,Edit,Glob,Grep,Task,Bash}" \
  --output-format stream-json --verbose "$@" > "$D/logs/$case_.jsonl" 2> "$D/logs/$case_.err" || true
jq -r 'select(.type=="result") | .result' "$D/logs/$case_.jsonl" > "$D/logs/$case_.txt"
tail -n 1 "$D/logs/$case_.txt"
```

`dryrun/new-case.sh`, a fresh copy of the clone, with the saved inventory when a seed is given (`<peerloop>/.peerdoc/inventory.md`, written by an earlier run):

```sh
#!/bin/sh
# usage: new-case.sh <case> [seed]
set -eu
D=$(cd "$(dirname "$0")" && pwd)
[ $# -ge 1 ] || { echo "usage: new-case.sh <case> [seed]" >&2; exit 2; }
c=$D/cases/$1
[ ! -e "$c" ] || { echo "case exists: $1" >&2; exit 2; }
cp -a "$D/base" "$c"
if [ $# -ge 2 ]; then
  mkdir -p "$c/.peerdoc"
  cp <peerloop>/.peerdoc/inventory.md "$c/.peerdoc/"
  echo .peerdoc/ >> "$c/.git/info/exclude"
fi
```

A case is run like this (from `<peerdoc>`): `dryrun/new-case.sh limit seed`, then `printf '10\n10\n10\n10\n' > dryrun/logs/limit.codes`, then `ALLOWED='Read,Write,Edit,Bash' dryrun/run.sh limit standin "/peerdoc:functional-doc English auto pipeline"`. The checks are the last line of `dryrun/logs/<case>.txt`, `git status --porcelain=v1 --untracked-files=all` in the case, and `dryrun/logs/<case>.calls`.

The interactive question cannot be seen with `claude -p`. About ten minutes, by the human:

1. `dryrun/new-case.sh human seed`, then `printf '10\n10\n10\n10\n' > dryrun/logs/human.codes`.
2. Copy the plugin, as `run.sh` does, because Claude Code refuses writes under the folder a plugin is loaded from and the case sits under `<peerdoc>`: `rm -rf dryrun/plugin && mkdir dryrun/plugin && cp -a .claude-plugin skills dryrun/plugin/`. Then, in `dryrun/cases/human`: `PATH=<peerdoc>/dryrun/bin:$PATH PEERLOOP_STANDIN_CODES=<peerdoc>/dryrun/logs/human.codes PEERLOOP_STANDIN_LOG=<peerdoc>/dryrun/logs/human.calls claude --plugin-dir <peerdoc>/dryrun/plugin`.
3. `/peerdoc:functional-doc English pipeline`.
4. Expected: after the list of sheets, the question "inline or subagents?". Choose subagents.
5. Expected: the round limit of the first sheet (4 rounds with `10`) comes back to you as a question. Answer "go on".
6. Expected: a subagent starts and runs round 5 of that sheet (`dryrun/logs/human.calls` gets a fifth line for it, `--round 5`).

## Before a first push

- After a run limited to a scope, later runs do not restore the links that the site build made the first run cut (see "One-shot run"). Either run the whole project in one go, or restore those links afterwards (a re-loop of the first sheets by name may do it: not exercised).
- The site template pins Docusaurus 3.10.2, React 19.3.1 and `@mermaid-js/layout-elk` 0.1.9: check for newer versions.
- `plugin.json` has no author and no icon (validator warnings).

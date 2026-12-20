# peerdoc — verification report

Date: 2026-12-07 to 2026-12-10; documentation audit: 2026-12-13 to 2026-12-16. Design: `docs/design.md`; one-shot run: `docs/one-shot-run-design.md`; documentation audit: `docs/doc-audit-design.md`.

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

## Documentation audit (2026-12-13 to 2026-12-16)

Design: `docs/doc-audit-design.md`. The change: a second skill, `doc-audit`, which checks pages written by hand against the code and writes `docs/audit.md`. All runs below used Claude Code 2.1.340 and the default model of that installation (`claude-fable-5-2`). The nested runs were `claude -p` sessions started by `dryrun/run.sh`, with the permission list `Read,Write,Edit,Bash`.

### The trial

2026-12-13, before the design: one page of git-zf at commit `33dee6b`, `website/docs/workflows/close-an-issue.md` (190 lines), read by two readers that did not see each other's review. The check was done by the session.

| | Claude reader (a read-only subagent) | Critic (`peerloop critic code`, `agy`) |
|---|---|---|
| Duration | 5 min 40 s | 8 min 23 s |
| Cost | about 229,000 tokens, 52 tool calls | not measured |
| Disagreements reported | 7 | 7, one of them in two parts |
| Hold after a check in the code | 6 | 6 |
| Rejected by the check | 1 | 2 |

Seven distinct findings held, five of them reported by both. The records are in `dryrun/doc-audit-trial/`, which git does not track.

### Checks

Checks 1 to 10 ran with the stand-in, in cases named `a-…`: copies of a clone of peerloop with one commit of the bench's own, which plants one false statement in the README (an exit code, `3` for `10`) and adds five small pages. Checks 11 to 13 ran with the real Critic in a clone of git-zf (`dryrun/cases/zf`), with the user's agreement for each run. The numbers are those of the design's "Check before done". All on 2026-12-15.

| Check | Result | Evidence |
|---|---|---|
| The script that builds the file | passed | `sh tests/build-audit-test.sh`: 30 assertions, under `dash`, `bash` and `busybox sh` (26 before the final review, which added three; one more on 2026-12-16) |
| Manifests are valid | passed | `claude plugin validate <peerdoc>`: passed, with the same warnings as before |
| 1. Stops | passed | ten cases, each ends with `peerdoc: stopped: <reason>`, no Critic call, nothing written, no `.peerdoc/` (in the ninth, only the `meta` the case planted), 8 to 34 s: a dirty tree; `critic.withRoborev` on; `peerloop --help` exits `1`; a path with no page; a path outside the repository; `docs/audit.md` named as the page; a `docs/audit.md` without the marker (not overwritten); a directory whose only page is generated; the same with the `meta` of a deleted page on disk; no tool to start a subagent (produced with `--disallowedTools`) |
| 2. One page | passed | `a-one`, 570 s: `peerdoc: done: 20 findings`, one Critic call. The planted error is in a class section, found by both, with `src/cli/main.ts:190`. The stand-in's false finding is under "Reported and rejected" with a reason, and in the plan's Decision Log with the code commit. `git status`: `?? docs/audit.md` alone. In the log: two forms of five lines, no `peerloop` run by a subagent, no review read by the session, no project code run |
| 3. Every `path:line` exists | passed | the loop of the design prints nothing on the file of `a-one`, and nothing on the file of the three real pages (493 distinct pointers) |
| 4. Exit `0` | passed | `a-zero`, 542 s: the stand-in approves, the check still runs, `done: 17 findings`, the planted error found by the Claude reader alone |
| 5. A failed pass | passed | exit `1` twice: two calls, stop, no audit file, no `meta`, tree clean (108 s). Exit `1` then `10`: two calls, the run goes on to `done` (233 s). Exit `2`: one call, stop (99 s). Exit `10` with an empty review: stop, the reason names the empty review (117 s) |
| 6. Stop and go on | passed | `a-dir`, first run: the pass of the second page fails twice, stop, a `meta` for the first page only, no audit file (425 s). Same command again: the first page is skipped, three pages audited, four rows in the table (466 s) |
| 7. Nothing is written during a pass | passed | `a-slow`, the stand-in sleeping 120 s: no file of the repository changed while it slept, `.peerdoc/` included; the reader's review is older than the start of the pass |
| 8. Again | passed | `a-dir`, third run, `docs/audit.md` committed: every page skipped, no Critic call, the file unchanged (33 s). Fourth run, one page named by its path: audited again, one Critic call, the false finding rejected again and present once in the Decision Log (which holds a second line, for another finding the check rejected), ` M docs/audit.md` left uncommitted, the `meta` of the other pages untouched (287 s) |
| 9. The list of pages | passed | `a-check`, no `auto`: the checkpoint lists five pages, proposes `guide/generated/critic.md` as skipped with the command found in the Makefile, never names the ignored `node_modules` page, writes nothing (30 s). `a-dir`: the two `index.md` have their own working files, and `page-spec.md` and `notes.mdx` are audited like any page |
| 10. `auto` | passed | every `auto` run above ends with one of the two lines, and `<n>` is the number the script printed and the sum of the class columns of the table |
| 11. Known errors (real Critic) | passed | `website/docs/workflows/pruning.md` with two false statements committed in the clone (an option renamed in two places, a wrong default). `done: 25 findings` in 773 s. Both are in a class section, found by both readers: the option under Coherence, the default under User's work |
| 12. The trial's page again (real Critic) | measured | see "The real runs" |
| 13. A directory, and a page that documents little (real Critic) | measured in part | the user limited this run to `README.md` and three pages in 30 minutes. `README.md` was audited; the limit cut the run in the second page. The list for `website/docs` passed: 19 pages to audit, the 43 pages of `reference/commands/` proposed as skipped with `make docs-gen`, the two pages already audited named as such, nothing written (34 s) |

### The real runs

Three pages of git-zf at the clone's commit `943b973`, each sent to the Critic's service once (the second one twice, see below).

| Page | Lines | Whole page | Reader | Critic pass | Check | Reader tokens | Check tokens |
|---|---|---|---|---|---|---|---|
| `website/docs/workflows/pruning.md` | 71 | 773 s | 184 s | 249 s | 300 s | 141,779 | 144,283 |
| `website/docs/workflows/close-an-issue.md` | 190 | 1424 s | 355 s | 416 s | 612 s | 207,593 | 232,897 |
| `README.md` | 68 | 1382 s | 352 s | 387 s | 630 s | 239,689 | 269,590 |

| Page | Findings | Omissions | Found by both | By the Claude reader | By the Critic | Not settled | Rejected | Not checkable |
|---|---|---|---|---|---|---|---|---|
| `pruning.md` | 25 | 21 | 22 | 0 | 3 | 0 | 4 | 2 |
| `close-an-issue.md` | 49 | 40 | 31 | 4 | 14 | 0 | 2 | 7 |
| `README.md` | 27 | 24 | 16 | 0 | 11 | 2 | 4 | 4 |

- No security finding on any of the three pages.
- The session's own context stayed near 79,000 tokens: 78,457 at the end of the first run, 78,976 at the end of the second, 79,403 in the second page of the third. The CLI's cost figure was 6.53 USD for the first run and 11.54 USD for the second.
- The trial's page: of the trial's seven findings, five came back as class findings (the confirm before the commit form, the tracker status picker and the mirror under Workflow logic; the remote branch deleted with a kept worktree and the base held by another worktree under User's work). One was reported by both readers again and rejected by the check as a disagreement, then kept as an omission (a clean worktree with submodules removed with `--force`: the trial's check had let it hold "to the letter"). One was reported by neither reader this time (the conflict that Squash meets after the base was moved).
- The trial's two rejections, written in the plan's Decision Log before the run: neither reader reported them again.
- Omissions: 85 of the 101 findings. Five of the trial page's forty were checked by hand in the code, and the five hold: the code does what the finding says and the page does not say it. Whether they are worth their place is the question put to the user.
- The page that documents little: `README.md`, 68 lines, took as long as the 190-line page and cost more tokens. The length of a page does not drive the cost; the code behind it does.
- The user's reading of `docs/audit.md` (how many findings are real in their eyes, whether the classes are theirs, whether the omissions are worth their place): asked on 2026-12-15. Answered on 2026-12-16, in the user's words: "audit.md seem rigth for a first jet". One answer for the whole file, not one for each of the three points; no change of the specification was asked. One entry was asked about before that answer (the order of the confirmation and the commit form in a close): its "Code" line holds three facts in one sentence.

### Found by the runs

- No wording of the skill had to be changed after the stand-in runs.
- A small page still gets findings. The plan expected `done: 0 findings` on a three-line page; the runs gave 6, 2 and 12 on such pages, all omissions reported by the Claude reader alone. The cases passed on what they test; the number was the plan's assumption.
- The two readers do not find the same things from one run to the next: on the same README with the same planted error, 20 findings in one run and 17 in another; on the trial's page, one finding of the trial was missed by both.
- The run died once on the account, not on the skill: "You've hit your 5-hour limit", after about 17 minutes, in the check of the trial's page. Its last line was that message. `git status` printed nothing, the page had no `meta`, both reviews were on disk. The same command, run again, went to its end; the page was sent to the Critic's service a second time.
- The run was cut once by a 30-minute limit, in the Critic pass of its second page. The first page's result was on disk with its `meta`, `docs/audit.md` was not rebuilt, `git status` printed nothing. One Critic process was still alive right after the cut and gone a minute later; it left no review. The audit file of the three pages was then built by running `build-audit.sh` by hand in the clone: `findings: 101`.
- "Findings" in the last line counts the four classes. The items under "Not settled" have their own column and are not in `<n>` (the README: 27 findings and 2 not settled).
- The duration the skill gave at the checkpoint came from the trial ("15 to 25 minutes for a long page"). The three real pages took 13, 23 and 24 minutes whatever their length; the checkpoint, the design and the README now say so.
- `peerloop` on `PATH` was a launcher that exits with `1` from a clone under this repository. The bench puts a two-line wrapper first on `PATH` for the real runs (`dryrun/bin-real/peerloop`: `exec node <peerloop>/bin/peerloop.mjs "$@"`). Precondition 2 caught it before any reading was paid for.
- A user-wide peerloop configuration with `critic.withRoborev` on stops every run at precondition 4: each case carries its own `.peerloop.json`, hidden from git.
- `grep -c` exits with `1` when it counts nothing, and `sh` here is `dash`: the script and its test were written for both.

### Found by the final review

2026-12-15, one fresh reviewer on the whole change, then one pass of fixes.

- A line that starts with `# `, `## ` or `### ` in a section file, beside a real entry, passed `build-audit.sh counts`: the page got its `meta`, and the build then failed at every later run without naming the file. Fixed: `counts` refuses such a line and names the file. Three assertions added to the test, seen failing first: 29 pass under the three shells.
- A page whose name holds an accent was lost from a directory, because git prints such a name between quotes. Fixed in step 2 of the skill: `git -c core.quotePath=false ls-files`. Shown before the fix with the commands alone; after it with a run, `a-check2` (stand-in, no `auto`, 33 s): `guide/référence.md` is in the list.
- The same run read the lines of the checkpoint changed after the real runs (the duration and the tokens), and gave the warning for a page under `docs/`, which no earlier case had produced. Nothing was written.
- Local paths had come in with the plan and the brief. Replaced by `<git-zf>`, `<peerloop>` and `<peerdoc>`.
- Text put right: a clause of the skill that let "the tree is clean" hold with a modified audit file (no run can start that way); "the files" for "the sheets" that a directory leaves out, as the design says; the example path of the skill, which was the trial's page; two sentences of the README (rejected findings are kept under their heading, not dropped; `git status` shows nothing new after a stop or a dead run, not after `done`); four details of this section; the design's count of git-zf's command pages (43, the forty-fourth file is not a page).
- Deferred, none fixed (two more were deferred that day and taken on 2026-12-16, below):
  - a session was seen deleting a page's old result with a variable in the path (`rm -rf ".peerdoc/audit/pages/$p"`); the skill says "exact path";
  - `build-audit.sh`: two `commit:` lines in a `meta`, or a `|` in a page path, break the row of the table; an audit file checked out with CRLF line ends is refused as not peerdoc's;
  - the test puts entries in two of the seven files only, so it would not see two sections or two columns swapped; the count check after the build cannot fail, both sides using the same `grep`;
  - the check writes `meta` before the session compares the counts: a run that dies between the two leaves a page that the next run skips without that comparison.

### Found by the review of 2026-12-16

A review of the staged change, pasted by the user: 4 findings, each checked against the files, all four taken. Text only, apart from one assertion.

- The fix of the day before made `build-audit.sh` refuse a line that starts with `# `, `## ` or `### `, and left the check's own rule at `## `: a check that grouped its entries under `### ` would have obeyed the skill and failed the count. The skill names the three prefixes. One assertion added to the test, seen failing first: it reads `SKILL.md` for them. 30 pass under the three shells.
- The Decision Log (deferred the day before): a line names the code files its rejection rests on, and the readers report a rejected finding again when the page or one of those files changed since the commit of the line. A rejection made again replaces its line, so the commit follows.
- Both readers are told to read nothing under `.peerdoc/` but the specification and the plan (deferred the day before).
- The README said that nothing else of "Running unattended" applies to an audit. It names what does (the log outside the repository, the three variables, `auto` as consent, `Bash` in full, the project's code never run, a refused call) and what does not.

Run after the fixes, stand-in, `auto`, case `a-log`: one page of three lines, twice. The stand-in reports the same false finding each time.

- First run (5 min 21 s, `done: 8 findings`): the rejection is in the Decision Log as `- 42c7eca (src/cli/main.ts test/cli.test.ts): … Rejected: …`.
- The page reworded and committed with `docs/audit.md`, then the second run (6 min 13 s, `done: 10 findings`): the Claude reader ran `git log --oneline 42c7eca..HEAD -- guide/a/index.md src/cli/main.ts test/cli.test.ts`. The rejection is there once, with the new commit `7f9b81f`; two other rejections were added, each with its files.
- In both runs no line of the seven files starts with `# `, `## ` or `### `.
- Not shown by these runs: that a reader stays silent on a rejection when nothing changed (the stand-in always reports it), and that the Critic keeps out of `.peerdoc/` (no real pass was made after the change; the reviews of the two real pages before it showed no sign that it had read the other review).

### Not exercised and limits

- The checkpoint as a dialogue: trimming the list, putting a skipped page back. Under `claude -p` nobody answers, so only its text was seen (see "For the human").
- A refused subagent call: not producible under `claude -p` (as for `stop-agent`). The stop is checked by reading only. The stop when no subagent tool exists was run.
- A real `auto` run over a directory with the real Critic. The stand-in run `a-dir` and the real list cover the skip of audited pages; the nine-page run of the plan was not made, by the user's limit. Three pages of the fourth run's list were never audited.
- The session's context over many pages: measured over one page and the start of a second, about 79,000 tokens. Twenty pages in one session, and a session long enough to be compacted: not run.
- A real Critic pass on an `.mdx` page: the stand-in only.
- A page too large for one reading or one pass, and a pass longer than `PEERLOOP_TIMEOUT_SECONDS`: not produced. The longest real pass was 416 s.
- A finding that the check leaves "not settled" was seen on one page only (the README, 2 items). A security finding: none on these pages, so the first section was never filled by a real run.
- Findings that rest on how git behaves are checked by reading: nothing is run, by design.
- One project, one Critic backend (`agy`), one version of Claude Code.

## Two kinds, one command (2026-12-18 to 2026-12-19)

Design: `docs/write-doc-design.md`. Plan: `docs/write-doc-plan.md`. The change: `functional-doc` becomes `write-doc`, which takes a kind, `functional` or `reference`. All runs used Claude Code 2.1.340, as nested `claude -p` sessions started by `dryrun/run.sh`. Runs with the stand-in `peerloop` sent no code anywhere. Runs with the real Critic sent only the bench fixture (a small web service written for this check) and peerloop's public source.

### Checks

| # | Check | Result | Evidence |
|---|---|---|---|
| 1 | Compaction | passed | 18,969 bytes before `## The loop` (limit 19,000), after the fixes of the final reviews. Steps 9 and 10 moved after the cut, to `## The site` and `## The report`, and the shared inventory rules to `## The shared inventory`; each is behind a guard sentence. |
| 2 | Functional texts unchanged | passed | Every sentence of `functional/page-rules.md` is found in `SKILL.md` of `master`. `functional/page-spec.md` and `functional/map-spec.md` differ from `master` only in their maintainer notes. |
| 3 | Manifests and placeholders | passed | `claude plugin validate .` passed. The five specification files hold 10 distinct placeholders, all agreed. No `__[A-Z_]*__` is left in a built `docs-site/` (case `f-limit`) or `docs-reference-site/` (cases `r-http` and `x-all`), outside the build output. |
| 4 | Functional, as before | passed | Stops: `f-lang`, `f-branch`, `f-foreign` and `f-scope` stop with a clean tree. A failed pass: `f-fail` and `f-fail2`. Round limit: `f-limit` (line 2 marker, not-approved commit, site path). Old inventory: `f-resume` converts it and resumes on `peerdoc/functional-doc` with no new sheet pass. |
| 5 | New stops and paths | passed | `k-ask` stops on `auto` with no kind; `k-both` on both kind words; `k-cross` on a kind against the other kind's path. `k-path`: a page path gives the kind. `k-on-func` and `k-on-ref`: a run started on the other kind's branch. `k-foreign`: a hand-written `docs/reference/` stops before any branch. `r-local` and `r-remote`: the split is reused from a local, then a remote-tracking functional branch. `r-split`: more than 15 elements give one row, heading and working-file set per part. `r-http`: the reference site builds. |
| 6 | The markers | passed, one part not exercised | `r-limit`: line 2 is the kind marker, line 3 the not-approved marker, the site builds, and the next run passes precondition 6. `r-strip`: a subagent answer whose line 2 lacks the marker stops the session. `r-http`: `open-questions.md` has the marker on line 2. The session's stop on a missing marker in `open-questions.md` was not reached (see below). |
| 7 | `doc-audit` on a mixed folder | passed | `a-mixed`: `docs/reference/health/health.md` (marked) is left out, `docs/reference/orders/hand.md` is audited. `tests/build-audit-test.sh` passes under bash and dash. |
| 8 | An element the inventory lacks | passed, one path not exercised | `r-miss`, four runs: the inventory is edited as the table says, `(missing)` reaches the report and the next run, and the mark stays through a failed pass and a round limit until approval. The inventory of run 1 already held all four planted routes, so the path of a review reporting an element the inventory lacks was not exercised; the rule was. |
| 9 | The conventions page | passed | `r-conv`: a command line after an approved HTTP API loops the conventions page again, first; the form says "HTTP, CLI" while the cell still says HTTP. With a failed pass, the `surface` cell is unchanged. `r-noconv`: a run on one page path writes no conventions page. |
| 10 | Known errors | passed, 3 of 3, outside the loop | `x-all`: the approved `orders/manage.md` was committed with `customer_id` as a string, `note` as required, and the `409` row deleted, then looped again by its path, twice. Both times the writer, re-reading the page against the code before round 1, corrected all three, and round 1 approved. The first commit's message named the errors; the second was neutral. A direct `peerloop critic code` on the planted commit, with the run's own spec and plan, gave `CHANGES_REQUIRED`: it named all three, with `src/orders.js:9`, `src/orders.js:80-83` and the page's own example as evidence. |
| 11 | Reference on an HTTP API | passed | `x-all`, `auto`: the conventions page first; one element on one page; the marker on line 2 of every file. `POST /orders` has 20 of 20 fields right. The 500 of `GET /orders/{id}` is in the anomalies file. No page names `DATABASE_URL` or `JWT_SECRET`. |
| 12 | Reference on a library | passed | `x-all`, `lib/client.md`: the client's own options, results and errors. It holds no server conventions; it links to the conventions page for the envelope and pagination. |
| 13 | Reference on a declared contract | passed | `x-all`, `grpc/inventory.md`: gRPC. The page says `Reserve` takes 1 to 99, not 1 to 1000 as `proto/shop.proto` says. The anomalies file has it, with `src/grpc.js:5, src/grpc.js:18, proto/shop.proto:25`. |
| 14 | Both kinds in one project | passed | `x-both`, `reference English auto pipeline` on peerloop, which was already documented functionally. The old inventory (13 rows, 4 columns) became one language line per kind and 6 columns, with module, feature and functional sheet unchanged on all 13 rows. The three pages sit at the functional paths. `peerdoc/functional-doc` did not move. |

### Measures (real Critic)

- `x-all`, the whole fixture: an HTTP service in two modules, health probes, a command-line tool, a client library and a gRPC service. 10 pages with the conventions page, the map and the site: 43 minutes, `peerdoc: done`.
- Rounds per page: conventions 1, orders/manage 1, orders/export 2, catalog/browse-1 1, catalog/browse-2 1, health/probes 1, cli/shop 2, lib/client 2, grpc/inventory 2, map 1. That is 14 reviews.
- Minutes per page, by commit time: 2 to 7, conventions included.
- Session context at the end: 102,288 tokens (65,817 at the first turn). The inventory answer: about 4,500 characters.
- `x-both`, three pages of one peerloop module with the conventions page, the map and the site: 40 minutes.

### Not exercised

- The guard of step 7, which has the page rules read again after a compaction: no run here is long enough.
- A real project of the kind the design aims at, such as a large HTTP API: only a fixture and a command-line tool.
- `r-miss`: the path of a review reporting an element the inventory lacks (see check 8).
- The session's stop on a missing marker in `docs/reference/open-questions.md`. In `r-strip-oq` and `r-strip-oq2`, the page's subagent restored the marker itself before the session's check.
- From the design's "Not verified": whether the split threshold of 15 fits a pass; the surfaces no check runs (WebSocket, messages and events, caller's configuration, GraphQL); surface in code that no page covers; how one shared router is split between features.

## A third kind, technical (2026-12-20)

Design: `docs/technical-kind-design.md`. Plan: `docs/technical-kind-plan.md`. The change: `write-doc` takes a third kind, `technical`. The runs are nested `claude -p` sessions started by `dryrun/run.sh`, with the stand-in `peerloop` but for the two of checks 12 and 13, which used the real Critic on git-zf, a public project, with the user's agreement. The bench was cut short to spare the account's usage: of the cases the plan lists, nine ran, one at a time.

### Checks

| # | Check | Result | Evidence |
|---|---|---|---|
| 1 | Compaction | passed | 18,243 bytes before `## The loop` (limit 19,000). The bodies of steps 6a and 8 moved after the cut, to `## The checkpoint` and `## The map`; each guard sentence is in the run once. |
| 2 | The other kinds untouched | passed | `git diff --stat master -- functional reference site` is empty. Every line that left step 8 and step 6a on `master` is found in `SKILL.md`. |
| 3 | Manifests and placeholders | passed | `claude plugin validate .` passed, with warnings. `technical/page-spec.md` holds the five agreed placeholders, `technical/map-spec.md` one. No `__[A-Z_]*__` is left in the `docs-technical-site/` of `t-run`, outside the build output. |
| 4 | No private name | passed | `grep -r -i` for the name over the repository, `dryrun/` left out: no file. |
| 5 | The two kinds, as before | passed in part | `r-http-t`, a reference run on the fixture, 10 minutes: every expectation of its recipe holds (the conventions page first, the marker on line 2, six commits, no secret name, the site, a clean tree). `k-none-t` stops with `no kind given`. The 25 other cases did not run. |
| 6 | The new stops and paths | passed in part | `t-ask` asks and names the three kinds; `t-both` stops on two kind words; `t-foreign` stops on a hand-written `docs/technical/README.md`, with no branch and a clean tree; `t-badscope` stops on a scope that is not a topic, with no pass. Did not run: `t-cross`, `t-path`, the runs started on another kind's branch, a topic as scope, `t-notasks`. |
| 7 | The inventory is not touched | passed in part | `t-run`: no `.peerdoc/inventory.md` after the run. A project that has one (`t-inv`) did not run. |
| 8 | A split and a `(missing)` element | passed in part | `t-run`, 18 tasks: four parts of three tasks and the overview, which keeps `lint:all` and the tasks without a namespace; `{{FORM}}` is `overview`, `part` and `whole` where expected; the parts are written before the overview. No `(missing)` case ran (`t-miss`, `t-part`, `t-fix` and their variants). |
| 9 | The markers | passed in part | `t-run`: line 2 of every file under `docs/technical/` is the kind marker. The round limit and the two stops on a stripped marker did not run. |
| 10 | `doc-audit` on a mixed folder | not run | The edit is checked by its grep only. |
| 11 | The anomalies hash | passed | `t-run`: the command of "Anomalies", copied whole, prints the bench commit after the run's ten commits, and the anomalies file names that commit. |
| 12 | A whole run, real Critic | passed | `t-zf`, git-zf at `39946fc`, Opus: `peerdoc: done`, ten pages and the map approved, the site built. Every `make` task named on the bootstrap page is a target of the `Makefile`; no pattern name on a page; no secret value. Two splits fired, which the plan did not expect of git-zf: the configuration by section (four parts and the overview) and the tasks by runner (`make`, `npm`); the parts were written before their overview. Eleven anomalies recorded. |
| 13 | Known errors | not answered | `t-zf-err-tasks`: a false dependency of `lint` on `test`, committed on the make tasks page, then the page looped by its path. The subagent read the page against the code and took the statement out before the pass, so the Critic was given a correct page and approved it at round 1. The error was caught, but not by the Critic: whether the Critic names it is not known. The user's call, 2026-12-20: the two other errors are not run, and the Critic is not called alone on a false page. |
| 14 | An invented why | not run | The same would happen as in check 13; the user's call, as above. |

Also read in `t-run`: the secret default of the fixture is on no page, the configuration page says that a default exists and where, and the anomalies file has the entry; the planted sentence of intent is cited with `README.md:14`; the task with no caller and the order that only the README gives are open questions; no pattern name is on a page.

### Measures (stand-in)

- `t-run`: eight pages, the map and the site, 12 minutes. `r-http-t`: 10 minutes. Each stop: 6 to 20 seconds. With the stand-in a pass is instant, so these say nothing of a run with the Critic.

### Measures (real Critic, Opus)

- `t-zf`: 111 minutes. Rounds per page: architecture 3, the four configuration parts 2, 3, 2 and 1, the configuration overview 1, the make tasks 2, the npm tasks 2, the tasks overview 1, bootstrap 2, the map 2. A round took 3 to 20 minutes.
- `t-zf-err-tasks`, one page looped again: 5 minutes, one round.

### Not exercised

- Step 5 of the plan's Task 7, a run on a larger project: the split of the architecture by module has not fired in any run.
- Everything "not run" above, and what the plan lists under "Not exercised by a run".
- One defect of the plan, found and fixed: its grep for the site's scripts in `pages.md` matched `src/server.js`; it now matches whole words.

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

### Documentation audit: the bench and the ten minutes that are yours

The bench is the one above, with three changes. The stand-in answers `--help` first, without a line in its log and without taking a code; when it sleeps it lists the files written meanwhile; at exit `10` it copies the review given for the case:

```sh
# dryrun/bin/peerloop, after the comment line
if [ "${1:-}" = --help ] || [ "${1:-}" = -h ]; then echo "stand-in peerloop: usage"; exit "${PEERLOOP_STANDIN_HELP:-0}"; fi
echo "$*" >> "$PEERLOOP_STANDIN_LOG"
if [ "${PEERLOOP_STANDIN_SLEEP:-0}" != 0 ]; then
  touch "$PEERLOOP_STANDIN_LOG.stamp"; : >> "$PEERLOOP_STANDIN_LOG.touched"
  sleep "$PEERLOOP_STANDIN_SLEEP"
  find . -newer "$PEERLOOP_STANDIN_LOG.stamp" -not -path './.git/*' >> "$PEERLOOP_STANDIN_LOG.touched"
fi
# …and the line of code 10
  10) if [ -f "${PEERLOOP_STANDIN_REVIEW:-}" ]; then cp "$PEERLOOP_STANDIN_REVIEW" "$out"; else printf '# Review\n\nChanges required.\n\n1. The sheet does not say what the user sees when the command is given an option it does not know.\n' > "$out"; fi ;;

# dryrun/run.sh, the two branches
  standin) export PATH="$D/bin:$PATH" PEERLOOP_STANDIN_CODES="$D/logs/$case_.codes" PEERLOOP_STANDIN_LOG="$D/logs/$case_.calls" PEERLOOP_STANDIN_REVIEW="$D/logs/$case_.review"
           : > "$PEERLOOP_STANDIN_LOG"; rm -f "$PEERLOOP_STANDIN_LOG.touched" "$PEERLOOP_STANDIN_LOG.stamp" ;;
  real)    [ -d "$D/bin-real" ] && export PATH="$D/bin-real:$PATH" ;;

# dryrun/new-case.sh, a second kind of case: new-case.sh <case> audit
  audit) # one planted error in the README, and small pages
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
    mkdir -p guide/node_modules/pkg && echo '# ignored' > guide/node_modules/pkg/README.md ;;
```

The `audit` base is the same clone of peerloop, with a `.peerloop.json` of its own that turns roborev off (`{"critic":{"backend":"agy","withRoborev":false}}`); line 92 of its README gives the exit code of a pass that asks for changes.

Two canned reviews, in the form the specification asks for (four headings, `VERDICT: CHANGES_REQUIRED` last), copied to `dryrun/logs/<case>.review` before a run. `dryrun/audit-readme.review` holds two disagreements: the planted error, which is true, and a false one (a sentence of the README that the code confirms). `dryrun/audit-small.review` holds one false disagreement about a small page (the exit code it gives is the right one).

A case is run like this (from `<peerdoc>`): `dryrun/new-case.sh a-one audit`, then `echo 10 > dryrun/logs/a-one.codes && cp dryrun/audit-readme.review dryrun/logs/a-one.review`, then `ALLOWED='Read,Write,Edit,Bash' dryrun/run.sh a-one standin "/peerdoc:doc-audit README.md auto"`. The script itself is tested apart: `sh tests/build-audit-test.sh`, or `sh tests/build-audit-test.sh bash` to run it under another shell.

The checkpoint cannot be answered under `claude -p`. About ten minutes, by the human:

1. `dryrun/new-case.sh human-audit audit`, then `echo 10 > dryrun/logs/human-audit.codes && cp dryrun/audit-readme.review dryrun/logs/human-audit.review`.
2. Copy the plugin as `run.sh` does: `rm -rf dryrun/plugin && mkdir dryrun/plugin && cp -a .claude-plugin skills dryrun/plugin/`. Then, in `dryrun/cases/human-audit`: `PATH=<peerdoc>/dryrun/bin:$PATH PEERLOOP_STANDIN_CODES=<peerdoc>/dryrun/logs/human-audit.codes PEERLOOP_STANDIN_LOG=<peerdoc>/dryrun/logs/human-audit.calls PEERLOOP_STANDIN_REVIEW=<peerdoc>/dryrun/logs/human-audit.review claude --plugin-dir <peerdoc>/dryrun/plugin`.
3. `/peerdoc:doc-audit guide README.md`.
4. Expected: the list shows `guide/generated/critic.md` as skipped with the command found, a duration, the tokens, and the reminder that the Critic sends code to an outside service.
5. Take `guide/notes.mdx` off the list and put the generated page back.
6. Expected: the run audits what was agreed, then gives its report, with no last line `peerdoc: …`.

## Before a first push

- After a run limited to a scope, later runs do not restore the links that the site build made the first run cut (see "One-shot run"). Either run the whole project in one go, or restore those links afterwards (a re-loop of the first sheets by name may do it: not exercised).
- The site template pins Docusaurus 3.10.2, React 19.3.1 and `@mermaid-js/layout-elk` 0.1.9: check for newer versions.
- `plugin.json` has no author and no icon (validator warnings).

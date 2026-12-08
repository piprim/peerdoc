# peerdoc — verification report

Date: 2026-12-07 and 2026-12-08. Design: `docs/design.md`.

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
- Still not exercised: a remark left by an approving review (the rule exists, both approving reviews of the resume were empty), the map left out of the loop when its text did not change, a sheet kept unapproved at the round limit, a name collision, a failed site install.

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

## Before a first push

- The site template pins Docusaurus 3.10.2, React 19.3.1 and `@mermaid-js/layout-elk` 0.1.9: check for newer versions.
- `plugin.json` has no author and no icon (validator warnings).

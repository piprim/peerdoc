---
name: doc-audit
description: Use when asked to check, verify or audit existing hand-written documentation pages of the current project against its code, and to list where a page and the code disagree or what a page leaves out.
---

# Documentation audit: existing pages checked against the code

You check documentation pages that already exist against the code of the current project. Each page is read by two independent readers: a Claude subagent, and the Critic, another model run read-only by the `peerloop` CLI. A third agent then checks each of their findings in the code. You edit neither the pages nor the code: the result is one file, `docs/audit.md`, with the findings sorted by what is at stake.

Files that come with this skill, in `${CLAUDE_PLUGIN_ROOT}/skills/doc-audit/`:

- `page-spec.md`: the specification both readers get.
- `build-audit.sh`: lists the pages that have a result, counts the entries of a page, builds the audit file.

## Arguments

```
/peerdoc:doc-audit website/docs/guides/install.md
/peerdoc:doc-audit website/docs
/peerdoc:doc-audit website/docs README.md auto
```

- One or more paths, each a page or a directory. At least one is required.
- The word `auto` on its own: nobody is there, and the code sent to the Critic's service is accepted. See "Unattended (auto)". A path that contains the word is a path.

## What you write

```
docs/audit.md        for developers: the findings. Not committed by you.
.peerdoc/audit/      working files, excluded from git
```

Nothing else. No branch, no commit, and no change to a tracked file, with one exception: once the human has committed `docs/audit.md`, a later run writes it again in place and leaves the change uncommitted. `docs/audit.md` is never one of the pages to audit.

The working files. A page is known by its path, and the folders mirror the repository:

```
.peerdoc/audit/specs/<page path>              the specification given to both readers
.peerdoc/audit/plans/<page path>              entry points, source areas, Decision Log
.peerdoc/audit/reviews/<page path>.reader.md  the Claude reader's review
.peerdoc/audit/reviews/<page path>.critic.md  the Critic's review
.peerdoc/audit/pages/<page path>/             the checked result: seven section files and `meta`
.peerdoc/audit/audit.md                       the audit file, before it is copied to docs/
.peerdoc/audit/run-log.md
```

Every path is quoted in every command: a page path may hold a space.

## Never

- Never edit an audited page, the code, or any tracked file but `docs/audit.md`.
- Never commit, never create or switch a branch, never push.
- Never edit the user's peerloop configuration. Never download or install peerloop.
- Never copy a secret value (key, token, password) into any file. Name where it is.
- Never call a page error-free. No finding means two independent readers found nothing.
- Never report a finding that was not checked in the code by an agent that did not report it.
- Never write which side is wrong without evidence from the repository.
- Never run the audited project's own code, commands (an installed one and its `--help` included), scripts or tests, not even in a copy: read them. When the audited project is peerloop itself, the session's two calls, `peerloop --help` in the preconditions and the Critic pass, are still made: they are this skill's tools, and they settle no finding. A subagent runs no `peerloop` command in any case.
- Never run an experiment to settle a finding, not even on another tool in a scratch directory. What reading cannot settle goes to "Not settled".

## Unattended (auto)

With `auto`, nothing is asked:

| Interactive | With `auto` |
|---|---|
| Checkpoint | skipped. Every page of the list is audited, the generated ones left out |
| No tool to start a subagent | stop, as in an interactive run |
| The call to start a subagent is refused | stop, say which permission is missing |

Every other stop is the same in both modes. A stop writes nothing more, and the working tree is as the run found it: nothing tracked is written before the last step.

After the report of step 7, or after the reason of a stop, one last line:

```text
peerdoc: done: <n> findings
peerdoc: stopped: <reason>
```

Plain text, no Markdown around it, nothing after it. `<n>` is the number `build-audit.sh` printed in step 6: the entries of the four class sections of the audit file, pages of earlier runs included. It may be `0`. An interactive run does not print this line.

## The run

Steps 1 to 3 write nothing, in the project or in `.git/`.

### 1. Preconditions

Stop, and say which one failed, unless all of these hold:

1. The directory is a git repository with at least one commit, and it is the root of that repository (`git rev-parse --show-toplevel`). Every path below is relative to it; if you are in a sub-directory, stop and say so.
2. `peerloop` and `agy` are on `PATH` (`command -v peerloop agy`), and `peerloop --help` exits with `0`: a launcher that cannot start is found here, before a reader is paid for. If `peerloop` is missing, say that the peerloop CLI must be installed on `PATH`, and that the peerloop plugin alone does not provide it.
3. The working tree is clean. Check with exactly `git status --porcelain=v1 --untracked-files=all`, so that the user's git configuration cannot hide untracked files. It must print nothing.
4. The effective `critic.withRoborev` is not `true`. Read `.peerloop.json` at the project root: if it has the key `critic.withRoborev`, that value decides, and `false` is a valid value. Otherwise read `~/.config/peerloop/config.json`. Otherwise it is `false`. With it on, the Critic would not check the page against its specification.
5. A tool to start a subagent exists. Without one the audit has neither its second reader nor its independent check.
6. `docs/audit.md`, if it exists, has `<!-- peerdoc:audit -->` on its line 2 (`sed -n 2p docs/audit.md`). Otherwise it is someone else's file: say so, and never overwrite it.

A `docs/audit.md` left uncommitted by an earlier run fails number 3 like any other file: tell the human to commit it, or to take it out of the repository. The tree must be clean because a changed or untracked file is sent to the Critic's service and read before the page.

### 2. The pages

Turn the paths into a list of pages:

- Every path must be inside the repository. One that is not, or that leads out of it through `..` or a link: stop.
- A file is a page if git tracks it and its name ends in `.md` or `.mdx`.
- A directory means the pages git tracks under it (`git -c core.quotePath=false ls-files -- "<directory>"`, so that a name with an accent is listed as it is). Ignored and untracked files are never read.
- A path that gives no page: stop and name it.
- A page reached twice is audited once. Named as a path of its own, it counts as named even when a directory also reaches it.
- `docs/audit.md`, the files `write-doc` wrote under `docs/functional/`, the files under `docs/reference/` whose line 2 is `<!-- peerdoc:reference -->` and the files under `docs/technical/` whose line 2 is `<!-- peerdoc:technical -->` are left out of a directory. A hand-written page under `docs/reference/` or `docs/technical/` is audited like any page. A sheet named as a path of its own is audited. `docs/audit.md` named as a path of its own gives no page: stop.

**Generated pages.** A page does not say that it is generated. Look for a generator: a command in a Makefile, a script, a package manifest or a CI file that writes into a directory you were given or a subdirectory of it, or a "generated" notice in the files. Read these files; run nothing. The pages a generator writes are proposed as skipped, with the command found; in `auto` they are skipped. This is for pages reached through a directory: a generated page named as a path of its own is audited.

Sort the list by path (`LC_ALL=C sort`). The pages are audited in that order.

**The code commit**, once for the run: the latest commit that touches anything but the audit file.

```sh
git log -1 --format=%h -- ':/' ':(top,exclude)docs/audit.md'
```

If that prints nothing, `git rev-parse --short HEAD`.

**Already audited.** A page reached through a directory is skipped when its result is of this code commit: `grep -qxF "commit: <code commit>" ".peerdoc/audit/pages/<page path>/meta"` succeeds. A page named as a path of its own is audited whatever its state.

### 3. Checkpoint (not in `auto`)

Show the human:

- the pages to audit, the pages skipped as generated with the command found, and the pages already audited at this code commit;
- a rough duration: 15 to 25 minutes a page, short or long, one page at a time (measured on three pages of 70 to 190 lines: 13, 23 and 24 minutes; the reader 3 to 6, the Critic pass 4 to 7, the check 5 to 11). If `.peerdoc/audit/` holds results of earlier runs of this project, say how many pages they covered;
- the cost in tokens on those pages: 140,000 to 240,000 for the Claude reader, and as much again for the check;
- that the Critic sends the code it reads to an outside service;
- when a page to audit is under `docs/`: that the audit file will sit beside pages that are probably published, and may hold security findings.

Wait for their agreement. They may trim the list or put a skipped page back.

### 4. Setup

In this order:

1. `test -f "${CLAUDE_PLUGIN_ROOT}/skills/doc-audit/build-audit.sh"`. If it fails, the plugin root is wrong: stop.
2. Nothing to do: if no page is left to audit and `sh "${CLAUDE_PLUGIN_ROOT}/skills/doc-audit/build-audit.sh" list` prints nothing, stop and say so. Nothing was written.
3. Add the line `.peerdoc/` to git's local exclude file if it is not there (`git rev-parse --git-path info/exclude` gives the file).
4. `mkdir -p .peerdoc/audit`, then empty the run log: `: > .peerdoc/audit/run-log.md`.

### 5. Each page

One page at a time, in the order of the list, in three steps, never two things at once. While a subagent works or a pass runs, touch nothing in the working tree. Never read a review or a section file: you only check that they exist, that those which must hold something are not empty, and you count their entries with the script.

If "The subagents" below is not in front of you word for word (a long session may have lost it), read that section again from this file before the next subagent.

Before step a, delete what an earlier audit of this page left, each by its exact path. The specification and the plan stay.

```sh
rm -rf ".peerdoc/audit/pages/<page path>"
rm -f ".peerdoc/audit/reviews/<page path>.reader.md" ".peerdoc/audit/reviews/<page path>.critic.md"
```

**a. The Claude reader.** Start a subagent with `Role: read` (see "The subagents"). Wait for its answer, then check it.

**b. The Critic pass.** You run it, in the foreground or with the longest timeout you have, round 1 always:

```sh
PEERLOOP_TIMEOUT_SECONDS="${PEERLOOP_TIMEOUT_SECONDS:-1800}" peerloop critic code \
  --spec ".peerdoc/audit/specs/<page path>" --plan ".peerdoc/audit/plans/<page path>" --round 1 \
  --out ".peerdoc/audit/reviews/<page path>.critic.md"
```

Exit `0` and exit `10` are both normal: the check reads the review either way. Exit `1`: run the same pass once more, once per page, in both modes. A second `1`, or any other code: stop, and show the error.

**c. The check.** Start a fresh subagent with `Role: check`. Wait for its answer, then check it.

A stop: no next page, and `docs/audit.md` is left as it was. Say which pages have their result: the same command, run again, skips them if they were reached through a directory.

### 6. The audit file

After the last page, and only then: written earlier, `docs/audit.md` would be sent to the Critic with the next page.

```sh
sh "${CLAUDE_PLUGIN_ROOT}/skills/doc-audit/build-audit.sh"
```

It builds the file from every page that has a result, those of earlier runs included, checks it, and copies it to `docs/audit.md`. Exit `0`: its last line is `findings: <n>`. Any other exit: stop, with its message; `docs/audit.md` is untouched. No agent writes or edits the audit file.

Then `git status --porcelain=v1 --untracked-files=all` must list `docs/audit.md` or nothing.

It runs at the end of every run that was not stopped, even when every page was skipped: the same results give the same file.

### 7. Report

Built from `.peerdoc/audit/run-log.md` and the list of step 2. Tell the human:

- the number of findings by class, the number not settled, and the pages with none;
- the pages skipped, and why (generated, with the command found; already audited);
- that `docs/audit.md` is not committed; that it may hold security findings with exact code pointers, and must be read before it is committed; that a committed `docs/audit.md` is published with the site if the project publishes `docs/`, and that unfixed security findings should not go to a shared or public repository;
- that no finding on a page means two independent readers found nothing, not that the page is free of errors, and that the two readers do not find the same things every time;
- that nothing was run: every finding rests on reading the code;
- that a new run needs a clean tree: commit `docs/audit.md`, or take it out of the repository. Moving it elsewhere inside the repository leaves the tree dirty.

In `auto`, the last line follows.

## The subagents

For the session.

**The plugin root** is an absolute path. If it still starts with `$`, resolve it in the shell.

**The form.** These five lines, values only, and nothing else: no summary of the page, no advice.

```text
Plugin root: ${CLAUDE_PLUGIN_ROOT}
Read skills/doc-audit/SKILL.md under that root, all of it, then do what its section "If you are a subagent" says.
Role: <read | check>
Page: <page path>
Code commit: <hash>
```

**The answers**, and nothing more:

```text
page: <page path>
verdict: read | failed
note: <one line: the error, or nothing>
```

```text
page: <page path>
verdict: checked | failed
counts: security <n>, work <n>, workflow <n>, coherence <n>, not settled <n>, not checkable <n>, rejected <n>
note:
```

**What you check**, before anything else. "The tree is clean" is `git status --porcelain=v1 --untracked-files=all` printing nothing.

| After | Must hold |
|---|---|
| the answer `read` | the tree is clean; `test -s` succeeds on `.peerdoc/audit/specs/<page path>`, `.peerdoc/audit/plans/<page path>` and `.peerdoc/audit/reviews/<page path>.reader.md` |
| the pass, exit `0` or `10` | the tree is clean; `test -s ".peerdoc/audit/reviews/<page path>.critic.md"` |
| the answer `checked` | the tree is clean; `test -s ".peerdoc/audit/pages/<page path>/meta"`; `sh "${CLAUDE_PLUGIN_ROOT}/skills/doc-audit/build-audit.sh" counts "<page path>"` exits with `0` and prints the text of the answer's `counts:` line |
| `failed`, no answer, another form, a line above that does not hold | `rm -rf ".peerdoc/audit/pages/<page path>"`, then stop and say what did not hold |

`counts` also fails when one of the seven section files is missing or not in its form: that is a line that does not hold.

**The run log.** Each page that passes: append the lines `page:` and `counts:` of its answer to `.peerdoc/audit/run-log.md`, then a blank line.

## Running it again

- A page reached through a directory and already audited at the current code commit is skipped: the tree is clean, so neither the page nor the code changed. This is what lets a stopped run go on with the same command. Committing `docs/audit.md` does not move the code commit.
- A page named as a path of its own is audited again whatever its state.
- A page audited again replaces its files; its plan keeps the Decision Log. A finding of the earlier audit that neither reader reports this time is gone.
- `docs/audit.md` is rebuilt from every result under `.peerdoc/audit/pages/`. If `.peerdoc/` was deleted, the pages of earlier runs are no longer in it: the table at its top says which pages it covers.

## If you are a subagent

This section is for an agent started by the session that runs this skill, with a form whose first line is `Plugin root:`. The session itself skips it.

- `${CLAUDE_PLUGIN_ROOT}` is not set for you. The files of the skill are under the plugin root of your form, in `skills/doc-audit/`.
- Every rule of this skill applies to you, "Never" first. You do one thing, named by `Role:`, for the page of your form, and nothing else. No subagent of your own.
- You write only under `.peerdoc/audit/`, and only the files your role names.
- You run no command of the audited project, and no `peerloop` command at all. You read the code; you run nothing to settle a finding.
- You ask the human nothing. If you cannot do your role, answer `failed` with the reason in `note:`.
- Your answer is the form of "The subagents", "The answers", for your role, and nothing more.

Your paths all follow from the page path of your form: they are the list of "What you write".

### Role: read

You are the Claude reader of one page.

1. Read `page-spec.md` and write `.peerdoc/audit/specs/<page path>`: the same text with `{{PAGE_PATH}}` replaced by the page path, everywhere. Do it by reading the template and writing the copy, not with `sed`.
2. If `.peerdoc/audit/plans/<page path>` exists, read its `## Decision Log` before anything else. A finding rejected there is not reported again, unless the page or the code files its line names changed since the commit the line gives (`git log --oneline <that commit>..HEAD -- "<page path>" <those files>` prints something).
3. Read the page in full and check it against the code, as the specification says: statement by statement, tables row by row.
4. Write your review to `.peerdoc/audit/reviews/<page path>.reader.md`, in the form the section "Review" of the specification asks for: the four headings, one item per line, the verdict line last.
5. Write `.peerdoc/audit/plans/<page path>` in this layout:

   ```markdown
   # Audit plan: <page path>

   ## Entry points

   ## Source areas

   ## Decision Log
   ```

   Entry points: what the page names (commands, options, configuration keys, screens). Source areas: each directory or package you read, with its main files. List every area you read, not only those where you found something. If the plan exists, refresh these two sections and keep the Decision Log as it is. The plan holds no finding and no hint of one: the Critic must not be told what to look for.
6. Answer, with `verdict: read`.

### Role: check

You check what the two readers reported. You did not read the page before, and you take neither review on trust.

1. Read `.peerdoc/audit/reviews/<page path>.reader.md` and `.peerdoc/audit/reviews/<page path>.critic.md`, whatever their form, and merge them into one list. The same finding reported by both is one finding, found by both. The two "Not checkable" lists become one, without repeats; a statement that one reader lists there and the other reports as a finding is taken as the finding. A review with no item gives no finding.
2. Check each in the code: the disagreements, the omissions, and the readers' "Not settled" items. Open the file at the `path:line` given and read around it. Three outcomes, and no item leaves the list without one:
   - **holds**: the code does what the review says, in the situation it names. For an omission: the page documents that entry point and does not mention the behaviour.
   - **rejected**: the code does not do that, or the page is true under a reasonable reading of its words and the code agrees with that reading.
   - **not settled**: reading the code can neither confirm nor refute it, for instance because it turns on how another tool behaves. Say what would settle it.
3. For each finding that holds, write it as "A finding" says. A reader's "Not settled" item that holds is a disagreement or an omission like any other, found by that reader.
4. Write the seven files of `.peerdoc/audit/pages/<page path>/`, all seven, as "The files of a page" says.
5. Bring the `## Decision Log` of the plan up to date. One line per rejected finding:

   ```markdown
   - <code commit> (<code files>): <the finding in one line>. Rejected: <reason>.
   ```

   The code commit is the one of your form. The code files are the ones you read to reject it, as paths from the repository root, separated by spaces: the readers report it again only if one of them, or the page, changes. No second line for a rejection that is already there: its line is replaced, with this commit and these files. Remove the line of a finding rejected earlier that holds now. A finding that is not settled is not written there: it must be free to come back. Change nothing else in the plan.
6. Write `.peerdoc/audit/pages/<page path>/meta` last, these three lines, the date from `date +%F`:

   ```text
   page: <page path>
   commit: <code commit>
   date: <YYYY-MM-DD>
   ```

   Then answer, with `verdict: checked` and the number of entries you wrote in each file. Count them yourself; do not run `build-audit.sh`.

### A finding

```markdown
#### Delete: no confirmation is asked with --force

- **Kind:** disagreement
- **Page** (line 32): "Every deletion asks for a confirmation first."
- **Code:** with `--force` the question is not asked (`src/commands/delete.ts:41`) and the files are removed at once (`src/commands/delete.ts:58-63`).
- **They differ when:** `--force` is given.
- **Intent:** nothing in the repository says which side is meant.
- **Hint:** page side, limit the sentence to a deletion without `--force`. Code side, ask even with `--force`.
- **Found by:** the Claude reader
- **Checked:** read, not run
```

- The heading: what is at issue, in a few words.
- **Kind:** `disagreement` or `omission`. An omission has no quote: its line is `- **Page:** section "<heading>"`, the section of the page where a reader would look for it, and it has no "They differ when" line.
- **Code:** what the code does, with plain `path:line` pointers relative to the repository root. No link.
- **Intent:** the evidence in the repository of which side is meant: a code comment, a test, a commit message, another page. When there is none, the line says so. Never write which side is wrong without it.
- **Hint:** what would change on each side. When the intent line names a side, the hint may give that side only. A direction, never a patch.
- **Found by:** `the Critic`, `the Claude reader`, or `both`.
- **Checked:** `read, not run`, always: nothing is run.

The class decides the file. One class, the first that fits. It answers: what does someone risk who trusts this passage, or who does not know what the page leaves out?

| Class | File | The risk |
|---|---|---|
| Security | `security.md` | a secret exposed; a check on who may do something passed around (a signature, an approval, a right); something run that was not meant to be |
| User's work | `work.md` | commits, branches, files or records lost, overwritten, or left in a state that needs repair by hand |
| Workflow logic | `workflow.md` | a step runs, is skipped, or ends in another state than the one described: another order, another status recorded, a success reported for something not done |
| Coherence | `coherence.md` | anything else: the page and the code differ, or the page is silent, and none of the three above follows |

### The files of a page

In `.peerdoc/audit/pages/<page path>/`. In the audit file they sit under the sections Security, User's work, Workflow logic, Coherence, Not settled, Not checkable, and Reported and rejected.

| File | Holds | One entry |
|---|---|---|
| `security.md`, `work.md`, `workflow.md`, `coherence.md` | the findings of that class, the disagreements first, then the omissions | a `#### ` heading and its lines, a blank line between two findings |
| `not-settled.md` | what could not be settled | `- <what was reported or suspected> (<path:line>). Reported by: <who>. Read: <what you read>. Would settle it: <what>.` |
| `not-checkable.md` | the statements listed as not checkable | `- "<quote>"` |
| `rejected.md` | what a reader reported and the code does not confirm | `- <what was reported> (<path:line>). Reported by: <who>. Rejected: <reason>.` |

The session counts the entries: the lines that start with `#### ` in the first four files, the lines that start with `- ` in the three others. So:

- A class file has `#### ` headings for findings only, and each finding has one line that starts with `- **Kind:**`, and only one.
- In the three others, an entry is one line that starts with `- `. If it must continue, the next lines are indented.
- A quote stays on the line of its entry. A quote of several lines is cut to its first words, with "…".
- No line of any of the seven files starts with `# `, `## ` or `### `: the audit file would read it as a heading, and the session refuses the page. No sub-heading to group entries; `#### ` is for the heading of a finding, in the four class files.
- A section with nothing is a file of 0 bytes: no `None.`, no blank line. All seven files exist.

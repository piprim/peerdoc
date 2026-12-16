# Auditing existing documentation against the code — design

Date: 2026-12-13, revised 2026-12-15. Status: implemented on 2026-12-15 (checks and measures: [verification-report.md](verification-report.md), "Documentation audit"); approved by the user on 2026-12-15, after a builder check and one external review; revised the same day after three more external reviews, the last one of the plan, which changed none of the user's decisions (see "Review log"). Size: a project. Brief: [doc-audit-brief.md](doc-audit-brief.md). "My call" marks a choice the user did not make; everything else was decided with them or comes from the trial.

## Intent

peerdoc can only check what it wrote. A project whose documentation was written by hand gets a second, parallel set of pages and no check of the first.

The case: git-zf, a Go command-line tool with about 20 hand-written pages for developers. They are task-first, full of commands and of "why" that only the author knows, and peerdoc's sheets would serve that reader worse. What the pages lack is a check of their claims against the code.

The user is the author of such pages. They want a list of findings to act on in separate work, ranked by what is at stake: security first, then the user's work, then the logic of the workflow, then plain agreement between page and code. Each finding carries a hint to fix. So a page is read as a statement of intent, not only as text to keep true: a finding where the code is the wrong side is the most valuable one.

## Evidence this rests on

One trial, 2026-12-13, on one page of git-zf at commit `33dee6b`, in a throwaway clone: `website/docs/workflows/close-an-issue.md`, 190 lines, three commands, about 3,500 lines of code behind it in `cmd/` alone. The page was last edited on 2026-11-27, and 11 later commits had changed the code behind it without touching it.

Two readers were given the same draft specification and the same plan. Neither saw the other's review.

| | Claude reader (a read-only subagent) | Critic (`peerloop critic code`, `agy`) |
|---|---|---|
| Duration | 5 min 40 s | 8 min 23 s |
| Cost | about 229,000 tokens, 52 tool calls | not measured |
| Disagreements reported | 7 | 7, one of them in two parts |
| Hold after a check in the code | 6 | 6 |
| Rejected by the check | 1 | 2 |

- The check was done by the session, which had written neither review. Seven distinct findings hold. Five were reported by both readers. One was reported by the Claude reader only (a conflict that Squash meets after the base was moved). One was reported as a disagreement by the Critic only (with Rebase, a close that commits, closes the review and exits 0 when the base is checked out in another worktree); the Claude reader had the same facts and filed them as "not settled".
- Those two are the only findings of the page in the user's two highest classes that have any. One pass by one reader would have lost one of them.
- Both rejected findings are sentences that are true under one reading of a word ("an issue": of the repository, or of the tracker). Both readers reported the first. The check has to be done by an agent that did not report the finding.
- Three of the seven findings that hold carry a code comment saying the behaviour is deliberate. A finding can give that evidence without deciding which side is wrong.
- The Critic pass ran on a clean tree: the snapshot was 94 bytes, with an empty status and an empty diff. The Critic read the page from the working tree as the specification asked, kept to the three lists and took no side. Exit `10`; the tree was unchanged afterwards.
- The plan was rough: two of its pointers to source areas were wrong. Both readers found the right files.
- The Critic wrote its evidence as absolute `file://` links.
- Both readers listed "not checkable" statements, and the two lists overlap: claims about git on its own (the reflog's expiry) and reasons.
- The omissions and the "not checkable" lists were not verified one by one. The trial's specification asked for few omissions; this design asks for more (see "Not verified").
- Findings that rest on how git behaves were checked by reading, not by running anything.

Limits: one page, one project, one pass of each reader. The check, the classes, the hints and `docs/audit.md` were not exercised by subagents: the session did the check, and sketched one finding.

Records: the specification, the plan, both reviews and the session's check (the nine reported items, the seven that hold, the two rejected and why) are in `dryrun/doc-audit-trial/`, which git does not track, like the rest of the bench. They name git-zf's code line by line, so they stay out of this repository.

Found on the way: `peerloop` on `PATH` may be a launcher of the user's own. The first attempt exited with `1` in under a second (the launcher starts a sandbox that could not see peerloop's own files from the clone). The user had the pass run with `node <peerloop>/bin/peerloop.mjs` instead. A precondition now starts peerloop once before any reading is paid for.

## Goals

- A second skill in the plugin, `doc-audit`: given pages that already exist, it reports where each page and the code disagree, and what the page leaves out.
- Two independent readers per page, a Claude subagent and the peerloop Critic, and a third agent that checks every finding in the code before it is reported.
- One file for the human, `docs/audit.md`, sorted by what is at stake, every section present, each finding with its quoted passage, `path:line` evidence and a hint to fix.
- Generic: nothing specific to one project. Works on task guides, concept pages, "under the hood" pages and a README alike.
- A run that stops leaves the working tree as it found it.
- `functional-doc` does not change.

## Non-goals

- Editing an audited page, or the code. Applying the findings is separate work.
- A mode with one reader, and a mode where the session reads the pages itself. Both are second paths to verify; to add when someone needs them.
- The two readers working at the same time. It would save the Claude reader's minutes on each page; see "Approaches".
- Skipping pages whose text and source areas did not change since their last audit, and mapping a diff to the pages it affects. Only the trivial case is covered: a page already audited at the current code commit.
- Ordering the pages by how far the code moved since each was edited (`git log` on the plan's source areas gives it; to add when lists get long).
- Pages audited in parallel. One snapshot per working tree.
- A page too large for one pass, split into parts.
- A language option. The audit file is in English, quotes apart (my call).
- Telling which of peerdoc's own sheets went stale. A sheet is a page and can be named, but `functional-doc <sheet path>` loops it again and fixes it; the README says so.
- Any change to peerloop. `--base` is not used (see "Constraints").

## Anti-goals

- An audit presented as complete, or a page with no finding presented as error-free. Two readers found nothing: that is all it means.
- A finding in `docs/audit.md` that nobody checked in the code, or that was checked by the agent that reported it.
- A finding lost or reworded between two agents.
- A verdict on which side is wrong when the repository holds no evidence of the intent.
- A secret value copied into any file.
- The audit file committed, pushed or published by the skill.
- The audited project's code run, or anything else run, to settle a finding.

## Constraints

From `docs/design.md`, "Constraints", and read again in peerloop's source on 2026-12-13:

- The command is `peerloop critic code --spec <file> [--plan <file>] [--round <n>] [--out <file>]`. Exit `0` approved, `10` changes required, anything else a failure. `peerloop --help` prints the usage and starts no pass (`src/cli/main.ts:226`; run on 2026-12-15: exit `0`).
- A pass prints one line on standard output, the path of the review (`src/cli/main.ts:189`). What the Critic's own program prints is captured, not shown (`src/core/adapters/vendor-cli.ts:92`).
- Without `--base`, the snapshot is `git diff HEAD` plus the untracked files. On a clean tree it is empty, and the Critic still works when the specification tells it to read the page from the working tree (trial).
- Untracked files are listed with `--exclude-standard` (`src/core/git-snapshot.ts:128`), so what is written under `.peerdoc/`, which git's local exclude file hides, is neither in the snapshot nor in the fingerprint. Read, not run. The design does not lean on it: nothing is written while a pass runs.
- peerloop fingerprints the tree before and after a pass and fails with `1` if it changed.
- A reply without a valid verdict line triggers a second Critic call inside the same command.
- `--base <ref>` diffs the whole repository from the merge-base to the working tree, refuses to run on the ref's own branch (`src/cli/main.ts:149`), and the tracked diff is never capped. It cannot mean "the page as of this commit". Not used.
- With `critic.withRoborev` on, the Critic checks nothing against the specification.
- The Critic sends the code it reads to an outside service.
- A subagent cannot start a subagent. After a compaction a long session gets a skill back from its start only, about 19,900 characters (`one-shot-run-design.md`, "Review log").
- Claude Code refused a `sed` whose patterns hold `{{…}}`, even with `Bash` allowed in full (`verification-report.md`, "Found by the runs").

## Approaches

Who reads the page (picked by the user):

1. **The Critic alone.** The brief's first shape. One pass per page; the code goes to the Critic's service. Found 6 of the 7 on the trial page and missed the one in the "user's work" class.
2. **A Claude reader alone.** No peerloop, nothing leaves the session, none of peerloop's preconditions. Found 6 of 7; did not file the one in the "workflow logic" class as a disagreement. The reader and the agent that checks it are the same model.
3. **Both, merged, then checked (picked).** The union was 7 of 7. Cost: the sum of the two. The user ranks by what is at stake, so a missed finding in the top classes costs more than the extra reading.

In what order the work is done, and by whom (my call). The limits: a subagent cannot start another one, and the session must stay small over twenty pages.

- **One after the other: a reader subagent, then the Critic pass run by the session, then a check subagent (picked).** Every piece has already run in this plugin: one subagent at a time, and a pass as one foreground command. The Claude reader has finished before the Critic starts, so it knows nothing of the Critic's result, not even its exit code. The plan the Critic gets lists the source areas the reader really read. Cost: the two readings add up, about 6 more minutes per long page than if they overlapped.
- **One subagent that starts the pass in the background and reads meanwhile.** The first draft of this design. Dropped after the external review: waiting for the pass shows the reader its exit code before it writes its own review; a subagent that waits on a background command under `claude -p` is the path that failed once in `one-shot-run-design.md`; and a pass that fails at once is noticed only after the reader has spent its tokens.
- **Two subagents at the same time, one for each reader.** The review's proposal, and the shortest. Dropped for now: two agents at once is new to this plugin, and a review written while a pass runs leans on `.peerdoc/` being outside the fingerprint, which was read and not run. To take up again once the sequential run is measured.
- **One subagent per page that reads and checks.** It checks its own findings; both readers reported the finding that the trial's check rejected.
- **The session checks.** What the trial did. It reads every review and about ten code excerpts per page: it fills up.

How `docs/audit.md` is put together (my call):

- **A fixed shell loop over small files, one per page and per section (picked).** Concatenation: no finding can be reworded or cut, and it costs no tokens. It ships as a script beside the skill, `build-audit.sh`: the session runs it instead of typing it again from the skill, and it is tested with a plain shell test, without a model.
- **A subagent that copies the findings.** The first draft. Dropped after the external review: twenty pages can hold more text than one answer, and a model that copies may rephrase.

Where the skill lives (my call):

- **A second skill, `doc-audit` (picked).** It shares with `functional-doc` the Critic command, four preconditions, three requirements and part of the "Never" list. Those are written twice, each with a maintainer note that names the other file, as `SKILL.md` and `sheet-spec.md` already do for the item test. A subagent of either skill reads only its own.
- **An option of `functional-doc`.** Dropped: every subagent of that skill reads all of it, its start is sized to what a long session gets back after a compaction, and its dry-run cases are pinned to its text.

## Arguments

```
/peerdoc:doc-audit website/docs/workflows/close-an-issue.md
/peerdoc:doc-audit website/docs
/peerdoc:doc-audit website/docs README.md auto
```

- One or more paths, each a page or a directory. At least one is required.
- The word `auto` on its own: nobody is there, and the code sent to the Critic's service is accepted. See "Unattended (auto)". A path that contains the word is a path.

## What the skill writes

```
docs/audit.md        for developers: the findings. Not committed by the skill.
.peerdoc/audit/      working files, excluded from git
```

Nothing else. No branch, no commit, and no change to a tracked file, with one exception: once the human has committed `docs/audit.md`, a later run writes it again in place and leaves the change uncommitted. `docs/audit.md` is never one of the pages to audit.

The working files. A page is known by its path, and the folders mirror the repository, so two pages cannot share a file and a later run finds the files of an earlier one:

```
.peerdoc/audit/specs/<page path>              the specification given to both readers
.peerdoc/audit/plans/<page path>              entry points, source areas, Decision Log
.peerdoc/audit/reviews/<page path>.reader.md  the Claude reader's review
.peerdoc/audit/reviews/<page path>.critic.md  the Critic's review
.peerdoc/audit/pages/<page path>/             the checked result: seven section files and `meta`
.peerdoc/audit/audit.md                       the audit file, before it is copied to docs/
.peerdoc/audit/run-log.md
```

## Never

For `SKILL.md`. The lines that `functional-doc` also has keep its wording.

- Never edit an audited page, the code, or any tracked file but `docs/audit.md`.
- Never commit, never create or switch a branch, never push.
- Never edit the user's peerloop configuration. Never download or install peerloop.
- Never copy a secret value (key, token, password) into any file. Name where it is.
- Never call a page error-free. No finding means two independent readers found nothing.
- Never report a finding that was not checked in the code by an agent that did not report it.
- Never write which side is wrong without evidence from the repository.
- Never run the audited project's own code, commands (an installed one and its `--help` included), scripts or tests, not even in a copy: read them. When the audited project is peerloop itself, the session's two calls, `peerloop --help` in the preconditions and the Critic pass, are still made: they are this skill's tools, and they settle no finding. A subagent runs no `peerloop` command in any case.
- Never run an experiment to settle a finding, not even on another tool in a scratch directory. What reading cannot settle goes to "Not settled". (My call. `functional-doc` let such experiments stand; here the audit file tells its reader that nothing was run, and that has to be true.)

## The run

Steps 1 to 3 write nothing.

### 1. Preconditions

Stop, and say which one failed, unless all of these hold. The first four are those of `functional-doc`, word for word, the second with one addition:

1. A git repository with at least one commit, and the current directory is its root.
2. `peerloop` and `agy` are on `PATH`, and `peerloop --help` exits with `0`. The addition: a launcher that cannot start is found here, before a reader is paid for.
3. The working tree is clean (`git status --porcelain=v1 --untracked-files=all` prints nothing). A `docs/audit.md` left uncommitted by an earlier run fails this like any other file: the human commits it, or takes it out of the repository (my call, see "Why the tree must be clean").
4. The effective `critic.withRoborev` is not `true`.
5. A tool to start a subagent exists. Without one the audit has neither its second reader nor its independent check: stop.
6. `docs/audit.md`, if it exists, carries the marker `<!-- peerdoc:audit -->` on the line right after its title. Otherwise it is someone else's file: stop and say so, in both modes; never overwrite it.

What falls from `functional-doc`: the git identity (nothing is committed), the branch, the foreign-files check on `docs/functional/` and `docs-site/`.

**Why the tree must be clean.** A changed or untracked file is embedded in the snapshot, so it is sent to the Critic's service and read before the page. An uncommitted `docs/audit.md` would put the findings of the last run in front of the Critic. Committed and unchanged, it is in no snapshot, and the specification tells both readers not to open it.

### 2. The pages

Turn the paths into a list of pages:

- Every path must be inside the repository. One that is not, or that leads out of it through `..` or a link: stop.
- A file is a page if git tracks it and its name ends in `.md` or `.mdx`.
- A directory means the pages git tracks under it (`git -c core.quotePath=false ls-files -- <directory>`: without the option git prints a name with an accent between quotes, with escapes, and the page is lost). Ignored and untracked files are never read: `node_modules/`, a build folder, `.peerdoc/`.
- A path that gives no page: stop and name it, in both modes.
- A page reached twice is audited once. Named as a path of its own, it counts as named even when a directory also reaches it.
- `docs/audit.md`, and the files `functional-doc` wrote under `docs/functional/`, are left out of a directory. A sheet named as a path of its own is audited. `docs/audit.md` named as a path of its own gives no page: stop.

The list is sorted by path, byte by byte (`LC_ALL=C sort`), and the pages are audited in that order, which is also the order of the audit file. The code commit is worked out here, once for the run (see "Running it again"): the command only reads, and both the list and the checkpoint need it. A page reached through a directory is already audited when its `meta` holds that commit.

**Generated pages.** A page cannot say that it is generated: git-zf's 43 command pages carry no marker and are tracked. Look for a generator instead: a command in a Makefile, a script, a package manifest or a CI file that writes into the directory given or a subdirectory of it, or a "generated" notice in the files. The pages it writes are proposed as skipped, with the command found. In `auto` they are skipped. This is for pages reached through a directory: a generated page named as a path of its own is audited.

### 3. Checkpoint (not in `auto`)

Show the human:

- the pages to audit, the pages skipped as generated with the generator found, and the pages already audited at the current code commit (see "Running it again");
- a rough duration: 15 to 25 minutes a page, short or long, one page at a time, from the three real runs of 2026-12-15 (pages of 70 to 190 lines: 13, 23 and 24 minutes; the reader 3 to 6, the Critic pass 4 to 7, the check 5 to 11). If `.peerdoc/audit/` holds results of earlier runs of this project, say how many pages they covered (no duration is stored);
- the cost in tokens on those pages: 140,000 to 240,000 for the Claude reader, and as much again for the check;
- the reminder that the Critic sends the code it reads to an outside service;
- when a page to audit is itself under `docs/`: that the audit file will sit beside pages that are probably published, and may hold security findings.

Wait for their agreement. They may trim the list or put a skipped page back.

### 4. Setup

First, before anything is written: the plugin root is an absolute path; `test -f "<plugin root>/skills/doc-audit/build-audit.sh"`, or stop. Then, still before anything is written: if no page is left to audit (all were skipped as generated, or taken off the list by the human) and no folder under `.peerdoc/audit/pages/` has a `meta` for a page that still exists, there is nothing to audit and nothing to build. `build-audit.sh list` prints the pages that pass this test; step 6 uses the same list, so it never builds an empty file. Stop and say so; no `.peerdoc/` is created.

1. Add `.peerdoc/` to git's local exclude file if it is not there (`git rev-parse --git-path info/exclude`).
2. Empty `.peerdoc/audit/run-log.md`, or create it.

### 5. Each page

One page at a time, in three steps, never two things at once. The session touches nothing in the working tree while a subagent works or a pass runs, and it never reads a review or a section file: it only checks that they exist, that those which must hold something are not empty, and counts their entries (`build-audit.sh counts <page path>` prints the counts in the form of the answer).

If the section "The subagents" of the skill is not in front of the session word for word (a long session may have lost it), it reads that section again from disk before the next subagent.

Before the first step, the session deletes what an earlier audit of this page left: the folder `.peerdoc/audit/pages/<page path>/` and the two review files, each by its exact path. The specification and the plan stay. From then on a result of this page exists only if this run wrote it.

**a. The Claude reader (`Role: read`).** A subagent:

1. Writes `.peerdoc/audit/specs/<page path>`: `page-spec.md` with the page path filled in, by reading the template and writing the copy, not with `sed`.
2. If `.peerdoc/audit/plans/<page path>` exists, reads its `## Decision Log` before anything else: a finding rejected there is not reported again, unless the page or the code files its line names changed since the commit the line gives. The Critic is handed the plan with `--plan`; the Claude reader has to open it.
3. Reads the page and checks it against the code, as the specification says.
4. Writes its review to `.peerdoc/audit/reviews/<page path>.reader.md`, in the form the specification asks for.
5. Writes `.peerdoc/audit/plans/<page path>`: the entry points the page names (commands, options, configuration keys, screens), the source areas it read, and `## Decision Log`. A source area is a directory or a package, with its main files; every area it read is listed, not only those where it found something, so that the plan does not narrow the Critic to the places the reader looked at hardest. If the plan exists, it refreshes the first two sections and keeps the Decision Log. The plan holds no finding: the Critic must not be told what to look for.
6. Answers.

**b. The Critic pass**, run by the session, in the foreground or with the longest timeout it has, round 1 always:

```sh
PEERLOOP_TIMEOUT_SECONDS="${PEERLOOP_TIMEOUT_SECONDS:-1800}" peerloop critic code \
  --spec ".peerdoc/audit/specs/<page path>" --plan ".peerdoc/audit/plans/<page path>" --round 1 \
  --out ".peerdoc/audit/reviews/<page path>.critic.md"
```

Exit `0` and exit `10` are both normal: the review is read by the check either way. Exit `1`: the same pass once more, once per page, in both modes. `functional-doc` retries only in `auto`; here nothing is edited between two passes, so a retry costs time and nothing else. A second `1`, or any other code: stop.

**c. The check (`Role: check`).** A fresh subagent. It reads the two reviews and:

1. Merges them into one list. The same finding reported by both is one finding, found by both. The two "not checkable" lists become one, without repeats; a statement that one reader lists there and the other reports as a finding is taken as the finding.
2. Checks each in the code: disagreements, omissions, and the readers' "not settled" items. Three outcomes, and no finding leaves the list without one:
   - **holds**: the code read at the `path:line` given, and around it, does what the review says in the situation it names;
   - **rejected**: the code does not do that, or the page is true under a reasonable reading of its words and the code agrees with that reading;
   - **not settled**: reading the code can neither confirm nor refute it, for instance because it turns on how another tool behaves. The entry says what would settle it.
3. For each finding that holds: its kind, its class, the evidence of intent, the hint (see "A finding"). A reader's "not settled" item that holds is a disagreement or an omission like any other, found by that reader.
4. Writes the seven section files of the page (see "The working files of a page"), all seven; a section with nothing is a file of 0 bytes, with no "None." in it.
5. Brings the plan's Decision Log up to date: one line per rejected finding, with the reason, the code commit and the code files the rejection rests on; no second line for a rejection that is already there, its line is replaced with the commit and the files of this check; the line of a finding rejected earlier that holds now is removed. A finding that is not settled is not written there: it must be free to come back.
6. Writes `meta` last, then answers.

The Critic respects a Decision Log (peerloop's prompt says so), and the specification tells the Claude reader to do the same: a finding rejected once is not reported again unless the page or the code files its line names changed since the commit the line gives. The page counts: a sentence rewritten since the rejection is a new statement.

**What the session checks**, before anything else:

| After | Must hold |
|---|---|
| the answer `read` | the tree is clean; the specification, the plan and the reader's review exist and are not empty (`test -s`) |
| the pass, exit `0` or `10` | the tree is clean; the Critic's review exists and is not empty |
| the answer `checked` | the tree is clean; `meta` exists and is not empty; the seven section files exist, and any of them may be empty; the entries counted in each file are the numbers of the answer, and `build-audit.sh counts` did not refuse the page (see step 6) |
| `failed`, no answer, another form, a line above that does not hold | delete `.peerdoc/audit/pages/<page path>/` if it exists, then stop |

Each page that passes goes to `.peerdoc/audit/run-log.md`: one entry, with its counts.

A stop: no next page, and `docs/audit.md` is left as it was. A page has its `meta` only if its check passed. The same command, run again, skips the pages it reaches through a directory that have one at the current code commit, and audits the others; a page named as a path of its own is audited again (see "Running it again"). A reading paid for a page whose pass then failed is lost.

### 6. The audit file

The session builds it by running one script that ships with the skill, `skills/doc-audit/build-audit.sh`, with no argument: no agent copies a finding. The script does all of the following and prints the number of findings; any other exit than `0` is a stop.

- It takes every folder under `.peerdoc/audit/pages/` that has a `meta` and whose page still exists, those of earlier runs included, in the order of their paths.
- It writes the title, the marker, the notice and the table (from each `meta` and the counts), then the seven sections in order. In a section: for each page whose file for that section is not empty, a `###` heading with the page path, then the file as it is. A section where no page has anything says "None found."
- It writes to `.peerdoc/audit/audit.md`, checks that file, then copies it to `docs/audit.md`. A check that fails: it exits with an error, and `docs/audit.md` is untouched.

Before it builds, it refuses a page whose result is not in the form the counts rely on: a section file that holds text but no entry or a line starting with `# `, `## ` or `### ` (the audit file would read it as a heading), a class file where the `####` headings and the `- **Kind:**` lines differ in number, a `meta` without its commit or its date. `counts` makes the same refusals, so a malformed page is met right after its check, not after the last page. The check counts the entries it wrote and does not run the script: the session compares two counts made apart, which is the only guard against a quoted line that starts with `- ` in one of the three list files.

The checks after the build: the marker is on the line after the title; the seven `##` headings are there, in order; the number of entries in each section is the sum of that section's counts over the pages. After the copy, `git status --porcelain=v1 --untracked-files=all` lists `docs/audit.md` or nothing.

The script runs at the end of every run that was not stopped, even when no page was audited: the same files give the same text, so a file that is up to date does not change, and one that was deleted comes back. The case where no folder passes that test cannot reach this step: the run stopped before the setup.

It runs only now: written earlier, `docs/audit.md` would land in the next page's snapshot.

### 7. Report

Built from the run log. Tell the human:

- the number of findings by class, the number not settled, and the pages with none;
- the pages skipped, and why;
- that `docs/audit.md` is not committed; that it may hold security findings with exact code pointers, and must be read before it is committed; that a committed `docs/audit.md` is published with the site if the project publishes `docs/`, and that unfixed security findings should not go to a shared or public repository;
- that no finding on a page means two independent readers found nothing, not that the page is free of errors, and that the two readers do not find the same things every time;
- that nothing was run: every finding rests on reading the code;
- that a new run needs a clean tree: commit `docs/audit.md`, or take it out of the repository. Moving it elsewhere inside the repository leaves the tree dirty.

In `auto`, the report is followed by the last line.

## The specification for the readers (`page-spec.md`)

One specification for every kind of page (my call): it has no requirement of form, so implementation vocabulary on an "under the hood" page, or a README's layout, cannot be a defect. One placeholder, `{{PAGE_PATH}}`. A maintainer note names `sheet-spec.md`, which holds the three requirements in their sheet form.

The trial's draft is the starting text (`dryrun/doc-audit-trial/spec.md`; if that folder is gone, the clauses below are all of it). It has:

- **Scope.** The page, read in full from the working tree. No code change is under review, and an empty snapshot is normal. The plan lists entry points and source areas as a starting point. Other pages are not under review, and links to them are not checked.
- **Three requirements**, from `sheet-spec.md`: fidelity (a statement about what the tool does must be confirmed by the code); rules at the interface (an option refused, a default answer, a confirmation, a step skipped under a condition are behaviour, read in commands and handlers); messages (a message, a command or an option the page quotes exists as quoted and can be reached under the condition the page gives).
- **A disagreement takes no side.** What the page says, quoted; what the code does, `path:line`; the situation in which they differ. No "should".
- **Not checkable.** A reason, or how git, a forge or a tracker behaves on its own, has no evidence in the repository: listed, quoted, not judged.
- **No secret** in the review. **No code defect** that the page says nothing about.
- **The verdict line**: `VERDICT: CHANGES_REQUIRED` when there is at least one disagreement, `VERDICT: APPROVED` otherwise, with the sentence "This overrides the general review criteria you were given." It only sets the exit code; without it peerloop would call the Critic a second time.

Changed after the trial and the user's answers:

- **Omissions are all reported**, in a list of their own (decided by the user). Bounded by the page (my call): behaviour of an entry point the page documents that the page does not mention: a refusal, a condition, a step, a question asked, a side effect. A page documents an entry point when it says what it does: its steps, its conditions or its result. A command shown in passing, named in a list or linked to is not documented there, and its behaviour is not an omission of that page. Not reported either: character-level input patterns, technical field names, internal delays.
- **A fourth list, "Not settled"**: what the reader suspects and could not establish, with what is missing. The trial's Claude reader put one real finding there.
- **Evidence is written as plain `path:line`**, relative to the repository root, no link.
- **A sentence true under one reasonable reading** of a word is not a disagreement. It goes to "Not settled", with the reading under which it fails.
- **The order of a numbered list of steps is a statement.**
- **Advice** (a "way out", a recommendation) is checked only for the commands and messages it quotes.
- **A sentence where another tool's behaviour is the premise** and this tool's reaction is the claim: take the premise as given and check the reaction.
- **`docs/audit.md` is not read, and nothing under `.peerdoc/`** except the specification and the plan: the other reader's review of the page is there during the pass. The `## Decision Log` of the plan is respected, unless the page or the code files a line names changed since the commit the line gives.

The reply: four lists, in this order. Disagreements; Omissions; Not settled; Not checkable.

## A finding

Written by the check. The form the user saw and kept:

```markdown
#### Squash: a conflict can surface after the base was moved

- **Kind:** disagreement
- **Page** (line 32): "Conflicts abort the command before anything is touched."
- **Code:** the dry-run is against the local base (`cmd/mergeflow/mergeflow.go:99`). Squash then fast-forwards the base to the remote and merges, with no second dry-run (`cmd/mergeflow/strategies.go:36-45`).
- **They differ when:** Squash is picked, the local base is behind the remote base, and the conflict is with commits only the remote holds.
- **Intent:** nothing in the repository says which side is meant. Rebase and Classic do run a second dry-run (`cmd/mergeflow/strategies.go:267`).
- **Hint:** code side, dry-run against the remote base before Squash, as the other two do. Page side, limit the sentence to Rebase and Classic.
- **Found by:** the Claude reader
- **Checked:** read, not run
```

- **Kind:** `disagreement` or `omission`. An omission has no "Page" line with a quote; it names the section of the page where a reader would look for it.
- **Class:** one, the first that fits. It answers: what does someone risk who trusts this passage, or who does not know what the page leaves out?

  | Class | The risk |
  |---|---|
  | Security | a secret exposed; a check on who may do something passed around (a signature, an approval, a right); something run that was not meant to be |
  | User's work | commits, branches, files or records lost, overwritten, or left in a state that needs repair by hand |
  | Workflow logic | a step runs, is skipped, or ends in another state than the one described: another order, another status recorded, a success reported for something not done |
  | Coherence | anything else: the page and the code differ, or the page is silent, and none of the three above follows |

- **Intent:** the evidence in the repository of which side is meant: a code comment, a test, a commit message, another page. When there is none, the line says so.
- **Hint:** what would change on each side. When the intent line names a side, the hint may give that side only. A hint is a direction, never a patch.
- **Found by:** the Critic, the Claude reader, or both.
- **Checked:** `read, not run`, always, since nothing is run. The line stays, so that the reader of the file cannot take a finding for a test result.

### The working files of a page

In `.peerdoc/audit/pages/<page path>/`:

| File | Holds | One entry is |
|---|---|---|
| `security.md`, `work.md`, `workflow.md`, `coherence.md` | the findings of that class, the disagreements first, then the omissions | a `####` heading and its lines |
| `not-settled.md` | what a reader reported or suspected, who, what the check read, what would settle it | one list item, starting with `- ` at the start of a line |
| `not-checkable.md` | the quoted statements | one list item |
| `rejected.md` | what a reader reported, who, why the check rejected it | one list item |
| `meta` | the page path, the code commit, the date | |

The session counts with `grep -c '^#### '` in the first four and `grep -c '^- '` in the next three. So a class file has `####` headings for findings only, and the three others never have a line that starts with `- ` inside an entry: what continues an entry is indented. A section with nothing is a file of 0 bytes.

## The audit file (`docs/audit.md`)

```markdown
# Documentation audit
<!-- peerdoc:audit -->

Pages checked against the code by two independent readers; each finding below was then
checked in the code by a third. No finding on a page does not mean the page is free of
errors. Nothing was run: every finding rests on reading the code. This file may hold
security findings with exact code pointers: read it before you commit or publish it.

| Page | Code as of | Audited on | Security | User's work | Workflow logic | Coherence | Not settled |
|---|---|---|---|---|---|---|---|
| website/docs/workflows/close-an-issue.md | 33dee6b | 2026-12-13 | 0 | 1 | 1 | 5 | 0 |

## Security

None found.

## User's work

### website/docs/workflows/close-an-issue.md

#### Squash: a conflict can surface after the base was moved
…

## Workflow logic
## Coherence
## Not settled
## Not checkable
## Reported and rejected
```

- Seven sections, always present, in this order (decided by the user for the classes and for "always present"; the last three are my call). A section with no entry says "None found."
- Inside a section, one `###` heading per page that has entries there, and one `####` heading per finding. A page with nothing in a section is not named there.
- Disagreements and omissions share the four class sections; the Kind line tells them apart, and under each page the disagreements come first (confirmed by the user on 2026-12-15; the order comes from the external review).
- In English, quotes of the page apart.

## Running it again

No state file beyond the working files. Each `meta` records the code commit the page was audited at: the latest commit that touches anything but the audit file, as `functional-doc` does for its anomalies file.

```sh
git log -1 --format=%h -- ':/' ':(top,exclude)docs/audit.md'
```

If that prints nothing, `git rev-parse --short HEAD`. Committing `docs/audit.md` does not move it. "Code as of", in the table of the audit file, is this hash. The session works it out once, when it makes the list of pages, and gives it to every subagent of the run.

- A page reached through a directory and already audited at the current code commit is skipped: the tree is clean, so neither the page nor the code changed. This is what lets a stopped run go on with the same command.
- A page named as a path of its own is audited again whatever its state, as a sheet named to `functional-doc` is.
- A page audited again replaces its files; its plan keeps the Decision Log. Known limit: a finding of the earlier audit that neither reader reports this time is gone. The readers do not find the same things every time.
- `docs/audit.md` is rebuilt from every page folder that exists. Known limit: if `.peerdoc/` was deleted, the pages of earlier runs are no longer in the rebuilt file. The table at its top says which pages it covers.

## Unattended (auto)

| Interactive | With `auto` |
|---|---|
| Checkpoint | skipped. Every page of the list is audited, the generated ones left out |
| No tool to start a subagent | stop, as in an interactive run |
| The call to start a subagent is refused | stop, say which permission is missing |

Every other stop is the same in both modes. A stop writes nothing more, and the working tree is as the run found it: nothing tracked is written before the last step. Then one last line, plain text, nothing after it:

```text
peerdoc: done: <n> findings
peerdoc: stopped: <reason>
```

`<n>` counts the entries of the four class sections of the audit file, pages of earlier runs included, and may be `0`. An interactive run does not print this line.

For the README, in a part of its own: the call has the shape of `functional-doc`'s (the three timeout variables, `--allowedTools "Read,Write,Edit,Bash"`, the log outside the repository), and nothing else of that section applies. What the audit's part says: the two last lines above; any other last line means the run itself died; in every case `git status` shows nothing new, so the same command is run again and the pages already checked are skipped.

## The subagents

As in `functional-doc`, with the same reasons: the session sends a short form, the subagent reads the skill from disk, all of it, and follows its last section. In `SKILL.md` the session's side comes first and fits in what a long session gets back after a compaction, about 19,000 characters; "If you are a subagent" comes last.

```text
Plugin root: <absolute path>
Read skills/doc-audit/SKILL.md under that root, all of it, then do what its section "If you are a subagent" says.
Role: <read | check>
Page: <page path>
Code commit: <hash>
```

Every path a subagent needs follows from the page path. The answers, and nothing more:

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

Rules for the subagent, in the last section of `SKILL.md`: the plugin root of the form stands for `${CLAUDE_PLUGIN_ROOT}`; every rule of the skill applies; it does the one thing its role names; no subagent of its own; it writes only under `.peerdoc/audit/`; it runs no command of the audited project and no `peerloop` command at all; it asks the human nothing, and answers `failed` with the reason instead.

## Files

- `skills/doc-audit/SKILL.md`: new.
- `skills/doc-audit/page-spec.md`: new.
- `skills/doc-audit/build-audit.sh`: new. `tests/build-audit-test.sh`: new, its shell test.
- `skills/functional-doc/sheet-spec.md` and `SKILL.md`: one maintainer comment each, naming the shared text in `doc-audit`. No other change.
- `.claude-plugin/plugin.json`: the description mentions the audit. `"skills": ["./skills"]` already covers the new folder.
- `README.md`: a section on the audit (use, what it writes, what "no finding" means, cost, running it unattended, the limit on very large pages), and a line under "Keeping it current" saying that a stale sheet is looped again with `functional-doc`.
- `docs/design.md`: a dated note that points here.
- `docs/verification-report.md`: the trial above and the checks below.

## Check before done

With the stand-in `peerloop` of the dry-run bench (`docs/verification-report.md`, "For the human"), on a clone of peerloop with its hand-written `README.md` as the page. The stand-in also answers `--help` with exit `0`, and does so first: before its sleep, without taking a code from its list and without a line in its log of passes. Otherwise check 7 would sleep in the preconditions and every case would lose its first code. The clone gets one commit of its own, which plants one false statement in the README (an exit code) and adds a few small pages for the checks on lists. The canned review for exit `10` is given per case: for the README it holds the planted error, which is a true finding, and one finding that is false, both with `path:line` valid at that commit; for exit `0` it holds no disagreement. No code is sent anywhere; the Claude reader does a real reading.

1. **Stops.** A dirty tree; `critic.withRoborev` on; a `peerloop` that exits `1` on `--help`; a path that gives no page; a path outside the repository; `docs/audit.md` named as the page; a `docs/audit.md` without the marker; in `auto`, a directory whose pages are all generated, with no earlier audit, and the same when the only `meta` on disk is that of a page since deleted. Expected: the reason, nothing written, no `.peerdoc/`.
2. **One page.** Expected: the specification, the plan and both reviews; the page folder with seven files and `meta`; `docs/audit.md` with the marker on its second line, the table and the seven headings, "None found." in each empty section; the true finding in a class section with every line of "A finding"; the false one under "Reported and rejected" with a reason, and in the plan's Decision Log with the code commit; `git status` shows `docs/audit.md` and nothing else.
3. **Every `path:line` and `path:start-end` in `docs/audit.md` exists**: the file is there, and `1 <= start <= end <=` its number of lines. A short shell loop, run by the human or the session after the run.
4. **Exit `0`.** The stand-in approves while the Claude reader reports something. Expected: the check still runs, and what holds is in the file.
5. **A failed pass.** Exit `1` twice: the pass is run twice, the run stops, `docs/audit.md` is not written, `git status` prints nothing. Exit `1` then `10`: the run goes on. Exit `2`: no second pass, the same stop. Exit `10` with an empty review file: the same stop.
6. **Stop and go on.** Two pages in one directory; the pass of the second exits `1` twice. Expected: no `docs/audit.md`, a `meta` for the first page only. The same command again, the stand-in answering `10`: the first page is skipped, the second audited, and `docs/audit.md` holds both.
7. **Nothing is written during a pass.** With the stand-in sleeping 120 s: no file under the repository changes its modification time while it sleeps, `.peerdoc/` included, and the reader's review is older than the start of the pass.
8. **Again.** With `docs/audit.md` committed, the same directory: the page is skipped, no pass, although `HEAD` moved, and `docs/audit.md` does not change. The page named by its path: audited again; the stand-in reports its false finding again and the check rejects it again; the Decision Log holds that rejection once, not twice; `docs/audit.md`, now tracked, is written again and left uncommitted.
9. **The list of pages.** A clone with an ignored `node_modules/pkg/README.md`, a folder that a Makefile command writes into, a page whose name ends in `-spec.md`, and two pages named `index.md` in two folders. Expected: the ignored file is never listed; the generated folder is proposed as skipped; each page has its own working files; a later run that names one `index.md` alone finds the files of the first run.
10. **`auto`.** The last line is `peerdoc: done: <n> findings`, and `<n>` is the number in the file.

With the real Critic, in a clone of git-zf, whose code is then sent to the Critic's service. Only with the user's agreement for that run:

11. **Known errors.** Commit, in the clone, two false statements added to one page (the default merge strategy, the name of an option). Audit the page. Expected: both are reported and hold.
12. **The trial's page again.** `website/docs/workflows/close-an-issue.md`, with the trial's two rejections written beforehand in the plan's Decision Log (`dryrun/doc-audit-trial/check.md`, items 8 and 9). Measured, not asserted: how many of the trial's seven findings come back; whether either reader reports a rejected one again; the number of omissions, and how many hold; the duration of the reader, of the pass and of the check; the tokens of the two subagents.
13. **A directory, and a page that documents little.** `website/docs/workflows/`, nine pages, then `README.md` or a concept page. Expected: the generated pages of `reference/commands/` are proposed as skipped when `website/docs` is given instead. Measured: the omissions per page. The user, who wrote the pages, reads a sample of the findings and says how many are real in their eyes, whether the classes are theirs, and whether the omissions are worth their place.

Left to the human: the checkpoint is a dialogue. Read only: a refused subagent call cannot be produced under `claude -p` (`verification-report.md`, case `stop-agent`).

## Left to the builder

- The wording of `SKILL.md`, of `page-spec.md` and of the README section.
- The body of `build-audit.sh`, under its shell test. The session calls it as one plain command, which runs under the permission list of the README. `grep -c` exits with `1` when it counts nothing (run on 2026-12-15), which is the usual case for a class file: the script must not take that for a failure (`grep -c … || true`).
- The layout of the plan file, of `meta` and of the run log.
- The exact form of the reviews' four lists.
- The canned reviews of the stand-in.

## Not verified

What the runs of 2026-12-15 measured is in [verification-report.md](verification-report.md), "Documentation audit": the two subagents, the classes given by the check, the number of omissions, the duration and the tokens of a page, a finding left "not settled", a page with no checkable statement, `.mdx` names with the stand-in. What is left:

- The user's reading of a sample: how many findings are real in their eyes, whether the classes are theirs, whether the omissions are worth their place. On three real pages, four findings out of five are omissions. Asked on 2026-12-15; the answer of 2026-12-16 is for the whole file ("right for a first draft", in substance), so the three points stay open one by one, and the share of omissions was not objected to.
- That a reader leaves a finding alone because the Decision Log rejects it. Seen once: neither reader reported the trial's two rejections again. One run cannot tell whether the Decision Log is the reason.
- A real run over a directory, and the session's context over many pages: the nine-page run was not made. Measured over one page and the start of a second: about 79,000 tokens.
- A security finding: none on the three real pages.
- A page too large for one pass: a reader that runs out of room, or a pass longer than `PEERLOOP_TIMEOUT_SECONDS`. The run stops on it; the page cannot be split. The README says so.
- A real Critic pass on an `.mdx` page.
- The checkpoint as a dialogue, and a refused subagent call.

## Review log

2026-12-13, builder check by a fresh subagent: 4 questions and 5 contradictions, all real, all taken. A third outcome for the check, "not settled", with its own section; the code commit recorded per page, so that committing the audit file does not undo the skip; `docs/audit.md` named as the one tracked file the skill may write; a page's old files deleted before its audit and its result deleted when its check is refused; the claim about going on after a stop limited to pages reached through a directory; two expectations that the stand-in could not show; the trial's records saved.

2026-12-15, external review: 3 blocking findings, 4 important, 7 minor, 4 questions and 6 test notes. Each was checked against this document, `skills/functional-doc/SKILL.md`, `README.md` and peerloop's source; all hold.

Taken as proposed: the list of pages comes from git, with the three rules on paths; the working files in folders of their own, deleted by exact path; the audit file built by a shell loop and checked before it replaces the old one; "documents" against "mentions" for omissions, and disagreements before omissions; the merge of the "not checkable" lists, the kind of a "not settled" item that holds, the Decision Log without repeats and with the code commit; the markers the counts rely on; the three guards of `functional-doc` and the size of the session's side; the code commit in the form; a part of its own in the README for unattended runs; the full verdict clause and the note on `sed`; the generator that writes into a subdirectory; the row for a refused subagent call; every test note.

Done another way:

- **The two readers** (blocking 1). The review proposed two subagents at the same time. Taken: the leak of the exit code, the fragile wait and the tokens lost on a pass that fails at once. Answered by putting the readers one after the other and letting the session run the pass, and by starting peerloop once in the preconditions. See "Approaches".
- **The page's id** (blocking 3). The review proposed a slug with a hash. The working files mirror the page path instead: no id is left to derive.
- **Assembly with no page audited** (important 7). The review proposed a rule for when to skip it. The loop gives the same text from the same files, so it always runs and a file that is up to date does not change.
- **Scratch experiments** (minor). The review asked whether they are allowed. Forbidden here, unlike in `functional-doc`: see "Never".

Not changed. These three were the user's to decide, and the user confirmed all three as written on 2026-12-15:

- **Where the audit file is** (important 4). The user asked for `docs/audit.md`. The review is right that `docs/` is the folder most projects publish. Taken from it: the wording on "move", the advice on security findings, a line at the checkpoint when the audited pages are themselves under `docs/`. `functional-doc` already keeps `docs/functional-anomalies.md` in `docs/`, with a warning.
- **The name** (question 2). `doc-audit`, after the file name the user chose.
- **Where omissions go** (question 3). In the four class sections, beside the disagreements.

2026-12-15, second external review: 3 important findings, 5 minor, 2 test notes. Each was checked against this document, `skills/functional-doc/SKILL.md`, the stand-in of the bench and peerloop's source.

Taken as proposed: the Claude reader opens an existing plan's Decision Log before it reads the page; the two `peerloop` calls of the session named as allowed when peerloop is the audited project; the specification, the plan, both reviews and `meta` must not be empty; the stop with nothing to audit and nothing to build moved before the setup, so that it leaves no `.peerdoc/`; a generated page and `docs/audit.md` named as paths of their own; source areas listed in full in the plan; "stop and say so" for an audit file without the marker, the same in both modes, and its row gone from the table of `auto`; `--help` first in the stand-in; `grep -c` and its exit code.

Not taken:

- **The pass's output kept out of the session** (important 3, second part). The review feared that twenty passes would fill the session. A pass prints one line, the path of its review (`src/cli/main.ts:189`); the Critic's own output is captured by peerloop and never shown (`src/core/adapters/vendor-cli.ts:92`); a failure adds one line on standard error, which the session needs. Nothing to redirect.
- **`.md` added to the names of the specification and the plan** (minor). peerloop checks only that the two files exist (`src/cli/main.ts:44`) and gives their paths to the Critic; no code looks at the ending. No failure is shown, and `.mdx` pages are not verified at all yet: if the first one shows a problem, the ending is added then. Listed under "Not verified".

2026-12-15, third external review: 1 minor finding, taken. The stop before the setup and the loop of step 6 now use the same test, a `meta` whose page still exists; before, a run with nothing to audit and only the `meta` of a deleted page would have built an empty audit file.

2026-12-15, while the plan was written (my calls): the loop of step 6 ships as a script, `build-audit.sh`, instead of text in `SKILL.md` that the session would type again; the same script lists the pages that have a result and counts the entries of a page, so that the stop before the setup, the check of an answer and the audit file use one code. The bench's clone gets a commit that plants one false statement in the README, so that "a finding that is true" does not depend on finding a real error in peerloop's README.

2026-12-15, fourth external review, of the plan: 3 findings called blocking, 4 important, 4 minor, 2 suggestions. Each was checked against the plan, this document, the bench on disk and a run of the script.

Taken: the code commit is worked out with the list of pages, not in the setup, since the list and the checkpoint need it; the plugin root is tested before the script is first called; the script refuses a section file with text and no entry, a `####` heading without its `- **Kind:**` line and a `meta` without its commit or date, and `counts` refuses them too; a section file without a final newline no longer costs the blank line before the next page; the order of the pages is said (sorted by path); the sentence on an uncommitted `docs/audit.md` sits under the list of preconditions, so that numbers 1, 3 and 4 stay those of `functional-doc` word for word; the test takes the shell as an argument, because `sh` is `dash` on Debian and the plan's "`sh` and `dash`" ran the same shell twice; in the plan, the permission list written out instead of read from a file of the bench, the logs of the real runs moved aside after each run, three assertions that leaned on a wording or matched a plain `grep peerloop`, `claude plugin validate`.

Not taken:

- **"This document still says the loop is text in `SKILL.md`"** (important 5, first part). It does not: step 6, "Approaches", "Files", "Left to the builder" and the entry above all name `build-audit.sh` and its test. The review read an earlier state.
- **A quoted line starting with `#### ` or `- ` caught by comparing the built file with the pages** (blocking 3, second point, as the plan first claimed). The review is right that this comparison cannot see it: both sides use the same `grep`. A `####` is now caught by the `- **Kind:**` rule. A `- ` in a list file cannot be caught by the script at all; the guard is the session's comparison with the check's own count, and the plan's "Review Focus" now says so instead of claiming a test.

Confirmed by the user on 2026-12-15: the script, the first shell script under `skills/`, and `tests/`, a new folder at the root.

2026-12-15, the runs (plan `doc-audit-plan.md`, Tasks 5 and 6). The stand-in runs asked for no change of wording. The real runs changed one thing, here and in `SKILL.md`: the duration and the tokens shown at the checkpoint, which came from the trial ("15 to 25 minutes for a long page", "about 229,000 tokens"), are now those of the three real pages, where a short page took as long as a long one. Status set to "implemented"; "Not verified" cut down to what the runs did not measure.

2026-12-15, final review of the whole change by a fresh reviewer: 3 findings called important, 15 minor. Each was checked before it was taken. Taken here: the list of a directory is made with `core.quotePath=false`; the checkpoint says how many pages earlier runs covered, since no duration is stored; 43 command pages, not 44. Taken elsewhere: `build-audit.sh counts` refuses a heading line in a section file (step 5 relies on it); the rest is in `verification-report.md`, "Found by the final review", with what was deferred.

2026-12-16, review of the staged change, pasted by the user: 4 findings, each checked against the files before it was taken, all four taken. The check was told to keep `## ` out of the section files while the script refuses `# `, `## ` and `### `: the skill now names the three, and the test of the script reads the skill for them. A Decision Log line names the code files its rejection rests on, and a rejection is open again when the page changed, not only the code (two of the minors deferred the day before). The specification keeps both readers out of `.peerdoc/`, the specification and the plan apart. The README says which rules of "Running unattended" hold for an audit, instead of "nothing else".

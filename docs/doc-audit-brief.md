# Brief: a "documentation audit" for peerdoc

You are in the peerdoc repository (`<peerdoc>`), with its
maintainer. I want to brainstorm a new capability with you: checking
documentation that already exists against the code. Nothing is decided and
nothing is to be implemented yet. The outcome I expect is a design in the style
of `docs/one-shot-run-design.md`.

## What peerdoc does today

peerdoc is a Claude Code plugin with one skill, `functional-doc`
(`skills/functional-doc/SKILL.md`, 517 lines). The session (the Builder) writes
one functional sheet per feature for product and business readers. Another
model (the Critic), run read-only by `peerloop critic code`, checks each sheet
against the code, and the Builder fixes the sheet until the Critic approves it,
4 rounds at most. A run also writes a map, a Docusaurus site, a file of
anomalies found in the code and a file of open questions.

Read before we start: `SKILL.md`, `sheet-spec.md`, `docs/design.md` (Intent,
Evidence, Non-goals, Anti-goals, Constraints), `docs/verification-report.md`.

## The gap

peerdoc can only check what it wrote. A project that already has documentation
written by hand gets nothing from it but a second, parallel set of pages.

The case that raised this: git-zf, a Go command-line tool with a Docusaurus
site of about 20 hand-written pages for developers (getting started, concepts,
workflows, reference, under the hood). Those pages are task-first, full of
commands, and full of "why" that only the author knows. peerdoc's sheets would
be less useful to that reader on all three counts. What the site lacks is
something else: nobody checks its claims against the code. A page such as
`website/docs/workflows/close-an-issue.md` holds tables of the form "your
branch against the remote one / what the close does", and each row is a claim
about `cmd/issue/close.go` and `close_remote.go` that can be right or stale.

peerdoc's own design rests on this very operation: the evidence section of
`docs/design.md` is four single Critic passes on two existing sheets with known
errors. The Critic found both, and others that were checked by hand and were
real.

## The idea

Given the path of an existing page (or a directory of pages), run the Critic
on it against the code and give the human a list of findings, each with the
quoted passage and `path:line` evidence. The page is never edited.

A first shape, to be challenged, not adopted:

- **Input:** a page or a directory; an optional language is not needed, the
  page has one.
- **Plan per page:** the Builder reads the page, lists the entry points it
  names (commands, options, configuration keys, screens) and the source areas
  behind them, as it does for a sheet.
- **Spec:** a new `page-spec.md` that keeps three requirements of
  `sheet-spec.md` (fidelity, rules at the interface, messages) and drops
  intent, the six-section form and the "where an item goes" test, which a
  hand-written page does not follow.
- **One pass, no loop:** exit `10` is the normal result, not a request to fix.
  Exit `0` means that one reader found nothing.
- **The Builder checks each finding in the code** before reporting it, as
  "The loop" already requires, and records the ones it rejects with a reason.
- **Output:** a findings file per page under `.peerdoc/`, and a report. No
  branch, no commit, nothing tracked changes.

## Facts that constrain the design

From `docs/design.md` ("Constraints", checked in peerloop's source on
2026-12-06) and from `peerloop/src/cli/main.ts`:

- The command is `peerloop critic <spec|plan|code> --spec <file> [--plan
  <file>] [--round <n>] [--out <file>] [--base <ref>] [--backend <b>]`.
- Without `--base`, the Critic gets a snapshot of `git diff HEAD` plus the
  untracked files. A file that is committed and unchanged is not in it: the
  spec has to tell the Critic to read the page from the working tree, as
  `sheet-spec.md` does.
- peerloop fingerprints the working tree before and after a pass and fails
  with exit `1` if anything changed meanwhile.
- With `critic.withRoborev` on, the Critic checks nothing against the spec.
- The Critic sends the code it reads to an outside service.
- One pass can take more than ten minutes, and one snapshot per working tree
  means one page at a time.
- "Any change to peerloop" is a non-goal of peerdoc.
- The Critic does not find the same things every time (design.md, Evidence).

## Open questions

1. **A second skill or an option of `functional-doc`?** My leaning is a second
   skill in the same plugin: it shares only the Critic command and three
   clauses, the subagents of `functional-doc` must read all of its 517 lines,
   and the dry-run cases are pinned to that text. Is there a cost I do not see
   (two skills to keep in step, the shared clauses written twice)?
2. **Which side is wrong?** For a sheet, the code is the truth by definition.
   A hand-written page may state what was intended, and the mismatch is then a
   bug in the code. The report cannot decide. How does a finding say "the page
   and the code disagree" without taking a side, and does a confirmed code bug
   go to an anomalies file as today?
3. **What is an omission?** A sheet's scope comes from the inventory. A page's
   scope is whatever its author chose. Is a missing rule ever a defect? My
   leaning: a remark, except a missing error case of a command the page
   documents. Is that exception even stable enough for a Critic to apply?
4. **What cannot be checked.** A "why" known only to the author, and claims
   about the outside world (how git, a forge or a tracker behaves) have no
   evidence in the repository. Ignored, or listed apart as "not checkable"?
5. **The unit of a pass.** A page may span several features
   (`close-an-issue.md` covers close, abandon and a plain merge), so its source
   areas are wide. One pass per page, per section, or per group of claims?
   What does each cost in time and in what the Critic misses?
6. **Kinds of page.** Task guides, concept pages, "under the hood" pages where
   implementation vocabulary is right, a README, reference pages generated
   from the code (probably skipped: how are they recognised?). One spec for
   all, or clauses per kind?
7. **peerdoc's own sheets.** Auditing `docs/functional/` after the code moved
   would tell which sheets went stale. That touches the non-goal "a dedicated
   update mode". Is it in, out, or the same feature under another name?
8. **One pass or several.** Given the Critic's variance, is a single pass an
   honest audit? Would a second pass on the same page, with the first one's
   rejected findings in the plan's Decision Log, be worth its cost?
9. **State and reruns.** Nothing is committed, so git is no longer the state.
   What does a rerun do: start again, skip pages whose text and source areas
   did not change since the last findings file (which commit hashes would it
   record), keep the rejected findings so that they do not come back?
10. **Where the findings live.** `.peerdoc/` is excluded from git and easy to
    lose; a tracked file changes the working tree and may hold security
    findings with exact code pointers. What does the human actually act on,
    and can it be published by accident?
11. **Preconditions and `auto`.** Which of step 1 still hold (clean tree,
    roborev off, `peerloop` and `agy` on `PATH`) and which fall (git identity,
    the branch, the foreign-files check)? What is the last line of an
    unattended run when findings are the normal outcome?
12. **Fixing.** Is "never edit the audited page" a hard rule, or is there a
    later step where the human asks for the confirmed findings to be applied?
    My leaning: hard rule, at least at first.
13. **The name.** "Audit" suggests a security audit and a guarantee. Something
    like `doc-check` may promise less.
14. **Verification.** How do the dry-run bench and its stand-in (which only
    plays exit codes) exercise a mode whose whole output is the Critic's text?
    For a real trial: git-zf's `website/docs/workflows/` is a candidate, with
    pages whose claims are tables.

## Not verified

- Whether a real Critic pass on a clean tree (an empty snapshot) behaves as a
  pass on a changed file does. The `reloop` cases covered a committed sheet
  looped again, but with the stand-in.
- Whether peerloop's snapshot leaves out a path excluded through
  `.git/info/exclude` (it matters for findings written under `.peerdoc/`).
- Whether `--base <ref>` gives a useful variant: "the page as of this commit
  against the code since".
- No pass of this kind was run on git-zf: `peerloop` could not be started from
  the session that wrote this brief.

## What must not change

The rules peerdoc already holds itself to: it says only what the code
confirms, it never presents an approval as "error-free", it never copies a
secret, it never runs the documented project's code, it stays generic (no
content specific to one project), and its skill text and specs are in English.

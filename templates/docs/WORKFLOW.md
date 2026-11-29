# Branching, review, and checks

Fill in each part marked with angle brackets once it is known (setup
fills "Where the code lives", the first epic the rest), then delete this
line. The
agents cite this file by section name, so keep the headings.

## Where the code lives

The repository is on GitHub: `origin` is `<repository URL>`. Use `gh` for
pull requests, issues and releases. Add `--json` with a field list for
machine-readable output.

## Checks

`make verify` runs the full local checks: `<typecheck, lint, unit
tests>`. STACK.md, "Commands", lists every `make` target. Run on a pull request's head commit, it is
the merge check. While CI runs the full suite on each epic push, the merge
check for a task pull request is the smaller per-task check in the
`epic-run` skill instead. The orchestrator or the merger agent runs the
merge check before merging. `make test` runs the full test suite, and
`<make test-pkgs PKGS="...">` runs just the named packages through the
same parallel runner. `<make verify-fast>` runs the checks that finish in
a few minutes (format, lint, typecheck); an agent's Stop hook runs it, or
`make verify` when it is missing. Leave it out if `make verify` is that
fast already.

`<Describe continuous integration (CI) here once it exists: which
workflow file, when it runs, and which job must pass. Until then, say
that there is none.>`

CI time target: `<N>` minutes for a full run. `<Set it from the measured
green runs plus about a fifth. The merger agent reports a run over it,
and the ci-speed skill finds what to cut. Delete this paragraph if there
is no CI.>`

The end-to-end tests run with `<command>`. Before its pull request a
task agent runs `<the tests for the pages its files touch. A project
with a slow suite says "only the test files the task edited or added"
here>`. The orchestrator runs the tests for the pages the task touched
before it merges, and the full suite runs `<where and when>`.

## Local development

`<Prerequisites, how to install dependencies, how to start the app, how
to get a fresh test database.>`

If the project uses Node, put the version in `.nvmrc`. A SessionStart
hook selects it in Claude. Launch Codex with `.codex/start` or use
`nvm use` in your own shell.

## Branches

- `main` is always releasable. It changes only through a pull request.
  The one exception is before the first epic starts: the vision, the
  spec, the stack, the project instruction file and the filled-in starter files are
  committed straight to `main`, because there is no code yet to break.
- After the first epic, a change to the vision, the spec, the stack,
  the project instruction file or this file that is not part of an epic goes on a
  short-lived branch named `docs/<slug>` and reaches `main` by a pull
  request. An epic that depends on the change
  is cut after that merge.
- Each epic in the SPEC.md epic list gets a branch named
  `epic/<n>-<slug>`, for example `epic/1-sign-in`. A batch of fixes that
  is not in that list has no number, so its branch is
  `epic/fix-<slug>`. Both change only through a pull request.
- Work happens on short-lived task branches cut from the epic branch's
  current head, named `<epic-slug>/<task>`. An agent commits there as
  often as the work needs, then opens a pull request. A task branch is
  merged into its epic by pull request, squash merge, once the
  orchestrator has checked the work and the merge check in "Checks"
  passes. No person reviews a task pull request.
- A one-off change that belongs to no epic goes on a short-lived branch
  named `fix/<slug>`, cut from `main`, and reaches `main` by a pull
  request.
- When an epic's acceptance cases pass and its epic-level review is
  done, the epic branch is merged into `main` by pull request with a merge
  commit, so the epic's history is kept.
- To bring `main` into an epic branch, cut a short-lived branch from the
  epic, merge `main` into it, and open a pull request back into the epic.
- Branches are deleted on merge.

## Epic plans

An epic's detailed plan, `docs/EPIC-<n>.md` (its rulings, task table and
check steps), lives only on the epic branch, so every agent working from a
checkout can read it. A batch of fixes names its plan
`docs/EPIC-fix-<slug>.md`.

- Code comments, tests and other docs cite SPEC.md sections or decision
  records, never the plan, because the plan goes away.
- The epic's last task, the closing task, moves the plan's lasting
  rules out of it, a sentence or two each. A rule about how to build
  goes in STACK.md, "Notes for the builders"; a rule about what the
  product does goes to SPEC.md as a proposed change the user approves at
  the epic pull request, with the next free requirement number and
  `changed <date>` on the status line. Any "why" a later reader will ask
  goes in a decision record. Then it deletes the plan.
- Parallel task pull requests do not edit `docs/STATUS.md`, because they
  would all conflict on it. Each one puts its proposed STATUS line (what it
  delivered, gaps left) in its pull request body instead. The closing task
  writes the epic's STATUS section once, from those bodies.
- So `main` never holds a plan at a merge. Git history keeps it.

Before a feature epic's plan is written, the architect agent designs it
(not for small fix batches). For each significant choice it gives the
smallest change and the shape the area should have, recommends the
smallest change unless the choice is hard to undo, and brings large gaps
to the user to decide.

At each milestone gate in SPEC.md, the architect also reviews the whole
system, one area per run. The user picks which findings become an epic.

## Code style

- Comments say why, never history. Do not write issue or pull request
  numbers, epic or task names, or pointers into epic plans. Cite a
  SPEC.md section or a decision record instead.
- Do not copy a helper. Search for one that does the job and import it; if
  two places need the same code, move it into a shared module.
- A value that must match in two files or processes is one exported
  constant, not two values and a comment.

## Pull requests

Every pull request cites the SPEC.md and STACK.md sections it serves and
says how it was verified. The merge check in "Checks" must pass.

There are four kinds of pull request:

- A **task pull request**, from a task branch into its epic, is squash
  merged by the orchestrator once it has checked the work and the merge
  check passes. The reviewers look at each task after it lands, and at
  the whole epic before its pull request opens.
- An **epic pull request**, from an epic branch into `main`, is opened
  only after every task pull request has landed, the reviewers named in
  the `epic-run` skill have run over the epic head, every required finding
  is fixed or explicitly deferred, and the checks are green. Only the
  user merges an epic pull request into `main`.
- A **documents pull request**, from a `docs/<slug>` branch into `main`,
  changes only the vision, the spec, the stack, the project instruction file or this
  file. Only the user merges it.
- A **one-off pull request**, from a `fix/<slug>` branch into `main`,
  makes one small change that belongs to no epic. Only the user merges
  it.

The merger agent lands a list of task pull requests, and rebuilds a
stacked branch whose base was squash-merged. It escalates any other
conflict. It reruns its check up to twice when a failure looks like a
flake, and escalates anything else. It never edits code to make a check
pass.

## Writing as the author

Everything the team writes into this repository reads as if its author
wrote it: commit messages, pull request titles and bodies, and every
document, such as the vision, the spec, the stack, decision records,
epic plans, `docs/STATUS.md` and `HANDOFF.md`. Write in the first person
("I chose one server because…") or state the thing itself ("Move the
check so…", "The product runs on one server because…"). Never refer to
the author in the third person: not "the user", "the owner" or their
name as the one who asked, decided or approved, and not "as requested".
A person who uses the product is still "a user"; this rule is about the
author. A squash merge copies a pull request body into the history on
`main`, so the body is history too.

## Commit messages and pull requests

Write a commit message in plain English: what changed and why, in
complete sentences, and in the author's voice ("Writing as the author").

A commit message credits no AI assistant: no co-author line that names
one and no "generated with" line. The person who commits owns the
change, whatever helped write it. The `commit-msg`
hook in `.githooks/` refuses a message that has such a line, and
`.claude/settings.json` stops Claude Code adding its own. The hook reads
its pattern from `.githooks/ai-credit.pattern`. A CI job that checks
pull request titles and bodies reads the same file, with
`grep -Eiq -f .githooks/ai-credit.pattern <file>`, so the two cannot
drift apart.

## Secret scanning

A pre-commit hook runs gitleaks on staged changes, so a password or key
is caught before it reaches Git history. Enable the hooks once per clone:

```sh
git config core.hooksPath .githooks
```

Install gitleaks from https://github.com/gitleaks/gitleaks/releases or
your package manager.

## Dependencies

Versions are pinned exactly and the lockfile is committed.
